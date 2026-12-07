import Foundation

final class ModuleEngine {}

var bodies: [(String, Data)] = [
    ("utf8", Data("{\"title\":\"Café ☕️ \\\"quoted\\\" 🎵\",\"n\":1}".utf8)),
    ("html", Data("<h2>Top Songs</h2>\n<a href=\"https://music.apple.com/x?i=1\">Ünïcode</a>".utf8)),
    ("latin1", Data([0x43, 0x61, 0x66, 0xE9, 0x20, 0xFF, 0x00, 0x41])),
    ("bom", Data([0xEF, 0xBB, 0xBF]) + Data("{\"a\":1}".utf8)),
    ("empty", Data()),
    ("binary", Data((0...255).map { UInt8($0) })),
]
var rows: [[String: String]] = []
for (name, data) in bodies {
    let reply = ModuleFetchReply(status: 200, data: data, url: "https://example.com/\(name)",
                                 headers: ["content-type": "text/plain"], statusText: "OK")
    rows.append(["name": name, "meta": reply.meta, "body": reply.body, "bytes": data.base64EncodedString()])
}
let out = try JSONSerialization.data(withJSONObject: rows)
try out.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))

var failures = 0
for row in rows {
    let meta = (try? JSONSerialization.jsonObject(with: Data(row["meta", default: ""].utf8))) as? [String: Any] ?? [:]
    if meta["body"] != nil { print("FAIL \(row["name"] ?? ""): the page text is sent inside the JSON a second time"); failures += 1 }
    let plain = row["name"] == "utf8" || row["name"] == "html" || row["name"] == "empty"
    if plain, meta["bodyBase64"] != nil {
        print("FAIL \(row["name"] ?? ""): a UTF-8 reply also crosses the bridge as base64"); failures += 1
    }
    if !plain, meta["bodyBase64"] == nil {
        print("FAIL \(row["name"] ?? ""): a reply whose text is not its exact bytes loses its bytes"); failures += 1
    }
}
if failures > 0 { exit(1) }
