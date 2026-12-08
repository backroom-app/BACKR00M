import { json } from "../_shared/r2.ts";
import { transactionInfo, uuid, verifyAppleJWS } from "../_shared/apple.ts";
import { parseObject, product, readCapped, type Rpc } from "../_shared/lantern.ts";

export const MAX_BODY = 256 * 1024;
export const MAX_AGE_MS = 7 * 86400_000;
export const MAX_AHEAD_MS = 5 * 60_000;

export type NoticeDeps = {
  rpc: Rpc;
  roots: () => Promise<readonly Uint8Array[]>;
  now: () => number;
  bundleId: string;
  acceptSandbox: boolean;
};

const KIND = /^[A-Z0-9_]{1,64}$/;
const iso = (ms: number | null) => (ms === null ? null : new Date(ms).toISOString());
const ignored = () => json({ ok: true, ignored: true });
const badSignature = () => json({ error: "bad signature" }, 400);
const badNotice = () => json({ error: "bad notification" }, 400);

export async function handle(req: Request, deps: NoticeDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const raw = await readCapped(req, MAX_BODY);
  if (raw === null) return json({ error: "body too large" }, 413);
  const body = parseObject(raw);
  if (!body || typeof body.signedPayload !== "string") return json({ error: "signedPayload required" }, 400);

  const now = deps.now();
  const roots = await deps.roots();
  const outer = await verifyAppleJWS(body.signedPayload, { roots, now });
  if (!outer.ok) {
    console.error("apple-notifications: refused payload", outer.reason);
    return badSignature();
  }
  const notice = outer.payload;
  const signedDate = notice.signedDate as number;
  if (signedDate < now - MAX_AGE_MS || signedDate > now + MAX_AHEAD_MS) return json({ error: "stale notification" }, 400);
  const id = uuid(notice.notificationUUID);
  const kind = notice.notificationType;
  const subtype = notice.subtype;
  if (!id || typeof kind !== "string" || !KIND.test(kind)) return badNotice();
  if (subtype !== undefined && subtype !== null && (typeof subtype !== "string" || !KIND.test(subtype))) return badNotice();

  const data = notice.data;
  if (data === null || typeof data !== "object" || Array.isArray(data)) return ignored();
  const info = data as Record<string, unknown>;
  if (info.bundleId !== deps.bundleId) return ignored();
  if (info.environment !== "Production" && !(info.environment === "Sandbox" && deps.acceptSandbox)) return ignored();
  if (typeof info.signedTransactionInfo !== "string") return ignored();

  const signedTx = await verifyAppleJWS(info.signedTransactionInfo, { roots, now });
  if (!signedTx.ok) {
    console.error("apple-notifications: refused transaction", signedTx.reason);
    return badSignature();
  }
  const tx = transactionInfo(signedTx.payload);
  if (!tx || tx.bundleId !== deps.bundleId || tx.environment !== info.environment) return badNotice();

  let graceEnds: number | null = null;
  if (info.signedRenewalInfo !== undefined && info.signedRenewalInfo !== null) {
    const renewal = await verifyAppleJWS(info.signedRenewalInfo, { roots, now });
    if (!renewal.ok) {
      console.error("apple-notifications: refused renewal info", renewal.reason);
      return badSignature();
    }
    if (renewal.payload.originalTransactionId !== tx.originalTransactionId) return badNotice();
    if (renewal.payload.environment !== undefined && renewal.payload.environment !== tx.environment) return badNotice();
    const grace = renewal.payload.gracePeriodExpiresDate;
    if (typeof grace === "number" && Number.isSafeInteger(grace) && grace > 0) graceEnds = grace;
  }

  const item = product(tx.productId);
  if (!item) return ignored();

  let expires = tx.expiresDate;
  if (
    kind === "DID_FAIL_TO_RENEW" && subtype === "GRACE_PERIOD" && graceEnds !== null &&
    (expires === null || graceEnds > expires)
  ) {
    expires = graceEnds;
  }

  const result = await deps.rpc("apple_notice", {
    p_uuid: id,
    p_kind: kind,
    p_subtype: typeof subtype === "string" ? subtype : null,
    p_original: tx.originalTransactionId,
    p_transaction: tx.transactionId,
    p_product: tx.productId,
    p_tier: item.tier,
    p_environment: tx.environment,
    p_expires: iso(expires),
    p_revoked: iso(tx.revocationDate),
    p_token: tx.appAccountToken,
    p_price_cents: tx.price === null ? null : Math.round(tx.price / 10),
    p_currency: tx.currency,
  });
  if (result.error || typeof result.data !== "string") {
    console.error("apple_notice failed", result.error?.code ?? "");
    return json({ error: "could not record" }, 500);
  }
  return json({ ok: true });
}
