#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
app=Backroom
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/dead-link-test
swiftc -swift-version 6 -o "$out" \
  Backroom/Backend/Playback/DeadLinkRecovery.swift Backroom/Core/Modules/ModuleMoves.swift \
  Backroom/Backend/Work/Work.swift Backroom/Core/Work/Newest.swift Backroom/Backend/Work/Locked.swift \
  scripts/tests/dead-link/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir" || fail=1
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
[[ $(grep -c 'watchLink(' $tmpdir/PlaybackCoordinator-all.swift) -ge 3 ]] || { echo "FAIL the player watches stream links, also after a crossfade"; fail=1 }
grep -q 'deadLinks\.follow(' $tmpdir/PlaybackCoordinator-all.swift || { echo "FAIL the player renews dead links through the shared recovery"; fail=1 }
grep -q 'freshStreamURL(replacing:' $tmpdir/PlaybackCoordinator-all.swift || { echo "FAIL the player asks the same provider for a fresh link"; fail=1 }
grep -q 'streamLinks\.handOut(' Backroom/Backend/Modules/ModuleRegistry.swift || { echo "FAIL the app remembers which provider gave each link"; fail=1 }
exit $fail
