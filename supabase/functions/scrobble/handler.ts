import {
  type Answer,
  ApiError,
  dateText,
  type Format,
  formatOf,
  type Params,
  profileCode,
  readParams,
  render,
  renderError,
  signedBy,
} from "./protocol.ts";
import type { Chart, KeyInfo, Play, Store } from "./store.ts";

export type ScrobbleDeps = {
  store: Store;
  now: () => number;
  callerId: (req: Request) => Promise<string | null>;
  passwordUser: (email: string, password: string) => Promise<string | null>;
  log?: (line: string) => void;
};

const MAX_BODY = 256 * 1024;
const MAX_TEXT = 1024;
const TOO_OLD = 14 * 86400;
const TOO_NEW = 10 * 60;
const SITE = "https://joinbackroom.app";

const IGNORED: Readonly<Record<number, string>> = Object.freeze({
  0: "",
  1: "Artist was ignored",
  2: "Track was ignored",
  3: "Timestamp was too old",
  4: "Timestamp was too new",
  5: "Daily scrobble limit exceeded",
});

const PERIODS: Readonly<Record<string, number | null>> = Object.freeze({
  overall: null,
  "7day": 7,
  "1month": 30,
  "3month": 90,
  "6month": 180,
  "12month": 365,
});

type Call = {
  req: Request;
  params: Params;
  deps: ScrobbleDeps;
  apiKey: string;
  key: KeyInfo;
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json; charset=utf-8" } });
}

function images(): { size: string; "#text": string }[] {
  return ["small", "medium", "large", "extralarge"].map((size) => ({ size, "#text": "" }));
}

function needs(params: Params, ...names: string[]): void {
  for (const name of names) {
    if (params[name] === undefined) throw new ApiError(6, `Invalid parameters - Your request is missing the [${name}] parameter`);
  }
}

function needsPost(req: Request): void {
  if (req.method !== "POST") throw new ApiError(6, "Invalid parameters - This method must be called with HTTP POST");
}

function needsSignature(call: Call): void {
  if (!call.params.api_sig || !signedBy(call.params, call.key.secret)) throw new ApiError(13);
}

async function sessionUser(call: Call): Promise<{ user_id: string; name: string }> {
  needs(call.params, "sk");
  needsSignature(call);
  const session = await call.deps.store.session(call.apiKey, call.params.sk);
  if (!session) throw new ApiError(9);
  return session;
}

async function viewer(call: Call): Promise<{ user_id: string; name: string } | null> {
  return call.params.sk === undefined ? null : await sessionUser(call);
}

function whole(text: string | undefined, fallback: number, min: number, max: number): number {
  if (text === undefined || text === "") return fallback;
  if (!/^-?\d+$/.test(text)) throw new ApiError(6, "Invalid parameters - Numbers only");
  return Math.min(Math.max(Number(text), min), max);
}

function optionalTime(text: string | undefined): number | null {
  if (text === undefined || text === "") return null;
  if (!/^\d+$/.test(text)) throw new ApiError(6, "Invalid parameters - Timestamps are whole seconds");
  return Number(text);
}

function corrected(text: string): Record<string, string> {
  return { corrected: "0", "#text": text };
}

function ignoredFor(play: Play, now: number): number {
  if (!play.artist || play.artist.length > MAX_TEXT) return 1;
  if (!play.track || play.track.length > MAX_TEXT) return 2;
  if (play.ts !== undefined && play.ts < now - TOO_OLD) return 3;
  if (play.ts !== undefined && play.ts > now + TOO_NEW) return 4;
  return 0;
}

function playFrom(fields: Params): Play {
  const durationText = fields.duration ?? "";
  const duration = /^\d+$/.test(durationText) && Number(durationText) <= 86400 ? Number(durationText) : null;
  return {
    artist: (fields.artist ?? "").trim(),
    track: (fields.track ?? "").trim(),
    album: (fields.album ?? "").trim().slice(0, MAX_TEXT),
    album_artist: (fields.albumArtist ?? "").trim().slice(0, MAX_TEXT),
    duration,
  };
}

