import Observation
import UIKit

@MainActor
@Observable
final class CoverColorsVersion {
    fileprivate(set) var value = 0
}

@MainActor
final class CoverColors: ObservableObject {
    static let shared = CoverColors()

    @Published private(set) var version = 0
    private let store = Store<String, CoverShade>(StorePolicy(
        name: "CoverColors",
        version: 2,
        memoryLimit: 8000,
        isFresh: { _, _ in true },
        discardAfter: .infinity
    ))
    private var warming: Task<Void, Never>?
    private var pending: [URL] = []
    private var asked: Set<String> = []
    private var unreadable = CacheMisses.untilForgotten
    private var flushing: Task<Void, Never>?
    let observed = CoverColorsVersion()

    func shade(for url: URL?) -> CoverShade? {
        guard let url, url.isFileURL else { return nil }
        return store.cached(url.path).value
    }

    func warm(_ urls: [URL?]) {
        let paths = urls.compactMap { url in url.flatMap { $0.isFileURL ? $0.path : nil } }
        var seen: Set<String> = []
        let fresh = paths.filter { path in
            guard seen.insert(path).inserted, !store.isLoading(path), case .notReady = store.peek(path) else { return false }
            return true
        }
        let started = Set(fresh)
        asked.subtract(paths.filter { !started.contains($0) && !store.isLoading($0) })
        guard !fresh.isEmpty else { return }
        let previous = warming
        warming = Task {
            await previous?.value
            var found = false
            for path in fresh {
                let shade = try? await store.value(path) { _ in
                    guard let shade = await Work.background(.utility, { Self.read(path) }) else { throw StoreGone() }
                    return shade
                }
                if shade == nil { unreadable.missed(path, now: Date()) } else { found = true }
            }
            asked.subtract(fresh)
            guard found else { return }
            version += 1
            observed.value = version
        }
    }

    func shadeWarming(_ url: URL?) -> CoverShade? {
        if let shade = shade(for: url) { return shade }
        guard let url, url.isFileURL, unreadable.mayTry(url.path, now: Date()),
              asked.insert(url.path).inserted else { return nil }
        pending.append(url)
        if flushing == nil {
            flushing = Task {
                let urls = pending
                pending = []
                flushing = nil
                warm(urls)
            }
        }
        return nil
    }

    private nonisolated static let side = 24

    nonisolated static func read(_ path: String) -> CoverShade? {
        guard let bytes = Covers.rgba(file: path, side: side, decodedAt: side * 2) else { return nil }
        var pixels: [(Double, Double, Double)] = []
        pixels.reserveCapacity(side * side)
        for i in stride(from: 0, to: side * side * 4, by: 4) where bytes[i + 3] > 0 {
            let alpha = Double(bytes[i + 3])
            pixels.append((min(1, Double(bytes[i]) / alpha), min(1, Double(bytes[i + 1]) / alpha), min(1, Double(bytes[i + 2]) / alpha)))
        }
        return CoverShade.of(pixels: pixels)
    }
}
