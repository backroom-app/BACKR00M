import {
  isCertificateAuthority,
  OID_APPLE_INTERMEDIATE,
  parseCert,
  signedBy,
  transactionInfo,
  verifyAppleJWS,
} from "./apple.ts";
import { APPLE_ROOT_CA_G3_BASE64, APPLE_ROOT_CA_G3_SHA256, appleRoots } from "./apple-root-g3.ts";
import { appleLikeChain, base64url, element, issue, party, sequence, signJWS } from "./apple-test-chain.ts";

const NOW = Date.UTC(2026, 11, 7, 12);
const DAY = 86400_000;

const APPLE_WWDR_G6 =
  "MIIDFjCCApygAwIBAgIUIsGhRwp0c2nvU4YSycafPTjzbNcwCgYIKoZIzj0EAwMwZzEbMBkGA1UEAwwSQXBwbGUgUm9vdCBDQSAtIEczMSYwJAYDVQQLDB1BcHBsZSBDZXJ0aWZpY2F0aW9uIEF1dGhvcml0eTETMBEGA1UECgwKQXBwbGUgSW5jLjELMAkGA1UEBhMCVVMwHhcNMjEwMzE3MjAzNzEwWhcNMzYwMzE5MDAwMDAwWjB1MUQwQgYDVQQDDDtBcHBsZSBXb3JsZHdpZGUgRGV2ZWxvcGVyIFJlbGF0aW9ucyBDZXJ0aWZpY2F0aW9uIEF1dGhvcml0eTELMAkGA1UECwwCRzYxEzARBgNVBAoMCkFwcGxlIEluYy4xCzAJBgNVBAYTAlVTMHYwEAYHKoZIzj0CAQYFK4EEACIDYgAEbsQKC94PrlWmZXnXgtxzdVJL8T0SGYngDRGpngn3N6PT8JMEb7FDi4bBmPhCnZ3/sq6PF/cGcKXWsL5vOteRhyJ45x3ASP7cOB+aao90fcpxSv/EZFbniAbNgZGhIhpIo4H6MIH3MBIGA1UdEwEB/wQIMAYBAf8CAQAwHwYDVR0jBBgwFoAUu7DeoVgziJqkipnevr3rr9rLJKswRgYIKwYBBQUHAQEEOjA4MDYGCCsGAQUFBzABhipodHRwOi8vb2NzcC5hcHBsZS5jb20vb2NzcDAzLWFwcGxlcm9vdGNhZzMwNwYDVR0fBDAwLjAsoCqgKIYmaHR0cDovL2NybC5hcHBsZS5jb20vYXBwbGVyb290Y2FnMy5jcmwwHQYDVR0OBBYEFD8vlCNR01DJmig97bB85c+lkGKZMA4GA1UdDwEB/wQEAwIBBjAQBgoqhkiG92NkBgIBBAIFADAKBggqhkjOPQQDAwNoADBlAjBAXhSq5IyKogMCPtw490BaB677CaEGJXufQB/EqZGd6CSjiCtOnuMTbXVXmxxcxfkCMQDTSPxarZXvNrkxU3TkUMI33yzvFVVRT4wxWJC994OsdcZ4+RGNsYDyR5gmdr0nDGg=";

const der = (b64: string) => Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

async function refused(jws: unknown, roots: Uint8Array[], reason: string, what: string, now = NOW) {
  const result = await verifyAppleJWS(jws, { roots, now });
  if (result.ok) throw new Error(`${what}: was accepted`);
  equal(result.reason, reason, what);
}

const payload = (extra: Record<string, unknown> = {}) => ({ signedDate: NOW - 60_000, productId: "p", ...extra });

Deno.test("a JWS from the pinned root with Apple's OIDs verifies and gives its payload", async () => {
  const chain = await appleLikeChain();
  const result = await verifyAppleJWS(await signJWS(chain, payload()), { roots: [chain.rootDer], now: NOW });
  if (!result.ok) throw new Error(`refused: ${result.reason}`);
  equal(result.payload.productId, "p", "payload");
});

