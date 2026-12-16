export const OID_APPLE_LEAF = "1.2.840.113635.100.6.11.1";
export const OID_APPLE_INTERMEDIATE = "1.2.840.113635.100.6.2.1";

const OID_EC_PUBLIC_KEY = "1.2.840.10045.2.1";
const OID_ECDSA_SHA256 = "1.2.840.10045.4.3.2";
const OID_ECDSA_SHA384 = "1.2.840.10045.4.3.3";
const OID_BASIC_CONSTRAINTS = "2.5.29.19";
const OID_KEY_USAGE = "2.5.29.15";
const CURVES: Record<string, "P-256" | "P-384"> = {
  "1.2.840.10045.3.1.7": "P-256",
  "1.3.132.0.34": "P-384",
};
const MAX_JWS = 256 * 1024;
const MAX_HEADER = 16 * 1024;

const buffer = (bytes: Uint8Array): ArrayBuffer => bytes.slice().buffer as ArrayBuffer;

export type Checked = { ok: true; payload: Record<string, unknown> } | { ok: false; reason: string };

export type Cert = {
  tbs: Uint8Array;
  signatureAlgorithm: string;
  signature: Uint8Array;
  issuer: Uint8Array;
  subject: Uint8Array;
  notBefore: number;
  notAfter: number;
  spki: Uint8Array;
  curve: "P-256" | "P-384" | null;
  extensions: Map<string, Uint8Array>;
};

export type Tlv = { tag: number; value: Uint8Array; all: Uint8Array; next: number };

export function tlv(buf: Uint8Array, at: number, end = buf.length): Tlv | null {
  if (at + 2 > end) return null;
  const tag = buf[at];
  if ((tag & 0x1f) === 0x1f) return null;
  let length = buf[at + 1];
  let p = at + 2;
  if (length & 0x80) {
    const n = length & 0x7f;
    if (n === 0 || n > 3 || p + n > end || buf[p] === 0) return null;
    length = 0;
    for (let i = 0; i < n; i++) length = length * 256 + buf[p + i];
    if (length < 0x80) return null;
    p += n;
  }
  if (p + length > end) return null;
  return { tag, value: buf.subarray(p, p + length), all: buf.subarray(at, p + length), next: p + length };
}

export function children(value: Uint8Array): Tlv[] | null {
  const out: Tlv[] = [];
  let at = 0;
  while (at < value.length) {
    const node = tlv(value, at);
    if (!node) return null;
    out.push(node);
    at = node.next;
  }
  return out;
}

export function single(bytes: Uint8Array, tag: number): Tlv | null {
  const node = tlv(bytes, 0);
  return node && node.tag === tag && node.next === bytes.length ? node : null;
}

function oid(value: Uint8Array): string | null {
  if (value.length === 0 || value[value.length - 1] & 0x80) return null;
  const parts: number[] = [];
  let n = 0;
  for (let i = 0; i < value.length; i++) {
    if (n === 0 && value[i] === 0x80) return null;
    n = n * 128 + (value[i] & 0x7f);
    if (n > Number.MAX_SAFE_INTEGER / 256) return null;
    if (!(value[i] & 0x80)) {
      parts.push(n);
      n = 0;
    }
  }
  const first = parts[0] < 40 ? 0 : parts[0] < 80 ? 1 : 2;
  return [first, parts[0] - first * 40, ...parts.slice(1)].join(".");
}

function time(node: Tlv): number | null {
  if (node.value.length > 15) return null;
  const text = String.fromCharCode(...node.value);
  const m = node.tag === 0x17
    ? /^(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})Z$/.exec(text)
    : node.tag === 0x18
    ? /^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})Z$/.exec(text)
    : null;
  if (!m) return null;
  let year = Number(m[1]);
  if (node.tag === 0x17) year += year >= 50 ? 1900 : 2000;
  const [month, day, hour, minute, second] = m.slice(2).map(Number);
  if (month < 1 || month > 12 || day < 1 || day > 31 || hour > 23 || minute > 59 || second > 59) return null;
  return Date.UTC(year, month - 1, day, hour, minute, second);
}

