import { appAttestRoot } from "../_shared/app-attest-root.ts";
import { attestAppIds } from "../_shared/attest-gate.ts";
import { adminRpc, callerId } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";

const root = appAttestRoot();
const appIds = attestAppIds((name) => Deno.env.get(name));

Deno.serve((req) =>
  handle(req, {
    user: () => callerId(req),
    rpc: adminRpc,
    root: () => root,
    appIds,
    now: Date.now,
  })
);
