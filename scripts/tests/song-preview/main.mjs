import { songPreview, songID } from "./song-preview.mjs";

let failed = 0;
const check = (ok, what) => { if (!ok) { failed += 1; console.log("FAIL: " + what); } };

const espresso = {
  trackName: "Espresso",
  artistName: "Sabrina Carpenter",
  collectionName: "Short n' Sweet",
  releaseDate: "2024-04-11T12:00:00Z",
  primaryGenreName: "Pop",
  trackTimeMillis: 175000,
  artworkUrl100: "https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/aa/bb/cc/cover.jpg/100x100bb.jpg",
};
const full = songPreview(espresso);
check(full?.title === "Espresso", "title is the song name");
check(full?.description === "Sabrina Carpenter · Short n' Sweet · 2024 · Pop · 2:55. Play it in Backroom: open this link on your iPhone. Backroom is a music app where you keep your own library, upload your own edits and share them.",
      "the description has the artist, album, year, genre, length and what Backroom is: " + full?.description);
check(full?.description.length > "Sabrina Carpenter · Short n' Sweet · 2024. Play it in Backroom.".length + 80, "more text than the round 3 draft");
check(full?.image === "https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/aa/bb/cc/cover.jpg/600x600bb.jpg", "big cover: " + full?.image);

const bare = songPreview({ trackName: "Untitled", artistName: "Someone" });
check(bare?.description === "Someone. Play it in Backroom: open this link on your iPhone. Backroom is a music app where you keep your own library, upload your own edits and share them.",
      "missing facts are left out: " + bare?.description);
check(bare?.image === null, "no cover without artwork");
check(songPreview({ ...espresso, trackTimeMillis: 3725000 })?.description.includes(" · 1:02:05."), "hour-long songs");
check(songPreview({ ...espresso, releaseDate: "soon" })?.description.startsWith("Sabrina Carpenter · Short n' Sweet · Pop · 2:55."), "a bad date is left out");
check(songPreview({ ...espresso, artworkUrl100: "https://evil.example/x/100x100bb.jpg" })?.image === null, "covers only from Apple's image host");
check(songPreview({ ...espresso, artworkUrl100: "javascript:alert(1)//100x100bb.jpg" })?.image === null, "no script addresses");
check(songPreview({ artistName: "Someone" }) === null, "no preview without a song name");
check(songPreview(undefined) === null, "no preview without a song");

check(songID("/s/1752214923") === "1752214923", "song number from the path");
check(songID("/s/1752214923/") === "1752214923", "trailing slash");
check(songID("/S/1752214923") === "1752214923", "folder in capitals");
check(songID("/s/0175") === null, "leading zero refused");
check(songID("/s/12a") === null, "letters refused");
check(songID("/s/" + "9".repeat(16)) === null, "too long refused");
check(songID("/u/1752214923") === null, "profile folder is not a song");
check(songID("/s/1752214923/more") === null, "extra folders refused");

if (failed > 0) process.exit(1);
console.log("song-preview: all passed");
