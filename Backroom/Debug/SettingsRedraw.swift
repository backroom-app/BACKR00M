#if DEBUG
import Foundation

@MainActor
enum SettingsRedraw {
    private static var storm = RedrawStorm()

    static func note(_ values: [String: String]) {
        guard let report = storm.pass(at: CFAbsoluteTimeGetCurrent(), values: values) else { return }
        let changed = report.changed.isEmpty ? "nothing it watches" : report.changed.joined(separator: " ")
        TouchLog.log("settings redraw storm \(report.passes) passes in \(Int(report.seconds * 1000)) ms, changed: \(changed)")
        // A storm is one main-thread turn in which SwiftUI keeps making a new
        // BackendSettingsView while its parent's body does not run. The frames
        // above `body` name what keeps making it. Logged once per storm.
        if report.passes == RedrawStorm.limit {
            TouchLog.log("settings redraw storm caller:\n" + Thread.callStackSymbols.joined(separator: "\n"))
        }
    }
}
#endif
