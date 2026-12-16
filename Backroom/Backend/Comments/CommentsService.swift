import Foundation

@MainActor
final class CommentsService {
    static let shared = CommentsService()

    private let outboxFile = SavedFile<CommentOutbox>("Comment Outbox.json", format: .json)
    private let matchFile = SavedFile<CommentMatchMemory>("Comment Matches.json", format: .json)
    private var resolved: [String: ResolvedSong] = [:]
    private var sending = false

    var isSignedIn: Bool { CreateService.shared.socialUserID != nil }

    func match(for item: MediaItem, lengthMs: Int?) async throws -> CommentMatch {
        if let known = resolved[item.id] { return .sure(known) }
        switch matchFile.value?.choice(for: item.id) {
        case .linked(let song)?:
            resolved[item.id] = song
            return .sure(song)
        case .noMatch?:
            return .none
        case nil:
            break
        }
        let rows: [ResolvedSong] = try await rows("resolve_song", [
            "p_sources": CommentSource.of(item).map(\.json), "p_title": item.title, "p_artist": item.artistName,
            "p_length_ms": lengthMs ?? NSNull(),
        ])
        let match = CommentMatch.of(rows, lengthMs: lengthMs)
        if case .sure(let song) = match { resolved[item.id] = song }
        return match
    }

    func link(_ item: MediaItem, to song: ResolvedSong) async {
        let sure = song.linked
        resolved[item.id] = sure
        matchFile.update(default: CommentMatchMemory()) { $0.remember(.linked(sure), for: item.id) }
        let sources = CommentSource.of(item)
        guard isSignedIn, !sources.isEmpty, let recording = song.recordingID else { return }
        _ = try? await CreateService.shared.rpc("link_recording", body: [
            "p_recording": recording, "p_sources": sources.map(\.json),
        ])
    }

    func refuseMatches(for item: MediaItem) {
        resolved[item.id] = nil
        matchFile.update(default: CommentMatchMemory()) { $0.remember(.noMatch, for: item.id) }
    }

    func song(madeBy comment: String, for item: MediaItem) async -> ResolvedSong? {
        guard let rows: [ResolvedSong] = try? await rows("comment_song", ["p_comment": comment]),
              let made = rows.first else { return nil }
        resolved[item.id] = made.linked
        matchFile.update(default: CommentMatchMemory()) { $0.remember(.linked(made.linked), for: item.id) }
        return made.linked
    }

    func recordings(song: String) async throws -> [CommentRecording] {
        try await rows("song_recordings", ["p_song": song])
    }

    func notices() async throws -> [CommentNotice] {
        try await rows("comment_notices", ["p_limit": 50])
    }

    func seen(_ notices: [Int]) async {
        guard !notices.isEmpty else { return }
        _ = try? await CreateService.shared.rpc("comment_notices_seen", body: ["p_ids": notices])
    }

    func page(song: String, sort: CommentSort, recording: String?, cursor: String?) async throws -> [CommentRow] {
        try await rows("comments_page", [
            "p_song": song, "p_sort": sort.rawValue, "p_recording": recording ?? NSNull(),
            "p_cursor": cursor ?? NSNull(), "p_limit": 25,
        ])
    }

    func replies(of comment: String) async throws -> [CommentReplyRow] {
        try await rows("comment_replies", ["p_comment": comment, "p_cursor": NSNull(), "p_limit": 50])
    }

    func markers(recording: String, fromMs: Int?, toMs: Int?) async throws -> [CommentMarkerRow] {
        try await rows("comment_markers", [
            "p_recording": recording, "p_from_ms": fromMs ?? NSNull(), "p_to_ms": toMs ?? NSNull(),
        ])
    }

    func post(_ comment: PendingComment) async -> String? {
        outboxFile.update(default: CommentOutbox()) { $0.add(comment) }
        return await send(comment)
    }

    func sendWaiting() async {
        guard !sending, isSignedIn else { return }
        sending = true
        defer { sending = false }
        for comment in outboxFile.value?.pending ?? [] {
            _ = await send(comment)
        }
    }

    func like(_ comment: String, on: Bool) async throws {
        _ = try await CreateService.shared.rpc("react_comment", body: ["p_comment": comment, "p_kind": "like", "p_on": on])
    }

    func report(_ comment: String, reason: String) async throws {
        _ = try await CreateService.shared.rpc("report_comment", body: ["p_comment": comment, "p_reason": reason])
    }

    func edit(_ comment: String, text: String, startMs: Int?, endMs: Int?) async throws {
        _ = try await CreateService.shared.rpc("edit_comment", body: [
            "p_comment": comment, "p_body": text, "p_start_ms": startMs ?? NSNull(), "p_end_ms": endMs ?? NSNull(),
        ])
    }

    func delete(_ comment: String) async throws {
        _ = try await CreateService.shared.rpc("delete_comment", body: ["p_comment": comment])
    }

    private func send(_ comment: PendingComment) async -> String? {
        var made: String?
        var status: Int?
        do {
            let data = try await CreateService.shared.rpc("post_comment", body: comment.rpcBody)
            made = try? JSONDecoder().decode(String.self, from: data)
            status = 200
        } catch let error as CreateService.APIError {
            status = error.status
        } catch {
            status = nil
        }
        outboxFile.update(default: CommentOutbox()) { _ = $0.finish(comment.clientKey, status: status) }
        return made
    }

    private func rows<Row: Decodable>(_ name: String, _ body: [String: Any]) async throws -> [Row] {
        let data = try await CreateService.shared.rpc(name, body: body, signedIn: isSignedIn)
        return try JSONDecoder().decode([Row].self, from: data)
    }
}
