import type { RpcResult } from "../_shared/lantern.ts";
import { handle, type PurgeDeps } from "./handler.ts";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

const post = () => new Request("https://x/purge-removed", { method: "POST" });

function deps(due: unknown, options: { service?: boolean; deleteFails?: boolean; listFails?: boolean } = {}) {
  const calls: { fn: string; args: Record<string, unknown> }[] = [];
  const deleted: string[][] = [];
  const d: PurgeDeps = {
    isService: () => options.service ?? true,
    rpc: (fn, args): Promise<RpcResult> => {
      calls.push({ fn, args });
      if (fn === "r2_purge_due") {
        return Promise.resolve(options.listFails ? { data: null, error: { message: "down" } } : { data: due, error: null });
      }
      return Promise.resolve({ data: 1, error: null });
    },
    deleteObjects: (keys) => {
      deleted.push(keys);
      return options.deleteFails ? Promise.reject(new Error("R2 delete 500")) : Promise.resolve();
    },
  };
  return { d, calls, deleted };
}

Deno.test("only the server may delete taken-down audio, and only with POST", async () => {
  const refused = deps(["u/a/1"], { service: false });
  equal((await handle(post(), refused.d)).status, 403, "a caller that is not the server");
  equal(refused.deleted.length + refused.calls.length, 0, "a refused caller reads and deletes nothing");
  equal((await handle(new Request("https://x", { method: "GET" }), deps([]).d)).status, 405, "GET");
});

Deno.test("the queued files of taken-down tracks are deleted from R2, then marked done", async () => {
  const run = deps(["u/a/1", "u/b/2"]);
  const res = await handle(post(), run.d);
  equal(res.status, 200, "status");
  equal(await res.json(), { removed: 2 }, "answer");
  equal(run.deleted, [["u/a/1", "u/b/2"]], "deleted from R2");
  equal(run.calls.map((c) => c.fn), ["r2_purge_due", "r2_purge_done"], "listed, then marked");
  equal(run.calls[1].args, { p_keys: ["u/a/1", "u/b/2"] }, "marks exactly the deleted files");
});

Deno.test("a failed R2 delete leaves every file queued for the next run", async () => {
  const run = deps(["u/a/1"], { deleteFails: true });
  equal((await handle(post(), run.d)).status, 502, "status");
  equal(run.calls.map((c) => c.fn), ["r2_purge_due"], "nothing marked done");
});

Deno.test("nothing queued deletes nothing, and a list that fails or is not a list deletes nothing", async () => {
  const empty = deps([]);
  equal(await (await handle(post(), empty.d)).json(), { removed: 0 }, "empty queue");
  equal(empty.deleted.length, 0, "no R2 call for an empty queue");
  const down = deps(null, { listFails: true });
  equal((await handle(post(), down.d)).status, 500, "list failed");
  equal(down.deleted.length, 0, "no R2 call when the list failed");
  const odd = deps({ key: "u/a/1" });
  equal((await handle(post(), odd.d)).status, 500, "not a list");
  equal(odd.deleted.length, 0, "no R2 call for an answer that is not a list");
});
