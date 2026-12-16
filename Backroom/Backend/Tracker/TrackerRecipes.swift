import Foundation
import TrackerKit

@MainActor
enum TrackerRecipes {
    private static let file = SavedFile<[TrackerRecipe]>("Tracker Recipes.json", format: .json)

    static var all: [TrackerRecipe] { file.value ?? [] }

    static func recipe(for moduleID: String) -> TrackerRecipe? {
        all.first { $0.id == moduleID }
    }

    static func keep(_ recipe: TrackerRecipe) {
        file.update(default: []) { recipes in
            recipes.removeAll { $0.id == recipe.id }
            recipes.append(recipe)
        }
    }

    static func forget(_ moduleID: String) {
        guard recipe(for: moduleID) != nil else { return }
        file.update(default: []) { recipes in recipes.removeAll { $0.id == moduleID } }
    }

    static func testRun(_ recipe: TrackerRecipe, input: String) async -> TrackerRecipeTestRun {
        var run = TrackerRecipeTestRun()
        let pending: ModuleRegistry.PendingModule
        do {
            pending = try ModuleRegistry.shared.reviewBuilt(recipe)
        } catch {
            run.trackerFailure = ErrorNotice.text(error)
            return run
        }
        defer { ModuleRegistry.shared.cancel(pending) }
        let engine = ModuleEngine.shared
        var read = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if recipe.artists != nil {
            do {
                let artists = ModuleTracker.artists(try await engine.tryOut(pending.prepared, method: "getArtists", args: []))
                run.artists = artists.count
                run.firstArtist = artists.first.map { "\($0.name) (\($0.sheetId))" }
                if read.isEmpty, let first = artists.first { read = first.sheetId }
            } catch {
                run.artistsFailure = ErrorNotice.text(error)
            }
        }
        run.read = read.isEmpty ? "(nothing: the tracker address has no {id})" : read
        do {
            let reply = try await engine.tryOut(pending.prepared, method: "readTracker", args: [read])
            guard let data = ModuleTracker.json(reply) else {
                run.trackerFailure = "readTracker didn't send a tracker."
                return run
            }
            let tracker = try JSONDecoder.trackers.decode(V3Response.self, from: data)
            let tracks = (tracker.eras ?? []).flatMap(\.tracks)
            run.trackerName = tracker.name
            run.eras = tracker.eras?.count ?? 0
            run.songs = tracks.count
            run.songsWithLinks = tracks.filter { !$0.allLinks.isEmpty }.count
            if let link = tracks.lazy.compactMap({ $0.allLinks.first?.url }).first {
                run.link = link
                let played = try await engine.tryOut(pending.prepared, method: "resolveLinks", args: [[link]])
                run.playable = (played as? String).flatMap { $0.isEmpty ? nil : $0 }
            }
        } catch {
            run.trackerFailure = ErrorNotice.text(error)
        }
        return run
    }
}

private extension JSONDecoder {
    static var trackers: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}
