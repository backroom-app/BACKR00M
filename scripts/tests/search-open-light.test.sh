#!/bin/zsh
cd "${0:A:h}/../.."
app_root=Backroom
view=($app_root/Views/Search/SearchView*.swift)
grep -q "genreCards = Self.genreCounts" $view && { print "Search counts every song's genre on the main thread each time it opens"; exit 1 }
grep -q "SearchGenres.load(" $view || { print "Search's genre cards don't come from SearchGenres (counted off the main thread, kept per library version)"; exit 1 }
grep -q "genreCards.*= SearchGenres.peek(" $view || { print "reopening Search counts the genres again instead of showing the kept cards at once"; exit 1 }
grep -q "Work.background" Backroom/Views/Search/SearchGenres.swift || { print "SearchGenres counts on the main thread"; exit 1 }
disk=$(sed -n '/static func startingSearch(/,/^    }/p' Backroom/Backend/Library/LibraryDisk.swift)
print -r -- "$disk" | grep -A1 "await files.loaded()" | grep -q "LocalSearchIndex.shared" || { print "the library search index is first filled when Search opens, not when the library has loaded"; exit 1 }
grep -q "static let disk = startingSearch(" Backroom/Backend/Library/LibraryDisk.swift || { print "the library search index is first filled when Search opens, not when the library has loaded"; exit 1 }
grep -q "ModuleRegistry.shared.warmUp()" Backroom/Backend/Playback/MusicBackend.swift || { print "modules load the first time Search opens instead of at launch"; exit 1 }
grep -q "keyboardAppearance = .dark" Backroom/Views/Search/PullDownToOpen.swift && { print "the pull's keyboard has other traits than Search's field, so the keyboard redraws as Search opens"; exit 1 }
exit 0
