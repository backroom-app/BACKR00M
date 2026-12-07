import { json } from "../_shared/r2.ts";
import { sale, signatureValid, type StripeEvent } from "./events.ts";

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

  const raw = await req.text();
  const secret = deps.secret;
  if (!secret) {
    console.error("missing secret STRIPE_WEBHOOK_SECRET");
    return json({ error: "bad signature" }, 400);
  }
  const header = req.headers.get("stripe-signature");
  if (!header || !(await signatureValid(raw, header, secret, deps.nowSeconds))) {
    return json({ error: "bad signature" }, 400);
  }

  let event: StripeEvent;
  try { event = JSON.parse(raw); } catch { return json({ error: "bad JSON" }, 400); }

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
