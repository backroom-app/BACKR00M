import Foundation

/// Build-time secrets, read from Info.plist placeholders (see `Info.plist`).
/// Nothing sensitive is ever hard-coded here; empty strings mean "not
/// configured" and the app must keep working in that state.
enum AppSecrets {
    static let lastFMAPIKey: String? = Self.value("LASTFM_API_KEY")
    static let lastFMAPISecret: String? = Self.value("LASTFM_API_SECRET")

    static var hasLastFMCredentials: Bool {
        !(lastFMAPIKey?.isEmpty ?? true) && !(lastFMAPISecret?.isEmpty ?? true)
    }

    private static func value(_ key: String) -> String? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              !raw.isEmpty else { return nil }
        return raw
    }
}
