import { BUNDLE_ID, type PassKey, passKey, type RpcResult } from "../_shared/lantern.ts";
import { appleLikeChain, type Chain, signJWS } from "../_shared/apple-test-chain.ts";
import { type ClaimDeps, handle } from "./handler.ts";

const USER = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91";
const OTHER_USER = "9a1c5b8e-2d7f-4e6b-8c1e-3f2b7d4a0a91";
const DEV = "0123456789abcdef".repeat(4);
const NOW = Date.UTC(2026, 11, 7, 12);
const DAY = 86400_000;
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
const chain = await appleLikeChain();

const yearly = (extra: Record<string, unknown> = {}) => ({
  bundleId: BUNDLE_ID,
  productId: "backroom.lantern.year",
  transactionId: "2000000000000002",
  originalTransactionId: "2000000000000001",
  environment: "Production",
  type: "Auto-Renewable Subscription",
  inAppOwnershipType: "PURCHASED",
  purchaseDate: NOW - DAY,
  expiresDate: NOW + 364 * DAY,
  appAccountToken: USER,
  price: 39990,
  currency: "USD",
  signedDate: NOW - 60_000,
  ...extra,
});

type Answers = Record<string, RpcResult>;

const claimed: RpcResult = { data: "ok", error: null };
const known: RpcResult = { data: true, error: null };
const paid: RpcResult = { data: [{ tier: "pro", until: new Date(NOW + 364 * DAY).toISOString() }], error: null };
const everything: Answers = { apple_claim: claimed, lantern_device: known, lantern_state: paid };

function deps(answers: Answers, options: Partial<ClaimDeps> & { roots?: () => Promise<Uint8Array[]>; key?: PassKey } = {}) {
  const calls: { fn: string; args: Record<string, unknown> }[] = [];
  const d: ClaimDeps = {
    user: () => Promise.resolve(USER),
    rpc: (fn, args) => {
      calls.push({ fn, args });
      return Promise.resolve(answers[fn] ?? { data: null, error: { message: `unexpected ${fn}` } });
    },
    key: () => Promise.resolve(goodKey),
    now: () => NOW,
    roots: () => Promise.resolve([chain.rootDer]),
    bundleId: BUNDLE_ID,
    acceptSandbox: true,
    ...options,
  };
  return { d, calls };
}

const post = (body: unknown) =>
  new Request("http://x/lantern-claim", { method: "POST", body: typeof body === "string" ? body : JSON.stringify(body) });

async function claim(body: unknown, answers: Answers = everything, options: Parameters<typeof deps>[1] = {}) {
  const { d, calls } = deps(answers, options);
  const res = await handle(post(body), d);
  return { status: res.status, body: await res.json(), calls };
}

async function signed(payload: unknown, from: Chain = chain) {
  return signJWS(from, payload);
}

Deno.test("a verified purchase is tied to the caller and answered with a fresh pass", async () => {
  const { status, body, calls } = await claim({ jws: await signed(yearly()), dev: DEV });
  equal(status, 200, "status");
  equal(typeof body.pass, "string", "pass");
  equal(calls.map((c) => c.fn), ["apple_claim", "lantern_state", "lantern_device"], "calls");
  equal(calls[0].args, {
    p_user: USER,
    p_original: "2000000000000001",
    p_transaction: "2000000000000002",
    p_product: "backroom.lantern.year",
    p_tier: "pro",
    p_environment: "Production",
    p_purchased: new Date(NOW - DAY).toISOString(),
    p_expires: new Date(NOW + 364 * DAY).toISOString(),
    p_revoked: null,
  }, "claim args");
});

Deno.test("a nonce sent with a claim is signed into the pass it answers with", async () => {
  const n = "AAECAwQFBgcICQoLDA0ODw";
  const { status, body, calls } = await claim({ jws: await signed(yearly()), dev: DEV, n });
  equal(status, 200, "status");
  const [p, s] = String(body.pass).split(".");
  equal(await crypto.subtle.verify("Ed25519", pair.publicKey, unb64url(s), unb64url(p)), true, "signature");
  const payload = JSON.parse(new TextDecoder().decode(unb64url(p)));
  equal(Object.keys(payload), ["v", "sub", "dev", "f", "iat", "exp", "n"], "field order");
  equal(payload.n, n, "nonce");
  equal(calls.map((c) => c.fn), ["apple_claim", "lantern_state", "lantern_device"], "calls");
  const plain = await claim({ jws: await signed(yearly()), dev: DEV });
  equal(Object.keys(JSON.parse(new TextDecoder().decode(unb64url(String(plain.body.pass).split(".")[0])))),
    ["v", "sub", "dev", "f", "iat", "exp"], "no nonce, no n field");
  const noDevice = await claim({ jws: await signed(yearly()), n });
  equal({ status: noDevice.status, body: noDevice.body }, { status: 200, body: { claimed: true } }, "a nonce with no device");
});

