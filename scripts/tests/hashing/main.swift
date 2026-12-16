import Foundation

let lines = (try? String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)) ?? ""
var failures = 0
var checked = 0
for line in lines.split(separator: "\n") {
    let fields = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
    let got = fields[0] == "md5" ? Hashing.md5Hex(fields[1]) : Hashing.sha256Hex(fields[1])
    checked += 1
    if got != fields[2] {
        print("FAIL \(fields[0]) of \"\(fields[1])\" is \(got), expected \(fields[2])")
        failures += 1
    }
}
if checked != 8 { print("FAIL read \(checked) vectors, expected 8"); failures += 1 }
print(failures == 0 ? "hashing: \(checked) vectors match" : "hashing: \(failures) failed")
exit(failures == 0 ? 0 : 1)
