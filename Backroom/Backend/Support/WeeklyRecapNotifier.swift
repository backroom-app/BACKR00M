import Foundation
import UserNotifications

enum WeeklyRecapNotifier {
    static let pastFile = SavedFile<[PastRecap]>(
        url: DatabaseStore.folder.appendingPathComponent("Past Recaps.json"),
        backupURL: AppDataRegistry.backupURL("Past Recaps.json"),
        format: .json)

    static var past: [PastRecap] { pastFile.value ?? [] }

    static func remember(_ recap: PastRecap) {
        pastFile.update(default: []) { $0 = PastRecaps.adding(recap, to: $0) }
        Task { @MainActor in await sync() }
    }

    @MainActor static func sync() async {
        let service = CreateService.shared
        guard service.isSignedIn, let remote = try? await service.pastRecaps() else { return }
        let local = past
        try? await service.savePastRecaps(PastRecaps.unsent(local, remote: remote))
        let merged = PastRecaps.merged(local, remote)
        if merged != local { pastFile.save(merged) }
    }

    static func schedule(started: Date) async {
        let center = UNUserNotificationCenter.current()
        guard let notice = WeeklyRecapNotice.plan(started: started, now: Date()) else { return }
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            guard (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) == true else { return }
        } else if settings.authorizationStatus == .denied {
            return
        }
        let pending = await center.pendingNotificationRequests()
        let stale = pending.map(\.identifier).filter { $0.hasPrefix(WeeklyRecapNotice.prefix) && $0 != notice.id }
        center.removePendingNotificationRequests(withIdentifiers: stale)
        guard !pending.contains(where: { $0.identifier == notice.id }) else { return }
        let content = UNMutableNotificationContent()
        content.title = notice.title
        content.body = notice.body
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notice.fireAt)
        let request = UNNotificationRequest(identifier: notice.id, content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        try? await center.add(request)
    }
}
