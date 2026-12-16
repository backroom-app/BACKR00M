import { handle, type ScrobbleDeps } from "./handler.ts";
import { signature } from "./protocol.ts";
import type { Play, Store, TokenSession } from "./store.ts";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

const KEY = "0123456789abcdef0123456789abcdef";
const SECRET = "fedcba9876543210fedcba9876543210";
const NOW = 1_800_000_000;
const MAYA = "11111111-2222-4333-8444-555555555555";
const OTHER = "99999999-2222-4333-8444-555555555555";

type Saved = Play & { user: string };

function memory() {
  const tokens = new Map<string, { user: string | null; expired?: boolean }>();
  const sessions = new Map<string, string>();
  const plays: Saved[] = [];
  const loves = new Set<string>();
  const now: Record<string, Play> = {};
  let dailyRoom = 2800;
  let publicProfile = false;
  let counter = 0;
  const hex = () => (++counter).toString(16).padStart(32, "a");
  const names: Record<string, string> = { [MAYA]: "maya", [OTHER]: "jo" };
  const store: Store = {
    key: (apiKey) => Promise.resolve(apiKey === KEY ? { secret: SECRET, suspended: false, name: "Tester" } : null),
    newKey: (_owner, _name) => Promise.resolve({ api_key: hex(), secret: hex() }),
    newToken: () => {
      const t = hex();
      tokens.set(t, { user: null });
      return Promise.resolve(t);
    },
    approveToken: (token, user) => {
      const t = tokens.get(token);
      if (!t || t.user) return Promise.resolve(null);
      t.user = user;
      return Promise.resolve("Tester");
    },
    sessionFromToken: (_apiKey, token): Promise<TokenSession> => {
      const t = tokens.get(token);
      if (!t) return Promise.resolve({ status: "invalid" });
      if (t.expired) return Promise.resolve({ status: "expired" });
      if (!t.user) return Promise.resolve({ status: "unauthorized" });
      tokens.delete(token);
      const sk = hex();
      sessions.set(sk, t.user);
      return Promise.resolve({ status: "ok", name: names[t.user], sk });
    },
    sessionForUser: (_apiKey, user) => {
      const sk = hex();
      sessions.set(sk, user);
      return Promise.resolve({ name: names[user], sk });
    },
    appSession: (user) => {
      const sk = hex();
      sessions.set(sk, user);
      return Promise.resolve({ api_key: KEY, secret: SECRET, name: names[user], sk });
    },
    session: (_apiKey, sk) => {
      const user = sessions.get(sk);
      return Promise.resolve(user ? { user_id: user, name: names[user] } : null);
    },
    userEmail: (name) => Promise.resolve(name === "maya" ? "maya@example.com" : null),
    add: (user, _apiKey, list) =>
      Promise.resolve(list.map((p) => {
        if (dailyRoom <= 0) return "daily" as const;
        dailyRoom--;
        plays.push({ ...p, user });
        return "ok" as const;
      })),
    nowPlaying: (user, play) => {
      now[user] = play;
      return Promise.resolve();
    },
    love: (user, artist, track, loved) => {
      const k = `${user}|${artist.toLowerCase()}|${track.toLowerCase()}`;
      if (loved) loves.add(k);
      else loves.delete(k);
      return Promise.resolve();
    },
    setPublic: (_user, open) => {
      publicProfile = open;
      return Promise.resolve();
    },
    user: (name, viewer) => {
      const id = name === null ? viewer : name === "maya" ? MAYA : name === "jo" ? OTHER : null;
      if (!id) return Promise.resolve(null);
      if (id !== viewer && !publicProfile) return Promise.resolve({ readable: false });
      const mine = plays.filter((p) => p.user === id);
      return Promise.resolve({
        readable: true,
        id,
        name: names[id],
        registered: 1767323045,
        playcount: mine.length,
        artist_count: new Set(mine.map((p) => p.artist)).size,
        track_count: new Set(mine.map((p) => p.track)).size,
        album_count: 1,
      });
    },
    recent: (user, _from, _to, limit, page) => {
      const mine = plays.filter((p) => p.user === user).sort((a, b) => (b.ts ?? 0) - (a.ts ?? 0));
      const n = now[user];
      return Promise.resolve({
        total: mine.length,
        tracks: mine.slice((page - 1) * limit, page * limit).map((p) => ({
          artist: p.artist,
          track: p.track,
          album: p.album ?? "",
          ts: p.ts ?? 0,
          loved: loves.has(`${user}|${p.artist.toLowerCase()}|${p.track.toLowerCase()}`),
        })),
        now: n && page === 1 ? { artist: n.artist, track: n.track, album: n.album ?? "", loved: false } : null,
      });
    },
    top: (_user, chart, since, _limit, _page) => {
      lastTop = { chart, since };
      return Promise.resolve({ total: 1, rows: [{ artist: "SZA", name: chart === "artist" ? null : "SOS", playcount: 7, rank: 1 }] });
    },
  };
  let lastTop: { chart: string; since: number | null } | null = null;
  return {
    store,
    plays,
    loves,
    now,
    tokens,
    lastTop: () => lastTop,
    fillDay: (left: number) => (dailyRoom = left),
  };
}

