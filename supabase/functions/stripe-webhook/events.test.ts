import { sale, signatureValid, type StripeEvent } from "./events.ts";

const secret = "whsec_test";

async function header(raw: string, t: number): Promise<string> {
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const mac = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(`${t}.${raw}`));
  return `t=${t},v1=${[...new Uint8Array(mac)].map((b) => b.toString(16).padStart(2, "0")).join("")}`;
}

function event(type: string, object: unknown): StripeEvent {
  return { id: "evt_1", type, created: 1_800_000_000, data: { object } };
}

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

Deno.test("a correctly signed event from now is accepted", async () => {
  const now = 1_800_000_000;
  equal(await signatureValid("{}", await header("{}", now), secret, now), true, "fresh signature");
});

Deno.test("signatures older or newer than five minutes are refused", async () => {
  const now = 1_800_000_000;
  equal(await signatureValid("{}", await header("{}", now - 301), secret, now), false, "old signature");
  equal(await signatureValid("{}", await header("{}", now + 301), secret, now), false, "future signature");
});

Deno.test("a wrong signature is refused", async () => {
  const now = 1_800_000_000;
  equal(await signatureValid("{}", await header("{\"x\":1}", now), secret, now), false, "other body");
});

Deno.test("a checkout counts as a lifetime sale only once paid", () => {
  equal(sale(event("checkout.session.completed", { mode: "payment", amount_total: 8000, payment_status: "paid" })),
    { kind: "lifetime", grossCents: 8000 }, "paid checkout");
  equal(sale(event("checkout.session.completed", { mode: "payment", amount_total: 8000, payment_status: "unpaid" })),
    "ignored", "pending checkout");
  equal(sale(event("checkout.session.async_payment_succeeded", { mode: "payment", amount_total: 8000, payment_status: "paid" })),
    { kind: "lifetime", grossCents: 8000 }, "delayed payment that went through");
  equal(sale(event("checkout.session.completed", { mode: "subscription", amount_total: 499, payment_status: "paid" })),
    "ignored", "subscription checkout");
});

Deno.test("subscription invoices and refunds", () => {
  equal(sale(event("invoice.paid", { amount_paid: 499, lines: { data: [{ price: { recurring: { interval: "month" } } }] } })),
    { kind: "monthly", grossCents: 499 }, "monthly invoice");
  equal(sale(event("charge.refunded", { id: "ch_1", amount_refunded: 250 })),
    { kind: "refund", grossCents: -250, chargeId: "ch_1" }, "refund");
  equal(sale(event("charge.refunded", { id: "", amount_refunded: 250 })), "malformed", "refund without a charge");
});
