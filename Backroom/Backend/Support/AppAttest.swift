import Foundation
#if canImport(DeviceCheck)
import DeviceCheck
#endif

@MainActor
enum AppAttest {
    private static let keyAccount = "appattest.key"
    private static var pool: [AppAttestRequest.Challenge] = []
    private static var refilling: Task<Void, Never>?
    private static var registering: Task<String?, Never>?
    private static var failedAt: Date?

    static func headers(path: String, body: Data?) async -> [String: String] {
        guard let purpose = AppAttestRequest.purpose(forPath: path, gated: CreateService.attestedFunctions) else { return [:] }
        #if DEBUG
        if let token = ProcessInfo.processInfo.environment["AMR_ATTEST_DEV"], !token.isEmpty {
            return [AppAttestRequest.devHeader: token]
        }
        #endif
        guard Device.supported, AppAttestRequest.mayAsk(lastFailure: failedAt, now: Date()) else { return [:] }
        guard let keyID = await key(), let challenge = await challenge() else {
            failedAt = Date()
            return [:]
        }
        failedAt = nil
        let clientData = AppAttestRequest.assertClientData(purpose: purpose, challenge: challenge, body: body ?? Data())
        switch await Device.assertion(keyID: keyID, clientDataHash: AppAttestRequest.clientDataHash(clientData)) {
        case .made(let assertion):
            return [
                AppAttestRequest.keyHeader: keyID,
                AppAttestRequest.challengeHeader: challenge,
                AppAttestRequest.assertionHeader: assertion.base64EncodedString(),
            ]
        case .keyGone:
            forgetKey()
            return [:]
        case .failed:
            return [:]
        }
    }

    static func forgetKey() {
        KeychainStore.rawDelete(account: keyAccount)
    }

    private static func key() async -> String? {
        if let saved = KeychainStore.rawRead(account: keyAccount) { return saved }
        if let registering { return await registering.value }
        let task = Task { await register() }
        registering = task
        let keyID = await task.value
        registering = nil
        return keyID
    }

    private static func register() async -> String? {
        guard let keyID = await Device.newKey(),
              let reply = try? await CreateService.shared.appAttest(["op": "challenge", "purpose": "attest"]),
              let challenge = AppAttestRequest.challenges(from: reply, at: Date()).first?.text,
              let attestation = await Device.attestation(
                  keyID: keyID,
                  clientDataHash: AppAttestRequest.clientDataHash(AppAttestRequest.attestClientData(challenge: challenge))
              ) else { return nil }
        let body: [String: Any] = [
            "op": "register", "key_id": keyID, "challenge": challenge,
            "attestation": attestation.base64EncodedString(),
        ]
        guard (try? await CreateService.shared.appAttest(body)) != nil else { return nil }
        KeychainStore.rawSave(keyID, account: keyAccount)
        return KeychainStore.rawRead(account: keyAccount) == keyID ? keyID : nil
    }

    private static func challenge() async -> String? {
        pool = AppAttestRequest.usable(pool, at: Date())
        if pool.isEmpty { await refill() }
        guard !pool.isEmpty else { return nil }
        let next = pool.removeFirst()
        if pool.count < 2 { Task { await refill() } }
        return next.text
    }

    private static func refill() async {
        if let refilling { return await refilling.value }
        let task = Task {
            let body: [String: Any] = ["op": "challenge", "purpose": "assert", "count": AppAttestRequest.mostChallenges]
            if let reply = try? await CreateService.shared.appAttest(body) {
                pool += AppAttestRequest.challenges(from: reply, at: Date())
            }
        }
        refilling = task
        await task.value
        refilling = nil
    }

    private enum Made: Sendable {
        case made(Data)
        case keyGone
        case failed
    }

    private enum Device {
        static var supported: Bool {
            #if canImport(DeviceCheck) && !targetEnvironment(simulator)
            DCAppAttestService.shared.isSupported
            #else
            false
            #endif
        }

        nonisolated static func newKey() async -> String? {
            #if canImport(DeviceCheck)
            try? await DCAppAttestService.shared.generateKey()
            #else
            nil
            #endif
        }

        nonisolated static func attestation(keyID: String, clientDataHash: Data) async -> Data? {
            #if canImport(DeviceCheck)
            try? await DCAppAttestService.shared.attestKey(keyID, clientDataHash: clientDataHash)
            #else
            nil
            #endif
        }

        nonisolated static func assertion(keyID: String, clientDataHash: Data) async -> Made {
            #if canImport(DeviceCheck)
            do {
                return .made(try await DCAppAttestService.shared.generateAssertion(keyID, clientDataHash: clientDataHash))
            } catch let error as DCError where error.code == .invalidKey {
                return .keyGone
            } catch {
                return .failed
            }
            #else
            .failed
            #endif
        }
    }
}
