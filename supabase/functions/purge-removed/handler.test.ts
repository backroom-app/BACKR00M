import type { RpcResult } from "../_shared/lantern.ts";
import { handle, type PurgeDeps, serviceBearer } from "./handler.ts";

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

function vaultRpc(answer: RpcResult) {
  const asked: { fn: string; args: Record<string, unknown> }[] = [];
  return {
    asked,
    rpc: (fn: string, args: Record<string, unknown>): Promise<RpcResult> => {
      asked.push({ fn, args });
      return Promise.resolve(answer);
    },
  };
}

Deno.test("the weekly database job's bearer passes when the vault confirms it", async () => {
  const vault = vaultRpc({ data: true, error: null });
  equal(await serviceBearer("abc123", ["", ""], vault.rpc), true, "vault-confirmed bearer");
  equal(vault.asked, [{ fn: "purge_secret_ok", args: { p: "abc123" } }], "asks purge_secret_ok with the bearer");
});

Deno.test("a bearer the vault refuses, or a vault that cannot answer, is not the server", async () => {
  equal(await serviceBearer("wrong", ["env-secret"], vaultRpc({ data: false, error: null }).rpc), false, "vault says no");
  equal(await serviceBearer("wrong", [""], vaultRpc({ data: null, error: { message: "down" } }).rpc), false, "vault error");
  equal(await serviceBearer("wrong", [""], vaultRpc({ data: "true", error: null }).rpc), false, "an answer that is not true");
});

Deno.test("PURGE_SECRET and the service key still pass without asking the vault; an empty or huge bearer never asks", async () => {
  const vault = vaultRpc({ data: true, error: null });
  equal(await serviceBearer("env-secret", ["env-secret", "svc"], vault.rpc), true, "PURGE_SECRET");
  equal(await serviceBearer("svc", ["", "svc"], vault.rpc), true, "service role key");
  equal(await serviceBearer("", ["", ""], vault.rpc), false, "no bearer");
  equal(await serviceBearer("x".repeat(513), [""], vault.rpc), false, "oversized bearer");
  equal(vault.asked.length, 0, "the vault is never asked for these");
});

Deno.test("an async server check that refuses still blocks the purge", async () => {
  const run = deps(["u/a/1"]);
  run.d.isService = () => Promise.resolve(false);
  equal((await handle(post(), run.d)).status, 403, "refused");
  equal(run.deleted.length + run.calls.length, 0, "nothing read or deleted");
});
