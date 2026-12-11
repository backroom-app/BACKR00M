#if DEBUG
import Foundation
import MetricKit
import SwiftUI
import UIKit

enum FreezeLog {
    static let limit: TimeInterval = 1
    static let file = DatabaseStore.folder.appendingPathComponent("amr-freezes.log")
    private static let keptReports = 10
    private static let maxBytes: UInt64 = 2 * 1024 * 1024
    private static let keptTailBytes: UInt64 = 1024 * 1024
    private static let writer = Locked<FileHandle?>(nil)
    private static let opened = Locked<Date?>(nil)
    @MainActor private static let reports = HangReports()

    struct Saved: Sendable {
        var freezes = 0
        var log: URL?
        var reports: [URL] = []

        var files: [URL] { (log.map { [$0] } ?? []) + reports }
    }

    static func frozen() {
        let started = Date().addingTimeInterval(-limit)
        let stack = HangStack.capture()
        NSLog("[AMR][hang-stack]\n%@", stack.joined(separator: "\n"))
        opened.set(started)
        append(FreezeEntry.opening(started, stack: stack, recent: TouchLog.recentLines()))
    }

    static func thawed(after milliseconds: Int) {
        let caught = opened.withLock { open -> Date? in
            let was = open
            open = nil
            return was
        }
        guard caught != nil || Double(milliseconds) >= limit * 1000 else { return }
        let started = caught ?? Date().addingTimeInterval(-Double(milliseconds) / 1000)
        if caught == nil {
            append(FreezeEntry.opening(started, stack: [], recent: TouchLog.recentLines()))
        }
        Task { @MainActor in
            append(FreezeEntry.closing(started, lasted: milliseconds, screen: screen()))
        }
    }

    @MainActor
    static func listenForHangReports() {
        MXMetricManager.shared.add(reports)
    }

    static func saveReports(_ payloads: [MXDiagnosticPayload]) {
        let folder = DatabaseStore.folder
        for (index, payload) in payloads.enumerated() where !(payload.hangDiagnostics ?? []).isEmpty {
            let name = FreezeEntry.reportName(payload.timeStampEnd, index: index)
            try? payload.jsonRepresentation().write(to: folder.appendingPathComponent(name), options: .atomic)
        }
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        for stale in FreezeEntry.staleReports(names, keep: keptReports) {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(stale))
        }
    }

    static func saved() -> Saved {
        var result = Saved()
        if let text = try? String(contentsOf: file, encoding: .utf8) {
            result.freezes = FreezeEntry.count(in: text)
            result.log = file
        }
        let names = (try? FileManager.default.contentsOfDirectory(atPath: DatabaseStore.folder.path)) ?? []
        result.reports = names
            .filter { $0.hasPrefix(FreezeEntry.reportPrefix) && $0.hasSuffix(".json") }
            .sorted()
            .map { DatabaseStore.folder.appendingPathComponent($0) }
        return result
    }

    @MainActor
    static func screen() -> String {
        let router = AppRouter.shared
        let root = UIApplication.shared.appKeyWindow?.rootViewController
        var shown: [String] = []
        var controller = root
        while let current = controller {
            shown.append(name(of: current))
            controller = current.presentedViewController
        }
        let stacks = visibleStacks(in: root)
        return "\(router.tab) tab; Now Playing \(router.isPopupOpen ? "open" : "closed"); shown: \(shown.joined(separator: " > "))"
            + (stacks.isEmpty ? "" : "; pages: " + stacks.joined(separator: ", "))
    }

    @MainActor
    private static func visibleStacks(in controller: UIViewController?) -> [String] {
        guard let controller, controller.viewIfLoaded?.window != nil else { return [] }
        var found: [String] = []
        if let stack = controller as? UINavigationController, let top = stack.topViewController {
            found.append("\(stack.viewControllers.count) deep, top \(name(of: top))")
        }
        for child in controller.children { found += visibleStacks(in: child) }
        found += visibleStacks(in: controller.presentedViewController)
        return found
    }

    @MainActor
    private static func name(of controller: UIViewController) -> String {
        let top = (controller as? UINavigationController)?.topViewController ?? controller
        if let title = top.navigationItem.title, !title.isEmpty { return title }
        return String(String(describing: type(of: top)).prefix { $0 != "<" })
    }

    private static func append(_ text: String) {
        writer.withLock { handle in
            if handle == nil {
                if !FileManager.default.fileExists(atPath: file.path) {
                    FileManager.default.createFile(atPath: file.path, contents: nil)
                }
                handle = try? FileHandle(forUpdating: file)
            }
            guard let open = handle else { return }
            do {
                let end = try open.seekToEnd()
                try open.write(contentsOf: Data(text.utf8))
                if end > maxBytes { try keepRecentTail(open) }
            } catch {
                handle = nil
            }
        }
    }

    private static func keepRecentTail(_ handle: FileHandle) throws {
        let size = try handle.seekToEnd()
        try handle.seek(toOffset: size - keptTailBytes)
        guard let tail = try handle.readToEnd(),
              let cut = tail.range(of: Data(FreezeEntry.marker.utf8)) else { return }
        try handle.truncate(atOffset: 0)
        try handle.write(contentsOf: tail[cut.lowerBound...])
    }
}

@MainActor
private final class HangReports: NSObject, MXMetricManagerSubscriber {
    nonisolated func didReceive(_ payloads: [MXDiagnosticPayload]) {
        FreezeLog.saveReports(payloads)
    }
}

struct FreezeLogSections: View {
    @State private var saved = FreezeLog.Saved()

    var body: some View {
        Section {
            LabeledContent("Freezes saved", value: "\(saved.freezes)")
            LabeledContent("iOS hang reports", value: "\(saved.reports.count)")
        } header: {
            Text("Freeze log")
        } footer: {
            Text("Debug builds save every freeze over a second: when it happened, the screen, what was going on and where the code was stuck. iOS adds its own hang reports when it has them.")
        }
        ListActionSection {
            Button("Share Freeze Log") { ShareKit.present(saved.files) }
                .buttonStyle(.universal)
                .disabled(saved.files.isEmpty)
        }
        .task {
            saved = await Work.background(.utility) { FreezeLog.saved() }
        }
    }
}
#endif
