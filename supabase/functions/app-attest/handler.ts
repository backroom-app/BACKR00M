import { cors, json } from "../_shared/r2.ts";
import { parseObject, readCapped } from "../_shared/body.ts";
import type { Rpc } from "../_shared/lantern.ts";
import { type AttestEnvironment, decodeBase64, MAX_ATTESTATION, sha256, verifyAttestation } from "../_shared/app-attest.ts";
import { attestClientData, challengeHash, newChallenge, postgresHex, validChallenge } from "../_shared/attest-gate.ts";

export const MAX_BODY = 32 * 1024;
export const MOST_CHALLENGES = 8;

export type AttestDeps = {
  user: () => Promise<string | null>;
  rpc: Rpc;
  root: () => Promise<Uint8Array | null>;
  appIds: Record<string, AttestEnvironment[]>;
  now: () => number;
  challenge?: () => string;
};

export async function handle(req: Request, deps: AttestDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const raw = await readCapped(req, MAX_BODY);
  if (raw === null) return json({ error: "body too large" }, 413);
  const user = await deps.user();
  if (!user) return json({ error: "sign in first" }, 401);
  const body = parseObject(raw);
  if (!body) return json({ error: "bad JSON" }, 400);
  if (body.op === "challenge") return await challenges(body, user, deps);
  if (body.op === "register") return await register(body, user, deps);
  return json({ error: "op must be challenge or register" }, 400);
}

async function challenges(body: Record<string, unknown>, user: string, deps: AttestDeps): Promise<Response> {
  const purpose = body.purpose;
  if (purpose !== "attest" && purpose !== "assert") return json({ error: "purpose must be attest or assert" }, 400);
  const count = body.count === undefined ? 1 : body.count;
  if (typeof count !== "number" || !Number.isSafeInteger(count) || count < 1 || count > MOST_CHALLENGES) {
    return json({ error: `count must be 1 to ${MOST_CHALLENGES}` }, 400);
  }
  const make = deps.challenge ?? newChallenge;
  const list = Array.from({ length: purpose === "attest" ? 1 : count }, make);
  const hashes = await Promise.all(list.map(challengeHash));
  const made = await deps.rpc("app_attest_challenges_new", { p_user: user, p_purpose: purpose, p_hashes: hashes });
  if (made.error) {
    if ((made.error.message ?? "").includes("too many")) return json({ error: "too many challenges" }, 429);
    console.error("app_attest_challenges_new failed", made.error.code ?? "");
    return json({ error: "could not make a challenge" }, 500);
  }
  return json({ challenges: list, expires_in: 600 });
}

async function register(body: Record<string, unknown>, user: string, deps: AttestDeps): Promise<Response> {
  const { key_id, attestation, challenge } = body;
  if (typeof key_id !== "string" || !validChallenge(challenge)) return json({ error: "key_id and challenge required" }, 400);
  const bytes = decodeBase64(attestation, MAX_ATTESTATION);
  if (!bytes) return json({ error: "attestation required" }, 400);
  const checked = await verifyAttestation({
    attestation: bytes,
    keyId: key_id,
    clientDataHash: await sha256(attestClientData(challenge)),
    appIds: deps.appIds,
    root: await deps.root(),
    now: deps.now(),
  });
  if (!checked.ok) {
    console.error("app-attest: refused attestation", checked.reason);
    return json({ error: "attestation refused" }, 400);
  }
  const saved = await deps.rpc("app_attest_register", {
    p_key_id: checked.keyId,
    p_public_key: postgresHex(checked.publicKey),
    p_app_id: checked.appId,
    p_environment: checked.environment,
    p_receipt: postgresHex(checked.receipt),
    p_user: user,
    p_challenge_hash: await challengeHash(challenge),
  });
  if (saved.error) {
    console.error("app_attest_register failed", saved.error.code ?? "");
    return json({ error: "could not record" }, 500);
  }
  if (saved.data === "no_challenge") return json({ error: "challenge used or expired" }, 409);
  if (saved.data !== "ok") return json({ error: "attestation refused" }, 400);
  return json({ registered: true, environment: checked.environment });
}
