import type { Caller } from "../_shared/caller.ts";
import type { RpcResult } from "../_shared/lantern.ts";
import { type DbError, handle, MAX_FILE, type SignUploadDeps, type TrackRow } from "./handler.ts";

const USER = "3f2b8c1e-7d4a-4e6b-9a1c-5b8e2d7f0a91";
const DROP = "9a1c5b8e-2d7f-4e6b-8c1e-3f2b7d4a0a91";
const TRACK = "5b8e2d7f-0a91-4e6b-9a1c-3f2b8c1e7d4a";
const GB = 1073741824;

const confirmed: Caller = { id: USER, email_confirmed_at: "2026-12-01T09:00:00Z", is_anonymous: false };

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

type Setup = {
  user?: Caller | null;
  owns?: boolean;
  answers?: Record<string, RpcResult>;
  insertError?: DbError | null;
};

function deps(setup: Setup = {}) {
  const calls: string[] = [];
  const rows: TrackRow[] = [];
  const answers = setup.answers ?? {
    user_bytes: { data: 0, error: null },
    storage_limit: { data: GB, error: null },
  };
  const d: SignUploadDeps = {
    user: () => {
      calls.push("user");
      return Promise.resolve(setup.user === undefined ? confirmed : setup.user);
    },
    ownsDrop: (id) => {
      calls.push(`drop ${id}`);
      return Promise.resolve(setup.owns ?? true);
    },
    sweepStale: (owner) => {
      calls.push(`sweep ${owner}`);
      return Promise.resolve();
    },
    rpc: (fn, args) => {
      calls.push(`rpc ${fn} ${args.p_user}`);
      return Promise.resolve(answers[fn] ?? { data: null, error: { message: `unexpected ${fn}` } });
    },
    insertTrack: (row) => {
      calls.push("insert");
      rows.push(row);
      return Promise.resolve(setup.insertError ?? null);
    },
    presign: (key, bytes) => {
      calls.push(`presign ${bytes}`);
      return Promise.resolve(`https://r2.example/${key}?signed`);
    },
    newId: () => TRACK,
  };
  return { d, calls, rows };
}

const body = { drop_id: DROP, title: "Song", mime: "audio/mpeg", bytes: 1000 };
const post = (b: unknown) => new Request("http://x/sign-upload", { method: "POST", body: JSON.stringify(b) });

async function sign(b: unknown, setup: Setup = {}) {
  const { d, calls, rows } = deps(setup);
  const res = await handle(post(b), d);
  return { status: res.status, body: await res.json(), calls, rows };
}

Deno.test("a signed-in owner gets an upload address for a new track row", async () => {
  const r = await sign(body);
  const key = `u/${USER}/${DROP}/${TRACK}/v1.mp3`;
  equal({ status: r.status, body: r.body }, {
    status: 200,
    body: { track_id: TRACK, upload_url: `https://r2.example/${key}?signed` },
  }, "answer");
  equal(r.rows, [{
    id: TRACK, drop_id: DROP, owner: USER, title: "Song", artist_text: null, r2_key: key, mime: "audio/mpeg", bytes: 1000,
  }], "row written");
  equal(r.calls, [
    "user", `drop ${DROP}`, `sweep ${USER}`, `rpc user_bytes ${USER}`, `rpc storage_limit ${USER}`, "insert", "presign 1000",
  ], "steps");
});

Deno.test("signed-out callers, bad requests and other people's drops get nothing", async () => {
  const signedOut = await sign(body, { user: null });
  equal({ status: signedOut.status, body: signedOut.body }, { status: 401, body: { error: "sign in first" } }, "signed out");
  equal(signedOut.calls, ["user"], "signed out steps");

  for (const bad of [{ ...body, mime: "video/mp4" }, { ...body, bytes: 0 }, { ...body, bytes: 1.5 }, { ...body, title: "" }, null]) {
    const r = await sign(bad);
    equal(r.status, 400, `bad request ${JSON.stringify(bad)}`);
    equal(r.calls, ["user"], "bad request steps");
  }
  const big = await sign({ ...body, bytes: MAX_FILE + 1 });
  equal(big.status, 413, "file too large");

  const notMine = await sign(body, { owns: false });
  equal({ status: notMine.status, body: notMine.body }, { status: 404, body: { error: "drop not found" } }, "other drop");
  equal(notMine.calls, ["user", `drop ${DROP}`], "other drop steps");
});

Deno.test("a full account is refused before any row is written", async () => {
  const r = await sign(body, {
    answers: { user_bytes: { data: GB - 999, error: null }, storage_limit: { data: GB, error: null } },
  });
  equal({ status: r.status, body: r.body }, { status: 413, body: { error: "storage quota reached (1 GB)" } }, "full");
  equal(r.rows, [], "no row");

  const failed = await sign(body, {
    answers: { user_bytes: { data: 0, error: null }, storage_limit: { data: null, error: { code: "42501" } } },
  });
  equal(failed.status, 500, "limit check failed");
  equal(failed.rows, [], "no row after a failed check");
});

Deno.test("the database's own limits answer as storage full or account closing", async () => {
  const full = await sign(body, { insertError: { code: "23514", message: "storage quota reached" } });
  equal({ status: full.status, body: full.body }, { status: 413, body: { error: "storage quota reached (1 GB)" } }, "trigger quota");
  const closing = await sign(body, { insertError: { code: "23514", message: "account is being deleted" } });
  equal({ status: closing.status, body: closing.body }, { status: 409, body: { error: "this account is being deleted" } }, "closing");
  const other = await sign(body, { insertError: { code: "23505", message: "duplicate" } });
  equal(other.status, 400, "other insert error");
  equal(other.calls.includes("presign 1000"), false, "nothing signed after a failed insert");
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
    const r = await sign(body, { user });
    equal({ status: r.status, body: r.body }, { status: 403, body: { error: "confirm your email first" } }, JSON.stringify(user));
    equal(r.calls, ["user"], `steps for ${JSON.stringify(user)}`);
    equal(r.rows, [], "no row");
  }
});