function algorithm(node: Tlv): string | null {
  if (node.tag !== 0x30) return null;
  const parts = children(node.value);
  if (!parts || parts.length !== 1 || parts[0].tag !== 0x06) return null;
  return oid(parts[0].value);
}

function publicKeyCurve(spki: Tlv): "P-256" | "P-384" | null {
  const parts = children(spki.value);
  if (!parts || parts.length !== 2 || parts[0].tag !== 0x30 || parts[1].tag !== 0x03) return null;
  const alg = children(parts[0].value);
  if (!alg || alg.length !== 2 || alg[0].tag !== 0x06 || alg[1].tag !== 0x06) return null;
  if (oid(alg[0].value) !== OID_EC_PUBLIC_KEY) return null;
  const curve = oid(alg[1].value);
  return curve !== null && Object.hasOwn(CURVES, curve) ? CURVES[curve] : null;
}

function extensions(node: Tlv): Map<string, Uint8Array> | null {
  const wrapper = single(node.value, 0x30);
  if (!wrapper) return null;
  const list = children(wrapper.value);
  if (!list || list.length === 0) return null;
  const out = new Map<string, Uint8Array>();
  for (const ext of list) {
    if (ext.tag !== 0x30) return null;
    const parts = children(ext.value);
    if (!parts || parts.length < 2 || parts.length > 3 || parts[0].tag !== 0x06) return null;
    const id = oid(parts[0].value);
    if (id === null || out.has(id)) return null;
    if (parts.length === 3 && (parts[1].tag !== 0x01 || parts[1].value.length !== 1)) return null;
    const value = parts[parts.length - 1];
    if (value.tag !== 0x04) return null;
    out.set(id, value.value);
  }
  return out;
}

export function parseCert(der: Uint8Array): Cert | null {
  const top = single(der, 0x30);
  if (!top) return null;
  const outer = children(top.value);
  if (!outer || outer.length !== 3 || outer[0].tag !== 0x30 || outer[2].tag !== 0x03) return null;
  const signatureAlgorithm = algorithm(outer[1]);
  const sigBits = outer[2].value;
  if (!signatureAlgorithm || sigBits.length < 2 || sigBits[0] !== 0) return null;
  const tbs = children(outer[0].value);
  if (!tbs || tbs.length < 7 || tbs[0].tag !== 0xa0) return null;
  const version = single(tbs[0].value, 0x02);
  if (!version || version.value.length !== 1 || version.value[0] !== 2) return null;
  const [, serial, innerAlg, issuer, validity, subject, spki, ...rest] = tbs;
  if (serial.tag !== 0x02 || issuer.tag !== 0x30 || validity.tag !== 0x30 || subject.tag !== 0x30 || spki.tag !== 0x30) {
    return null;
  }
  if (innerAlg.all.length !== outer[1].all.length || !innerAlg.all.every((b, i) => b === outer[1].all[i])) return null;
  const times = children(validity.value);
  if (!times || times.length !== 2) return null;
  const notBefore = time(times[0]);
  const notAfter = time(times[1]);
  if (notBefore === null || notAfter === null) return null;
  let ext: Map<string, Uint8Array> | null = new Map();
  let seen = 0;
  for (const node of rest) {
    const order = node.tag === 0x81 || node.tag === 0xa1 ? 1 : node.tag === 0x82 || node.tag === 0xa2 ? 2 : node.tag === 0xa3 ? 3 : 0;
    if (order <= seen) return null;
    seen = order;
    if (order === 3) ext = extensions(node);
    if (!ext) return null;
  }
  return {
    tbs: outer[0].all,
    signatureAlgorithm,
    signature: sigBits.subarray(1),
    issuer: issuer.all,
    subject: subject.all,
    notBefore,
    notAfter,
    spki: spki.all,
    curve: publicKeyCurve(spki),
    extensions: ext,
  };
}

function equalBytes(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a[i] ^ b[i];
  return diff === 0;
}

