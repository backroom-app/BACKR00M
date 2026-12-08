const about = "Play it in Backroom: open this link on your iPhone. Backroom is a music app where you keep your own library, upload your own edits and share them.";
const appleImage = /^https:\/\/[a-z0-9-]+(\.[a-z0-9-]+)*\.mzstatic\.com\/[^"'()<>\s\\]+$/;

export function songID(path) {
  const parts = String(path).split("/").filter(Boolean);
  if (parts.length !== 2 || parts[0].toLowerCase() !== "s") return null;
  return /^[1-9][0-9]{0,14}$/.test(parts[1]) ? parts[1] : null;
}

function length(ms) {
  if (!Number.isFinite(ms) || ms <= 0) return "";
  const all = Math.round(ms / 1000);
  const hours = Math.floor(all / 3600);
  const minutes = Math.floor((all % 3600) / 60);
  const seconds = String(all % 60).padStart(2, "0");
  return hours > 0 ? `${hours}:${String(minutes).padStart(2, "0")}:${seconds}` : `${minutes}:${seconds}`;
}

export function songPreview(song) {
  if (!song || typeof song.trackName !== "string" || !song.trackName) return null;
  const year = String(song.releaseDate || "").slice(0, 4);
  const facts = [
    song.artistName,
    song.collectionName,
    /^[0-9]{4}$/.test(year) ? year : "",
    song.primaryGenreName,
    length(song.trackTimeMillis),
  ].filter((fact) => typeof fact === "string" && fact.length > 0);
  const art = String(song.artworkUrl100 || "").replace(/\/[0-9]+x[0-9]+bb\./, "/600x600bb.");
  return {
    title: song.trackName,
    description: (facts.length ? facts.join(" · ") + ". " : "") + about,
    image: appleImage.test(art) ? art : null,
  };
}
