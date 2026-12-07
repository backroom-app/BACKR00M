import { type PassKey, passKey, type RpcResult } from "../_shared/lantern.ts";
import { handle, type LanternDeps } from "./handler.ts";

const USER = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91";
const DEV = "0123456789abcdef".repeat(4);
const NOW = Date.UTC(2026, 11, 7, 12);
const SECRET_LOOKING = "service-role-secret-do-not-echo";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

const b64 = (bytes: Uint8Array) => btoa(String.fromCharCode(...bytes));
const unb64url = (text: string) =>
  Uint8Array.from(atob(text.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - text.length % 4) % 4)), (c) => c.charCodeAt(0));

const pair = await crypto.subtle.generateKey("Ed25519", true, ["sign", "verify"]) as CryptoKeyPair;
const goodKey = await passKey(
  b64(new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey))),
  b64(new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey))),
);

type Answers = Record<string, RpcResult>;

function deps(answers: Answers, options: { user?: string | null; key?: PassKey } = {}) {
  const calls: { fn: string; args: Record<string, unknown> }[] = [];
  const d: LanternDeps = {
    user: () => Promise.resolve(options.user === undefined ? USER : options.user),
    rpc: (fn, args) => {
      calls.push({ fn, args });
      return Promise.resolve(answers[fn] ?? { data: null, error: { message: `unexpected ${fn}` } });
    },
    key: () => Promise.resolve(options.key ?? goodKey),
    now: () => NOW,
  };
  return { d, calls };
}

const post = (body: unknown, init: RequestInit = {}) =>
  new Request("http://x/lantern", { method: "POST", body: typeof body === "string" ? body : JSON.stringify(body), ...init });

const known: RpcResult = { data: true, error: null };
const state = (tier: string, until: string | null = null): RpcResult => ({ data: [{ tier, until }], error: null });

async function answer(res: Response) {
  return { status: res.status, body: await res.json() };
}

Deno.test("a paid account gets a pass for this device that the public key accepts", async () => {
  const until = new Date(NOW + 2 * 86400_000).toISOString();
  const { d, calls } = deps({ lantern_device: known, lantern_state: state("pro", until) });
  const { status, body } = await answer(await handle(post({ dev: DEV }), d));
  equal(status, 200, "status");
  const [p, s] = String(body.pass).split(".");
  equal(await crypto.subtle.verify("Ed25519", pair.publicKey, unb64url(s), unb64url(p)), true, "signature");
  const payload = JSON.parse(new TextDecoder().decode(unb64url(p)));
  equal(payload, { v: 1, sub: USER, dev: DEV, f: ["x"], iat: NOW / 1000, exp: NOW / 1000 + 5 * 86400 }, "payload");
  equal(calls.map((c) => c.fn), ["lantern_state", "lantern_device"], "calls");
  equal(calls[0].args, { p_user: USER }, "state args");
  equal(calls[1].args, { p_user: USER, p_device: DEV }, "device args");
});

Deno.test("a nonce sent with the request is signed into the pass as its last field", async () => {
  const n = "AAECAwQFBgcICQoLDA0ODw";
  const { d, calls } = deps({ lantern_device: known, lantern_state: state("lifetime") });
  const { status, body } = await answer(await handle(post({ dev: DEV, n }), d));
  equal(status, 200, "status");
  const [p, s] = String(body.pass).split(".");
  equal(await crypto.subtle.verify("Ed25519", pair.publicKey, unb64url(s), unb64url(p)), true, "signature covers the nonce");
  const text = new TextDecoder().decode(unb64url(p));
  const t = NOW / 1000;
  equal(text, `{"v":1,"sub":"${USER}","dev":"${DEV}","f":["x"],"iat":${t},"exp":${t + 7 * 86400},"n":"${n}"}`, "payload bytes");
  equal(calls.map((c) => c.fn), ["lantern_state", "lantern_device"], "calls");
  for (const ok of ["a".repeat(16), "Zz09_-".repeat(7) + "q"]) {
    const res = await answer(await handle(post({ dev: DEV, n: ok }), deps({ lantern_device: known, lantern_state: state("lifetime") }).d));
    equal(JSON.parse(new TextDecoder().decode(unb64url(String(res.body.pass).split(".")[0]))).n, ok, `nonce ${ok.length} characters`);
  }
});

