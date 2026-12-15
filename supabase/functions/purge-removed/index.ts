import { adminRpc } from "../_shared/lantern.ts";
import { deleteObjects } from "../_shared/r2.ts";
import { handle, serviceBearer } from "./handler.ts";

const env = (name: string) => Deno.env.get(name) ?? "";

Deno.serve((req) => {
  const bearer = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  return handle(req, {
    isService: () => serviceBearer(bearer, [env("PURGE_SECRET"), env("SUPABASE_SERVICE_ROLE_KEY")], adminRpc),
    rpc: adminRpc,
    deleteObjects: (keys) => deleteObjects(keys),
  });
});
