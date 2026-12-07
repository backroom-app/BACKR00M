#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/one-keychain.sh
fail=0
plant() {
  mkdir -p ${1:h}
  print -r -- "$2" > $1
}
print -n > $tmpdir/empty.baseline
plant $tmpdir/good/Backend/Support/KeychainStore.swift 'enum KeychainStore {
    static func q() -> [String: Any] { [kSecClass as String: kSecClassGenericPassword] }
    static func add() { SecItemAdd(q() as CFDictionary, nil); SecItemDelete(q() as CFDictionary) }
    static let key = SymmetricKey(size: .bits256)
}'
plant $tmpdir/good/Backend/Store/CredentialsFile.swift 'enum CredentialsFile {
    static func seal(_ d: Data, _ k: SymmetricKey) throws -> Data? { try AES.GCM.seal(d, using: k).combined }
}'
plant $tmpdir/good/Views/MCUI/Port.swift 'func port() { SecItemCopyMatching(nil, nil) }'
plant $tmpdir/good/Views/Settings/Chroma/Port.swift 'func port() { _ = SymmetricKey(size: .bits128) }'
out=$(ONE_KEYCHAIN_BASELINE=$tmpdir/empty.baseline zsh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL the one Keychain and sealing path was flagged:"; print -r -- "$out"; fail=1 }
plant $tmpdir/bad/Backend/Social/TokenVault.swift 'func keep(_ q: CFDictionary) { SecItemAdd(q, nil) }'
plant $tmpdir/bad/Backend/Social/TokenRead.swift 'func read(_ q: CFDictionary) { SecItemCopyMatching(q, nil) }'
plant $tmpdir/bad/Views/Create/SignIn.swift 'let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword]'
plant $tmpdir/bad/Backend/Library/Seal.swift 'func seal(_ d: Data, _ k: SymmetricKey) throws -> Data? { try AES.GCM.seal(d, using: k).combined }'
plant $tmpdir/bad/Backend/Support/KeychainStoreCopy.swift 'func drop(_ q: CFDictionary) { SecItemUpdate(q, q); SecItemDelete(q) }'
out=$(ONE_KEYCHAIN_BASELINE=$tmpdir/empty.baseline zsh $guard $tmpdir/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL Keychain or sealing calls outside KeychainStore passed the guard"; fail=1 }
for f in TokenVault TokenRead SignIn Seal KeychainStoreCopy; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "FAIL the guard missed $f.swift"; fail=1 }
done
ONE_KEYCHAIN_BASELINE=$tmpdir/listed.baseline zsh $guard --write-baseline $tmpdir/bad >/dev/null 2>&1
out=$(ONE_KEYCHAIN_BASELINE=$tmpdir/listed.baseline zsh $guard $tmpdir/bad 2>&1) || { print -r -- "FAIL a baselined site was flagged:"; print -r -- "$out"; fail=1 }
out=$(zsh $guard 2>&1) || { print -r -- "FAIL the app has Keychain or sealing calls outside KeychainStore:"; print -r -- "$out"; fail=1 }
exit $fail
