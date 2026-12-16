#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
src=$app/Views/Shared/UniversalButton.swift
style=$(awk '/^struct GlassPillButtonStyle/ {on=1} on {print} on && /^}/ {exit}' $src)
fail=0
[[ -n $style ]] || { print -r -- "GlassPillButtonStyle is missing from $src"; exit 1 }
[[ $style == *'.buttonStyle(.glass)'* ]] || { print -r -- "Sheet buttons (.glassPill) must be the system glass button, the same glass iOS draws for top-bar buttons: build GlassPillButtonStyle on .buttonStyle(.glass)."; fail=1 }
[[ $style != *actionGlass* && $style != *'.clear'* && $style != *glassEffect* ]] || { print -r -- "GlassPillButtonStyle draws its own glass; sheet buttons use the system glass of the top-bar buttons."; fail=1 }
extra=$(grep -n 'GlassPillButtonStyle(' $app -r --include='*.swift' | grep -v "^$src:")
[[ -z $extra ]] || { print -r -- "Sheet buttons use .glassPill or .glassPillCompact, never a hand-sized GlassPillButtonStyle:"; print -r -- "$extra"; fail=1 }
exit $fail
