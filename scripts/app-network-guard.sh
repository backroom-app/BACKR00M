#!/bin/zsh
cd "${0:A:h}/.."
roots=(${@:-Backroom Packages/TrackerKit/Sources})
plist=${APP_NETWORK_GUARD_PLIST:-Info.plist}
swift_files=(${(f)"$(find $roots -name '*.swift' ! -path '*/Views/MCUI/*' ! -path '*/Views/Settings/Chroma/*' 2>/dev/null)"})
hits=()
for f in $swift_files; do
  hits+=(${(f)"$(awk -v file="$f" '
    { line = $0; sub(/^[ \t]*\/\/.*/, "", line) }
    line ~ /"http:\/\/[^"]/ { print file ":" FNR ": plain http address (use https): " $0 }
    line ~ /WKWebsiteDataStore\.default\(\)|websiteDataStore[ \t]*=[ \t]*\.default\(\)/ { print file ":" FNR ": web view keeps cookies on disk (use .nonPersistent()): " $0 }
    line ~ /kSecAttrAccessibleAlways|kSecAttrAccessibleAfterFirstUnlock([^T]|$)|kSecAttrAccessibleWhenUnlocked([^T]|$)/ { print file ":" FNR ": Keychain item can leave the phone in a backup (use a ThisDeviceOnly class): " $0 }
    line ~ /kSecAttrSynchronizable/ { print file ":" FNR ": Keychain item syncs through iCloud: " $0 }
    line ~ /URLCredential\(trust:|SecTrustSetExceptions|SecTrustSetAnchorCertificates|serverTrust/ { print file ":" FNR ": certificate trust overridden: " $0 }
    line ~ /noFileProtection|FileProtectionType\.none|completeFileProtectionNone/ { print file ":" FNR ": file saved without Data Protection: " $0 }
  ' "$f")"})
  if grep -q 'WKWebViewConfiguration()' "$f" && ! grep -q 'websiteDataStore = \.nonPersistent()' "$f"; then
    hits+=("$f: a web view is made without websiteDataStore = .nonPersistent(), so a sign-in's cookies stay on the phone")
  fi
done
if [[ -f $plist ]] && grep -nE 'NSAllowsArbitraryLoads|NSExceptionAllowsInsecureHTTPLoads|NSAllowsLocalNetworking|NSExceptionMinimumTLSVersion' "$plist" >/dev/null; then
  hits+=("$plist: App Transport Security is loosened: $(grep -nE 'NSAllowsArbitraryLoads|NSExceptionAllowsInsecureHTTPLoads|NSAllowsLocalNetworking|NSExceptionMinimumTLSVersion' "$plist" | head -3 | tr '\n' ' ')")
fi
if (( ${#hits} )); then
  print -r -- "The app talks only https, keeps sign-in web views without saved cookies, keeps Keychain items on this device, never trusts other certificates and never saves files without Data Protection:"
  print -rl -- $hits
  exit 1
fi
