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
    var resultRowHeight = 76.0
    var keyboardOverlap: Double = 0
    var measuredContentHeight: Double = 0
    var availableHeight: Double = 0
}

enum SearchGlassModel {
    static let barHeight = 52.0
    static let grabberHeight = 22.0
    static let suggestionRowHeight = 52.0
    static let topMargin = 10.0
    static let smallResultRows = 5
    static let measureSlack = 80.0

    static func phase(for input: SearchGlassInput) -> SearchGlassPhase {
        guard input.shown else { return .hidden }
        guard input.suggestionRows + input.resultRows > 0 else {
            return input.loading && !input.typing ? .loadingCircle : .bar
        }
        let suggestions = topMargin + Double(input.suggestionRows) * suggestionRowHeight
        let estimated = suggestions + Double(input.resultRows) * input.resultRowHeight
        let content = max(estimated, input.measuredContentHeight)
        let small = suggestions + Double(min(input.resultRows, smallResultRows)) * input.resultRowHeight
        let hasMore = input.resultRows > smallResultRows || input.measuredContentHeight > small + measureSlack
        let room = max(0, input.availableHeight - barHeight - grabberHeight)
        let list = min(input.keyboardUp || !hasMore ? small : content, room)
        let visible = list - (input.keyboardUp ? input.keyboardOverlap : 0)
        return .results(listHeight: list, scrolls: content > visible + 0.5, grabber: hasMore)
    }

    static func nextStep(from shown: SearchGlassPhase, toward target: SearchGlassPhase) -> SearchGlassPhase {
        if shown == .bar, target.isResults { return .loadingCircle }
        return target
    }
}
