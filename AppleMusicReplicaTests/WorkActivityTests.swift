import XCTest
@testable import Backroom

@MainActor
final class WorkActivityTests: XCTestCase {
    func testBackgroundJobShowsRunningThenFinishedWithADuration() async {
        let started = Locked(false)
        let release = Locked(false)
        let label = "Test hold \(UUID().uuidString)"
        let job = Task {
            await Work.background(label: label) { () async -> Int in
                started.set(true)
                while !release.current { try? await Task.sleep(for: .milliseconds(5)) }
                return 1
            }
        }
        while !started.current { try? await Task.sleep(for: .milliseconds(5)) }
        WorkActivity.shared.refresh()
        let running = WorkActivity.shared.running.first { $0.label == label }
        XCTAssertEqual(running?.kind, .background)
        XCTAssertNil(running?.finished)
        XCTAssertFalse(WorkActivity.shared.finished.contains { $0.label == label })

        try? await Task.sleep(for: .milliseconds(30))
        release.set(true)
        _ = await job.value
        WorkActivity.shared.refresh()
        XCTAssertFalse(WorkActivity.shared.running.contains { $0.label == label })
        let done = WorkActivity.shared.finished.first { $0.label == label }
        XCTAssertNotNil(done?.finished)
        XCTAssertGreaterThanOrEqual(done?.milliseconds ?? -1, 20)
    }

    func testDiskWriteShowsItsLabel() {
        let label = "Saving Test \(UUID().uuidString).json"
        Work.io.write(label: label) {}
        Work.io.flushBlocking()
        WorkActivity.shared.refresh()
        let done = WorkActivity.shared.finished.first { $0.label == label }
        XCTAssertEqual(done?.kind, .disk)
        XCTAssertNotNil(done?.milliseconds)
    }

    func testUnnamedJobIsNamedAfterItsFileAndFunction() {
        Work.io.write {}
        Work.io.flushBlocking()
        WorkActivity.shared.refresh()
        XCTAssertTrue(WorkActivity.shared.finished.contains {
            $0.label == "WorkActivityTests: testUnnamedJobIsNamedAfterItsFileAndFunction"
        })
    }

    func testFinishedListIsCappedNewestFirst() {
        for n in 0..<(WorkActivity.limit + 20) {
            Work.io.write(label: "Capped \(n)") {}
        }
        Work.io.flushBlocking()
        WorkActivity.shared.refresh()
        XCTAssertEqual(WorkActivity.shared.finished.count, WorkActivity.limit)
        let capped = WorkActivity.shared.finished.filter { $0.label.hasPrefix("Capped ") }.map(\.label)
        XCTAssertEqual(capped.first, "Capped \(WorkActivity.limit + 19)")
    }

    func testPlainLabelsForSavesAndCaches() {
        XCTAssertEqual(WorkLabel.plain(file: "Backroom/SavedFile.swift", function: "startWrite()"), "Saving a file")
        XCTAssertEqual(WorkLabel.plain(file: "Backroom/Store.swift", function: "invalidate(_:)"), "Clearing a cache")
        XCTAssertEqual(WorkLabel.plain(file: "Backroom/MediaLibrary.swift", function: "refresh(forceScan:)"),
                       "MediaLibrary: refresh")
    }
}
