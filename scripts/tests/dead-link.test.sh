#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/dead-link-test
swiftc -swift-version 6 -o "$out" \
  AppleMusicReplica/Backend/Playback/DeadLinkRecovery.swift AppleMusicReplica/Backend/Modules/ModuleMoves.swift \
  scripts/tests/dead-link/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir" || fail=1
[[ $(grep -c 'watchLink(' AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift) -ge 3 ]] || { echo "FAIL the player watches stream links, also after a crossfade"; fail=1 }
grep -q 'deadLinks\.follow(' AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift || { echo "FAIL the player renews dead links through the shared recovery"; fail=1 }
grep -q 'freshStreamURL(replacing:' AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift || { echo "FAIL the player asks the same provider for a fresh link"; fail=1 }
grep -q 'streamLinks\.handOut(' AppleMusicReplica/Backend/Modules/ModuleRegistry.swift || { echo "FAIL the app remembers which provider gave each link"; fail=1 }
exit $fail