Deno.test("a bad nonce is refused before the purchase is checked or written", async () => {
  for (const n of ["", "a".repeat(15), "a".repeat(44), "abcdefgh+ijklmnop", "a".repeat(21) + "=", 42, null, ["a".repeat(22)]]) {
    const { status, body, calls } = await claim({ jws: await signed(yearly()), dev: DEV, n });
    equal({ status, body }, { status: 400, body: { error: "bad n" } }, `nonce ${JSON.stringify(n)}`);
    equal(calls.length, 0, `nothing written for ${JSON.stringify(n)}`);
  }
  const noDevice = await claim({ jws: await signed(yearly()), n: "short" });
  equal(noDevice.status, 400, "a bad nonce with no device");
  equal(noDevice.calls.length, 0, "nothing written with no device");
});

Deno.test("a lifetime purchase is claimed as lifetime", async () => {
  const keep = yearly({ productId: "backroom.lantern.keep", type: "Non-Consumable", expiresDate: undefined });
  const { status, calls } = await claim({ jws: await signed(keep), dev: DEV });
  equal(status, 200, "status");
  equal(calls[0].args.p_tier, "lifetime", "tier");
  equal(calls[0].args.p_expires, null, "no expiry");
});

Deno.test("without a device the purchase is still recorded, with no pass in the answer", async () => {
  const { status, body, calls } = await claim({ jws: await signed(yearly()) });
  equal({ status, body }, { status: 200, body: { claimed: true } }, "answer");
  equal(calls.map((c) => c.fn), ["apple_claim"], "calls");
});

Deno.test("a claim right after the launch refresh still gets its pass", async () => {
  const answers = { ...everything, lantern_device: { data: null, error: { code: "P0001", message: "too soon" } } };
  const { status, body } = await claim({ jws: await signed(yearly()), dev: DEV }, answers);
  equal(status, 200, "status");
  equal(typeof body.pass, "string", "pass");
});

Deno.test("a claim that leaves the account free answers no pass and takes no device place", async () => {
  const free = { ...everything, lantern_state: { data: [{ tier: "free", until: null }], error: null } };
  const { status, body, calls } = await claim({ jws: await signed(yearly()), dev: DEV }, free);
  equal({ status, body }, { status: 200, body: { pass: null } }, "answer");
  equal(calls.map((c) => c.fn), ["apple_claim", "lantern_state"], "calls");
});

Deno.test("a refunded purchase passes its revocation on", async () => {
  const refunded = yearly({ revocationDate: NOW - 3600_000, revocationReason: 0 });
  const { calls } = await claim({ jws: await signed(refunded), dev: DEV });
  equal(calls[0].args.p_revoked, new Date(NOW - 3600_000).toISOString(), "revoked");
});

Deno.test("forged, foreign-rooted, OID-less or expired transactions are refused before anything is written", async () => {
  const attacker = await appleLikeChain();
  const forged = (await signed(yearly())).replace(/\.[^.]+$/, `.${"A".repeat(86)}`);
  const noOid = await appleLikeChain({ leaf: { appleOid: null } });
  const expired = await appleLikeChain({ leaf: { notAfter: NOW - DAY } });
  const cases: [string, string, Chain][] = [
    ["forged signature", forged, chain],
    ["another root", await signed(yearly(), attacker), chain],
    ["missing Apple OID", await signed(yearly(), noOid), noOid],
    ["expired certificate", await signed(yearly({ signedDate: NOW - 2 * DAY }), expired), expired],
  ];
  for (const [what, jws, from] of cases) {
    const { status, body, calls } = await claim({ jws, dev: DEV }, everything, { roots: () => Promise.resolve([from.rootDer]) });
    equal({ status, body }, { status: 400, body: { error: "bad transaction" } }, what);
    equal(calls.length, 0, `${what}: nothing written`);
  }
});

