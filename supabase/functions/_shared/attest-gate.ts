import { type AttestEnvironment, decodeBase64, MAX_ASSERTION, sameBytes, sha256, verifyAssertion } from "./app-attest.ts";
import { readCappedBytes } from "./body.ts";
import { json } from "./r2.ts";
import type { Rpc } from "./lantern.ts";

export type AttestMode = "off" | "log" | "enforce";
export type Purpose = "sign-upload" | "finish-upload" | "sign-play" | "lantern" | "lantern-claim";

export const VERSION = "backroom-app-attest-v1";
export const MAX_GATED_BODY = 64 * 1024;
export const HEADER_KEY = "x-backroom-attest-key";
export const HEADER_CHALLENGE = "x-backroom-attest-challenge";
export const HEADER_ASSERTION = "x-backroom-attest-assertion";
export const HEADER_DEV = "x-backroom-attest-dev";
export const RELEASE_APP_ID = "LZ47QLAB4J.backroom.backroom.backroom";

const CHALLENGE = /^[A-Za-z0-9_-]{43}$/;
const APP_ID = /^[A-Z0-9]{10}\.[A-Za-z0-9.-]{1,180}$/;

export function attestMode(env: (name: string) => string | undefined): AttestMode {
  const value = env("APP_ATTEST_MODE")?.trim();
  return value === "log" || value === "enforce" ? value : "off";
}

export function attestAppIds(env: (name: string) => string | undefined): Record<string, AttestEnvironment[]> {
  const out: Record<string, AttestEnvironment[]> = {};
  const raw = env("APP_ATTEST_APP_IDS")?.trim();
  for (const entry of (raw ? raw : `${RELEASE_APP_ID}:production`).split(",")) {
    const [id, kind, ...rest] = entry.trim().split(":");
    if (rest.length > 0 || !APP_ID.test(id ?? "") || (kind !== "production" && kind !== "development")) continue;
    out[id] = [...(out[id] ?? []), kind];
  }
  return out;
}

export function devToken(env: (name: string) => string | undefined): string | null {
  const value = env("APP_ATTEST_DEV_TOKEN")?.trim();
  return value && value.length >= 32 ? value : null;
}

export function validChallenge(value: unknown): value is string {
  return typeof value === "string" && CHALLENGE.test(value);
}

export function newChallenge(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  let text = "";
  for (const b of bytes) text += String.fromCharCode(b);
  return btoa(text).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

export const hex = (bytes: Uint8Array) => [...bytes].map((b) => b.toString(16).padStart(2, "0")).join("");

export async function challengeHash(challenge: string): Promise<string> {
  return hex(await sha256(new TextEncoder().encode(challenge)));
}

export function attestClientData(challenge: string): Uint8Array {
  return new TextEncoder().encode(`${VERSION}\nattest\n${challenge}`);
}

export async function assertClientData(purpose: string, challenge: string, body: Uint8Array): Promise<Uint8Array> {
  return new TextEncoder().encode(`${VERSION}\nassert\n${purpose}\n${challenge}\n${hex(await sha256(body))}`);
}

export type Outcome =
  | "ok"
  | "dev"
  | "missing"
  | "unknown key"
  | "no challenge"
  | "replayed"
  | "bad assertion"
  | "could not check";

export type GateDeps = {
  mode: AttestMode;
  rpc: Rpc;
  devToken: string | null;
};

export async function checkRequest(headers: Headers, body: Uint8Array, purpose: Purpose, deps: GateDeps): Promise<Outcome> {
  const dev = headers.get(HEADER_DEV);
  if (dev !== null && deps.devToken !== null) {
    const enc = new TextEncoder();
    if (sameBytes(enc.encode(dev), enc.encode(deps.devToken))) return "dev";
  }
  const keyId = headers.get(HEADER_KEY);
  const challenge = headers.get(HEADER_CHALLENGE);
  const assertion = decodeBase64(headers.get(HEADER_ASSERTION), MAX_ASSERTION);
  if (!keyId || !validChallenge(challenge) || !assertion) return "missing";
  const key = await deps.rpc("app_attest_key", { p_key_id: keyId });
  if (key.error) {
    console.error("app_attest_key failed", key.error.code ?? "");
    return "could not check";
  }
  const row = (Array.isArray(key.data) ? key.data[0] : key.data) as
    | { public_key?: unknown; app_id?: unknown; counter?: unknown }
    | null
    | undefined;
  const publicKey = postgresBytes(row?.public_key);
  if (!row || !publicKey || typeof row.app_id !== "string") return "unknown key";
  const counter = Number(row.counter);
  if (!Number.isSafeInteger(counter) || counter < 0) return "could not check";
  const checked = await verifyAssertion({
    assertion,
    publicKey,
    appId: row.app_id,
    clientDataHash: await sha256(await assertClientData(purpose, challenge, body)),
    lastCounter: counter,
  });
  if (!checked.ok) return checked.reason === "counter" ? "replayed" : "bad assertion";
  const used = await deps.rpc("app_attest_use", {
    p_key_id: keyId,
    p_counter: checked.counter,
    p_challenge_hash: await challengeHash(challenge),
  });
  if (used.error) {
    console.error("app_attest_use failed", used.error.code ?? "");
    return "could not check";
  }
  switch (used.data) {
    case "ok":
      return "ok";
    case "replayed":
      return "replayed";
    case "no_challenge":
      return "no challenge";
    case "unknown_key":
      return "unknown key";
    default:
      return "could not check";
  }
}

export function sharedPlay(body: Uint8Array): boolean {
  try {
    const value = JSON.parse(new TextDecoder().decode(body));
    return typeof value?.share_token === "string" && value.share_token !== "";
  } catch {
    return false;
  }
}

export function postgresBytes(value: unknown): Uint8Array | null {
  if (typeof value !== "string" || !/^\\x([0-9a-f]{2})*$/.test(value)) return null;
  const out = new Uint8Array((value.length - 2) / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(value.slice(2 + i * 2, 4 + i * 2), 16);
  return out;
}

export function postgresHex(bytes: Uint8Array): string {
  return `\\x${hex(bytes)}`;
}

export function refusal(outcome: Outcome): Response {
  if (outcome === "could not check") return json({ error: "could not check the app", attest: "retry" }, 503);
  const attest = outcome === "unknown key" ? "register" : outcome === "missing" ? "required" : "retry";
  return json({ error: "this request must come from the Backroom app", attest }, 403);
}

export async function guarded(
  req: Request,
  purpose: Purpose,
  deps: GateDeps,
  next: (req: Request) => Promise<Response>,
  exempt: (body: Uint8Array) => boolean = () => false,
): Promise<Response> {
  if (deps.mode === "off" || req.method === "OPTIONS") return await next(req);
  const body = await readCappedBytes(req, MAX_GATED_BODY);
  if (body === null) return json({ error: "body too large" }, 413);
  const outcome = exempt(body) ? "exempt" : await checkRequest(req.headers, body, purpose, deps);
  console.log(`app-attest ${deps.mode} ${purpose}: ${outcome}`);
  if (deps.mode === "enforce" && outcome !== "ok" && outcome !== "dev" && outcome !== "exempt") return refusal(outcome);
  return await next(
    new Request(req.url, { method: req.method, headers: req.headers, body: body.length > 0 ? (body.slice().buffer as ArrayBuffer) : undefined }),
  );
}

export function gateFromEnv(rpc: Rpc): GateDeps {
  const env = (name: string) => Deno.env.get(name);
  return { mode: attestMode(env), rpc, devToken: devToken(env) };
}

