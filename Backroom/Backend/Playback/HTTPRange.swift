import Foundation

extension URLRequest {
    static let rangePiece: Int64 = 512 * 1024

    init(url: URL, bytes: ClosedRange<Int64>) {
        self.init(url: url)
        setValue("bytes=\(bytes.lowerBound)-\(bytes.upperBound)", forHTTPHeaderField: "Range")
        for (name, value) in ModuleServerKeys.headers(for: url) ?? [:] {
            setValue(value, forHTTPHeaderField: name)
        }
    }
}

enum RangeTotal {
    enum Verdict: Equatable, Sendable {
        case fits, tooBig, noRoom
    }

    static func verdict(_ total: Int64, most: Int64, free: Int64?) -> Verdict {
        let limit = free.map { min(most, $0) } ?? most
        guard total > limit else { return .fits }
        return limit < most ? .noRoom : .tooBig
    }
}
