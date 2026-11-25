import Foundation

var failures = 0
func expect(_ actual: SearchGlassPhase, _ expected: SearchGlassPhase, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}
func listHeight(_ p: SearchGlassPhase) -> Double {
    if case .results(let h, _, _) = p { return h }
    return 0
}
func grabber(_ p: SearchGlassPhase) -> Bool {
    if case .results(_, _, let g) = p { return g }
    return false
}
func scrolls(_ p: SearchGlassPhase) -> Bool {
    if case .results(_, let s, _) = p { return s }
    return false
}

let screen = SearchGlassInput(availableHeight: 760)

var i = screen
i.shown = false; i.resultRows = 20
expect(SearchGlassModel.phase(for: i), .hidden, "not shown (poofing in or out) is hidden")

i = screen
expect(SearchGlassModel.phase(for: i), .bar, "nothing typed and nothing to list is the bar")

i = screen; i.loading = true; i.typing = true
expect(SearchGlassModel.phase(for: i), .bar, "still typing stays the bar even while loading")

i = screen; i.loading = true; i.typing = false
expect(SearchGlassModel.phase(for: i), .loadingCircle, "stopped typing and loading is the circle")

i = screen; i.resultRows = 20
let small = SearchGlassModel.phase(for: i)
check(listHeight(small) == 10 + 5 * 76, "keyboard up shows exactly 5 results")
check(grabber(small), "drag bar shows when more than 5 results exist")
check(scrolls(small), "scrolling works when more than 5 results exist")

i.keyboardUp = false
let full = SearchGlassModel.phase(for: i)
check(listHeight(full) > listHeight(small), "keyboard down opens the results larger")
check(52 + listHeight(full) + 22 <= 760, "full results fit on screen with the drag bar")
check(grabber(full), "full results keep the drag bar to go back to 5")

i = screen; i.resultRows = 3
let few = SearchGlassModel.phase(for: i)
check(listHeight(few) == 10 + 3 * 76, "3 results show 3 rows")
check(!grabber(few), "no drag bar when everything already shows")
check(!scrolls(few), "no scrolling when everything already shows")
i.keyboardUp = false
expect(SearchGlassModel.phase(for: i), few, "few results look the same with the keyboard down: no third size")

i = screen; i.resultRows = 5
check(!grabber(SearchGlassModel.phase(for: i)), "exactly 5 results: no drag bar")

i = screen; i.suggestionRows = 3; i.resultRows = 20
check(listHeight(SearchGlassModel.phase(for: i)) == 10 + 3 * 52 + 5 * 76, "suggestions sit above 5 full results")

i = screen; i.resultRows = 20; i.availableHeight = 300
let tight = SearchGlassModel.phase(for: i)
check(52 + listHeight(tight) + 22 <= 300, "results never run off a short screen")
check(scrolls(tight), "cut-off results scroll")

i = screen; i.resultRows = 3; i.measuredContentHeight = 500
check(listHeight(SearchGlassModel.phase(for: i)) == 10 + 3 * 76, "small size never shows more than 5 rows' worth")
check(grabber(SearchGlassModel.phase(for: i)), "measured content taller than shown gets the drag bar")

i = screen; i.suggestionRows = 1; i.resultRows = 3; i.resultRowHeight = 52; i.measuredContentHeight = 260
check(!grabber(SearchGlassModel.phase(for: i)), "a short search history has no drag bar even if the measured list is a bit taller")
i.resultRows = 30
check(grabber(SearchGlassModel.phase(for: i)), "a long search history gets the drag bar")

i = screen; i.resultRows = 5
check(!scrolls(SearchGlassModel.phase(for: i)), "5 results with nothing covered do not scroll")
i.keyboardOverlap = 120
let covered = SearchGlassModel.phase(for: i)
check(scrolls(covered), "results under the keyboard can be scrolled into view")
check(listHeight(covered) == 10 + 5 * 76, "the keyboard does not shrink the glass")
check(!grabber(covered), "the keyboard alone does not add a drag bar")

let results = SearchGlassPhase.results(listHeight: 390, scrolls: true, grabber: true)
expect(SearchGlassModel.nextStep(from: .bar, toward: results), .loadingCircle, "bar goes through the circle before results")
expect(SearchGlassModel.nextStep(from: .loadingCircle, toward: results), results, "circle opens into results")
expect(SearchGlassModel.nextStep(from: results, toward: .bar), .bar, "results close straight back to the bar")
expect(SearchGlassModel.nextStep(from: .hidden, toward: results), results, "poofing in shows results directly")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: search glass")
