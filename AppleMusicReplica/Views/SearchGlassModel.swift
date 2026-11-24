import Foundation

enum SearchGlassPhase: Equatable {
    case hidden
    case bar
    case loadingCircle
    case results(listHeight: Double, scrolls: Bool, grabber: Bool)

    var isResults: Bool {
        if case .results = self { return true }
        return false
    }
}

struct SearchGlassInput: Equatable {
    var shown = true
    var typing = false
    var loading = false
    var keyboardUp = true
    var suggestionRows = 0
    var resultRows = 0
    var measuredContentHeight: Double = 0
    var availableHeight: Double = 0
}

enum SearchGlassModel {
    static let barHeight = 52.0
    static let grabberHeight = 22.0
    static let suggestionRowHeight = 52.0
    static let resultRowHeight = 76.0
    static let topMargin = 10.0
    static let smallResultRows = 5

    static func phase(for input: SearchGlassInput) -> SearchGlassPhase {
        guard input.shown else { return .hidden }
        guard input.suggestionRows + input.resultRows > 0 else {
            return input.loading && !input.typing ? .loadingCircle : .bar
        }
        let suggestions = topMargin + Double(input.suggestionRows) * suggestionRowHeight
        let content = max(suggestions + Double(input.resultRows) * resultRowHeight, input.measuredContentHeight)
        let small = min(suggestions + Double(min(input.resultRows, smallResultRows)) * resultRowHeight, content)
        let hasMore = content > small + 0.5
        let room = max(0, input.availableHeight - barHeight - grabberHeight)
        let list = min(input.keyboardUp || !hasMore ? small : content, room)
        return .results(listHeight: list, scrolls: content > list + 0.5, grabber: hasMore)
    }

    static func nextStep(from shown: SearchGlassPhase, toward target: SearchGlassPhase) -> SearchGlassPhase {
        if shown == .bar, target.isResults { return .loadingCircle }
        return target
    }
}
