import type { Rpc } from "../_shared/lantern.ts";
import { json } from "../_shared/r2.ts";

export type PurgeDeps = {
  isService: () => boolean | Promise<boolean>;
  rpc: Rpc;
  deleteObjects: (keys: string[]) => Promise<void>;
};

export async function handle(req: Request, deps: PurgeDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  if (!(await deps.isService())) return json({ error: "server only" }, 403);
  const due = await deps.rpc("r2_purge_due", { p_limit: 500 });
  if (due.error || !Array.isArray(due.data)) return json({ error: "could not list files to delete" }, 500);
  const keys = (due.data as unknown[]).filter((k): k is string => typeof k === "string" && k.length > 0);
  if (keys.length === 0) return json({ removed: 0 });
  try {
    await deps.deleteObjects(keys);
  } catch {
    return json({ error: "could not delete audio" }, 502);
  }
  const done = await deps.rpc("r2_purge_done", { p_keys: keys });
  if (done.error) return json({ error: "could not mark files deleted" }, 500);
  return json({ removed: keys.length });
}

function sameText(a: string, b: string): boolean {
  if (!a || a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

export async function serviceBearer(bearer: string, envSecrets: string[], rpc: Rpc): Promise<boolean> {
  if (!bearer || bearer.length > 512) return false;
  if (envSecrets.some((secret) => sameText(bearer, secret))) return true;
  const vault = await rpc("purge_secret_ok", { p: bearer });
  return !vault.error && vault.data === true;
}
