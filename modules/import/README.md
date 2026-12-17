# Import module

Says where to sign in to Spotify (`signIn`: Spotify's own page with Exportify's public app key; Backroom adds its own PKCE code, catches the answer before Exportify's page loads and trades the code itself, so neither the user nor this module ever deals with Exportify) and reads playlists and liked songs for Import Library: Spotify (Web API, with the token Backroom got at sign-in), YouTube Music (its browse call, made by Backroom inside the signed-in page) and export files (`readPage`, `readFile`). It never makes a request and never sees a sign-in, a code or a token: Backroom checks each request it asks for (the service's own server, reading only) and makes it. Kept here until the owner creates `backroom-app/import`; then this folder moves there as the repo's root.

`node test-offline.mjs` checks it with sample replies (the gate runs it as `scripts/tests/import-module.test.sh`).
