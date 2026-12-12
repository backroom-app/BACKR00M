#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
fixed=$(grep -nE '\.scaleEffect\([^?]*\)' $app/Views/Social/*.swift $app/Views/Shared/AvatarImage.swift)
if [[ -n $fixed ]]; then
  print -r -- "FAIL text and emoji are drawn at their real size, never drawn small and scaled up (it turns blurry and pixelated); give them the font size instead:"
  print -r -- "$fixed"
  fail=1
fi
[[ $fail -eq 0 ]] && print "no-scaled-up-text: ok"
exit $fail