export function rawSignature(der: Uint8Array, size: number): Uint8Array | null {
  const seq = single(der, 0x30);
  if (!seq) return null;
  const parts = children(seq.value);
  if (!parts || parts.length !== 2) return null;
  const out = new Uint8Array(size * 2);
  for (let i = 0; i < 2; i++) {
    const part = parts[i];
    if (part.tag !== 0x02 || part.value.length === 0 || part.value[0] & 0x80) return null;
    let v = part.value;
    if (v.length > 1 && v[0] === 0 && !(v[1] & 0x80)) return null;
    if (v[0] === 0) v = v.subarray(1);
    if (v.length > size) return null;
    out.set(v, i * size + size - v.length);
  }
  return out;
}

async function ecKey(cert: Cert): Promise<CryptoKey | null> {
  if (!cert.curve) return null;
  try {
    return await crypto.subtle.importKey("spki", buffer(cert.spki), { name: "ECDSA", namedCurve: cert.curve }, false, ["verify"]);
  } catch {
    return null;
  }
}

export async function signedBy(child: Cert, parent: Cert): Promise<boolean> {
  if (!equalBytes(child.issuer, parent.subject)) return false;
  const hash = child.signatureAlgorithm === OID_ECDSA_SHA256
    ? "SHA-256"
    : child.signatureAlgorithm === OID_ECDSA_SHA384
    ? "SHA-384"
    : null;
  const key = await ecKey(parent);
  if (!hash || !key) return false;
  const raw = rawSignature(child.signature, parent.curve === "P-256" ? 32 : 48);
  if (!raw) return false;
  try {
    return await crypto.subtle.verify({ name: "ECDSA", hash }, key, buffer(raw), buffer(child.tbs));
  } catch {
    return false;
  }
}

export function isCertificateAuthority(cert: Cert): boolean {
  const value = cert.extensions.get(OID_BASIC_CONSTRAINTS);
  if (!value) return false;
  const seq = single(value, 0x30);
  const parts = seq ? children(seq.value) : null;
  if (!parts || parts.length === 0 || parts[0].tag !== 0x01) return false;
  if (parts[0].value.length !== 1 || parts[0].value[0] !== 0xff) return false;
  const usage = cert.extensions.get(OID_KEY_USAGE);
  if (!usage) return true;
  const bits = single(usage, 0x03);
  return !!bits && bits.value.length >= 2 && (bits.value[1] & 0x04) !== 0;
}

function decodeBase64(text: string, url: boolean): Uint8Array | null {
  if (url ? !/^[A-Za-z0-9_-]+$/.test(text) : !/^[A-Za-z0-9+/]+={0,2}$/.test(text)) return null;
  if (!url && text.length % 4 !== 0) return null;
  if (url && text.length % 4 === 1) return null;
  const b64 = url ? text.replace(/-/g, "+").replace(/_/g, "/") + "===".slice((text.length + 3) % 4) : text;
  try {
    const bin = atob(b64);
    const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  } catch {
    return null;
  }
}

function jsonObject(bytes: Uint8Array | null): Record<string, unknown> | null {
  if (!bytes) return null;
  try {
    const value = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(bytes));
    return value !== null && typeof value === "object" && !Array.isArray(value) ? value : null;
  } catch {
    return null;
  }
}

const fail = (reason: string): Checked => ({ ok: false, reason });

export async function verifyAppleJWS(
  jws: unknown,
  options: { roots: readonly Uint8Array[]; now: number },
): Promise<Checked> {
  try {
    return await check(jws, options);
  } catch {
    return fail("error");
  }
}

