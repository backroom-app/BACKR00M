#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
grep -q 'DiskSpace.free()' Backroom/Backend/Library/LibraryScanner.swift || { echo "FAIL ZIP import checks the phone's free space before unpacking"; fail=1 }
grep -q 'guard writeImported(' Backroom/Backend/Library/LibraryScanner.swift || { echo "FAIL ZIP import stops at the first file it cannot save"; fail=1 }
exit $fail
