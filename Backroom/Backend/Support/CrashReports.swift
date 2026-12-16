import Foundation
import MetricKit

enum CrashReports {
    static let settingKey = "AMRShareCrashReports"
    static let endpoint = URL(string: "https://vijczwrpucywnpjxfoex.supabase.co/rest/v1/rpc/submit_crash_report")!
    static let publishableKey = "sb_publishable_ewKOm3nu2vOjjPqr2zwmZg_lqT7ieyb"

    static var allowed: Bool {
        FileDefaults.shared.object(forKey: settingKey) as? Bool ?? true
    }

    @MainActor private static let listener = CrashListener()

    @MainActor
    static func start() {
        MXMetricManager.shared.add(listener)
        Work.later(.utility) { await CrashOutboxFile.shared.send() }
    }

    static func received(_ payloads: [MXDiagnosticPayload]) {
        guard allowed else { return }
        let raw = payloads.map { $0.jsonRepresentation() }
        guard !raw.isEmpty else { return }
        let own: Set<String> = [Bundle.main.object(forInfoDictionaryKey: "CFBundleExecutable") as? String ?? "Backroom"]
        Work.later(.utility) {
            let names = await RedactionNames.current()
            let reports = raw.flatMap { CrashScrub.reports(fromPayload: $0, ownImages: own, names: names) }
            guard !reports.isEmpty else { return }
            await CrashOutboxFile.shared.add(reports)
            await CrashOutboxFile.shared.send()
        }
    }

    static func switched(_ on: Bool) {
        Work.later(.utility) {
            if on {
                await CrashOutboxFile.shared.send()
            } else {
                await CrashOutboxFile.shared.clear()
            }
        }
    }
}

private final class CrashListener: NSObject, MXMetricManagerSubscriber {
    nonisolated func didReceive(_ payloads: [MXDiagnosticPayload]) {
        CrashReports.received(payloads)
    }
}

actor CrashOutboxFile {
    static let shared = CrashOutboxFile()

    private let file: URL
    private let session: URLSession
    private var sending = false

    private init() {
        let fm = FileManager.default
        var folder = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Crash Reports", isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? folder.setResourceValues(values)
        file = folder.appendingPathComponent("Outbox.json")
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        configuration.timeoutIntervalForRequest = 30
        configuration.waitsForConnectivity = false
        session = URLSession(configuration: configuration)
    }

    func add(_ reports: [CrashReport]) {
        guard CrashReports.allowed else { return }
        save(CrashOutbox.adding(reports, to: load(), now: Date()))
    }

    func clear() {
        try? FileManager.default.removeItem(at: file)
    }

    func send() async {
        guard !sending else { return }
        sending = true
        defer { sending = false }
        let found = load()
        var pending = CrashOutbox.fresh(found, now: Date())
        var index = 0
        var tried = 0
        while index < pending.count, tried < CrashOutbox.perTurn {
            guard CrashReports.allowed else { clear(); return }
            tried += 1
            let letter = pending[index]
            let status = await post(letter.report)
            if let kept = CrashOutbox.after(letter, status: status) {
                pending[index] = kept
                index += 1
            } else {
                pending.remove(at: index)
            }
            if status == nil { break }
        }
        guard CrashReports.allowed else { clear(); return }
        let arrived = load().filter { !found.contains($0) }
        save(Array((pending + arrived).suffix(CrashOutbox.kept)))
    }

    private func post(_ report: CrashReport) async -> Int? {
        guard let body = CrashScrub.encoded(report) else { return 400 }
        let wrapped = Data("{\"p\":".utf8) + body + Data("}".utf8)
        var request = URLRequest(url: CrashReports.endpoint)
        request.httpMethod = "POST"
        request.httpBody = wrapped
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(CrashReports.publishableKey, forHTTPHeaderField: "apikey")
        request.httpShouldHandleCookies = false
        NetworkActivity.note(request.url, "Crash reports")
        do {
            let (_, response) = try await session.data(for: request)
            return (response as? HTTPURLResponse)?.statusCode
        } catch {
            return nil
        }
    }

    private func load() -> [CrashLetter] {
        guard let data = try? Data(contentsOf: file) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return (try? decoder.decode([CrashLetter].self, from: data)) ?? []
    }

    private func save(_ letters: [CrashLetter]) {
        guard !letters.isEmpty else { clear(); return }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        guard let data = try? encoder.encode(letters) else { return }
        try? data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}
