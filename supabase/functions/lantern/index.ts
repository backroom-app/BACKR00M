import { adminRpc, callerId, envPassKey } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";

Deno.serve((req) =>
  handle(req, {
    user: () => callerId(req),
    rpc: adminRpc,
    key: envPassKey,
    now: Date.now,
  })
);
