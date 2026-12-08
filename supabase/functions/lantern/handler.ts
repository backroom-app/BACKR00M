import { cors, json } from "../_shared/r2.ts";
import { type PassDeps, parseObject, passAnswer, readCapped, validDevice, validNonce } from "../_shared/lantern.ts";

export const MAX_BODY = 4 * 1024;

export type LanternDeps = PassDeps & { user: () => Promise<string | null> };

export async function handle(req: Request, deps: LanternDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const raw = await readCapped(req, MAX_BODY);
  if (raw === null) return json({ error: "body too large" }, 413);
  const user = await deps.user();
  if (!user) return json({ error: "sign in first" }, 401);
  const body = parseObject(raw);
  if (!body) return json({ error: "bad JSON" }, 400);
  if (!validDevice(body.dev)) return json({ error: "dev must be 64 lowercase hex characters" }, 400);
  if (body.n !== undefined && !validNonce(body.n)) return json({ error: "bad n" }, 400);
  return passAnswer(deps, user, body.dev, { n: body.n });
}
