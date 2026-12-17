#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
toast=$app/Views/Shared/Toast.swift
fail=0
show=$(awk '/^    func show\(/,/^    }$/' $toast)
[[ -n $show ]] || { print -r -- "FAIL Toast.show is not found in $toast"; exit 1 }
print -r -- "$show" | grep -qF 'await Work.pause(length)' || { print -r -- "FAIL a shown toast does not end by itself: Toast.show starts no wait of its own length (owner's sim, Dec 16: an Undo toast stayed over 90 s)"; fail=1 }
print -r -- "$show" | grep -qF 'self?.dismiss(id)' || { print -r -- "FAIL the wait in Toast.show does not dismiss the toast it was started for"; fail=1 }
print -r -- "$show" | grep -qF 'expiry?.cancel()' || { print -r -- "FAIL a new toast does not cancel the wait of the one it replaces"; fail=1 }
grep -qF 'TimelineView' $toast && { print -r -- "FAIL the toast's end is still left to a TimelineView render, which iOS 27 never ran in the toast window"; fail=1 }
[[ $fail -eq 0 ]] && print -r -- "ok   a toast ends by itself after its own length, from Toast.show"
exit $fail
