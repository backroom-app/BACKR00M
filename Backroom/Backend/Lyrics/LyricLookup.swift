import Foundation

struct LyricsUnreachable: Error {}

enum LyricOutcome: Equatable, Sendable {
    case found(Lyrics)
    case nothing
    case unreachable

    var sheet: Lyrics? {
        if case .found(let sheet) = self { sheet } else { nil }
    }
}

@MainActor
final class LyricTurn {
    private var turn = 0

    func next() { turn += 1 }

    func ask<Value>(_ work: @MainActor () async -> Value) async -> Value? {
        let mine = turn
        let value = await work()
        return mine == turn ? value : nil
    }
}

@MainActor
enum LyricLookup {
    static func policy(nothingKeptFor: TimeInterval = 30 * 60) -> StorePolicy<Lyrics?> {
        StorePolicy(
            name: "Lyrics",
            version: 1,
            memoryLimit: 300,
            isFresh: { sheet, age in sheet != nil || age < nothingKeptFor },
            shouldSave: { sheet in !(sheet?.lines.isEmpty ?? true) })
    }

    static func rows<Source, Row>(from sources: [Source],
                                  ask: @MainActor (Source) async throws -> [Row]) async throws -> [Row] {
        var out: [Row] = []
        var failed = false
        for source in sources {
            do {
                out += try await ask(source)
            } catch where !error.isCancellation {
                failed = true
            }
        }
        if out.isEmpty && failed { throw LyricsUnreachable() }
        return out
    }

    static func synced(_ found: Lyrics?, unreachable: Bool) throws -> Lyrics? {
        if found == nil && unreachable { throw LyricsUnreachable() }
        return found
    }

    static func outcome(_ key: String,
                        in store: Store<String, Lyrics?>,
                        label: String,
                        onUpdate: (@MainActor (Lyrics?) -> Void)? = nil,
                        fetch: @escaping @MainActor () async throws -> Lyrics?) async -> LyricOutcome {
        do {
            let sheet = try await store.value(key, subject: label, onUpdate: onUpdate) { _ in
                do {
                    return try await fetch()
                } catch {
                    if case .some(.none) = store.peek(key).value { store.invalidate(key) }
                    throw error
                }
            }
            return sheet.map(LyricOutcome.found) ?? .nothing
        } catch {
            return .unreachable
        }
    }
}