Deno.test("a flipped signature byte or a changed payload is refused", async () => {
  const chain = await appleLikeChain();
  const jws = await signJWS(chain, payload());
  const [h, p, s] = jws.split(".");
  const sig = Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - s.length % 4) % 4)), (c) => c.charCodeAt(0));
  sig[10] ^= 1;
  await refused(`${h}.${p}.${base64url(sig)}`, [chain.rootDer], "signature", "flipped signature");
  const other = base64url(new TextEncoder().encode(JSON.stringify(payload({ productId: "lifetime" }))));
  await refused(`${h}.${other}.${s}`, [chain.rootDer], "signature", "swapped payload");
});

Deno.test("a JWS signed with the attacker's own key under Apple's real certificates is refused", async () => {
  const chain = await appleLikeChain();
  const attacker = await party("attacker", "P-256");
  const jws = await signJWS(chain, payload(), { key: attacker.keys.privateKey });
  await refused(jws, [chain.rootDer], "signature", "forged signature");
});

Deno.test("a chain from another root is refused, also with the pinned root pasted on the end", async () => {
  const pinned = await appleLikeChain();
  const attacker = await appleLikeChain();
  await refused(await signJWS(attacker, payload()), [pinned.rootDer], "root", "unpinned root");
  const pasted = await signJWS(attacker, payload(), { x5c: [attacker.leafDer, attacker.midDer, pinned.rootDer] });
  await refused(pasted, [pinned.rootDer], "chain", "pinned root pasted under a foreign intermediate");
});

Deno.test("self-signed and short or long chains are refused", async () => {
  const chain = await appleLikeChain();
  const self = await party("Test Store Receipt Signing", "P-256");
  const selfDer = await issue({ subject: self, issuer: self, hash: "SHA-256" });
  const jws = await signJWS(chain, payload(), { key: self.keys.privateKey, x5c: [selfDer, chain.midDer, chain.rootDer] });
  await refused(jws, [chain.rootDer], "chain", "self-signed leaf");
  await refused(await signJWS(chain, payload(), { x5c: [chain.leafDer] }), [chain.rootDer], "x5c", "leaf only");
  await refused(
    await signJWS(chain, payload(), { x5c: [chain.leafDer, chain.midDer, chain.rootDer, chain.rootDer] }),
    [chain.rootDer],
    "x5c",
    "four certificates",
  );
  await refused(await signJWS(chain, payload(), { x5c: [chain.rootDer, chain.rootDer, chain.rootDer] }), [chain.rootDer], "intermediate oid", "root three times");
});

Deno.test("a leaf signed by the root itself, skipping the intermediate, is refused", async () => {
  const chain = await appleLikeChain();
  const leafDer = await issue({
    subject: chain.leaf,
    issuer: chain.root,
    issuerName: chain.mid.name,
    appleOid: "1.2.840.113635.100.6.11.1",
  });
  const jws = await signJWS(chain, payload(), { x5c: [leafDer, chain.midDer, chain.rootDer] });
  await refused(jws, [chain.rootDer], "chain", "leaf from the root");
});

Deno.test("a missing Apple OID on the leaf or the intermediate is refused", async () => {
  const noLeafOid = await appleLikeChain({ leaf: { appleOid: null } });
  await refused(await signJWS(noLeafOid, payload()), [noLeafOid.rootDer], "leaf oid", "leaf without 6.11.1");
  const wrongLeafOid = await appleLikeChain({ leaf: { appleOid: OID_APPLE_INTERMEDIATE } });
  await refused(await signJWS(wrongLeafOid, payload()), [wrongLeafOid.rootDer], "leaf oid", "leaf with the intermediate's OID");
  const noMidOid = await appleLikeChain({ mid: { appleOid: null } });
  await refused(await signJWS(noMidOid, payload()), [noMidOid.rootDer], "intermediate oid", "intermediate without 6.2.1");
});

Deno.test("an intermediate that is not a certificate authority is refused", async () => {
  const chain = await appleLikeChain({ mid: { ca: false } });
  await refused(await signJWS(chain, payload()), [chain.rootDer], "intermediate not a CA", "intermediate CA:false");
});

