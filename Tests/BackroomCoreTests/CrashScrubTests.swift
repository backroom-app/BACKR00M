import Foundation
import Testing
@testable import BackroomCore

struct CrashScrubTests {
    static let payload = """
    {
      "timeStampBegin": "2026-12-15 10:00:00",
      "timeStampEnd": "2026-12-16 10:00:00",
      "crashDiagnostics": [{
        "version": "1.0.0",
        "callStackTree": {
          "callStackPerThread": true,
          "callStacks": [
            {"threadAttributed": false, "callStackRootFrames": [
              {"binaryName": "OtherThread", "binaryUUID": "11111111-2222-3333-4444-555555555555", "offsetIntoBinaryTextSegment": 9, "address": 99}
            ]},
            {"threadAttributed": true, "callStackRootFrames": [
              {"binaryName": "libswiftCore.dylib", "binaryUUID": "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE", "offsetIntoBinaryTextSegment": 4096, "address": 7341568, "sampleCount": 1,
               "subFrames": [
                 {"binaryName": "Backroom", "binaryUUID": "0F1E2D3C-4B5A-6978-8796-A5B4C3D2E1F0", "offsetIntoBinaryTextSegment": 81234, "address": 4371234, "sampleCount": 1,
                  "subFrames": [
                    {"binaryName": "/private/var/containers/Bundle/Application/1B4E28BA-2FA1-11D2-883F-0016D3CCA427/Backroom.app/Backroom", "offsetIntoBinaryTextSegment": 5, "address": 6},
                    {"binaryName": "UIKitCore", "offsetIntoBinaryTextSegment": 777, "address": 8}
                  ]}
               ]}
            ]}
          ]
        },
        "diagnosticMetaData": {
          "appVersion": "1.4",
          "appBuildVersion": "212",
          "osVersion": "iPhone OS 26.1 (23B85)",
          "deviceType": "iPhone17,2",
          "platformArchitecture": "arm64e",
          "regionFormat": "US",
          "bundleIdentifier": "backroom.backroom.backroom",
          "exceptionType": 1,
          "exceptionCode": 0,
          "signal": 11,
          "terminationReason": "Namespace SIGNAL, Code 11 Segmentation fault: 11 reading /var/mobile/Containers/Data/Application/1B4E28BA-2FA1-11D2-883F-0016D3CCA427/Documents/Maya's Song.mp3 for maya@example.com at https://api.example.com/v1/x?token=abc from 192.168.1.20 token eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9 \\"Saturn\\" by 'SZA' user 4155550123",
          "virtualMemoryRegionInfo": "0 is not in any region. Bytes before following region: 4334387200",
          "exceptionReason": {"composedMessage": "*** -[__NSArrayM objectAtIndex:]: index 3 beyond bounds for Maya's playlist", "exceptionName": "NSRangeException", "className": "NSException", "arguments": ["Maya's playlist"]}
        }
      }],
      "hangDiagnostics": [{
        "callStackTree": {"callStacks": [{"threadAttributed": true, "callStackRootFrames": [{"binaryName": "Backroom", "offsetIntoBinaryTextSegment": 10}]}]},
        "diagnosticMetaData": {"appVersion": "1.4", "appBuildVersion": "212", "osVersion": "iPhone OS 26.1 (23B85)", "deviceType": "iPad16,3", "hangDuration": "2.4 sec"}
      }]
    }
    """

    static var reports: [CrashReport] {
        CrashScrub.reports(fromPayload: Data(payload.utf8), ownImages: ["Backroom"])
    }

