import type { SupabaseClient } from "npm:@supabase/supabase-js@2.45.4";

export async function removeAvatars(admin: Pick<SupabaseClient, "storage">, userId: string): Promise<void> {
  const bucket = admin.storage.from("avatars");
  for (let round = 0; round < 20; round++) {
    const { data, error } = await bucket.list(userId, { limit: 100 });
    if (error) throw new Error(`list avatars: ${error.message}`);
    if (!data || data.length === 0) return;
    const { error: removeError } = await bucket.remove(data.map((o) => `${userId}/${o.name}`));
    if (removeError) throw new Error(`remove avatars: ${removeError.message}`);
  }
  throw new Error("too many avatar objects");
}