Deno.test("expired, not yet valid, or signed outside the certificate's life is refused", async () => {
  const expired = await appleLikeChain({ leaf: { notAfter: NOW - DAY } });
  await refused(await signJWS(expired, payload({ signedDate: NOW - 2 * DAY })), [expired.rootDer], "expired", "leaf expired now");
  const early = await appleLikeChain({ leaf: { notBefore: NOW + DAY } });
  await refused(await signJWS(early, payload()), [early.rootDer], "expired", "leaf not yet valid");
  const chain = await appleLikeChain({ leaf: { notBefore: NOW - DAY } });
  await refused(await signJWS(chain, payload({ signedDate: NOW - 2 * DAY })), [chain.rootDer], "expired", "signed before the leaf existed");
  const midExpired = await appleLikeChain({ mid: { notAfter: NOW - DAY } });
  await refused(await signJWS(midExpired, payload({ signedDate: NOW - 2 * DAY })), [midExpired.rootDer], "expired", "intermediate expired");
});

Deno.test("only ES256 is accepted, and unknown critical header fields are refused", async () => {
  const chain = await appleLikeChain();
  await refused(await signJWS(chain, payload(), { alg: "none" }), [chain.rootDer], "alg", "alg none");
  await refused(await signJWS(chain, payload(), { alg: "HS256" }), [chain.rootDer], "alg", "alg HS256");
  await refused(await signJWS(chain, payload(), { alg: "ES384" }), [chain.rootDer], "alg", "alg ES384");
  await refused(await signJWS(chain, payload(), { header: { crit: ["b64"] } }), [chain.rootDer], "crit", "crit header");
  const head = base64url(new TextEncoder().encode(JSON.stringify({ alg: "none" })));
  const body = base64url(new TextEncoder().encode(JSON.stringify(payload())));
  await refused(`${head}.${body}.`, [chain.rootDer], "alg", "unsigned token");
});

Deno.test("garbage, huge and non-string inputs are refused", async () => {
  const chain = await appleLikeChain();
  for (const bad of ["", "a.b", "a.b.c.d", "...", "!!.!!.!!", "e30.e30.e30"]) {
    const result = await verifyAppleJWS(bad, { roots: [chain.rootDer], now: NOW });
    if (result.ok) throw new Error(`accepted ${bad}`);
  }
  for (const bad of [null, undefined, 42, {}, ["a"]]) {
    const result = await verifyAppleJWS(bad, { roots: [chain.rootDer], now: NOW });
    if (result.ok) throw new Error(`accepted ${JSON.stringify(bad)}`);
  }
  await refused(await signJWS(chain, payload({ pad: "x".repeat(300 * 1024) })), [chain.rootDer], "size", "huge payload");
  await refused(await signJWS(chain, payload({ signedDate: "yesterday" })), [chain.rootDer], "signedDate", "signedDate not a number");
});

Deno.test("a certificate with an oversized date field is refused, not thrown", async () => {
  const huge = element(0x17, new TextEncoder().encode("0".repeat(60 * 1024)));
  const chain = await appleLikeChain({ leaf: { validity: sequence(huge, huge) } });
  equal(parseCert(chain.leafDer), null, "oversized date parses");
  await refused(await signJWS(chain, payload()), [chain.rootDer], "header", "oversized date");
});

Deno.test("a header over 16 KB is refused before any certificate is read", async () => {
  const chain = await appleLikeChain();
  await refused(await signJWS(chain, payload(), { header: { pad: "x".repeat(16 * 1024) } }), [chain.rootDer], "header", "padded header");
  const fat = await issue({ subject: chain.mid, issuer: chain.root, ca: true, serial: 2, appleOid: OID_APPLE_INTERMEDIATE, validity: sequence(element(0x17, new Uint8Array(20 * 1024)), element(0x17, new Uint8Array(1))) });
  await refused(await signJWS(chain, payload(), { x5c: [chain.leafDer, fat, chain.rootDer] }), [chain.rootDer], "header", "fat intermediate");
  const roots = await appleRoots();
  await refused(await signJWS(chain, payload(), { x5c: [chain.leafDer, fat, roots[0]] }), roots, "header", "fat intermediate under Apple's root");
  const real = await signJWS(chain, payload({ pad: "x".repeat(100 * 1024) }), { header: { pad: "x".repeat(8 * 1024) } });
  const result = await verifyAppleJWS(real, { roots: [chain.rootDer], now: NOW });
  if (!result.ok) throw new Error(`a header of 8 KB over a real-size chain was refused: ${result.reason}`);
});

