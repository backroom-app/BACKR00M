export const RECAP_NOTICE = Object.freeze({
  title: "Your week is ready",
  body: "Your album of the week, top tracks and top artists are waiting. Tap to open your recap.",
});

export type ApnsKey = { key: CryptoKey; keyId: string; teamId: string };

const b64url = (bytes: Uint8Array) =>
  btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");

export async function apnsKey(pem: string, keyId: string, teamId: string): Promise<ApnsKey | null> {
  if (!/^[A-Z0-9]{10}$/.test(keyId) || !/^[A-Z0-9]{10}$/.test(teamId)) return null;
  const inner = pem.replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "").replace(/\s+/g, "");
  try {
    const der = Uint8Array.from(atob(inner), (c) => c.charCodeAt(0));
    const key = await crypto.subtle.importKey("pkcs8", der, { name: "ECDSA", namedCurve: "P-256" }, false, ["sign"]);
    return { key, keyId, teamId };
  } catch {
    return null;
  }
}

export async function apnsToken(k: ApnsKey, nowSeconds: number): Promise<string> {
  const enc = new TextEncoder();
  const head = b64url(enc.encode(JSON.stringify({ alg: "ES256", kid: k.keyId })));
  const claims = b64url(enc.encode(JSON.stringify({ iss: k.teamId, iat: Math.floor(nowSeconds) })));
  const signed = new Uint8Array(
    await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, k.key, enc.encode(`${head}.${claims}`)),
  );
  return `${head}.${claims}.${b64url(signed)}`;
}

export function recapPayload(notificationId: number): string {
  return JSON.stringify({
    aps: { alert: { title: RECAP_NOTICE.title, body: RECAP_NOTICE.body }, sound: "default", "thread-id": "weekly-recap" },
    kind: "recap",
    notification: notificationId,
  });
}

export function apnsHost(sandbox: boolean): string {
  return sandbox ? "https://api.sandbox.push.apple.com" : "https://api.push.apple.com";
}

export function deadToken(status: number, reason: string | null): boolean {
  return status === 410 || (status === 400 && (reason === "BadDeviceToken" || reason === "DeviceTokenNotForTopic"));
}
