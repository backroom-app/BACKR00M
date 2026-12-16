import SwiftUI
import UniformTypeIdentifiers

@MainActor
enum FilePicker {
    private static var current: Delegate?

    static func present(types: [UTType], multiple: Bool, onPick: @escaping @MainActor ([URL]) -> Void) {
        guard let top = TopController.shown else { return }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.allowsMultipleSelection = multiple
        let delegate = Delegate(onPick: onPick, hold: BarCover.hold())
        picker.delegate = delegate
        current = delegate
        top.present(picker, animated: true)
    }

    @MainActor
    final class Delegate: NSObject, UIDocumentPickerDelegate {
        private let onPick: @MainActor ([URL]) -> Void
        private let hold: BarCover.Hold

        init(onPick: @escaping @MainActor ([URL]) -> Void, hold: BarCover.Hold) {
            self.onPick = onPick
            self.hold = hold
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            hold.release()
            FilePicker.current = nil
            onPick(urls)
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            hold.release()
            FilePicker.current = nil
        }
    }
}
