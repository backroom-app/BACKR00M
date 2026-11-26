import Foundation

var failures = 0
func expect<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

expect(FavoritesFile.entry(forKey: "local.Documents/Queen/A Night at the Opera/01 Death on Two Legs.flac"),
       "Queen/A Night at the Opera/01 Death on Two Legs.flac", "a library song is saved as its path inside the Music folder")
expect(FavoritesFile.key(forEntry: "Queen/A Night at the Opera/01 Death on Two Legs.flac"),
       "local.Documents/Queen/A Night at the Opera/01 Death on Two Legs.flac", "a saved path reads back as the same song")
expect(FavoritesFile.entry(forKey: "module.tidal:123"), "module.tidal:123", "a streamed song keeps its id")
expect(FavoritesFile.key(forEntry: "module.tidal:123"), "module.tidal:123", "a streamed id reads back unchanged")
expect(FavoritesFile.key(forEntry: FavoritesFile.entry(forKey: "local./tmp/x.mp3")), "local./tmp/x.mp3", "a path outside the app folder survives")

let keys: Set<String> = ["local.Documents/B/b.mp3", "local.Documents/A/a.flac", "catalog.42"]
let data = try FavoritesFile.encode(keys: keys)
expect(FavoritesFile.decode(data), keys, "the file reads back the same favorites")
let text = String(decoding: data, as: UTF8.self)
expect(text.contains("\"A/a.flac\""), true, "the file is a plain list of paths a person can read")
expect(text.contains("\\/"), false, "slashes are not escaped")
expect(text, "[\n  \"A/a.flac\",\n  \"B/b.mp3\",\n  \"catalog.42\"\n]", "the saved bytes are a sorted, indented list")
expect(FavoritesFile.decode(Data("not json".utf8)) == nil, true, "a broken file is not read as no favorites")

for key in ["local.Documents/create.flac", "local.Documents/module.x.mp3", "local.tmp/x.mp3", "local./var/a.m4a",
            "artistgrid.42", "catalog.42"] {
    expect(FavoritesFile.key(forEntry: FavoritesFile.entry(forKey: key)), key, "\(key) reads back as the same song")
}

if failures > 0 { exit(1) }
print("favorites-file: ok")
