#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
fail=0
raw=$(grep -rn 'dlsym(' Backroom --include='*.swift' | grep -v '^Backroom/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$raw" ]]; then
  print -r -- "Look up Apple's hidden symbols only with privateSymbol(\"name\"), never dlsym:"; print -r -- "$raw"; fail=1
fi
nonlit=$(grep -rnE 'privateSymbol\([^")]' Backroom --include='*.swift' | grep -v '^Backroom/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$nonlit" ]]; then
  print -r -- "privateSymbol takes a written-out name so this check can verify it:"; print -r -- "$nonlit"; fail=1
fi
names=(${(f)"$(grep -rhoE 'privateSymbol\("[^"]+"' Backroom --include='*.swift' | sed -E 's/privateSymbol\("//; s/"$//' | sort -u)"})
if [[ -n $PRIVATE_SYMBOL_EXPORTS ]]; then
  exports=$(<$PRIVATE_SYMBOL_EXPORTS)
  source=$PRIVATE_SYMBOL_EXPORTS
else
  command -v xcrun >/dev/null 2>&1 || { print -r -- "private-symbols: needs a Mac with Xcode (xcrun)"; exit 1 }
  runtime=$(xcrun simctl list runtimes -j 2>/dev/null | python3 -c '
import json, sys
rows = [r for r in json.load(sys.stdin).get("runtimes", []) if r.get("platform") == "iOS" and r.get("isAvailable")]
rows.sort(key=lambda r: [int(p) for p in r.get("version", "0").split(".")])
if rows:
    r = rows[-1]
    print(r.get("runtimeRoot", ""), r.get("name", "?"), "(" + r.get("buildversion", "?") + ")", sep="\t")
')
  root=${runtime%%$'\t'*}
  if [[ -z $runtime || ! -d $root ]]; then
    print -r -- "private-symbols: no iOS Simulator runtime on this Mac, so the hidden names cannot be checked. Install one: xcodebuild -downloadPlatform iOS"
    exit 1
  fi
  source="${${runtime#*$'\t'}//$'\t'/ } at $root"
  exports=
  for binary in PrivateFrameworks/UIKitCore.framework/UIKitCore PrivateFrameworks/MediaCoreUI.framework/MediaCoreUI \
      Frameworks/SwiftUI.framework/SwiftUI Frameworks/SwiftUICore.framework/SwiftUICore; do
    file=$root/System/Library/$binary
    if [[ ! -f $file ]]; then
      [[ $binary == Frameworks/SwiftUICore* ]] && continue
      print -r -- "private-symbols: $source has no ${binary:t} as a file; what its folder holds:"
      ls -la ${file:h} 2>&1 | head -10
      fail=1; continue
    fi
    exports+=$'\n'$(xcrun dyld_info -exports $file 2>/dev/null; nm -gU $file 2>/dev/null)
  done
  (( fail )) && exit 1
fi
print -r -- "private-symbols: names checked against $source"
known=$(print -r -- "$exports" | awk '{ print $NF }' | sort -u)
for n in $names; do
  if ! print -r -- "$known" | grep -qxF -- "_$n"; then
    print -r -- "No hidden symbol named \"$n\" in $source (C names drop one leading underscore): fix the name."; fail=1
  fi
done
exit $fail
