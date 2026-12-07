const RETRY_DELAYS_MS = [30_000, 120_000, 300_000];
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function callOnce(fetchImpl, url, init) {
  let res;
  try {
    res = await fetchImpl(url, init);
  } catch {
    return { retry: true, error: "weekly recap failed: network" };
  }
  if (res.ok) {
    let made;
    try {
      made = Number(await res.json());
    } catch {
      made = NaN;
    }
    return Number.isFinite(made) ? { made } : { retry: false, error: "weekly recap failed: bad reply" };
  }
  return { retry: res.status >= 500 || res.status === 429, error: `weekly recap failed: ${res.status}` };
}

export async function runWeeklyRecap(env, scheduledTime, fetchImpl = fetch, sleep = wait) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!env.SUPABASE_URL || !key) throw new Error("server misconfigured");
  const weekEnd = new Date(scheduledTime);
  weekEnd.setUTCMinutes(0, 0, 0);
  const headers = { apikey: key, "Content-Type": "application/json" };
  if (key.startsWith("eyJ")) headers.Authorization = `Bearer ${key}`;
  const init = { method: "POST", headers, redirect: "error", body: JSON.stringify({ week_end: weekEnd.toISOString() }) };
  for (let attempt = 0; ; attempt++) {
    const result = await callOnce(fetchImpl, `${env.SUPABASE_URL}/rest/v1/rpc/run_weekly_recap`, init);
    if ("made" in result) return result.made;
    if (!result.retry || attempt >= RETRY_DELAYS_MS.length) throw new Error(result.error);
    await sleep(RETRY_DELAYS_MS[attempt]);
  }
}

export default {
  async scheduled(event, env) {
    try {
      console.log(`weekly recap: ${await runWeeklyRecap(env, event.scheduledTime)} recaps`);
    } catch (e) {
      console.error(e.message);
      throw e;
    }
  },
  async fetch() {
    return new Response("Not found", { status: 404 });
  },
};
