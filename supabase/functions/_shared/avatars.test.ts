import { removeAvatars } from "./avatars.ts";

function fake(objects: string[], failList = false, failRemove = false) {
  const left = [...objects];
  const removed: string[] = [];
  const asked: string[] = [];
  const client = {
    storage: {
      from: (bucket: string) => ({
        list: (folder: string) => {
          asked.push(`${bucket}:${folder}`);
          if (failList) return Promise.resolve({ data: null, error: { message: "down" } });
          const mine = left.filter((p) => p.startsWith(`${folder}/`)).map((p) => ({ name: p.slice(folder.length + 1) }));
          return Promise.resolve({ data: mine, error: null });
        },
        remove: (paths: string[]) => {
          if (failRemove) return Promise.resolve({ data: null, error: { message: "down" } });
          for (const p of paths) {
            removed.push(p);
            left.splice(left.indexOf(p), 1);
          }
          return Promise.resolve({ data: [], error: null });
        },
      }),
    },
  };
  return { client: client as never, removed, left, asked };
}

Deno.test("deleting an account removes every avatar object in that user's folder and no one else's", async () => {
  const f = fake(["u1/aaaaaaaa.jpg", "u1/bbbbbbbb.jpg", "u2/cccccccc.jpg"]);
  await removeAvatars(f.client, "u1");
  if (JSON.stringify(f.removed) !== JSON.stringify(["u1/aaaaaaaa.jpg", "u1/bbbbbbbb.jpg"])) throw new Error(`removed ${f.removed}`);
  if (JSON.stringify(f.left) !== JSON.stringify(["u2/cccccccc.jpg"])) throw new Error(`left ${f.left}`);
  if (f.asked[0] !== "avatars:u1") throw new Error(`asked ${f.asked}`);
});

Deno.test("no avatar is fine", async () => {
  await removeAvatars(fake([]).client, "u1");
});

Deno.test("a failing list or remove stops the deletion", async () => {
  for (const [l, r] of [[true, false], [false, true]]) {
    let failed = false;
    try {
      await removeAvatars(fake(["u1/aaaaaaaa.jpg"], l, r).client, "u1");
    } catch {
      failed = true;
    }
    if (!failed) throw new Error("a storage failure did not stop the account deletion");
  }
});
