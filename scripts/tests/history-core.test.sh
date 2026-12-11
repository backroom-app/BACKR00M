#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/history-core-test
swiftc ${HISTORY_TEST_FLAGS:+${=HISTORY_TEST_FLAGS}} -o "$out" \
  Backroom/Core/History/HistoryModels.swift Backroom/Backend/History/HistoryHash.swift \
  Backroom/Backend/History/PlaylistMerge.swift Backroom/Backend/History/LibraryLedger.swift \
  Backroom/Core/History/OperationText.swift Backroom/Core/History/ListeningSession.swift \
  Backroom/Backend/History/PlaylistDiff.swift Backroom/Core/History/HistoryText.swift \
  Backroom/Core/History/SessionArtists.swift \
  scripts/tests/history-core/main.swift 2>&1 || exit 1
"$out"
