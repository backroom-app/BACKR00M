import { deadToken, recapPayload } from "../_shared/apns.ts";
import type { Rpc } from "../_shared/lantern.ts";
import { json } from "../_shared/r2.ts";

export type Sent = { status: number; reason: string | null };
export type PushDeps = {
  isService: () => boolean;
  rpc: Rpc;
  send: (token: string, sandbox: boolean, payload: string) => Promise<Sent>;
  ready: () => boolean;
};

type Due = { notification_id: number; kind: string; token: string; sandbox: boolean };

export async function handle(req: Request, deps: PushDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  if (!deps.isService()) return json({ error: "server only" }, 403);
  if (!deps.ready()) return json({ error: "APNs key not set" }, 503);
  const due = await deps.rpc("pushes_due", { p_limit: 500 });
  if (due.error || !Array.isArray(due.data)) return json({ error: "could not list pushes" }, 500);
  const done = new Set<number>();
  const dead = new Set<string>();
  let failed = 0;
  for (const row of due.data as Due[]) {
    if (row.kind !== "recap") continue;
    let sent: Sent;
    try {
      sent = await deps.send(row.token, row.sandbox, recapPayload(row.notification_id));
    } catch {
      failed += 1;
      continue;
    }
    if (sent.status === 200) {
      done.add(row.notification_id);
    } else if (deadToken(sent.status, sent.reason)) {
      dead.add(row.token);
    } else {
      failed += 1;
    }
  }
  if (done.size || dead.size) {
    const marked = await deps.rpc("pushes_sent", { p_notifications: [...done], p_dead_tokens: [...dead] });
    if (marked.error) return json({ error: "could not mark pushes" }, 500);
  }
  return json({ sent: done.size, dropped: dead.size, failed });
}
