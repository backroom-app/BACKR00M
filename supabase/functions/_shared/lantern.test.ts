import fixture from "../../../scripts/tests/lantern/server-token.json" with { type: "json" };
import {
  acceptsSandbox,
  base64url,
  BUNDLE_ID,
  bundleId,
  features,
  LANTERN_PUBLIC_KEY,
  passKey,
  passPayload,
  PLACEHOLDER_PUBLIC_KEY,
  product,
  PRODUCTS,
  readCapped,
  signPass,
  validNonce,
} from "./lantern.ts";

const PKCS8_PREFIX = "302e020100300506032b657004220420";
const USER = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91";
const DEV = "a".repeat(64);
const NOW = Date.UTC(2026, 11, 7, 12);

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

const hexBytes = (hex: string) => Uint8Array.from(hex.match(/../g)!, (h) => parseInt(h, 16));
const b64 = (bytes: Uint8Array) => btoa(String.fromCharCode(...bytes));
const unb64url = (text: string) =>
  Uint8Array.from(atob(text.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - text.length % 4) % 4)), (c) => c.charCodeAt(0));

async function keyPair(): Promise<{ secret: string; publicKey: string; verify: CryptoKey }> {
  const pair = await crypto.subtle.generateKey("Ed25519", true, ["sign", "verify"]) as CryptoKeyPair;
  const secret = b64(new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey)));
  const publicKey = b64(new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey)));
  return { secret, publicKey, verify: pair.publicKey };
}

async function loaded(secret: string, publicKey: string): Promise<CryptoKey> {
  const result = await passKey(secret, publicKey);
  if (!("key" in result)) throw new Error(`key refused: ${result.problem}`);
  return result.key;
}

Deno.test("the server rebuilds the shared test pass byte for byte", async () => {
  const secret = b64(hexBytes(PKCS8_PREFIX + fixture.test_seed_hex));
  const payload = passPayload({ sub: fixture.user, dev: fixture.device, tier: "lifetime", until: null, now: fixture.iat * 1000 });
  if (!payload) throw new Error("no payload");
  equal(payload.exp, fixture.exp, "exp is iat + 7 days");
  equal(payload.f, fixture.features, "features");
  const key = await loaded(secret, fixture.public_key);
  const token = await signPass(payload, key);
  equal(new TextDecoder().decode(unb64url(token.split(".")[0])), fixture.payload_json, "payload bytes");
  equal(token, fixture.token, "token");
  const pro = passPayload({
    sub: fixture.user,
    dev: fixture.device,
    tier: "pro",
    until: new Date((fixture.exp + 30 * 86400) * 1000).toISOString(),
    now: fixture.iat * 1000,
  })!;
  equal(await signPass(pro, key), fixture.token, "pro with a long paid period signs the same pass");
});

Deno.test("a nonce is signed last; without one the shared test pass is unchanged", async () => {
  const secret = b64(hexBytes(PKCS8_PREFIX + fixture.test_seed_hex));
  const key = await loaded(secret, fixture.public_key);
  const n = "AAECAwQFBgcICQoLDA0ODw";
  const payload = passPayload({ sub: fixture.user, dev: fixture.device, tier: "lifetime", until: null, now: fixture.iat * 1000, n });
  if (!payload) throw new Error("no payload with a nonce");
  const token = await signPass(payload, key);
  const text = new TextDecoder().decode(unb64url(token.split(".")[0]));
  equal(text, `${fixture.payload_json.slice(0, -1)},"n":"${n}"}`, "payload bytes with n");
  const plain = passPayload({ sub: fixture.user, dev: fixture.device, tier: "lifetime", until: null, now: fixture.iat * 1000 })!;
  equal(Object.hasOwn(plain, "n"), false, "no n field without a nonce");
  equal(await signPass(plain, key), fixture.token, "no nonce: the shared test pass byte for byte");
  equal(await signPass({ ...plain, n: undefined }, key), fixture.token, "an undefined nonce is left out");
  for (const bad of ["", "a".repeat(15), "a".repeat(44), "abcdefgh+ijklmnop", "a".repeat(21) + "="]) {
    equal(passPayload({ sub: USER, dev: DEV, tier: "lifetime", until: null, now: NOW, n: bad }), null, `bad nonce ${bad}`);
  }
  equal(validNonce("a".repeat(16)) && validNonce("a".repeat(43)) && validNonce("AAECAwQFBgcICQoLDA0ODw"), true, "good nonces");
  equal(validNonce("a".repeat(15)) || validNonce("a".repeat(44)) || validNonce(16) || validNonce(null), false, "bad nonces");
});

