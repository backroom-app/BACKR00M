import Foundation

enum DiscCover {
    struct Track: Equatable, Sendable {
        let disc: Int
        let cover: String?
    }

    static func ownsCover(disc: Int, tracks: [Track]) -> Bool {
        let covered = tracks.filter { $0.cover != nil }
        guard let first = covered.min(by: { $0.disc < $1.disc }), first.disc != disc,
              let mine = covered.first(where: { $0.disc == disc })?.cover else { return false }
        return mine != first.cover
    }
}
