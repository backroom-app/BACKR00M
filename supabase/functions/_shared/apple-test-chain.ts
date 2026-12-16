import { OID_APPLE_INTERMEDIATE, OID_APPLE_LEAF } from "./apple.ts";

const OID_EC_PUBLIC_KEY = "1.2.840.10045.2.1";
const OID_ECDSA_SHA256 = "1.2.840.10045.4.3.2";
const OID_ECDSA_SHA384 = "1.2.840.10045.4.3.3";

function length(n: number): number[] {
  if (n < 0x80) return [n];
  const out: number[] = [];
  while (n > 0) {
    out.unshift(n & 0xff);
    n = Math.floor(n / 256);
  }
  return [0x80 | out.length, ...out];
}

export function element(tag: number, ...content: Uint8Array[]): Uint8Array {
  const size = content.reduce((n, c) => n + c.length, 0);
  const out = new Uint8Array([tag, ...length(size), ...new Uint8Array(size)]);
  let at = out.length - size;
  for (const c of content) {
    out.set(c, at);
    at += c.length;
  }
  return out;
}

export const sequence = (...content: Uint8Array[]) => element(0x30, ...content);

export function oid(dotted: string): Uint8Array {
  const [a, b, ...rest] = dotted.split(".").map(Number);
  const bytes: number[] = [];
  for (const n of [a * 40 + b, ...rest]) {
    const part = [n & 0x7f];
    let v = Math.floor(n / 128);
    while (v > 0) {
      part.unshift(0x80 | (v & 0x7f));
      v = Math.floor(v / 128);
    }
    bytes.push(...part);
  }
  return element(0x06, new Uint8Array(bytes));
}

function integer(bytes: Uint8Array): Uint8Array {
  let start = 0;
  while (start < bytes.length - 1 && bytes[start] === 0) start++;
  const v = bytes.subarray(start);
  return element(0x02, v[0] & 0x80 ? new Uint8Array([0, ...v]) : v);
}

const smallInteger = (n: number) => integer(new Uint8Array([n]));

function name(common: string): Uint8Array {
  return sequence(element(0x31, sequence(oid("2.5.4.3"), element(0x0c, new TextEncoder().encode(common)))));
}

function time(ms: number): Uint8Array {
  const d = new Date(ms);
  const two = (n: number) => String(n).padStart(2, "0");
  const rest = `${two(d.getUTCMonth() + 1)}${two(d.getUTCDate())}${two(d.getUTCHours())}${two(d.getUTCMinutes())}${
    two(d.getUTCSeconds())
  }Z`;
  const year = d.getUTCFullYear();
  return year >= 1950 && year < 2050
    ? element(0x17, new TextEncoder().encode(`${two(year % 100)}${rest}`))
    : element(0x18, new TextEncoder().encode(`${year}${rest}`));
}

function extension(id: string, critical: boolean, value: Uint8Array): Uint8Array {
  return sequence(oid(id), ...(critical ? [element(0x01, new Uint8Array([0xff]))] : []), element(0x04, value));
}

export function derSignature(raw: Uint8Array): Uint8Array {
  const half = raw.length / 2;
  return sequence(integer(raw.subarray(0, half)), integer(raw.subarray(half)));
}

export type Party = { name: string; keys: CryptoKeyPair; curve: "P-256" | "P-384" };

export async function party(name: string, curve: "P-256" | "P-384" = "P-384"): Promise<Party> {
  const keys = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: curve }, true, ["sign", "verify"]);
  return { name, keys, curve };
}

export type IssueOptions = {
  subject: Party;
  issuer: Party;
  ca?: boolean;
  appleOid?: string | null;
  notBefore?: number;
  notAfter?: number;
  hash?: "SHA-256" | "SHA-384";
  issuerName?: string;
  serial?: number;
  validity?: Uint8Array;
  extensions?: { id: string; value: Uint8Array }[];
};

export const DEFAULT_NOT_BEFORE = Date.UTC(2025, 0, 1);
export const DEFAULT_NOT_AFTER = Date.UTC(2030, 0, 1);

