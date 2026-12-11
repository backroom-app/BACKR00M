#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
for place in \
  "Backend/Library/LibraryScanner.swift:withCappedTags()" \
  "Backend/Library/DatabaseStore.swift:withCappedTags()" \
  "Backend/Modules/ModuleEngine.swift:TagText.cappedLine(" \
  "Backend/Create/CreateService.swift:withCappedTags()" \
  "Views/Trackers/TrackerSongs.swift:withCappedTags()"; do
  file=${place%%:*}; call=${place#*:}
  if ! grep -qF -- "$call" "$app/$file"; then
    print -r -- "FAIL $file takes song text in without capping it ($call)"; fail=1
  fi
done
exit $fail
