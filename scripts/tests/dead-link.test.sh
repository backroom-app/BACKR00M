#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/dead-link-test
src=AppleMusicReplica/Backend
swiftc -swift-version 6 -o "$out" \
  $src/Playback/DeadLinkRecovery.swift $src/Modules/ModuleMoves.swift \
  scripts/tests/dead-link/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir" || fail=1
player=$src/Playback/PlaybackCoordinator.swift
registry=$src/Modules/ModuleRegistry.swift
[[ $(grep -c 'watchLink(' $player) -ge 3 ]] || { echo "FAIL the player watches stream links, also after a crossfade"; fail=1 }
grep -q 'deadLinks\.follow(' $player || { echo "FAIL the player renews dead links through the shared recovery"; fail=1 }
grep -q 'freshStreamURL(replacing:' $player || { echo "FAIL the player asks the same provider for a fresh link"; fail=1 }
grep -q 'streamLinks\.handOut(' $registry || { echo "FAIL the app remembers which provider gave each link"; fail=1 }
exit $fail
