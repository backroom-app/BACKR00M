import { cors, json } from "../_shared/r2.ts";
import { type Caller, storageRefusal } from "../_shared/caller.ts";
import type { Rpc } from "../_shared/lantern.ts";

export const MAX_FILE = 500 * 1024 * 1024;
const TYPES: Record<string, string> = {
  "audio/mpeg": "mp3", "audio/mp4": "m4a", "audio/x-m4a": "m4a",
  "audio/wav": "wav", "audio/x-wav": "wav", "audio/flac": "flac", "audio/x-flac": "flac",
  "audio/aac": "aac", "audio/aiff": "aiff",
};
const GB = 1073741824;

export type TrackRow = {
  id: string;
  drop_id: string;
  owner: string;
  title: string;
  artist_text: string | null;
  r2_key: string;
  mime: string;
  bytes: number;
  duration_s: number | null;
};

export type DbError = { code?: string; message?: string };

export type SignUploadDeps = {
  user: () => Promise<Caller | null>;
  ownsDrop: (dropId: string) => Promise<boolean>;
  sweepStale: (owner: string) => Promise<void>;
  rpc: Rpc;
  insertTrack: (row: TrackRow) => Promise<DbError | null>;
  presign: (key: string, bytes: number) => Promise<string>;
  newId: () => string;
};

export async function handle(req: Request, deps: SignUploadDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const user = await deps.user();
  if (!user) return json({ error: "sign in first" }, 401);
  const refused = storageRefusal(user);
  if (refused) return refused;

  let body: { drop_id?: string; title?: string; artist_text?: string; mime?: string; bytes?: number; duration_s?: unknown };
  try { body = await req.json(); } catch { return json({ error: "bad JSON" }, 400); }
  const { drop_id, title, artist_text, mime, bytes, duration_s } = body ?? {};
  const ext = mime && Object.hasOwn(TYPES, mime) ? TYPES[mime] : undefined;
  if (!drop_id || !title || !mime || !ext || typeof bytes !== "number" || !Number.isSafeInteger(bytes) || bytes <= 0) return json({ error: "drop_id, title, a supported audio mime and bytes are required" }, 400);
  if (bytes > MAX_FILE) return json({ error: "file too large (500 MB max)" }, 413);

  if (!(await deps.ownsDrop(drop_id))) return json({ error: "drop not found" }, 404);

  await deps.sweepStale(user.id);

  const trackId = deps.newId();
  const key = `u/${user.id}/${drop_id}/${trackId}/v1.${ext}`;
  const duration = usableDuration(duration_s);
  const error = await deps.insertTrack({
    id: trackId, drop_id, owner: user.id, title, artist_text: artist_text ?? null, r2_key: key, mime, bytes,
    duration_s: duration,
  });
  if (error) {
    console.error("track insert failed", error.code ?? "");
    if (error.code === "23514" && (error.message ?? "").includes("storage quota")) {
      const limit = await deps.rpc("storage_limit", { p_user: user.id });
      if (limit.error) console.error("storage_limit failed", limit.error.code ?? "");
      const size = limit.error || limit.data === null ? "" : ` (${Math.round(Number(limit.data) / GB)} GB)`;
      return json({ error: `storage quota reached${size}` }, 413);
    }
    if (error.code === "23514" && (error.message ?? "").includes("being deleted")) {
      return json({ error: "this account is being deleted" }, 409);
    }
    return json({ error: "could not start upload" }, 400);
  }

  return json({ track_id: trackId, upload_url: await deps.presign(key, bytes), length_saved: duration !== null });
}

export function usableDuration(value: unknown): number | null {
  return typeof value === "number" && Number.isFinite(value) && value > 0 && value <= 86400 ? value : null;
}
