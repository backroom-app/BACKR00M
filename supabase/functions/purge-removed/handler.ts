import type { Rpc } from "../_shared/lantern.ts";
import { json } from "../_shared/r2.ts";

export type PurgeDeps = {
  isService: () => boolean;
  rpc: Rpc;
  deleteObjects: (keys: string[]) => Promise<void>;
};

export async function handle(req: Request, deps: PurgeDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  if (!deps.isService()) return json({ error: "server only" }, 403);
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
