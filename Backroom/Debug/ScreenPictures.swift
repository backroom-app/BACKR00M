#if DEBUG
import ObjectiveC
import SwiftUI
import UIKit

@MainActor
enum ScreenPictures {
    nonisolated static let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent(ScreenPictureBook.folderName, isDirectory: true)
    nonisolated private static let quality: CGFloat = 0.6
    nonisolated private static let smallWidth = 96
    nonisolated private static let smallHeight = 208
    nonisolated(unsafe) private static var lastSmall: [UInt8] = []
    private static let scale: CGFloat = 2
    private static var started = false
    private static var booking = ScreenPictureBook.Booking()
    private static var lastTouch: CGPoint?

    static var isOn: Bool {
        get { FileDefaults.shared.object(forKey: ScreenPictureBook.settingKey) as? Bool ?? true }
        set { FileDefaults.shared.set(newValue, forKey: ScreenPictureBook.settingKey) }
    }

    static func start() {
        guard !started else { return }
        started = true
        exchange(UIWindow.self, #selector(UIWindow.sendEvent(_:)), #selector(UIWindow.screenPicturesSendEvent(_:)))
        exchange(UIViewController.self, #selector(UIViewController.viewDidAppear(_:)),
                 #selector(UIViewController.screenPicturesViewDidAppear(_:)))
    }

    static func saw(_ event: UIEvent) {
        guard event.type == .touches, let touches = event.allTouches else { return }
        let fingers = touches.map { $0.phase == .ended || $0.phase == .cancelled ? ScreenPictureBook.Finger.lifted : .down }
        guard ScreenPictureBook.allLifted(fingers) else { return }
        lastTouch = touches.first?.location(in: nil)
        takeSoon()
    }

    static func screenChanged() {
        takeSoon()
    }

    private static func takeSoon() {
        guard booking.book(isOn: isOn) else { return }
        Task { @MainActor in
            booking.taken()
            take()
        }
    }

    private static func take() {
        guard let image = DebugSnapshot.image(scale: scale, afterScreenUpdates: false) else { return }
        let facts = ScreenFacts.current()
        let touch = lastTouch
        let now = Date()
        Work.io.write { saveIfChanged(image, facts: facts, touch: touch, at: now) }
    }

    nonisolated private static func saveIfChanged(_ image: UIImage, facts: ScreenFacts, touch: CGPoint?, at date: Date) {
        let small = smallCopy(of: image)
        guard !ScreenPictureBook.same(lastSmall, small) else { return }
        lastSmall = small
        guard let jpeg = image.jpegData(compressionQuality: quality) else { return }
        ScreenPictureBook.record(jpeg: jpeg, in: folder, at: date, facts: facts, touch: touch)
    }

    nonisolated private static func smallCopy(of image: UIImage) -> [UInt8] {
        guard let picture = image.cgImage else { return [] }
        let width = smallWidth
        let height = smallHeight
        var pixels = [UInt8](repeating: 0, count: width * height)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(picture, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? pixels : []
    }

    nonisolated static func zipped() -> URL? {
        guard FileManager.default.fileExists(atPath: folder.path) else { return nil }
        let out = FileManager.default.temporaryDirectory.appendingPathComponent(ScreenPictureBook.zipName)
        var made: URL?
        var failure: NSError?
        NSFileCoordinator().coordinate(readingItemAt: folder, options: .forUploading, error: &failure) { zip in
            try? FileManager.default.removeItem(at: out)
            if (try? FileManager.default.copyItem(at: zip, to: out)) != nil { made = out }
        }
        return made
    }

    private static func exchange(_ type: AnyClass, _ original: Selector, _ replacement: Selector) {
        guard let old = class_getInstanceMethod(type, original),
              let new = class_getInstanceMethod(type, replacement) else { return }
        method_exchangeImplementations(old, new)
    }
}

extension UIWindow {
    @objc func screenPicturesSendEvent(_ event: UIEvent) {
        screenPicturesSendEvent(event)
        ScreenPictures.saw(event)
    }
}

extension UIViewController {
    @objc func screenPicturesViewDidAppear(_ animated: Bool) {
        screenPicturesViewDidAppear(animated)
        ScreenPictures.screenChanged()
    }
}

struct ScreenPictureSections: View {
    @State private var keep = ScreenPictures.isOn
    @State private var count = 0
    @State private var zipping = false

    var body: some View {
        Section {
            SettingRow {
                Toggle("Keep Screen Pictures", isOn: $keep)
                Text("Saves a picture of the screen after each touch and each new page, with what was shown, so the screens can be looked at later. Keeps the newest \(ScreenPictureBook.kept).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            LabeledContent("Pictures saved", value: "\(count)")
        } header: {
            Text("Screen pictures")
        }
        ListActionSection {
            Button("Share Screen Pictures") { share() }
                .buttonStyle(.universal)
                .disabled(count == 0 || zipping)
        }
        .onChange(of: keep) { _, on in ScreenPictures.isOn = on }
        .task {
            count = await Work.io.read { ScreenPictureBook.count(in: ScreenPictures.folder) }
        }
    }

    private func share() {
        zipping = true
        Task {
            let zip = await Work.io.read { ScreenPictures.zipped() }
            zipping = false
            if let zip { ShareKit.present([zip]) }
        }
    }
}
#endif