Deno.test("sandbox time gets no grace days; paid time keeps them", () => {
  const until = new Date(NOW + 2 * 86400_000).toISOString();
  const t = NOW / 1000;
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until, now: NOW, sandbox: true })!.exp, t + 2 * 86400, "sandbox end");
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until, now: NOW, sandbox: false })!.exp, t + 5 * 86400, "paid end + 3 days");
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until, now: NOW })!.exp, t + 5 * 86400, "no flag: paid");
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: new Date(NOW - 1000).toISOString(), now: NOW, sandbox: true }), null, "sandbox over");
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: new Date(NOW - 1000).toISOString(), now: NOW })!.exp, t - 1 + 3 * 86400, "paid grace");
  equal(passPayload({ sub: USER, dev: DEV, tier: "lifetime", until: null, now: NOW, sandbox: true })!.exp, t + 7 * 86400, "lifetime ignores the flag");
});

Deno.test("a signed pass verifies with the public key and fails once touched", async () => {
  const pair = await keyPair();
  const key = await loaded(pair.secret, pair.publicKey);
  const payload = passPayload({ sub: USER, dev: DEV, tier: "lifetime", until: null, now: NOW })!;
  const token = await signPass(payload, key);
  const [p, s] = token.split(".");
  equal(/^[A-Za-z0-9_-]+$/.test(p) && /^[A-Za-z0-9_-]+$/.test(s), true, "base64url without padding");
  equal(await crypto.subtle.verify("Ed25519", pair.verify, unb64url(s), unb64url(p)), true, "signature");
  const touched = unb64url(p);
  touched[5] ^= 1;
  equal(await crypto.subtle.verify("Ed25519", pair.verify, unb64url(s), touched), false, "flipped payload byte");
  const other = await keyPair();
  equal(await crypto.subtle.verify("Ed25519", other.verify, unb64url(s), unb64url(p)), false, "other key");
});

Deno.test("python's cryptography library accepts the pass and refuses a touched one", async () => {
  const dir = Deno.args[0];
  const run = await Deno.permissions.query({ name: "run", command: "python3" });
  const write = dir ? await Deno.permissions.query({ name: "write", path: dir }) : { state: "denied" };
  if (!dir || run.state !== "granted" || write.state !== "granted") {
    console.log("lantern: python cross-check skipped (run through scripts/tests/edge-functions.test.sh)");
    return;
  }
  const pair = await keyPair();
  const token = await signPass(passPayload({ sub: USER, dev: DEV, tier: "lifetime", until: null, now: NOW })!, await loaded(pair.secret, pair.publicKey));
  const [p, s] = token.split(".");
  const touched = unb64url(p);
  touched[5] ^= 1;
  await Deno.writeTextFile(`${dir}/pass.txt`, `${token}\n`);
  await Deno.writeTextFile(`${dir}/touched.txt`, `${base64url(touched)}.${s}\n`);
  await Deno.writeTextFile(`${dir}/public.txt`, `${pair.publicKey}\n`);
  const script = [
    "import sys, base64, json",
    "try:",
    "    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey",
    "    from cryptography.exceptions import InvalidSignature",
    "except ImportError:",
    "    sys.exit(3)",
    "d = lambda t: base64.urlsafe_b64decode(t + '=' * (-len(t) % 4))",
    "key = Ed25519PublicKey.from_public_bytes(base64.b64decode(open(sys.argv[3]).read().strip()))",
    "p, s = open(sys.argv[1]).read().strip().split('.')",
    "key.verify(d(s), d(p))",
    "assert json.loads(d(p))['v'] == 1",
    "p, s = open(sys.argv[2]).read().strip().split('.')",
    "try:",
    "    key.verify(d(s), d(p))",
    "    sys.exit(4)",
    "except InvalidSignature:",
    "    pass",
    "print('ok')",
  ].join("\n");
  let out: Deno.CommandOutput;
  try {
    out = await new Deno.Command("python3", {
      args: ["-I", "-c", script, `${dir}/pass.txt`, `${dir}/touched.txt`, `${dir}/public.txt`],
      stdout: "piped",
      stderr: "piped",
    }).output();
  } catch {
    console.log("lantern: python cross-check skipped (no python3)");
    return;
  }
  if (out.code === 3) {
    console.log("lantern: python cross-check skipped (python3 has no cryptography)");
    return;
  }
  equal(out.code, 0, `python verify (${new TextDecoder().decode(out.stderr).trim()})`);
  equal(new TextDecoder().decode(out.stdout).trim(), "ok", "python output");
});

Deno.test("the signing key is refused when missing, the placeholder, malformed or not the published pair", async () => {
  const pair = await keyPair();
  const other = await keyPair();
  const problem = async (secret: string | undefined, publicKey: string) => {
    const result = await passKey(secret, publicKey);
    if ("key" in result) throw new Error("accepted a bad key");
    if (pair.secret && result.problem.includes(pair.secret)) throw new Error("problem echoes the secret");
    return result.problem;
  };
  await problem(undefined, pair.publicKey);
  await problem("", pair.publicKey);
  await problem(pair.secret, PLACEHOLDER_PUBLIC_KEY);
  await problem(pair.secret, "AAAA");
  await problem(pair.secret, other.publicKey);
  await problem("not base64!", pair.publicKey);
  await problem(b64(new Uint8Array(48)), pair.publicKey);
  await problem(pair.secret.slice(0, 40), pair.publicKey);
  await loaded(` ${pair.secret}\n`, `${pair.publicKey}\n`);
});

