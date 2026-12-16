#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=Backroom
legal=$app/Views/Settings/LegalView.swift
fail() { print -r -- "$1"; exit 1 }
{ print -r -- 'import Foundation'
  awk '/^enum LegalLine/ {on=1} on {print} on && /^}/ {exit}' $legal
} > $tmpdir/LegalLine.swift
grep -q 'enum LegalLine' $tmpdir/LegalLine.swift || fail "LegalLine (which legal lines are gray) is missing from LegalView.swift"
swiftc -suppress-warnings -o $tmpdir/legal-text $tmpdir/LegalLine.swift scripts/tests/legal-text/main.swift 2>&1 || exit 1
$tmpdir/legal-text docs/legal || exit 1
view=$(awk '/^struct LegalDocView/ {on=1} on {print} on && /^}/ {exit}' $legal)
print -r -- "$view" | grep -q '\.foregroundStyle(\.primary)' || fail "LegalDocView sets its own white text: the screen that opens it (onboarding, Sign In) must not turn it gray"
print -r -- "$view" | grep -q '\.font(\.body)' || fail "LegalDocView sets its own body font: the Sign In small print must not shrink the document"
print "legal-text: ok"
