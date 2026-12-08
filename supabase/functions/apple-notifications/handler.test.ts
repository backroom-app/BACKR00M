import { BUNDLE_ID, type RpcResult } from "../_shared/lantern.ts";
import { appleLikeChain, type Chain, signJWS } from "../_shared/apple-test-chain.ts";
import { handle, type NoticeDeps } from "./handler.ts";

const USER = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91";
const NOW = Date.UTC(2026, 11, 7, 12);
const DAY = 86400_000;
const UUID = "6b1c2a43-6b4d-4d7a-9a3a-0c7c1f0e5d21";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

const chain = await appleLikeChain();

const transaction = (extra: Record<string, unknown> = {}) => ({
  bundleId: BUNDLE_ID,
  productId: "backroom.lantern.month",
  transactionId: "2000000000000002",
  originalTransactionId: "2000000000000001",
  environment: "Production",
  type: "Auto-Renewable Subscription",
  purchaseDate: NOW - DAY,
  expiresDate: NOW + 29 * DAY,
  appAccountToken: USER,
  price: 4990,
  currency: "USD",
  signedDate: NOW - 60_000,
  ...extra,
});

async function notice(
  options: {
    type?: string;
    subtype?: string;
    uuid?: string;
    signedDate?: number;
    tx?: Record<string, unknown> | null;
    renewal?: Record<string, unknown>;
    data?: Record<string, unknown>;
    from?: Chain;
    txFrom?: Chain;
  } = {},
): Promise<string> {
  const from = options.from ?? chain;
  const data: Record<string, unknown> = { bundleId: BUNDLE_ID, environment: "Production", ...options.data };
  if (options.tx !== null) data.signedTransactionInfo = await signJWS(options.txFrom ?? chain, transaction(options.tx ?? {}));
  if (options.renewal) data.signedRenewalInfo = await signJWS(chain, { signedDate: NOW - 60_000, ...options.renewal });
  return signJWS(from, {
    notificationType: options.type ?? "SUBSCRIBED",
    ...(options.subtype ? { subtype: options.subtype } : {}),
    notificationUUID: options.uuid ?? UUID,
    data,
    version: "2.0",
    signedDate: options.signedDate ?? NOW - 60_000,
  });
}

function ledger() {
  const seen = new Set<string>();
  const calls: Record<string, unknown>[] = [];
  const effects: Record<string, unknown>[] = [];
  const rpc = (fn: string, args: Record<string, unknown>): Promise<RpcResult> => {
    calls.push({ fn, ...args });
    if (fn !== "apple_notice") return Promise.resolve({ data: null, error: { message: `unexpected ${fn}` } });
    if (seen.has(String(args.p_uuid))) return Promise.resolve({ data: "duplicate", error: null });
    seen.add(String(args.p_uuid));
    effects.push(args);
    return Promise.resolve({ data: args.p_token === USER ? "ok" : "unknown_user", error: null });
  };
  return { rpc, calls, effects };
}

function deps(rpc: NoticeDeps["rpc"], options: Partial<NoticeDeps> = {}): NoticeDeps {
  return {
    rpc,
    roots: () => Promise.resolve([chain.rootDer]),
    now: () => NOW,
    bundleId: BUNDLE_ID,
    acceptSandbox: true,
    ...options,
  };
}

const post = (body: unknown) =>
  new Request("http://x/apple-notifications", { method: "POST", body: typeof body === "string" ? body : JSON.stringify(body) });

async function send(signedPayload: unknown, options: Partial<NoticeDeps> = {}, book = ledger()) {
  const res = await handle(post({ signedPayload }), deps(book.rpc, options));
  return { status: res.status, body: await res.json(), book };
}