Deno.test("nothing verifies when no root is pinned", async () => {
  const chain = await appleLikeChain();
  await refused(await signJWS(chain, payload()), [], "root", "empty root list");
  await refused(await signJWS(chain, payload()), [new Uint8Array()], "root", "empty root bytes");
});

Deno.test("the pinned Apple Root CA G3 matches its published fingerprint, and a wrong pin fails closed", async () => {
  const roots = await appleRoots();
  equal(roots.length, 1, "pinned root loads");
  const root = parseCert(roots[0]);
  if (!root) throw new Error("pinned root does not parse");
  equal(root.curve, "P-384", "root key");
  equal(await appleRoots(APPLE_ROOT_CA_G3_BASE64, "0".repeat(64)), [], "fingerprint mismatch");
  equal(await appleRoots("AAAA", APPLE_ROOT_CA_G3_SHA256), [], "placeholder root");
  equal(await appleRoots("not base64!", APPLE_ROOT_CA_G3_SHA256), [], "garbage root");
});

Deno.test("Apple's real WWDR G6 intermediate is signed by the pinned root and passes the intermediate checks", async () => {
  const [rootDer] = await appleRoots();
  const root = parseCert(rootDer)!;
  const mid = parseCert(der(APPLE_WWDR_G6));
  if (!mid) throw new Error("real intermediate does not parse");
  equal(await signedBy(mid, root), true, "signed by Apple Root CA G3");
  equal(mid.extensions.has(OID_APPLE_INTERMEDIATE), true, "intermediate OID");
  equal(isCertificateAuthority(mid), true, "intermediate is a CA");
  equal(mid.curve, "P-384", "intermediate key");
  const chain = await appleLikeChain();
  equal(await signedBy(parseCert(chain.midDer)!, root), false, "test intermediate is not Apple's");
});

Deno.test("certificates with trailing bytes or a broken length do not parse", async () => {
  const chain = await appleLikeChain();
  equal(parseCert(new Uint8Array([...chain.leafDer, 0])), null, "trailing byte");
  equal(parseCert(chain.leafDer.subarray(0, chain.leafDer.length - 1)), null, "cut short");
  const broken = chain.leafDer.slice();
  broken[1] = 0x80;
  equal(parseCert(broken), null, "indefinite length");
});

Deno.test("transaction fields are checked before use", () => {
  const good = {
    bundleId: "b",
    productId: "p",
    transactionId: "2000000000000002",
    originalTransactionId: "2000000000000001",
    environment: "Production",
    type: "Non-Consumable",
    purchaseDate: NOW - DAY,
    signedDate: NOW,
    appAccountToken: "3F2B8C1E-7D4A-4E6B-9A1C-5B8E2D7F0A91",
    price: 79990,
    currency: "USD",
  };
  equal(transactionInfo(good)?.appAccountToken, "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91", "token lowercased");
  equal(transactionInfo({ ...good, appAccountToken: undefined })?.appAccountToken, null, "no token");
  equal(transactionInfo({ ...good, appAccountToken: "not-a-uuid" }), null, "bad token");
  equal(transactionInfo({ ...good, transactionId: "" }), null, "empty id");
  equal(transactionInfo({ ...good, originalTransactionId: "1; drop table" }), null, "odd id");
  equal(transactionInfo({ ...good, purchaseDate: "today" }), null, "bad date");
  equal(transactionInfo({ ...good, expiresDate: -1 }), null, "negative expiry");
  equal(transactionInfo({ ...good, price: -5 })?.price, null, "negative price dropped");
  equal(transactionInfo({ ...good, currency: "usd" })?.currency, null, "odd currency dropped");
});
