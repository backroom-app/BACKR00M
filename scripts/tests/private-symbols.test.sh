#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
export PRIVATE_SYMBOL_EXPORTS=$PWD/scripts/tests/private-symbols/exports.txt
list=$probe_root/Backroom/Backend/Support/PrivateSymbol.swift
cp $list $probe_root/list.orig
fail=0
out=$(scripts/private-symbols.sh 2>&1) || { print -r -- "FAIL: the app's hidden names are not all found in the export list: $out"; fail=1 }
[[ $out == *"names checked against $PRIVATE_SYMBOL_EXPORTS"* ]] || { print -r -- "FAIL: the check does not say where it read the names: $out"; fail=1 }
[[ $out == *'"_UIEnhancedLandscapeEnabled" is device-only'* ]] || { print -r -- "FAIL: a device-only name missing from the exports is not called device-only: $out"; fail=1 }
[[ $out == *"Swift types (PrivateType) checked against $PRIVATE_SYMBOL_EXPORTS"* ]] || { print -r -- "FAIL: the Swift types the app finds by name are not checked: $out"; fail=1 }
types=$probe_root/Backroom/Backend/Support/PrivateType.swift
cp $types $probe_root/types.orig 2>/dev/null
sed -i.bak 's/^    case backdropView = /    case madeUpType = "MediaCoreUI.MadeUpTypeForTheTest"\n    case backdropView = /' $types && rm -f $types.bak
out=$(AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh 2>&1) && { print -r -- "FAIL: a made-up Swift type passed"; fail=1 }
[[ $out == *'No Swift struct "MediaCoreUI.MadeUpTypeForTheTest"'* ]] || { print -r -- "FAIL: the made-up Swift type is not named: $out"; fail=1 }
cp $probe_root/types.orig $types 2>/dev/null
sed -i.bak 's/^    case backdropView = "\(.*\)"$/    case backdropView="\1"/' $types && rm -f $types.bak
AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh >/dev/null 2>&1 && { print -r -- "FAIL: a Swift type spelled another way was skipped silently"; fail=1 }
cp $probe_root/types.orig $types 2>/dev/null
probe_run scripts/private-symbols.sh ZZTypeProbe.swift 'let zz = getsectiondata(h, "__TEXT", "__swift5_types", &n)'
(( code != 0 )) || { print -r -- "FAIL: a raw read of the Swift type list outside PrivateType passed"; fail=1 }
sed -i.bak 's/^    case uiEnhancedLandscapeEnabled = /    case madeUp = "_UIMadeUpNameForTheTest"\n    case uiEnhancedLandscapeEnabled = /' $list && rm -f $list.bak
out=$(AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh 2>&1) && { print -r -- "FAIL: a made-up hidden name passed"; fail=1 }
[[ $out == *'"_UIMadeUpNameForTheTest"'* ]] || { print -r -- "FAIL: the made-up name is not named: $out"; fail=1 }
out=$(AMR_GUARD_ROOT=$probe_root PRIVATE_SYMBOL_TABLE=$PWD/scripts/tests/private-symbols/table.tsv scripts/private-symbols.sh 2>&1)
[[ $out == *"UIKitCore has it only as a local symbol"* ]] || { print -r -- "FAIL: a name only local in UIKitCore is not called local: $out"; fail=1 }
[[ $out == *"near miss: MediaCoreUI undefined __UIMadeUpNameForTheTestV2 from UIKitCore"* ]] || { print -r -- "FAIL: a similar imported name and its library are not shown: $out"; fail=1 }
sed -i.bak 's/= \[\.uiEnhancedLandscapeEnabled\]$/= [.madeUp, .uiEnhancedLandscapeEnabled]/' $list && rm -f $list.bak
AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh >/dev/null 2>&1 || { print -r -- "FAIL: a name marked device-only failed when absent"; fail=1 }
cp $probe_root/list.orig $list
sed -i.bak 's/^    case [A-Za-z]* = "\(.*\)"$/    case \1/' $list && rm -f $list.bak
AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh >/dev/null 2>&1 && { print "FAIL: a list with no readable names passed"; fail=1 }
cp $probe_root/list.orig $list
sed -i.bak 's/^    case uiEnhancedLandscapeEnabled = /    case spaced="_UIMadeUpNameForTheTest"\n    case uiEnhancedLandscapeEnabled = /' $list && rm -f $list.bak
out=$(AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh 2>&1) && { print -r -- "FAIL: a case spelled another way was skipped silently"; fail=1 }
[[ $out == *"cases"* ]] || { print -r -- "FAIL: the count mismatch is not explained: $out"; fail=1 }
cp $probe_root/list.orig $list
print -r -- 'let zz = dlsym(nil, "x")' > $probe_root/Backroom/Views/ZZPrivateProbe.swift
AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh >/dev/null 2>&1 && { print "FAIL: a raw dlsym passed"; fail=1 }
fakes=$(mktemp -d)
mkdir -p $fakes/bin $fakes/root/System/Library/PrivateFrameworks/UIKitCore.framework $fakes/root/System/Library/PrivateFrameworks/MediaCoreUI.framework $fakes/root/System/Library/Frameworks/SwiftUI.framework
for f in PrivateFrameworks/UIKitCore.framework/UIKitCore PrivateFrameworks/MediaCoreUI.framework/MediaCoreUI Frameworks/SwiftUI.framework/SwiftUI; do print x > $fakes/root/System/Library/$f; done
mkdir -p $fakes/newer $fakes/images
print -r -- '{"runtimes":[{"platform":"iOS","isAvailable":true,"version":"26.1","name":"iOS 26.1","buildversion":"BUILD1","runtimeRoot":"'$fakes'/root"},{"platform":"iOS","isAvailable":true,"version":"26.4","name":"iOS 26.4","buildversion":"BUILD9","runtimeRoot":"'$fakes'/newer"}]}' > $fakes/runtimes.json
print -r -- '#!/bin/sh
[ "$1 $2 $3" = "simctl list runtimes" ] && exec cat "'$fakes'/runtimes.json"
exit 1' > $fakes/bin/xcrun
print -r -- '#!/bin/sh
echo "$*" >> "'$fakes'/nm.calls"
if [ "$1" = -m ]; then echo "                 (undefined) external _fakeImport (from UIKitCore)"; exit 0; fi
awk "NF { print \"0000000000000080 T \" \$NF }" "'$PRIVATE_SYMBOL_EXPORTS'"
echo "0000000000000090 t _fakeLocal"' > $fakes/bin/nm
chmod +x $fakes/bin/xcrun $fakes/bin/nm
mac_run() { env -u PRIVATE_SYMBOL_EXPORTS PATH=$fakes/bin:$PATH PRIVATE_SYMBOL_IOS=${ios:-26.1} PRIVATE_SYMBOL_IPSW_DIR=$fakes/images PRIVATE_SYMBOL_DYLIBS=$fakes/dylibs PRIVATE_SYMBOL_TABLE_COPY=$fakes/$1.tsv ${2:+PRIVATE_SYMBOL_CACHE=$2} zsh scripts/private-symbols.sh 2>&1 }
rm -f $fakes/nm.calls
out=$(mac_run plain) || { print -r -- "FAIL: the Mac path with fake binaries failed: $out"; fail=1 }
[[ -s $fakes/nm.calls ]] || { print -r -- "FAIL: the Mac path never read the binaries with nm: $out"; fail=1 }
[[ -s $fakes/plain.tsv ]] || { print -r -- "FAIL: the name table copy is missing or empty: $out"; fail=1 }
[[ $out == *"names checked against iOS 26.1 (BUILD1) simulator"* ]] || { print -r -- "FAIL: the check did not read the target iOS's runtime (a newer one is installed): $out"; fail=1 }
out=$(ios=26.2 mac_run missing) && { print -r -- "FAIL: a target iOS with no runtime and no restore image passed on another runtime: $out"; fail=1 }
[[ $out == *"no iOS 26.2 here"* ]] || { print -r -- "FAIL: a missing target iOS is not named: $out"; fail=1 }
print x > $fakes/images/iPhone1,1_26.1_DEV1_Restore.ipsw
mkdir -p $fakes/dylibs && cp -R $fakes/root $fakes/dylibs/DEV1
mkdir -p $fakes/dylibs/DEV1/exports
print -r -- "--- !tapi-tbd
exports:
  - targets:          [ arm64e-ios ]
    symbols:          [ _MadeUpTrieOnlyName,
                        '_\$s11MediaCoreUI15MadeUpTrieOnlyVMa' ]