Deno.test("without a nonce the pass is exactly today's payload", async () => {
  const { d } = deps({ lantern_device: known, lantern_state: state("lifetime") });
  const { body } = await answer(await handle(post({ dev: DEV }), d));
  const text = new TextDecoder().decode(unb64url(String(body.pass).split(".")[0]));
  const t = NOW / 1000;
  equal(text, `{"v":1,"sub":"${USER}","dev":"${DEV}","f":["x"],"iat":${t},"exp":${t + 7 * 86400}}`, "payload bytes");
});

Deno.test("a bad nonce is refused before anything is looked up", async () => {
  const bad = ["", "a".repeat(15), "a".repeat(44), "abcdefgh+ijklmnop", "abcdefgh/ijklmnop", "a".repeat(21) + "=", " " + "a".repeat(20),
    "a".repeat(20) + "\n", "\u00e4".repeat(22), 42, null, true, ["a".repeat(22)], { n: "a".repeat(22) }];
  for (const n of bad) {
    const { d, calls } = deps({ lantern_device: known, lantern_state: state("lifetime") });
    equal(await answer(await handle(post({ dev: DEV, n }), d)), { status: 400, body: { error: "bad n" } }, `nonce ${JSON.stringify(n)}`);
    equal(calls.length, 0, `nothing looked up for ${JSON.stringify(n)}`);
  }
});

Deno.test("lifetime gets a week-long pass", async () => {
  const { d } = deps({ lantern_device: known, lantern_state: state("lifetime") });
  const { body } = await answer(await handle(post({ dev: DEV }), d));
  const payload = JSON.parse(new TextDecoder().decode(unb64url(String(body.pass).split(".")[0])));
  equal(payload.exp - payload.iat, 7 * 86400, "lifetime pass length");
});

Deno.test("free accounts get no pass and leave no device row", async () => {
  for (const s of [state("free"), state("grant"), { data: [], error: null }, { data: null, error: null }]) {
    const { d, calls } = deps({ lantern_device: known, lantern_state: s });
    equal(await answer(await handle(post({ dev: DEV }), d)), { status: 200, body: { pass: null } }, `no pass for ${JSON.stringify(s.data)}`);
    equal(calls.map((c) => c.fn), ["lantern_state"], `no device row for ${JSON.stringify(s.data)}`);
  }
  const sixth = deps({ lantern_device: { data: false, error: null }, lantern_state: state("free") });
  equal(await answer(await handle(post({ dev: DEV }), sixth.d)), { status: 200, body: { pass: null } }, "free on a sixth phone");
  const soon = deps({ lantern_device: { data: null, error: { code: "P0001", message: "too soon" } }, lantern_state: state("free") });
  equal(await answer(await handle(post({ dev: DEV }), soon.d)), { status: 200, body: { pass: null } }, "free asking again");
});

Deno.test("a sandbox plan's pass ends when its sandbox time ends, with no grace days", async () => {
  const t = NOW / 1000;
  const sandboxState = (until: string, sandbox: unknown): RpcResult => ({ data: [{ tier: "pro", until, sandbox }], error: null });
  const exp = async (s: RpcResult) => {
    const { status, body } = await answer(await handle(post({ dev: DEV }), deps({ lantern_device: known, lantern_state: s }).d));
    equal(status, 200, "status");
    return body.pass === null ? null : JSON.parse(new TextDecoder().decode(unb64url(String(body.pass).split(".")[0]))).exp;
  };
  const inTwoDays = new Date(NOW + 2 * 86400_000).toISOString();
  equal(await exp(sandboxState(inTwoDays, true)), t + 2 * 86400, "sandbox: the pass ends at the sandbox end");
  equal(await exp(sandboxState(new Date(NOW - 1000).toISOString(), true)), null, "sandbox time already over: no pass");
  equal(await exp(sandboxState(inTwoDays, false)), t + 5 * 86400, "paid: 3 grace days after the plan's end");
  equal(await exp(sandboxState(inTwoDays, "yes")), t + 5 * 86400, "only true means sandbox");
  equal(await exp(state("pro", inTwoDays)), t + 5 * 86400, "a database without the sandbox column keeps the grace");
});

