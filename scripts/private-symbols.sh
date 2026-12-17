#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
fail=0
raw=$(grep -rn 'dlsym(' Backroom --include='*.swift' | grep -v '^Backroom/Backend/Support/PrivateSymbol.swift:')
if [[ -n "$raw" ]]; then
  print -r -- "Look up Apple's hidden symbols only through PrivateSymbol (Backend/Support/PrivateSymbol.swift), never dlsym:"; print -r -- "$raw"; fail=1
fi
raw=$(grep -rn '__swift5_types' Backroom --include='*.swift' | grep -v '^Backroom/Backend/Support/PrivateType.swift:')
if [[ -n "$raw" ]]; then
  print -r -- "Find Apple's hidden Swift types only through PrivateType (Backend/Support/PrivateType.swift), never by reading __swift5_types:"; print -r -- "$raw"; fail=1
fi
typelist=Backroom/Backend/Support/PrivateType.swift
types=(${(f)"$(sed -nE 's/^ *case ([A-Za-z0-9_]+) = "([^".]+\.[^"]+)"$/\2/p' $typelist 2>/dev/null)"})
typecases=$(grep -cE '^ *case ' $typelist 2>/dev/null)
if (( ${#types} == 0 || typecases != ${#types} )); then
  print -r -- "private-symbols: $typelist declares ${typecases:-0} cases but ${#types} read as 'case name = \"Image.Type\"' (one per line); write every case that way so each type is checked"; exit 1
fi
list=Backroom/Backend/Support/PrivateSymbol.swift
cases=(${(f)"$(sed -nE 's/^ *case ([A-Za-z0-9_]+) = "([^"]+)"$/\1\t\2/p' $list)"})
if (( ${#cases} == 0 )); then
  print -r -- "private-symbols: no names found in $list (each is 'case name = \"symbol\"')"; exit 1
fi
declared=$(awk '/^ *case / { line = $0; sub(/^ *case /, "", line); n += split(line, parts, ",") } END { print n + 0 }' $list)
if (( declared != ${#cases} )); then
  print -r -- "private-symbols: $list declares $declared cases but only ${#cases} read as 'case name = \"symbol\"' (one per line); write every case that way so each name is checked"; exit 1
fi
device=(${(s:,:)${${"$(sed -nE 's/^ *static let deviceOnly: Set<PrivateSymbol> = \[(.*)\]$/\1/p' $list)"// /}//./}})
names=() deviceNames=()
for row in $cases; do
  names+=(${row#*$'\t'})
  (( ${device[(Ie)${row%%$'\t'*}]} )) && deviceNames+=(${row#*$'\t'})
done
work=$(mktemp -d)
typeset -A binfile
trap 'rm -rf $work' EXIT
table=$work/table.tsv
: > $table
if [[ -n $PRIVATE_SYMBOL_EXPORTS ]]; then
  awk 'NF { print "fixture\texported\t" $NF "\t" }' $PRIVATE_SYMBOL_EXPORTS >> $table
  [[ -n $PRIVATE_SYMBOL_TABLE ]] && cat $PRIVATE_SYMBOL_TABLE >> $table
  source=$PRIVATE_SYMBOL_EXPORTS
else
  command -v xcrun >/dev/null 2>&1 || { print -r -- "private-symbols: needs a Mac with Xcode (xcrun)"; exit 1 }
  # Backroom targets one iOS (owner, Dec 16: 27.0.1), so the names are checked against that iOS only, never the
  # newest SDK or runtime on this Mac: first the device's own shared cache from that iOS's restore image, else the
  # simulator runtime of the same version.
  target=${PRIVATE_SYMBOL_IOS:-27.0.1}
  wanted=(PrivateFrameworks/UIKitCore.framework/UIKitCore PrivateFrameworks/MediaCoreUI.framework/MediaCoreUI
      Frameworks/SwiftUI.framework/SwiftUI Frameworks/SwiftUICore.framework/SwiftUICore
      Frameworks/QuartzCore.framework/QuartzCore Frameworks/CoreText.framework/CoreText ../../usr/lib/libMobileGestalt.dylib)
  extra=(Frameworks/QuartzCore.framework/QuartzCore Frameworks/CoreText.framework/CoreText ../../usr/lib/libMobileGestalt.dylib)
  # iOS 27 keeps its frameworks only inside the dyld shared cache: pull the four out with Apple's
  # dsc_extractor.bundle, which ships with macOS.
  pull() {
    if [[ ! -x $work/dsc-extract ]]; then
      print -r -- '#include <dlfcn.h>
#include <stdio.h>
typedef int (*extract_fn)(const char *, const char *, void (^)(unsigned, unsigned));
int main(int argc, const char **argv) {
    void *h = dlopen("/usr/lib/dsc_extractor.bundle", RTLD_LAZY);
    extract_fn f = h ? (extract_fn)dlsym(h, "dyld_shared_cache_extract_dylibs_progress") : 0;
    if (argc != 3 || !f) { fprintf(stderr, "dsc-extract: no dsc_extractor.bundle\n"); return 1; }
    return f(argv[1], argv[2], ^(unsigned done, unsigned total) {});
}' > $work/dsc-extract.c
      xcrun clang -o $work/dsc-extract $work/dsc-extract.c || return 1
    fi
    rm -rf $work/dsc
    $work/dsc-extract $1 $work/dsc || { print -r -- "private-symbols: could not extract $1"; return 1 }
    for b in $wanted; do
      [[ -f $work/dsc/System/Library/$b ]] || continue
      mkdir -p $2/System/Library/${b:h} && mv $work/dsc/System/Library/$b $2/System/Library/$b
    done
    rm -rf $work/dsc
  }
  runtimes=$(xcrun simctl list runtimes -j 2>/dev/null)
  older=$(print -r -- "$runtimes" | python3 -I -c '
import json, sys
version = lambda v: [int(p) for p in v.split(".")]
target = version(sys.argv[1])
rows = [r for r in json.load(sys.stdin).get("runtimes", []) if r.get("platform") == "iOS" and r.get("isAvailable")]
rows.sort(key=lambda r: version(r.get("version", "0")))
for r in rows:
    if [26, 0] <= version(r.get("version", "0")) < target[:2]:
        print(r.get("runtimeRoot", ""), r.get("name", "?") + " (" + r.get("buildversion", "?") + ")", sep="\t")
' $target)
  images=()
  ipsws=${PRIVATE_SYMBOL_IPSW_DIR-$HOME/Projects/BACKR00M-re}
  [[ -n $ipsws ]] && images=($ipsws/*_${target}_*_Restore.ipsw(N))
  if (( $#images )); then
    image=$images[1]
    build=${${image:t}#*_${target}_}; build=${build%%_*}
    newest="iOS $target ($build, ${${image:t}%%_*})"
    root=${PRIVATE_SYMBOL_DYLIBS:-$HOME/Library/Caches/backroom-gate/private-symbols}/$build
    if [[ ! -f $root/System/Library/$wanted[1] || ! -f $root/System/Library/$wanted[2] || ! -f $root/exports/${wanted[2]:t}.tbd ]]; then
      command -v ipsw >/dev/null 2>&1 || { print -r -- "private-symbols: reading $image:t needs ipsw (brew install blacktop/tap/ipsw)"; exit 1 }
      print -r -- "private-symbols: extracting the device shared cache from $image:t (once per build, kept in $root)"
      ipsw extract --dyld --dyld-arch arm64e -o $work/ipsw $image > $work/ipsw.log 2>&1 || { cat $work/ipsw.log; exit 1 }
      dsc=($work/ipsw/**/dyld_shared_cache_arm64e(N))
      [[ -n $dsc ]] || { print -r -- "private-symbols: $image:t gave no arm64e shared cache"; cat $work/ipsw.log; exit 1 }
      rm -rf $root.part && pull $dsc[1] $root.part || exit 1
      for b in $wanted; do
        ipsw dyld tbd $dsc[1] ${${:-/System/Library/$b}:a} -o $root.part/exports > $work/tbd.log 2>&1 || { cat $work/tbd.log; exit 1 }
      done
      rm -rf $work/ipsw
      rm -rf $root && mkdir -p ${root:h} && mv $root.part $root || exit 1
    fi
    # The device itself: names absent only in the simulator must be there.
    deviceNames=()
    source="$newest device shared cache from $image:t"
  else
    runtime=$(print -r -- "$runtimes" | python3 -I -c '
import json, sys
target = sys.argv[1]
same = [r for r in json.load(sys.stdin).get("runtimes", []) if r.get("platform") == "iOS" and r.get("isAvailable")
        and r.get("version") in (target, ".".join(target.split(".")[:2]))]
same.sort(key=lambda r: r.get("version") != target)
if same:
    r = same[0]
    print(r.get("runtimeRoot", ""), r.get("name", "?"), "(" + r.get("buildversion", "?") + ")", sep="\t")
' $target)
    root=${runtime%%$'\t'*}
    if [[ -z $runtime || ! -d $root ]]; then
      print -r -- "private-symbols: no iOS $target here, so the hidden names cannot be checked. Put its restore image (*_${target}_*_Restore.ipsw) in ${ipsws:-PRIVATE_SYMBOL_IPSW_DIR} with ipsw installed, or install the iOS ${target%.*} simulator runtime: xcodebuild -downloadPlatform iOS -buildVersion $target"
      exit 1
    fi
    newest=${${runtime#*$'\t'}//$'\t'/ }
    source="$newest simulator at $root"
  fi
  print -r -- "private-symbols: checking iOS $target (the iOS Backroom targets; PRIVATE_SYMBOL_IOS picks another): $source"
  cache=
  if [[ -n $PRIVATE_SYMBOL_CACHE ]]; then
    key=$(print -r -- "$newest" | cat - ${0:A} | python3 -I -c 'import hashlib, sys; print(hashlib.sha256(sys.stdin.buffer.read()).hexdigest()[:16])')
    cache=$PRIVATE_SYMBOL_CACHE/$key
    mkdir -p $cache || exit 1
    print -r -- "private-symbols: name table cache $cache ($newest and this script)"
  fi
  bins=$root
  dsc=$root/System/Library/Caches/com.apple.dyld/dyld_sim_shared_cache_$(uname -m)
  from_cache() {
    [[ $bins != $root ]] && return 0
    [[ -f $dsc ]] || return 1
    pull $dsc $work/bins || return 1
    bins=$work/bins
    print -r -- "private-symbols: frameworks read from the runtime's shared cache (${dsc:t})"
  }
  for binary in $wanted; do
    file=$bins/System/Library/$binary
    [[ ! -f $file ]] && from_cache && file=$bins/System/Library/$binary
    if [[ ! -f $file ]]; then
      [[ $binary == Frameworks/SwiftUICore* || -n ${extra[(r)$binary]} ]] && continue
      print -r -- "private-symbols: $source has no ${binary:t} as a file; what its folder holds:"
      ls -la ${file:h} 2>&1 | head -10
      fail=1; continue
    fi
    started=$SECONDS
    kept=${cache:+$cache/${binary:t}.tsv}
    if [[ -n $kept && -s $kept ]]; then
      cat $kept >> $table
      print -r -- "private-symbols: ${binary:t} from the cache"
      continue
    fi
    one=$work/one.tsv
    nm -a $file 2>/dev/null | awk -v bin=${binary:t} 'NF >= 3 {
      k = $(NF-1)
      if (k == "U") next
      print bin "\t" (k ~ /^[A-Z]$/ ? "exported" : "local") "\t" $NF "\t" }' > $one
    if [[ $binary != *UIKitCore* ]]; then
      nm -m -u $file 2>/dev/null | awk -v bin=${binary:t} '/external/ {
        lib = "?"
        if (match($0, /\(from [^)]+\)/)) lib = substr($0, RSTART + 6, RLENGTH - 7)
        for (i = 1; i <= NF; i++) if ($i == "external") name = $(i+1)
        print bin "\tundefined\t" name "\t" lib }' >> $one
    fi
    tbd=$root/exports/${binary:t}.tbd
    [[ -f $tbd ]] && awk -v bin=${binary:t} '
      /^ *(weak-)?symbols:/ { reading = 1; sub(/^[^:]*:/, "") }
      /^ *[a-z-]+:/ && !/^ *(weak-)?symbols:/ { reading = 0 }
      reading {
        n = split($0, parts, /[^A-Za-z0-9_$.]+/)
        for (i = 1; i <= n; i++) if (parts[i] != "") print bin "\texported\t" parts[i] "\t"
        if ($0 ~ /\]/) reading = 0
      }' $tbd >> $one
    cat $one >> $table
    if [[ -n $kept && -s $one ]]; then
      cp $one $kept.part && mv $kept.part $kept
    fi
    print -r -- "private-symbols: ${binary:t} read in $(( SECONDS - started )) s"
  done
  (( fail )) && exit 1
fi
print -r -- "private-symbols: names checked against $source"
[[ -n $PRIVATE_SYMBOL_TABLE_COPY ]] && cp $table $PRIVATE_SYMBOL_TABLE_COPY
print -rl -- $names > $work/names
print -rl -- $deviceNames > $work/device
print -rl -- $types > $work/types
print -r -- "private-symbols: Swift types (PrivateType) checked against $source"
python3 -I - $table $work/names "$source" $work/device $work/types <<'PY' || fail=1
import re, sys
table, names_file, source, device_file, types_file = sys.argv[1:6]
device = {n for n in open(device_file).read().split("\n") if n}
rows = [line.rstrip("\n").split("\t") for line in open(table) if line.count("\t") >= 3]
exported = {r[2] for r in rows if r[1] == "exported"}
bad = 0
for wanted in [t for t in open(types_file).read().split("\n") if t]:
    image, name = wanted.split(".", 1)
    struct = re.compile(r"(^|[^0-9])" + str(len(name)) + re.escape(name) + r"(33_[0-9A-F]{32}LL)?V$")
    if any(r[0] in (image, "fixture") and struct.search(r[2]) for r in rows):
        continue
    bad = 1
    print(f'No Swift struct "{wanted}" in {source} (no symbol names it as a struct of {image}): fix PrivateType.')
for name in [n for n in open(names_file).read().split("\n") if n]:
    want = "_" + name
    if want in exported:
        continue
    if name in device:
        print(f'"{name}" is device-only (PrivateSymbol.deviceOnly): absent in {source} as expected; its caller gets the absent value')
        continue
    bad = 1
    print(f'No hidden symbol named "{name}" in {source} (C names drop one leading underscore): fix the name.')
    local = sorted({r[0] for r in rows if r[1] == "local" and r[2] == want})
    if local:
        print(f"  {', '.join(local)} has it only as a local symbol, so the lookup at run time finds nothing")
        with open(table + ".local", "a") as out:
            out.write("".join(f"{binary}\t{want}\n" for binary in local))
    else:
        with open(table + ".gone", "a") as out:
            out.write(want + "\n")
    words = [w for w in re.findall(r"[A-Z][a-z0-9]+|[A-Z]+(?![a-z])", name) if w != "UI"]
    pairs = [(a + b).lower() for a, b in zip(words, words[1:])] or [w.lower() for w in words]
    near = sorted({(r[0], r[1], r[2], r[3]) for r in rows if r[2] != want and any(p in r[2].lower() for p in pairs)})
    if not near:
        print(f"  no near miss for {', '.join(pairs)} among the exported, local and imported names read")
    for binary, kind, symbol, lib in near[:25]:
        print(f"  near miss: {binary} {kind} {symbol}" + (f" from {lib}" if kind == "undefined" else ""))
    if len(near) > 25:
        print(f"  ... {len(near) - 25} more near misses")
sys.exit(bad)
PY
if [[ -n ${root:-} ]]; then
  lib=${bins:-$root}/System/Library
  for binary in UIKitCore MediaCoreUI SwiftUI SwiftUICore; do
    file=(${lib}/*Frameworks/$binary.framework/$binary(N))
    [[ -n $file ]] && binfile[$binary]=$file[1]
  done
  while IFS=$'\t' read -r binary want; do
    file=${binfile[$binary]}
    arch=()
    lipo -archs $file 2>/dev/null | grep -qw arm64 && arch=(-arch arm64)
    print -r -- "  first instructions of $want in $binary ($newest):"
    otool $arch -tV -p $want $file 2>/dev/null | head -60 | sed 's/^/    /'
  done < <(cat $table.local 2>/dev/null)
  while read -r want; do
    while IFS=$'\t' read -r old label; do
      [[ -d $old ]] || continue
      media=$old/System/Library/PrivateFrameworks/MediaCoreUI.framework/MediaCoreUI
      uikit=$old/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore
      imported=$(nm -m -u $media 2>/dev/null | grep -F " $want " | sed -n 's/.*(from \([^)]*\)).*/\1/p' | head -1)
      if grep -qaF -- "$want" $uikit 2>/dev/null; then
        print -r -- "  $want exists in $label${imported:+ (MediaCoreUI imports it from $imported)}, gone in $newest"
      else
        print -r -- "  $want is not in $label either${imported:+ (though MediaCoreUI imports it from $imported)}"
      fi
    done <<< "$older"
    words=$(print -r -- ${want#_} | sed -E 's/^_?UI//; s/([a-z])([A-Z])/\1 \2/g' | tr ' ' '\n' | grep -vxE 'Enabled|Disabled|From|With|Is|To' | awk 'length >= 5' | paste -sd'|' -)
    for binary in MediaCoreUI UIKitCore; do
      print -r -- "  strings in $binary ($newest) holding ${words//|/ or } (first 40):"
      strings -a ${binfile[$binary]} 2>/dev/null | grep -iE -- "$words" | head -40 | sed 's/^/    /'
    done
  done < <(cat $table.gone 2>/dev/null)
fi
exit $fail
