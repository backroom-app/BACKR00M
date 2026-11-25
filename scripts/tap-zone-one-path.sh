#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rn 'contentShape(Rectangle().inset\|contentShape(.*\.inset(by: -' AppleMusicReplica --include='*.swift' | grep -v -e 'Views/IconBox.swift' -e 'Views/MCUI/')
if [[ -n "$hits" ]]; then
  print -r -- "Bigger tap areas use .tapZone(growBy:) (IconBox.swift), never a hand-made contentShape inset:"; print -r -- "$hits"; exit 1
fi
grep -A12 'struct HeaderTrailingGlyph' AppleMusicReplica/Views/ToolbarChrome.swift | grep -q 'tapZone(' || { print "HeaderTrailingGlyph must use .tapZone(growBy:)"; exit 1 }
