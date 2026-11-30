export async function runWeeklyRecap(env, scheduledTime, fetchImpl = fetch) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!env.SUPABASE_URL || !key) throw new Error("server misconfigured");
  const weekEnd = new Date(scheduledTime);
  weekEnd.setUTCMinutes(0, 0, 0);
  const headers = { apikey: key, "Content-Type": "application/json" };
  if (key.startsWith("eyJ")) headers.Authorization = `Bearer ${key}`;
  const res = await fetchImpl(`${env.SUPABASE_URL}/rest/v1/rpc/run_weekly_recap`, {
    method: "POST",
    headers,
    body: JSON.stringify({ week_end: weekEnd.toISOString() }),
  });
  if (!res.ok) throw new Error(`weekly recap failed: ${res.status}`);
  return Number(await res.json());
}

export default {
  async scheduled(event, env, ctx) {
    ctx.waitUntil(runWeeklyRecap(env, event.scheduledTime).then((made) => console.log(`weekly recap: ${made} recaps`)));
  },
  async fetch() {
    return new Response("Not found", { status: 404 });
  },
};
