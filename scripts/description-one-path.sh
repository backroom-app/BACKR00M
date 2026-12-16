#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
files=(${(f)"$(find "$root" -name '*.swift' ! -name 'DescriptionSource.swift')"})
hits=$(grep -nE 'wikipedia\.org|rest_v1/page/summary|From \[Wikipedia\]' $files /dev/null)
if [[ -n "$hits" ]]; then
  print -r -- "Wikipedia text comes only through modules (getDescription, owner Dec 15): DescriptionLookup asks ModuleRegistry.description and DescriptionSource writes the credited note. The app never reads Wikipedia itself:"
  print -r -- "$hits"
  exit 1
fi
lookup=$(find "$root" -name 'DescriptionLookup.swift' | head -1)
if [[ -n $lookup ]]; then
  asks=$(grep -c 'await ModuleRegistry.shared.description(\[' $lookup)
  [[ $asks -eq 2 ]] || { print -r -- "DescriptionLookup asks the description modules for albums and artists (ModuleRegistry.shared.description, 2 calls; found $asks)"; exit 1 }
fi
