import { cors, json } from "../_shared/r2.ts";
import { transactionInfo, verifyAppleJWS } from "../_shared/apple.ts";
import { type PassDeps, parseObject, passAnswer, product, readCapped, validDevice, validNonce } from "../_shared/lantern.ts";

export const MAX_BODY = 64 * 1024;

export type ClaimDeps = PassDeps & {
  user: () => Promise<string | null>;
  roots: () => Promise<readonly Uint8Array[]>;
  bundleId: string;
  acceptSandbox: boolean;
};

const iso = (ms: number | null) => (ms === null ? null : new Date(ms).toISOString());

export async function handle(req: Request, deps: ClaimDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const raw = await readCapped(req, MAX_BODY);
  if (raw === null) return json({ error: "body too large" }, 413);
  const user = await deps.user();
  if (!user) return json({ error: "sign in first" }, 401);
  const body = parseObject(raw);
  if (!body) return json({ error: "bad JSON" }, 400);
  if (typeof body.jws !== "string" || body.jws === "") return json({ error: "jws required" }, 400);
  if (body.dev !== undefined && !validDevice(body.dev)) return json({ error: "dev must be 64 lowercase hex characters" }, 400);
  if (body.n !== undefined && !validNonce(body.n)) return json({ error: "bad n" }, 400);

  const checked = await verifyAppleJWS(body.jws, { roots: await deps.roots(), now: deps.now() });
  if (!checked.ok) {
    console.error("lantern-claim: refused transaction", checked.reason);
    return json({ error: "bad transaction" }, 400);
  }
  const tx = transactionInfo(checked.payload);
  if (!tx) return json({ error: "bad transaction" }, 400);
  if (tx.bundleId !== deps.bundleId) return json({ error: "wrong app" }, 400);
  const item = product(tx.productId);
  if (!item) return json({ error: "unknown product" }, 400);
  if (tx.type !== item.appleType) return json({ error: "bad transaction" }, 400);
  if (item.tier === "pro" && tx.expiresDate === null) return json({ error: "bad transaction" }, 400);
  if (tx.appAccountToken !== user) return json({ error: "not your purchase" }, 403);
  if (tx.environment === "Sandbox" ? !deps.acceptSandbox : tx.environment !== "Production") {
    return json({ error: "environment not accepted" }, 403);
  }

  const claim = await deps.rpc("apple_claim", {
    p_user: user,
    p_original: tx.originalTransactionId,
    p_transaction: tx.transactionId,
    p_product: tx.productId,
    p_tier: item.tier,
    p_environment: tx.environment,
    p_purchased: iso(tx.purchaseDate),
    p_expires: iso(tx.expiresDate),
    p_revoked: iso(tx.revocationDate),
  });
  if (claim.error) {
    console.error("apple_claim failed", claim.error.code ?? "");
    return json({ error: "could not record" }, 500);
  }
  if (claim.data === "other_account") return json({ error: "this purchase belongs to another account" }, 409);
  if (claim.data !== "ok") {
    console.error("apple_claim answered something unexpected");
    return json({ error: "could not record" }, 500);
  }
  if (body.dev === undefined) return json({ claimed: true });
  return passAnswer(deps, user, body.dev as string, { recentAskIsKnown: true, n: body.n });
}
