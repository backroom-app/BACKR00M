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

export async function sendRecapPushes(env, fetchImpl = fetch) {
  const secret = env.SEND_PUSH_SECRET || env.SUPABASE_SERVICE_ROLE_KEY;
  if (!env.SUPABASE_URL || !secret) return "push skipped: server misconfigured";
  try {
    const res = await fetchImpl(`${env.SUPABASE_URL}/functions/v1/send-push`, {
      method: "POST",
      redirect: "error",
      headers: { Authorization: `Bearer ${secret}`, "Content-Type": "application/json" },
      body: "{}",
    });
    if (!res.ok) return `push failed: ${res.status}`;
    const answer = await res.json();
    return `pushes: ${Number(answer.sent) || 0} sent, ${Number(answer.dropped) || 0} dropped, ${Number(answer.failed) || 0} failed`;
  } catch {
    return "push failed: network";
  }
}

export async function purgeRemovedAudio(env, fetchImpl = fetch) {
  const secret = env.PURGE_SECRET || env.SUPABASE_SERVICE_ROLE_KEY;
  if (!env.SUPABASE_URL || !secret) return "purge skipped: server misconfigured";
  try {
    const res = await fetchImpl(`${env.SUPABASE_URL}/functions/v1/purge-removed`, {
      method: "POST",
      redirect: "error",
      headers: { Authorization: `Bearer ${secret}`, "Content-Type": "application/json" },
      body: "{}",
    });
    if (!res.ok) return `purge failed: ${res.status}`;
    const answer = await res.json();
    return `taken-down audio: ${Number(answer.removed) || 0} files deleted`;
  } catch {
    return "purge failed: network";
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
    console.log(await sendRecapPushes(env));
    console.log(await purgeRemovedAudio(env));
  },
  async fetch() {
    return new Response("Not found", { status: 404 });
  },
};
