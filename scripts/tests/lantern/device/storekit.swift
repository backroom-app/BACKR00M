import Foundation

struct VerificationError: Error {}

enum VerificationResult<SignedType: Sendable>: Sendable {
    case unverified(SignedType, VerificationError)
    case verified(SignedType)
}

extension VerificationResult where SignedType == Transaction {
    var jwsRepresentation: String {
        switch self {
        case .verified(let transaction), .unverified(let transaction, _): "jws-\(transaction.id)"
        }
    }
}

struct Feed: AsyncSequence, Sendable {
    typealias Element = VerificationResult<Transaction>
    let items: [Element]
    var signals = false

    func makeAsyncIterator() -> Iterator {
        Iterator(rest: items[...], signals: signals)
    }

    struct Iterator: AsyncIteratorProtocol {
        var rest: ArraySlice<Element>
        let signals: Bool

        mutating func next() async -> Element? {
            if let first = rest.popFirst() { return first }
            if signals { await Shop.drained() }
            return nil
        }
    }
}

struct Transaction: Codable, Sendable, Equatable {
    let id: UInt64
    let originalID: UInt64
    let productID: String
    let appAccountToken: UUID?

    func finish() async {
        Shop.finish(id)
    }

    static var updates: Feed { Feed(items: Shop.open, signals: true) }
    static var unfinished: Feed { Feed(items: Shop.open) }
    static var currentEntitlements: Feed { Feed(items: Shop.saved.bought.map { .verified($0) }) }
}

struct Product: Sendable {
    let id: String

    struct PurchaseOption: Hashable, Sendable {
        let token: UUID

        static func appAccountToken(_ token: UUID) -> PurchaseOption {
            PurchaseOption(token: token)
        }
    }

    enum PurchaseResult: Sendable {
        case success(VerificationResult<Transaction>)
        case userCancelled
        case pending
    }

    static func products(for ids: Set<String>) async throws -> [Product] {
        ids.sorted().map { Product(id: $0) }
    }

    func purchase(options: Set<PurchaseOption>) async throws -> PurchaseResult {
        .success(.verified(Shop.add(id, token: options.first?.token)))
    }
}

enum AppStore {
    static func sync() async throws {
        Shop.saved.synced += 1
        Shop.written()
    }
}

enum Shop {
    struct Saved: Codable {
        var bought: [Transaction] = []
        var finished: Set<UInt64> = []
        var synced = 0
    }

    nonisolated(unsafe) static var saved = loaded()
    nonisolated(unsafe) static var isDrained = false
    nonisolated(unsafe) static var waiter: CheckedContinuation<Void, Never>?

    static var file: String? {
        ProcessInfo.processInfo.environment["LANTERN_SHOP"]
    }

    static func loaded() -> Saved {
        guard let file, let data = FileManager.default.contents(atPath: file) else { return Saved() }
        return (try? JSONDecoder().decode(Saved.self, from: data)) ?? Saved()
    }

    static func written() {
        guard let file, let data = try? JSONEncoder().encode(saved) else { return }
        FileManager.default.createFile(atPath: file, contents: data)
    }

    static func reset() {
        saved = Saved()
        written()
    }

    static var open: [VerificationResult<Transaction>] {
        saved.bought.filter { !saved.finished.contains($0.id) }.map { .verified($0) }
    }

    static func add(_ product: String, token: UUID?, renewing original: Transaction? = nil) -> Transaction {
        let id = (saved.bought.map(\.id).max() ?? 1000) + 1
        let transaction = Transaction(id: id, originalID: original?.originalID ?? id, productID: product, appAccountToken: token)
        saved.bought.append(transaction)
        written()
        return transaction
    }

    static func finish(_ id: UInt64) {
        saved.finished.insert(id)
        written()
    }

    static func isFinished(_ transaction: Transaction) -> Bool {
        saved.finished.contains(transaction.id)
    }

    @MainActor
    static func drained() {
        isDrained = true
        waiter?.resume()
        waiter = nil
    }

    @MainActor
    static func untilDrained() async {
        if isDrained { return }
        await withCheckedContinuation { waiter = $0 }
    }
}