function deps(m = memory(), caller: string | null = MAYA): ScrobbleDeps {
  return {
    store: m.store,
    now: () => NOW,
    callerId: () => Promise.resolve(caller),
    passwordUser: (email, password) => Promise.resolve(email === "maya@example.com" && password === "right" ? MAYA : null),
  };
}

const BASE = "https://x.supabase.co/functions/v1/scrobble/2.0/";

function signed(params: Record<string, string>): Record<string, string> {
  const all = { api_key: KEY, ...params };
  return { ...all, api_sig: signature(all, SECRET) };
}

function post(params: Record<string, string>) {
  return new Request(BASE, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams(params).toString(),
  });
}

function get(params: Record<string, string>) {
  return new Request(`${BASE}?${new URLSearchParams(params)}`);
}

async function session(m: ReturnType<typeof memory>, user = MAYA): Promise<string> {
  return (await m.store.sessionForUser(KEY, user)).sk;
}

Deno.test("a bad or missing api key, method or format is answered with Last.fm's error codes", async () => {
  const d = deps();
  const noKey = await handle(get({ method: "user.getInfo", user: "maya" }), d);
  equal(noKey.status, 403, "no key status");
  equal(await noKey.text(), '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="failed"><error code="10">Invalid API key - You must be granted a valid key by Backroom</error></lfm>', "no key, XML by default");
  equal(await (await handle(get({ method: "user.getInfo", api_key: "f".repeat(32), format: "json" }), d)).json(), { error: 10, message: "Invalid API key - You must be granted a valid key by Backroom" }, "unknown key, JSON");
  equal((await (await handle(get({ method: "artist.getInfo", api_key: KEY, format: "json" }), d)).json()).error, 3, "a method not built");
  equal((await (await handle(get({ api_key: KEY, format: "json" }), d)).json()).error, 6, "no method");
  const suspended = memory();
  suspended.store.key = () => Promise.resolve({ secret: SECRET, suspended: true, name: "Bad" });
  equal((await (await handle(get({ method: "user.getInfo", api_key: KEY, format: "json" }), deps(suspended))).json()).error, 26, "suspended key");
});

Deno.test("web sign-in: getToken, the user approves in Backroom, getSession hands out a session key once", async () => {
  const m = memory();
  const d = deps(m);
  const token = (await (await handle(get({ method: "auth.getToken", api_key: KEY, format: "json" }), d)).json()).token;
  equal(typeof token, "string", "auth.getToken answers {token}");
  const early = await (await handle(get({ ...signed({ method: "auth.getSession", token }), format: "json" }), d)).json();
  equal(early.error, 14, "a token not yet approved");
  const unsigned = await (await handle(get({ method: "auth.getSession", api_key: KEY, token, format: "json" }), d)).json();
  equal(unsigned.error, 13, "getSession without api_sig");
  const approve = await handle(new Request("https://x/functions/v1/scrobble/api/approve", { method: "POST", body: JSON.stringify({ token }) }), d);
  equal(await approve.json(), { app: "Tester" }, "approving names the app");
  const xmlSession = await (await handle(get(signed({ method: "auth.getSession", token })), d)).text();
  const sk = /<key>([0-9a-f]{32})<\/key>/.exec(xmlSession)?.[1];
  equal(xmlSession, `<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="ok"><session><name>maya</name><key>${sk}</key><subscriber>0</subscriber></session></lfm>`, "the documented session answer");
  equal((await (await handle(get({ ...signed({ method: "auth.getSession", token }), format: "json" }), d)).json()).error, 4, "the token is spent");
  m.tokens.set("e".repeat(32), { user: MAYA, expired: true });
  equal((await (await handle(get({ ...signed({ method: "auth.getSession", token: "e".repeat(32) }), format: "json" }), d)).json()).error, 15, "an expired token");
  const signedOut = deps(m, null);
  equal((await handle(new Request("https://x/scrobble/api/approve", { method: "POST", body: JSON.stringify({ token }) }), signedOut)).status, 401, "approving needs a Backroom sign-in");
});

