const TOLERANCE_SECONDS = 300;
const encoder = new TextEncoder();

export type StripeEvent = { id: string; type: string; created: number; data: { object: unknown } };

type Invoice = {
  amount_paid: number;
  lines?: { data: { price?: { recurring?: { interval: string } | null } | null }[] };
};
type CheckoutSession = { mode: string; amount_total: number | null; payment_status?: string };
type Charge = { id: string; amount_refunded: number };

type Kind = "monthly" | "yearly" | "lifetime" | "refund";
type Sale = { kind: Kind; grossCents: number; chargeId?: string };

function hex(buffer: ArrayBuffer): string {
  return [...new Uint8Array(buffer)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function constantTimeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

export async function signatureValid(raw: string, header: string, secret: string, nowSeconds: number): Promise<boolean> {
  let timestamp: string | undefined;
  const signatures: string[] = [];
  for (const part of header.split(",")) {
    const [name, value] = part.trim().split("=");
    if (name === "t") timestamp = value;
    if (name === "v1" && value) signatures.push(value);
  }
  if (!timestamp || !/^\d+$/.test(timestamp) || signatures.length === 0) return false;
  if (Math.abs(nowSeconds - Number(timestamp)) > TOLERANCE_SECONDS) return false;
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const mac = await crypto.subtle.sign("HMAC", key, encoder.encode(`${timestamp}.${raw}`));
  const expected = hex(mac);
  return signatures.some((sig) => constantTimeEqual(sig, expected));
}

export function sale(event: StripeEvent): Sale | "ignored" | "malformed" {
  switch (event.type) {
    case "invoice.paid": {
      const invoice = event.data.object as Invoice;
      const interval = invoice.lines?.data[0]?.price?.recurring?.interval;
      const kind: Kind | null = interval === "month" ? "monthly" : interval === "year" ? "yearly" : null;
      if (!kind) return "ignored";
      return typeof invoice.amount_paid === "number"
        ? { kind, grossCents: invoice.amount_paid }
        : "malformed";
    }
    case "checkout.session.completed":
    case "checkout.session.async_payment_succeeded": {
      const session = event.data.object as CheckoutSession;
      if (session.mode !== "payment" || session.payment_status !== "paid") return "ignored";
      return typeof session.amount_total === "number"
        ? { kind: "lifetime", grossCents: session.amount_total }
        : "malformed";
    }
    case "charge.refunded": {
      const charge = event.data.object as Charge;
      return typeof charge.id === "string" && charge.id !== "" && Number.isSafeInteger(charge.amount_refunded)
        ? { kind: "refund", grossCents: -charge.amount_refunded, chargeId: charge.id }
        : "malformed";
    }
    default:
      return "ignored";
  }
}
