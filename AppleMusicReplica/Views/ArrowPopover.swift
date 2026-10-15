import SwiftUI
import UIKit

/// A true arrow-anchored popover that STAYS a popover on iPhone (SwiftUI's
/// `.popover` goes fullscreen in compact width, which is not what the owner
/// wants for Track Info). Attach with `.background()` to the anchor view —
/// the arrow points at it.
///
/// Drag the grabber up (or wire any control to `onExpand`) to go fullscreen:
/// the owner dismisses this and presents a fullscreen cover. Item-driven
/// presentation in the owner guarantees it can never open empty.
struct ArrowPopover<Content: View>: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    var onExpand: (() -> Void)? = nil
    @ViewBuilder var content: () -> Content

    func makeUIViewController(context: Context) -> Host {
        Host()
    }

    func updateUIViewController(_ host: Host, context: Context) {
        context.coordinator.owner = self
        if isPresented, host.presented == nil {
            DispatchQueue.main.async { host.presentIfNeeded(coordinator: context.coordinator) }
        } else if !isPresented, host.presented != nil {
            host.presented?.dismiss(animated: true)
            host.presented = nil
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Host: UIViewController {
        var presented: UIViewController?

        func presentIfNeeded(coordinator: Coordinator) {
            guard presented == nil, let owner = coordinator.owner else { return }
            guard let anchor = view.superview else { return }
            let vc = UIHostingController(rootView: owner.content())
            // The hosting view defaults to an opaque system background —
            // a second solid layer under the popover's own Liquid Glass
            // (the "glass on glass" in Track Info). Clear leaves exactly
            // one glass: the popover chrome.
            vc.view.backgroundColor = .clear
            vc.modalPresentationStyle = .popover
            vc.preferredContentSize = CGSize(width: 340, height: 500)
            // Clear: the popover chrome's own Liquid Glass is the
            // background. Any solid fill here would double up behind it.
            if let pop = vc.popoverPresentationController {
                pop.sourceView = anchor
                pop.sourceRect = anchor.bounds
                pop.permittedArrowDirections = [.up, .down]
                pop.delegate = coordinator
            }
            presented = vc
            present(vc, animated: true)
        }
    }

    final class Coordinator: NSObject, UIPopoverPresentationControllerDelegate {
        var owner: ArrowPopover?

        func adaptivePresentationStyle(
            for controller: UIPresentationController
        ) -> UIModalPresentationStyle {
            .none
        }

        func popoverPresentationControllerDidDismissPopover(
            _ controller: UIPopoverPresentationController
        ) {
            owner?.isPresented = false
        }
    }
}
