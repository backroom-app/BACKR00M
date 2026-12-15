#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
file=$app/Backend/Search/ArtistPhotos.swift
fail=0
body=$(awk '/static func wikipediaText\(album title: String/{on=1} on{print} on&&/^    }$/{exit}' $file)
[[ -n $body ]] || { print -r -- "FAIL wikipediaText(album:artist:) is not in $file"; exit 1 }
search=$(print -r -- "$body" | awk '/wbsearchentities/{on=1} on{print} on&&/\]\)/{getline; print; exit}')
if ! print -r -- "$search" | grep -qE 'else \{ throw WikipediaMiss\(\) \}'; then
  print -r -- "FAIL a failed Wikidata album search returns nil, which DescriptionLookup saves as no description for a week; it must throw WikipediaMiss so nothing is saved"
  fail=1
fi
if print -r -- "$body" | grep -qE 'guard !performers\.isEmpty, *let search'; then
  print -r -- "FAIL no performer (a real miss) and a failed search (no answer) share one guard, so the failure is kept as a miss"
  fail=1
fi
(( fail )) || print -r -- "ok: a failed album search is not saved as no description"
exit $fail
