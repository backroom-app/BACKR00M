import { test } from "node:test";
import assert from "node:assert/strict";
import worker, { runWeeklyRecap } from "./index.js";

const env = { SUPABASE_URL: "https://example.supabase.co", SUPABASE_SERVICE_ROLE_KEY: "sb_secret_test" };

function fakeFetch(reply = { status: 200, body: "3" }) {
  const calls = [];
  const impl = async (url, init) => {
    calls.push({ url, init });
    return new Response(reply.body, { status: reply.status });
  };
  return { calls, impl };
}

test("calls the server-only recap with the week ending on the hour it was scheduled", async () => {
  const f = fakeFetch();
  const made = await runWeeklyRecap(env, Date.parse("2026-12-06T20:00:41Z"), f.impl);
  assert.equal(made, 3);
  assert.equal(f.calls.length, 1);
  assert.equal(f.calls[0].url, "https://example.supabase.co/rest/v1/rpc/run_weekly_recap");
  assert.equal(f.calls[0].init.method, "POST");
  assert.deepEqual(JSON.parse(f.calls[0].init.body), { week_end: "2026-12-06T20:00:00.000Z" });
  assert.equal(f.calls[0].init.headers.apikey, "sb_secret_test");
  assert.equal(f.calls[0].init.headers.Authorization, undefined);
});

test("an old-style service key also goes in the Authorization header", async () => {
  const f = fakeFetch();
  await runWeeklyRecap({ ...env, SUPABASE_SERVICE_ROLE_KEY: "eyJabc" }, Date.now(), f.impl);
  assert.equal(f.calls[0].init.headers.Authorization, "Bearer eyJabc");
});

test("a server error fails the run without echoing the server's reply", async () => {
  const f = fakeFetch({ status: 401, body: "secret details" });
  await assert.rejects(runWeeklyRecap(env, Date.now(), f.impl), (e) => e.message === "weekly recap failed: 401");
});

test("never follows a redirect with the service key", async () => {
  const f = fakeFetch();
  await runWeeklyRecap(env, Date.now(), f.impl);
  assert.equal(f.calls[0].init.redirect, "error");
});

test("a reply that is not a number fails the run without echoing it", async () => {
  const f = fakeFetch({ status: 200, body: "<html>secret details</html>" });
  await assert.rejects(runWeeklyRecap(env, Date.now(), f.impl), (e) => e.message === "weekly recap failed: bad reply");
});

test("missing secrets stop before any request", async () => {
  const f = fakeFetch();
  await assert.rejects(runWeeklyRecap({ SUPABASE_URL: env.SUPABASE_URL }, Date.now(), f.impl), /misconfigured/);
  assert.equal(f.calls.length, 0);
});

test("runs only on the Sunday schedule, never from a web request", async () => {
  const res = await worker.fetch(new Request("https://x/run"), env);
  assert.equal(res.status, 404);
});

function replies(...list) {
  const calls = [];
  const impl = async (url, init) => {
    calls.push({ url, init });
    const next = list.shift();
    if (next === "network") throw new TypeError("fetch failed");
    return new Response(next.body ?? "", { status: next.status });
  };
  return { calls, impl };
}

test("a server or network failure is retried, and the run still counts", async () => {
  const f = replies({ status: 503 }, "network", { status: 200, body: "4" });
  const waits = [];
  const made = await runWeeklyRecap(env, Date.now(), f.impl, async (ms) => { waits.push(ms); });
  assert.equal(made, 4);
  assert.equal(f.calls.length, 3);
  assert.deepEqual(waits, [30_000, 120_000]);
  assert.equal(f.calls[2].init.body, f.calls[0].init.body);
});

test("a refused request is not retried", async () => {
  const f = replies({ status: 401 });
  await assert.rejects(runWeeklyRecap(env, Date.now(), f.impl, async () => {}), /failed: 401/);
  assert.equal(f.calls.length, 1);
});

test("gives up after the last retry", async () => {
  const f = replies({ status: 500 }, { status: 500 }, { status: 500 }, { status: 502 });
  await assert.rejects(runWeeklyRecap(env, Date.now(), f.impl, async () => {}), /failed: 502/);
  assert.equal(f.calls.length, 4);
});

test("a failed run fails the scheduled event, so Cloudflare shows it", async () => {
  const logged = [];
  const original = console.error;
  console.error = (message) => logged.push(message);
  try {
    await assert.rejects(worker.scheduled({ scheduledTime: Date.now() }, {}), /misconfigured/);
  } finally {
    console.error = original;
  }
  assert.deepEqual(logged, ["server misconfigured"]);
});

test("after the recap, the ready pushes are sent with the push secret and a failure only logs", async () => {
  const { sendRecapPushes } = await import("./index.js");
  const f = fakeFetch({ status: 200, body: JSON.stringify({ sent: 2, dropped: 1, failed: 0 }) });
  const said = await sendRecapPushes({ ...env, SEND_PUSH_SECRET: "push_secret" }, f.impl);
  assert.equal(said, "pushes: 2 sent, 1 dropped, 0 failed");
  assert.equal(f.calls[0].url, "https://example.supabase.co/functions/v1/send-push");
  assert.equal(f.calls[0].init.headers.Authorization, "Bearer push_secret");
  assert.equal(f.calls[0].init.redirect, "error");
  const down = fakeFetch({ status: 503, body: "details" });
  assert.equal(await sendRecapPushes(env, down.impl), "push failed: 503");
  assert.equal(await sendRecapPushes({ SUPABASE_URL: env.SUPABASE_URL }, down.impl), "push skipped: server misconfigured");
});

test("after the pushes, taken-down audio is deleted with the purge secret and a failure only logs", async () => {
  const { purgeRemovedAudio } = await import("./index.js");
  const f = fakeFetch({ status: 200, body: JSON.stringify({ removed: 3 }) });
  const said = await purgeRemovedAudio({ ...env, PURGE_SECRET: "purge_secret" }, f.impl);
  assert.equal(said, "taken-down audio: 3 files deleted");
  assert.equal(f.calls[0].url, "https://example.supabase.co/functions/v1/purge-removed");
  assert.equal(f.calls[0].init.method, "POST");
  assert.equal(f.calls[0].init.headers.Authorization, "Bearer purge_secret");
  assert.equal(f.calls[0].init.redirect, "error");
  const down = fakeFetch({ status: 502, body: "details" });
  assert.equal(await purgeRemovedAudio(env, down.impl), "purge failed: 502");
  assert.equal(await purgeRemovedAudio({ SUPABASE_URL: env.SUPABASE_URL }, down.impl), "purge skipped: server misconfigured");
});

test("the Sunday run deletes taken-down audio after the recap and its pushes", async () => {
  const urls = [];
  const original = globalThis.fetch;
  const log = console.log;
  globalThis.fetch = async (url) => {
    urls.push(String(url));
    if (String(url).endsWith("/rpc/run_weekly_recap")) return new Response("4", { status: 200 });
    return new Response(JSON.stringify({}), { status: 200 });
  };
  console.log = () => {};
  try {
    await worker.scheduled({ scheduledTime: Date.UTC(2026, 11, 13, 9) }, env);
  } finally {
    globalThis.fetch = original;
    console.log = log;
  }
  assert.deepEqual(urls.map((u) => u.split("/").slice(-2).join("/")),
    ["rpc/run_weekly_recap", "v1/send-push", "v1/purge-removed"]);
});
