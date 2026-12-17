# Scrobbling module

Sends the songs you play to Last.fm and ListenBrainz (`scrobbleTargets`, `nowPlaying`, `scrobble`). Backroom keeps when a play counts, the queues and the Last.fm sign-in; it hands this module its Last.fm keys as stand-ins only when the module is Backroom's own pinned copy. Kept here until the owner creates `backroom-app/scrobble`; then this folder moves there as the repo's root.

`node test-offline.mjs` checks it with sample replies (the gate runs it as `scripts/tests/scrobble-module.test.sh`).
