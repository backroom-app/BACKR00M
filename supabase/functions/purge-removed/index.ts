import { adminRpc } from "../_shared/lantern.ts";
import { deleteObjects } from "../_shared/r2.ts";
import { handle } from "./handler.ts";

const env = (name: string) => Deno.env.get(name) ?? "";

function sameText(a: string, b: string): boolean {
  if (!a || a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

Deno.serve((req) => {
  const bearer = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  return handle(req, {
    isService: () => sameText(bearer, env("PURGE_SECRET")) || sameText(bearer, env("SUPABASE_SERVICE_ROLE_KEY")),
    rpc: adminRpc,
    deleteObjects: (keys) => deleteObjects(keys),
  });
});
