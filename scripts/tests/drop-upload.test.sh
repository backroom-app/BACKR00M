#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=Backroom
create=$app/Views/Create/CreateView.swift
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/drop-upload" Backroom/Views/Create/DropUpload.swift scripts/tests/drop-upload/main.swift 2>&1 || exit 1
"$tmpdir/drop-upload" || fail=1
if grep -n 'fileImporter' $create; then
  print -r -- "FAIL Create's upload doesn't use SwiftUI's .fileImporter: the window already has the Library's, and the pick never reached the drop"; fail=1
fi
grep -qE 'FilePicker\.present\(types: DropUpload\.types, multiple: true\)' $create || { print -r -- "FAIL Upload in a drop opens the shared file picker (FilePicker)"; fail=1 }
grep -qE 'DropUpload\.send\(' $create || { print -r -- "FAIL picked files go to the drop through DropUpload.send"; fail=1 }
grep -qE 'forOpeningContentTypes: types, asCopy: true' Backroom/Views/Shared/FilePicker.swift 2>/dev/null || { print -r -- "FAIL the picker hands over copies in the app's own folder (no security-scoped access to lose)"; fail=1 }
zsh scripts/one-file-picker.sh || fail=1
ONE_FILE_PICKER_BASELINE=/dev/null zsh scripts/one-file-picker.sh scripts/tests/drop-upload/bad >/dev/null && { print -r -- "FAIL a second .fileImporter passed the one-picker guard"; fail=1 }
exit $fail
