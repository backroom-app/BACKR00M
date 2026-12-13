import Foundation

enum DownloadFailure: String, Codable, Sendable, Equatable {
    case notFound
    case outOfSpace

    static func of(domain: String, code: Int) -> DownloadFailure {
        switch (domain, code) {
        case (NSCocoaErrorDomain, CocoaError.Code.fileWriteOutOfSpace.rawValue), (NSPOSIXErrorDomain, Int(ENOSPC)):
            .outOfSpace
        default:
            .notFound
        }
    }
}

struct DownloadJobSnapshot: Equatable, Sendable {
    struct Failure: Equatable, Sendable {
        var kind: DownloadFailure
        var words: String
    }

    var progress: Double
    var isCompleted: Bool = false
    var failure: Failure?
}

enum DownloadJobRows {
    struct Row: Equatable {
        let id: String
        let job: DownloadJobSnapshot
    }

    static let finishedShown = 20

    static func rank(_ job: DownloadJobSnapshot) -> Int {
        if job.failure != nil { return 1 }
        return job.isCompleted ? 2 : 0
    }

    static func shown(_ jobs: [String: DownloadJobSnapshot], title: (String) -> String) -> [Row] {
        let rows = jobs
            .map { (id: $0.key, job: $0.value, rank: rank($0.value), title: title($0.key)) }
            .sorted { ($0.rank, $0.title, $0.id) < ($1.rank, $1.title, $1.id) }
        let open = rows.filter { $0.rank < 2 }
        let done = rows.filter { $0.rank == 2 }.prefix(finishedShown)
        return (open + done).map { Row(id: $0.id, job: $0.job) }
    }
}
