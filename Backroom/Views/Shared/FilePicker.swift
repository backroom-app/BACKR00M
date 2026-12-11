import SwiftUI
import UniformTypeIdentifiers

@MainActor
enum FilePicker {
    private static var current: Delegate?

    static func present(types: [UTType], multiple: Bool, onPick: @escaping @MainActor ([URL]) -> Void) {
        guard let top = TopController.shown else { return }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.allowsMultipleSelection = multiple
        let delegate = Delegate(onPick: onPick)
        picker.delegate = delegate
        current = delegate
        top.present(picker, animated: true)
    }

    @MainActor
    final class Delegate: NSObject, UIDocumentPickerDelegate {
        private let onPick: @MainActor ([URL]) -> Void

        init(onPick: @escaping @MainActor ([URL]) -> Void) {
            self.onPick = onPick
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            FilePicker.current = nil
            onPick(urls)
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            FilePicker.current = nil
        }
    }
}
