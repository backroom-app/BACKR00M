import Foundation

var failures: [String] = []

func expect(_ ok: Bool, _ what: String) {
    if !ok { failures.append(what) }
}

func hasBareAngle(_ text: String) -> Bool {
    var previous: Character?
    for character in text {
        if character == "<", previous != "\\" { return true }
        previous = character
    }
    return false
}

let planted = Notes.notesMarkdown("Out now. &lt;backroom://auth-callback#access_token=x&gt; and &#60;https://evil.example&#62;")
expect(!hasBareAngle(planted), "an angle-bracket address in album notes stays a tappable link: \(planted)")
expect(planted.contains("backroom://auth-callback"), "the notes text lost its words: \(planted)")

let styled = Notes.notesMarkdown("Since <i>Whole Lotta Red</i>, <b>loud</b>.<br>Next line")
expect(styled == "Since *Whole Lotta Red*, loud.\nNext line", "album notes lost their italics or line breaks: \(styled)")

let page = #"<div><p class="x" data-testid="truncate-text" dir="auto">Hello <i>World</i></p></div>"#
expect(Notes.pageNotes(in: page) == "Hello *World*", "album notes on the page are not found")

let twoTags = #"<div data-testid="truncate-text">no</div><p data-testid="truncate-text">yes</p>"#
expect(Notes.pageNotes(in: twoTags) == "yes", "album notes come from a tag that isn't a paragraph")
expect(Notes.pageNotes(in: "<p>nothing marked</p>") == nil, "notes are found on a page without them")

func finishes(_ name: String, _ html: String) {
    let done = DispatchSemaphore(value: 0)
    Thread {
        _ = Notes.pageNotes(in: html)
        done.signal()
    }.start()
    if done.wait(timeout: .now() + 5) == .timedOut {
        print("FAIL reading album notes from \(name) takes more than 5 seconds")
        for failure in failures { print("FAIL \(failure)") }
        exit(1)
    }
}

finishes("many unclosed marked paragraphs", String(repeating: #"<p data-testid="truncate-text" "#, count: 30_000))
finishes("many marked paragraphs that never close", String(repeating: #"<p data-testid="truncate-text">x "#, count: 30_000))
finishes("many bare paragraph starts", String(repeating: "<p ", count: 60_000))

if failures.isEmpty {
    print("ok: album notes keep addresses as plain text and are read in one pass")
} else {
    for failure in failures { print("FAIL \(failure)") }
    exit(1)
}
