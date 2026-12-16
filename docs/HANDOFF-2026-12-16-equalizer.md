# Equalizer hand-off (Dec 16, branch claude/r6-eq)

Owner's ask (via the manager): an extremely customizable EQ in Settings, aimed at audiophiles. The manager approved the plan (tap on every item, Core first, Now Playing ••• item, music videos left flat, atomic only in Backend/Work, free/Pro in one place, defaulting to free).

## Done
- Core (`Backroom/Core/Equalizer`): the filter math (`Biquad`, RBJ cookbook), the response curve and headroom (`EQSettings`, `EQResponse`, `EQHeadroom`, `EQGraphic`), the processor (`EQChain`, which crossfades every change over 1024 frames, with a soft limiter and balance), the preset text format (`EQPresetText`, AutoEQ / Equalizer APO read and write), presets and per-output picks (`EQPresets`, `EQOutputPick`), the saved state (`EQState`) and the curve's drag scale and labels (`EQCurveScale`, `EQText`). Suites: EqualizerMath, EqualizerPresetText, EqualizerState and EqualizerCurveScale tests, with 39 tests and 19 mutation rows, all killed.
- Player: `Backend/Playback/EqualizerTap.swift` puts an MTAudioProcessingTap on each song item, and `Backend/Playback/Equalizer.swift` holds the main-actor state (saved in Equalizer.json, follows the audio route, has the A/B compare, and Pro since the owner's Dec 16 decision: `EqualizerAccess` reads the Lantern pass, Debug unlocked, locked controls open the Plans sheet, a lapsed plan bypasses with settings kept (`EQAccess`, Core)). `Backend/Work/Realtime.swift` hands the settings to the audio thread with `RealtimeValue` (an atomic stamp and a try-lock) and `RealtimeSlots`. The hooks are the one-liners in PlaybackCoordinator+Engine and +Crossfade.
- Views: `Views/Settings/Equalizer/` (the screen, the curve, the presets and outputs pages, the menu and the sheet), the Settings row and search words, and Now Playing's ••• menu (a one-line edit in PlaybackMenuContent.swift). Sizes live in `Design.Equalizer`.
- Guards: `scripts/tests/equalizer-wiring.test.sh` and `equalizer-screen.test.sh` (in portable.txt, with red proofs).

## Confirmed by the owner
- Nothing yet. The plan was approved by the manager. Nothing is compiled for iOS or tried on a phone.

## Next
1. The IPA job's first compile. The likeliest errors are in the MTAudioProcessingTap callback and Create signatures (`MTAudioProcessingTap?` against an Unmanaged out parameter) and in Synchronization `Atomic` inside `RealtimeValue`.
2. Phone checks: a bass boost changes a local song, a download and a YouTube stream; crossfade, background play and the lock screen keep working; dragging a dot changes the sound without clicks; connecting AirPods picks their preset; whether AirPlay keeps the EQ.
3. Not built: loudness compensation; Apple's previews and music videos stay flat.
4. Known gaps: the audio thread builds new filter arrays when a setting changes, which is a small allocation on a change only. A tap that `RealtimeSlots` can't place (more than 32 at once) plays that item flat.