async function check(jws: unknown, options: { roots: readonly Uint8Array[]; now: number }): Promise<Checked> {
  if (typeof jws !== "string" || jws.length === 0 || jws.length > MAX_JWS) return fail("size");
  const parts = jws.split(".");
  if (parts.length !== 3) return fail("shape");
  const [h, p, s] = parts;
  if (h.length > MAX_HEADER) return fail("header");
  const header = jsonObject(decodeBase64(h, true));
  if (!header) return fail("header");
  if (header.alg !== "ES256") return fail("alg");
  if (Object.hasOwn(header, "crit")) return fail("crit");
  const x5c = header.x5c;
  if (!Array.isArray(x5c) || x5c.length !== 3 || !x5c.every((c) => typeof c === "string")) return fail("x5c");
  const ders = x5c.map((c: string) => decodeBase64(c, false));
  if (ders.some((d) => d === null)) return fail("x5c");
  const [leafDer, midDer, rootDer] = ders as Uint8Array[];
  if (!options.roots.some((root) => root.length > 0 && equalBytes(root, rootDer))) return fail("root");
  const leaf = parseCert(leafDer);
  const mid = parseCert(midDer);
  const root = parseCert(rootDer);
  if (!leaf || !mid || !root) return fail("cert");
  if (!(await signedBy(mid, root))) return fail("chain");
  if (!(await signedBy(leaf, mid))) return fail("chain");
  if (!mid.extensions.has(OID_APPLE_INTERMEDIATE)) return fail("intermediate oid");
  if (!leaf.extensions.has(OID_APPLE_LEAF)) return fail("leaf oid");
  if (!isCertificateAuthority(mid)) return fail("intermediate not a CA");
  if (leaf.curve !== "P-256") return fail("leaf key");
  const signature = decodeBase64(s, true);
  if (!signature || signature.length !== 64) return fail("signature");
  const key = await ecKey(leaf);
  if (!key) return fail("leaf key");
  let valid = false;
  try {
    valid = await crypto.subtle.verify(
      { name: "ECDSA", hash: "SHA-256" },
      key,
      buffer(signature),
      buffer(new TextEncoder().encode(`${h}.${p}`)),
    );
  } catch {
    valid = false;
  }
  if (!valid) return fail("signature");
  const payload = jsonObject(decodeBase64(p, true));
  if (!payload) return fail("payload");
  const signedDate = payload.signedDate;
  if (typeof signedDate !== "number" || !Number.isFinite(signedDate)) return fail("signedDate");
  for (const cert of [leaf, mid, root]) {
    for (const t of [signedDate, options.now]) {
      if (t < cert.notBefore || t > cert.notAfter) return fail("expired");
    }
  }
  return { ok: true, payload };
}

export type AppleTransaction = {
  bundleId: string;
  productId: string;
  transactionId: string;
  originalTransactionId: string;
  environment: string;
  type: string;
  purchaseDate: number;
  expiresDate: number | null;
  revocationDate: number | null;
  appAccountToken: string | null;
  price: number | null;
  currency: string | null;
  signedDate: number;
};

const ID = /^[0-9A-Za-z_.-]{1,64}$/;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

const time64 = (v: unknown): v is number => typeof v === "number" && Number.isSafeInteger(v) && v > 0;

export function uuid(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const lower = value.toLowerCase();
  return UUID.test(lower) ? lower : null;
}

export function transactionInfo(payload: Record<string, unknown>): AppleTransaction | null {
  const {
    bundleId,
    productId,
    transactionId,
    originalTransactionId,
    environment,
    type,
    purchaseDate,
    expiresDate,
    revocationDate,
    appAccountToken,
    price,
    currency,
    signedDate,
  } = payload;
  if (typeof bundleId !== "string" || bundleId === "" || typeof productId !== "string" || productId === "") return null;
  if (typeof transactionId !== "string" || !ID.test(transactionId)) return null;
  if (typeof originalTransactionId !== "string" || !ID.test(originalTransactionId)) return null;
  if (typeof environment !== "string" || typeof type !== "string") return null;
  if (!time64(purchaseDate) || !time64(signedDate)) return null;
  if (expiresDate !== undefined && expiresDate !== null && !time64(expiresDate)) return null;
  if (revocationDate !== undefined && revocationDate !== null && !time64(revocationDate)) return null;
  let token: string | null = null;
  if (appAccountToken !== undefined && appAccountToken !== null && appAccountToken !== "") {
    token = uuid(appAccountToken);
    if (!token) return null;
  }
  return {
    bundleId,
    productId,
    transactionId,
    originalTransactionId,
    environment,
    type,
    purchaseDate,
    expiresDate: time64(expiresDate) ? expiresDate : null,
    revocationDate: time64(revocationDate) ? revocationDate : null,
    appAccountToken: token,
    price: typeof price === "number" && Number.isSafeInteger(price) && price >= 0 ? price : null,
    currency: typeof currency === "string" && /^[A-Z]{3}$/.test(currency) ? currency : null,
    signedDate,
  };
}
