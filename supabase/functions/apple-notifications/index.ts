import { appleRoots } from "../_shared/apple-root-g3.ts";
import { acceptsSandbox, adminRpc, bundleId } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";

const roots = appleRoots();
const env = (name: string) => Deno.env.get(name);

Deno.serve((req) =>
  handle(req, {
    rpc: adminRpc,
    roots: () => roots,
    now: Date.now,
    bundleId: bundleId(env),
    acceptSandbox: acceptsSandbox(env),
  })
);
