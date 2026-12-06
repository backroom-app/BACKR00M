// POST {}  -> { deleted: true }   (409 while an upload started in the last 30 minutes may still land in R2)
// In-app account deletion (App Review 5.1.1(v)): removes every R2 object under
// the caller's prefix, then the auth user; the database rows cascade from it.
import { adminClient, cors, deleteObject, json, listKeys, userClient } from "../_shared/r2.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  const { data: { user } } = await userClient(req).auth.getUser();
  if (!user) return json({ error: "sign in first" }, 401);

  const admin = adminClient();
  const { data: pending, error: pendErr } = await admin.from("tracks")
    .select("id").eq("owner", user.id).eq("uploaded", false)
    .gt("created_at", new Date(Date.now() - 30 * 60_000).toISOString()).limit(1);
  if (pendErr) {
    console.error(pendErr);
    return json({ error: "could not delete account" }, 500);
  }
  if (pending?.length) return json({ error: "an upload is still in progress; try again in 30 minutes" }, 409);

  // Objects first: if this fails part-way the account still exists and the user can retry.
  // Listing the prefix also finds objects with no row, and a table select would stop at 1000 rows.
  try {
    for (const key of await listKeys(`u/${user.id}/`)) await deleteObject(key);
  } catch (e) {
    console.error(e);
    return json({ error: "could not delete audio" }, 500);
  }

  const { error: delErr } = await admin.auth.admin.deleteUser(user.id);
  if (delErr) {
    console.error(delErr);
    return json({ error: "could not delete account" }, 500);
  }
  return json({ deleted: true });
});
