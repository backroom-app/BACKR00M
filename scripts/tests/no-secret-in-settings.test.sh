#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/no-secret-in-settings.sh
fail=0
mkdir -p $tmpdir/good $tmpdir/bad
cat > $tmpdir/good/Plain.swift <<'EOF'
final class Plain {
    @FileStorage("albumSortAscending") var ascending = ""
    func save(_ token: String, container: inout KeyedEncodingContainer<Keys>) throws {
        FileDefaults.shared.set(true, forKey: "albumSortAscending")
        UserDefaults.standard.removeObject(forKey: key)
        KeychainStore.save(token, account: "lastfm.apiKey")
        KeychainStore.rawSave(token, account: "create.session")
        try container.encode(token, forKey: .accessToken)
    }
}
EOF
cat > $tmpdir/bad/UserDefaultsToken.swift <<'EOF'
func keep(_ token: String) { UserDefaults.standard.set(token, forKey: "auth.token") }
EOF
cat > $tmpdir/bad/FileDefaultsKey.swift <<'EOF'
func keep(_ key: String) { FileDefaults.shared.set(key, forKey: Keys.apiKey) }
EOF
cat > $tmpdir/bad/LocalDefaults.swift <<'EOF'
func read() -> String? { let defaults = UserDefaults.standard; return defaults.string(forKey: Keys.apiKey) }
EOF
cat > $tmpdir/bad/StoredRefresh.swift <<'EOF'
struct V { @FileStorage("refreshToken") var refresh = "" }
EOF
cat > $tmpdir/bad/AppStorageSession.swift <<'EOF'
struct V { @AppStorage("lastfm.session.name") var name = "" }
EOF
cat > $tmpdir/bad/TwoLines.swift <<'EOF'
func keep(_ value: String) {
    FileDefaults.shared.set(value,
                            forKey: "spotify.clientSecret")
}
EOF
out=$(zsh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL plain settings were flagged:"; print -r -- "$out"; fail=1 }
out=$(zsh $guard $tmpdir/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL secrets saved as settings passed the guard"; fail=1 }
for f in UserDefaultsToken FileDefaultsKey LocalDefaults StoredRefresh AppStorageSession TwoLines; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "FAIL the guard missed $f.swift"; fail=1 }
done
out=$(zsh $guard 2>&1) || { print -r -- "FAIL a secret is kept in settings.json or UserDefaults:"; print -r -- "$out"; fail=1 }
exit $fail
