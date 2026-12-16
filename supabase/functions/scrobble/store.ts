import type { Rpc } from "../_shared/lantern.ts";

export type Play = {
  artist: string;
  track: string;
  album?: string;
  album_artist?: string;
  ts?: number;
  duration?: number | null;
};

export type KeyInfo = { secret: string; suspended: boolean; name: string };
export type TokenSession =
  | { status: "ok"; name: string; sk: string }
  | { status: "invalid" | "expired" | "unauthorized" };
export type UserInfo =
  | { readable: false }
  | {
    readable: true;
    id: string;
    name: string;
    registered: number;
    playcount: number;
    artist_count: number;
    track_count: number;
    album_count: number;
  };
export type RecentRow = { artist: string; track: string; album: string; ts: number; loved: boolean };
export type Recent = {
  total: number;
  tracks: RecentRow[];
  now: { artist: string; track: string; album: string; loved: boolean } | null;
};
export type TopRow = { artist: string; name: string | null; playcount: number; rank: number };
export type Top = { total: number; rows: TopRow[] };
export type Chart = "artist" | "track" | "album";

export interface Store {
  key(apiKey: string): Promise<KeyInfo | null>;
  newKey(owner: string, name: string): Promise<{ api_key: string; secret: string }>;
  newToken(apiKey: string): Promise<string>;
  approveToken(token: string, user: string): Promise<string | null>;
  sessionFromToken(apiKey: string, token: string): Promise<TokenSession>;
  sessionForUser(apiKey: string, user: string): Promise<{ name: string; sk: string }>;
  appSession(user: string): Promise<{ api_key: string; secret: string; name: string; sk: string }>;
  session(apiKey: string, sk: string): Promise<{ user_id: string; name: string } | null>;
  userEmail(name: string): Promise<string | null>;
  add(user: string, apiKey: string, plays: Play[]): Promise<("ok" | "daily")[]>;
  nowPlaying(user: string, play: Play): Promise<void>;
  love(user: string, artist: string, track: string, loved: boolean): Promise<void>;
  setPublic(user: string, open: boolean): Promise<void>;
  user(name: string | null, viewer: string | null): Promise<UserInfo | null>;
  recent(user: string, from: number | null, to: number | null, limit: number, page: number): Promise<Recent>;
  top(user: string, chart: Chart, since: number | null, limit: number, page: number): Promise<Top>;
}

export class StoreFailed extends Error {}

function first<T>(data: unknown): T | null {
  if (Array.isArray(data)) return (data[0] ?? null) as T | null;
  return (data ?? null) as T | null;
}

export function rpcStore(rpc: Rpc): Store {
  const call = async (fn: string, args: Record<string, unknown>) => {
    const { data, error } = await rpc(fn, args);
    if (error) throw new StoreFailed(`${fn}: ${error.message ?? error.code ?? "failed"}`);
    return data;
  };
  return {
    key: async (apiKey) => first<KeyInfo>(await call("scrobble_key", { p_api_key: apiKey })),
    newKey: async (owner, name) => {
      const row = first<{ api_key: string; secret: string }>(await call("scrobble_new_key", { p_owner: owner, p_name: name }));
      if (!row) throw new StoreFailed("scrobble_new_key: no key");
      return row;
    },
    newToken: async (apiKey) => String(await call("scrobble_new_token", { p_api_key: apiKey })),
    approveToken: async (token, user) =>
      (await call("scrobble_approve_token", { p_token: token, p_user: user })) as string | null,
    sessionFromToken: async (apiKey, token) =>
      first<TokenSession>(await call("scrobble_session_from_token", { p_api_key: apiKey, p_token: token })) ??
        { status: "invalid" },
    sessionForUser: async (apiKey, user) => {
      const row = first<{ name: string; sk: string }>(await call("scrobble_session_for_user", { p_api_key: apiKey, p_user: user }));
      if (!row) throw new StoreFailed("scrobble_session_for_user: no session");
      return row;
    },
    appSession: async (user) => {
      const row = first<{ api_key: string; secret: string; name: string; sk: string }>(
        await call("scrobble_app_session", { p_user: user }),
      );
      if (!row) throw new StoreFailed("scrobble_app_session: no session");
      return row;
    },
    session: async (apiKey, sk) => first(await call("scrobble_session", { p_api_key: apiKey, p_sk: sk })),
    userEmail: async (name) => (await call("scrobble_user_email", { p_name: name })) as string | null,
    add: async (user, apiKey, plays) =>
      (await call("scrobble_add", { p_user: user, p_api_key: apiKey, p_items: plays })) as ("ok" | "daily")[],
    nowPlaying: async (user, play) => {
      await call("scrobble_now", { p_user: user, p_item: play });
    },
    love: async (user, artist, track, loved) => {
      await call("scrobble_love", { p_user: user, p_artist: artist, p_track: track, p_loved: loved });
    },
    setPublic: async (user, open) => {
      await call("scrobble_set_public", { p_user: user, p_public: open });
    },
    user: async (name, viewer) => (await call("scrobble_user", { p_name: name, p_viewer: viewer })) as UserInfo | null,
    recent: async (user, from, to, limit, page) =>
      (await call("scrobble_recent", { p_user: user, p_from: from, p_to: to, p_limit: limit, p_page: page })) as Recent,
    top: async (user, chart, since, limit, page) =>
      (await call("scrobble_top", { p_user: user, p_kind: chart, p_since: since, p_limit: limit, p_page: page })) as Top,
  };
}
