#if DEBUG
import SwiftUI

@MainActor
final class SocialReportStore: ObservableObject {
    static let shared = SocialReportStore()
    private static let file = SavedFile<[SocialReport]>("Social Reports.json", format: .json)
    @Published private(set) var reports: [SocialReport]
    private var sending = false

    private init() {
        reports = Self.file.value ?? []
    }

    func hides(_ person: SocialPerson) -> Bool {
        SocialReports.hides(person: person.id, in: reports)
    }

    func report(_ person: SocialPerson, subject: String, reason: SocialReport.Reason,
                title: String? = nil, artist: String? = nil) {
        let report = SocialReport(person: person.id, subject: subject, reason: reason, at: Date(),
                                  title: title, artist: artist)
        let next = SocialReports.adding(report, to: reports)
        guard next != reports else { return }
        withAnimation(.smooth) { reports = next }
        Self.file.save(next)
        Haptics.success()
        Toast.show("Reported. \(name: person.firstName) is hidden from your Social.", icon: "checkmark")
        Task { await send() }
    }

    func send() async {
        let service = CreateService.shared
        guard !sending, service.isSignedIn else { return }
        sending = true
        defer { sending = false }
        var sent: Set<String> = []
        for report in SocialReports.unsent(reports) {
            guard let call = SocialReports.call(for: report) else { continue }
            do {
                try await service.report(call)
                sent.insert(report.id)
            } catch {
                if error.isCancellation { break }
            }
        }
        guard !sent.isEmpty else { return }
        let next = SocialReports.marking(sent: sent, in: reports)
        reports = next
        Self.file.save(next)
    }
}

struct SocialReportMenu: View {
    let person: SocialPerson
    let subject: String
    var title: String?
    var artist: String?

    var body: some View {
        Menu {
            ForEach(SocialReport.Reason.allCases, id: \.self) { reason in
                Button(reason.title, menuIcon: icon(reason), role: .destructive) { report(reason) }
            }
        } label: {
            Label("Report", menuIcon: "exclamationmark.bubble")
        }
    }

    private func report(_ reason: SocialReport.Reason) {
        SocialReportStore.shared.report(person, subject: subject, reason: reason, title: title, artist: artist)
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
