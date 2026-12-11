#!/bin/zsh
cd "${0:A:h}/../.."
book=Backroom/Debug/ScreenPictureBook.swift
pictures=Backroom/Debug/ScreenPictures.swift
[[ -f $book && -f $pictures ]] || { print "no screen pictures: Debug builds keep no picture of each screen"; exit 1 }
head -1 $pictures | grep -q '^#if DEBUG' && tail -1 $pictures | grep -q '^#endif' || { print "screen pictures must be Debug only"; exit 1 }
head -1 $book | grep -q '^#if DEBUG' || { print "screen picture rules must be Debug only"; exit 1 }
grep -q "DebugSnapshot.image" $pictures || { print "screen pictures must reuse DebugSnapshot's capture"; exit 1 }
grep -q "ScreenFacts.current()" $pictures && grep -q "ScreenFacts.current()" Backroom/Debug/FreezeLog.swift || { print "screen pictures and the freeze log must read the screen the same way (ScreenFacts.current)"; exit 1 }
grep -q "Work.background" $pictures || { print "screen pictures must encode and write through Work.background"; exit 1 }
grep -qE "DispatchQueue|Task\.detached|asyncAfter|Timer|Task\.sleep" $pictures && { print "screen pictures run on events only, background work through Work"; exit 1 }
grep -q "FileDefaults.shared" $pictures && ! grep -q "UserDefaults" $pictures || { print "the Keep Screen Pictures switch is saved through FileDefaults"; exit 1 }
grep -q 'Toggle("Keep Screen Pictures"' $pictures && grep -q 'Button("Share Screen Pictures")' $pictures || { print "Settings › Debug needs Keep Screen Pictures and Share Screen Pictures"; exit 1 }
grep -q "ScreenPictureSections()" Backroom/Views/Settings/BackendSettingsView.swift || { print "Settings › Debug does not show the screen pictures switch"; exit 1 }
grep -q "ScreenPictures.start()" Backroom/App/BackroomApp.swift || { print "screen pictures never start"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -D DEBUG -o $tmpdir/screen-pictures $book scripts/tests/screen-pictures/main.swift 2>&1 || exit 1
$tmpdir/screen-pictures
