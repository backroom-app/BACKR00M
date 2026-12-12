#!/bin/zsh
cd "${0:A:h}/../.."
rule=$(awk '/^private struct FittedSheetHeights/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Shared/SheetHeights.swift)
[[ $rule == *'SheetFit.Fitter'* && $rule != *'own + '* && $rule != *'SheetFit.need('* ]] || { print -r -- "FittedSheetHeights keeps its measuring in SheetFit.Fitter, so the height it asks for never adds its own height to a list measured at another height"; exit 1 }
stack=$(awk '/^struct SheetBottomStack/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Shared/SheetHeights.swift)
[[ $stack == *'@State private var row = SheetFit.Footer.Row()'* && $stack == *'row.measured($0)'* && $stack == *'value: row.footer)'* ]] || { print -r -- "SheetBottomStack hands its measured height to SheetFit.Footer.Row and sends the row's footer, so a bottom row not measured yet holds the sheet (review c, tests-3)"; exit 1 }
[[ $(print -r -- $stack | grep -c 'row\.') == 2 && $(print -r -- $stack | grep -c 'SheetFit\.Footer\.\(of\|measured\|none\|pending\)') == 0 ]] || { print -r -- "SheetBottomStack touches its row only to measure it and read its footer, and makes no footer of its own"; exit 1 }
