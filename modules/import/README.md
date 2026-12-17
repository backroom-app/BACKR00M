# Import module

Reads playlists and liked songs for Import Library: Spotify (Web API, with the token Backroom catches at sign-in), YouTube Music (its browse call, made by Backroom inside the signed-in page) and export files (`readPage`, `readFile`). It never makes a request and never sees a sign-in: Backroom checks each request it asks for (the service's own server, reading only) and makes it. Kept here until the owner creates `backroom-app/import`; then this folder moves there as the repo's root.

`node test-offline.mjs` checks it with sample replies (the gate runs it as `scripts/tests/import-module.test.sh`).
