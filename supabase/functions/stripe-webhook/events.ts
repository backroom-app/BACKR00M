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

export type Signed = { timestamp: string; signatures: string[] };

export function signatureParts(header: string | null, nowSeconds: number): Signed | null {
  if (!header) return null;
  let timestamp: string | undefined;
  const signatures: string[] = [];
  for (const part of header.split(",")) {
    const [name, value] = part.trim().split("=");
    if (name === "t") timestamp = value;
    if (name === "v1" && value) signatures.push(value);
  }
  if (!timestamp || !/^\d+$/.test(timestamp) || signatures.length === 0) return null;
  if (Math.abs(nowSeconds - Number(timestamp)) > TOLERANCE_SECONDS) return null;
  return { timestamp, signatures };
}

export async function signatureMatches(body: Uint8Array, signed: Signed, secret: string): Promise<boolean> {
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const head = encoder.encode(`${signed.timestamp}.`);
  const message = new Uint8Array(head.length + body.length);
  message.set(head);
  message.set(body, head.length);
  const expected = hex(await crypto.subtle.sign("HMAC", key, message));
  return signed.signatures.some((sig) => constantTimeEqual(sig, expected));
}

export async function signatureValid(raw: string, header: string, secret: string, nowSeconds: number): Promise<boolean> {
  const signed = signatureParts(header, nowSeconds);
  return !!signed && await signatureMatches(encoder.encode(raw), signed, secret);
}

export async function readCapped(req: Request, limit: number): Promise<Uint8Array | null> {
  const declared = Number(req.headers.get("content-length") ?? "0");
  if (!Number.isFinite(declared) || declared > limit) return null;
  if (!req.body) return new Uint8Array();
  const reader = req.body.getReader();
  const pieces: Uint8Array[] = [];
  let total = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.byteLength;
    if (total > limit) {
      await reader.cancel();
      return null;
    }
    pieces.push(value);
  }
  const body = new Uint8Array(total);
  let at = 0;
  for (const piece of pieces) {
    body.set(piece, at);
    at += piece.byteLength;
  }
  return body;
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