Deno.test("a new subscription is recorded with every field mapped", async () => {
  const { status, body, book } = await send(await notice({ subtype: "INITIAL_BUY" }));
  equal({ status, body }, { status: 200, body: { ok: true } }, "answer");
  equal(book.calls, [{
    fn: "apple_notice",
    p_uuid: UUID,
    p_kind: "SUBSCRIBED",
    p_subtype: "INITIAL_BUY",
    p_original: "2000000000000001",
    p_transaction: "2000000000000002",
    p_product: "backroom.lantern.month",
    p_tier: "pro",
    p_environment: "Production",
    p_expires: new Date(NOW + 29 * DAY).toISOString(),
    p_revoked: null,
    p_token: USER,
    p_price_cents: 499,
    p_currency: "USD",
  }], "notice args");
});

Deno.test("a replayed notification is answered 200 and changes nothing the second time", async () => {
  const book = ledger();
  const payload = await notice({ type: "DID_RENEW" });
  equal((await send(payload, {}, book)).status, 200, "first");
  equal((await send(payload, {}, book)).status, 200, "replay");
  equal(book.effects.length, 1, "one effect");
});

Deno.test("a refund passes the revocation and the refunded price", async () => {
  const { status, book } = await send(await notice({
    type: "REFUND",
    tx: { productId: "backroom.lantern.keep", type: "Non-Consumable", expiresDate: undefined, price: 79990, revocationDate: NOW - 3600_000 },
  }));
  equal(status, 200, "status");
  equal(book.effects[0].p_kind, "REFUND", "kind");
  equal(book.effects[0].p_tier, "lifetime", "tier");
  equal(book.effects[0].p_revoked, new Date(NOW - 3600_000).toISOString(), "revoked");
  equal(book.effects[0].p_price_cents, 7999, "price");
  equal(book.effects[0].p_expires, null, "no expiry");
});

Deno.test("an unknown owner is still answered 200 so Apple stops retrying", async () => {
  const { status, book } = await send(await notice({ tx: { appAccountToken: undefined } }));
  equal(status, 200, "status");
  equal(book.effects[0].p_token, null, "no token");
});

Deno.test("notifications older than a week or from the future are refused", async () => {
  for (const signedDate of [NOW - 8 * DAY, NOW + 3600_000]) {
    const { status, book } = await send(await notice({ signedDate, tx: { signedDate } }));
    equal(status, 400, `signedDate ${new Date(signedDate).toISOString()}`);
    equal(book.calls.length, 0, "nothing written");
  }
  equal((await send(await notice({ signedDate: NOW - 6 * DAY }))).status, 200, "six days old is fine");
});

Deno.test("a bad outer signature, a foreign root or a forged inner transaction is refused", async () => {
  const attacker = await appleLikeChain();
  const forged = (await notice()).replace(/\.[^.]+$/, `.${"A".repeat(86)}`);
  const cases: [string, string][] = [
    ["forged outer signature", forged],
    ["outer from another root", await notice({ from: attacker })],
    ["inner transaction from another root", await notice({ txFrom: attacker })],
  ];
  for (const [what, payload] of cases) {
    const { status, body, book } = await send(payload);
    equal({ status, body }, { status: 400, body: { error: "bad signature" } }, what);
    equal(book.calls.length, 0, `${what}: nothing written`);
  }
  const badRenewal = await signJWS(chain, {
    notificationType: "DID_RENEW",
    notificationUUID: UUID,
    data: {
      bundleId: BUNDLE_ID,
      environment: "Production",
      signedTransactionInfo: await signJWS(chain, transaction()),
      signedRenewalInfo: await signJWS(attacker, { signedDate: NOW, originalTransactionId: "2000000000000001" }),
    },
    signedDate: NOW - 60_000,
  });
  equal((await send(badRenewal)).status, 400, "renewal info from another root");
  equal((await send("not a jws")).status, 400, "garbage");
});

