#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
list=$app/Resources/PlaceNames.tsv
grep -q $'^Ellenton\t27\\.52\t-82\\.53$' $list || { print -r -- "FAIL the bundled town list is GeoNames cities1000 (towns of 1,000 people and up): Ellenton, FL, the nearest listed town to Parrish, is in it (owner, Dec 14: a session in Parrish was named Ruskin; GeoNames has no Parrish, FL at all, so only the Apple lookup names it)"; fail=1 }
(( $(wc -l < $list) > 100000 )) || { print -r -- "FAIL the bundled town list has fewer than 100,000 towns; rebuild it from cities1000 with scripts/place-names.py"; fail=1 }
grep -qF 'cities1000.txt' scripts/place-names.py || { print -r -- "FAIL scripts/place-names.py says to build the list from cities1000"; fail=1 }
exit $fail
