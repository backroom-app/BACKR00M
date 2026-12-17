#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
start=$(awk '/    private init\(\) \{/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/MediaLibrary.swift)
[[ -n $start ]] || { print -r -- "FAIL MediaLibrary's init not found"; exit 1 }
never "$start" 'Self.loadLibrary()' "with no saved first screen (Caches cleared, new phone) the whole library loads on the main thread before the first frame"
need "$start" 'fullLoad = Task { await self.loadInBackground() }' "the library does not load in the background"
[[ $(print -r -- "$start" | grep -cF 'loadInBackground()') == 1 ]] || { print -r -- "FAIL the library starts its background load from more than one place in init"; fail=1 }
load=$(awk '/    private func loadInBackground\(\) async \{/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/MediaLibrary.swift)
loaded=$(print -r -- "$load" | grep -nF 'isFullyLoaded = true' | head -1 | cut -d: -f1)
published=$(print -r -- "$load" | grep -nF 'albums = loaded' | head -1 | cut -d: -f1)
if [[ -z $loaded || -z $published ]] || (( loaded > published )); then
  print -r -- "FAIL the library publishes its albums before it counts as loaded: LibraryView redraws only when albums change, so an empty library never shows \"No music yet\""
  fail=1
fi
view=$(awk '/private var libraryScroll: some View/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Views/Library/LibraryView.swift)
need "$view" 'if LibraryEmpty.shows(loaded: LibraryState.shared.isLoaded,' "\"No music yet\" shows while the library is still loading"
empty=$(awk '/static func shows\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Core/Library/LibraryEmpty.swift)
need "$empty" 'loaded && ' "\"No music yet\" shows while the library is still loading: LibraryEmpty.shows is false until the library has loaded"
exit $fail
