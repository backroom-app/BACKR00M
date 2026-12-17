import Foundation

extension CreateService {
    static let pkceLinks = true

    func linkBody(_ body: [String: Any]) -> [String: Any] {
        guard Self.pkceLinks else { return body }
        let verifier = PKCE.verifier(from: (0..<32).map { _ in UInt8.random(in: .min ... .max) })
        KeychainStore.rawSave(verifier, account: key.linkVerifier)
        return body.merging(["code_challenge": PKCE.challenge(for: verifier), "code_challenge_method": "s256"]) { $1 }
    }

    func takeLinkVerifier() -> String? {
        defer { KeychainStore.rawDelete(account: key.linkVerifier) }
        return KeychainStore.rawRead(account: key.linkVerifier)
    }

    func noteLinkRequested(for email: String, at time: Date = Date(), recovery: Bool = false) {
        KeychainStore.rawSave("\(time.timeIntervalSince1970)\n\(email)" + (recovery ? "\nrecovery" : ""), account: key.linkRequest)
    }

    func takeLinkRequest() -> String? {
        defer { KeychainStore.rawDelete(account: key.linkRequest) }
        return pendingLinkRequest()
    }

    func pendingLinkRequest() -> String? {
        guard let raw = KeychainStore.rawRead(account: key.linkRequest) else { return nil }
        let parts = raw.split(separator: "\n", maxSplits: 2).map(String.init)
        guard parts.count >= 2, let asked = TimeInterval(parts[0]),
              (0..<Self.linkRequestLife).contains(Date().timeIntervalSince1970 - asked) else { return nil }
        return parts[1]
    }

    func pendingLinkIsRecovery() -> Bool {
        KeychainStore.rawRead(account: key.linkRequest)?.split(separator: "\n", maxSplits: 2).dropFirst(2).first == "recovery"
    }

    func exchange(code: String?, tokensInLink: Bool, recovery linkSaysRecovery: Bool) -> Task<Void, Never>? {
        guard let code, !tokensInLink else {
            callbackError = Self.brokenLink
            return nil
        }
        let recovery = linkSaysRecovery || pendingLinkIsRecovery()
        guard let requested = takeLinkRequest(), let verifier = takeLinkVerifier() else { return nil }
        let changes = sessionChanges
        return Task {
            do {
                let data = try await self.call("auth/v1/token?grant_type=pkce",
                                               body: ["auth_code": code, "code_verifier": verifier], auth: false)
                guard self.session == nil, self.sessionChanges == changes else { return }
                try self.store(tokenResponse: data, email: requested)
                if recovery { self.needsNewPassword = true }
            } catch {
                self.callbackError = Self.brokenLink
            }
        }
    }
}
