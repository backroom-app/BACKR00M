# Handoff 2026-11-24 night (swipe / Go to Album chat)

Follows docs/HANDOFF-2026-11-24-evening.md. Branch create-backend, NOT pushed (push only when the owner says "fixed").
Owner told this chat to stop; another agent takes over. Never run two sign-installs at once (`pgrep -f sign-install`).

## Done (committed, last install has all of it)
- One shared page swipe `PageSwipeDrag` (PageSwipeLanding.swift) for Stats (RadioView), Song Info / lyric meanings (SwipePager) and artist pages (LibraryListsView). A new drag catches a page that is sliding or springing back ("ping pong"). Test: scripts/tests/page-swipe; guard: scripts/page-swipe-one-path.sh.
- `HorizontalPageSwipe(pageCount:)`: no swipe at all on a screen with one page (owner's 7, keep).
- Debug builds add 2 placeholder pages to every artist page: `ArtistPagePlaceholders` + `ArtistPage.placeholder` in LibraryListsView (owner's 8, keep). They show only "Placeholder page N"; owner wants fake albums/songs on them (TODO).
- Go to Album / Go to Artist (Now Playing menu): `LibraryJump.shared.open` closes Now Playing, switches to Library and pushes the page. Lookups: `MediaLibrary.album(containing:)` / `artistName(for:)` (folder albums have their own key; the old key lookup found nothing and Go to Artist fell back to a broken online page, HTTP 400). Owner confirmed both work. Guard: scripts/library-jump-one-path.sh. Phone touch log has "library jump <id | found nothing>".
- Unused queue-screen Go to Album/Artist copies deleted.

## Undone by owner
- Go to Album zooming out of / back into the Library tile (26ea6e58) was reverted (b8b58688). Owner called the last build a "massive regression" and says it was this chat, not the other chat's PageStack rebuild (89335f20). What exactly regressed is NOT known yet: ask the owner first, then compare 0e1194aa..HEAD.

## Open
- Owner's regression report (above).
- Placeholder artist pages need fake content.
- Owner still to answer from the evening handoff: Library edit/reorder arrows meaning; late swipe-back on Stats.
