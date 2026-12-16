#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/app-network-guard.sh
fail=0
mkdir -p $tmpdir/good $tmpdir/bad
cat > $tmpdir/good/Plain.swift <<'EOF'
import WebKit
func plain(_ start: String) -> Bool { start.hasPrefix("http://") || start.hasPrefix("https://") }
let site = URL(string: "https://joinbackroom.app")
func make() -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.websiteDataStore = .nonPersistent()
    return WKWebView(frame: .zero, configuration: configuration)
}
let item = [kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
// a note about http://example.com is not an address
EOF
cat > $tmpdir/good.plist <<'EOF'
<key>CFBundleURLSchemes</key>
EOF
cat > $tmpdir/bad/PlainHTTP.swift <<'EOF'
let site = URL(string: "http://example.com/feed")
EOF
cat > $tmpdir/bad/PlainHTTPHost.swift <<'EOF'
func site(_ host: String) -> URL? { URL(string: "http://\(host)/feed") }
EOF
cat > $tmpdir/bad/DefaultStore.swift <<'EOF'
func make(_ configuration: WKWebViewConfiguration) { configuration.websiteDataStore = .default() }
EOF
cat > $tmpdir/bad/NamedDefaultStore.swift <<'EOF'
let store = WKWebsiteDataStore.default()
EOF
cat > $tmpdir/bad/NoStore.swift <<'EOF'
func make() -> WKWebView { WKWebView(frame: .zero, configuration: WKWebViewConfiguration()) }
EOF
cat > $tmpdir/bad/BackedUpKey.swift <<'EOF'
let item = [kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock]
EOF
cat > $tmpdir/bad/AlwaysKey.swift <<'EOF'
let item = [kSecAttrAccessible as String: kSecAttrAccessibleAlways]
EOF
cat > $tmpdir/bad/SyncedKey.swift <<'EOF'
let item = [kSecAttrSynchronizable as String: true]
EOF
cat > $tmpdir/bad/TrustAll.swift <<'EOF'
func urlSession(_ s: URLSession, didReceive c: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
    (.useCredential, URLCredential(trust: c.protectionSpace.serverTrust!))
}
EOF
cat > $tmpdir/bad/OpenFile.swift <<'EOF'
func keep(_ data: Data, at url: URL) throws { try data.write(to: url, options: .noFileProtection) }
EOF
cat > $tmpdir/bad.plist <<'EOF'
<key>NSAppTransportSecurity</key><dict><key>NSAllowsArbitraryLoads</key><true/></dict>
EOF
out=$(APP_NETWORK_GUARD_PLIST=$tmpdir/good.plist zsh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL safe code was flagged:"; print -r -- "$out"; fail=1 }
out=$(APP_NETWORK_GUARD_PLIST=$tmpdir/bad.plist zsh $guard $tmpdir/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL unsafe network, web view, Keychain and file code passed the guard"; fail=1 }
for f in PlainHTTP PlainHTTPHost DefaultStore NamedDefaultStore NoStore BackedUpKey AlwaysKey SyncedKey TrustAll OpenFile; do
  print -r -- "$out" | grep -q "/$f.swift" || { print -r -- "FAIL the guard missed $f.swift"; fail=1 }
done
print -r -- "$out" | grep -q "bad.plist" || { print -r -- "FAIL the guard missed NSAllowsArbitraryLoads in Info.plist"; fail=1 }
cat > $tmpdir/home.plist <<'EOF'
<key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>
EOF
out=$(APP_NETWORK_GUARD_PLIST=$tmpdir/home.plist zsh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL plain http to the home network only (owner, Dec 16: a Mac's music folder, slskd) was flagged:"; print -r -- "$out"; fail=1 }
cat > $tmpdir/wide.plist <<'EOF'
<key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/><key>NSExceptionDomains</key><dict><key>example.com</key><dict/></dict></dict>
EOF
out=$(APP_NETWORK_GUARD_PLIST=$tmpdir/wide.plist zsh $guard $tmpdir/good 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL an exception for a named server passed next to the home-network one"; fail=1 }
out=$(zsh $guard 2>&1) || { print -r -- "FAIL the app breaks a network or storage rule:"; print -r -- "$out"; fail=1 }
exit $fail
