import { adminClient } from "../_shared/r2.ts";
import { handle } from "./handler.ts";

Deno.serve((req) =>
  handle(req, {
    secret: Deno.env.get("STRIPE_WEBHOOK_SECRET"),
    nowSeconds: Math.floor(Date.now() / 1000),
    refund: async (charge, refundedCents, at) =>
      (await adminClient().rpc("record_charge_refund", {
        p_charge: charge,
        p_refunded_cents: refundedCents,
        p_at: at,
      })).error,
    insertPayment: async (row) => (await adminClient().from("payments").insert(row)).error,
  })
);
