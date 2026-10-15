# CHECKLIST — read before doing anything in this repo

One page. The rules below are not opinions; each one was paid for with a wasted
build cycle. GOAL.md is the deep record; this file is the gate. A new chat that has
not read this has not started.

## 0. Golden rule (ROUND 40) — run Apple's bytes, never transcribe them
`AppleMusicReplica/Resources/Panache/default.metallib` is Apple's compiled shader
library, byte-identical to the reverse tree (sha-verified). It loads with
`makeLibrary(data:)` and `gs4_vertex`/`gs4_fragment` render **unmodified** through
`AppleMusicReplica/Views/PanacheDirect.swift`. The only thing we write is the
688-byte uniform block — and its 96 field names/offsets come from Apple's own
reflection metadata inside the metallib (see re/panache-air.txt), never hand-derived.
If you catch yourself typing math "transcribed" from an AIR dump into
BackdropShaders.metal: STOP. That is exactly how the all-white screen and the
brown/pink split happened (ROUNDs 38–39). Transcription bugs are impossible when no
transcription exists.

## 1. Provenance or it didn't happen
Every numeric value in shipped code carries a provenance comment:
- `DECODED` — exact immediate from disassembly/metadata (cite ROUND + file)
- `REFLECTED` — from Apple's own metallib reflection (perfect by construction)
- `OURS` / `DEFAULT-UNTIL-DECODED` — invented or placeholder; maximum of these is zero
Never convert the user's verbal descriptions ("half brown half pink", "heatmap
blobs") into a tuning constant. They are symptom reports that identify a broken
mechanism — fix the mechanism with decoded values, do not fit a number to the words.

## 2. Which engine is live (settled — do not re-litigate)
- Apple's animated backdrop is **Panache** (procedural gradient + soft colour blobs,
  zero artwork textures, colours interpolated in OKLab). `ShaderFallbackKit`
  (rotating blurred album art) is its *fallback* — the name says so. ROUNDs 1–37
  transcribed the fallback; that era is closed.
- Current build (ROUND 40): Panache background layer via Apple's own compiled
  shaders. Wave/orb/hero layers are OFF — their payload values are undecoded.
- The one remaining gap: the numeric payload (`bgspeed`, `colorSigma0-5`, `hero*`,
  `orb*`, `blend*`…) arrives through a runtime `Decodable` in the Music binary
  (decoder region ~`0x100879040–0x10087c700`, string CodingKeys like
  `"backgroundBottom"`). Next real work = decode those closures, or turn layers on
  once their values exist. No bundled JSON/plist exists; values are not on disk.

## 3. Accuracy grading — no self-graded verdicts
- You may not declare the backdrop accurate / close / 1:1. Only the user's verdict
  on a device build counts, recorded in GOAL.md → Status.
- Before claiming anything changed: confirm the build actually landed. The device
  console must print this round's marker: `BD-PANACHE`, `BD-GEO`, `BD-LUT`,
  `BD-PALETTE`, `BD-BLUR`, `BD-TREAT` (via `--console` on launch). "It looks
  identical" three builds in a row means you changed nothing that reaches the
  screen — it does NOT mean Apple is subtle (that exact trap cost days).

## 4. Never regress a recorded verdict
Verdicts live in GOAL.md Status + re/SHADER_DECODED.md ROUND entries. Any edit on a
path behind a user verdict ships as an A/B toggle, not a replacement. Do not reopen
the ROUND 18 gates (treatmentMonochrome/intensity 1.0, variableBlurExtraScale 3.0,
treatmentMapRange 0.18) without an A/B. LUT path exists (BackdropLUT.swift,
texture(6)) and stays switchable.

## 5. Environment — recurring traps
- iPhone 13 `FF21BA15-09C3-540F-83CC-702FA21B0F90`, bundle `music.replica` (never app.snow3181.lion5881 — that's the sideloaded Spotify's slot).
  iOS refuses launch while LOCKED. Installs fail on cellular — batch fixes, deploy
  on WiFi.
- Build+install: `CONFIG=Debug scripts/sign-install.sh` (~2 min; tmux for
  background). It self-heals the Metal toolchain mount (the xcodebuild error about
  "download the component" LIES — it's a mounted-dmg re-attach problem, see GOAL.md
  VITAL INFO).
- /tmp is wiped regularly: `mkdir -p` log dirs first; durable artifacts live in
  `reverse/ghidra/{proj,out}` and the repo, never only in /tmp.
- Freebuff restarts kill tmux/background jobs: long jobs run in tmux AND write a
  `DONE_n`/`EXIT_n` marker file that you poll for.
- Ghidra: /usr/local/Cellar/ghidra/12.1.3 + /usr/local/opt/openjdk@21, headless
  only (the MCP wrapper is broken on this machine's Python 3.9). Ghidra project +
  outputs are kept in reverse/ghidra/ so /tmp cleaning can't lose them.

## 6. Session start (every new chat, in order)
1. Read this file, then GOAL.md Status (top verdict + the last ROUND in
   re/SHADER_DECODED.md — currently ROUND 40).
2. `git status --porcelain` — uncommitted work may not be yours; never discard it.
3. `xcrun devicectl list devices` — confirm the phone is reachable before promising
   any test or verdict.
4. State the session's ONE target in one line. If it is not the payload decode
   (item 2) or enabling a blob layer, justify why it outranks them.

## 7. Red flags — stop and re-read GOAL.md if you catch yourself
- Writing shader math from an AIR dump instead of binding Apple's library (violates 0)
- Inventing a constant to match a remembered screenshot or a verbal hint (violates 1)
- Re-deciding which renderer Apple uses (violates 2 — settled in ROUND 38)
- "This build is basically correct" without a user verdict (violates 3)
- Removing or rewriting anything behind a recorded verdict without an A/B (violates 4)
- Promising a device test without checking the device is unlocked, on WiFi, reachable