Deno.test("another app's or a switched-off sandbox notification is ignored without writing", async () => {
  const other = await send(await notice({ data: { bundleId: "com.someone.else" } }));
  equal({ status: other.status, body: other.body }, { status: 200, body: { ok: true, ignored: true } }, "other app");
  equal(other.book.calls.length, 0, "nothing written");
  const sandbox = await notice({ data: { environment: "Sandbox" }, tx: { environment: "Sandbox" } });
  const off = await send(sandbox, { acceptSandbox: false });
  equal({ status: off.status, body: off.body }, { status: 200, body: { ok: true, ignored: true } }, "sandbox off");
  equal(off.book.calls.length, 0, "nothing written");
  const on = await send(sandbox);
  equal(on.book.effects[0].p_environment, "Sandbox", "sandbox on");
  const test = await send(await notice({ type: "TEST", tx: null }));
  equal({ status: test.status, body: test.body }, { status: 200, body: { ok: true, ignored: true } }, "test notification");
  const unknownProduct = await send(await notice({ tx: { productId: "backroom.other" } }));
  equal(unknownProduct.book.calls.length, 0, "unknown product ignored");
});

Deno.test("a transaction that disagrees with its notification is refused", async () => {
  const otherBundle = await send(await notice({ tx: { bundleId: "com.someone.else" } }));
  equal(otherBundle.status, 400, "transaction for another app");
  const otherEnvironment = await send(await notice({ tx: { environment: "Sandbox" } }));
  equal(otherEnvironment.status, 400, "transaction from another environment");
  const otherRenewal = await send(await notice({ renewal: { originalTransactionId: "999", environment: "Production" } }));
  equal(otherRenewal.status, 400, "renewal info for another purchase");
  for (const r of [otherBundle, otherEnvironment, otherRenewal]) equal(r.book.calls.length, 0, "nothing written");
});

Deno.test("a billing grace period keeps the subscription until the grace ends", async () => {
  const grace = NOW + 16 * DAY;
  const { book } = await send(await notice({
    type: "DID_FAIL_TO_RENEW",
    subtype: "GRACE_PERIOD",
    tx: { expiresDate: NOW - DAY },
    renewal: { originalTransactionId: "2000000000000001", environment: "Production", gracePeriodExpiresDate: grace },
  }));
  equal(book.effects[0].p_expires, new Date(grace).toISOString(), "grace expiry");
  const plain = await send(await notice({
    type: "DID_FAIL_TO_RENEW",
    uuid: "7b1c2a43-6b4d-4d7a-9a3a-0c7c1f0e5d21",
    tx: { expiresDate: NOW - DAY },
    renewal: { originalTransactionId: "2000000000000001", environment: "Production", gracePeriodExpiresDate: grace },
  }));
  equal(plain.book.effects[0].p_expires, new Date(NOW - DAY).toISOString(), "no grace without the GRACE_PERIOD subtype");
});

Deno.test("a user's own transaction posted as a notification is refused", async () => {
  const { status, book } = await send(await signJWS(chain, transaction()));
  equal(status, 400, "transaction as notification");
  equal(book.calls.length, 0, "nothing written");
  const noUuid = await signJWS(chain, { notificationType: "SUBSCRIBED", data: {}, signedDate: NOW });
  equal((await send(noUuid)).status, 400, "no notification uuid");
});

Deno.test("huge bodies, bad requests and database errors", async () => {
  const huge = await handle(post({ signedPayload: "x".repeat(300 * 1024) }), deps(ledger().rpc));
  equal(huge.status, 413, "huge body");
  equal((await handle(post("{"), deps(ledger().rpc))).status, 400, "bad JSON");
  equal((await handle(post({}), deps(ledger().rpc))).status, 400, "no payload");
  equal((await handle(new Request("http://x/", { method: "GET" }), deps(ledger().rpc))).status, 405, "GET");
  const failing = await handle(
    post({ signedPayload: await notice() }),
    deps(() => Promise.resolve({ data: null, error: { code: "XX000", message: "service-role-secret-do-not-echo" } })),
  );
  equal(failing.status, 500, "database error is retried by Apple");
  equal((await failing.text()).includes("service-role-secret"), false, "no echo");
});
