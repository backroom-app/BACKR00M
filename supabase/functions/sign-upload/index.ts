// POST { drop_id, title, artist_text?, filename, mime, bytes }
//  -> { track_id, upload_url }   (presigned PUT, 10 minutes)
// The app PUTs the file to upload_url, then sets tracks.uploaded = true.
import { adminClient, cors, json, presign, userClient } from "../_shared/r2.ts";

const MAX_FILE = 500 * 1024 * 1024;          // 500 MB per file
const TYPES: Record<string, string> = {
  "audio/mpeg": "mp3", "audio/mp4": "m4a", "audio/x-m4a": "m4a",
  "audio/wav": "wav", "audio/x-wav": "wav", "audio/flac": "flac", "audio/x-flac": "flac",
  "audio/aac": "aac", "audio/aiff": "aiff",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const db = userClient(req);
  const { data: { user } } = await db.auth.getUser();
  if (!user) return json({ error: "sign in first" }, 401);

  let body: { drop_id?: string; title?: string; artist_text?: string; mime?: string; bytes?: number };
  try { body = await req.json(); } catch { return json({ error: "bad JSON" }, 400); }
  const { drop_id, title, artist_text, mime, bytes } = body;
  const ext = mime ? TYPES[mime] : undefined;
  if (!drop_id || !title || !ext || !bytes || bytes <= 0) return json({ error: "drop_id, title, a supported audio mime and bytes are required" }, 400);
  if (bytes > MAX_FILE) return json({ error: "file too large (500 MB max)" }, 413);

  // RLS: this only finds the drop if the caller owns it.
  const { data: drop } = await db.from("drops").select("id").eq("id", drop_id).maybeSingle();
  if (!drop) return json({ error: "drop not found" }, 404);

  const admin = adminClient();
  const { data: used, error: usedErr } = await admin.rpc("user_bytes", { p_user: user.id });
  if (usedErr) {
    console.error(usedErr);
    return json({ error: "could not start upload" }, 500);
  }
  const { data: limit, error: limitErr } = await admin.rpc("storage_limit", { p_user: user.id });
  if (limitErr) {
    console.error(limitErr);
    return json({ error: "could not start upload" }, 500);
  }
  if (Number(used ?? 0) + bytes > Number(limit)) return json({ error: `storage quota reached (${Math.round(Number(limit) / 1073741824)} GB)` }, 413);

  const trackId = crypto.randomUUID();
  const key = `u/${user.id}/${drop_id}/${trackId}/v1.${ext}`;
  // Users can't insert tracks themselves (they could point r2_key at someone else's
  // file); the row is written here, with the owner and key this function chose.
  const { error } = await admin.from("tracks").insert({
    id: trackId, drop_id, owner: user.id, title, artist_text: artist_text ?? null, r2_key: key, mime, bytes,
  });
  if (error) {
    console.error(error);
    return json({ error: "could not start upload" }, 400);
  }

  return json({ track_id: trackId, upload_url: await presign("PUT", key, 600) });
});
