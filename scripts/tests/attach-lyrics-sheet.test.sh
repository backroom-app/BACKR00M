#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
sheet=$app/Views/Lyrics/AttachLyricsSheet.swift
fail() { print -r -- "$1"; exit 1 }
paste=$(grep -n 'TextEditor(text: \$pastedText)' $sheet | head -1 | cut -d: -f1)
search=$(grep -n 'Text("Manual Online Search")' $sheet | head -1 | cut -d: -f1)
results=$(grep -n 'ForEach(Array(searchResults' $sheet | head -1 | cut -d: -f1)
[[ -n $paste && -n $search && -n $results ]] || fail "Attach Lyrics lost its paste box or its Manual Online Search"
(( search > paste && results > paste )) || fail "Manual Online Search (and its results) sits at the bottom of Attach Lyrics, below Paste"
grep -q 'Button("Paste")' $sheet || fail "the paste button just says Paste"
grep -q 'Button("Save")' $sheet || fail "the save button just says Save"
grep -qE 'Paste from Clipboard|Save Pasted Lyrics|Paste LRC / TTML / Plain Text' $sheet && fail "the paste part says just Paste and Save, nothing else"
print "attach-lyrics-sheet: ok"
