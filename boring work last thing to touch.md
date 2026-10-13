# Boring work — last thing to touch

The unglamorous leftovers. Nothing here is a bug the user can see; all of it is
tidying, housekeeping and follow-up that only matters once the visible work is
agreed. Ordered so the top item is the one that bites soonest.

Written 2026-10-13, after `c38feac`, with install 9 (`c38feac`) on the iPhone 13.

---

## 1. Decide the Search tab's second tap — then wire it

**Open question, needs one answer from the user.** Right now:

- tap the Search **tab** (first click) → switches to Search, no keyboard
- tap the **field** (second click) → keyboard + ✕

What the user asked during install 8 testing was "clicking the tab a second time
does nothing?" — i.e. their second click may be *the tab again*, not the field.

SwiftUI's `TabView` does not report a re-tap of the already-selected tab as an
event. To support it, in `AppleMusicReplica/ContentView.swift`:

- replace `@State private var selection: AppTab` usage at
  `TabView(selection: $selection)` (L152) with a custom `Binding` whose setter
  bumps a counter when it is written the same `.search` value twice
- pass that counter into `SearchView`, and focus on change with
  `@FocusState` + `.searchFocused($searchFocused)`
- reset the focus state on `keyboardWillHide` or the bump stops firing the
  second time (this is the desync that made the keyboard stick open before)
- **verify first** that SwiftUI writes an unchanged selection at all; if it does
  not, the counter never bumps and the feature cannot be built this way. The
  fallback is a UIKit `UITabBarController` bridge, which is not worth it.

Do not build this on speculation — it is the one change most likely to
reintroduce the stuck-keyboard bug.

## 2. Confirm `.automatic` was the right call

`Views/PlaceholderViews.swift` L716 is
`.navigationBarDrawer(displayMode: .automatic)`, chosen because the user said the
field should be "docked and then go to pinned when sliding down". `.always`
(commit `63385a8`) pinned it from the first frame, which they did not want.

If the docked → pinned transition does not actually happen on device (this is
`.automatic`'s "hide on scroll down" behaviour, which is not quite the same
thing), the remaining option is a `GeometryReader`-driven pinned header, or
accepting `.always`. One line either way.

## 3. Delete the scratch files

```bash
rm AppleMusicReplica/Views/MusicViews2.txt       # untracked; edits folded into MusicViews.swift
rm -f api_iturrit_com__*.? .mitmproxy            # repo root, capture debris, untracked
```

`MusicViews2.txt` is the only untracked file left in the project tree; check
`.gitignore` before removing the capture debris.

## 4. PartyKit — DONE (deleted)

`ad8fd38` + `298a5c2` added ~1500 lines (`Views/PartyKit.swift`,
`Views/PartyUtilities.swift`, `Views/PartyComponentsView.swift`, a Settings row,
and three `project.pbxproj` entries). The verdict was "party ui is useless forget
that."

All three files are deleted, the Settings row and its `partyComponentsSection`
are gone from `MusicViews.swift`, and the twelve `project.pbxproj` lines
(PBXBuildFile, PBXFileReference, group children, Sources phase) went with them —
the target is not filesystem-synced, so a file left listed but missing on disk is
a red build.

A symbol sweep over every type those files declared found exactly one outside
user, that Settings row, so nothing else had to move. Nothing was reverted: the
files were deleted forward, so the history still holds them and
`git show ad8fd38` brings them back if they are ever wanted.

Worth knowing: `PartyUtilities.swift` also carried `VariableBlurView`, `Haptic`,
`Alertinator`, `exitinator()` and `presentShareSheet(with:)`. Nothing in the app
used any of them, so they went too — if a progressive blur is wanted later,
that is a from-scratch job now (LNPopupController draws its own blur).

## 5. Pushed — keep it that way

`spike/lnpopup-native-morph` is on `origin` (github.com/gliddd4/AppleMusicReplica);
it was 32 commits ahead and is now level with local. The branch lives on the
remote, it is never merged into `main` from here.

```bash
git push origin spike/lnpopup-native-morph
```

Do this at the end of every session. `main` and `live-backend` are untouched by
this work and stay where they are.

## 6. The two unconfirmed "features" from the bug round

Both are committed, neither has been seen on device since:

- **#4 artist page speed** — waits on the profile payload from the artist page
  fetch. Do not tune blind; the number is in the payload, not in a constant.
- **#5 album titles sooner + library-style open animation from artist pages** —
  the title currently arrives after the artwork; the artist page opens albums
  with a different transition than the library does.

