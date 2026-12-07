import { type DbError, handle, type PaymentRow, type WebhookDeps } from "./handler.ts";

const secret = "whsec_test";
const now = 1_800_000_000;
const encoder = new TextEncoder();

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

async function sign(body: Uint8Array, t: number): Promise<string> {
  const key = await crypto.subtle.importKey("raw", encoder.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const head = encoder.encode(`${t}.`);
  const message = new Uint8Array(head.length + body.length);
  message.set(head);
  message.set(body, head.length);
  const mac = await crypto.subtle.sign("HMAC", key, message);
  return `t=${t},v1=${[...new Uint8Array(mac)].map((b) => b.toString(16).padStart(2, "0")).join("")}`;
}

const lifetime = JSON.stringify({
  id: "evt_1",
  type: "checkout.session.completed",
  created: now,
  data: { object: { mode: "payment", amount_total: 7999, payment_status: "paid" } },
});

const refund = JSON.stringify({
  id: "evt_2",
  type: "charge.refunded",
  created: now,
  data: { object: { id: "ch_1", amount_refunded: 1000 } },
});

function deps(setup: { secret?: string | null; insertError?: DbError | null; refundError?: DbError | null } = {}) {
  const calls: string[] = [];
  const rows: PaymentRow[] = [];
  const d: WebhookDeps = {
    secret: setup.secret === null ? undefined : setup.secret ?? secret,
    nowSeconds: now,
    refund: (charge, cents, at) => {
      calls.push(`refund ${charge} ${cents} ${at}`);
      return Promise.resolve(setup.refundError ?? null);
    },
    insertPayment: (row) => {
      calls.push("insert");
      rows.push(row);
      return Promise.resolve(setup.insertError ?? null);
    },
  };
  return { d, calls, rows };
}

function post(body: BodyInit | null, headers: Record<string, string> = {}): Request {
  return new Request("http://localhost/stripe-webhook", { method: "POST", body, headers });
}

async function signed(text: string, t = now): Promise<Request> {
  const body = encoder.encode(text);
  return post(body, { "stripe-signature": await sign(body, t) });
}

async function answer(res: Response): Promise<[number, unknown]> {
  return [res.status, await res.json()];
}

Deno.test("a signed lifetime sale is recorded once", async () => {
  const { d, rows } = deps();
  equal(await answer(await handle(await signed(lifetime), d)), [200, { ok: true }], "answer");
  equal(rows, [{ source: "stripe", external_id: "evt_1", kind: "lifetime", gross_cents: 7999, fee_cents: 0, paid_at: new Date(now * 1000).toISOString() }], "row");
});

Deno.test("a repeated delivery is fine and a database failure is a 500", async () => {
  equal(await answer(await handle(await signed(lifetime), deps({ insertError: { code: "23505" } }).d)), [200, { ok: true }], "duplicate");
  equal(await answer(await handle(await signed(lifetime), deps({ insertError: { code: "XX000" } }).d)), [500, { error: "could not record" }], "failure");
  const throwing = deps().d;
  throwing.insertPayment = () => Promise.reject(new Error("down"));
  equal(await answer(await handle(await signed(lifetime), throwing)), [500, { error: "could not record" }], "thrown");
});

Deno.test("a signed refund goes to record_charge_refund", async () => {
  const { d, calls } = deps();
  equal(await answer(await handle(await signed(refund), d)), [200, { ok: true }], "answer");
  equal(calls, [`refund ch_1 1000 ${new Date(now * 1000).toISOString()}`], "calls");
});

Deno.test("unsigned, wrongly signed, stale and ignored events record nothing", async () => {
  const { d, calls } = deps();
  equal(await answer(await handle(post(lifetime), d)), [400, { error: "bad signature" }], "no header");
  const other = await signed(lifetime);
  const forged = post(lifetime + " ", { "stripe-signature": other.headers.get("stripe-signature")! });
  equal(await answer(await handle(forged, d)), [400, { error: "bad signature" }], "other body");
  equal(await answer(await handle(await signed(lifetime, now - 301), d)), [400, { error: "bad signature" }], "stale");
  equal(await answer(await handle(await signed("{"), d)), [400, { error: "bad JSON" }], "bad JSON");
  equal(await answer(await handle(await signed(JSON.stringify({ id: "e", type: "customer.created", created: now, data: { object: {} } })), d)), [200, { ok: true, ignored: true }], "ignored");
  equal(await answer(await handle(new Request("http://localhost/", { method: "GET" }), d)), [405, { error: "POST only" }], "GET");
  equal(await answer(await handle(await signed(lifetime), deps({ secret: null }).d)), [400, { error: "bad signature" }], "no secret");
  equal(calls, [], "nothing recorded");
});

Deno.test("an unsigned or stale call is refused before its body is read", async () => {
  const { d, calls } = deps();
  const unsigned = post(lifetime);
  equal(await answer(await handle(unsigned, d)), [400, { error: "bad signature" }], "no header");
  equal(unsigned.bodyUsed, false, "unsigned body left unread");
  const odd = post(lifetime, { "stripe-signature": "v1=abc" });
  equal(await answer(await handle(odd, d)), [400, { error: "bad signature" }], "no time");
  equal(odd.bodyUsed, false, "body without a time left unread");
  const stale = await signed(lifetime, now - 301);
  equal(await answer(await handle(stale, d)), [400, { error: "bad signature" }], "stale");
  equal(stale.bodyUsed, false, "stale body left unread");
  const noSecret = await signed(lifetime);
  equal(await answer(await handle(noSecret, deps({ secret: null }).d)), [400, { error: "bad signature" }], "no secret");
  equal(noSecret.bodyUsed, false, "body left unread without a secret");
  equal(calls, [], "nothing recorded");
});

Deno.test("a body over the limit is refused without reading all of it", async () => {
  const { d, calls } = deps();
  const header = { "stripe-signature": `t=${now},v1=${"0".repeat(64)}` };
  const declared = post("{}", { ...header, "content-length": String(8 * 1024 * 1024) });
  equal((await handle(declared, d)).status, 413, "announced too big");
  equal(declared.bodyUsed, false, "announced body left unread");
  let pulled = 0;
  const piece = new Uint8Array(64 * 1024);
  const endless = new ReadableStream<Uint8Array>({
    pull(controller) {
      pulled++;
      if (pulled > 1000) controller.close();
      else controller.enqueue(piece);
    },
  });
  equal((await handle(post(endless, header), d)).status, 413, "streamed too big");
  equal(pulled < 40, true, `stopped reading after ${pulled} pieces`);
  equal(calls, [], "nothing recorded");
});

Deno.test("the signature is checked over the bytes as sent", async () => {
  const { d } = deps();
  const body = new Uint8Array([0x7b, 0xff, 0xfe, 0x7d]);
  const req = post(body, { "stripe-signature": await sign(body, now) });
  equal(await answer(await handle(req, d)), [400, { error: "bad JSON" }], "signed bytes that are not text pass the signature");
});
