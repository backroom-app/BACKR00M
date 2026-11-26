import Foundation

@MainActor
func run() -> Int32 {
    var failures: Int32 = 0
    func expect(_ actual: [Int], _ expected: [Int], _ name: String) {
        if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
    }
    let memo = VersionedMemo<[Int]>()
    var source = [1, 2, 3]
    var builds = 0
    func read(_ version: Int, key: String = "") -> [Int] {
        memo.value(version: version, key: key) { builds += 1; return source.map { $0 * 2 } }
    }
    expect(read(1), [2, 4, 6], "first build")
    expect(read(1), [2, 4, 6], "same version reuses")
    if builds != 1 { print("FAIL rebuilt on same version: \(builds)"); failures += 1 }
    source = [1, 9, 3]
    expect(read(1), [2, 4, 6], "same count, first and last: stale until the version moves")
    expect(read(2), [2, 18, 6], "version bump refreshes an edit that kept count, first and last")
    expect(read(2, key: "other"), [2, 18, 6], "second key builds")
    if builds != 3 { print("FAIL build count \(builds)"); failures += 1 }
    source = [5]
    expect(read(3, key: "other"), [10], "new version drops every key")
    expect(read(3), [10], "old key rebuilt after the drop")
    source = [7]
    expect(read(2), [14], "a lower version rebuilds too")
    let empty = VersionedMemo<Int?>()
    var emptyBuilds = 0
    for _ in 0..<2 {
        let hit = empty.value(version: 1) { emptyBuilds += 1; return nil }
        if hit != nil { print("FAIL empty answer came back as \(String(describing: hit))"); failures += 1 }
    }
    if emptyBuilds != 1 { print("FAIL empty answer rebuilt: \(emptyBuilds)"); failures += 1 }
    return failures
}
exit(MainActor.assumeIsolated { run() })
