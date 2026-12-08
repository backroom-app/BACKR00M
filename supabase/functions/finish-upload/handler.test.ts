import type { Caller } from "../_shared/caller.ts";
import type { RpcResult } from "../_shared/lantern.ts";
import { type FinishUploadDeps, handle, type PendingTrack } from "./handler.ts";

const USER = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91";
const TRACK = "5b8e2d7f-0a91-4e6b-9a1c-3f2b8c1e7d4a";
const KEY = `u/${USER}/d/${TRACK}/v1.mp3`;
const GB = 1073741824;

const confirmed: Caller = { id: USER, email_confirmed_at: "2026-12-01T09:00:00Z", is_anonymous: false };

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

type Setup = {
  user?: Caller | null;
  track?: PendingTrack | null;
  size?: number | null;
  answers?: Record<string, RpcResult>;
};

const pending: PendingTrack = { id: TRACK, r2_key: KEY, bytes: "1000", uploaded: false };

function deps(setup: Setup = {}) {
  const calls: string[] = [];
  const answers = setup.answers ?? {
    user_bytes: { data: 1000, error: null },
    storage_limit: { data: GB, error: null },
  };
  const d: FinishUploadDeps = {
    user: () => {
      calls.push("user");
      return Promise.resolve(setup.user === undefined ? confirmed : setup.user);
    },
    track: (id) => {
      calls.push(`track ${id}`);
      return Promise.resolve({ data: setup.track === undefined ? pending : setup.track, error: null });
    },
    objectSize: (key) => {
      calls.push(`size ${key}`);
      return Promise.resolve(setup.size === undefined ? 1000 : setup.size);
    },
    discard: (id) => {
      calls.push(`discard ${id}`);
      return Promise.resolve(true);
    },
    rpc: (fn, args) => {
      calls.push(`rpc ${fn} ${args.p_user}`);
      return Promise.resolve(answers[fn] ?? { data: null, error: { message: `unexpected ${fn}` } });
    },
    markUploaded: (id) => {
      calls.push(`uploaded ${id}`);
      return Promise.resolve({ data: [{ id }], error: null });
    },
  };
  return { d, calls };
}

const post = (b: unknown) => new Request("http://x/finish-upload", { method: "POST", body: JSON.stringify(b) });

async function finish(b: unknown, setup: Setup = {}) {
  const { d, calls } = deps(setup);
  const res = await handle(post(b), d);
  return { status: res.status, body: await res.json(), calls };
}

Deno.test("a whole upload within the plan is marked uploaded", async () => {
  const r = await finish({ track_id: TRACK });
  equal({ status: r.status, body: r.body }, { status: 200, body: { ok: true } }, "answer");
  equal(r.calls, [
    "user", `track ${TRACK}`, `size ${KEY}`, `rpc user_bytes ${USER}`, `rpc storage_limit ${USER}`, `uploaded ${TRACK}`,
  ], "steps");
});

Deno.test("the used and allowed storage are read at the same time, and either failing stops the upload", async () => {
  const { d, calls } = deps();
  const plain = d.rpc;
  let bothAsked: boolean | undefined;
  d.rpc = async (fn, args) => {
    const answer = plain(fn, args);
    if (fn === "user_bytes") {
      await Promise.resolve();
      bothAsked = calls.includes(`rpc storage_limit ${USER}`);
    }
    return await answer;
  };
  const res = await handle(post({ track_id: TRACK }), d);
  equal(res.status, 200, "finished");
  equal(bothAsked, true, "the plan size was already asked while the used storage was read");

  for (const failing of ["user_bytes", "storage_limit"]) {
    const r = await finish({ track_id: TRACK }, {
      answers: {
        user_bytes: failing === "user_bytes" ? { data: null, error: { code: "57014" } } : { data: 1000, error: null },
        storage_limit: failing === "storage_limit" ? { data: null, error: { code: "57014" } } : { data: GB, error: null },
      },
    });
    equal(r.status, 500, `${failing} failed`);
    equal(r.calls.includes(`uploaded ${TRACK}`), false, `not marked uploaded when ${failing} failed`);
  }
});

Deno.test("signed-out callers, missing ids and finished tracks change nothing", async () => {
  const signedOut = await finish({ track_id: TRACK }, { user: null });
  equal({ status: signedOut.status, body: signedOut.body }, { status: 401, body: { error: "sign in first" } }, "signed out");
  equal(signedOut.calls, ["user"], "signed out steps");
  equal((await finish({})).status, 400, "no track id");
  const gone = await finish({ track_id: TRACK }, { track: null });
  equal(gone.status, 404, "track not found");
  const done = await finish({ track_id: TRACK }, { track: { ...pending, uploaded: true } });
  equal({ status: done.status, body: done.body }, { status: 200, body: { ok: true } }, "already uploaded");
  equal(done.calls, ["user", `track ${TRACK}`], "already uploaded steps");
});

Deno.test("a missing, short or over-plan upload is not marked uploaded", async () => {
  const missing = await finish({ track_id: TRACK }, { size: null });
  equal({ status: missing.status, body: missing.body }, { status: 409, body: { error: "upload missing" } }, "missing");
  const short = await finish({ track_id: TRACK }, { size: 999 });
  equal({ status: short.status, body: short.body }, { status: 409, body: { error: "size mismatch" } }, "short");
  equal(short.calls.includes(`discard ${TRACK}`), true, "short upload discarded");
  const over = await finish({ track_id: TRACK }, {
    answers: { user_bytes: { data: GB + 1, error: null }, storage_limit: { data: GB, error: null } },
  });
  equal({ status: over.status, body: over.body }, { status: 413, body: { error: "storage quota reached (1 GB)" } }, "over plan");
  equal(over.calls.includes(`discard ${TRACK}`), true, "over-plan upload discarded");
  for (const r of [missing, short, over]) equal(r.calls.includes(`uploaded ${TRACK}`), false, "never marked uploaded");
});

Deno.test("an account with no confirmed email, or an anonymous one, is refused before any database work", async () => {
  const callers: Caller[] = [
    { id: USER },
    { id: USER, email_confirmed_at: null, is_anonymous: false },
    { id: USER, email_confirmed_at: "", is_anonymous: false },
    { id: USER, is_anonymous: true },
    { id: USER, email_confirmed_at: "2026-12-01T09:00:00Z", is_anonymous: true },
  ];
  for (const user of callers) {
    const r = await finish({ track_id: TRACK }, { user });
    equal({ status: r.status, body: r.body }, { status: 403, body: { error: "confirm your email first" } }, JSON.stringify(user));
    equal(r.calls, ["user"], `steps for ${JSON.stringify(user)}`);
  }
});
