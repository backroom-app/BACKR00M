import { parseObject, readCapped } from "../_shared/body.ts";
import { cors, json } from "../_shared/r2.ts";

export const MAX_BODY = 4 * 1024;

export type Found = { key: string; download?: boolean; seconds?: number } | "signed out" | "denied" | "missing";

export type Signing = { seconds: number; inline: boolean };

export type PlayDeps = {
  shared: (shareToken: string, trackId: string) => Promise<Found>;
  own: (trackId: string) => Promise<Found>;
  playable: (trackId: string) => Promise<boolean | null>;
  presign: (key: string, signing: Signing) => Promise<string>;
};

export const SAVE_SECONDS = 3600;
export const STREAM_MIN_SECONDS = 120;
export const STREAM_MAX_SECONDS = 900;

export function streamSeconds(length: number | undefined): number {
  if (length === undefined || !Number.isFinite(length)) return STREAM_MAX_SECONDS;
  return Math.min(STREAM_MAX_SECONDS, Math.max(STREAM_MIN_SECONDS, Math.ceil(length) + 60));
}

export async function handle(req: Request, deps: PlayDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const raw = await readCapped(req, MAX_BODY);
  if (raw === null) return json({ error: "body too large" }, 413);
  const body = parseObject(raw);
  if (!body) return json({ error: "bad JSON" }, 400);
  const { track_id, share_token, save } = body;
  if (typeof track_id !== "string" || !track_id) return json({ error: "track_id required" }, 400);
  if (share_token !== undefined && typeof share_token !== "string") return json({ error: "bad share_token" }, 400);
  if (save !== undefined && typeof save !== "boolean") return json({ error: "bad save" }, 400);

  const early = share_token ? null : deps.playable(track_id).catch(() => null);
  const found = share_token ? await deps.shared(share_token, track_id) : await deps.own(track_id);
  if (found === "signed out") return json({ error: "sign in first" }, 401);
  if (found === "denied") return json({ error: "link invalid or expired" }, 403);
  if (found === "missing") return json({ error: "track not found" }, 404);

  const download = share_token ? found.download === true : true;
  if (save === true && !download) return json({ error: "downloads are off for this link" }, 403);

  const playable = await (early ?? deps.playable(track_id));
  if (playable === null) return json({ error: "could not check" }, 500);
  if (!playable) return json({ error: "over your storage plan" }, 402);
  const signing: Signing = download
    ? { seconds: SAVE_SECONDS, inline: false }
    : { seconds: streamSeconds(found.seconds), inline: true };
  return json({ play_url: await deps.presign(found.key, signing), download });
}
