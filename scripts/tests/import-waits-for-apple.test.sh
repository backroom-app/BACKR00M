#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
importer=$app/Backend/Import/LibraryImporter.swift
page=$app/Views/Settings/ImportLibraryView.swift
pace=$app/Core/Import/ImportPace.swift
[[ -f $pace ]] || { print -r -- "FAIL there is no ImportPace in Core/Import: the wait for Apple's catalog is decided in Core, from its rate and its Retry-After"; fail=1 }
grep -qF 'Tap Continue' $importer && { print -r -- "FAIL LibraryImporter still stops and asks for Continue when Apple's catalog stops answering (owner, Dec 15): it waits and goes on by itself"; fail=1 }
grep -qE 'stop\(reason\)|case \.failure' $importer && { print -r -- "FAIL a failed Apple lookup still stops the import"; fail=1 }
grep -qF 'pace.take(now:' $importer || { print -r -- "FAIL LibraryImporter does not ask ImportPace before each Apple request"; fail=1 }
grep -qF 'pace.refused(retryAfter:' $importer || { print -r -- "FAIL a refused Apple request is not handed to ImportPace with its Retry-After"; fail=1 }
grep -qF 'UIApplication.didBecomeActiveNotification' $importer || { print -r -- "FAIL the import does not pick up again when Backroom comes back to the front"; fail=1 }
grep -qF 'func cancel()' $importer || { print -r -- "FAIL the import cannot be cancelled"; fail=1 }
grep -qF 'importer.cancel()' $page || { print -r -- "FAIL the import page has no Cancel while it works"; fail=1 }
grep -qF 'ImportPace.line(' $page || { print -r -- "FAIL the import page does not show the wait (\"Waiting for Apple, 40 s\") from ImportPace.line"; fail=1 }
grep -qF 'TimelineView' $page || { print -r -- "FAIL the wait's seconds do not count down on the import page"; fail=1 }
grep -qF 'Work.pause(' $importer || { print -r -- "FAIL the import waits some other way than Work.pause"; fail=1 }
exit $fail
