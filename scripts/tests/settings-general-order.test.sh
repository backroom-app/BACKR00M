#!/bin/zsh
cd "${0:A:h}/../.."
fail() { print -r -- "FAIL $1"; exit 1 }
settings=Backroom/Views/Settings/BackendSettingsView.swift
page=$(grep -F 'settingsPage("General"' $settings)
[[ -n $page ]] || fail "Settings has no General page"
first=$(print -r -- "$page" | sed -nE 's/.*settingsPage\("General"[^{]*\{ *([A-Za-z]+).*/\1/p')
[[ -n $first ]] || fail "can't read the General page's first section"
section=$(awk -v name="$first" '$0 ~ "var " name "[: ]" {on=1} on {print} on && /^    }$/ {exit}' $settings)
print -r -- "$section" | grep -q 'ColorPicker("Accent Color"' || fail "Accent Color is not the first item of General (it opens with $first)"
first_row=$(print -r -- "$section" | grep -m1 -E 'ColorPicker\(|Toggle\(|Picker\(|Stepper\(|Slider\(|LabeledContent\(|SettingRow\(title:')
print -r -- "$first_row" | grep -q 'ColorPicker("Accent Color"' || fail "Accent Color is not the first row of the General page's first section: $first_row"
grep -q '"Accent Color"' <(sed -n '/^enum SettingsSearch/,/^}/p' $settings) || fail "Settings search no longer finds Accent Color"
print "settings-general-order: ok"
