import Foundation

struct CommentRecording: Codable, Equatable, Sendable {
    let recordingID: String
    let label: String
    let lengthMs: Int?
    let timedCount: Int

    enum CodingKeys: String, CodingKey {
        case label
        case recordingID = "recording_id"
        case lengthMs = "length_ms"
        case timedCount = "timed_count"
    }
}

struct CommentVersion: Equatable, Sendable {
    let recordingID: String?
    let name: String
    let lengthMs: Int?
}

enum CommentTimeTap: Equatable, Sendable {
    case seek(TimeInterval)
    case otherVersion(String)
    case unknown
}

struct CommentVersionShelf: Equatable, Sendable {
    static let single = "This version"

    private(set) var versions: [CommentVersion] = []
    private(set) var playing: Int?
    private(set) var viewed = 0
    private(set) var filter: Int?

    init() {}

    init(recordings: [CommentRecording], playingRecording: String?) {
        versions = recordings.enumerated().map { place, row in
            CommentVersion(recordingID: row.recordingID, name: recordings.count == 1 ? Self.single : "V\(place + 1)",
                           lengthMs: row.lengthMs)
        }
        if let playingRecording, versions.isEmpty {
            versions = [CommentVersion(recordingID: playingRecording, name: Self.single, lengthMs: nil)]
        }
        playing = versions.firstIndex { $0.recordingID != nil && $0.recordingID == playingRecording }
        viewed = playing ?? 0
    }

    init(names: [String], playing: Int?, lengthMs: Int?) {
        versions = names.map { CommentVersion(recordingID: nil, name: $0, lengthMs: lengthMs) }
        self.playing = playing.flatMap { versions.indices.contains($0) ? $0 : nil }
        viewed = self.playing ?? 0
    }

    var names: [String] { versions.map(\.name) }
    var playingName: String { playing.map { versions[$0].name } ?? Self.single }
    var viewedVersion: CommentVersion? { versions.indices.contains(viewed) ? versions[viewed] : nil }
    var filterName: String? { filter.map { versions[$0].name } }
    var viewsPlaying: Bool { playing == viewed }

    func name(of recordingID: String?) -> String? {
        guard let recordingID else { return nil }
        return versions.first { $0.recordingID == recordingID }?.name ?? "Other version"
    }

    func index(of name: String) -> Int? {
        versions.firstIndex { $0.name == name }
    }

    mutating func view(_ index: Int) {
        guard versions.indices.contains(index) else { return }
        viewed = index
        if filter != nil { filter = index }
    }

    mutating func choose(_ index: Int?) {
        guard let index else {
            filter = nil
            return
        }
        guard versions.indices.contains(index) else { return }
        filter = index
        viewed = index
    }

    func shows(version: String?) -> Bool {
        guard let filterName else { return true }
        return version == nil || version == filterName
    }

    func tap(version: String?, time: TimeInterval) -> CommentTimeTap {
        guard let version, versions.contains(where: { $0.name == version }) else { return .unknown }
        return version == playingName && playing != nil ? .seek(time) : .otherVersion(version)
    }
}

enum CommentWave {
    static let floor: Float = 0.12
    static let bump: Float = 0.55

    static func bars(markersMs: [Int], lengthMs: Int?, count: Int) -> [Float] {
        guard count > 0 else { return [] }
        let last = markersMs.max() ?? 0
        let span = max(lengthMs ?? 0, last + 5000, 1)
        var out = [Float](repeating: floor, count: count)
        for marker in markersMs where marker >= 0 {
            let center = min(count - 1, Int(Double(marker) / Double(span) * Double(count)))
            for offset in -2...2 {
                let place = center + offset
                guard out.indices.contains(place) else { continue }
                out[place] += bump * Float(exp(-Double(offset * offset) / 2))
            }
        }
        return out.map { min($0, 1) }
    }
}
