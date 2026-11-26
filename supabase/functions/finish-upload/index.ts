import { adminClient, cors, deleteObject, headObjectSize, json, userClient } from "../_shared/r2.ts";

async function discard(trackId: string, key: string): Promise<boolean> {
  try {
    await deleteObject(key);
    const { error } = await adminClient().from("tracks").delete().eq("id", trackId);
    if (error) throw error;
    return true;
  } catch (e) {
    console.error(e);
    return false;
  }
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const db = userClient(req);
  const { data: { user } } = await db.auth.getUser();
  if (!user) return json({ error: "sign in first" }, 401);

  let body: { track_id?: string };
  try { body = await req.json(); } catch { return json({ error: "bad JSON" }, 400); }
  const trackId = body.track_id;
  if (!trackId) return json({ error: "track_id required" }, 400);

  const { data: track, error: trackErr } = await db.from("tracks")
    .select("id, r2_key, bytes, uploaded").eq("id", trackId).maybeSingle();
  if (trackErr) {
    console.error(trackErr);
    return json({ error: "could not finish upload" }, 500);
  }
  if (!track) return json({ error: "track not found" }, 404);

  let size: number | null;
  try {
    size = await headObjectSize(track.r2_key);
  } catch (e) {
    console.error(e);
    return json({ error: "could not finish upload" }, 500);
  }
  if (size === null) return json({ error: "upload missing" }, 409);

  if (size !== Number(track.bytes)) {
    if (!(await discard(track.id, track.r2_key))) return json({ error: "could not finish upload" }, 500);
    return json({ error: "size mismatch" }, 409);
  }

  const admin = adminClient();
  const { data: total, error: totalErr } = await admin.rpc("user_bytes", { p_user: user.id });
  if (totalErr) {
    console.error(totalErr);
    return json({ error: "could not finish upload" }, 500);
  }
  const { data: limit, error: limitErr } = await admin.rpc("storage_limit", { p_user: user.id });
  if (limitErr) {
    console.error(limitErr);
    return json({ error: "could not finish upload" }, 500);
  }
  if (Number(total) > Number(limit)) {
    if (!(await discard(track.id, track.r2_key))) return json({ error: "could not finish upload" }, 500);
    return json({ error: `storage quota reached (${Math.round(Number(limit) / 1073741824)} GB)` }, 413);
  }

  const { error: updErr } = await admin.from("tracks").update({ uploaded: true }).eq("id", track.id);
  if (updErr) {
    console.error(updErr);
    return json({ error: "could not finish upload" }, 500);
  }
  return json({ ok: true });
});
