# Backroom personality plan

Owner (Dec 8): the app looks too much like Apple. Give it a personality. Not
through color: the accent is already a setting. The focus is the font, the
icons, and "not look like an app but literally be extremely efficient at doing
everything you use the app for". No gimmicks: every change has to make a job
faster or the app clearly its own. Not the launch scene for now.

## What the personality is

Speed. Backroom feels like an instrument, not an app: every job takes the
fewest touches, screens show what you need without extra steps, and nothing is
there just for decoration. The font and the icons are what make it look like
Backroom and nothing else.

## Today (read from the code, Dec 8)

- **Font.** Apple's system font only, no font of our own. 184 `.font(.system(...))`
  calls and about 225 text-style calls (footnote, subheadline, caption, title,
  ...). Big page titles already go through one piece, `PageTitleText`.
- **Icons.** Apple's SF Symbols only: 242 uses, 97 different symbols. The app has
  three images of its own (two cover placeholders and the lossless glyph).
- **Name.** Backroom (home screen name in project.yml, website).

## Workstreams

1. **Font** (owner, Dec 8; reference: yeezy.com's upper-case mono labels). Titles
   only: IBM Plex Mono (SIL Open Font License), upper case, regular weight,
   slight letter spacing. Everything else: Apple's font, with a dot in every
   zero. Apple's font has no dotted zero, so the app would use one tiny font
   of our own holding only a dotted zero, with Apple's font for every other
   letter. Review page: https://claude.ai/artifact/3CynE2ZpUzxXwnXf9Bj6uX
2. **Icons: hand-drawn** (owner, Dec 8: "genuine non corporate indie vibe").
   Traced from Lucide (ISC) with rough.js (MIT), so every icon has the same
   wobble and is saved into the app as fixed shapes. Two options on the review
   page: A sketch (light double line), B marker (one thick line). One `Icon`
   piece, with a gate rule that `systemName:` appears only inside it.
3. **Less "app".** Fewer screens, sheets and chrome, only on screens the owner
   names.

## Not in this work

- Accent color (already a setting).
- An audit of every job in the app (owner: too many tokens).
- Onboarding and the launch scene: onboarding explains how to use the app, and
  is separate work.
- Copy rewrites, sounds, textures or other decoration that makes no job faster.
- Now Playing: it is Apple's literal port, and the clean songs work changes it on
  `claude/backroom-everyone-rated-songs-1txh49`.

## How we work

The same way as the UI library rounds (docs/ui-library/README.md). Each round
is an artifact page with Today and at most two options, and each option names
the exact screen. Nothing goes into the app until the owner OKs it. Each pick
becomes one shared piece with a gate rule. PROJECT.md's "traced, not guessed"
still covers the Apple ports; new Backroom pieces get their own numbers.

## Most used icons today (Dec 8, outside the Now Playing port)

text.badge.plus 17, square.and.arrow.up 17, ellipsis 11, trash 10, play.fill 9,
music.note 8, chevron.right 8, checkmark 8, pencil 7, xmark 6, plus 6, shuffle 5,
exclamationmark.triangle 5, text.line.first.and.arrowtriangle.forward 4,
square.stack 4, scissors 4, archivebox 4, plus.square 3, paperclip 3,
music.mic 3, forward.fill 3, arrow.clockwise 3, waveform 2, timer 2.
