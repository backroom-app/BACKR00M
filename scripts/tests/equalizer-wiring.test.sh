#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
app=$probe_root/Backroom
eq=$app/Backend/Playback/Equalizer.swift
tap=$app/Backend/Playback/EqualizerTap.swift
work=$app/Backend/Work/Realtime.swift
for f in $eq $tap $work; do
  [[ -f $f ]] || { print -r -- "FAIL: $f is missing (the equalizer's player side)"; exit 1 }
done
for f in $app/Backend/Playback/PlaybackCoordinator+Engine.swift $app/Backend/Playback/PlaybackCoordinator+Crossfade.swift; do
  grep -q 'let item = Equalizer.shared.attach(makePlayerItem(for: url))' $f || { print -r -- "FAIL: $f hands every song's player item to Equalizer.shared.attach, so every source gets the EQ"; fail=1 }
done
makers=$(grep -rn 'makePlayerItem(for:' $app --include='*.swift' | grep -v 'func makePlayerItem' | grep -v 'Equalizer.shared.attach(makePlayerItem(for:')
[[ -z $makers ]] || { print -r -- "FAIL: a song's player item is made without the equalizer:"; print -r -- "$makers"; fail=1 }
taps=$(grep -rln 'MTAudioProcessingTapCreate\|audioTapProcessor' $app --include='*.swift' | grep -vxF $tap)
[[ -z $taps ]] || { print -r -- "FAIL: audio taps are made only in $tap: $taps"; fail=1 }
sends=$(grep -rn 'EqualizerTap.source.set' $app --include='*.swift' | grep -v "^$eq:")
[[ -z $sends ]] || { print -r -- "FAIL: only Equalizer sends the tap its plan: $sends"; fail=1 }
grep -q 'EQPlan(state.settings, on: playing && !comparing)' $eq || { print -r -- "FAIL: the plan sent to the tap is off while the EQ is off, not allowed, or bypassed for comparing"; fail=1 }
grep -q 'SavedFile<EQState>("Equalizer.json", format: .json)' $eq || { print -r -- "FAIL: the equalizer is saved through SavedFile in Equalizer.json"; fail=1 }
gates=$(grep -rn 'EqualizerAccess.allowed' $app --include='*.swift' | grep -v "^$eq:")
[[ -z $gates ]] || { print -r -- "FAIL: whether the EQ is unlocked is read in one place (Equalizer.swift): $gates"; fail=1 }
access=$(awk '/^enum EqualizerAccess/ {on=1} on {print} on && /^}$/ {exit}' $eq)
[[ $access != *free* ]] || { print -r -- "FAIL: the EQ is paid (owner, Dec 16): EqualizerAccess has no free switch"; fail=1 }
[[ $access == *'EQGate.unlocked(debug: true) { Lantern.allows(.extras) }'* && $access == *'EQGate.unlocked(debug: false) { Lantern.allows(.extras) }'* && $access == *'#if DEBUG'* ]] || { print -r -- "FAIL: EqualizerAccess asks Lantern.allows(.extras) through EQGate.unlocked, with Debug builds unlocked"; fail=1 }
grep -q 'var playing: Bool { EQGate.plays(state, unlocked: EqualizerAccess.allowed) }' $eq || { print -r -- "FAIL: a lapsed plan plays flat and keeps the settings (Equalizer.playing through EQGate.plays)"; fail=1 }
grep -q 'guard let next = EQGate.changed(state, unlocked: EqualizerAccess.allowed, change) else { return false }' $eq || { print -r -- "FAIL: Equalizer.update refuses a locked edit through EQGate.changed and says so"; fail=1 }
grep -q 'Lantern.Plan.shared.objectWillChange' $eq && grep -q 'didBecomeActiveNotification' $eq || { print -r -- "FAIL: the EQ turns flat or back on when the plan changes or the app comes back, without a new song"; fail=1 }
process=$(awk '/private static func process\(/ {on=1} on {print} on && /^    }$/ {exit}' $tap)
[[ $process == *'source.newer(than: state.seen)'* ]] || { print -r -- "FAIL: the audio thread reads a new plan only through RealtimeValue.newer, which never waits for a lock"; fail=1 }
for slow in 'withLock {' 'Task' 'await' 'print(' 'Logger' 'DispatchQueue' 'NotificationCenter' 'Equalizer.shared'; do
  [[ $process != *"$slow"* ]] || { print -r -- "FAIL: the audio thread's process callback calls $slow"; fail=1 }
done
[[ $process == *'chain.advance(frames: count)'* ]] || { print -r -- "FAIL: the tap moves its crossfade on once per buffer, after every channel"; fail=1 }
grep -q 'withLockIfAvailable' $work || { print -r -- "FAIL: RealtimeValue.newer only tries the lock (withLockIfAvailable), so the audio thread never blocks"; fail=1 }
route=$(awk '/private func routeChanged\(/ {on=1} on {print} on && /^    }$/ {exit}' $eq)
[[ $route == *'apply('* && $route != *'update {'* ]] || { print -r -- "FAIL: an output change moves to its preset also while locked (routeChanged applies it without the lock)"; fail=1 }
exit $fail