export async function issue(o: IssueOptions): Promise<Uint8Array> {
  const hash = o.hash ?? "SHA-384";
  const algorithm = sequence(oid(hash === "SHA-256" ? OID_ECDSA_SHA256 : OID_ECDSA_SHA384));
  const spki = new Uint8Array(await crypto.subtle.exportKey("spki", o.subject.keys.publicKey));
  const exts: Uint8Array[] = [];
  if (o.ca) {
    exts.push(extension("2.5.29.19", true, sequence(element(0x01, new Uint8Array([0xff])))));
    exts.push(extension("2.5.29.15", true, element(0x03, new Uint8Array([1, 0x06]))));
  } else {
    exts.push(extension("2.5.29.19", true, sequence()));
    exts.push(extension("2.5.29.15", true, element(0x03, new Uint8Array([7, 0x80]))));
  }
  if (o.appleOid) exts.push(extension(o.appleOid, false, element(0x05)));
  for (const e of o.extensions ?? []) exts.push(extension(e.id, false, e.value));
  const tbs = sequence(
    element(0xa0, smallInteger(2)),
    smallInteger(o.serial ?? 7),
    algorithm,
    name(o.issuerName ?? o.issuer.name),
    o.validity ?? sequence(time(o.notBefore ?? DEFAULT_NOT_BEFORE), time(o.notAfter ?? DEFAULT_NOT_AFTER)),
    name(o.subject.name),
    spki,
    element(0xa3, sequence(...exts)),
  );
  const raw = new Uint8Array(
    await crypto.subtle.sign({ name: "ECDSA", hash }, o.issuer.keys.privateKey, tbs.slice().buffer as ArrayBuffer),
  );
  return sequence(tbs, algorithm, element(0x03, new Uint8Array([0, ...derSignature(raw)])));
}

export type Chain = {
  root: Party;
  mid: Party;
  leaf: Party;
  rootDer: Uint8Array;
  midDer: Uint8Array;
  leafDer: Uint8Array;
};

export async function appleLikeChain(overrides: {
  leaf?: Partial<IssueOptions>;
  mid?: Partial<IssueOptions>;
} = {}): Promise<Chain> {
  const root = await party("Test Root CA - G3");
  const mid = await party("Test Worldwide Developer Relations CA");
  const leaf = await party("Test Store Receipt Signing", "P-256");
  const rootDer = await issue({ subject: root, issuer: root, ca: true, serial: 1 });
  const midDer = await issue({ subject: mid, issuer: root, ca: true, appleOid: OID_APPLE_INTERMEDIATE, serial: 2, ...overrides.mid });
  const leafDer = await issue({ subject: leaf, issuer: mid, appleOid: OID_APPLE_LEAF, serial: 3, ...overrides.leaf });
  return { root, mid, leaf, rootDer, midDer, leafDer };
}

function b64(bytes: Uint8Array): string {
  let text = "";
  for (const b of bytes) text += String.fromCharCode(b);
  return btoa(text);
}

export function base64url(bytes: Uint8Array): string {
  return b64(bytes).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

export async function signJWS(
  chain: Chain,
  payload: unknown,
  options: { alg?: string; x5c?: Uint8Array[]; key?: CryptoKey; header?: Record<string, unknown> } = {},
): Promise<string> {
  const header = {
    alg: options.alg ?? "ES256",
    x5c: (options.x5c ?? [chain.leafDer, chain.midDer, chain.rootDer]).map(b64),
    ...options.header,
  };
  const head = base64url(new TextEncoder().encode(JSON.stringify(header)));
  const body = base64url(new TextEncoder().encode(JSON.stringify(payload)));
  const signature = new Uint8Array(
    await crypto.subtle.sign(
      { name: "ECDSA", hash: "SHA-256" },
      options.key ?? chain.leaf.keys.privateKey,
      new TextEncoder().encode(`${head}.${body}`),
    ),
  );
  return `${head}.${body}.${base64url(signature)}`;
}
