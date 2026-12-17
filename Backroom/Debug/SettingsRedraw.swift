#if DEBUG
import Foundation

@MainActor
enum SettingsRedraw {
    private static var storm = RedrawStorm()

    static func note(_ values: [String: String]) {
        guard let report = storm.pass(at: CFAbsoluteTimeGetCurrent(), values: values) else { return }
        let changed = report.changed.isEmpty ? "nothing it watches" : report.changed.joined(separator: " ")
        TouchLog.log("settings redraw storm \(report.passes) passes in \(Int(report.seconds * 1000)) ms, changed: \(changed)")
    }
}
#endif
