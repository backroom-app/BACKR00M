import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

check(LegalLine("# Backroom Terms of Use") == .title, "a top heading is the title")
check(LegalLine("## 1. Eligibility and accounts") == .heading, "a section heading is a heading")
check(LegalLine("Effective {{EFFECTIVE_DATE}}") == .dated, "the Effective line is the date")
check(LegalLine("Effective {{EFFECTIVE_DATE}}").secondary, "the date is gray")
check(!LegalLine("These terms are an agreement between you and Backroom.").secondary, "body text is white")
check(!LegalLine("• You must be at least 13.").secondary, "list items are white")
check(!LegalLine("## 2. Your content").secondary, "headings are white")

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
for name in ["TERMS", "PRIVACY", "COPYRIGHT", "COMMUNITY-GUIDELINES"] {
    let text = (try? String(contentsOf: folder.appendingPathComponent("\(name).md"), encoding: .utf8)) ?? ""
    let blocks = text.components(separatedBy: "\n\n").filter { !$0.isEmpty }
    let gray = blocks.filter { LegalLine($0).secondary }
    check(!blocks.isEmpty && gray.count == 1 && gray[0].hasPrefix("Effective"), "\(name): only the Effective date is gray (\(gray.count) gray blocks)")
}
exit(failed ? 1 : 0)
