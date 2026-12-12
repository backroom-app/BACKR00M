#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom}
baseline=${ONE_KEYCHAIN_BASELINE:-scripts/one-keychain.baseline}
current=$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' ! -path '*/Views/Settings/Chroma/*' -exec awk '
  { s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s) }
  /SecItemAdd|SecItemUpdate|SecItemCopyMatching|SecItemDelete|kSecClass/ && FILENAME !~ /\/Backend\/Support\/KeychainStore\.swift$/ { print FILENAME "\t" s; next }
  /AES\.GCM|SymmetricKey/ && FILENAME !~ /\/(Backend\/(Support\/KeychainStore|Store\/CredentialsFile)|Core\/Shared\/Hashing)\.swift$/ { print FILENAME "\t" s }
' {} + | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
[[ -f $baseline ]] || baseline=/dev/null
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Keychain items (SecItem*, kSecClass) are read and written only by Backend/Support/KeychainStore.swift, and sealing (AES.GCM, SymmetricKey) happens only there and in Backend/Store/CredentialsFile.swift (HMAC keys only in Core/Shared/Hashing.swift). Use KeychainStore.save / rawSave."
  print -r -- "$new"; exit 1
fi
