import { adminRpc, callerId, envPassKey } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";
import { gateFromEnv, guarded } from "../_shared/attest-gate.ts";

const gate = gateFromEnv(adminRpc);

Deno.serve((incoming) =>
  guarded(incoming, "lantern", gate, (req) =>
  handle(req, {
    user: () => callerId(req),
    rpc: adminRpc,
    key: envPassKey,
    now: Date.now,
  }))
);
