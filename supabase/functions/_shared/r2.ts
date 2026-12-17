// Shared helpers: Cloudflare R2 presigning (S3 API) and Supabase clients.
// R2 keys only ever live in Edge Function secrets, never in the app:
//   R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY, R2_BUCKET
import { AwsClient, AwsV4Signer } from "npm:aws4fetch@1.0.20";
import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2.45.4";

const env = (k: string) => {
  const v = Deno.env.get(k);
  if (!v) {
    console.error(`missing secret ${k}`);
    throw new Error("server misconfigured");
  }
  return v;
};

const r2 = () =>
  new AwsClient({
    accessKeyId: env("R2_ACCESS_KEY_ID"),
    secretAccessKey: env("R2_SECRET_ACCESS_KEY"),
    service: "s3",
    region: "auto",
  });

const objectURL = (key: string) =>
  `https://${env("R2_ACCOUNT_ID")}.r2.cloudflarestorage.com/${env("R2_BUCKET")}/${
    key.split("/").map(encodeURIComponent).join("/")
  }`;

/** The query a presigned address carries. `inline` makes R2 answer with Content-Disposition: inline and Cache-Control: no-store. */
export function signingQuery(seconds: number, inline: boolean): string {
  const query = new URLSearchParams({ "X-Amz-Expires": String(seconds) });
  if (inline) {
    query.set("response-content-disposition", "inline");
    query.set("response-cache-control", "no-store");
  }
  return query.toString();
}

/** A presigned URL for one object, valid `seconds`. With contentLength, R2 accepts only a body of exactly that many bytes. */
export async function presign(
  method: "GET" | "PUT",
  key: string,
  seconds: number,
  contentLength?: number,
  inline = false,
): Promise<string> {
  const signer = new AwsV4Signer({
    url: `${objectURL(key)}?${signingQuery(seconds, inline)}`,
    method,
    headers: contentLength === undefined ? {} : { "content-length": String(contentLength) },
    accessKeyId: env("R2_ACCESS_KEY_ID"),
    secretAccessKey: env("R2_SECRET_ACCESS_KEY"),
    service: "s3",
    region: "auto",
    signQuery: true,
    allHeaders: true,
  });
  return (await signer.sign()).url.toString();
}

async function deleteWith(client: AwsClient, key: string): Promise<void> {
  const res = await client.fetch(objectURL(key), { method: "DELETE" });
  if (!res.ok && res.status !== 404) throw new Error(`R2 delete ${res.status}`);
}

export async function deleteObject(key: string): Promise<void> {
  await deleteWith(r2(), key);
}

/** Runs `work` on every item, at most `limit` at once. After the first failure no new item starts; it rethrows once the running ones end. */
export async function eachLimited<T>(items: T[], limit: number, work: (item: T) => Promise<void>): Promise<void> {
  let next = 0;
  let failure: { error: unknown } | undefined;
  const worker = async () => {
    while (!failure && next < items.length) {
      const item = items[next++];
      try {
        await work(item);
      } catch (error) {
        failure ??= { error };
      }
    }
  };
  await Promise.all(Array.from({ length: Math.max(1, Math.min(limit, items.length)) }, worker));
  if (failure) throw failure.error;
}

/** Deletes every key (a missing one counts as deleted), 16 at a time over one R2 client. */
export async function deleteObjects(keys: string[], concurrency = 16): Promise<void> {
  const client = r2();
  await eachLimited(keys, concurrency, (key) => deleteWith(client, key));
}

export async function discardTrack(trackId: string, key: string): Promise<boolean> {
  try {
    await deleteObject(key);
    const { error } = await adminClient().from("tracks").delete().eq("id", trackId);
    if (error) throw error;
    return true;
  } catch (e) {
    console.error(e);
    return false;
  }
}

export async function headObjectSize(key: string): Promise<number | null> {
  const res = await r2().fetch(objectURL(key), { method: "HEAD" });
  if (res.status === 404) return null;
  const length = res.headers.get("content-length");
  if (!res.ok || length === null || !/^\d+$/.test(length)) throw new Error("storage error");
  return Number(length);
}

/** Every object key under `prefix`, following ListObjectsV2 pages (1000 keys each). */
export async function listKeys(prefix: string): Promise<string[]> {
  const keys: string[] = [];
  let token: string | undefined;
  do {
    const query = new URLSearchParams({ "list-type": "2", prefix });
    if (token) query.set("continuation-token", token);
    const res = await r2().fetch(
      `https://${env("R2_ACCOUNT_ID")}.r2.cloudflarestorage.com/${env("R2_BUCKET")}?${query.toString()}`,
    );
    if (!res.ok) throw new Error(`R2 list ${res.status}`);
    const xml = await res.text();
    // Keys are our own UUID paths, so no XML unescaping is needed.
    for (const m of xml.matchAll(/<Key>([^<]+)<\/Key>/g)) keys.push(m[1]);
    token = xml.match(/<NextContinuationToken>([^<]+)<\/NextContinuationToken>/)?.[1];
  } while (token);
  return keys;
}

/** A client acting as the caller (row-level security applies). */
export function userClient(req: Request): SupabaseClient {
  return createClient(env("SUPABASE_URL"), env("SUPABASE_ANON_KEY"), {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
}

/** Full access: only for checks the caller can't do under RLS (share tokens, account deletion). */
export function adminClient(): SupabaseClient {
  return createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"));
}

export const cors = {
  "Access-Control-Allow-Origin": "https://joinbackroom.app",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Vary": "Origin",
};

export const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
