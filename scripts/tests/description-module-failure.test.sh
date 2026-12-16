#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
registry=$app/Backend/Modules/ModuleRegistry.swift
lookup=$app/Backend/Search/DescriptionLookup.swift
fail=0
body=$(awk '/func description\(_ query: \[String: Any\]\)/{on=1} on{print} on&&/^    }$/{exit}' $registry)
[[ -n $body ]] || { print -r -- "FAIL ModuleRegistry.description is not in $registry"; exit 1 }
if ! print -r -- "$body" | grep -qE 'func description\(_ query: \[String: Any\]\) async throws -> WikipediaText\?'; then
  print -r -- "FAIL ModuleRegistry.description gives nil both when the module found no description and when its call failed, so DescriptionLookup saves one timeout as no description for a week"
  fail=1
fi
if print -r -- "$body" | grep -q 'firstAnswer('; then
  print -r -- "FAIL ModuleRegistry.description reads modules through firstAnswer, which swallows a failed call as no answer"
  fail=1
fi
if [[ $(grep -c "try await ModuleRegistry.shared.description(" $lookup) -lt 2 ]]; then
  print -r -- "FAIL DescriptionLookup does not let a failed description call throw, so the Store saves it as a miss"
  fail=1
fi
(( fail )) || print -r -- "ok: a failed description call is not saved as no description"
exit $fail
