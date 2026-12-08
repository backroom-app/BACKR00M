import Foundation
var failures = 0
func expect<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
var run = CleanRun()
expect(run.started, false, "a new run has not started")
expect(run.current, .split, "the first step is splitting vocals")
expect(run.text(for: .find), "Finding explicit words", "a waiting step shows its working text")
run.finish(.split)
expect(run.state(of: .split), .waiting, "a step that never started cannot finish")
run.start(.split)
expect(run.started, true, "starting a step starts the run")
expect(run.state(of: .split), .working, "a started step is working")
run.finish(.split)
expect(run.text(for: .split), "Vocals split", "a finished step shows its done text")
expect(run.current, .listen, "the next step follows")
run.start(.listen); run.finish(.listen)
run.start(.find); run.finish(.find, wordsFound: 7)
expect(run.text(for: .find), "Found 7 explicit words", "the find step reports the word count")
run.start(.fade); run.finish(.fade)
expect(run.finished, false, "the run is not finished before saving")
run.start(.save); run.finish(.save)
expect(run.finished, true, "every step done finishes the run")
expect(run.text(for: .save), "Saved", "the save step reads Saved")
expect(CleanText.found(0), "No explicit words found", "zero words")
expect(CleanText.found(1), "Found 1 explicit word", "one word is singular")
var none = CleanRun()
none.start(.find); none.finish(.find)
expect(none.text(for: .find), "No explicit words found", "a find step with no count found nothing")
if failures > 0 { exit(1) }
print("clean-run: ok")
