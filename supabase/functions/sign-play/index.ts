// POST { track_id }                 (signed in: your own track)
// POST { track_id, share_token }    (anyone with a valid, unexpired share link)
//  -> { play_url }   (presigned GET, 1 hour). Taken-down tracks never play.
import { adminClient, presign, userClient } from "../_shared/r2.ts";
import { type Found, handle } from "./play.ts";
import { gateFromEnv, guarded, sharedPlay } from "../_shared/attest-gate.ts";
import { adminRpc } from "../_shared/lantern.ts";

const gate = gateFromEnv(adminRpc);

Deno.serve((incoming) =>
  guarded(incoming, "sign-play", gate, (req) =>
  handle(req, {
    shared: async (share_token, track_id): Promise<Found> => {
      // Listeners have no rights under RLS, so check the token with full access.
      const admin = adminClient();
      const { data: link } = await admin.from("share_links")
        .select("drop_id, expires_at").eq("token", share_token).maybeSingle();
      if (!link || (link.expires_at && !(new Date(link.expires_at).getTime() > Date.now()))) return "denied";
      const { data: drop } = await admin.from("drops")
        .select("visibility").eq("id", link.drop_id).maybeSingle();
      if (drop?.visibility !== "link") return "denied";
      const { data: track } = await admin.from("tracks")
        .select("r2_key").eq("id", track_id).eq("drop_id", link.drop_id).eq("uploaded", true).is("removed_at", null).maybeSingle();
      return track?.r2_key ? { key: track.r2_key } : "missing";
    },
    own: async (track_id): Promise<Found> => {
      const db = userClient(req);
      const [{ data: { user } }, { data: track }] = await Promise.all([
        db.auth.getUser(),
        db.from("tracks")
          .select("r2_key").eq("id", track_id).eq("uploaded", true).is("removed_at", null).maybeSingle(),   // RLS: own tracks only
      ]);
      if (!user) return "signed out";
      return track?.r2_key ? { key: track.r2_key } : "missing";
    },
    playable: async (track_id) => {
      try {
        const { data, error } = await adminClient().rpc("track_playable", { p_track: track_id });
        if (error) {
          console.error("track_playable failed", error.code ?? "");
          return null;
        }
        return data === true;
      } catch (e) {
        console.error(e);
        return null;
      }
    },
    presign: (key) => presign("GET", key, 3600),
  }), sharedPlay)
);
