import { cors, json } from "../_shared/r2.ts";

export type Found = { key: string } | "signed out" | "denied" | "missing";

export type PlayDeps = {
  shared: (shareToken: string, trackId: string) => Promise<Found>;
  own: (trackId: string) => Promise<Found>;
  playable: (trackId: string) => Promise<boolean | null>;
  presign: (key: string) => Promise<string>;
};

export async function handle(req: Request, deps: PlayDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  let body: { track_id?: string; share_token?: string };
  try { body = await req.json(); } catch { return json({ error: "bad JSON" }, 400); }
  const { track_id, share_token } = body ?? {};
  if (!track_id) return json({ error: "track_id required" }, 400);

  const found = share_token ? await deps.shared(share_token, track_id) : await deps.own(track_id);
  if (found === "signed out") return json({ error: "sign in first" }, 401);
  if (found === "denied") return json({ error: "link invalid or expired" }, 403);
  if (found === "missing") return json({ error: "track not found" }, 404);

  const playable = await deps.playable(track_id);
  if (playable === null) return json({ error: "could not check" }, 500);
  if (!playable) return json({ error: "over your storage plan" }, 402);
  return json({ play_url: await deps.presign(found.key) });
}
