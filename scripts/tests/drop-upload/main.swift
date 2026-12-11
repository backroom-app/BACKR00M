import Foundation

struct Refused: LocalizedError {
    var errorDescription: String? { "too big" }
}

func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL \(what)")
        exit(1)
    }
}

let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

func picked(_ names: [String]) throws -> [URL] {
    try names.map { name in
        let url = folder.appendingPathComponent(name)
        try Data(name.utf8).write(to: url)
        return url
    }
}

var sent: [String] = []
let two = try picked(["Intro.mp3", "Outro.m4a"])
let none = await DropUpload.send(two) { url in
    sent.append(String(decoding: try Data(contentsOf: url), as: UTF8.self))
}
check(sent == ["Intro.mp3", "Outro.m4a"], "every picked file is uploaded to the drop, in the order picked (got \(sent))")
check(none == nil, "a pick that uploads fully reports no failure")
check(two.allSatisfy { !FileManager.default.fileExists(atPath: $0.path) }, "the picked copies are removed after the upload")

sent = []
let mixed = try picked(["Big.wav", "Small.mp3"])
let failure = await DropUpload.send(mixed) { url in
    if url.lastPathComponent == "Big.wav" { throw Refused() }
    sent.append(url.lastPathComponent)
}
check(sent == ["Small.mp3"], "one refused file doesn't stop the rest (got \(sent))")
check(failure == "Big.wav: too big", "the failure names the file and why (got \(failure ?? "nil"))")
check(mixed.allSatisfy { !FileManager.default.fileExists(atPath: $0.path) }, "a refused file's copy is removed too")

sent = []
let gone = await DropUpload.send([]) { sent.append($0.lastPathComponent) }
check(sent.isEmpty && gone == nil, "an empty pick uploads nothing")
print("drop upload ok")