Deno.test("the published public key is part of the code, so every deploy carries it", async () => {
  equal(/^[A-Za-z0-9+/]{43}=$/.test(LANTERN_PUBLIC_KEY), true, "lantern-pub.ts holds one 32-byte base64 key");
  const pair = await keyPair();
  const result = await passKey(pair.secret, LANTERN_PUBLIC_KEY);
  equal("key" in result, false, "a secret that is not the published pair is refused");
  if (!("key" in result) && (LANTERN_PUBLIC_KEY as string) === PLACEHOLDER_PUBLIC_KEY) {
    equal(result.problem.includes("placeholder"), true, "the placeholder is named, not a missing file");
  }
});

Deno.test("pass lifetimes: pro stops three days after the paid period, lifetime runs a week", () => {
  const iat = Math.floor(NOW / 1000);
  const soon = new Date(NOW + 2 * 86400_000).toISOString();
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: soon, now: NOW })?.exp, iat + 5 * 86400, "pro ending in 2 days");
  const later = new Date(NOW + 60 * 86400_000).toISOString();
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: later, now: NOW })?.exp, iat + 7 * 86400, "pro ending in 60 days");
  equal(passPayload({ sub: USER, dev: DEV, tier: "lifetime", until: null, now: NOW })?.exp, iat + 7 * 86400, "lifetime");
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: null, now: NOW }), null, "pro with no end");
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: "soon", now: NOW }), null, "pro with a garbage end");
  const ended = new Date(NOW - 4 * 86400_000).toISOString();
  equal(passPayload({ sub: USER, dev: DEV, tier: "pro", until: ended, now: NOW }), null, "pro ended past the grace");
  equal(passPayload({ sub: USER, dev: DEV, tier: "free", until: null, now: NOW }), null, "free");
  equal(passPayload({ sub: USER, dev: DEV.toUpperCase(), tier: "lifetime", until: null, now: NOW }), null, "uppercase device");
  equal(passPayload({ sub: "someone", dev: DEV, tier: "lifetime", until: null, now: NOW }), null, "not a user id");
  equal(passPayload({ sub: USER.toUpperCase(), dev: DEV, tier: "lifetime", until: null, now: NOW })?.sub, USER, "user id lowercased");
});

Deno.test("products, features, bundle id and sandbox switch", () => {
  equal(Object.keys(PRODUCTS).sort(), ["backroom.lantern.keep", "backroom.lantern.month", "backroom.lantern.year"], "product ids");
  equal(product("backroom.lantern.month")?.tier, "pro", "month");
  equal(product("backroom.lantern.year")?.tier, "pro", "year");
  equal(product("backroom.lantern.keep")?.tier, "lifetime", "keep");
  for (const id of ["__proto__", "constructor", "toString", "backroom.lantern", "", null, 1]) {
    equal(product(id), null, `not a product: ${String(id)}`);
  }
  equal(features("pro"), ["x"], "pro features");
  equal(features("lifetime"), ["x"], "lifetime features");
  equal(features("free"), [], "free features");
  features("pro").push("y");
  equal(features("pro"), ["x"], "features are copies");
  equal(BUNDLE_ID, "backroom.backroom.backroom", "bundle id");
  equal(bundleId(() => undefined), BUNDLE_ID, "bundle id default");
  equal(bundleId(() => " other.app "), "other.app", "bundle id override");
  equal(acceptsSandbox(() => undefined), true, "sandbox on by default");
  equal(acceptsSandbox(() => "1"), true, "sandbox on");
  equal(acceptsSandbox(() => "0"), false, "sandbox off");
});

Deno.test("request bodies over the cap are refused, also without a length header", async () => {
  const small = new Request("http://x/", { method: "POST", body: "{}" });
  equal(await readCapped(small, 10), "{}", "small body");
  const declared = new Request("http://x/", { method: "POST", body: "x".repeat(11) });
  equal(await readCapped(declared, 10), null, "declared length over the cap");
  const stream = new ReadableStream<Uint8Array>({
    start(controller) {
      for (let i = 0; i < 20; i++) controller.enqueue(new Uint8Array(1024));
      controller.close();
    },
  });
  const chunked = new Request("http://x/", { method: "POST", body: stream });
  equal(chunked.headers.get("content-length"), null, "streamed body has no length");
  equal(await readCapped(chunked, 4096), null, "streamed body over the cap");
  const lying = new Request("http://x/", { method: "POST", body: "{}", headers: { "content-length": "-1" } });
  equal(await readCapped(lying, 10), null, "bogus length header");
  equal(await readCapped(new Request("http://x/", { method: "POST" }), 10), "", "no body");
});
