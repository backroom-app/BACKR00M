#if DEBUG
import ObjectiveC
import SwiftUI
import UIKit

extension ScreenFacts {
    @MainActor
    static func current() -> ScreenFacts {
        let router = AppRouter.shared
        let root = UIApplication.shared.appKeyWindow?.rootViewController
        var chain: [UIViewController] = []
        var controller = root
        while let current = controller {
            chain.append(current)
            controller = current.presentedViewController
        }
        let top = chain.last.map(frontmost(in:))
        let title = top?.navigationItem.title ?? ""
        return ScreenFacts(
            tab: "\(router.tab)",
            nowPlayingOpen: router.isPopupOpen,
            shown: chain.map(name(of:)),
            pages: stacks(in: root).compactMap { stack in
                stack.topViewController.map { "\(stack.viewControllers.count) deep, top \(name(of: $0))" }
            },
            top: top.map(className(of:)) ?? "none",
            title: title.isEmpty ? nil : title,
            sheetOpen: chain.count > 1)
    }

    @MainActor
    private static func frontmost(in controller: UIViewController) -> UIViewController {
        if let stack = controller as? UINavigationController, let top = stack.topViewController { return top }
        return stacks(in: controller).last?.topViewController ?? controller
    }

    @MainActor
    private static func stacks(in controller: UIViewController?) -> [UINavigationController] {
        guard let controller, controller.viewIfLoaded?.window != nil else { return [] }
        var found: [UINavigationController] = []
        if let stack = controller as? UINavigationController, stack.topViewController != nil { found.append(stack) }
        for child in controller.children { found += stacks(in: child) }
        found += stacks(in: controller.presentedViewController)
        return found
    }

    @MainActor
    private static func name(of controller: UIViewController) -> String {
        let top = (controller as? UINavigationController)?.topViewController ?? controller
        if let title = top.navigationItem.title, !title.isEmpty { return title }
        return className(of: top)
    }

    @MainActor
    private static func className(of controller: UIViewController) -> String {
        String(String(describing: type(of: controller)).prefix { $0 != "<" })
    }
}

@MainActor
enum ScreenPictures {
    nonisolated static let folder = DatabaseStore.folder.appendingPathComponent(ScreenPictureBook.folderName, isDirectory: true)
    nonisolated private static let index = folder.appendingPathComponent(ScreenPictureBook.indexName)
    nonisolated private static let quality: CGFloat = 0.6
    nonisolated private static let disk = Locked<Int?>(nil)
    private static let scale: CGFloat = 2
    private static let smallWidth = 96
    private static let smallHeight = 208
    private static var started = false
    private static var waiting = false
    private static var lastSmall: [UInt8] = []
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
        guard event.type == .touches, let touches = event.allTouches, !touches.isEmpty else { return }
        guard touches.allSatisfy({ $0.phase == .ended || $0.phase == .cancelled }) else { return }
        lastTouch = touches.first?.location(in: nil)
        takeSoon()
    }

    static func screenChanged() {
        takeSoon()
    }

    private static func takeSoon() {
        guard !waiting, isOn else { return }
        waiting = true
        Task { @MainActor in
            waiting = false
            take()
        }
    }

    private static func take() {
        guard let image = DebugSnapshot.image(scale: scale) else { return }
        let small = smallCopy(of: image)
        guard !ScreenPictureBook.same(lastSmall, small) else { return }
        lastSmall = small
        let facts = ScreenFacts.current()
        let touch = lastTouch
        let now = Date()
        Task {
            await Work.background(.utility) { save(image, facts: facts, touch: touch, at: now) }
        }
    }

    private static func smallCopy(of image: UIImage) -> [UInt8] {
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

    nonisolated private static func save(_ image: UIImage, facts: ScreenFacts, touch: CGPoint?, at date: Date) {
        guard let jpeg = image.jpegData(compressionQuality: quality) else { return }
        disk.withLock { count in
            let files = FileManager.default
            try? files.createDirectory(at: folder, withIntermediateDirectories: true)
            let name = ScreenPictureBook.fileName(date, facts: facts)
            guard (try? jpeg.write(to: folder.appendingPathComponent(name), options: .atomic)) != nil else { return }
            append(ScreenPictureBook.indexLine(file: name, at: date, facts: facts, touch: touch))
            let names = (try? files.contentsOfDirectory(atPath: folder.path)) ?? []
            let stale = ScreenPictureBook.stale(names, keep: ScreenPictureBook.kept)
            for old in stale {
                try? files.removeItem(at: folder.appendingPathComponent(old))
            }
            if !stale.isEmpty, let text = try? String(contentsOf: index, encoding: .utf8) {
                try? Data(ScreenPictureBook.trimmedIndex(text, keep: ScreenPictureBook.kept).utf8).write(to: index, options: .atomic)
            }
            count = names.filter { $0.hasSuffix(".jpg") }.count - stale.count
        }
    }

    nonisolated private static func append(_ line: String) {
        if !FileManager.default.fileExists(atPath: index.path) {
            FileManager.default.createFile(atPath: index.path, contents: nil)
        }
        guard let handle = try? FileHandle(forWritingTo: index) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(line.utf8))
    }

    nonisolated static func savedCount() -> Int {
        disk.withLock { count in
            if let count { return count }
            let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
            let found = names.filter { $0.hasSuffix(".jpg") }.count
            count = found
            return found
        }
    }

    nonisolated static func zipped() -> URL? {
        disk.withLock { _ in
            guard FileManager.default.fileExists(atPath: folder.path) else { return nil }
            let out = FileManager.default.temporaryDirectory
                .appendingPathComponent("Backroom screens \(ScreenPictureBook.stamp(Date())).zip")
            var made: URL?
            var failure: NSError?
            NSFileCoordinator().coordinate(readingItemAt: folder, options: .forUploading, error: &failure) { zip in
                try? FileManager.default.removeItem(at: out)
                if (try? FileManager.default.copyItem(at: zip, to: out)) != nil { made = out }
            }
            return made
        }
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
            count = await Work.background(.utility) { ScreenPictures.savedCount() }
        }
    }

    private func share() {
        zipping = true
        Task {
            let zip = await Work.background(.utility) { ScreenPictures.zipped() }
            zipping = false
            if let zip { ShareKit.present([zip]) }
        }
    }
}
#endif