function scrobbleFields(params: Params): Params[] {
  const byIndex = new Map<number, Params>();
  const pattern = /^([A-Za-z]+)\[(\d+)\]$/;
  for (const [name, value] of Object.entries(params)) {
    const match = pattern.exec(name);
    if (!match) continue;
    const index = Number(match[2]);
    if (index >= 50) throw new ApiError(6, "Invalid parameters - At most 50 scrobbles per request");
    const fields = byIndex.get(index) ?? {};
    fields[match[1]] = value;
    byIndex.set(index, fields);
  }
  if (byIndex.size === 0 && params.artist !== undefined) {
    byIndex.set(0, { artist: params.artist, track: params.track, timestamp: params.timestamp, album: params.album, albumArtist: params.albumArtist, duration: params.duration } as Params);
  }
  const list = [...byIndex.entries()].sort((a, b) => a[0] - b[0]).map(([, fields]) => fields);
  if (list.length === 0) throw new ApiError(6, "Invalid parameters - Your request is missing the [artist] parameter");
  for (const fields of list) {
    for (const name of ["artist", "track", "timestamp"]) {
      if (fields[name] === undefined) throw new ApiError(6, `Invalid parameters - Your request is missing the [${name}] parameter`);
    }
    if (!/^\d+$/.test(fields.timestamp)) throw new ApiError(6, "Invalid parameters - Timestamps are whole seconds");
  }
  return list;
}

async function scrobble(call: Call): Promise<Answer> {
  needsPost(call.req);
  const list = scrobbleFields(call.params);
  const user = await sessionUser(call);
  const now = call.deps.now();
  const plays = list.map((fields) => ({ ...playFrom(fields), ts: Number(fields.timestamp) }));
  const codes = plays.map((play) => ignoredFor(play, now));
  const kept = plays.filter((_, i) => codes[i] === 0);
  const answers = kept.length ? await call.deps.store.add(user.user_id, call.apiKey, kept) : [];
  let next = 0;
  for (let i = 0; i < codes.length; i++) {
    if (codes[i] === 0 && answers[next++] === "daily") codes[i] = 5;
  }
  const rows = plays.map((play, i) => ({
    artist: corrected(play.artist),
    album: corrected(play.album ?? ""),
    track: corrected(play.track),
    ignoredMessage: { code: String(codes[i]), "#text": IGNORED[codes[i]] },
    albumArtist: corrected(play.album_artist ?? ""),
    timestamp: String(play.ts),
  }));
  const accepted = codes.filter((c) => c === 0).length;
  return {
    scrobbles: {
      scrobble: rows.length === 1 ? rows[0] : rows,
      "@attr": { ignored: rows.length - accepted, accepted },
    },
  };
}

async function updateNowPlaying(call: Call): Promise<Answer> {
  needsPost(call.req);
  needs(call.params, "artist", "track");
  const user = await sessionUser(call);
  const play = playFrom(call.params);
  const code = ignoredFor(play, call.deps.now());
  if (code === 0) await call.deps.store.nowPlaying(user.user_id, play);
  return {
    nowplaying: {
      artist: corrected(play.artist),
      track: corrected(play.track),
      ignoredMessage: { code: String(code), "#text": IGNORED[code] },
      albumArtist: corrected(play.album_artist ?? ""),
      album: corrected(play.album ?? ""),
    },
  };
}

async function love(call: Call, loved: boolean): Promise<Answer> {
  needsPost(call.req);
  needs(call.params, "artist", "track");
  const user = await sessionUser(call);
  const artist = call.params.artist.trim();
  const track = call.params.track.trim();
  if (!artist || !track || artist.length > MAX_TEXT || track.length > MAX_TEXT) {
    throw new ApiError(6, "Invalid parameters - Artist and track are needed");
  }
  await call.deps.store.love(user.user_id, artist, track, loved);
  return {};
}

async function readableUser(call: Call) {
  const me = await viewer(call);
  const name = call.params.user?.trim() || null;
  if (!name && !me) throw new ApiError(6, "Invalid parameters - Your request is missing the [user] parameter");
  const info = await call.deps.store.user(name, me?.user_id ?? null);
  if (!info) throw new ApiError(6, "User not found");
  if (!info.readable) throw new ApiError(17);
  return info;
}

async function userInfo(call: Call): Promise<Answer> {
  const info = await readableUser(call);
  const code = profileCode(info.id);
  return {
    user: {
      name: info.name,
      age: "0",
      subscriber: "0",
      realname: "",
      bootstrap: "0",
      playcount: String(info.playcount),
      artist_count: String(info.artist_count),
      playlists: "0",
      track_count: String(info.track_count),
      album_count: String(info.album_count),
      image: images(),
      registered: { unixtime: String(info.registered), "#text": info.registered },
      country: "None",
      gender: "n",
      url: code ? `${SITE}/u/${code}` : "",
      type: "user",
    },
  };
}

