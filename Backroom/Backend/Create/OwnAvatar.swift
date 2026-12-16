import Foundation
import UIKit

enum AvatarPhoto {
    static let side = 512
    static let largestBytes = 1_000_000
}

@MainActor
final class OwnAvatar: ObservableObject {
    static let shared = OwnAvatar()

    @Published private(set) var path: String?
    @Published private(set) var busy = false
    @Published private(set) var failed = false

    private init() {}

    func refresh() async {
        let service = CreateService.shared
        guard let me = service.socialUserID else {
            path = nil
            return
        }
        if let person = try? await service.socialProfile(me) { path = person.avatarPath }
    }

    func choose(_ picked: Data?) async {
        guard !busy else { return }
        busy = true
        failed = false
        defer { busy = false }
        let jpeg = await Work.background(.userInitiated) { Covers.jpeg(picked, side: AvatarPhoto.side, maxBytes: AvatarPhoto.largestBytes) }
        guard let jpeg else {
            failed = true
            return
        }
        let service = CreateService.shared
        let old = path
        do {
            let new = try await service.uploadAvatar(jpeg)
            path = new
            if let old, old != new { try? await service.deleteAvatar(old) }
        } catch {
            failed = true
        }
    }

    func remove() async {
        guard !busy, let old = path else { return }
        busy = true
        failed = false
        defer { busy = false }
        let service = CreateService.shared
        do {
            try await service.clearAvatarPath()
            path = nil
            try? await service.deleteAvatar(old)
        } catch {
            failed = true
        }
    }
}
