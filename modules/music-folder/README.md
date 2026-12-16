# Music Folder

Play the music on your Mac (or any computer at home) on your iPhone with Backroom. Your files stay on your computer; Backroom plays them over your Wi-Fi, and can download any of them to your iPhone.

Kept here until the owner creates `backroom-app/music-folder`; then this folder moves there as the repo's root. `node test-offline.mjs` checks the module (the gate runs it as `scripts/tests/music-folder-module.test.sh`).

## Set it up (about two minutes)

**On your Mac**

1. Download [`share-music.command`](share-music.command).
2. In Finder, right-click it and choose **Open**, then **Open** again. (macOS asks this once for scripts from the internet. Double-click works after that.)
3. Press **Return** to share your Music folder, or drag another folder into the window first.
4. If macOS asks whether `caddy` may accept incoming connections, choose **Allow**.
5. The window shows an address like `http://my-mac.local:8080/k2f9…`. Leave the window open.

**On your iPhone**

1. In Backroom, go to **Settings › Modules › Add Module** and paste:
   `https://raw.githubusercontent.com/backroom-app/music-folder/main/modules/music-folder.js`
2. Open **Music Folder** in the module list and type the address from your Mac into **Music folder address**.
3. Search for a song. The first search reads your folder, which takes a moment for a big library.

If iOS asks to let Backroom find devices on your local network, choose **Allow**.

## What the script does

It's a short script you can read before running it. It:

- downloads [Caddy](https://caddyserver.com), a free open-source web server, the first time only, from Caddy's official GitHub release, and checks it against the fingerprint written in the script;
- shares **only the folder you picked**, read-only: nothing on your iPhone can change or delete your files;
- puts a random key in the address, so a device on your network without the address gets "not found";
- hides files and folders whose names start with a dot;
- keeps your Mac awake while it shares, and stops sharing when you close the window or press Control-C.

Nothing is installed system-wide and nothing starts by itself later. To remove it, delete `~/Library/Application Support/Backroom Share`.

## Good to know

- Your iPhone and Mac must be on the same Wi-Fi. Away from home, use something like Tailscale with an `https://` address.
- Folders laid out as `Artist/Album/01 Song.flac` show the best names. A `cover.jpg` or `folder.jpg` in an album folder becomes its cover.
- New songs show up within ten minutes, or right away after you reopen Backroom.
- FLAC, MP3, AAC/M4A, ALAC, WAV and AIFF play. OGG and Opus files are skipped, since iPhone can't play them.
- Already run your own web server? Any server that lists folders as JSON the way Caddy's `file_server browse` does works too.

## Privacy

The module talks only to the address you type. It never sees your Backroom library, history, location or account.
