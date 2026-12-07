import Foundation

let container = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let fm = FileManager.default
let artwork = container.appendingPathComponent("Documents/Artwork", isDirectory: true)
let neighbour = container.appendingPathComponent("Documents/ArtworkOld", isDirectory: true)
try fm.createDirectory(at: artwork, withIntermediateDirectories: true)
try fm.createDirectory(at: neighbour, withIntermediateDirectories: true)
let cover = artwork.appendingPathComponent("F1-2.jpg")
try Data("jpg".utf8).write(to: cover)
let secret = container.appendingPathComponent("Library/secret.json")
try fm.createDirectory(at: secret.deletingLastPathComponent(), withIntermediateDirectories: true)
try Data("{}".utf8).write(to: secret)
let link = artwork.appendingPathComponent("link.jpg")
try fm.createSymbolicLink(at: link, withDestinationURL: secret)

var failures: [String] = []

func expect(_ ok: Bool, _ what: String) {
    if !ok { failures.append(what) }
}

expect(AddressCheck.isFile(cover, inside: artwork), "a cover in the Artwork folder is refused")
expect(AddressCheck.isFile(URL(fileURLWithPath: artwork.path + "/./F1-2.jpg"), inside: artwork), "a cover written with ./ is refused")
expect(!AddressCheck.isFile(secret, inside: artwork), "a file outside the Artwork folder is read")
expect(!AddressCheck.isFile(URL(fileURLWithPath: artwork.path + "/../../Library/secret.json"), inside: artwork), "a ../ path out of the Artwork folder is read")
expect(!AddressCheck.isFile(neighbour.appendingPathComponent("x.jpg"), inside: artwork), "a folder whose name only starts with Artwork counts as inside")
expect(!AddressCheck.isFile(link, inside: artwork), "a link in the Artwork folder that points outside it is read")
expect(!AddressCheck.isFile(artwork, inside: artwork), "the Artwork folder itself counts as a cover")
expect(!AddressCheck.isFile(URL(string: "https://is1-ssl.mzstatic.com/a.jpg")!, inside: artwork), "a web address counts as a file in the Artwork folder")

if failures.isEmpty {
    print("ok: only files inside the Artwork folder are read as covers")
} else {
    for failure in failures { print("FAIL \(failure)") }
    exit(1)
}
