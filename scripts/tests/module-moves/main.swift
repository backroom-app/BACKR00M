import Foundation

var failures = 0
func expect(_ actual: String, _ expected: String, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js"),
       "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js",
       "YouTube Music Direct installed from the personal account moves to the Backroom account")
expect(ModuleMoves.current("https://example.com/other.js"), "https://example.com/other.js", "other modules keep their address")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: module moves")
