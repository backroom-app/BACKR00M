import { json } from "../_shared/r2.ts";
import { readCappedBytes } from "../_shared/body.ts";
import { sale, signatureMatches, signatureParts, type StripeEvent } from "./events.ts";

export const MAX_BODY = 1024 * 1024;

export type DbError = { code?: string; message?: string };

export type PaymentRow = {
  source: "stripe";
  external_id: string;
  kind: string;
  gross_cents: number;
  fee_cents: number;
  paid_at: string;
};

export type WebhookDeps = {
  secret: string | undefined;
  nowSeconds: number;
  refund: (charge: string, refundedCents: number, at: string) => Promise<DbError | null>;
  insertPayment: (row: PaymentRow) => Promise<DbError | null>;
};

export async function handle(req: Request, deps: WebhookDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const secret = deps.secret;
  if (!secret) {
    console.error("missing secret STRIPE_WEBHOOK_SECRET");
    return json({ error: "bad signature" }, 400);
  }
  const signed = signatureParts(req.headers.get("stripe-signature"), deps.nowSeconds);
  if (!signed) return json({ error: "bad signature" }, 400);
  const body = await readCappedBytes(req, MAX_BODY);
  if (!body) return json({ error: "too large" }, 413);
  if (!(await signatureMatches(body, signed, secret))) return json({ error: "bad signature" }, 400);

  let event: StripeEvent;
  try { event = JSON.parse(new TextDecoder().decode(body)); } catch { return json({ error: "bad JSON" }, 400); }

  const result = sale(event);
  if (result === "ignored") return json({ ok: true, ignored: true });
  if (result === "malformed") return json({ error: "bad event" }, 400);

  const paidAt = new Date(event.created * 1000).toISOString();
  try {
    return await record(event, result.kind, result.grossCents, result.chargeId, paidAt, deps);
  } catch (e) {
    return failed(e as DbError);
  }
}

async function record(
  event: StripeEvent,
  kind: string,
  grossCents: number,
  chargeId: string | undefined,
  paidAt: string,
  deps: WebhookDeps,
): Promise<Response> {
  if (chargeId !== undefined) {
    const error = await deps.refund(chargeId, -grossCents, paidAt);
    if (error) return failed(error);
    return json({ ok: true });
  }
  const error = await deps.insertPayment({
    source: "stripe",
    external_id: event.id,
    kind,
    gross_cents: grossCents,
    fee_cents: 0,
    paid_at: paidAt,
  });
  if (error?.code === "23505") return json({ ok: true });
  if (error) return failed(error);
  return json({ ok: true });
}

function failed(error: DbError): Response {
  console.error("could not record", error?.code ?? "unknown");
  return json({ error: "could not record" }, 500);
}