Deno.test("mobile sign-in takes a handle or an email and the password, by POST only", async () => {
  const d = deps();
  const byHandle = await (await handle(post({ ...signed({ method: "auth.getMobileSession", username: "maya", password: "right" }), format: "json" }), d)).json();
  equal(byHandle.session.name, "maya", "by handle");
  equal(byHandle.session.subscriber, 0, "subscriber");
  equal(/^[0-9a-f]{32}$/.test(byHandle.session.key), true, "a 32-letter session key");
  const byEmail = await (await handle(post({ ...signed({ method: "auth.getMobileSession", username: "maya@example.com", password: "right" }), format: "json" }), d)).json();
  equal(byEmail.session.name, "maya", "by email");
  equal((await (await handle(post({ ...signed({ method: "auth.getMobileSession", username: "maya", password: "wrong" }), format: "json" }), d)).json()).error, 4, "wrong password");
  equal((await (await handle(get({ ...signed({ method: "auth.getMobileSession", username: "maya", password: "right" }), format: "json" }), d)).json()).error, 6, "GET");
});

Deno.test("track.scrobble takes a batch with Last.fm's answer, one scrobble as an object and many as a list", async () => {
  const m = memory();
  const d = deps(m);
  const sk = await session(m);
  const one = await (await handle(post({ ...signed({ method: "track.scrobble", sk, "artist[0]": "Hirsch Effekt", "track[0]": "Lifnej", "timestamp[0]": String(NOW - 60) }), format: "json" }), d)).json();
  equal(one, {
    scrobbles: {
      scrobble: {
        artist: { corrected: "0", "#text": "Hirsch Effekt" },
        album: { corrected: "0", "#text": "" },
        track: { corrected: "0", "#text": "Lifnej" },
        ignoredMessage: { code: "0", "#text": "" },
        albumArtist: { corrected: "0", "#text": "" },
        timestamp: String(NOW - 60),
      },
      "@attr": { ignored: 0, accepted: 1 },
    },
  }, "the documented one-scrobble answer");
  const batch: Record<string, string> = { method: "track.scrobble", sk };
  const rows = [
    ["SZA", "Saturn", NOW - 300, "SOS"],
    ["", "No Artist", NOW - 200, ""],
    ["Drake", "Old", NOW - 15 * 86400, ""],
    ["Drake", "Future", NOW + 3600, ""],
    ["Frank Ocean", "Nights", NOW - 100, "Blonde"],
  ] as const;
  rows.forEach(([artist, track, ts, album], i) => {
    batch[`artist[${i}]`] = artist;
    batch[`track[${i}]`] = track;
    batch[`timestamp[${i}]`] = String(ts);
    batch[`album[${i}]`] = album;
  });
  m.fillDay(1);
  const many = await (await handle(post({ ...signed(batch), format: "json" }), d)).json();
  equal(many.scrobbles["@attr"], { ignored: 4, accepted: 1 }, "accepted and ignored counts");
  equal(many.scrobbles.scrobble.map((s: { ignoredMessage: { code: string } }) => s.ignoredMessage.code), ["0", "1", "3", "4", "5"], "ignored codes: artist, too old, too new, daily cap");
  equal(many.scrobbles.scrobble[4].ignoredMessage["#text"], "Daily scrobble limit exceeded", "the daily cap's words");
  equal(m.plays.map((p) => p.track), ["Lifnej", "Saturn"], "only accepted plays are kept");
  equal(m.plays[1].album, "SOS", "the album is kept");
});

