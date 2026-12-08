import Foundation
import TrackerKit

enum CatalogRegroup {
    struct Inputs: Sendable {
        let rows: [ArtistCatalogView.CatalogRow]
        let needle: String
        let failed: Set<String>
        let resolved: [String: URL]
    }

    struct EraGroup: Identifiable, Sendable {
        let name: String
        let rows: [ArtistCatalogView.CatalogRow]
        let versions: [ArtistCatalogView.VersionGroup]
        let dead: Int
        var id: String { name }
    }

    struct PlayableEraGroup: Identifiable, Sendable {
        let name: String
        let rows: [ArtistCatalogView.CatalogRow]
        var id: String { name }
    }

    struct Output: Sendable {
        var eras: [EraGroup] = []
        var playable: [PlayableEraGroup] = []
        var ready = false
    }

    static let offMainThreshold = 400

    static func rows(from response: V3Response) -> [ArtistCatalogView.CatalogRow] {
        var rows: [ArtistCatalogView.CatalogRow] = []
        if let eras = response.eras, !eras.isEmpty {
            for era in eras {
                var position = 0
                for track in era.tracks where !TrackerRules.isLowQuality(track.quality) && TrackerRules.isRecording(track) {
                    rows.append(ArtistCatalogView.CatalogRow(eraName: era.name,
                                                             coverURL: TrackerRules.eraArtworkURL(era),
                                                             track: track,
                                                             indexInEra: position))
                    position += 1
                }
            }
        } else if let flat = response.tracks, !flat.isEmpty {
            let byEra = Dictionary(grouping: flat, by: \.era)
            for eraName in byEra.keys.sorted() {
                var position = 0
                for row in byEra[eraName] ?? [] where !TrackerRules.isLowQuality(row.track.quality) && TrackerRules.isRecording(row.track) {
                    rows.append(ArtistCatalogView.CatalogRow(eraName: eraName,
                                                             coverURL: nil,
                                                             track: row.track,
                                                             indexInEra: position))
                    position += 1
                }
            }
        }
        return rows
    }

    static func eraNames(_ rows: [ArtistCatalogView.CatalogRow]) -> [String] {
        var seen: Set<String> = []
        var names: [String] = []
        for row in rows where seen.insert(row.eraName).inserted {
            names.append(row.eraName)
        }
        return names
    }

    static func versionGroups(_ rows: [ArtistCatalogView.CatalogRow]) -> [ArtistCatalogView.VersionGroup] {
        var order: [String] = []
        var buckets: [String: [ArtistCatalogView.CatalogRow]] = [:]
        for row in rows {
            let key = OfflineDownloadManager.versionBaseKey(row.track.name.title)
            if buckets[key] == nil { order.append(key) }
            buckets[key, default: []].append(row)
        }
        return order.compactMap { key in
            guard let members = buckets[key], !members.isEmpty else { return nil }
            if members.count == 1 { return ArtistCatalogView.VersionGroup(latest: members[0], older: []) }
            let sorted = members.sorted {
                OfflineDownloadManager.versionNumber($0.track.name.title)
                    > OfflineDownloadManager.versionNumber($1.track.name.title)
            }
            return ArtistCatalogView.VersionGroup(latest: sorted[0], older: Array(sorted.dropFirst()))
        }
    }

    static func compute(_ inputs: Inputs) -> Output {
        let matching = inputs.needle.isEmpty ? inputs.rows : inputs.rows.filter { row in
            row.track.name.title.range(of: inputs.needle,
                                       options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        let shown = matching.filter { !inputs.failed.contains($0.track.stableID) }
        let shownByEra = Dictionary(grouping: shown, by: \.eraName)
        var deadByEra: [String: Int] = [:]
        for row in matching where inputs.failed.contains(row.track.stableID) {
            deadByEra[row.eraName, default: 0] += 1
        }
        let eras = eraNames(shown).map { name -> EraGroup in
            let rows = shownByEra[name] ?? []
            return EraGroup(name: name, rows: rows, versions: versionGroups(rows), dead: deadByEra[name] ?? 0)
        }
        let playable = inputs.rows.filter { row in
            inputs.resolved[row.track.stableID] != nil
                && !inputs.failed.contains(row.track.stableID)
        }
        let playableByEra = Dictionary(grouping: playable, by: \.eraName)
        let groups = eraNames(playable).map { name in
            PlayableEraGroup(name: name, rows: playableByEra[name] ?? [])
        }
        return Output(eras: eras, playable: groups, ready: true)
    }
}

@MainActor
final class CatalogRegroupModel: ObservableObject {
    @Published private(set) var output = CatalogRegroup.Output()
    private(set) var allRows: [ArtistCatalogView.CatalogRow] = []
    private var pending: CatalogRegroup.Inputs?
    private var drainScheduled = false
    private var coalesced = 0
    private var generation = 0

    func setResponse(_ response: V3Response) {
        allRows = CatalogRegroup.rows(from: response)
    }

    func submit(needle: String, failed: Set<String>, resolved: [String: URL]) {
        pending = CatalogRegroup.Inputs(rows: allRows, needle: needle, failed: failed, resolved: resolved)
        coalesced += 1
        guard !drainScheduled else { return }
        drainScheduled = true
        Task { @MainActor [weak self] in self?.drain() }
    }

    private func drain() {
        drainScheduled = false
        guard let inputs = pending else { return }
        pending = nil
        let burst = coalesced
        coalesced = 0
        generation += 1
        let token = generation
        let started = CFAbsoluteTimeGetCurrent()
        guard inputs.rows.count >= CatalogRegroup.offMainThreshold else {
            publish(CatalogRegroup.compute(inputs), rows: inputs.rows.count, started: started, burst: burst, token: token)
            return
        }
        Work.later(.userInitiated) { [weak self] in
            let result = CatalogRegroup.compute(inputs)
            await self?.publish(result, rows: inputs.rows.count, started: started, burst: burst, token: token)
        }
    }

    private func publish(_ result: CatalogRegroup.Output, rows: Int, started: CFAbsoluteTime, burst: Int, token: Int) {
        guard token == generation else { return }
        output = result
        let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
        TouchLog.log("catalog regroup \(rows) rows \(ms) ms (coalesced \(burst))")
    }
}
