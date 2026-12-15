import Foundation

struct SocialReport: Codable, Hashable, Sendable, Identifiable {
    enum Reason: String, Codable, CaseIterable, Sendable {
        case spam, harassment, inappropriate, other

        var title: String {
            switch self {
            case .spam: "Spam"
            case .harassment: "Bullying or Harassment"
            case .inappropriate: "Inappropriate Name or Picture"
            case .other: "Something Else"
            }
        }
    }

    let id: String
    let person: String
    let subject: String
    let reason: Reason
    let at: Date
    var sent = false

    init(person: String, subject: String, reason: Reason, at: Date) {
        id = SocialReports.key(person: person, subject: subject)
        self.person = person
        self.subject = subject
        self.reason = reason
        self.at = at
    }
}

enum SocialReports {
    static func key(person: String, subject: String) -> String {
        person + "|" + subject
    }

    static func adding(_ report: SocialReport, to list: [SocialReport]) -> [SocialReport] {
        list.contains { $0.id == report.id } ? list : list + [report]
    }

    static func hides(person: String, in list: [SocialReport]) -> Bool {
        list.contains { $0.person == person }
    }

    static func unsent(_ list: [SocialReport]) -> [SocialReport] {
        list.filter { !$0.sent }
    }

    static func marking(sent ids: Set<String>, in list: [SocialReport]) -> [SocialReport] {
        list.map { report in
            var report = report
            if ids.contains(report.id) { report.sent = true }
            return report
        }
    }
}

struct SentKeys: Sendable {
    private(set) var keys: Set<String> = []

    mutating func first(_ key: String) -> Bool {
        keys.insert(key).inserted
    }
}
