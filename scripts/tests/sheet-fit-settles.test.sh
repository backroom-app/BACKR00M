#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
{ print -r -- 'import Foundation'
  awk '/^enum SheetFit/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Shared/SheetHeights.swift
} > $tmpdir/SheetFit.swift
swiftc -suppress-warnings -o $tmpdir/settles $tmpdir/SheetFit.swift scripts/tests/sheet-fit-settles/main.swift 2>&1 || exit 1
$tmpdir/settles || exit 1
rule=$(awk '/^private struct FittedSheetHeights/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Shared/SheetHeights.swift)
[[ $rule == *'SheetFit.Fitter'* && $rule != *'own + '* && $rule != *'SheetFit.need('* ]] || { print -r -- "FittedSheetHeights keeps its measuring in SheetFit.Fitter, so the height it asks for never adds its own height to a list measured at another height"; exit 1 }