reexports: [ _MadeUpReexport ]" > $fakes/dylibs/DEV1/exports/MediaCoreUI.tbd
rm -f $fakes/nm.calls
out=$(mac_run device) && { print -r -- "FAIL: on the device's own frameworks a missing device-only name passed: $out"; fail=1 }
[[ -s $fakes/nm.calls ]] || { print -r -- "FAIL: the restore image's frameworks were not read: $out"; fail=1 }
grep -qx $'MediaCoreUI\texported\t_MadeUpTrieOnlyName\t' $fakes/device.tsv && grep -qx $'MediaCoreUI\texported\t_$s11MediaCoreUI15MadeUpTrieOnlyVMa\t' $fakes/device.tsv || { print -r -- "FAIL: names in the export trie (the extracted binaries' own trie is empty) were not read from the cache's tbd"; fail=1 }
grep -q '_MadeUpReexport' $fakes/device.tsv && { print -r -- "FAIL: a name outside the tbd's symbols lists was read as exported"; fail=1 }
[[ $out == *"iOS 26.1 (DEV1, iPhone1,1) device shared cache"* && $out == *'No hidden symbol named "_UIEnhancedLandscapeEnabled"'* ]] || { print -r -- "FAIL: the restore image of the target iOS was not preferred, or a device-only name was excused on the device: $out"; fail=1 }
rm -rf $fakes/images/* $fakes/dylibs
rm -f $fakes/nm.calls
out=$(mac_run filled $fakes/cache) || { print -r -- "FAIL: the run that fills the cache failed: $out"; fail=1 }
[[ -s $fakes/nm.calls ]] || { print -r -- "FAIL: an empty cache did not read the binaries: $out"; fail=1 }
cmp -s $fakes/plain.tsv $fakes/filled.tsv || { print -r -- "FAIL: the table differs between no cache and an empty cache"; fail=1 }
rm -f $fakes/nm.calls
out=$(mac_run cached $fakes/cache) || { print -r -- "FAIL: the run from the cache failed: $out"; fail=1 }
[[ -e $fakes/nm.calls ]] && { print -r -- "FAIL: a filled cache still ran nm: $(cat $fakes/nm.calls)"; fail=1 }
[[ $out == *"from the cache"* ]] || { print -r -- "FAIL: the run does not say it read the cache: $out"; fail=1 }
cmp -s $fakes/plain.tsv $fakes/cached.tsv || { print -r -- "FAIL: the table read from the cache differs from the one read with nm"; fail=1 }
sed -i.bak 's/BUILD1/BUILD2/' $fakes/runtimes.json && rm -f $fakes/runtimes.json.bak
rm -f $fakes/nm.calls
out=$(mac_run newer $fakes/cache) || { print -r -- "FAIL: the run on a new runtime build failed: $out"; fail=1 }
[[ -s $fakes/nm.calls ]] || { print -r -- "FAIL: a new runtime build reused the old build's cache: $out"; fail=1 }
rm -rf $fakes
[[ $fail -eq 0 ]] && print "private-symbols: ok"
exit $fail
