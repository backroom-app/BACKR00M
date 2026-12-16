import { type Chain, derSignature, element, issue, party, sequence } from "./apple-test-chain.ts";
import { concat, encodeBase64, OID_APP_ATTEST_NONCE, sha256 } from "./app-attest.ts";

function head(major: number, n: number): Uint8Array {
  if (n < 24) return new Uint8Array([(major << 5) | n]);
  if (n < 256) return new Uint8Array([(major << 5) | 24, n]);
  if (n < 65536) return new Uint8Array([(major << 5) | 25, n >> 8, n & 0xff]);
  return new Uint8Array([(major << 5) | 26, n >>> 24, (n >> 16) & 0xff, (n >> 8) & 0xff, n & 0xff]);
}

export type CborIn = string | Uint8Array | CborIn[] | { [key: string]: CborIn };

export function encodeCbor(value: CborIn): Uint8Array {
  if (typeof value === "string") {
    const bytes = new TextEncoder().encode(value);
    return concat(head(3, bytes.length), bytes);
  }
  if (value instanceof Uint8Array) return concat(head(2, value.length), value);
  if (Array.isArray(value)) return concat(head(4, value.length), ...value.map(encodeCbor));
  const keys = Object.keys(value);
  return concat(head(5, keys.length), ...keys.flatMap((k) => [encodeCbor(k), encodeCbor(value[k])]));
}

const PRODUCTION = new Uint8Array([...new TextEncoder().encode("appattest"), 0, 0, 0, 0, 0, 0, 0]);
const DEVELOPMENT = new TextEncoder().encode("appattestdevelop");

export type TestDevice = {
  chain: Chain;
  keyId: string;
  point: Uint8Array;
  appId: string;
  counter: number;
  attest: (clientData: Uint8Array, change?: { environment?: "production" | "development"; counter?: number }) => Promise<string>;
  assert: (clientData: Uint8Array, counter?: number) => Promise<string>;
};

function counterBytes(n: number): Uint8Array {
  return new Uint8Array([n >>> 24, (n >> 16) & 0xff, (n >> 8) & 0xff, n & 0xff]);
}

export async function testDevice(appId: string): Promise<TestDevice> {
  const root = await party("Test App Attestation Root CA");
  const mid = await party("Test App Attestation CA 1");
  const cred = await party("test credential", "P-256");
  const point = new Uint8Array(await crypto.subtle.exportKey("raw", cred.keys.publicKey));
  const keyBytes = await sha256(point);
  const rpIdHash = await sha256(new TextEncoder().encode(appId));
  const rootDer = await issue({ subject: root, issuer: root, ca: true, serial: 1 });
  const midDer = await issue({ subject: mid, issuer: root, ca: true, serial: 2 });
  const device: TestDevice = {
    chain: { root, mid, leaf: cred, rootDer, midDer, leafDer: new Uint8Array() },
    keyId: encodeBase64(keyBytes),
    point,
    appId,
    counter: 0,
    attest: async (clientData, change = {}) => {
      const auth = concat(
        rpIdHash,
        new Uint8Array([0x40]),
        counterBytes(change.counter ?? 0),
        change.environment === "development" ? DEVELOPMENT : PRODUCTION,
        new Uint8Array([0, 32]),
        keyBytes,
      );
      const nonce = await sha256(concat(auth, await sha256(clientData)));
      const credDer = await issue({
        subject: cred,
        issuer: mid,
        serial: 3,
        hash: "SHA-384",
        extensions: [{ id: OID_APP_ATTEST_NONCE, value: sequence(element(0xa1, element(0x04, nonce))) }],
      });
      device.chain.leafDer = credDer;
      return encodeBase64(encodeCbor({ fmt: "apple-appattest", attStmt: { x5c: [credDer, midDer], receipt: new Uint8Array([1, 2, 3]) }, authData: auth }));
    },
    assert: async (clientData, counter) => {
      device.counter = counter ?? device.counter + 1;
      const auth = concat(rpIdHash, new Uint8Array([0x40]), counterBytes(device.counter));
      const nonce = await sha256(concat(auth, await sha256(clientData)));
      const raw = new Uint8Array(
        await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, cred.keys.privateKey, nonce.slice().buffer as ArrayBuffer),
      );
      return encodeBase64(encodeCbor({ signature: derSignature(raw), authenticatorData: auth }));
    },
  };
  return device;
}
