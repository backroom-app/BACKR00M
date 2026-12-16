import Foundation

struct RedactionNames: Sendable, Equatable {
    var titles: [String] = []
    var people: [String] = []

    static let none = RedactionNames()

    static let commonWords: Set<String> = [
        "signal", "code", "namespace", "exception", "fault", "crash", "error", "fatal", "thread", "main",
        "springboard", "runningboard", "frontboard", "segmentation", "abort", "access", "index", "range",
        "memory", "watchdog", "timeout", "killed", "backroom", "unknown", "library", "music", "songs",
    ]

    static func usable(_ name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = trimmed.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        guard trimmed.count >= 4, !words.allSatisfy(commonWords.contains) else { return false }
        return trimmed.contains(" ") || trimmed.count >= 6 || trimmed.contains(where: \.isNumber)
    }
}

enum Redactor {
    struct Rule: Sendable {
        let pattern: String
        let placeholder: String
        var caseInsensitive = false
    }

    static let rules: [Rule] = [
        Rule(pattern: "eyJ[A-Za-z0-9_-]{5,}\\.[A-Za-z0-9_-]{5,}\\.[A-Za-z0-9_-]*", placeholder: "<token>"),
        Rule(pattern: "bearer\\s+\\S+", placeholder: "Bearer <token>", caseInsensitive: true),
        Rule(pattern: "[A-Za-z][A-Za-z0-9+.-]*://\\S*", placeholder: "<url>"),
        Rule(pattern: "(token|key|secret|password|passwd|auth|session|code|sig|signature)=[^&\\s]+",
             placeholder: "$1=<secret>", caseInsensitive: true),
        Rule(pattern: "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}", placeholder: "<email>"),
        Rule(pattern: "\\S+@\\S+", placeholder: "<email>"),
        Rule(pattern: "@[A-Za-z0-9_.]{2,}", placeholder: "<handle>"),
        Rule(pattern: "[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}", placeholder: "<uuid>"),
        Rule(pattern: "(~|\\.{1,2})?/[A-Za-z][^\\s/]*/[^\\n]*", placeholder: "<path>"),
        Rule(pattern: "(?<![0-9.])[0-9]{1,3}(\\.[0-9]{1,3}){3}(?![0-9.])", placeholder: "<ip>"),
        Rule(pattern: "(?<![A-Za-z0-9_:])([0-9A-Fa-f]{1,4})?(:[0-9A-Fa-f]{1,4})*::([0-9A-Fa-f]{1,4}(:[0-9A-Fa-f]{1,4})*)?(?![A-Za-z0-9_:])",
             placeholder: "<ip>"),
        Rule(pattern: "(?<![A-Za-z0-9_:])([0-9A-Fa-f]{1,4}:){7}[0-9A-Fa-f]{1,4}(?![A-Za-z0-9_:])", placeholder: "<ip>"),
        Rule(pattern: "(?<![0-9])(\\+?[0-9]{1,3}[ .-])?\\(?[0-9]{3}\\)?[ .-]?[0-9]{3}[ .-][0-9]{4}(?![0-9])", placeholder: "<phone>"),
        Rule(pattern: "\\+[0-9]{8,15}(?![0-9])", placeholder: "<phone>"),
        Rule(pattern: "\"[^\"]*\"|'[^']*'|“[^”]*”|‘[^’]*’", placeholder: "<text>"),
        Rule(pattern: "0x[0-9A-Fa-f]{9,}(?![0-9A-Za-z])", placeholder: "<address>"),
        Rule(pattern: "[A-Za-z0-9_+/=-]{33,}", placeholder: "<token>"),
        Rule(pattern: "(?=[A-Za-z0-9_+/=-]*[0-9])(?=[A-Za-z0-9_+/=-]*[A-Za-z])[A-Za-z0-9_+/=-]{16,}", placeholder: "<token>"),
        Rule(pattern: "(?<![0-9A-Za-z])[0-9]{6,}(?![0-9A-Za-z])", placeholder: "<n>"),
    ]

    static func text(_ raw: String, names: RedactionNames = .none) -> String {
        var out = known(raw, names: names)
        for rule in rules {
            out = out.replacingOccurrences(of: rule.pattern, with: rule.placeholder,
                                           options: rule.caseInsensitive ? [.regularExpression, .caseInsensitive] : .regularExpression)
        }
        return out
    }

    static func known(_ raw: String, names: RedactionNames) -> String {
        guard !names.titles.isEmpty || !names.people.isEmpty else { return raw }
        let present = Set(words(raw))
        var out = raw
        let lists: [(names: [String], placeholder: String)] = [(names.people, "<name>"), (names.titles, "<title>")]
        for (list, placeholder) in lists {
            let candidates = Set(list.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter {
                RedactionNames.usable($0) && words($0).allSatisfy(present.contains)
            })
            for name in candidates.sorted(by: { $0.count > $1.count })
            where out.range(of: name, options: [.caseInsensitive, .diacriticInsensitive]) != nil {
                let pattern = "(?<![A-Za-z0-9<])" + NSRegularExpression.escapedPattern(for: name) + "(?![A-Za-z0-9>])"
                out = out.replacingOccurrences(of: pattern, with: placeholder, options: [.regularExpression, .caseInsensitive])
            }
        }
        return out
    }

    static func words(_ text: String) -> [String] {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(String.init)
    }
}
