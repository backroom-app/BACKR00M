import { assertEquals } from "jsr:@std/assert@1";
import { handle } from "./handler.ts";
import { attestClientData, challengeHash, RELEASE_APP_ID } from "../_shared/attest-gate.ts";
import { testDevice } from "../_shared/app-attest-test-device.ts";
import type { Rpc } from "../_shared/lantern.ts";

const USER = "11111111-2222-4333-8444-555555555555";
const DEBUG_APP = "LZ47QLAB4J.com.thirdparty.musicreplica";

function deps(over: { user?: string | null; rpc?: Rpc; root?: Uint8Array | null } = {}) {
  const calls: { fn: string; args: Record<string, unknown> }[] = [];
  const rpc: Rpc = over.rpc ?? ((fn, args) => {
    calls.push({ fn, args });
    return Promise.resolve({ data: fn === "app_attest_register" ? "ok" : 1, error: null });
  });
  let n = 0;
  return {
    calls,
    deps: {
      user: () => Promise.resolve(over.user === undefined ? USER : over.user),
      rpc,
      root: () => Promise.resolve(over.root === undefined ? null : over.root),
      appIds: { [RELEASE_APP_ID]: ["production" as const], [DEBUG_APP]: ["development" as const] },
      now: () => Date.UTC(2027, 0, 1),
      challenge: () => String(n++).padStart(43, "c"),
    },
  };
}

const post = (body: unknown) => new Request("https://x/functions/v1/app-attest", { method: "POST", body: JSON.stringify(body) });

Deno.test("challenges need a signed-in account and are kept only as hashes", async () => {
  const signedOut = deps({ user: null });
  assertEquals((await handle(post({ op: "challenge", purpose: "assert" }), signedOut.deps)).status, 401);
  const d = deps();
  const res = await handle(post({ op: "challenge", purpose: "assert", count: 3 }), d.deps);
  const body = await res.json();
  assertEquals(body.challenges.length, 3);
  assertEquals(d.calls[0].fn, "app_attest_challenges_new");
  assertEquals(d.calls[0].args.p_hashes, await Promise.all(body.challenges.map(challengeHash)));
  assertEquals((await handle(post({ op: "challenge", purpose: "assert", count: 9 }), d.deps)).status, 400);
  const one = await (await handle(post({ op: "challenge", purpose: "attest", count: 5 }), d.deps)).json();
  assertEquals(one.challenges.length, 1);
});

Deno.test("too many live challenges is a 429", async () => {
  const d = deps({ rpc: () => Promise.resolve({ data: null, error: { message: "too many challenges", code: "P0001" } }) });
  assertEquals((await handle(post({ op: "challenge", purpose: "assert" }), d.deps)).status, 429);
});

async function registration(appId: string, environment: "production" | "development") {
  const device = await testDevice(appId);
  const challenge = "c".repeat(43);
  const attestation = await device.attest(attestClientData(challenge), { environment });
  return { device, challenge, attestation };
}

Deno.test("a real attestation registers its key with its public key and environment", async () => {
  const { device, challenge, attestation } = await registration(RELEASE_APP_ID, "production");
  const d = deps({ root: device.chain.rootDer });
  const res = await handle(post({ op: "register", key_id: device.keyId, attestation, challenge }), d.deps);
  assertEquals(await res.json(), { registered: true, environment: "production" });
  const saved = d.calls[0].args;
  assertEquals(saved.p_key_id, device.keyId);
  assertEquals(saved.p_app_id, RELEASE_APP_ID);
  assertEquals(saved.p_user, USER);
  assertEquals(saved.p_challenge_hash, await challengeHash(challenge));
  assertEquals((saved.p_public_key as string).length, 2 + 130);
});

Deno.test("a Debug build's development key registers only for the Debug app id", async () => {
  const debug = await registration(DEBUG_APP, "development");
  const d = deps({ root: debug.device.chain.rootDer });
  assertEquals((await handle(post({ op: "register", key_id: debug.device.keyId, attestation: debug.attestation, challenge: debug.challenge }), d.deps)).status, 200);
  const sneaky = await registration(RELEASE_APP_ID, "development");
  const e = deps({ root: sneaky.device.chain.rootDer });
  assertEquals((await handle(post({ op: "register", key_id: sneaky.device.keyId, attestation: sneaky.attestation, challenge: sneaky.challenge }), e.deps)).status, 400);
  assertEquals(e.calls.length, 0);
});

Deno.test("an attestation from a fake root, another challenge or another app is refused before anything is saved", async () => {
  const { device, challenge, attestation } = await registration(RELEASE_APP_ID, "production");
  const other = await testDevice(RELEASE_APP_ID);
  const cases = [
    deps({ root: other.chain.rootDer }),
    deps({ root: null }),
  ];
  for (const d of cases) {
    assertEquals((await handle(post({ op: "register", key_id: device.keyId, attestation, challenge }), d.deps)).status, 400);
    assertEquals(d.calls.length, 0);
  }
  const d = deps({ root: device.chain.rootDer });
  assertEquals((await handle(post({ op: "register", key_id: device.keyId, attestation, challenge: "d".repeat(43) }), d.deps)).status, 400);
  const wrongApp = await registration("LZ47QLAB4J.someone.else", "production");
  const w = deps({ root: wrongApp.device.chain.rootDer });
  assertEquals((await handle(post({ op: "register", key_id: wrongApp.device.keyId, attestation: wrongApp.attestation, challenge: wrongApp.challenge }), w.deps)).status, 400);
  assertEquals(d.calls.length + w.calls.length, 0);
});

Deno.test("a used or expired challenge is a 409", async () => {
  const { device, challenge, attestation } = await registration(RELEASE_APP_ID, "production");
  const d = deps({ root: device.chain.rootDer, rpc: () => Promise.resolve({ data: "no_challenge", error: null }) });
  assertEquals((await handle(post({ op: "register", key_id: device.keyId, attestation, challenge }), d.deps)).status, 409);
});
