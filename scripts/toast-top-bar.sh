#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-Backroom}
hits=()
for f in ${(f)"$(find $root -name '*.swift' -not -path '*/MCUI/*' -not -path '*/MCUIHost/*' -not -path '*/Chroma/*' | sort)"}; do
  grep -qE '([Hh]idden|scrolledAway) \? (0|\.hidden)' $f || continue
  grep -qE 'ToolbarItem|ToolbarContent' $f || continue
  grep -qF '.toastTopBarHidden(' $f || hits+=$f
done
(( ${#hits} == 0 )) && exit 0
print -r -- "A screen that hides its top bar on scroll must tell the toast with .toastTopBarHidden(hidden), so a notice moves up with the bar instead of hanging under an empty space:"
print -rl -- $hits
exit 1
