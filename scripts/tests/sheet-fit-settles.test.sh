#!/bin/zsh
cd "${0:A:h}/../.."
rule=$(awk '/^private struct FittedSheetHeights/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Shared/SheetHeights.swift)
[[ $rule == *'SheetFit.Fitter'* && $rule != *'own + '* && $rule != *'SheetFit.need('* ]] || { print -r -- "FittedSheetHeights keeps its measuring in SheetFit.Fitter, so the height it asks for never adds its own height to a list measured at another height"; exit 1 }