Deno.test("paid time with sandbox time ending within its grace keeps the paid plan's grace days", async () => {
  const t = NOW / 1000;
  const paidEnd = new Date(NOW + 86400_000).toISOString();
  const answered: RpcResult = { data: [{ tier: "pro", until: paidEnd, sandbox: false }], error: null };
  const { status, body } = await answer(await handle(post({ dev: DEV }), deps({ lantern_device: known, lantern_state: answered }).d));
  equal(status, 200, "status");
  const payload = JSON.parse(new TextDecoder().decode(unb64url(String(body.pass).split(".")[0])));
  equal(payload.exp, t + 4 * 86400, "paid +1 d and sandbox +2 d: lantern_state answers the paid end, and the pass runs to +4 d");
});

Deno.test("a paid row with no end date gets no pass", async () => {
  const { d } = deps({ lantern_device: known, lantern_state: state("pro", null) });
  equal(await answer(await handle(post({ dev: DEV }), d)), { status: 200, body: { pass: null } }, "no pass");
});

Deno.test("a sixth device is refused and asking twice in 30 seconds is slowed down", async () => {
  const cap = deps({ lantern_device: { data: false, error: null }, lantern_state: state("lifetime") });
  equal(await answer(await handle(post({ dev: DEV }), cap.d)), { status: 409, body: { error: "too many devices" } }, "device cap");
  equal(cap.calls.map((c) => c.fn), ["lantern_state", "lantern_device"], "the cap is checked for a paid account");
  const soon = deps({ lantern_device: { data: null, error: { code: "P0001", message: "too soon" } }, lantern_state: state("lifetime") });
  equal(await answer(await handle(post({ dev: DEV }), soon.d)), { status: 429, body: { error: "too soon" } }, "too soon");
  const odd = deps({ lantern_device: { data: "yes", error: null }, lantern_state: state("lifetime") });
  equal((await handle(post({ dev: DEV }), odd.d)).status, 409, "only true lets a device in");
});

Deno.test("no signing key, the placeholder or a mismatched pair answers 500 for paid accounts only", async () => {
  const missing: PassKey = { problem: "LANTERN_SIGNING_KEY is not set" };
  const paid = deps({ lantern_device: known, lantern_state: state("lifetime") }, { key: missing });
  equal(await answer(await handle(post({ dev: DEV }), paid.d)), { status: 500, body: { error: "not configured" } }, "paid, no key");
  const free = deps({ lantern_device: known, lantern_state: state("free") }, { key: missing });
  equal(await answer(await handle(post({ dev: DEV }), free.d)), { status: 200, body: { pass: null } }, "free, no key");
});

Deno.test("requests are checked before anything is looked up", async () => {
  const { d, calls } = deps({ lantern_device: known, lantern_state: state("lifetime") });
  equal((await handle(new Request("http://x/", { method: "GET" }), d)).status, 405, "GET");
  equal((await handle(new Request("http://x/", { method: "OPTIONS" }), d)).status, 200, "OPTIONS");
  equal((await handle(post({ dev: DEV }), deps({}, { user: null }).d)).status, 401, "signed out");
  equal((await handle(post("{"), d)).status, 400, "bad JSON");
  equal((await handle(post("[]"), d)).status, 400, "array body");
  for (const dev of [undefined, "", DEV.toUpperCase(), DEV.slice(1), `${DEV}0`, 42, [DEV]]) {
    equal((await handle(post({ dev }), d)).status, 400, `bad dev ${JSON.stringify(dev)}`);
  }
  equal((await handle(post({ dev: DEV, pad: "x".repeat(5000) }), d)).status, 413, "huge body");
  equal(calls.length, 0, "nothing looked up");
});

Deno.test("database errors answer 500 without echoing them", async () => {
  const failing: RpcResult = { data: null, error: { code: "XX000", message: SECRET_LOOKING } };
  const cases: Answers[] = [{ lantern_state: failing }, { lantern_state: state("lifetime"), lantern_device: failing }];
  for (const answers of cases) {
    const res = await handle(post({ dev: DEV }), deps(answers).d);
    const text = await res.text();
    equal(res.status, 500, "status");
    equal(text.includes(SECRET_LOOKING), false, "no echo");
  }
});
