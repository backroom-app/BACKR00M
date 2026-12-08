import { songPreview, songID } from "../lib/song-preview.js";

export async function onRequestGet({ request, env }) {
  const url = new URL(request.url);
  const page = await env.ASSETS.fetch(new URL("/s", url));
  const id = songID(url.pathname);
  if (!id || !page.ok) return page;
  let preview = null;
  try {
    const reply = await fetch(`https://itunes.apple.com/lookup?id=${id}`, { cf: { cacheTtl: 86400, cacheEverything: true } });
    if (reply.ok) preview = songPreview((await reply.json()).results?.[0]);
  } catch {
    preview = null;
  }
  if (!preview) return page;
  const content = (value) => ({ element(tag) { tag.setAttribute("content", value); } });
  let rewriter = new HTMLRewriter()
    .on("title", { element(tag) { tag.setInnerContent(`${preview.title} - Backroom`); } })
    .on('meta[name="description"]', content(preview.description))
    .on('meta[property="og:title"]', content(preview.title))
    .on('meta[property="og:description"]', content(preview.description));
  if (preview.image) rewriter = rewriter.on('meta[property="og:image"]', content(preview.image));
  return rewriter.transform(page);
}
