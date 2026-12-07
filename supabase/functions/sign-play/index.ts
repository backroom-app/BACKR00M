// POST { track_id }                 (signed in: your own track)
// POST { track_id, share_token }    (anyone with a valid, unexpired share link)
//  -> { play_url }   (presigned GET, 1 hour). Taken-down tracks never play.
import { adminClient, cors, json, presign, userClient } from "../_shared/r2.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  let body: { track_id?: string; share_token?: string };
  try { body = await req.json(); } catch { return json({ error: "bad JSON" }, 400); }
  const { track_id, share_token } = body;
  if (!track_id) return json({ error: "track_id required" }, 400);

  let key: string | null = null;
  if (share_token) {
    // Listeners have no rights under RLS, so check the token with full access.
    const admin = adminClient();
    const { data: link } = await admin.from("share_links")
      .select("drop_id, expires_at").eq("token", share_token).maybeSingle();
    if (!link || (link.expires_at && !(new Date(link.expires_at).getTime() > Date.now()))) return json({ error: "link invalid or expired" }, 403);
    const { data: drop } = await admin.from("drops")
      .select("visibility").eq("id", link.drop_id).maybeSingle();
    if (drop?.visibility !== "link") return json({ error: "link invalid or expired" }, 403);
    const { data: track } = await admin.from("tracks")
      .select("r2_key").eq("id", track_id).eq("drop_id", link.drop_id).eq("uploaded", true).is("removed_at", null).maybeSingle();
    key = track?.r2_key ?? null;
  } else {
    const db = userClient(req);
    const { data: { user } } = await db.auth.getUser();
    if (!user) return json({ error: "sign in first" }, 401);
    const { data: track } = await db.from("tracks")
      .select("r2_key").eq("id", track_id).eq("uploaded", true).is("removed_at", null).maybeSingle();   // RLS: own tracks only
    key = track?.r2_key ?? null;
  }
  if (!key) return json({ error: "track not found" }, 404);
  return json({ play_url: await presign("GET", key, 3600) });
});
