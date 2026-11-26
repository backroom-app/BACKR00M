import Foundation

extension URLRequest {
    static let rangePiece: Int64 = 512 * 1024

    init(url: URL, bytes: ClosedRange<Int64>) {
        self.init(url: url)
        setValue("bytes=\(bytes.lowerBound)-\(bytes.upperBound)", forHTTPHeaderField: "Range")
    }
}