## 7. Mechanical cleanups

- `tabViewSearchActivation` / `TabSearchActivation.searchTabSelection` are
  unused since `3a849e2` was reverted out of history; grep and drop any helper
  left behind that only existed to serve auto-focus.
- `ContentView.swift` L150 comments that the `TabView` expression is hoisted
  because the overload solver timed out in Release. Keep that note; do not
  "simplify" the expression back inline.
- `scripts/ensure-metal-toolchain.sh` hangs with no output. Fix it or fold
  `AMR_SKIP_METAL=1` into `sign-install.sh` as the default for debug installs.
- `REQUIREMENTS.md`, `RESEARCH-BRIEF.md`, `SEARCH-LIST-SPEC.md`,
  `TRANSITION_GEOMETRY_MAP.md`, `PIXEL-MATCH-STATE.md`, `library-issues.md`,
  `now-playing-*.md` overlap heavily and some are stale. `PROJECT.md` is now the
  map; these can be merged into it and deleted once nothing references them.

## 8. Known gaps, not bugs

- No simulator verification of anything visual. The user tests on the device
  only; simulator builds exist purely as a compile gate.
- `#8` (the last original bug) is still marked "hard" and unresolved.
- ~~`ArtistGridKit` is a local package at `/Users/ab/Projects/ArtistGridKit`~~ —
  **fixed**, it is now vendored in `Packages/ArtistGridKit` (see §10). The
  sibling checkout is still on disk and can be deleted once you are satisfied.

---

## 9. The mitmproxy CA — DONE (kept out of the tree, still in history)

55 files were tracked that should never have been:

- **`.mitmproxy/`** (7 files) including **`.mitmproxy/mitmproxy-ca.pem`, which
  holds the CA's private key** (`PRIVATE KEY` appears twice in it), plus
  `mitmproxy-ca.p12`, `mitmproxy-dhparam.pem` and `wireguard.conf`. Anyone
  holding that key can sign certificates for anything that trusts that CA.
- **48 files of captured proxy traffic at the repo root**
  (`api_iturrit_com__*.N`, `api_*__*.N`) — third-party API responses, someone
  else's traffic, captured through the MITM proxy.

Both patterns are now in `.gitignore` and the files are untracked
(`git rm --cached`), so they stay on this machine and stop growing the history.
The repo is **private** (`api.github.com` 404s unauthenticated) so none of this
was ever exposed.

Still true, and only matters if the repo ever goes public: the old commits carry
both, so purging needs `git filter-repo` + a force-push. Do not force-push a
branch other machines may have.

Two consequences of untracking:

- a fresh clone no longer gets the CA files or the captures, and the device's
  trusted CA profile is tied to *this* CA — `mitmproxy` generates a new one on
  first run, so an intercept session on another machine means installing the new
  CA profile on the device again
- the 48 captures are now invisible to `git grep`; anything that referenced them
  by path from a script will silently find nothing after a fresh clone

Nothing else credential-shaped is committed: Last.fm's key/secret live in
UserDefaults and never touch the file (`LastFMSettings.swift`). The one key in a
tracked source file is Google's public YouTube Music web key in
`Resources/BundledModules/youtubeMusicDirect.js` (`AIzaSy...NX30`) — it is
Google's, baked into their web client, and not revocable or personal.

---

## 10. ArtistGridKit — DONE (vendored)

`project.yml` pointed at `path: ../ArtistGridKit`, a sibling checkout that was in
no repository at all (`/Users/ab` is a git repo, but `Projects/` is untracked),
so the Home tab's entire backend existed on one Mac with no backup, and a fresh
clone of this repo could not build.

The 8 source files, the test target, `README.md`, `Package.swift` and its own
`.gitignore` now live in `Packages/ArtistGridKit`, next to the other vendored
packages. `project.yml` and `project.pbxproj` (the
`XCLocalSwiftPackageReference` relativePath plus the folder reference) both point
at `Packages/ArtistGridKit`.

Verified the only way that counts: the sibling directory was renamed away, the
app was rebuilt from scratch, and it built — so the vendored copy is what is
being compiled, not a leftover path on this machine. (`.build/` is excluded;
the vendored package is 88 KB.)

Deliberately not done: **`/Users/ab/Projects/ArtistGridKit` still exists**, with
its `Sources/` (60 KB) and a 201 MB `.build/` of regenerable artifacts. Delete it
once you are satisfied, so there is exactly one copy on the Mac. From now on,
edit the package under `Packages/`.
