#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-Backroom}
baseline=${ONE_FILE_PICKER_BASELINE:-scripts/one-file-picker.baseline}
current=$(grep -rnE '\.fileImporter\(|UIDocumentPickerViewController\(' "$root" --include='*.swift' | grep -v '/FilePicker\.swift:' | sed -E 's/:[0-9]+:[[:space:]]*/\t/' | sort -u)
new=$(comm -13 <(sort -u "$baseline" 2>/dev/null) <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Files are picked through FilePicker.present (one document picker for the whole window), not a new .fileImporter:"
  print -r -- "$new"; exit 1
fi
