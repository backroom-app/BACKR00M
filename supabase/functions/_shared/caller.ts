import { json } from "./r2.ts";

export type Caller = { id: string; is_anonymous?: boolean; email_confirmed_at?: string | null };

export function storageRefusal(user: Caller): Response | null {
  if (user.is_anonymous || !user.email_confirmed_at) return json({ error: "confirm your email first" }, 403);
  return null;
}
