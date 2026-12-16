import Foundation

enum PKCE {
    static func verifier(from bytes: [UInt8]) -> String {
        urlSafe(Data(bytes))
    }

    static func challenge(for verifier: String) -> String {
        urlSafe(Data(Hashing.sha256(Data(verifier.utf8))))
    }

    private static func urlSafe(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
