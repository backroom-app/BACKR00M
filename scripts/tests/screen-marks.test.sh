#!/bin/zsh
cd ${AMR_GUARD_ROOT:-${0:A:h}/../..} || exit 1
fail=0
cases=(${=$(awk '/^enum ScreenMark/ { on = 1; next } on && /^    case / { sub(/^    case /, ""); gsub(/,/, " "); print; exit }' Backroom/Core/Support/NamedScreen.swift)})
(( ${#cases} )) || { print -r -- "FAIL: no ScreenMark cases found in Backroom/Core/Support/NamedScreen.swift"; exit 1 }
used=(${(f)"$(grep -rhoE '\.screenMark\(\.[A-Za-z0-9_]+' Backroom/Views --include='*.swift' | sed 's/.*(\.//')"})
for c in $cases; do
  n=${#${(M)used:#$c}}
  (( n == 1 )) && continue
  if (( n == 0 )); then
    print -r -- "FAIL: ScreenMark.$c has no .screenMark(.$c) marker under Backroom/Views"
  else
    print -r -- "FAIL: ScreenMark.$c is marked $n times under Backroom/Views; one place only:"
    grep -rnE "\.screenMark\(\.$c\b" Backroom/Views --include='*.swift'
  fi
  fail=1
done
for u in ${(u)used}; do
  (( ${cases[(Ie)$u]} )) && continue
  print -r -- "FAIL: .screenMark(.$u) names no ScreenMark case:"
  grep -rnE "\.screenMark\(\.$u\b" Backroom/Views --include='*.swift'
  fail=1
done
calls=$(grep -rnE 'NamedScreen\.requested\(' Backroom --include='*.swift' | grep -v '^Backroom/Debug/LaunchHooks\.swift:')
if [[ -n $calls ]]; then
  print -r -- "FAIL: NamedScreen.requested( is called outside Backroom/Debug/LaunchHooks.swift (read the screen only through LaunchHooks.screen):"
  print -r -- "$calls"
  fail=1
fi
(( fail )) || print -r -- "screen-marks: ok (${#cases} marks, each marked once)"
exit $fail
