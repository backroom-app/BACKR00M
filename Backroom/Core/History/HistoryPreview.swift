import Foundation

enum HistoryPreview {
    static func shown<Line>(_ lines: [Line], preview: Int, expanded: Bool) -> [Line] {
        expanded ? lines : Array(lines.prefix(preview))
    }

    static func hasMore(_ count: Int, preview: Int) -> Bool {
        count > preview
    }
}
