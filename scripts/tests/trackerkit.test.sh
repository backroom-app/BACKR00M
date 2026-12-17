#!/bin/zsh
cd "${0:A:h}/../.."
command -v swift >/dev/null 2>&1 || exec scripts/skip-step.sh "trackerkit test: no swift, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
NO_PROXY=127.0.0.1 no_proxy=127.0.0.1 swift test --package-path Packages/TrackerKit --scratch-path $tmpdir > $tmpdir/test.log 2>&1
code=$?
ran=$(sed -n 's/.*Executed \([0-9][0-9]*\) tests\{0,1\}, with.*/\1/p' $tmpdir/test.log | tail -1)
if [[ $code -ne 0 || ${ran:-0} -eq 0 ]]; then
  print -r -- "TrackerKit's own tests (Packages/TrackerKit/Tests) failed or ran nothing:"
  grep -E 'error:|failed|XCTAssert' $tmpdir/test.log | head -40
  tail -5 $tmpdir/test.log
  exit 1
fi
