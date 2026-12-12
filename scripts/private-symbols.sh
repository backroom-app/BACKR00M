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
  locals=
  for binary in PrivateFrameworks/UIKitCore.framework/UIKitCore PrivateFrameworks/MediaCoreUI.framework/MediaCoreUI \
      Frameworks/SwiftUI.framework/SwiftUI Frameworks/SwiftUICore.framework/SwiftUICore; do
    file=$root/System/Library/$binary
    if [[ ! -f $file ]]; then
      [[ $binary == Frameworks/SwiftUICore* ]] && continue
      print -r -- "private-symbols: $source has no ${binary:t} as a file; what its folder holds:"
      ls -la ${file:h} 2>&1 | head -10
      fail=1; continue
    fi
    started=$SECONDS
    table=$(nm -a $file 2>/dev/null)
    read_names=$(print -r -- "$table" | awk 'NF >= 3 && $(NF-1) ~ /^[A-Z]$/ && $(NF-1) != "U" { print $NF }')
    print -r -- "private-symbols: ${binary:t} gave ${#${(f)read_names}} exported names in $(( SECONDS - started )) s"
    exports+=$'\n'$read_names
    locals+=$'\n'$(print -r -- "$table" | awk -v bin=${binary:t} 'NF >= 3 && $(NF-1) ~ /^[a-z]$/ { print bin, $NF }')
  done
  (( fail )) && exit 1
fi
print -r -- "private-symbols: names checked against $source"
wanted=$(mktemp)
print -rl -- ${names/#/_} > $wanted
found=(${(f)"$(print -r -- "$exports" | awk '{ print $NF }' | grep -xF -f $wanted | sort -u)"})
rm -f $wanted
for n in $names; do
  (( ${found[(Ie)_$n]} )) && continue
  print -r -- "No hidden symbol named \"$n\" in $source (C names drop one leading underscore): fix the name."; fail=1
  local_hit=$(print -r -- "$locals" | awk -v want="_$n" '$NF == want { print $1 }' | sort -u)
  [[ -n $local_hit ]] && print -r -- "  ${(j:, :)${(f)local_hit}} has it only as a local symbol, so the lookup at run time finds nothing"
done
exit $fail
