#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
create=$app/Views/Create/CreateView.swift
theme=$app/Views/Shared/Theme.swift
fail=0
style=$(awk '/    func linkStyle\(\) -> some View \{/,/^    \}/' $theme)
if ! print -r -- "$style" | grep -q 'tint(Palette.link).seeThrough(Palette.link)' || ! grep -q 'static let link = ' $theme; then
  print -r -- "FAIL links have one shared style, linkStyle() (Views/Shared/Theme.swift): Palette.link blue through the album page's see-through blend, .seeThrough, so they stay blue and readable over any moving background (owner, Dec 16)"
  fail=1
fi
signin=$(awk '/^private struct CreateSignInView/,/^}/' $create)
blocks=$(print -r -- "$signin" | awk '
  /Button[ ({]/ && !inb { inb = 1; buf = "" }
  inb { buf = buf $0 "\n" }
  inb && /\.buttonStyle\(/ { if ($0 ~ /\.buttonStyle\(\.plain\)/) { n++; if (buf !~ /\.linkStyle\(\)/) bad++ } inb = 0 }
  END { print n + 0, bad + 0 }')
read count bad <<< "$blocks"
if (( count < 3 || bad > 0 )); then
  print -r -- "FAIL every link on Create (Sign In / Sign Up, Forgot password?, Use Password / Email Code) uses the shared linkStyle() ($count text buttons, $bad without it; owner, Dec 16: links were hard to read over the moving background)"
  fail=1
fi
if ! print -r -- "$signin" | awk '/LegalAgreementText\(\)/ { on = 1 } on { print } on && /linkStyle|Button/ { exit }' | grep -q '\.linkStyle()'; then
  print -r -- "FAIL the Terms and Privacy links on Create use the shared linkStyle() too"
  fail=1
fi
if grep -nE '\.foregroundStyle\(ModSettings\.accent\)|\.tint\(ModSettings\.accent\)|Color\.accentColor|\.foregroundStyle\(\.blue\)' $create; then
  print -r -- "FAIL no text on Create draws its own blue or accent; links go through linkStyle()"
  fail=1
fi
exit $fail
