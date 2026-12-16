#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
hits=$(grep -rnE 'callAsyncJavaScript|evaluateJavaScript|WKUserScript|addUserScript|WKScriptMessageHandler|ScriptMessageHandler' "$root" --include='*.swift' | grep -v "/Backend/Import/WebSessionImport/\|/Views/MCUI/\|/Views/Settings/Chroma/")
if [[ -n "$hits" ]]; then
  print -r -- "Reading a service's logged-in web session (script run in a web view) lives only in Backend/Import/WebSessionImport/: read-only, the user's own library, on the device."
  print -r -- "$hits"; exit 1
fi
