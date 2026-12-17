// POST { track_id }                 (signed in: your own track)
// POST { track_id, share_token }    (anyone with a valid, unexpired share link)
// POST { ..., save: true }          (an address to keep: refused 403 when the link has downloads off)
//  -> { play_url, download }   A link with downloads off gets a stream-only address: inline,
//  uncached, alive the song's length plus a minute (2 to 15 minutes). Otherwise 1 hour. Taken-down tracks never play.
import { adminClient, presign, userClient } from "../_shared/r2.ts";
import { type Found, handle } from "./play.ts";
import { gateFromEnv, guarded, sharedPlay } from "../_shared/attest-gate.ts";
import { adminRpc } from "../_shared/lantern.ts";

const gate = gateFromEnv(adminRpc);

Deno.serve((incoming) =>
  guarded(incoming, "sign-play", gate, (req) =>
  handle(req, {
    shared: async (share_token, track_id): Promise<Found> => {
      // Listeners have no rights under RLS: share_play (service role only) checks the link and the track.
      const { data, error } = await adminClient().rpc("share_play", { p_token: share_token, p_track: track_id });
      if (error) {
        console.error("share_play failed", error.code ?? "");
        throw new Error("share_play failed");
      }
      const row = Array.isArray(data) ? data[0] : null;
      if (!row?.r2_key) return "denied";
      const seconds = row.duration_s === null || row.duration_s === undefined ? undefined : Number(row.duration_s);
      return { key: row.r2_key, download: row.allow_download === true, seconds };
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
    presign: (key, signing) => presign("GET", key, signing.seconds, undefined, signing.inline),
  }), sharedPlay)
);
