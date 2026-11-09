// POST {}  -> { deleted: true }
// In-app account deletion (App Review 5.1.1(v)): removes every R2 object the
// caller uploaded, then the auth user; the database rows cascade from it.
import { adminClient, cors, deleteObject, json, userClient } from "../_shared/r2.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const { data: { user } } = await userClient(req).auth.getUser();
  if (!user) return json({ error: "sign in first" }, 401);

  const admin = adminClient();
  const { data: tracks, error } = await admin.from("tracks").select("r2_key").eq("owner", user.id);
  if (error) return json({ error: error.message }, 500);
  // Objects first: if this fails part-way the account still exists and the user can retry.
  for (const t of tracks ?? []) await deleteObject(t.r2_key);

  const { error: delErr } = await admin.auth.admin.deleteUser(user.id);
  if (delErr) return json({ error: delErr.message }, 500);
  return json({ deleted: true });
});
