import AVFoundation
import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1])

func silence() -> Data {
    func bytes<T: FixedWidthInteger>(_ value: T) -> Data { withUnsafeBytes(of: value.littleEndian) { Data($0) } }
    let samples = Data(count: 16_000)
    var wav = Data("RIFF".utf8) + bytes(UInt32(36 + samples.count)) + Data("WAVEfmt ".utf8)
    wav += bytes(UInt32(16)) + bytes(UInt16(1)) + bytes(UInt16(1)) + bytes(UInt32(8000))
    wav += bytes(UInt32(16_000)) + bytes(UInt16(2)) + bytes(UInt16(16))
    wav += Data("data".utf8) + bytes(UInt32(samples.count)) + samples
    return wav
}

let good = folder.appendingPathComponent("good.wav")
let dead = folder.appendingPathComponent("dead.m4a")
let stillDead = folder.appendingPathComponent("still-dead.m4a")
try silence().write(to: good)
try Data("gone".utf8).write(to: dead)
try Data("gone too".utf8).write(to: stillDead)

struct Refused: Error {}

@MainActor func until(_ condition: () -> Bool) async -> Bool {
    for _ in 0..<500 {
        if condition() { return true }
        try? await Task.sleep(nanoseconds: 10_000_000)
    }
    return false
}

@MainActor func settle() async {
    try? await Task.sleep(nanoseconds: 700_000_000)
}

@MainActor final class Song {
    let recovery: DeadLinkRecovery
    var answer: Result<URL?, Error>
    var slow = false
    var asked = 0
    var played: [URL] = []
    var gaveUp: [Error] = []
    var players: [AVPlayer] = []
    var release: CheckedContinuation<Void, Never>?

    init(_ answer: Result<URL?, Error>, recovery: DeadLinkRecovery = DeadLinkRecovery()) {
        self.answer = answer
        self.recovery = recovery
    }

    func item(_ url: URL) -> AVPlayerItem {
        let item = AVPlayerItem(url: url)
        players.append(AVPlayer(playerItem: item))
        return item
    }

    func start(_ item: AVPlayerItem) {
        recovery.follow(item,
                        freshLink: {
                            self.asked += 1
                            if self.slow { await withCheckedContinuation { self.release = $0 } }
                            return try self.answer.get()
                        },
                        play: { url in
                            self.played.append(url)
                            return self.item(url)
                        },
                        giveUp: { self.gaveUp.append($0) })
    }

    var current: AVPlayerItem? { players.last?.currentItem }
}

@MainActor func cutOff(_ item: AVPlayerItem) {
    NotificationCenter.default.post(name: AVPlayerItem.failedToPlayToEndTimeNotification, object: item,
                                    userInfo: [AVPlayerItemFailedToPlayToEndTimeErrorKey: URLError(.badServerResponse)])
}

@MainActor func run() async {
    let revived = Song(.success(good))
    revived.start(revived.item(dead))
    check(await until { revived.current?.status == .readyToPlay && !revived.played.isEmpty },
          "a dead link is replaced by a fresh one that plays")
    check(revived.asked == 1 && revived.played == [good] && revived.gaveUp.isEmpty, "one fresh link is asked for")
    if !revived.played.isEmpty, let item = revived.current {
        cutOff(item)
        check(await until { !revived.gaveUp.isEmpty }, "the fresh link dying later shows an error")
    }
    await settle()
    check(revived.asked == 1, "the provider is never asked a second time")

    let hopeless = Song(.success(stillDead))
    hopeless.start(hopeless.item(dead))
    check(await until { !hopeless.gaveUp.isEmpty }, "a fresh link that is dead too shows an error")
    await settle()
    check(hopeless.asked == 1 && hopeless.played == [stillDead] && hopeless.gaveUp.count == 1, "no loop")

    let refused = Song(.failure(Refused()))
    refused.start(refused.item(dead))
    check(await until { !refused.gaveUp.isEmpty }, "a provider that fails shows an error")
    check(refused.gaveUp.first is Refused && refused.played.isEmpty, "the error is the provider's own")

    let fixed = Song(.success(nil))
    fixed.start(fixed.item(dead))
    check(await until { !fixed.gaveUp.isEmpty }, "a link no provider can renew shows an error")
    check(fixed.played.isEmpty, "nothing else is tried")

    let middle = Song(.success(good))
    let playing = middle.item(good)
    middle.start(playing)
    await settle()
    check(middle.asked == 0, "a healthy link is left alone")
    cutOff(playing)
    cutOff(playing)
    check(await until { !middle.played.isEmpty }, "a link that dies mid-song is replaced")
    await settle()
    check(middle.asked == 1 && middle.gaveUp.isEmpty, "one death asks once")

    let already = Song(.success(good))
    let failed = already.item(dead)
    _ = await until { failed.status == .failed }
    already.start(failed)
    check(await until { already.played == [good] }, "a link that died before it was watched is replaced")

    let left = Song(.success(good))
    left.slow = true
    left.start(left.item(dead))
    _ = await until { left.release != nil }
    left.recovery.stop()
    left.release?.resume()
    await settle()
    check(left.asked == 1 && left.played.isEmpty && left.gaveUp.isEmpty, "leaving the song drops its fresh link")

    let shared = DeadLinkRecovery()
    let old = Song(.failure(Refused()), recovery: shared)
    old.slow = true
    old.start(old.item(dead))
    _ = await until { old.release != nil }
    let next = Song(.success(good), recovery: shared)
    next.start(next.item(dead))
    check(await until { next.played == [good] }, "the next song gets its own fresh link")
    old.release?.resume()
    await settle()
    check(old.played.isEmpty && old.gaveUp.isEmpty, "the previous song's answer is ignored")

    var links = ModuleStreamLinks()
    let first = URL(string: "https://cdn.example.com/first")!
    let second = URL(string: "https://cdn.example.com/second")!
    let unchecked = URL(string: "https://cdn.example.com/unchecked")!
    links.handOut(first, moduleID: "yt", trackID: "a")
    links.keep(first, moduleID: "yt", trackID: "a")
    links.handOut(second, moduleID: "yt", trackID: "b")
    links.keep(second, moduleID: "yt", trackID: "b")
    links.handOut(unchecked, moduleID: "yt", trackID: "c")
    let source = links.retire(first)
    check(source?.moduleID == "yt" && source?.trackID == "a", "a dead link names the provider and song it came from")
    check(links.link(moduleID: "yt", trackID: "a", at: Date()) == nil, "the dead link is not used again")
    check(links.link(moduleID: "yt", trackID: "b", at: Date()) == second, "other links stay")
    check(links.retire(unchecked)?.trackID == "c", "a link that was never saved can still be renewed")
    check(links.retire(URL(string: "https://tracker.example.com/file")!) == nil, "a link from no provider cannot be renewed")
}

await run()
if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: dead link")
