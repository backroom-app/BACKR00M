y mo# Settings page copy (BackendSettingsView)

Screen title: **Settings**. Close button: **xmark icon** (top-left).

Edit any label below, save, and paste the whole file back in chat. Reference
by section + row (e.g. "Mod settings → row 3 label"). Dynamic rows (archive
contents, missing songs, artwork albums) are marked [dynamic] — don't rename.

---

## Section: Last.fm

- Field: `API key`
- Field: `Secret` (secure)
- (when signed out)
  - Field: `last.fm username`
  - Field: `last.fm password` (secure)
  - Button: `Connect` / while busy: `Connecting…`
  - Hint (when credentials missing): `Fill in API key & Secret`
- (when signed in)
  - Row: `Connected as` + username
  - Button (destructive): `Sign out`
- Footer: `Create a key/secret: last.fm/api/account` (CLICKING RED HYPERLINK OPENS IN DEFAULT BROWSER)
- Alert title: `Last.fm` — Button: `OK`

## Section: Spotify — result ordering

- Field: `Client ID`
- Field: `Client Secret` (secure)
- Toggle: `Use Spotify search result ranking` (disabled until credentials entered)
- Status (when configured): `Connected` / or the error text
- Footer: `Create a client id/secret: developer.spotify.com/dashboard` (SAME FUNCTIONALITY AS LAST.FM LINK

## Section: Mod settings

- Row 1 toggle: `Lockscreen lyrics`
  - Desc: `Time synced lyrics show on lock screen with fullscreen animated album art`
- Row 3 toggle: `Hide iOS 27 toolbar background`
- Row 4 toggle: `Hide iOS 27 merged tab bar`
- Row 5 toggle: `Use animated album art as wallpaper`
  - Desc: `Whenever the app is open it displays the same animated album art regardless of what song is playing`
  - Sub-row (when on): `Pinned: <title — artist>` / Button: `Clear` / or `No cover chosen — each song shows its own (or none).` / Button: `Use current song`
- Row 6 toggle: `Tick-free art morph (spike)`
  - Desc: `Artwork rides the bar's own animation instead of the per-tick follower. Experimental — off unless testing.`
- Row 7 toggle: `Track volume normalization`
  - Desc: `Makes quiet songs louder and loud songs quiter.` (IF THE DESC IS WRONG DONT CHANGE IT)
- Row 8 toggle: `Waveform playback bar in Now Playing`
- Row 9 toggle: `Skip downloads for older track [v#] versions`
- Row 10 segmented: `Library grid` — options: `3 columns` / `4 columns`

## Section: Files & Organization

- Button: `Import audio, folders, or zip files`
- Button: `Manage Music files`
- Button (when 2+ albums): `Merge split albums…`

## Section: Archived Songs

- Empty state: `No archived songs`
- [dynamic] per file: filename + size, restore icon, delete icon
- Button (destructive): `Empty Archive (<N> file[s])`
- Footer: `Any songs deleted are kept in archive until cleared.`
- Alert: `Are you sure?` — `Delete Permanently` / `Cancel` — message names the file count.

## Section: Album artwork

- (only when an album has choices) [dynamic] album rows + cover pickers
- Footer: `Choose the Library disc cover, or change the covers discs use. Albums (AI IS THIS WRONG?) by default show the cover most used.`

## Section: Library database

- Button (destructive): `Regenerate Database`
- Scanning state: `Scanning files…` / `Reloading songs…`
- Empty state: `No missing songs`
- [dynamic] `<N> missing song[s]` + per-song rows + `Remove all <N> missing songs`
- Footer: `Each file's parsed tags live in Library Database.json, inside this app's Files folder. Songs whose audio file was deleted still show here until removed.`
- Alert: `Regenerate Database?` — `Regenerate` / `Cancel`
- Alert: `Database` — `OK`

modify the stats tab so i can swipe left or right to cycle through a bunch of views. first will show my total Scrobbles, Artists, Albums, Tracks, then all my recently played songs below (same format as search results). it'll show trailing before the. 3dot button when i played it (35 mins ago, 3 hours ago, 13 Oct 5:14 PM). then the second view (swipable, to the right of main view) will show a grid similar to library view with all my artists ordered by most played (scrobbles), also with the ui at the top showing "Scrobbles" and "Artists" along with a segment thingy (like the thing at the top of the search results) switching from list to grid (grid by default) and also trailing to that should be a context menu thingy to switch from 7 days/1 month/3 months/6 months/ 12 months/overall. 3rd tab will be identical but sort albums (total albums instead of artists), next songs will be identical but by default will be a list and show total tracks