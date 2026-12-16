import type { SupabaseClient } from "npm:@supabase/supabase-js@2.45.4";
import { adminClient, discardTrack, headObjectSize, userClient } from "../_shared/r2.ts";
import { adminRpc } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";
import { gateFromEnv, guarded } from "../_shared/attest-gate.ts";

const gate = gateFromEnv(adminRpc);

Deno.serve((incoming) => guarded(incoming, "finish-upload", gate, (req) => {
  let caller: SupabaseClient | undefined;
  const db = () => caller ??= userClient(req);
  return handle(req, {
    user: async () => (await db().auth.getUser()).data.user,
    track: async (trackId) =>
      await db().from("tracks").select("id, r2_key, bytes, uploaded").eq("id", trackId).maybeSingle(),
    objectSize: headObjectSize,
    discard: discardTrack,
    rpc: adminRpc,
    markUploaded: async (trackId) =>
      await adminClient().from("tracks").update({ uploaded: true }).eq("id", trackId).select("id"),
  });
}));
