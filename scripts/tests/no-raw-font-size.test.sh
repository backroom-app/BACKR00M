#!/bin/zsh
cd "${0:A:h}/../.."
command -v swiftlint >/dev/null 2>&1 || exec scripts/skip-step.sh "no-raw-font-size test: no swiftlint, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
lint() { print -r -- "$1" > $tmpdir/Probe.swift; swiftlint lint --quiet --no-cache --config .swiftlint.yml --only-rule no_raw_font_size $tmpdir/Probe.swift 2>&1 | grep -c '(no_raw_font_size)' }
fail=0
for bad in '.font(.system(size: 12))' '.font(.system(size: 9.4, weight: .heavy))' '.font(.system(size: max(Design.T.h2, 12)))' \
    '.font(.system(size: min(x, 20), weight: .bold))' '.font(.system(size: isPlaying ? 49.0 : 43.3))' '.font(.system(size: side * 0.3))'; do
  [[ $(lint "let v = Text(\"a\")$bad") -ge 1 ]] || { print -r -- "no_raw_font_size missed: $bad"; fail=1 }
done
for good in '.font(.system(size: Design.T.h2))' '.font(.system(size: Design.T.h2, weight: .bold))' '.font(.system(size: max(Design.T.h2, Design.T.h3)))' \
    '.font(.system(size: Design.Player.title2, weight: .semibold)).padding(4)'; do
  [[ $(lint "let v = Text(\"a\")$good") -eq 0 ]] || { print -r -- "no_raw_font_size flagged a Design value: $good"; fail=1 }
done
exit $fail