    @Test func aCrashKeepsOnlyWhatFindsTheBug() throws {
        let crash = try #require(Self.reports.first)
        #expect(Self.reports.count == 2, "one crash and one hang")
        #expect(crash.kind == "crash")
        #expect(crash.appVersion == "1.4" && crash.appBuild == "212")
        #expect(crash.osVersion == "iPhone OS 26.1 (23B85)")
        #expect(crash.device == "iPhone17", "only the model family is kept, got \(crash.device)")
        #expect(crash.arch == "arm64e")
        #expect(crash.exceptionType == 1 && crash.exceptionCode == 0 && crash.signal == 11)
        #expect(crash.exceptionName == "NSRangeException")
        #expect(crash.frames == [
            CrashFrame(image: "libswiftCore.dylib", offset: nil),
            CrashFrame(image: "Backroom", offset: 81234),
            CrashFrame(image: "unknown", offset: nil),
            CrashFrame(image: "UIKitCore", offset: nil),
        ], "the crashed thread's frames in order: Backroom's own with offsets, system images by name only, a path never; got \(crash.frames)")
    }

    @Test func nothingPersonalLeavesThePhone() throws {
        let crash = try #require(Self.reports.first)
        let sent = String(decoding: try #require(CrashScrub.encoded(crash)), as: UTF8.self)
        for personal in ["maya", "Maya", "example.com", "1B4E28BA", "0F1E2D3C", "AAAAAAAA", "/var/", "Documents", "Song.mp3",
                         "192.168", "eyJhbGci", "Saturn", "SZA", "4155550123", "US", "backroom.backroom", "playlist",
                         "objectAtIndex", "region", "OtherThread", "address", "timeStamp", "2026-12", "token=abc"] {
            #expect(!sent.contains(personal), "\(personal) must not be sent: \(sent)")
        }
        let termination = try #require(crash.termination)
        #expect(termination.hasPrefix("Namespace SIGNAL, Code 11 Segmentation fault: 11"), "the reason itself stays readable, got \(termination)")
        #expect(CrashScrub.serverTakes(termination), "the server's own text check passes what the phone sends")
    }

    @Test func textGetsPlaceholders() {
        #expect(CrashScrub.text("open /private/var/mobile/Maya's Song.mp3 by SZA") == "open <path>", "everything after a path goes: a name with spaces cannot be told apart from what follows")
        #expect(CrashScrub.text("id 1B4E28BA-2FA1-11D2-883F-0016D3CCA427 x") == "id <uuid> x")
        #expect(CrashScrub.text("mail a.b+c@mail.example.org now") == "mail <email> now")
        #expect(CrashScrub.text("GET https://x.test/a?b=c done") == "GET <url> done")
        #expect(CrashScrub.text("from 10.0.0.255 and fe80::1:2") == "from <ip> and <ip>")
        #expect(CrashScrub.text("Code 0x8badf00d at 0x0000000104a8c000") == "Code 0x8badf00d at <address>")
        #expect(CrashScrub.text("played \"Song\" and 'Other'") == "played <text> and <text>")
        #expect(CrashScrub.text("key sk9Ab3xY7qLm2Np4 end") == "key <token> end")
        #expect(CrashScrub.text("call 5551234567") == "call <n>")
        #expect(CrashScrub.text("Namespace RUNNINGBOARD, Code 0xdead10cc") == "Namespace RUNNINGBOARD, Code 0xdead10cc")
    }

    @Test func aHangKeepsItsLengthInMilliseconds() throws {
        let hang = try #require(Self.reports.last)
        #expect(hang.kind == "hang" && hang.hangMs == 2400, "got \(hang)")
        #expect(hang.device == "iPad16")
        #expect(CrashScrub.milliseconds("750 ms") == 750)
        #expect(CrashScrub.milliseconds("1,500 ms") == 1500)
        #expect(CrashScrub.milliseconds("2 min") == 120_000)
        #expect(CrashScrub.milliseconds("99 min") == 3_600_000)
    }

    @Test func oddFieldsFallBackToNothingPersonal() {
        #expect(CrashScrub.device("Maya's iPhone") == "Unknown")
        #expect(CrashScrub.device("iPhone17,2") == "iPhone17")
        #expect(CrashScrub.device(nil) == "Unknown")
        #expect(CrashScrub.version("1.4 for Maya") == "unknown")
        #expect(CrashScrub.imageName("../Maya/lib.dylib") == "unknown")
        #expect(CrashScrub.reports(fromPayload: Data("nope".utf8), ownImages: []).isEmpty)
    }

    @Test func aReportFitsTheServersSize() throws {
        let deep = (0..<200).reduce("{\"binaryName\": \"Backroom\", \"offsetIntoBinaryTextSegment\": 1}") { inner, _ in
            "{\"binaryName\": \"Backroom\", \"offsetIntoBinaryTextSegment\": 1, \"subFrames\": [\(inner)]}"
        }
        let json = "{\"crashDiagnostics\": [{\"callStackTree\": {\"callStacks\": [{\"callStackRootFrames\": [\(deep)]}]}, \"diagnosticMetaData\": {}}]}"
        let report = try #require(CrashScrub.reports(fromPayload: Data(json.utf8), ownImages: ["Backroom"]).first)
        #expect(report.frames.count == CrashScrub.maxFrames, "at most 64 frames, got \(report.frames.count)")
        #expect((CrashScrub.encoded(report)?.count ?? .max) <= CrashScrub.maxBytes)
        #expect(report.appVersion == "unknown" && report.device == "Unknown")
    }

    @Test func theOutboxIsSmallAndGivesUp() throws {
        let now = Date(timeIntervalSince1970: 1_000_000)
        let crash = try #require(Self.reports.first)
        var pending = CrashOutbox.adding([crash, crash], to: [], now: now)
        #expect(pending.count == 1, "the same report is queued once")
        var others: [CrashReport] = []
        for build in 0..<30 {
            var copy = crash
            copy.appBuild = "\(build)"
            others.append(copy)
        }
        pending = CrashOutbox.adding(others, to: pending, now: now)
        #expect(pending.count == CrashOutbox.kept && pending.last?.report.appBuild == "29", "only the newest 20 are kept")
        let old = CrashLetter(made: now.addingTimeInterval(-CrashOutbox.maxAge), tries: 0, report: crash)
        #expect(CrashOutbox.adding([], to: [old], now: now).isEmpty, "a report older than 30 days is dropped")

        let letter = CrashLetter(made: now, tries: 0, report: crash)
        #expect(CrashOutbox.after(letter, status: 200) == nil, "sent")
        #expect(CrashOutbox.after(letter, status: 400) == nil, "refused by the server: never sent again")
        #expect(CrashOutbox.after(letter, status: nil)?.tries == 1, "offline: kept for later")
        #expect(CrashOutbox.after(letter, status: 503)?.tries == 1)
        #expect(CrashOutbox.after(letter, status: 429)?.tries == 1)
        let tired = CrashLetter(made: now, tries: CrashOutbox.maxTries - 1, report: crash)
        #expect(CrashOutbox.after(tired, status: nil) == nil, "given up after \(CrashOutbox.maxTries) tries")
    }
}
