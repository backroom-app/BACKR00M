# Handoff 2026-11-24 evening (buttons/favorites/share/swipe chat)

Follows docs/HANDOFF-2026-11-24-buttons.md. Branch create-backend, NOT pushed (push only when the owner says "fixed").
Another chat (album open lag) works in the same repo: never run two sign-installs at once (`pgrep -f sign-install` first).

## Done this chat (committed, installed on the phone)
- Favorite stars: one source `FavoriteSymbol` (menu "Favorite" = empty star, "Unfavorite" = slashed). Gate: favorite-symbol*.
- Favorites live in `Favorites.json` (Music folder), plain list of song paths (streamed songs by id), `FavoritesFile`; tracked by AppDataRegistry. Gate: favorites-file.
- Song Info: Save only, no Cancel (owner).
- Share text "Title: Artist" from `ShareText`. Gate: share-text*.
- Page swipes (Stats, Song Info `SwipePager`, artist pages): one landing rule `PageSwipeLanding` (flicks count), slower shared slide, page pan wins over list scroll (shouldBeRequiredToFailBy). Gate: page-swipe*.
- Debug touch log (Documents/amr-touch.log) has "page swipe began/refused/failed" and "stats swipe ended dx v armed caught a->b" lines. Pull with devicectl copy from appDataContainer com.thirdparty.musicreplica.

## Waiting on the last install
- "Page swipes win over list scrolling": installed; ask the owner if late swipe-backs still fail. Ask the owner if swiping back late still fails; read the swipe lines in the touch log first.

## Open, owner to answer in the new chat
1. Go to Artist / Go to Album from Now Playing (sheet in NowPlayingView `.sheet(item: $destination)`, `TrackDestination`): page is black, owner wants the system look; Go to Album is slow and opens blank (cause unknown, not instrumented; the other chat's `TransitionEndProbe` change in LocalAlbumView may matter). Options: (a) close Now Playing and push the page in Library like Apple Music, (b) keep the sheet with system background. Owner: discuss after handoff.
2. Reorder (owner decided): an EDIT icon next to Recently Added's reload icon in Library. Edit mode = drag albums to reorder, plus an up arrow / down arrow. Not built. Confirm with the owner what the arrows do (flip the whole order newest/oldest first, or move one album up/down) before building; the order must persist.
3. Owner: Library album opening "doesn't register my tap" / swipe back does not go back (same feel as the Stats swipe). The other chat owns album open; tell it or check its state. Stats/pager/artist swipe undo is done (c7af4f6b).
4. Owner wants "ping pong": swiping back and forth very fast on Stats must never get stuck between two pages. Touch log (Nov 24 ~15:50): a new drag that starts while the page is springing BACK after a cancel is not "caught" (caught only covers forward slides via pendingPage), so dragX jumps to the raw finger value; a reversed fast swipe can then land as cancelled. Fix in RadioView swipeChanged/swipeEnded + SwipePager: catch the return spring too (track the live offset, start the next drag from it), and test the rule in scripts/tests/page-swipe.
