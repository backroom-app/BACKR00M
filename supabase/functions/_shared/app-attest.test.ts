import { assertEquals } from "jsr:@std/assert@1";
import { appAttestRoot } from "./app-attest-root.ts";
import { type AttestEnvironment, decodeBase64, sha256, verifyAssertion, verifyAttestation } from "./app-attest.ts";
import { decodeCbor } from "./cbor.ts";
import { SAMPLE_APP_ID, SAMPLE_ASSERTION, SAMPLE_DEVELOPMENT, SAMPLE_PRODUCTION } from "./app-attest-samples.ts";

const SAMPLE_TIME = Date.UTC(2024, 5, 1);
const both: AttestEnvironment[] = ["production", "development"];

const bytes = (b64: string) => decodeBase64(b64, 1 << 20)!;
const hashOf = async (b64: string) => await sha256(bytes(b64));

async function attest(sample: typeof SAMPLE_DEVELOPMENT, change: Partial<Parameters<typeof verifyAttestation>[0]> = {}) {
  return await verifyAttestation({
    attestation: bytes(sample.attestation),
    keyId: sample.keyId,
    clientDataHash: await hashOf(sample.challenge),
    appIds: { [SAMPLE_APP_ID]: both },
    root: await appAttestRoot(),
    now: SAMPLE_TIME,
    ...change,
  });
}

Deno.test("the pinned root matches its fingerprint", async () => {
  assertEquals((await appAttestRoot())?.length, 549);
  assertEquals(await appAttestRoot("AAAA"), null);
});

Deno.test("cbor reads Apple's attestation and refuses trailing bytes", () => {
  const raw = bytes(SAMPLE_PRODUCTION.attestation);
  assertEquals(decodeCbor(raw) instanceof Map, true);
  assertEquals(decodeCbor(new Uint8Array([...raw, 0])), undefined);
  assertEquals(decodeCbor(new Uint8Array([0x9f, 0xff])), undefined);
});

Deno.test("real Apple attestations pass with their environment", async () => {
  const dev = await attest(SAMPLE_DEVELOPMENT);
  assertEquals(dev.ok && dev.environment, "development");
  assertEquals(dev.ok && dev.publicKey.length, 65);
  const prod = await attest(SAMPLE_PRODUCTION);
  assertEquals(prod.ok && prod.environment, "production");
  assertEquals(prod.ok && prod.appId, SAMPLE_APP_ID);
});

Deno.test("a development key is refused where only production is allowed", async () => {
  const only = { [SAMPLE_APP_ID]: ["production"] as AttestEnvironment[] };
  assertEquals(await attest(SAMPLE_DEVELOPMENT, { appIds: only }), { ok: false, reason: "environment" });
  assertEquals((await attest(SAMPLE_PRODUCTION, { appIds: only })).ok, true);
});

Deno.test("another app's attestation is refused", async () => {
  const other = { "LZ47QLAB4J.backroom.backroom.backroom": both };
  assertEquals(await attest(SAMPLE_PRODUCTION, { appIds: other }), { ok: false, reason: "app id" });
});

Deno.test("an attestation for another challenge is refused", async () => {
  const wrong = await sha256(new TextEncoder().encode("some other challenge"));
  assertEquals(await attest(SAMPLE_PRODUCTION, { clientDataHash: wrong }), { ok: false, reason: "nonce" });
});

Deno.test("an attestation sent with another key id is refused", async () => {
  assertEquals(await attest(SAMPLE_PRODUCTION, { keyId: SAMPLE_DEVELOPMENT.keyId }), { ok: false, reason: "key id" });
});

Deno.test("an attestation not from Apple's root is refused", async () => {
  const fake = bytes(SAMPLE_ASSERTION.publicKeySpki);
  assertEquals((await attest(SAMPLE_PRODUCTION, { root: fake })).ok, false);
  assertEquals(await attest(SAMPLE_PRODUCTION, { root: null }), { ok: false, reason: "root" });
});

Deno.test("an attestation is refused after its certificate ends", async () => {
  assertEquals(await attest(SAMPLE_PRODUCTION, { now: Date.UTC(2030, 0, 1) }), { ok: false, reason: "expired" });
});

Deno.test("a tampered attestation is refused", async () => {
  const raw = bytes(SAMPLE_PRODUCTION.attestation);
  const tampered = raw.slice();
  tampered[tampered.length - 40] ^= 1;
  const result = await attest(SAMPLE_PRODUCTION, { attestation: tampered });
  assertEquals(result.ok, false);
});

const samplePoint = () => bytes(SAMPLE_ASSERTION.publicKeySpki).slice(-65);
const sampleHash = async () => await sha256(new TextEncoder().encode(SAMPLE_ASSERTION.payload));

async function assert(change: Partial<Parameters<typeof verifyAssertion>[0]> = {}) {
  return await verifyAssertion({
    assertion: bytes(SAMPLE_ASSERTION.assertion),
    publicKey: samplePoint(),
    appId: SAMPLE_APP_ID,
    clientDataHash: await sampleHash(),
    lastCounter: 0,
    ...change,
  });
}

Deno.test("a real Apple assertion passes and gives its counter", async () => {
  assertEquals(await assert(), { ok: true, counter: 1 });
});

Deno.test("a replayed assertion is refused by its counter", async () => {
  assertEquals(await assert({ lastCounter: 1 }), { ok: false, reason: "counter" });
});

Deno.test("an assertion for another request is refused", async () => {
  const other = await sha256(new TextEncoder().encode("{}"));
  assertEquals(await assert({ clientDataHash: other }), { ok: false, reason: "signature" });
});

Deno.test("an assertion from another app is refused", async () => {
  assertEquals(await assert({ appId: "LZ47QLAB4J.backroom.backroom.backroom" }), { ok: false, reason: "app id" });
});

Deno.test("an assertion signed by another key is refused", async () => {
  const pair = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign"]);
  const raw = new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey));
  assertEquals(await assert({ publicKey: raw }), { ok: false, reason: "signature" });
});
