#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/sealed-store-not-in-documents.sh
fail=0
plant() {
  mkdir -p $tmpdir/$1/Backend/Support $tmpdir/$1/Backend/Store $tmpdir/$1/Core/Store
  print -r -- "$2" > $tmpdir/$1/Backend/Support/KeychainStore.swift
  print -r -- "$3" > $tmpdir/$1/Core/Store/SealedPlace.swift
}
good_keychain='enum KeychainStore {
    private static let file = sealedFile()
    private static func sealedFile() -> SavedFile<[String: String]> {
        let place = SealedPlace.live.adopt(CredentialsFile.name,
                                           movingFrom: DatabaseStore.folder.appendingPathComponent(CredentialsFile.name),
                                           backup: AppDataRegistry.backupURL(CredentialsFile.name))
        return SavedFile(url: place.url, backupURL: place.backupURL, format: CredentialsFile.format(key: { try masterKey() }))
    }
}'
good_place='struct SealedPlace {
    static let live = SealedPlace(folder: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0])
    func hide() { var values = URLResourceValues(); values.isExcludedFromBackup = true }
}'
plant good "$good_keychain" "$good_place"
out=$(zsh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL a sealed file in Application Support was flagged:"; print -r -- "$out"; fail=1 }
plant shortcut 'enum KeychainStore {
    private static let file = SavedFile<[String: String]>(
        CredentialsFile.name, format: CredentialsFile.format(key: { try masterKey() }))
}' "$good_place"
zsh $guard $tmpdir/shortcut >/dev/null 2>&1 && { print -r -- "FAIL a sealed file made with SavedFile(name:) (Documents) passed"; fail=1 }
plant documents 'enum KeychainStore {
    private static let file = SavedFile(url: DatabaseStore.folder.appendingPathComponent(CredentialsFile.name),
                                        backupURL: AppDataRegistry.backupURL(CredentialsFile.name), format: format)
}' "$good_place"
zsh $guard $tmpdir/documents >/dev/null 2>&1 && { print -r -- "FAIL a sealed file placed in DatabaseStore.folder passed"; fail=1 }
plant place "$good_keychain" 'struct SealedPlace {
    static let live = SealedPlace(folder: FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0])
    func hide() { var values = URLResourceValues(); values.isExcludedFromBackup = true }
}'
zsh $guard $tmpdir/place >/dev/null 2>&1 && { print -r -- "FAIL a SealedPlace in Documents passed"; fail=1 }
plant backed "$good_keychain" 'struct SealedPlace {
    static let live = SealedPlace(folder: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0])
}'
zsh $guard $tmpdir/backed >/dev/null 2>&1 && { print -r -- "FAIL a SealedPlace that goes into backups passed"; fail=1 }
out=$(zsh $guard 2>&1) || { print -r -- "FAIL the app's sealed store is in Documents or goes into backups:"; print -r -- "$out"; fail=1 }
exit $fail
