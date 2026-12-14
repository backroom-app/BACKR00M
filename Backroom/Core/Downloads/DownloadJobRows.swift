import Foundation

/// The Queue tab's job log: running jobs first, then failed ones, then finished ones (the first
/// `finishedShown` by title), each group in title order.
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
            .sorted { ($0.rank, $0.title) < ($1.rank, $1.title) }
        let open = rows.filter { $0.rank < 2 }
        let done = rows.filter { $0.rank == 2 }.prefix(finishedShown)
        return (open + done).map { Row(id: $0.id, job: $0.job) }
    }
}
