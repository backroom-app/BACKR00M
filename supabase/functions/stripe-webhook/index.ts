import { adminClient, json } from "../_shared/r2.ts";
import { sale, signatureValid, type StripeEvent } from "./events.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const raw = await req.text();
  const secret = Deno.env.get("STRIPE_WEBHOOK_SECRET");
  if (!secret) {
    console.error("missing secret STRIPE_WEBHOOK_SECRET");
    return json({ error: "bad signature" }, 400);
  }
  const header = req.headers.get("stripe-signature");
  if (!header || !(await signatureValid(raw, header, secret, Math.floor(Date.now() / 1000)))) {
    return json({ error: "bad signature" }, 400);
  }

  let event: StripeEvent;
  try { event = JSON.parse(raw); } catch { return json({ error: "bad JSON" }, 400); }

  const result = sale(event);
  if (result === "ignored") return json({ ok: true, ignored: true });
  if (result === "malformed") return json({ error: "bad event" }, 400);

  try {
    const admin = adminClient();
    const paidAt = new Date(event.created * 1000).toISOString();
    if (result.chargeId !== undefined) {
      const { error } = await admin.rpc("record_charge_refund", {
        p_charge: result.chargeId,
        p_refunded_cents: -result.grossCents,
        p_at: paidAt,
      });
      if (error) throw error;
      return json({ ok: true });
    }
    const { error } = await admin.from("payments").insert({
      source: "stripe",
      external_id: event.id,
      kind: result.kind,
      gross_cents: result.grossCents,
      fee_cents: 0,
      paid_at: paidAt,
    });
    if (error?.code === "23505") return json({ ok: true });
    if (error) throw error;
    return json({ ok: true });
  } catch (e) {
    console.error(e);
    return json({ error: "could not record" }, 500);
  }
});
