import { type Cert, children, isCertificateAuthority, parseCert, rawSignature, signedBy, single } from "./apple.ts";
import { type Cbor, decodeCbor, field } from "./cbor.ts";

export const OID_APP_ATTEST_NONCE = "1.2.840.113635.100.8.2";
export const MAX_ATTESTATION = 16 * 1024;
export const MAX_ASSERTION = 1024;

const AAGUID_PRODUCTION = new Uint8Array([...new TextEncoder().encode("appattest"), 0, 0, 0, 0, 0, 0, 0]);
const AAGUID_DEVELOPMENT = new TextEncoder().encode("appattestdevelop");

export type AttestEnvironment = "production" | "development";

export type Attested = {
  ok: true;
  keyId: string;
  publicKey: Uint8Array;
  appId: string;
  environment: AttestEnvironment;
  receipt: Uint8Array;
};

export type Asserted = { ok: true; counter: number };
export type Refused = { ok: false; reason: string };

const buffer = (bytes: Uint8Array): ArrayBuffer => bytes.slice().buffer as ArrayBuffer;
const refuse = (reason: string): Refused => ({ ok: false, reason });

export async function sha256(bytes: Uint8Array): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", buffer(bytes)));
}

export function concat(...parts: Uint8Array[]): Uint8Array {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let at = 0;
  for (const p of parts) {
    out.set(p, at);
    at += p.length;
  }
  return out;
}

export function sameBytes(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a[i] ^ b[i];
  return diff === 0;
}

export function decodeBase64(text: unknown, max: number): Uint8Array | null {
  if (typeof text !== "string" || text.length === 0 || text.length > Math.ceil(max / 3) * 4) return null;
  if (!/^[A-Za-z0-9+/]+={0,2}$/.test(text) || text.length % 4 !== 0) return null;
  try {
    return Uint8Array.from(atob(text), (c) => c.charCodeAt(0));
  } catch {
    return null;
  }
}

export function encodeBase64(bytes: Uint8Array): string {
  let text = "";
  for (const b of bytes) text += String.fromCharCode(b);
  return btoa(text);
}

export function keyIdBytes(keyId: unknown): Uint8Array | null {
  const bytes = decodeBase64(keyId, 32);
  return bytes && bytes.length === 32 ? bytes : null;
}

export function publicKeyPoint(cert: Cert): Uint8Array | null {
  if (cert.curve !== "P-256") return null;
  const spki = single(cert.spki, 0x30);
  const parts = spki ? children(spki.value) : null;
  if (!parts || parts.length !== 2 || parts[1].tag !== 0x03) return null;
  const bits = parts[1].value;
  if (bits.length !== 66 || bits[0] !== 0 || bits[1] !== 0x04) return null;
  return bits.slice(1);
}

function certNonce(cert: Cert): Uint8Array | null {
  const value = cert.extensions.get(OID_APP_ATTEST_NONCE);
  const seq = value ? single(value, 0x30) : null;
  const outer = seq ? children(seq.value) : null;
  if (!outer || outer.length !== 1 || outer[0].tag !== 0xa1) return null;
  const inner = single(outer[0].value, 0x04);
  return inner && inner.value.length === 32 ? inner.value : null;
}

type AuthData = { rpIdHash: Uint8Array; flags: number; counter: number; rest: Uint8Array };

function authData(bytes: Uint8Array): AuthData | null {
  if (bytes.length < 37) return null;
  const counter = ((bytes[33] << 24) >>> 0) + (bytes[34] << 16) + (bytes[35] << 8) + bytes[36];
  return { rpIdHash: bytes.subarray(0, 32), flags: bytes[32], counter, rest: bytes.subarray(37) };
}

const bytesOf = (value: Cbor | undefined): Uint8Array | null => (value instanceof Uint8Array ? value : null);

export async function verifyAttestation(input: {
  attestation: Uint8Array;
  keyId: string;
  clientDataHash: Uint8Array;
  appIds: Readonly<Record<string, AttestEnvironment[]>>;
  root: Uint8Array | null;
  now: number;
}): Promise<Attested | Refused> {
  try {
    return await attestation(input);
  } catch {
    return refuse("error");
  }
}