function pages(user: string, total: number, page: number, limit: number) {
  return {
    user,
    totalPages: String(Math.ceil(total / limit)),
    page: String(page),
    perPage: String(limit),
    total: String(total),
  };
}

async function recentTracks(call: Call): Promise<Answer> {
  const info = await readableUser(call);
  const limit = whole(call.params.limit, 50, 1, 200);
  const page = whole(call.params.page, 1, 1, 1_000_000);
  const from = optionalTime(call.params.from);
  const to = optionalTime(call.params.to);
  const extended = call.params.extended === "1" || call.params.extended === "true";
  const recent = await call.deps.store.recent(info.id, from, to, limit, page);
  const row = (r: { artist: string; track: string; album: string; loved: boolean }) => ({
    artist: extended ? { url: "", name: r.artist, image: images(), mbid: "" } : { mbid: "", "#text": r.artist },
    streamable: "0",
    image: images(),
    mbid: "",
    album: { mbid: "", "#text": r.album },
    name: r.track,
    ...(extended ? { loved: r.loved ? "1" : "0" } : {}),
    url: "",
  });
  const tracks: Record<string, unknown>[] = [];
  if (recent.now) tracks.push({ ...row(recent.now), "@attr": { nowplaying: "true" } });
  for (const r of recent.tracks) tracks.push({ ...row(r), date: { uts: String(r.ts), "#text": dateText(r.ts) } });
  return { recenttracks: { track: tracks, "@attr": pages(info.name, recent.total, page, limit) } };
}

async function top(call: Call, chart: Chart): Promise<Answer> {
  const info = await readableUser(call);
  const period = (call.params.period ?? "overall").toLowerCase();
  if (!(period in PERIODS)) throw new ApiError(6, "Invalid parameters - Unknown period");
  const days = PERIODS[period];
  const since = days === null ? null : call.deps.now() - days * 86400;
  const limit = whole(call.params.limit, 50, 1, 1000);
  const page = whole(call.params.page, 1, 1, 1_000_000);
  const answer = await call.deps.store.top(info.id, chart, since, limit, page);
  const attr = pages(info.name, answer.total, page, limit);
  const artistOf = (name: string) => ({ url: "", name, mbid: "" });
  if (chart === "artist") {
    return {
      topartists: {
        artist: answer.rows.map((r) => ({
          streamable: "0",
          image: images(),
          mbid: "",
          url: "",
          playcount: String(r.playcount),
          "@attr": { rank: String(r.rank) },
          name: r.artist,
        })),
        "@attr": attr,
      },
    };
  }
  if (chart === "track") {
    return {
      toptracks: {
        track: answer.rows.map((r) => ({
          streamable: { fulltrack: "0", "#text": "0" },
          mbid: "",
          name: r.name ?? "",
          image: images(),
          artist: artistOf(r.artist),
          url: "",
          duration: "0",
          "@attr": { rank: String(r.rank) },
          playcount: String(r.playcount),
        })),
        "@attr": attr,
      },
    };
  }
  return {
    topalbums: {
      album: answer.rows.map((r) => ({
        artist: artistOf(r.artist),
        image: images(),
        mbid: "",
        url: "",
        playcount: String(r.playcount),
        "@attr": { rank: String(r.rank) },
        name: r.name ?? "",
      })),
      "@attr": attr,
    },
  };
}

async function getToken(call: Call): Promise<Answer> {
  if (call.params.api_sig !== undefined) needsSignature(call);
  return { token: await call.deps.store.newToken(call.apiKey) };
}

function sessionAnswer(name: string, sk: string): Answer {
  return { session: { name, key: sk, subscriber: 0 } };
}

async function getSession(call: Call): Promise<Answer> {
  needs(call.params, "token");
  needsSignature(call);
  const result = await call.deps.store.sessionFromToken(call.apiKey, call.params.token);
  if (result.status === "unauthorized") throw new ApiError(14);
  if (result.status === "expired") throw new ApiError(15);
  if (result.status !== "ok") throw new ApiError(4, "Invalid authentication token supplied");
  return sessionAnswer(result.name, result.sk);
}

