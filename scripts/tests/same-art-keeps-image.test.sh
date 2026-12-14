#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
grep -q 'static func identity(_ url: URL?) -> String' $app/Core/Artwork/PictureAddress.swift || { print -r -- "FAIL one picture has one identity across its sizes (PictureAddress.identity) (owner, Dec 14: a song change to the same art flashed the placeholder)"; fail=1 }
view=$(awk '/^struct ArtworkView: View/,/^}/' $app/Views/Shared/ArtworkView.swift)
print -r -- "$view" | grep -q '\.id(PictureAddress.identity(url))' || { print -r -- "FAIL ArtworkView keeps its image across a song change to the same picture (.id(PictureAddress.identity(url)), not .id(url))"; fail=1 }
print -r -- "$view" | grep -qE '^\s*\.id\(url\)$' && { print -r -- "FAIL ArtworkView still resets on every new address (.id(url))"; fail=1 }
grep -q 'func samePictureKeepsOneIdentity' Tests/BackroomCoreTests/PictureAddressTests.swift 2>/dev/null || { print -r -- "FAIL PictureAddress.identity has no test"; fail=1 }
bar=$(awk '/\.task\(id: barCoverKey\) \{/,/^        \}$/' $app/App/ContentView.swift)
print -r -- "$bar" | grep -q 'if let shown = barShown, shown.picture == picture' || { print -r -- "FAIL the music bar keeps the art it shows when the next song has the same picture (barShown)"; fail=1 }
exit $fail
