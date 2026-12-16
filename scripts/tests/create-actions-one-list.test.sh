#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
create=$app/Views/Create/CreateView.swift
fail=0
actions=$(awk '/^enum CreateAction/,/^}/' $create)
buttons=$(awk '/^private struct CreateBottomButtons/,/^}/' $create)
cases=(${(f)"$(print -r -- "$actions" | sed -nE 's/^    case ([a-zA-Z]+)$/\1/p')"})
if [[ -z $actions || ${#cases} -eq 0 ]]; then
  print -r -- "FAIL the Create tab's actions are one list, enum CreateAction (one case per action, each with its title)"
  fail=1
fi
if print -r -- "$buttons" | grep -qE 'Button\("|Import Audio|AudioImportPicker' \
  || ! print -r -- "$buttons" | grep -q 'ForEach(CreateAction.allCases)'; then
  print -r -- "FAIL Settings' account sheet draws its bottom buttons from CreateAction.allCases, with no button of its own (owner, Dec 16: it had an Import Audio the Create tab doesn't have)"
  fail=1
fi
tab=$(print -r -- "$buttons" | awk '/} else {/ { on = 1 } on')
for c in $cases; do
  print -r -- "$tab" | grep -q "CreateAction.$c" || { print -r -- "FAIL the Create tab shows every CreateAction too (missing $c), so the tab and the account sheet never differ"; fail=1 }
done
view=$(awk '/^struct CreateView: View/,/^}/' $create)
if print -r -- "$view" | grep -q '\.tint(nil)' || ! print -r -- "$view" | grep -q '\.tint(\.white)'; then
  print -r -- "FAIL Create is drawn with the white tint like every tab, also as Settings' account sheet; a nil tint brings back the system blue (owner, Dec 16: the sheet's drop button was blue)"
  fail=1
fi
exit $fail
