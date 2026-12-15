import { apnsHost, type ApnsKey, apnsKey, apnsToken } from "../_shared/apns.ts";
import { adminRpc, BUNDLE_ID } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";

const env = (name: string) => Deno.env.get(name) ?? "";
const keyLoad: Promise<ApnsKey | null> = apnsKey(env("APNS_KEY"), env("APNS_KEY_ID"), env("APNS_TEAM_ID"));
let token: { value: string; made: number } | null = null;

function sameText(a: string, b: string): boolean {
  if (!a || a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

Deno.serve(async (req) => {
  const key = await keyLoad;
  const bearer = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  return handle(req, {
    isService: () => sameText(bearer, env("SEND_PUSH_SECRET")) || sameText(bearer, env("SUPABASE_SERVICE_ROLE_KEY")),
    rpc: adminRpc,
    ready: () => key !== null,
    send: async (device, sandbox, payload) => {
      const now = Date.now() / 1000;
      if (!token || now - token.made > 45 * 60) token = { value: await apnsToken(key!, now), made: now };
      const res = await fetch(`${apnsHost(sandbox)}/3/device/${device}`, {
        method: "POST",
        headers: {
          authorization: `bearer ${token.value}`,
          "apns-topic": env("APNS_TOPIC") || BUNDLE_ID,
          "apns-push-type": "alert",
          "apns-priority": "10",
          "content-type": "application/json",
        },
        body: payload,
        signal: AbortSignal.timeout(10_000),
      });
      let reason: string | null = null;
      if (res.status !== 200) {
        try {
          reason = (await res.json()).reason ?? null;
        } catch {
          reason = null;
        }
      } else {
        await res.body?.cancel();
      }
      return { status: res.status, reason };
    },
  });
});
