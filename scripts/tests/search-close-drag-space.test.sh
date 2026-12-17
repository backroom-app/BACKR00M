#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
view=$app/Views/Search/SearchView.swift
pull=$app/Views/Search/SearchView+PullToClose.swift
grep -q 'close.follow(value.translation)' $pull || { print -r -- "FAIL the Search close swipe no longer moves the page with close.follow (update this test)"; fail=1 }
line=$(grep -n 'onChanged(pullChanged)' $view)
[[ -n $line ]] || { print -r -- "FAIL no drag feeds pullChanged in SearchView.swift"; fail=1 }
[[ $line == *'coordinateSpace: .global'* ]] || { print -r -- "FAIL the Search close drag is measured on the page that close.follow moves and shrinks under the finger, so its translation and speed come out wrong and the swipe never closes: give that DragGesture coordinateSpace: .global"; fail=1 }
exit $fail
