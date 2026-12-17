import Foundation
import Testing
@testable import BackroomCore

struct RedrawStormTests {
    private func burst(_ storm: inout RedrawStorm, from start: TimeInterval, count: Int, every gap: TimeInterval, values: (Int) -> [String: String] = { _ in [:] }) -> [(Int, RedrawStorm.Report)] {
        var reports: [(Int, RedrawStorm.Report)] = []
        for index in 0..<count {
            if let report = storm.pass(at: start + Double(index) * gap, values: values(index)) {
                reports.append((index + 1, report))
            }
        }
        return reports
    }

    @Test func anOrdinaryOpenSaysNothing() {
        var storm = RedrawStorm()
        #expect(burst(&storm, from: 0, count: 31, every: 0.02).isEmpty)
    }

    @Test func passesSpreadOverTimeSayNothing() {
        var storm = RedrawStorm()
        #expect(burst(&storm, from: 0, count: 400, every: 0.05).isEmpty)
    }

    @Test func aStormIsToldOnceItPassesTheLimit() {
        var storm = RedrawStorm()
        let reports = burst(&storm, from: 0, count: RedrawStorm.limit, every: 0.018)
        #expect(reports.count == 1)
        #expect(reports.first?.0 == RedrawStorm.limit)
        #expect(reports.first?.1.passes == RedrawStorm.limit)
    }

    @Test func aLongStormIsToldAtEachDoubling() {
        var storm = RedrawStorm()
        let reports = burst(&storm, from: 0, count: 877, every: 0.018)
        let limit = RedrawStorm.limit
        #expect(reports.map(\.0) == [limit, limit * 2, limit * 4, limit * 8, limit * 16].filter { $0 <= 877 })
        let last = reports.last?.1
        #expect(last?.passes == reports.last?.0)
        #expect(abs((last?.seconds ?? 0) - Double((last?.passes ?? 1) - 1) * 0.018) < 0.001)
    }

    @Test func aNewStormAfterAQuietSpellStartsCountingAgain() {
        var storm = RedrawStorm()
        _ = burst(&storm, from: 0, count: RedrawStorm.limit * 3, every: 0.018)
        let again = burst(&storm, from: 10, count: RedrawStorm.limit, every: 0.018)
        #expect(again.map(\.0) == [RedrawStorm.limit])
        #expect(again.first?.1.passes == RedrawStorm.limit)
    }

    @Test func itNamesTheValuesThatChangedDuringTheStorm() {
        var storm = RedrawStorm()
        let reports = burst(&storm, from: 0, count: RedrawStorm.limit, every: 0.018) { index in
            ["query": "", "plan": index == 5 ? "active" : "free", "scrobbles": "\(index % 2)"]
        }
        #expect(reports.first?.1.changed == ["plan", "scrobbles"])
    }

    @Test func aStormWithNoChangedValueSaysSo() {
        var storm = RedrawStorm()
        let reports = burst(&storm, from: 0, count: RedrawStorm.limit, every: 0.018) { _ in ["query": "", "plan": "free"] }
        #expect(reports.first?.1.changed == [])
    }
}
