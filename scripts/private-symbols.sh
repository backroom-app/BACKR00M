#!/bin/zsh
cd "${0:A:h}/.."
fail=0
raw=$(grep -rn 'dlsym(' Backroom --include='*.swift' | grep -v '^Backroom/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$raw" ]]; then
  print -r -- "Look up Apple's hidden symbols only with privateSymbol(\"name\"), never dlsym:"; print -r -- "$raw"; fail=1
fi
nonlit=$(grep -rnE 'privateSymbol\([^")]' Backroom --include='*.swift' | grep -v '^Backroom/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$nonlit" ]]; then
  print -r -- "privateSymbol takes a written-out name so this check can verify it:"; print -r -- "$nonlit"; fail=1
fi
sdk=$(xcrun --sdk iphoneos --show-sdk-path 2>/dev/null)
if [[ ! -d $sdk/System/Library ]]; then
  print -r -- "No iOS SDK found (xcrun --sdk iphoneos): this check runs only on a Mac with Xcode."; exit 1
fi
grep -rhoE 'privateSymbol\("[^"]+"' Backroom --include='*.swift' | sed -E 's/privateSymbol\("//; s/"$//' | sort -u | while read -r n; do
  if ! grep -rqwF --include='*.tbd' -- "_$n" $sdk/System/Library; then
    print -r -- "The iOS SDK in $sdk exports no symbol named \"$n\" (C names drop one leading underscore): fix the name."; fail=1
  fi
done
exit $fail