Deno.test("track.scrobble refuses GET, a bad signature, a bad session key, a missing field and more than 50", async () => {
  const m = memory();
  const d = deps(m);
  const sk = await session(m);
  const one = { method: "track.scrobble", sk, artist: "A", track: "T", timestamp: String(NOW) };
  const code = async (req: Request) => (await (await handle(req, d)).json()).error;
  equal(await code(get({ ...signed(one), format: "json" })), 6, "GET");
  equal(await code(post({ ...signed(one), api_sig: "0".repeat(32), format: "json" })), 13, "a wrong api_sig");
  equal(await code(post({ ...signed({ ...one, sk: "b".repeat(32) }), format: "json" })), 9, "an unknown session key");
  equal(await code(post({ ...signed({ method: "track.scrobble", sk, "artist[0]": "A", "timestamp[0]": String(NOW) }), format: "json" })), 6, "no track");
  equal(await code(post({ ...signed({ method: "track.scrobble", sk, "artist[50]": "A", "track[50]": "T", "timestamp[50]": String(NOW) }), format: "json" })), 6, "index 50");
  equal(m.plays.length, 0, "nothing refused is kept");
  const plain = await (await handle(post({ ...signed(one), format: "json" }), d)).json();
  equal(plain.scrobbles["@attr"].accepted, 1, "the unindexed single form");
});

Deno.test("now playing, love and unlove answer like Last.fm and show in recent tracks", async () => {
  const m = memory();
  const d = deps(m);
  const sk = await session(m);
  const now = await (await handle(post({ ...signed({ method: "track.updateNowPlaying", sk, artist: "Frank Ocean", track: "Nights", album: "Blonde", duration: "307" }), format: "json" }), d)).json();
  equal(now, {
    nowplaying: {
      artist: { corrected: "0", "#text": "Frank Ocean" },
      track: { corrected: "0", "#text": "Nights" },
      ignoredMessage: { code: "0", "#text": "" },
      albumArtist: { corrected: "0", "#text": "" },
      album: { corrected: "0", "#text": "Blonde" },
    },
  }, "the now playing answer");
  equal(m.now[MAYA].duration, 307, "the length is kept");
  await handle(post({ ...signed({ method: "track.scrobble", sk, artist: "SZA", track: "Saturn", timestamp: String(NOW - 120), album: "SOS" }) }), d);
  const loved = await handle(post({ ...signed({ method: "track.love", sk, artist: "sza", track: "saturn" }) }), d);
  equal(await loved.text(), '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="ok"></lfm>', "track.love's answer");
  equal(await (await handle(post({ ...signed({ method: "track.love", sk, artist: "SZA", track: "Saturn" }), format: "json" }), d)).json(), {}, "JSON love");
  const recent = await (await handle(get({ ...signed({ method: "user.getRecentTracks", user: "maya", sk, extended: "1" }), format: "json" }), d)).json();
  equal(recent.recenttracks["@attr"], { user: "maya", totalPages: "1", page: "1", perPage: "50", total: "1" }, "paging");
  equal(recent.recenttracks.track[0]["@attr"], { nowplaying: "true" }, "now playing first");
  equal(recent.recenttracks.track[1].loved, "1", "loved, extended");
  equal(recent.recenttracks.track[1].artist.name, "SZA", "extended artist");
  equal(recent.recenttracks.track[1].date, { uts: String(NOW - 120), "#text": "15 Jan 2027, 07:58" }, "the play date");
  await handle(post({ ...signed({ method: "track.unlove", sk, artist: "SZA", track: "Saturn" }) }), d);
  equal(m.loves.size, 0, "unlove");
});

