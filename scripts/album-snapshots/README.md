# Album-only render → compare → tune

## What works

- Compiles the actual album view, models, theme, favorites store, and artwork view only; no playback/backend startup or full app build.
- Reuses a dedicated iPhone 13 / iOS 26.3.1 runtime and a persistent native view host. No Simulator window or phone installation.
- Captures **1170×2532 PNGs at @3x**, waiting for three identical frames.
- Compares individual labels, numbers, icons, and dividers without resizing or image registration. Reports pixel-position and ink-size deltas.
- Generates a red/blue overlay (ours red, reference blue), raw difference image, and JSON measurements.
- Automatically evaluates bounded layout changes in an isolated build copy. Production source is never modified. Produces a proposed patch and parameters for the best candidate.
- Not re-checked since the folder move and the AlbumDetailView split: the isolated build in `workflow.build` lists its files by hand, and AlbumDetailView now uses types from files outside that list (`AlbumActionRow.swift`, `Backend/Library/MediaLibrary.swift`, `LibraryState` and others), so `capture`, `check` and `tune` need re-validating on macOS. `compare` (it only scores saved PNGs) and the Python tests still work.
- Tunable now: `disc_font`, `disc_gap`, `disc_left`, `disc_bottom`, `disc_weight`, `metadata_font`, `dots_font`, `dots_weight`.

## Commands

Run from the AppleMusicReplica project root. Requires the existing Pillow installation, Xcode CLI tools, and the installed iOS 26.3 runtime; nothing is installed or downloaded automatically.

```bash
# One capture + comparison, no tuning:
python3 scripts/album-snapshots/workflow.py check \
  '/Users/ab/Downloads/Screenshot 2026-09-30 at 7.04.29 PM.png' \
  --out scripts/album-snapshots/results/current

# Short automatic search: default 9 captures and 30 seconds after host setup.
# A capture already in flight can finish beyond the time budget.
python3 scripts/album-snapshots/workflow.py tune \
  '/Users/ab/Downloads/Screenshot 2026-09-30 at 7.04.29 PM.png' \
  --parameters disc_font disc_gap \
  --out scripts/album-snapshots/results/disc

# Stop only this workflow's runtime when done:
python3 scripts/album-snapshots/workflow.py shutdown

# Tests (no simulator needed):
python3 -m unittest discover -s scripts/album-snapshots -p 'test_*.py' -v
```

`capture` accepts `--fixture` and a `--parameters` JSON file containing a parameter-name → number mapping. `compare` scores existing images without starting a runtime. `check` and `compare` accept `--regions` with JSON containing region-name → `[x1,y1,x2,y2]` pixel boxes. The default regions are specific to the supplied reference, not a generic album detector.

Generated tuning outputs:
- `history.json`: candidate parameters, scores, capture directories.
- `best.json`: winning parameters, source hash, score, and stop reason (`applied: false`).
- `best.patch`: proposed changes only; not automatically applied.
- Each candidate directory: capture, overlay, diff, capture metadata, comparison JSON.

## Verified on this Mac

- Native Swift 6 host compiled and ran successfully.
- Repeated baseline captures had zero pixel differences in every measured album region.
- Persistent-host candidate captures were approximately **2.0–2.4 seconds**.
- A five-capture artist test corrected the label from 21pt to 20pt and moved its ink down 1pt without changing layout boxes. Artist ink bounds then matched the reference; whole measured-screen score improved from 0.52645 to 0.48843.
- Nine Python tests passed. They cover strict dimensions, one-pixel drift, blank output, excluded regions, safe parameter substitution, and artifact generation.

This is **not instant or simulator-free**: the first boot exceeded 120 seconds, and this Intel Mac started hundreds of iOS background processes. An early successful build/capture took 58 seconds; reusing the persistent host avoids rebuilding, reinstalling, or relaunching per candidate. Shutdown releases runtime overhead; the next run must boot again.

## Why not native Xcode Canvas capture?

The preferred `RenderPreview` MCP tool is blocked here: Xcode 26.3's `mcpbridge` crashes on macOS 15.7.9 with a missing `AppSandbox.ASBBinaryIdentity.teamIdentifier` symbol. No Xcode binaries, system files, or OS settings were patched. Native macOS/Catalyst rendering was not substituted because its UI metrics could differ from iOS.

## Fidelity and safety

- The bundled cover differs from the Apple Music reference. Artwork is reported but excluded from default tuning. Supply matching assets before scoring artwork.
- Status bar, navigation bar, download icons, popup player, and tabs are excluded from tuning; they are not owned by this isolated album view.
- Fixture tracks match the visible first two rows. This does not validate all tracks, footers, scroll states, or swipe animations.
- Lower score is not proof of visual identity. OS differences, antialiasing, font weight, color, and insufficient parameter coverage can leave residual errors.
- Tuning refuses ambiguous source literals, out-of-range values, concurrent capture sessions, wrong dimensions, or album-source changes mid-session.
- Individual regions cannot regress more than 0.01 score relative to the baseline merely to improve the aggregate.
- The search is bounded and heuristic; it may stop at a local optimum. No production patch was applied, and the album view is not yet identical to Apple Music.
