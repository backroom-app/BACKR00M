import { adminClient, json, userClient } from "./r2.ts";

export const BUNDLE_ID = "backroom.backroom.backroom";
export const PLACEHOLDER_PUBLIC_KEY = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
export const PASS_SECONDS = 7 * 86400;
export const GRACE_SECONDS = 3 * 86400;

export type Tier = "free" | "pro" | "lifetime";
export type PaidTier = "pro" | "lifetime";
export type ProductKind = "monthly" | "yearly" | "lifetime";
export type Product = { tier: PaidTier; kind: ProductKind; appleType: string };

const SUBSCRIPTION = "Auto-Renewable Subscription";
const ONE_TIME = "Non-Consumable";

export const PRODUCTS: Readonly<Record<string, Product>> = Object.freeze({
  "backroom.lantern.month": { tier: "pro", kind: "monthly", appleType: SUBSCRIPTION },
  "backroom.lantern.year": { tier: "pro", kind: "yearly", appleType: SUBSCRIPTION },
  "backroom.lantern.keep": { tier: "lifetime", kind: "lifetime", appleType: ONE_TIME },
});

const FEATURES: Readonly<Record<Tier, readonly string[]>> = Object.freeze({
  free: [],
  pro: ["x"],
  lifetime: ["x"],
});

export function product(id: unknown): Product | null {
  return typeof id === "string" && Object.hasOwn(PRODUCTS, id) ? PRODUCTS[id] : null;
}

export function features(tier: Tier): string[] {
  return [...FEATURES[tier]];
}

export function bundleId(env: (name: string) => string | undefined): string {
  const value = env("APPLE_BUNDLE_ID")?.trim();
  return value ? value : BUNDLE_ID;
}

export function acceptsSandbox(env: (name: string) => string | undefined): boolean {
  return env("APPLE_ACCEPT_SANDBOX")?.trim() !== "0";
}

const DEVICE = /^[0-9a-f]{64}$/;
const USER = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

export function validDevice(value: unknown): value is string {
  return typeof value === "string" && DEVICE.test(value);
}