Deno.test("another app's purchase, an unknown product or a mismatched type is refused", async () => {
  const wrongBundle = await claim({ jws: await signed(yearly({ bundleId: "com.someone.else" })), dev: DEV });
  equal({ status: wrongBundle.status, body: wrongBundle.body }, { status: 400, body: { error: "wrong app" } }, "wrong bundle");
  const unknown = await claim({ jws: await signed(yearly({ productId: "backroom.lantern.forever" })), dev: DEV });
  equal(unknown.status, 400, "unknown product");
  const keepAsSub = await claim({ jws: await signed(yearly({ productId: "backroom.lantern.keep" })), dev: DEV });
  equal(keepAsSub.status, 400, "lifetime product sold as a subscription");
  const subNoExpiry = await claim({ jws: await signed(yearly({ expiresDate: undefined })), dev: DEV });
  equal(subNoExpiry.status, 400, "subscription without an expiry");
  for (const r of [wrongBundle, unknown, keepAsSub, subNoExpiry]) equal(r.calls.length, 0, "nothing written");
});

Deno.test("someone else's purchase is refused", async () => {
  for (const token of [OTHER_USER, undefined, ""]) {
    const { status, body, calls } = await claim({ jws: await signed(yearly({ appAccountToken: token })), dev: DEV });
    equal({ status, body }, { status: 403, body: { error: "not your purchase" } }, `token ${token}`);
    equal(calls.length, 0, "nothing written");
  }
});

Deno.test("sandbox purchases count only while the sandbox switch is on", async () => {
  const sandbox = await signed(yearly({ environment: "Sandbox" }));
  const off = await claim({ jws: sandbox, dev: DEV }, everything, { acceptSandbox: false });
  equal({ status: off.status, body: off.body }, { status: 403, body: { error: "environment not accepted" } }, "sandbox off");
  equal(off.calls.length, 0, "nothing written");
  const on = await claim({ jws: sandbox, dev: DEV });
  equal(on.status, 200, "sandbox on");
  equal(on.calls[0].args.p_environment, "Sandbox", "environment recorded");
  const xcode = await claim({ jws: await signed(yearly({ environment: "Xcode" })), dev: DEV });
  equal(xcode.status, 403, "Xcode environment");
});

Deno.test("a purchase that belongs to another account is refused", async () => {
  const { status, body, calls } = await claim({ jws: await signed(yearly()), dev: DEV }, { apple_claim: { data: "other_account", error: null } });
  equal({ status, body }, { status: 409, body: { error: "this purchase belongs to another account" } }, "other account");
  equal(calls.map((c) => c.fn), ["apple_claim"], "no pass");
});

Deno.test("a server notification pasted in as a transaction is refused", async () => {
  const notice = {
    notificationType: "SUBSCRIBED",
    notificationUUID: "6b1c2a43-6b4d-4d7a-9a3a-0c7c1f0e5d21",
    data: { bundleId: BUNDLE_ID, environment: "Production", signedTransactionInfo: await signed(yearly()) },
    signedDate: NOW - 60_000,
  };
  const { status, calls } = await claim({ jws: await signed(notice), dev: DEV });
  equal(status, 400, "notification as transaction");
  equal(calls.length, 0, "nothing written");
});

Deno.test("bad requests, huge bodies and database errors", async () => {
  equal((await claim("{")).status, 400, "bad JSON");
  equal((await claim({ dev: DEV })).status, 400, "no jws");
  equal((await claim({ jws: 5, dev: DEV })).status, 400, "jws not a string");
  equal((await claim({ jws: await signed(yearly()), dev: "ABC" })).status, 400, "bad dev");
  const huge = await claim({ jws: "x".repeat(70 * 1024), dev: DEV });
  equal(huge.status, 413, "huge body");
  equal(huge.calls.length, 0, "nothing written");
  const signedOut = await claim({ jws: await signed(yearly()), dev: DEV }, everything, { user: () => Promise.resolve(null) });
  equal(signedOut.status, 401, "signed out");
  const failing = await claim({ jws: await signed(yearly()), dev: DEV }, {
    apple_claim: { data: null, error: { code: "XX000", message: SECRET_LOOKING } },
  });
  equal(failing.status, 500, "claim error");
  equal(JSON.stringify(failing.body).includes(SECRET_LOOKING), false, "no echo");
  const odd = await claim({ jws: await signed(yearly()), dev: DEV }, { apple_claim: { data: "maybe", error: null } });
  equal(odd.status, 500, "unexpected claim answer");
});
