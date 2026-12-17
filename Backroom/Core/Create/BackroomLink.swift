import Foundation

enum BackroomLink {
    static let site = "joinbackroom.app"
    static let appScheme = "backroom"
    static let profileFolder = "u"
    static let songFolder = "s"
    private static let codeLength = 22
    private static let codeLetters = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_")

    static func profile(_ id: String) -> URL? {
        code(for: id).flatMap { URL(string: "https://\(site)/\(profileFolder)/\($0)") }
    }

    static func appProfile(code: String) -> URL? {
        id(fromCode: code) == nil ? nil : URL(string: "\(appScheme)://\(profileFolder)/\(code)")
    }

    static func text(_ url: URL) -> String {
        (url.host ?? "") + url.path
    }

    static func song(_ catalogID: String) -> URL? {
        isSongNumber(catalogID) ? URL(string: "https://\(site)/\(songFolder)/\(catalogID)") : nil
    }

    static func appSong(id: String) -> URL? {
        isSongNumber(id) ? URL(string: "\(appScheme)://\(songFolder)/\(id)") : nil
    }

    static func songID(from url: URL) -> String? {
        let parts = folders(of: url)
        guard parts.count == 2, parts[0].lowercased() == songFolder, isSongNumber(parts[1]) else { return nil }
        return parts[1]
    }

    private static func isSongNumber(_ text: String) -> Bool {
        (1...15).contains(text.count) && text.first != "0"
            && text.unicodeScalars.allSatisfy { ("0"..."9").contains($0) }
    }

    static func profileID(from url: URL) -> String? {
        let parts = folders(of: url)
        guard parts.count == 2, parts[0].lowercased() == profileFolder else { return nil }
        return id(fromCode: parts[1])
    }

    static func profileID(fromScanned text: String) -> String? {
        URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap(profileID(from:))
    }

    static func code(for id: String) -> String? {
        guard let uuid = UUID(uuidString: id) else { return nil }
        let bytes = withUnsafeBytes(of: uuid.uuid) { Data($0) }
        return bytes.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func id(fromCode code: String) -> String? {
        guard code.count == codeLength, code.allSatisfy(codeLetters.contains) else { return nil }
        let plain = code.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/") + "=="
        guard let data = Data(base64Encoded: plain), data.count == 16 else { return nil }
        let b = [UInt8](data)
        let uuid = UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7],
                               b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
        let id = uuid.uuidString.lowercased()
        return self.code(for: id) == code ? id : nil
    }

    private static func folders(of url: URL) -> [String] {
        let inside = url.pathComponents.filter { $0 != "/" }
        switch url.scheme?.lowercased() {
        case "https":
            guard let host = url.host?.lowercased(), host == site || host == "www." + site else { return [] }
            return inside
        case appScheme:
            guard let host = url.host, !host.isEmpty else { return [] }
            return [host.lowercased()] + inside
        default:
            return []
        }
    }
}
