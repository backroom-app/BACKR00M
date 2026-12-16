import { appleRoots } from "../_shared/apple-root-g3.ts";
import { acceptsSandbox, adminRpc, bundleId, callerId, envPassKey } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";
import { gateFromEnv, guarded } from "../_shared/attest-gate.ts";

const roots = appleRoots();
const env = (name: string) => Deno.env.get(name);

const gate = gateFromEnv(adminRpc);

Deno.serve((incoming) =>
  guarded(incoming, "lantern-claim", gate, (req) =>
  handle(req, {
    user: () => callerId(req),
    rpc: adminRpc,
    key: envPassKey,
    now: Date.now,
    roots: () => roots,
    bundleId: bundleId(env),
    acceptSandbox: acceptsSandbox(env),
  }))
);
