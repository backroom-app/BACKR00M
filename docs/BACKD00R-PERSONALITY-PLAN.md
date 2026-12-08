# BACKD00R personality plan

Owner (Dec 8): the app looks too much like Apple. Give it a personality. Not
through color: the accent is already a setting. The focus is the font, the
icons, and "not look like an app but literally be extremely efficient at doing
everything you use the app for". No gimmicks: every change has to make a job
faster or the app clearly its own. Not the launch scene for now.

## What the personality is

Speed. BACKD00R feels like an instrument, not an app: every job takes the
fewest touches, screens show what you need without extra steps, and nothing is
there just for decoration. The font and the icons are what make it look like
BACKD00R and nothing else.

## Today (read from the code, Dec 8)

- **Font.** Apple's system font only, no font of our own. 184 `.font(.system(...))`
  calls and about 225 text-style calls (footnote, subheadline, caption, title,
  ...). Big page titles already go through one piece, `PageTitleText`.
- **Icons.** Apple's SF Symbols only: 242 uses, 97 different symbols. The app has
  three images of its own (two cover placeholders and the lossless glyph).
- **Onboarding.** Terms, three welcome pages, a six-stop tour, then one-time tips
  (README "First launch").
- **Name.** BACKD00R (home screen name in project.yml, website).

## Workstreams

1. **Efficiency audit (first, read only).** List every job the app is used for:
   play an album, play one song, play next, find a song in the Library, search
   the catalog, download, lyrics, fix lyrics, stats, share, Create upload,
   Social, and so on. For each: taps and screens today, where it lives in the
   code, and the fastest path we could give it. Shown as an artifact, Today next
   to Target. Its findings drive workstreams 4 and 5.
2. **Font.** One BACKD00R typeface for titles, numbers and labels (the zeros in
   the name are a starting point), and a small set of type sizes in place of the
   hand-set ones, with a gate rule against raw sizes. The font's licence must
   allow embedding in an app.
3. **Icons.** Our own icon set on one grid and one stroke, in place of SF Symbols on
   the app's own screens: tab bar, top bar, menus, rows, floating buttons. One
   `Icon` piece, with a gate rule that `systemName:` appears only inside it.
   Start with the twenty or so icons seen most.
4. **Onboarding.** One quick setup whose only goal is music playing as fast as
   possible. The tour keeps only what the efficiency work still leaves hidden.
5. **Less "app".** Fewer screens, sheets and chrome where the audit finds them.
   Each change comes from a row of the audit.

## Not in this work

- Accent color (already a setting).
- The launch scene.
- Copy rewrites, sounds, textures or other decoration that makes no job faster.
- Now Playing: it is Apple's literal port, and the clean songs work changes it on
  `claude/backroom-everyone-rated-songs-1txh49`.

## How we work

The same way as the UI library rounds (docs/ui-library/README.md). Each round
is an artifact page with Today and at most two options, and each option names
the exact screen. Nothing goes into the app until the owner OKs it. Each pick
becomes one shared piece with a gate rule. PROJECT.md's "traced, not guessed"
still covers the Apple ports; new BACKD00R pieces get their own numbers.

## Open questions for the owner

1. Font: free to pick, or is there one in mind?
2. Icons: drawn from scratch, or a licensed set redrawn to match?
