import Foundation
import UIKit

enum AvatarPhoto {
    static let side = 512
    static let largestBytes = 1_000_000

    static func jpeg(from data: Data?) -> Data? {
        guard let data, let image = ImageStore.decode(data, maxPixel: side) else { return nil }
        for quality in [0.85, 0.7, 0.5] as [CGFloat] {
            if let scaled = image.jpegData(compressionQuality: quality), scaled.count <= largestBytes { return scaled }
        }
        return nil
    }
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
        let jpeg = await Work.background(.userInitiated) { AvatarPhoto.jpeg(from: picked) }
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
