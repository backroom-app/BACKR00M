// POST { drop_id, title, artist_text?, filename, mime, bytes, duration_s? }
//  -> { track_id, upload_url, length_saved }   (presigned PUT, 10 minutes)
// The app PUTs exactly `bytes` bytes to upload_url (the URL is signed for that length), then calls finish-upload.
import type { SupabaseClient } from "npm:@supabase/supabase-js@2.45.4";
import { adminClient, discardTrack, eachLimited, presign, userClient } from "../_shared/r2.ts";
import { adminRpc } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";
import { gateFromEnv, guarded } from "../_shared/attest-gate.ts";

const gate = gateFromEnv(adminRpc);

Deno.serve((incoming) => guarded(incoming, "sign-upload", gate, (req) => {
  let caller: SupabaseClient | undefined;
  const db = () => caller ??= userClient(req);
  return handle(req, {
    user: async () => (await db().auth.getUser()).data.user,
    ownsDrop: async (dropId) => {
      // RLS: this only finds the drop if the caller owns it.
      const { data } = await db().from("drops").select("id").eq("id", dropId).maybeSingle();
      return !!data;
    },
    sweepStale: async (owner) => {
      const { data: stale, error } = await adminClient().from("tracks")
        .select("id, r2_key").eq("owner", owner).eq("uploaded", false)
        .lt("created_at", new Date(Date.now() - 2 * 3600_000).toISOString()).limit(200);
      if (error) console.error(error);
      await eachLimited(stale ?? [], 16, async (t) => {
        await discardTrack(t.id, t.r2_key);
      });
    },
    rpc: adminRpc,
    // Users can't insert tracks themselves (they could point r2_key at someone else's
    // file); the row is written here, with the owner and key this function chose.
    insertTrack: async (row) => (await adminClient().from("tracks").insert(row)).error,
    presign: (key, bytes) => presign("PUT", key, 600, bytes),
    newId: () => crypto.randomUUID(),
  });
}));
