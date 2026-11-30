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

test("missing secrets stop before any request", async () => {
  const f = fakeFetch();
  await assert.rejects(runWeeklyRecap({ SUPABASE_URL: env.SUPABASE_URL }, Date.now(), f.impl), /misconfigured/);
  assert.equal(f.calls.length, 0);
});

test("runs only on the Sunday schedule, never from a web request", async () => {
  const res = await worker.fetch(new Request("https://x/run"), env);
  assert.equal(res.status, 404);
});
