#!/bin/zsh
cd "${0:A:h}/.."
fail=0
raw=$(grep -rn 'dlsym(' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$raw" ]]; then
  print -r -- "Look up Apple's hidden symbols only with privateSymbol(\"name\"), never dlsym:"; print -r -- "$raw"; fail=1
fi
nonlit=$(grep -rnE 'privateSymbol\([^")]' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$nonlit" ]]; then
  print -r -- "privateSymbol takes a written-out name so this check can verify it:"; print -r -- "$nonlit"; fail=1
fi
exports=reverse/wave/ios27-exports.txt
[[ -s $exports ]] || exports=${$(git rev-parse --git-common-dir 2>/dev/null):A:h}/reverse/wave/ios27-exports.txt
if [[ ! -s $exports ]]; then
  print -r -- "Missing $exports (export names from the iOS 27 cache); regenerate it before committing."; exit 1
fi
grep -rhoE 'privateSymbol\("[^"]+"' AppleMusicReplica --include='*.swift' | sed -E 's/privateSymbol\("//; s/"$//' | sort -u | while read -r n; do
  if ! grep -qxF -- "_$n" $exports; then
    print -r -- "Apple's system has no symbol named \"$n\" (C names drop one leading underscore): fix the name."; fail=1
  fi
done
exit $fail
