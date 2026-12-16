import { assertEquals } from "jsr:@std/assert@1";
import {
  assertClientData,
  attestAppIds,
  attestMode,
  challengeHash,
  type GateDeps,
  guarded,
  HEADER_ASSERTION,
  HEADER_CHALLENGE,
  HEADER_DEV,
  HEADER_KEY,
  newChallenge,
  postgresBytes,
  postgresHex,
  RELEASE_APP_ID,
  sharedPlay,
} from "./attest-gate.ts";
import { testDevice } from "./app-attest-test-device.ts";
import type { Rpc } from "./lantern.ts";

type Key = { public_key: string; app_id: string; counter: number };

function fakeDb() {
  const keys = new Map<string, Key>();
  const challenges = new Set<string>();
  const calls: string[] = [];
  const rpc: Rpc = (fn, args) => {
    calls.push(fn);
    if (fn === "app_attest_key") {
      const row = keys.get(args.p_key_id as string);
      return Promise.resolve({ data: row ? [row] : [], error: null });
    }
    if (fn === "app_attest_use") {
      const row = keys.get(args.p_key_id as string);
      if (!row) return Promise.resolve({ data: "unknown_key", error: null });
      if (!challenges.delete(args.p_challenge_hash as string)) return Promise.resolve({ data: "no_challenge", error: null });
      if (!((args.p_counter as number) > row.counter)) return Promise.resolve({ data: "replayed", error: null });
      row.counter = args.p_counter as number;
      return Promise.resolve({ data: "ok", error: null });
    }
    return Promise.resolve({ data: null, error: { message: "unexpected " + fn } });
  };
  return { keys, challenges, calls, rpc };
}

const BODY = JSON.stringify({ track_id: "t1" });
const URL = "https://x.supabase.co/functions/v1/sign-play";

async function signed(purpose: string, body = BODY, change: { counter?: number; challenge?: string } = {}) {
  const db = fakeDb();
  const device = await testDevice(RELEASE_APP_ID);
  db.keys.set(device.keyId, { public_key: postgresHex(device.point), app_id: RELEASE_APP_ID, counter: 0 });
  const challenge = change.challenge ?? newChallenge();
  db.challenges.add(await challengeHash(challenge));
  const assertion = await device.assert(await assertClientData(purpose, challenge, new TextEncoder().encode(body)), change.counter);
  const headers = { [HEADER_KEY]: device.keyId, [HEADER_CHALLENGE]: challenge, [HEADER_ASSERTION]: assertion };
  return { db, device, challenge, headers };
}

const deps = (rpc: Rpc, mode: GateDeps["mode"] = "enforce", devToken: string | null = null): GateDeps => ({ mode, rpc, devToken });

async function run(headers: Record<string, string>, d: GateDeps, body = BODY) {
  let seen: string | null = null;
  const res = await guarded(new Request(URL, { method: "POST", headers, body }), "sign-play", d, async (req) => {
    seen = await req.text();
    return new Response("handled", { status: 200 });
  });
  return { status: res.status, seen, json: res.status === 200 ? null : await res.json() };
}

Deno.test("mode, app ids and the dev token come only from what the server sets", () => {
  assertEquals(attestMode(() => undefined), "off");
  assertEquals(attestMode(() => "enforce"), "enforce");
  assertEquals(attestMode(() => "ENFORCE"), "off");
  assertEquals(attestAppIds(() => undefined), { [RELEASE_APP_ID]: ["production"] });
  assertEquals(
    attestAppIds(() => "LZ47QLAB4J.backroom.backroom.backroom:production, LZ47QLAB4J.com.thirdparty.musicreplica:development,bad"),
    { [RELEASE_APP_ID]: ["production"], "LZ47QLAB4J.com.thirdparty.musicreplica": ["development"] },
  );
  assertEquals(postgresBytes(postgresHex(new Uint8Array([0, 4, 255]))), new Uint8Array([0, 4, 255]));
  assertEquals(postgresBytes("04ff"), null);
});

