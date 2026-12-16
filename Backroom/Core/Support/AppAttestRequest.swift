import Foundation

enum AppAttestRequest {
    static let version = "backroom-app-attest-v1"
    static let keyHeader = "x-backroom-attest-key"
    static let challengeHeader = "x-backroom-attest-challenge"
    static let assertionHeader = "x-backroom-attest-assertion"
    static let devHeader = "x-backroom-attest-dev"
    static let functionPath = "functions/v1/app-attest"
    static let mostChallenges = 8
    static let challengeLife: TimeInterval = 600
    static let challengeMargin: TimeInterval = 60
    static let quietAfterFailure: TimeInterval = 600

    static func mayAsk(lastFailure: Date?, now: Date) -> Bool {
        guard let lastFailure else { return true }
        return now.timeIntervalSince(lastFailure) >= quietAfterFailure || now < lastFailure
    }

    static let functionPrefix = "functions/v1/"

    static func purpose(forPath path: String, gated: Set<String>) -> String? {
        guard path.hasPrefix(functionPrefix) else { return nil }
        let name = String(path.dropFirst(functionPrefix.count))
        return gated.contains(name) ? name : nil
    }

    static func validChallenge(_ text: String) -> Bool {
        text.utf8.count == 43 && text.utf8.allSatisfy { challengeLetters.contains($0) }
    }

    private static let challengeLetters = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".utf8)

    static func attestClientData(challenge: String) -> Data {
        Data("\(version)\nattest\n\(challenge)".utf8)
    }

    static func assertClientData(purpose: String, challenge: String, body: Data) -> Data {
        Data("\(version)\nassert\n\(purpose)\n\(challenge)\n\(Hashing.sha256Hex(body))".utf8)
    }

    static func clientDataHash(_ clientData: Data) -> Data {
        Data(Hashing.sha256(clientData))
    }

    enum Answer: String, Equatable, Sendable {
        case register, retry, required
    }

    static func answer(status: Int, body: Data) -> Answer? {
        guard status == 403 || status == 503,
              let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
              let word = object["attest"] as? String else { return nil }
        return Answer(rawValue: word)
    }

    struct Challenge: Equatable, Sendable {
        let text: String
        let until: Date
    }

    static func challenges(from body: Data, at now: Date) -> [Challenge] {
        guard let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
              let list = object["challenges"] as? [String] else { return [] }
        let life = min((object["expires_in"] as? Double) ?? challengeLife, challengeLife)
        let until = now.addingTimeInterval(life - challengeMargin)
        return list.filter(validChallenge).prefix(mostChallenges).map { Challenge(text: $0, until: until) }
    }

    static func usable(_ pool: [Challenge], at now: Date) -> [Challenge] {
        pool.filter { $0.until > now }
    }
}
