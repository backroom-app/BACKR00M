export type Cbor = number | string | Uint8Array | Cbor[] | Map<Cbor, Cbor> | boolean | null;

const MAX_DEPTH = 8;
const MAX_ITEMS = 64;

class Reader {
  at = 0;
  constructor(readonly bytes: Uint8Array) {}

  byte(): number {
    if (this.at >= this.bytes.length) throw new Error("short");
    return this.bytes[this.at++];
  }

  take(n: number): Uint8Array {
    if (n < 0 || this.at + n > this.bytes.length) throw new Error("short");
    const out = this.bytes.subarray(this.at, this.at + n);
    this.at += n;
    return out;
  }

  argument(info: number): number {
    if (info < 24) return info;
    const size = info === 24 ? 1 : info === 25 ? 2 : info === 26 ? 4 : info === 27 ? 8 : 0;
    if (size === 0) throw new Error("indefinite or reserved length");
    let n = 0;
    for (const b of this.take(size)) n = n * 256 + b;
    if (!Number.isSafeInteger(n)) throw new Error("too big");
    return n;
  }

  item(depth: number): Cbor {
    if (depth > MAX_DEPTH) throw new Error("too deep");
    const head = this.byte();
    const major = head >> 5;
    const info = head & 0x1f;
    if (major === 7) {
      if (info === 20) return false;
      if (info === 21) return true;
      if (info === 22) return null;
      throw new Error("unsupported simple value");
    }
    const n = this.argument(info);
    switch (major) {
      case 0:
        return n;
      case 1:
        return -1 - n;
      case 2:
        return this.take(n).slice();
      case 3:
        return new TextDecoder("utf-8", { fatal: true }).decode(this.take(n));
      case 4: {
        if (n > MAX_ITEMS) throw new Error("too many items");
        const out: Cbor[] = [];
        for (let i = 0; i < n; i++) out.push(this.item(depth + 1));
        return out;
      }
      case 5: {
        if (n > MAX_ITEMS) throw new Error("too many items");
        const out = new Map<Cbor, Cbor>();
        for (let i = 0; i < n; i++) {
          const key = this.item(depth + 1);
          if (typeof key !== "string" && typeof key !== "number") throw new Error("bad key");
          if (out.has(key)) throw new Error("repeated key");
          out.set(key, this.item(depth + 1));
        }
        return out;
      }
      default:
        throw new Error("unsupported type");
    }
  }
}

export function decodeCbor(bytes: Uint8Array): Cbor | undefined {
  try {
    const reader = new Reader(bytes);
    const value = reader.item(0);
    return reader.at === bytes.length ? value : undefined;
  } catch {
    return undefined;
  }
}

export function field(value: Cbor | undefined, key: string): Cbor | undefined {
  return value instanceof Map ? value.get(key) : undefined;
}
