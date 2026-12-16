import { createClient } from "npm:@supabase/supabase-js@2.45.4";
import { adminRpc, callerId } from "../_shared/lantern.ts";
import { handle } from "./handler.ts";
import { rpcStore } from "./store.ts";

const store = rpcStore(adminRpc);

async function passwordUser(email: string, password: string): Promise<string | null> {
  const url = Deno.env.get("SUPABASE_URL");
  const anon = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anon || !email || !password || password.length > 200) return null;
  const client = createClient(url, anon, { auth: { persistSession: false, autoRefreshToken: false } });
  const { data, error } = await client.auth.signInWithPassword({ email, password });
  if (error || !data.user || data.user.is_anonymous) return null;
  await client.auth.signOut({ scope: "local" }).catch(() => {});
  return data.user.id;
}

Deno.serve((req) =>
  handle(req, {
    store,
    now: () => Math.floor(Date.now() / 1000),
    callerId,
    passwordUser,
    log: (line) => console.error(line),
  })
);
