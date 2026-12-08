import { cors, json } from "../_shared/r2.ts";
import { type Caller, storageRefusal } from "../_shared/caller.ts";
import type { Rpc } from "../_shared/lantern.ts";

const GB = 1073741824;

export type PendingTrack = { id: string; r2_key: string; bytes: number | string; uploaded: boolean };
export type Lookup<T> = { data: T | null; error: unknown };

export type FinishUploadDeps = {
  user: () => Promise<Caller | null>;
  track: (trackId: string) => Promise<Lookup<PendingTrack>>;
  objectSize: (key: string) => Promise<number | null>;
  discard: (trackId: string, key: string) => Promise<boolean>;
  rpc: Rpc;
  markUploaded: (trackId: string) => Promise<Lookup<{ id: string }[]>>;
};

export async function handle(req: Request, deps: FinishUploadDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const user = await deps.user();
  if (!user) return json({ error: "sign in first" }, 401);
  const refused = storageRefusal(user);
  if (refused) return refused;

  let body: { track_id?: string };
  try { body = await req.json(); } catch { return json({ error: "bad JSON" }, 400); }
  const trackId = body?.track_id;
  if (!trackId) return json({ error: "track_id required" }, 400);

  const { data: track, error: trackErr } = await deps.track(trackId);
  if (trackErr) {
    console.error(trackErr);
    return json({ error: "could not finish upload" }, 500);
  }
  if (!track) return json({ error: "track not found" }, 404);
  if (track.uploaded) return json({ ok: true });

  let size: number | null;
  try {
    size = await deps.objectSize(track.r2_key);
  } catch (e) {
    console.error(e);
    return json({ error: "could not finish upload" }, 500);
  }
  if (size === null) return json({ error: "upload missing" }, 409);

  if (size !== Number(track.bytes)) {
    if (!(await deps.discard(track.id, track.r2_key))) return json({ error: "could not finish upload" }, 500);
    return json({ error: "size mismatch" }, 409);
  }

  const [total, limit] = await Promise.all([
    deps.rpc("user_bytes", { p_user: user.id }),
    deps.rpc("storage_limit", { p_user: user.id }),
  ]);
  if (total.error) {
    console.error("user_bytes failed", total.error.code ?? "");
    return json({ error: "could not finish upload" }, 500);
  }
  if (limit.error) {
    console.error("storage_limit failed", limit.error.code ?? "");
    return json({ error: "could not finish upload" }, 500);
  }
  if (Number(total.data) > Number(limit.data)) {
    if (!(await deps.discard(track.id, track.r2_key))) return json({ error: "could not finish upload" }, 500);
    return json({ error: `storage quota reached (${Math.round(Number(limit.data) / GB)} GB)` }, 413);
  }

  const { data: updated, error: updErr } = await deps.markUploaded(track.id);
  if (updErr) {
    console.error(updErr);
    return json({ error: "could not finish upload" }, 500);
  }
  if (!updated?.length) return json({ error: "track not found" }, 404);
  return json({ ok: true });
}
