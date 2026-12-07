import { type Found, handle, type PlayDeps } from "./play.ts";

const TRACK = "5b8e2d7f-0a91-4e6b-9a1c-3f2b8c1e7d4a";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

function deps(found: Found, playable: boolean | null) {
  const checked: string[] = [];
  const signed: string[] = [];
  const d: PlayDeps = {
    shared: () => Promise.resolve(found),
    own: () => Promise.resolve(found),
    playable: (id) => {
      checked.push(id);
      return Promise.resolve(playable);
    },
    presign: (key) => {
      signed.push(key);
      return Promise.resolve(`https://r2.example/${key}?signed`);
    },
  };
  return { d, checked, signed };
}

const post = (body: unknown) => new Request("http://x/sign-play", { method: "POST", body: JSON.stringify(body) });

async function play(body: unknown, found: Found, playable: boolean | null) {
  const { d, checked, signed } = deps(found, playable);
  const res = await handle(post(body), d);
  return { status: res.status, body: await res.json(), checked, signed };
}

Deno.test("a playable track gets a play address after the storage check", async () => {
  for (const body of [{ track_id: TRACK }, { track_id: TRACK, share_token: "t" }]) {
    const r = await play(body, { key: "u/a/b/c/v1.m4a" }, true);
    equal({ status: r.status, body: r.body }, { status: 200, body: { play_url: "https://r2.example/u/a/b/c/v1.m4a?signed" } }, "answer");
    equal(r.checked, [TRACK], "checked this track");
  }
});

Deno.test("a track over the owner's storage plan is not signed, for the owner or a share link", async () => {
  for (const body of [{ track_id: TRACK }, { track_id: TRACK, share_token: "t" }]) {
    const r = await play(body, { key: "u/a/b/c/v1.m4a" }, false);
    equal({ status: r.status, body: r.body }, { status: 402, body: { error: "over your storage plan" } }, "over plan");
    equal(r.signed, [], "nothing signed");
  }
});

Deno.test("when the storage check fails nothing is signed", async () => {
  const r = await play({ track_id: TRACK }, { key: "k" }, null);
  equal(r.status, 500, "status");
  equal(r.signed, [], "nothing signed");
});

Deno.test("missing, refused and signed-out requests answer as before and sign nothing", async () => {
  const cases: [Found, number][] = [["missing", 404], ["denied", 403], ["signed out", 401]];
  for (const [found, status] of cases) {
    for (const playable of [true, false, null]) {
      const r = await play({ track_id: TRACK }, found, playable);
      equal(r.status, status, `${found} with storage check ${playable}`);
      equal(r.signed, [], "nothing signed");
    }
    const shared = await play({ track_id: TRACK, share_token: "t" }, found, true);
    equal(shared.status, status, `${found} through a share link`);
    equal(shared.checked, [], "a share link is checked only after the link is good");
  }
  equal((await play({}, { key: "k" }, true)).status, 400, "no track id");
});

Deno.test("an own track's storage check starts before the owner lookup answers, so the two run together", async () => {
  const { d, checked } = deps({ key: "k" }, true);
  let checkStartedFirst: boolean | undefined;
  d.own = async () => {
    await Promise.resolve();
    checkStartedFirst = checked.length === 1;
    return { key: "k" };
  };
  const res = await handle(post({ track_id: TRACK }), d);
  equal(res.status, 200, "played");
  equal(checkStartedFirst, true, "storage check already running while the owner lookup ran");
  equal(checked, [TRACK], "checked once");
});

Deno.test("a storage check that throws while the owner lookup refuses changes nothing; once owned it is a failed check", async () => {
  const d = deps("missing", true).d;
  d.playable = () => Promise.reject(new Error("boom"));
  equal((await handle(post({ track_id: TRACK }), d)).status, 404, "missing stays missing");
  d.own = () => Promise.resolve({ key: "k" });
  equal((await handle(post({ track_id: TRACK }), d)).status, 500, "owned track with a failed check is not signed");
});

Deno.test("a body over 4 KB is refused before any lookup, also without a length header", async () => {
  const looked: string[] = [];
  const d = deps({ key: "k" }, true).d;
  d.shared = (token) => {
    looked.push(`shared ${token.length}`);
    return Promise.resolve("denied");
  };
  d.own = () => {
    looked.push("own");
    return Promise.resolve("signed out");
  };
  const big = JSON.stringify({ track_id: TRACK, share_token: "t".repeat(8 * 1024) });
  equal((await handle(post(JSON.parse(big)), d)).status, 413, "announced");
  const stream = new ReadableStream<Uint8Array>({
    start(controller) {
      for (let i = 0; i < 64; i++) controller.enqueue(new TextEncoder().encode("x".repeat(1024)));
      controller.close();
    },
  });
  equal((await handle(new Request("http://x/sign-play", { method: "POST", body: stream }), d)).status, 413, "streamed");
  equal(looked, [], "no lookup");
});

Deno.test("a track id or share token that is not text is refused before any lookup", async () => {
  const looked: string[] = [];
  const d = deps({ key: "k" }, true).d;
  d.shared = () => {
    looked.push("shared");
    return Promise.resolve("denied");
  };
  d.own = () => {
    looked.push("own");
    return Promise.resolve("missing");
  };
  for (const body of [{ track_id: 5 }, { track_id: [TRACK] }, { track_id: TRACK, share_token: { a: 1 } }, [TRACK], null, "x"]) {
    equal((await handle(post(body), d)).status, 400, JSON.stringify(body));
  }
  equal(looked, [], "no lookup");
});
