#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
acc=$(awk '/^private struct BarAccessory/,/^}/' Backroom/Views/Shared/BarAccessory.swift)
print -r -- "$acc" | grep -q 'BottomStack.aboveKeyboard(' || { print -r -- "FAIL a bar row's gap above the keyboard comes from BottomStack.aboveKeyboard, worked out in the same layout pass as the keyboard's move, so it rises once (owner, Dec 16: the message bar jumps too high, then comes down)"; fail=1 }
print -r -- "$acc" | grep -q 'GeometryReader' || { print -r -- "FAIL the row reads how far the keyboard covers the page while it lays out (GeometryReader), never a frame measured a pass late"; fail=1 }
print -r -- "$acc" | grep -q 'ignoresSafeArea(.all, edges: .bottom)' || { print -r -- "FAIL the page the lane is placed in is measured without the keyboard, so the keyboard never flips the row to its unplaced spot"; fail=1 }
grep -q 'static func aboveKeyboard(' Backroom/Core/Shared/BottomStack.swift || { print -r -- "FAIL BottomStack.aboveKeyboard is Core, tested on Linux"; fail=1 }
grep -q 'FloatingBottomRow(contentEndsAbove: false, followsKeyboard: true, row: row)' Backroom/Views/Shared/UniversalButton.swift \
  || { print -r -- "FAIL the chat's Message field (floatingRowOverContent) rides the keyboard; page dots and Import rows ignore it (owner, Dec 16, both reports)"; fail=1 }
awk '/^private struct KeyboardHold/,/^}/' Backroom/Views/Shared/BarAccessory.swift | grep -q 'content.ignoresSafeArea(.keyboard)' \
  || { print -r -- "FAIL a bar accessory that does not follow the keyboard ignores it"; fail=1 }
exit $fail
