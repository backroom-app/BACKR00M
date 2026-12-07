import { appleRoots } from "../_shared/apple-root-g3.ts";
import { acceptsSandbox, adminRpc, bundleId, callerId, envPassKey } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";

const roots = appleRoots();
const env = (name: string) => Deno.env.get(name);

Deno.serve((req) =>
  handle(req, {
    user: () => callerId(req),
    rpc: adminRpc,
    key: envPassKey,
    now: Date.now,
    roots: () => roots,
    bundleId: bundleId(env),
    acceptSandbox: acceptsSandbox(env),
  })
);
