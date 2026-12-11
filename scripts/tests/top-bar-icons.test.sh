#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 top-bar-icons.py tests/top-bar-icons/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 top-bar-icons.py tests/top-bar-icons/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for f in Close.swift Blank.swift Check.swift Missing.swift; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
[[ $out != *'"plus" has no'* ]] || { print -r -- "a symbol with a hand-drawn copy was flagged:"; print -r -- "$out"; fail=1 }
chrome=../Backroom/Views/Shared/ToolbarChrome.swift
checkmark=$(awk '/^struct TopBarCheckmark/ {on=1} on {print} on && /^}/ {exit}' $chrome)
[[ $checkmark == *'role: .confirm'* ]] || { print -r -- "TopBarCheckmark (ToolbarChrome.swift) is the system confirm checkmark, the glass one Settings' Edit button shows"; fail=1 }
icons=../Backroom/Views/Shared/HandIcons.swift
bar=$(awk '/init\(barIcon name: String\)/ {on=1} on {print} on && /^    }/ {exit}' $icons)
[[ $bar == *'self.init(systemName: name)'* ]] || { print -r -- "Image(barIcon:) must fall back to Apple's symbol, so a top-bar button is never blank"; fail=1 }
real=$(python3 top-bar-icons.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
