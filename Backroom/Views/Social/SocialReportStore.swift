#if DEBUG
import SwiftUI

@MainActor
final class SocialReportStore: ObservableObject {
    static let shared = SocialReportStore()
    private static let file = SavedFile<[SocialReport]>("Social Reports.json", format: .json)
    @Published private(set) var reports: [SocialReport]

    private init() {
        reports = Self.file.value ?? []
    }

    func hides(_ person: SocialPerson) -> Bool {
        SocialReports.hides(person: person.id, in: reports)
    }

    func report(_ person: SocialPerson, subject: String, reason: SocialReport.Reason) {
        let report = SocialReport(person: person.id, subject: subject, reason: reason, at: Date())
        let next = SocialReports.adding(report, to: reports)
        guard next != reports else { return }
        withAnimation(.smooth) { reports = next }
        Self.file.save(next)
        Haptics.success()
        Toast.show("Reported. \(name: person.firstName) is hidden from your Social.", icon: "checkmark")
    }
}

struct SocialReportMenu: View {
    let person: SocialPerson
    let subject: String
    var inTopBar = false

    var body: some View {
        Menu {
            ForEach(SocialReport.Reason.allCases, id: \.self) { reason in
                if inTopBar {
                    Button(reason.title, menuIcon: icon(reason), role: .destructive) { report(reason) }
                } else {
                    Button(reason.title, icon: icon(reason), role: .destructive) { report(reason) }
                }
            }
        } label: {
            if inTopBar {
                Label("Report", menuIcon: "exclamationmark.bubble")
            } else {
                Label("Report", icon: "exclamationmark.bubble")
            }
        }
    }

    private func report(_ reason: SocialReport.Reason) {
        SocialReportStore.shared.report(person, subject: subject, reason: reason)
    }

    private func icon(_ reason: SocialReport.Reason) -> String {
        switch reason {
        case .spam: "exclamationmark.circle"
        case .harassment: "hand.thumbsdown"
        case .inappropriate: "photo"
        case .other: "ellipsis.circle"
        }
    }
}
#endif
