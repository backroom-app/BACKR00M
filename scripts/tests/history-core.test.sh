#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
source scripts/tests/lib/swift-crypto-build.sh
out=$tmpdir/history-core-test
swift_crypto_build "$out" 5 \
  Backroom/Core/History/HistoryModels.swift Backroom/Backend/History/HistoryHash.swift \
  Backroom/Backend/History/PlaylistMerge.swift Backroom/Backend/History/LibraryLedger.swift \
  Backroom/Core/History/OperationText.swift Backroom/Core/History/ListeningSession.swift \
  Backroom/Backend/History/PlaylistDiff.swift Backroom/Core/History/HistoryText.swift \
  Backroom/Core/History/SessionArtists.swift Backroom/Core/Shared/Hashing.swift Backroom/Core/Shared/Hex.swift \
  Backroom/Core/Shared/Notice.swift Backroom/Core/Shared/ErrorNotice.swift Backroom/Core/Shared/Cancellation.swift \
  scripts/tests/history-core/main.swift > $tmpdir/build.log 2>&1 || { grep -m10 'error:' $tmpdir/build.log; tail -3 $tmpdir/build.log; exit 1 }
"$out"
