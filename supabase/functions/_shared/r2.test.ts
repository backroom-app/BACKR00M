import { cors, eachLimited, json, signingQuery } from "./r2.ts";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

function gate() {
  const waiting: (() => void)[] = [];
  return {
    wait: () => new Promise<void>((done) => waiting.push(done)),
    openOne: () => waiting.shift()?.(),
    get count() { return waiting.length; },
  };
}

const settle = async () => {
  for (let i = 0; i < 5; i++) await Promise.resolve();
};

Deno.test("every item is done, never more than the limit at once", async () => {
  const g = gate();
  const done: number[] = [];
  let running = 0;
  let most = 0;
  const all = eachLimited([...Array(40).keys()], 16, async (n) => {
    running++;
    most = Math.max(most, running);
    await g.wait();
    running--;
    done.push(n);
  });
  await settle();
  equal(g.count, 16, "sixteen start at once");
  while (done.length < 40) {
    g.openOne();
    await settle();
  }
  await all;
  equal(most, 16, "at most sixteen at once");
  equal([...done].sort((a, b) => a - b), [...Array(40).keys()], "each item once");
});

Deno.test("after a failure no new item starts, the running ones finish, then the failure comes back", async () => {
  const g = gate();
  const started: number[] = [];
  const finished: number[] = [];
  const all = eachLimited([...Array(10).keys()], 3, async (n) => {
    started.push(n);
    if (n === 1) throw new Error("R2 delete 500");
    await g.wait();
    finished.push(n);
  });
  let failure: unknown;
  const watched = all.catch((e) => failure = e);
  await settle();
  equal(started, [0, 1, 2], "no new item after the failure");
  g.openOne();
  g.openOne();
  await watched;
  equal(finished.sort(), [0, 2], "running ones finished first");
  equal((failure as Error)?.message, "R2 delete 500", "the failure comes back");
});

Deno.test("an empty list does nothing and a limit of one runs in order", async () => {
  await eachLimited([], 16, () => Promise.reject(new Error("never")));
  const order: string[] = [];
  await eachLimited(["a", "b", "c"], 1, async (k) => {
    await Promise.resolve();
    order.push(k);
  });
  equal(order, ["a", "b", "c"], "in order");
});

Deno.test("functions answer browsers only from Backroom's own site, never any origin", () => {
  equal(cors["Access-Control-Allow-Origin"], "https://joinbackroom.app", "allowed origin");
  equal(json({ ok: true }).headers.get("Access-Control-Allow-Origin"), "https://joinbackroom.app", "json reply origin");
  equal((cors as Record<string, string>)["Access-Control-Allow-Methods"], "POST, OPTIONS", "allowed methods");
});

Deno.test("a stream-only address makes R2 answer inline and uncached; others carry only the expiry", () => {
  const stream = new URLSearchParams(signingQuery(305, true));
  equal(stream.get("X-Amz-Expires"), "305", "expiry");
  equal(stream.get("response-content-disposition"), "inline", "never an attachment");
  equal(stream.get("response-cache-control"), "no-store", "not kept by caches");
  equal(signingQuery(3600, false), "X-Amz-Expires=3600", "plain address");
});