Deno.test("a signed request from the app passes and reaches the handler with its body", async () => {
  const { db, headers } = await signed("sign-play");
  const out = await run(headers, deps(db.rpc));
  assertEquals(out.status, 200);
  assertEquals(out.seen, BODY);
  assertEquals(db.challenges.size, 0);
});

Deno.test("a replayed assertion is refused", async () => {
  const { db, headers, challenge } = await signed("sign-play");
  assertEquals((await run(headers, deps(db.rpc))).status, 200);
  db.challenges.add(await challengeHash(challenge));
  const again = await run(headers, deps(db.rpc));
  assertEquals(again.status, 403);
  assertEquals(again.json.attest, "retry");
});

Deno.test("a used challenge cannot be signed again", async () => {
  const { db, headers } = await signed("sign-play");
  assertEquals((await run(headers, deps(db.rpc))).status, 200);
  const replay = await run(headers, deps(db.rpc));
  assertEquals(replay.status, 403);
});

Deno.test("an assertion for another body or another function is refused", async () => {
  const { db, headers } = await signed("sign-play");
  assertEquals((await run(headers, deps(db.rpc), JSON.stringify({ track_id: "someone else's" }))).status, 403);
  const other = await signed("sign-upload");
  assertEquals((await run(other.headers, deps(other.db.rpc))).status, 403);
  assertEquals(other.db.challenges.size, 1);
});

Deno.test("no app check is refused when enforced and passes when only logged", async () => {
  const db = fakeDb();
  const refused = await run({}, deps(db.rpc));
  assertEquals(refused.status, 403);
  assertEquals(refused.json.attest, "required");
  assertEquals((await run({}, deps(db.rpc, "log"))).status, 200);
  assertEquals((await run({}, deps(db.rpc, "off"))).status, 200);
  assertEquals(db.calls, []);
});

Deno.test("an unknown key is told to register again", async () => {
  const { db, headers } = await signed("sign-play");
  db.keys.clear();
  const out = await run(headers, deps(db.rpc));
  assertEquals(out.status, 403);
  assertEquals(out.json.attest, "register");
});

Deno.test("a key signed by another device is refused", async () => {
  const { db, headers, device } = await signed("sign-play");
  const thief = await testDevice(RELEASE_APP_ID);
  db.keys.set(device.keyId, { public_key: postgresHex(thief.point), app_id: RELEASE_APP_ID, counter: 0 });
  assertEquals((await run(headers, deps(db.rpc))).status, 403);
});

Deno.test("the dev bypass works only with the server's own token", async () => {
  const db = fakeDb();
  const token = "d".repeat(40);
  assertEquals((await run({ [HEADER_DEV]: token }, deps(db.rpc, "enforce", token))).status, 200);
  assertEquals((await run({ [HEADER_DEV]: "e".repeat(40) }, deps(db.rpc, "enforce", token))).status, 403);
  assertEquals((await run({ [HEADER_DEV]: token }, deps(db.rpc, "enforce", null))).status, 403);
});

Deno.test("the database failing is a retry when enforced, never a pass", async () => {
  const { headers } = await signed("sign-play");
  const broken: Rpc = () => Promise.resolve({ data: null, error: { code: "08006" } });
  assertEquals((await run(headers, deps(broken))).status, 503);
  assertEquals((await run(headers, deps(broken, "log"))).status, 200);
});

Deno.test("a share-link play from the web needs no app check; a signed-in play does", async () => {
  const db = fakeDb();
  const run2 = async (body: string) =>
    (await guarded(new Request(URL, { method: "POST", body }), "sign-play", deps(db.rpc), () => Promise.resolve(new Response("ok")), sharedPlay)).status;
  assertEquals(await run2(JSON.stringify({ track_id: "t", share_token: "tok" })), 200);
  assertEquals(await run2(JSON.stringify({ track_id: "t" })), 403);
  assertEquals(await run2(JSON.stringify({ track_id: "t", share_token: "" })), 403);
});
