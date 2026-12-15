import { apnsKey, apnsToken, deadToken, RECAP_NOTICE, recapPayload } from "../_shared/apns.ts";
import type { RpcResult } from "../_shared/lantern.ts";
import { handle, type PushDeps, type Sent } from "./handler.ts";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

const post = () => new Request("https://x/send-push", { method: "POST" });

function deps(due: unknown[], answers: Record<string, Sent>, options: { service?: boolean; ready?: boolean } = {}) {
  const calls: { fn: string; args: Record<string, unknown> }[] = [];
  const sends: { token: string; sandbox: boolean; payload: string }[] = [];
  const d: PushDeps = {
    isService: () => options.service ?? true,
    ready: () => options.ready ?? true,
    rpc: (fn, args): Promise<RpcResult> => {
      calls.push({ fn, args });
      return Promise.resolve(fn === "pushes_due" ? { data: due, error: null } : { data: null, error: null });
    },
    send: (token, sandbox, payload) => {
      sends.push({ token, sandbox, payload });
      const answer = answers[token];
      return answer ? Promise.resolve(answer) : Promise.reject(new Error("network"));
    },
  };
  return { d, calls, sends };
}

Deno.test("only the server may send pushes, and only with a key", async () => {
  equal((await handle(post(), deps([], {}, { service: false }).d)).status, 403, "a caller that is not the server");
  equal((await handle(post(), deps([], {}, { ready: false }).d)).status, 503, "no APNs key");
  equal((await handle(new Request("https://x", { method: "GET" }), deps([], {}).d)).status, 405, "GET");
});

Deno.test("a ready recap is sent with the recap text, marked once, and refused tokens are dropped", async () => {
  const due = [
    { notification_id: 7, kind: "recap", token: "good", sandbox: true },
    { notification_id: 7, kind: "recap", token: "gone", sandbox: false },
    { notification_id: 8, kind: "recap", token: "busy", sandbox: false },
    { notification_id: 9, kind: "recap", token: "offline", sandbox: false },
  ];
  const t = deps(due, {
    good: { status: 200, reason: null },
    gone: { status: 410, reason: "Unregistered" },
    busy: { status: 429, reason: "TooManyRequests" },
  });
  const res = await handle(post(), t.d);
  equal(await res.json(), { sent: 1, dropped: 1, failed: 2 }, "answer");
  equal(t.calls.at(-1), { fn: "pushes_sent", args: { p_notifications: [7], p_dead_tokens: ["gone"] } }, "marks");
  equal(t.sends[0].sandbox, true, "sandbox devices go to the sandbox host");
  const body = JSON.parse(t.sends[0].payload);
  equal(body.aps.alert, { title: RECAP_NOTICE.title, body: RECAP_NOTICE.body }, "the recap text");
  equal(body.notification, 7, "the notification id rides along");
});

Deno.test("nothing sent marks nothing, so busy pushes are tried again", async () => {
  const t = deps([{ notification_id: 3, kind: "recap", token: "busy", sandbox: false }], {
    busy: { status: 503, reason: "ServiceUnavailable" },
  });
  await handle(post(), t.d);
  equal(t.calls.map((c) => c.fn), ["pushes_due"], "calls");
});

Deno.test("which answers mean the token is dead", () => {
  equal([deadToken(410, null), deadToken(400, "BadDeviceToken"), deadToken(400, "BadTopic"), deadToken(500, null)],
    [true, true, false, false], "dead tokens");
  equal(JSON.parse(recapPayload(1)).aps["thread-id"], "weekly-recap", "recaps group in one thread");
});

Deno.test("the APNs token is an ES256 JWT Apple can check", async () => {
  const pair = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"]) as CryptoKeyPair;
  const der = new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey));
  const label = ["PRIVATE", "KEY"].join(" ");
  const pem = `-----BEGIN ${label}-----\n${btoa(String.fromCharCode(...der))}\n-----END ${label}-----`;
  equal(await apnsKey(pem, "short", "ABCDE12345"), null, "a bad key id");
  equal(await apnsKey("not a key", "ABCDE12345", "ABCDE12345"), null, "a bad key");
  const key = await apnsKey(pem, "ABCDE12345", "TEAM123456");
  if (!key) throw new Error("the key did not load");
  const jwt = await apnsToken(key, 1_800_000_000.7);
  const [head, claims, sig] = jwt.split(".");
  const unb64 = (t: string) =>
    Uint8Array.from(atob(t.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - t.length % 4) % 4)), (c) => c.charCodeAt(0));
  equal(JSON.parse(new TextDecoder().decode(unb64(head))), { alg: "ES256", kid: "ABCDE12345" }, "header");
  equal(JSON.parse(new TextDecoder().decode(unb64(claims))), { iss: "TEAM123456", iat: 1_800_000_000 }, "claims");
  const ok = await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, pair.publicKey, unb64(sig),
    new TextEncoder().encode(`${head}.${claims}`));
  equal(ok, true, "signature");
});