export function base64url(bytes: Uint8Array): string {
  let text = "";
  for (const b of bytes) text += String.fromCharCode(b);
  return btoa(text).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function fromBase64(text: string): Uint8Array | null {
  if (!/^[A-Za-z0-9+/]+={0,2}$/.test(text) || text.length % 4 !== 0) return null;
  try {
    return Uint8Array.from(atob(text), (c) => c.charCodeAt(0));
  } catch {
    return null;
  }
}

export type PassPayload = { v: 1; sub: string; dev: string; f: string[]; iat: number; exp: number };

export function passPayload(input: {
  sub: string;
  dev: string;
  tier: Tier;
  until: string | null;
  now: number;
}): PassPayload | null {
  if (input.tier !== "pro" && input.tier !== "lifetime") return null;
  const sub = input.sub.toLowerCase();
  if (!USER.test(sub) || !validDevice(input.dev)) return null;
  const iat = Math.floor(input.now / 1000);
  let exp = iat + PASS_SECONDS;
  if (input.tier === "pro") {
    const end = input.until === null ? NaN : Date.parse(input.until);
    if (!Number.isFinite(end)) return null;
    exp = Math.min(exp, Math.floor(end / 1000) + GRACE_SECONDS);
  }
  if (!(exp > iat)) return null;
  return { v: 1, sub, dev: input.dev, f: features(input.tier), iat, exp };
}

export async function signPass(payload: PassPayload, key: CryptoKey): Promise<string> {
  const bytes = new TextEncoder().encode(
    JSON.stringify({ v: payload.v, sub: payload.sub, dev: payload.dev, f: payload.f, iat: payload.iat, exp: payload.exp }),
  );
  const signature = new Uint8Array(await crypto.subtle.sign("Ed25519", key, buffer(bytes)));
  return `${base64url(bytes)}.${base64url(signature)}`;
}

const buffer = (bytes: Uint8Array): ArrayBuffer => bytes.slice().buffer as ArrayBuffer;

const PKCS8_ED25519 = [0x30, 0x2e, 0x02, 0x01, 0x00, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x04, 0x22, 0x04, 0x20];

export type PassKey = { key: CryptoKey } | { problem: string };

export async function passKey(secret: string | undefined, publicKey: string | null): Promise<PassKey> {
  if (!secret || secret.trim() === "") return { problem: "LANTERN_SIGNING_KEY is not set" };
  if (publicKey === null) return { problem: "lantern.pub is missing from the deploy" };
  const pub = fromBase64(publicKey.trim());
  if (!pub || pub.length !== 32) return { problem: "lantern.pub is not a 32-byte base64 key" };
  if (publicKey.trim() === PLACEHOLDER_PUBLIC_KEY || pub.every((b) => b === 0)) {
    return { problem: "lantern.pub still holds the placeholder; run scripts/lantern-key.sh" };
  }
  const der = fromBase64(secret.trim());
  if (!der || der.length !== 48 || !PKCS8_ED25519.every((b, i) => der[i] === b)) {
    return { problem: "LANTERN_SIGNING_KEY is not a base64 Ed25519 PKCS8 key" };
  }
  try {
    const key = await crypto.subtle.importKey("pkcs8", buffer(der), "Ed25519", false, ["sign"]);
    const check = await crypto.subtle.importKey("raw", buffer(pub), "Ed25519", false, ["verify"]);
    const probe = new TextEncoder().encode("lantern key pair check");
    const signature = await crypto.subtle.sign("Ed25519", key, buffer(probe));
    if (!(await crypto.subtle.verify("Ed25519", check, signature, buffer(probe)))) {
      return { problem: "LANTERN_SIGNING_KEY does not match lantern.pub" };
    }
    return { key };
  } catch {
    return { problem: "LANTERN_SIGNING_KEY could not be loaded" };
  }
}

export type RpcError = { message?: string; code?: string };
export type RpcResult = { data: unknown; error: RpcError | null };
export type Rpc = (fn: string, args: Record<string, unknown>) => Promise<RpcResult>;

export type PassDeps = {
  rpc: Rpc;
  key: () => Promise<PassKey>;
  now: () => number;
};

const tooSoon = (error: RpcError) => typeof error.message === "string" && error.message.includes("too soon");

export async function passAnswer(
  deps: PassDeps,
  user: string,
  dev: string,
  recentAskIsKnown = false,
): Promise<Response> {
  const device = await deps.rpc("lantern_device", { p_user: user, p_device: dev });
  if (device.error) {
    if (!(recentAskIsKnown && tooSoon(device.error))) {
      if (tooSoon(device.error)) return json({ error: "too soon" }, 429);
      console.error("lantern_device failed", device.error.code ?? "");
      return json({ error: "could not check" }, 500);
    }
  } else if (device.data !== true) {
    return json({ error: "too many devices" }, 409);
  }
  const state = await deps.rpc("lantern_state", { p_user: user });
  if (state.error) {
    console.error("lantern_state failed", state.error.code ?? "");
    return json({ error: "could not check" }, 500);
  }
  const row = (Array.isArray(state.data) ? state.data[0] : state.data) as { tier?: unknown; until?: unknown } | null;
  const tier = row?.tier;
  if (tier !== "pro" && tier !== "lifetime") return json({ pass: null });
  const payload = passPayload({
    sub: user,
    dev,
    tier,
    until: typeof row?.until === "string" ? row.until : null,
    now: deps.now(),
  });
  if (!payload) return json({ pass: null });
  const loaded = await deps.key();
  if (!("key" in loaded)) {
    console.error(`lantern: ${loaded.problem}`);
    return json({ error: "not configured" }, 500);
  }
  return json({ pass: await signPass(payload, loaded.key) });
}

export async function readCapped(req: Request, max: number): Promise<string | null> {
  const declared = req.headers.get("content-length");
  if (declared !== null && (!/^\d+$/.test(declared) || Number(declared) > max)) return null;
  if (!req.body) return "";
  const reader = req.body.getReader();
  const chunks: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > max) {
      await reader.cancel().catch(() => {});
      return null;
    }
    chunks.push(value);
  }
  const all = new Uint8Array(size);
  let at = 0;
  for (const chunk of chunks) {
    all.set(chunk, at);
    at += chunk.byteLength;
  }
  return new TextDecoder().decode(all);
}

export function parseObject(raw: string): Record<string, unknown> | null {
  try {
    const value = JSON.parse(raw);
    return value !== null && typeof value === "object" && !Array.isArray(value) ? value : null;
  } catch {
    return null;
  }
}

export async function callerId(req: Request): Promise<string | null> {
  try {
    const { data } = await userClient(req).auth.getUser();
    const id = data.user?.id?.toLowerCase();
    return id && USER.test(id) ? id : null;
  } catch {
    return null;
  }
}

export const adminRpc: Rpc = async (fn, args) => {
  try {
    const { data, error } = await adminClient().rpc(fn, args);
    return { data, error: error ? { message: error.message, code: error.code } : null };
  } catch {
    return { data: null, error: { message: "server misconfigured" } };
  }
};

let publicKeyText: Promise<string | null> | null = null;
let loadedKey: { secret: string; publicKey: string | null; result: Promise<PassKey> } | null = null;

export async function envPassKey(): Promise<PassKey> {
  publicKeyText ??= Deno.readTextFile(new URL("./lantern.pub", import.meta.url)).then((t) => t.trim(), () => null);
  const publicKey = await publicKeyText;
  const secret = Deno.env.get("LANTERN_SIGNING_KEY") ?? "";
  if (!loadedKey || loadedKey.secret !== secret || loadedKey.publicKey !== publicKey) {
    loadedKey = { secret, publicKey, result: passKey(secret, publicKey) };
  }
  return loadedKey.result;
}
