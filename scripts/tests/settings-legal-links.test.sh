#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail() { print -r -- "FAIL $1"; exit 1 }
settings=$app/Views/Settings/BackendSettingsView.swift
legal=$app/Views/Settings/LegalView.swift
mail=$app/Core/Support/TakedownMail.swift

grep -q 'settingsTile("Legal"' $settings && fail "Settings still lists Legal as a row; it is a link at the bottom now, listed once"
links=$(awk '/^struct SettingsLegalLinks/ {on=1} on {print} on && /^}/ {exit}' $settings)
[[ -n $links ]] || fail "SettingsLegalLinks (the Legal and DMCA Requests links under the last section) is missing from BackendSettingsView.swift"
grep -q 'SettingsLegalLinks(' $settings || fail "Settings does not show SettingsLegalLinks"
print -r -- "$links" | grep -q 'PageLink("Legal") { LegalListView() }' || fail "the Legal link does not push the Legal page (PageLink to LegalListView)"
print -r -- "$links" | grep -q 'PageLink("DMCA Requests") { TakedownRequestView() }' || fail "the DMCA Requests link does not push TakedownRequestView"
print -r -- "$links" | grep -q '\.linkStyle()' || fail "the links do not use the shared link style (.linkStyle())"
print -r -- "$links" | grep -qE 'accentColor|Color\(|\.tint\(' && fail "the links pick their own color; use .linkStyle()"
print -r -- "$links" | grep -q 'maxWidth: .infinity' || fail "the links are not centered across the list"

view=$(awk '/^struct TakedownRequestView/ {on=1} on {print} on && /^}/ {exit}' $legal)
[[ -n $view ]] || fail "TakedownRequestView is missing from LegalView.swift"
print -r -- "$view" | grep -q 'LegalDocView(doc: .copyright)' || fail "DMCA Requests does not show the copyright policy (docs/legal/COPYRIGHT.md) like Legal does"
print -r -- "$view" | grep -q 'floatingUniversalButton(' || fail "DMCA Requests has no button that writes the takedown email"
print -r -- "$view" | grep -q 'TakedownMail.url' || fail "the DMCA Requests button does not open TakedownMail.url"

[[ -f $mail ]] || fail "TakedownMail (Core/Support/TakedownMail.swift) is missing"
grep -q 'support@joinbackroom.app' $mail || fail "the takedown email does not go to support@joinbackroom.app"
grep -q 'mailto:' $mail || fail "TakedownMail does not build a mailto address"
for part in 'The copyrighted work' 'Where it is in Backroom' 'Your name' 'Your address' 'Your phone' 'Your email' 'good faith' 'penalty of perjury' 'Signature'; do
  grep -qi -- "$part" $mail || fail "the takedown template has no '$part' line"
done
grep -q 'support@joinbackroom.app' docs/legal/COPYRIGHT.md || fail "COPYRIGHT.md no longer names the address the template writes to"
print "settings-legal-links: ok"