Deno.test("user reads: private unless the owner asks with their session or made it public", async () => {
  const m = memory();
  const d = deps(m);
  const read = async (params: Record<string, string>) => await (await handle(get({ api_key: KEY, format: "json", ...params }), d)).json();
  equal((await read({ method: "user.getInfo", user: "maya" })).error, 17, "someone else's private profile");
  equal((await read({ method: "user.getInfo", user: "nobody" })).error, 6, "an unknown user");
  equal((await read({ method: "user.getInfo" })).error, 6, "no user and no session");
  const sk = await session(m);
  const mine = await (await handle(get({ ...signed({ method: "user.getInfo", sk }), format: "json" }), d)).json();
  equal(mine.user.name, "maya", "your own info with no user name");
  equal(mine.user.registered, { unixtime: "1767323045", "#text": 1767323045 }, "registered");
  equal(mine.user.url.startsWith("https://joinbackroom.app/u/"), true, "the profile link");
  equal((await read({ method: "user.getInfo", user: "maya", sk, api_sig: "0".repeat(32) })).error, 13, "a session read needs api_sig");
  await m.store.setPublic(MAYA, true);
  equal((await read({ method: "user.getInfo", user: "maya" })).user.playcount, "0", "a public profile");
});

Deno.test("top charts take Last.fm's periods and answer in its shapes", async () => {
  const m = memory();
  m.store.setPublic(MAYA, true);
  const d = deps(m);
  const read = async (params: Record<string, string>) => await (await handle(get({ api_key: KEY, format: "json", user: "maya", ...params }), d)).json();
  const artists = await read({ method: "user.getTopArtists", period: "7day" });
  equal(m.lastTop(), { chart: "artist", since: NOW - 7 * 86400 }, "seven days back");
  equal(artists.topartists.artist[0], { streamable: "0", image: [{ size: "small", "#text": "" }, { size: "medium", "#text": "" }, { size: "large", "#text": "" }, { size: "extralarge", "#text": "" }], mbid: "", url: "", playcount: "7", "@attr": { rank: "1" }, name: "SZA" }, "an artist row");
  equal(artists.topartists["@attr"].user, "maya", "chart owner");
  const tracks = await read({ method: "user.getTopTracks" });
  equal(m.lastTop(), { chart: "track", since: null }, "overall by default");
  equal(tracks.toptracks.track[0].artist, { url: "", name: "SZA", mbid: "" }, "a track's artist");
  equal(tracks.toptracks.track[0].name, "SOS", "a track's name");
  const albums = await read({ method: "user.getTopAlbums", period: "12month" });
  equal(albums.topalbums.album[0].name, "SOS", "an album row");
  equal((await read({ method: "user.getTopAlbums", period: "2week" })).error, 6, "an unknown period");
  const xmlChart = await (await handle(get({ api_key: KEY, user: "maya", method: "user.getTopArtists", limit: "1" }), d)).text();
  equal(xmlChart.includes('<topartists user="maya" totalPages="1" page="1" perPage="1" total="1"><artist rank="1">'), true, "XML chart attributes");
});

Deno.test("signed-in Backroom users make developer keys and the app's own session; nobody else can", async () => {
  const d = deps();
  const keys = await handle(new Request("https://x/scrobble/api/keys", { method: "POST", body: JSON.stringify({ name: "My Scrobbler" }) }), d);
  const made = await keys.json();
  equal(/^[0-9a-f]{32}$/.test(made.api_key) && /^[0-9a-f]{32}$/.test(made.shared_secret), true, "an api key and shared secret");
  equal((await handle(new Request("https://x/scrobble/api/keys", { method: "POST", body: "{}" }), d)).status, 400, "a key needs a name");
  equal((await handle(new Request("https://x/scrobble/api/keys", { method: "POST", body: JSON.stringify({ name: "X" }) }), deps(memory(), null))).status, 401, "signed out");
  const app = await (await handle(new Request("https://x/scrobble/api/app-session", { method: "POST" }), d)).json();
  equal(app.name, "maya", "the app session's name");
  equal(typeof app.key === "string" && typeof app.shared_secret === "string", true, "the app session's key and secret");
  equal((await handle(new Request("https://x/scrobble/api/privacy", { method: "POST", body: JSON.stringify({ public: "yes" }) }), d)).status, 400, "privacy takes true or false");
  equal((await handle(new Request("https://x/scrobble/api/keys"), d)).status, 405, "GET");
});