async function getMobileSession(call: Call): Promise<Answer> {
  needsPost(call.req);
  needs(call.params, "username", "password");
  needsSignature(call);
  const username = call.params.username.trim();
  const email = username.includes("@") ? username : await call.deps.store.userEmail(username);
  const user = email ? await call.deps.passwordUser(email, call.params.password) : null;
  if (!user) throw new ApiError(4, "Authentication Failed - Invalid username or password");
  const session = await call.deps.store.sessionForUser(call.apiKey, user);
  return sessionAnswer(session.name, session.sk);
}

const METHODS: Readonly<Record<string, (call: Call) => Promise<Answer>>> = Object.freeze({
  "auth.gettoken": getToken,
  "auth.getsession": getSession,
  "auth.getmobilesession": getMobileSession,
  "track.scrobble": scrobble,
  "track.updatenowplaying": updateNowPlaying,
  "track.love": (call: Call) => love(call, true),
  "track.unlove": (call: Call) => love(call, false),
  "user.getinfo": userInfo,
  "user.getrecenttracks": recentTracks,
  "user.gettopartists": (call: Call) => top(call, "artist"),
  "user.gettoptracks": (call: Call) => top(call, "track"),
  "user.gettopalbums": (call: Call) => top(call, "album"),
});

async function api(req: Request, deps: ScrobbleDeps): Promise<Response> {
  let format: Format = formatOf(Object.fromEntries(new URL(req.url).searchParams));
  try {
    if (req.method !== "GET" && req.method !== "POST") throw new ApiError(6, "Invalid parameters - GET or POST only");
    const params = await readParams(req, MAX_BODY);
    if (!params) throw new ApiError(6, "Invalid parameters - The request is too large");
    format = formatOf(params);
    if (!params.method) throw new ApiError(6, "Invalid parameters - Your request is missing the [method] parameter");
    const method = METHODS[params.method.toLowerCase()];
    if (!method) throw new ApiError(3);
    const apiKey = (params.api_key ?? "").toLowerCase();
    const key = /^[0-9a-f]{32}$/.test(apiKey) ? await deps.store.key(apiKey) : null;
    if (!key) throw new ApiError(10);
    if (key.suspended) throw new ApiError(26);
    return render(await method({ req, params, deps, apiKey, key }), format);
  } catch (error) {
    if (error instanceof ApiError) return renderError(error, format);
    deps.log?.(`scrobble: ${error instanceof Error ? error.message : String(error)}`);
    return renderError(new ApiError(8), format);
  }
}

async function bodyObject(req: Request): Promise<Record<string, unknown>> {
  const raw = await req.text();
  if (raw.length > 4096) return {};
  try {
    const value = raw ? JSON.parse(raw) : {};
    return value && typeof value === "object" && !Array.isArray(value) ? value : {};
  } catch {
    return {};
  }
}

async function account(req: Request, route: string, deps: ScrobbleDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const user = await deps.callerId(req);
  if (!user) return json({ error: "sign in to Backroom first" }, 401);
  const body = await bodyObject(req);
  try {
    if (route === "keys") {
      const name = typeof body.name === "string" ? body.name.trim() : "";
      if (!name || name.length > 100) return json({ error: "name your app (1 to 100 letters)" }, 400);
      const made = await deps.store.newKey(user, name);
      return json({ api_key: made.api_key, shared_secret: made.secret, name });
    }
    if (route === "approve") {
      const token = typeof body.token === "string" ? body.token.toLowerCase() : "";
      if (!/^[0-9a-f]{32}$/.test(token)) return json({ error: "no such token" }, 400);
      const app = await deps.store.approveToken(token, user);
      return app === null ? json({ error: "this sign-in link has expired or was already used" }, 410) : json({ app });
    }
    if (route === "privacy") {
      if (typeof body.public !== "boolean") return json({ error: "say public true or false" }, 400);
      await deps.store.setPublic(user, body.public);
      return json({ public: body.public });
    }
    if (route === "app-session") {
      const made = await deps.store.appSession(user);
      return json({ api_key: made.api_key, shared_secret: made.secret, name: made.name, key: made.sk });
    }
  } catch (error) {
    deps.log?.(`scrobble account: ${error instanceof Error ? error.message : String(error)}`);
    return json({ error: "could not reach the scrobble store" }, 500);
  }
  return json({ error: "not found" }, 404);
}

export function handle(req: Request, deps: ScrobbleDeps): Promise<Response> {
  const path = new URL(req.url).pathname.replace(/\/+$/, "");
  const accountRoute = /\/api\/([a-z-]+)$/.exec(path);
  if (accountRoute) return account(req, accountRoute[1], deps);
  return api(req, deps);
}