async function attestation(input: {
  attestation: Uint8Array;
  keyId: string;
  clientDataHash: Uint8Array;
  appIds: Readonly<Record<string, AttestEnvironment[]>>;
  root: Uint8Array | null;
  now: number;
}): Promise<Attested | Refused> {
  if (input.attestation.length === 0 || input.attestation.length > MAX_ATTESTATION) return refuse("size");
  if (input.clientDataHash.length !== 32) return refuse("client data");
  const keyId = keyIdBytes(input.keyId);
  if (!keyId) return refuse("key id");
  if (!input.root) return refuse("root");
  const top = decodeCbor(input.attestation);
  if (field(top, "fmt") !== "apple-appattest") return refuse("format");
  const statement = field(top, "attStmt");
  const x5c = field(statement, "x5c");
  const receipt = bytesOf(field(statement, "receipt"));
  const auth = bytesOf(field(top, "authData"));
  if (!Array.isArray(x5c) || x5c.length !== 2 || !receipt || !auth) return refuse("shape");
  const credDer = bytesOf(x5c[0]);
  const midDer = bytesOf(x5c[1]);
  if (!credDer || !midDer) return refuse("shape");
  const cred = parseCert(credDer);
  const mid = parseCert(midDer);
  const root = parseCert(input.root);
  if (!cred || !mid || !root) return refuse("cert");
  if (!(await signedBy(mid, root)) || !(await signedBy(cred, mid))) return refuse("chain");
  if (!isCertificateAuthority(mid)) return refuse("intermediate not a CA");
  for (const cert of [cred, mid, root]) {
    if (input.now < cert.notBefore || input.now > cert.notAfter) return refuse("expired");
  }
  const nonce = certNonce(cred);
  if (!nonce || !sameBytes(nonce, await sha256(concat(auth, input.clientDataHash)))) return refuse("nonce");
  const point = publicKeyPoint(cred);
  if (!point || !sameBytes(await sha256(point), keyId)) return refuse("key id");
  const data = authData(auth);
  if (!data) return refuse("auth data");
  let appId: string | null = null;
  for (const id of Object.keys(input.appIds)) {
    if (sameBytes(await sha256(new TextEncoder().encode(id)), data.rpIdHash)) appId = id;
  }
  if (appId === null) return refuse("app id");
  if (data.counter !== 0) return refuse("counter");
  if (data.rest.length < 18) return refuse("auth data");
  const aaguid = data.rest.subarray(0, 16);
  const environment: AttestEnvironment | null = sameBytes(aaguid, AAGUID_PRODUCTION)
    ? "production"
    : sameBytes(aaguid, AAGUID_DEVELOPMENT)
    ? "development"
    : null;
  if (!environment) return refuse("aaguid");
  if (!input.appIds[appId].includes(environment)) return refuse("environment");
  const idLength = (data.rest[16] << 8) + data.rest[17];
  const credentialId = data.rest.subarray(18, 18 + idLength);
  if (credentialId.length !== idLength || !sameBytes(credentialId, keyId)) return refuse("credential id");
  return { ok: true, keyId: input.keyId, publicKey: point, appId, environment, receipt };
}

export async function verifyAssertion(input: {
  assertion: Uint8Array;
  publicKey: Uint8Array;
  appId: string;
  clientDataHash: Uint8Array;
  lastCounter: number;
}): Promise<Asserted | Refused> {
  try {
    return await assertion(input);
  } catch {
    return refuse("error");
  }
}

async function assertion(input: {
  assertion: Uint8Array;
  publicKey: Uint8Array;
  appId: string;
  clientDataHash: Uint8Array;
  lastCounter: number;
}): Promise<Asserted | Refused> {
  if (input.assertion.length === 0 || input.assertion.length > MAX_ASSERTION) return refuse("size");
  if (input.clientDataHash.length !== 32) return refuse("client data");
  const top = decodeCbor(input.assertion);
  const signatureDer = bytesOf(field(top, "signature"));
  const auth = bytesOf(field(top, "authenticatorData"));
  if (!signatureDer || !auth) return refuse("shape");
  const data = authData(auth);
  if (!data) return refuse("auth data");
  if (!sameBytes(data.rpIdHash, await sha256(new TextEncoder().encode(input.appId)))) return refuse("app id");
  if (!(data.counter > input.lastCounter)) return refuse("counter");
  const raw = rawSignature(signatureDer, 32);
  if (!raw || input.publicKey.length !== 65) return refuse("signature");
  const key = await crypto.subtle.importKey(
    "raw",
    buffer(input.publicKey),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["verify"],
  );
  const nonce = await sha256(concat(auth, input.clientDataHash));
  const valid = await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, key, buffer(raw), buffer(nonce));
  return valid ? { ok: true, counter: data.counter } : refuse("signature");
}
