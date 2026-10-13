import SwiftUI
import UIKit
// `CIFilter.linearGradient()` lives in the builtins overlay.
import CoreImage.CIFilterBuiltins

// PartyKit utilities — a direct, dependency-free reimplementation of the
// functions and helpers in PartyUI (github.com/jailbreakdotparty/PartyUI,
// MIT). Names and signatures are kept identical to theirs so this reads like
// their docs.
//
// No package was added on purpose: everything here is plain Swift against
// UIKit/SwiftUI in this target.

// MARK: - Hapticinator

/// `Haptic.shared.play(.medium, intensity: 0.8)` / `.notify(.success)`
@MainActor
final class Haptic {
    static let shared = Haptic()

    func play(_ feedbackStyle: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat = 1.0) {
        UIImpactFeedbackGenerator(style: feedbackStyle).impactOccurred(intensity: intensity)
    }

    func notify(_ feedbackType: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(feedbackType)
    }
}

// MARK: - Alertinator

/// UIKit-presented alerts, so they look the same no matter which SwiftUI
/// presentation is on screen (a SwiftUI `.alert` inside a sheet-in-sheet is
/// not always the same alert). `Alertinator.shared.alert(…)`.
@MainActor
final class Alertinator {
    static let shared = Alertinator()

    private var alertController: UIAlertController?

    func alert(title: String, body: String, showCancel: Bool = true) {
        alertController = UIAlertController(title: title, message: body, preferredStyle: .alert)
        if showCancel {
            alertController?.addAction(.init(title: "OK", style: .cancel))
        }
        alertController?.view.tintColor = .tintColor
        if let alertController { present(alertController) }
    }

    func alert(title: String,
               body: String,
               showCancel: Bool = true,
               actionLabel: String = "OK",
               action: @escaping () -> Void) {
        alertController = UIAlertController(title: title, message: body, preferredStyle: .alert)
        alertController?.addAction(.init(title: actionLabel, style: .default) { _ in action() })
        if showCancel {
            alertController?.addAction(.init(title: "Cancel", style: .cancel))
        }
        alertController?.view.tintColor = .tintColor
        if let alertController { present(alertController) }
    }

    func prompt(title: String,
                placeholder: String = "",
                text: String = "",
                showCancel: Bool = true,
                completion: @escaping (String?) async -> Void) {
        alertController = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alertController?.addTextField { field in
            if !placeholder.isEmpty { field.placeholder = placeholder }
            if !text.isEmpty { field.text = text }
        }
        if showCancel {
            alertController?.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                Task { await completion(nil) }
            })
        }
        alertController?.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            let field = self?.alertController?.textFields?.first
            Task { await completion(field?.text) }
        })
        alertController?.view.tintColor = .tintColor
        if let alertController { present(alertController) }
    }

    private func present(_ alert: UIAlertController) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              var topController = window.rootViewController else { return }

        while let presented = topController.presentedViewController {
            topController = presented
        }
        topController.present(alert, animated: true)
    }
}

// MARK: - Exitinator

/// Suspends the app like a real "close", then exits cleanly — no crash report
/// and no "reopen" dialog, because the app didn't crash.
@MainActor
func exitinator() {
    UIControl().sendAction(#selector(URLSessionTask.suspend), to: UIApplication.shared, for: nil)
    Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in
        exit(0)
    }
}

// MARK: - Shareinator

/// Share sheet for a file (or any) URL.
@MainActor
func presentShareSheet(with url: URL) {
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let window = windowScene.windows.first,
          var topController = window.rootViewController else { return }

    while let presented = topController.presentedViewController {
        topController = presented
    }
    topController.present(UIActivityViewController(activityItems: [url], applicationActivities: nil),
                          animated: true)
}

// MARK: - VariableBlur
//
// Copyright (c) 2012-2023 Nikita Starshinov, Scott Chacon, and others — MIT.
// https://github.com/nikstar/VariableBlur (via PartyUI)
//
// A blur whose radius ramps from clear to `maxBlurRadius` across the view.
// Works by swapping the `CABackdropLayer`'s filters for the private
// `CAFilter` "variableBlur" with a gradient mask. That is a private API, so
// it is fine for a sideloaded build and NOT fine for the App Store.

enum VariableBlurDirection {
    case blurredTopClearBottom
    case blurredBottomClearTop
}

struct VariableBlurView: UIViewRepresentable {
    var maxBlurRadius: CGFloat = 20
    var direction: VariableBlurDirection = .blurredTopClearBottom
    /// Small negative values (e.g. -0.1) start the blur further in.
    var startOffset: CGFloat = 0

    func makeUIView(context: Context) -> VariableBlurUIView {
        VariableBlurUIView(maxBlurRadius: maxBlurRadius, direction: direction, startOffset: startOffset)
    }

    func updateUIView(_ uiView: VariableBlurUIView, context: Context) {}
}

final class VariableBlurUIView: UIVisualEffectView {
    init(maxBlurRadius: CGFloat = 20,
         direction: VariableBlurDirection = .blurredTopClearBottom,
         startOffset: CGFloat = 0) {
        super.init(effect: UIBlurEffect(style: .regular))

        let clsName = String("retliFAC".reversed())
        guard let Cls = NSClassFromString(clsName) as? NSObject.Type else {
            print("[VariableBlur] Error: Can't find filter class")
            return
        }
        let selName = String(":epyThtiWretlif".reversed())
        guard let variableBlur = Cls.self.perform(NSSelectorFromString(selName), with: "variableBlur")
            .takeUnretainedValue() as? NSObject else {
            print("[VariableBlur] Error: Can't create variableBlur filter")
            return
        }

        // Blur radius per pixel follows the mask's alpha: 1 = max radius,
        // 0 = untouched.
        let gradientImage = Self.makeGradientImage(startOffset: startOffset, direction: direction)

        variableBlur.setValue(maxBlurRadius, forKey: "inputRadius")
        variableBlur.setValue(gradientImage, forKey: "inputMaskImage")
        variableBlur.setValue(true, forKey: "inputNormalizeEdges")

        // UIVisualEffectView is used purely for its real-time CABackdropLayer.
        let backdropLayer = subviews.first?.layer
        backdropLayer?.filters = [variableBlur]

        // Drop the dimming/tint views so there is no hard edge.
        for subview in subviews.dropFirst() {
            subview.alpha = 0
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        // Fixes visible pixelization at the clear edge.
        guard let window, let backdropLayer = subviews.first?.layer else { return }
        backdropLayer.setValue(window.traitCollection.displayScale, forKey: "scale")
    }

    private static func makeGradientImage(width: CGFloat = 100,
                                          height: CGFloat = 100,
                                          startOffset: CGFloat,
                                          direction: VariableBlurDirection) -> CGImage? {
        let gradient = CIFilter.linearGradient()
        gradient.color0 = CIColor.black
        gradient.color1 = CIColor.clear
        gradient.point0 = CGPoint(x: 0, y: height)
        gradient.point1 = CGPoint(x: 0, y: startOffset * height)
        if case .blurredBottomClearTop = direction {
            gradient.point0.y = 0
            gradient.point1.y = height - gradient.point1.y
        }
        guard let output = gradient.outputImage else { return nil }
        return CIContext().createCGImage(output, from: CGRect(x: 0, y: 0, width: width, height: height))
    }
}
