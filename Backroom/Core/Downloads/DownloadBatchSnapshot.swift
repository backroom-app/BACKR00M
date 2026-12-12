import Foundation

struct DownloadBatchSnapshot: Sendable, Equatable {
    let id: UUID
    let label: String
    let songCount: Int
    let automatic: Bool
}
