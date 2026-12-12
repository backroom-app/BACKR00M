import Foundation
import Observation

/// Whether the phone is in Low Power Mode, kept current while the app runs.
/// Low Power Mode lowers the CPU and GPU clocks, so effects that are cheap at
/// full speed (one live glass pass per picture) drop frames there (owner: the
/// app lags only with Low Power Mode on). Views read `isOn` to skip that work.
@MainActor @Observable
final class LowPowerMode {
    static let shared = LowPowerMode()
    private(set) var isOn = ProcessInfo.processInfo.isLowPowerModeEnabled
    @ObservationIgnored private var observer: NSObjectProtocol?

    private init() {
        observer = NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange,
                                                          object: nil, queue: .main) { _ in
            MainActor.assumeIsolated {
                let on = ProcessInfo.processInfo.isLowPowerModeEnabled
                if LowPowerMode.shared.isOn != on { LowPowerMode.shared.isOn = on }
            }
        }
    }
}
