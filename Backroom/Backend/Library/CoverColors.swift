import UIKit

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
    private var queued: Set<String> = []
    private var warming: Task<Void, Never>?

    func shade(for url: URL?) -> CoverShade? {
        guard let url, url.isFileURL else { return nil }
        return store.cached(url.path).value
    }

    func warm(_ urls: [URL?]) {
        let paths = urls.compactMap { url in url.flatMap { $0.isFileURL ? $0.path : nil } }
        var seen = queued
        let fresh = paths.filter { path in
            guard seen.insert(path).inserted, case .notReady = store.peek(path) else { return false }
            return true
        }
        guard !fresh.isEmpty else { return }
        queued.formUnion(fresh)
        let previous = warming
        warming = Task {
            await previous?.value
            for path in fresh {
                if await store.restore(path) == nil,
                   let shade = await Work.background(.utility, { Self.read(path) }) {
                    store.put(shade, for: path)
                }
                queued.remove(path)
            }
            version += 1
        }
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
