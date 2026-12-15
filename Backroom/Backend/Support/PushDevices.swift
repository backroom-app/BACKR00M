import Foundation
import UIKit
import UserNotifications

@MainActor
enum PushDevices {
    private(set) static var token: String?

    static var sandbox: Bool {
        #if DEBUG
        let debug = true
        #else
        let debug = false
        #endif
        return PushRules.sandbox(debug: debug, receiptName: Bundle.main.appStoreReceiptURL?.lastPathComponent)
    }

    static func start() {
        guard CreateService.shared.isSignedIn else { return }
        UIApplication.shared.registerForRemoteNotifications()
    }

    static func registered(_ deviceToken: Data) {
        let hex = PushRules.hex(Array(deviceToken))
        token = hex
        guard CreateService.shared.isSignedIn else { return }
        Task {
            do {
                _ = try await CreateService.shared.rpc("register_push_device", body: ["p_token": hex, "p_sandbox": sandbox])
            } catch {
                TouchLog.log("push register failed \(SafeLog.error(error))")
            }
        }
    }

    static func failed(_ error: Error) {
        TouchLog.log("push token failed \(SafeLog.error(error))")
    }
}
