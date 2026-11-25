import SwiftUI
import UIKit
import Combine
import os

extension MCUI.NPVM {
    // 0x1ce2446dc, 0x1e8a93a10, 0x1ce0bfbe0
    @MainActor final class NowPlayingHostedContentSession {
        // 0x1e63785c8, 0x1e63659c8, 0x1ce0bd288
        static var global_1e63785c8: [String: NowPlayingHostedContentSession] = [:] {
            didSet { fn_1ce0bd29c(oldValue) }   // 0x1ce0c0400, 0x1ce0be9c8
        }

        unowned let viewModel: NowPlayingViewModel   // 0x1ce0c0010
        var subscriptions: Set<AnyCancellable>   // 0x1ce0bffdc
        nonisolated(unsafe) weak var viewController: (any NowPlayingHostedViewController)?   // 0x1ce0bffe0, 0x1ce0bffec
        // 0x1ce0bd77c, 0x1ce0bd6b0
        var deviceMetrics: DeviceMetrics? {
            didSet {
                if let deviceMetrics, let viewController {   // 0x1ce0bd6f8, 0x1ce0bd700, 0x1ce0bd70c, 0x1ce0bd710
                    viewController.didUpdateDeviceMetrics(deviceMetrics)   // 0x1ce0bd74c, 0x1ce0bd760
                }
            }
        }

        // 0x1ce0bfedc
        init(viewModel: NowPlayingViewModel) {
            self.subscriptions = []   // 0x1ce0bffdc
            self.viewController = nil   // 0x1ce0bffe0, 0x1ce0bffec
            self.deviceMetrics = nil   // 0x1ce0bfff4, 0x1ce0bfffc, 0x1ce0c000c
            self.viewModel = viewModel   // 0x1ce0c0010
            deviceMetrics = viewModel.windowProperties.deviceMetrics   // 0x1ce0c0014, 0x1ce0c008c, 0x1ce0c00d8
            viewModel.windowProperties.deviceMetricsPublisher   // 0x1ce0c00fc
                .receive(on: DispatchQueue.main)   // 0x1ce0c0118, 0x1ce0c01fc
                .sink { [weak self] metrics in Self.fn_1ce0bd5a4(metrics, self) }   // 0x1ce0c0240, 0x1ce0c029c, 0x1ce0c0744
                .store(in: &subscriptions)   // 0x1ce0c02dc
        }

        // 0x1ce0bd5a4
        static func fn_1ce0bd5a4(_ metrics: DeviceMetrics?, _ session: NowPlayingHostedContentSession?) {
            guard let session else { return }   // 0x1ce0bd5e0, 0x1ce0bd5e4
            session.deviceMetrics = metrics   // 0x1ce0bd600, 0x1ce0bd614
        }

        // 0x1ce0be3d8, 0x1ce0be66c
        deinit {
            let viewController = MCUI.UncheckedWeak<UIViewController>(value: self.viewController)   // 0x1ce0be4b4, 0x1ce0be4bc, 0x1ce0be4d4
            Task { @MainActor in _ = viewController }   // 0x1ce0be610, 0x1ce0bf5c8, 0x1cdfe5d14, 0x1cdfe5da8
        }

        // 0x1ce0bd7d0, 0x1ce0bd888, 0x1ce0be2dc, 0x1ce0be3b0
        var controlsHidden: Bool {
            get {
                viewModel.transportControls.isHidden   // 0x1ce0bd7f4, 0x1ce0bd860, 0x1ce0bd868
            }
            set {
                MCUI.nowPlayingLogger.log(level: .default, "HostedContentSession client requested setting controls hidden to \(newValue). Current value: \(self.controlsHidden)")   // 0x1ce0bda40, 0x1ce0bdb4c, 0x1ce0bdb80
                DispatchQueue.main.async {   // 0x1ce0bdbe0, 0x1ce0bdc78, 0x1ce0bdd40
                    Self.fn_1ce0bddd0(newValue, self)   // 0x1ce0bf5bc
                }
            }
        }

        // 0x1ce0bddd0
        static func fn_1ce0bddd0(_ hidden: Bool, _ session: NowPlayingHostedContentSession) {
            if hidden == session.viewModel.transportControls.isHidden { return }   // 0x1ce0bde84, 0x1ce0bdefc, 0x1ce0bdf04
            let isViewTransitioning = session.viewModel.windowProperties.isViewTransitioning   // 0x1ce0bdf18, 0x1ce0bdf84, 0x1ce0bdf8c
            MCUI.nowPlayingLogger.log(level: .default, "HostedContentSession client set controls hidden to \(hidden). animated: \(!isViewTransitioning)")   // 0x1ce0bdfb0, 0x1ce0be024, 0x1ce0be04c
            if !isViewTransitioning {   // 0x1ce0be07c, 0x1ce0be0dc
                MCUI.fn_1ce1b35e4(Animation.default, 1) {   // 0x1ce0be08c, 0x1ce0be0b4
                    fn_1ce0be1c4(session, hidden)   // 0x1ce0c07ac
                }
            } else {
                session.viewModel.transportControls.isHidden = hidden   // 0x1ce0be0ec, 0x1ce0be164, 0x1ce0be174, 0x1ce0be17c
            }
        }

        // 0x1ce0be1c4
        static func fn_1ce0be1c4(_ session: NowPlayingHostedContentSession, _ hidden: Bool) {
            session.viewModel.transportControls.isHidden = hidden   // 0x1ce0be1f4, 0x1ce0be29c, 0x1ce0be2b0, 0x1ce0be2b8
        }

        // 0x1ce0bd29c
        static func fn_1ce0bd29c(_ oldValue: [String: NowPlayingHostedContentSession]) {
            if global_1e63785c8.keys == oldValue.keys { return }   // 0x1ce0bd360, 0x1ce0bf494, 0x1ce0bd370
            MCUI.nowPlayingLogger.log(level: .default, "NowPlayingHostedContentSession active sessions changed to \(global_1e63785c8.keys.sorted().description, privacy: .public)")   // 0x1ce0bd390, 0x1ce0bd418, 0x1ce0bcf74, 0x1ce0bd470, 0x1ce0bfeac, 0x1ce0bd488, 0x1ce0bd4d8
        }
    }
}
