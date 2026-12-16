import Foundation

struct CrashFrame: Codable, Equatable, Sendable {
    var image: String
    var offset: Int?
}

struct CrashReport: Codable, Equatable, Sendable {
    var kind: String
    var appVersion: String
    var appBuild: String
    var osVersion: String
    var device: String
    var arch: String?
    var exceptionType: Int?
    var exceptionCode: Int?
    var signal: Int?
    var exceptionName: String?
    var termination: String?
    var hangMs: Int?
    var frames: [CrashFrame]
}

enum CrashScrub {
    static let maxFrames = 64
    static let maxBytes = 16_000
    static let maxText = 300

    static func reports(fromPayload data: Data, ownImages: Set<String>) -> [CrashReport] {
        guard let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return [] }
        let crashes = (root["crashDiagnostics"] as? [[String: Any]] ?? []).compactMap {
            report($0, kind: "crash", ownImages: ownImages)
        }
        let hangs = (root["hangDiagnostics"] as? [[String: Any]] ?? []).compactMap {
            report($0, kind: "hang", ownImages: ownImages)
        }
        return crashes + hangs
    }

    static func report(_ diagnostic: [String: Any], kind: String, ownImages: Set<String>) -> CrashReport? {
        let meta = diagnostic["diagnosticMetaData"] as? [String: Any] ?? [:]
        let reason = meta["exceptionReason"] as? [String: Any]
        let tree = diagnostic["callStackTree"] as? [String: Any]
        let report = CrashReport(
            kind: kind,
            appVersion: version(meta["appVersion"] as? String),
            appBuild: version(meta["appBuildVersion"] as? String),
            osVersion: osVersion(meta["osVersion"] as? String),
            device: device(meta["deviceType"] as? String),
            arch: word(meta["platformArchitecture"] as? String, allowed: "_", limit: 16),
            exceptionType: number(meta["exceptionType"]),
            exceptionCode: number(meta["exceptionCode"]),
            signal: number(meta["signal"]),
            exceptionName: word(reason?["exceptionName"] as? String, allowed: "_.", limit: 64),
            termination: (meta["terminationReason"] as? String).flatMap(safeText),
            hangMs: kind == "hang" ? (meta["hangDuration"] as? String).flatMap(milliseconds) : nil,
            frames: frames(tree, ownImages: ownImages))
        return fitted(report)
    }

    static func frames(_ tree: [String: Any]?, ownImages: Set<String>) -> [CrashFrame] {
        let stacks = tree?["callStacks"] as? [[String: Any]] ?? []
        guard let stack = stacks.first(where: { $0["threadAttributed"] as? Bool == true }) ?? stacks.first else { return [] }
        var out: [CrashFrame] = []
        var waiting = Array((stack["callStackRootFrames"] as? [[String: Any]] ?? []).reversed())
        while let frame = waiting.popLast(), out.count < maxFrames {
            let image = imageName(frame["binaryName"] as? String)
            let offset: Int? = ownImages.contains(image) ? number(frame["offsetIntoBinaryTextSegment"]).flatMap {
                (0...4_294_967_295).contains($0) ? $0 : nil
            } : nil
            out.append(CrashFrame(image: image, offset: offset))
            waiting.append(contentsOf: (frame["subFrames"] as? [[String: Any]] ?? []).reversed())
        }
        return out
    }

    static func imageName(_ name: String?) -> String {
        guard let name, !name.isEmpty, name.count <= 64,
              name.unicodeScalars.allSatisfy({ isASCIIAlnum($0) || "_.+-".unicodeScalars.contains($0) })
        else { return "unknown" }
        return name
    }

    static func device(_ model: String?) -> String {
        guard let model, model.range(of: "^[A-Za-z]{1,16}[0-9]{1,3}(,[0-9]{1,3})?$", options: .regularExpression) != nil
        else { return "Unknown" }
        return String(model.prefix { $0 != "," })
    }

    static func version(_ text: String?) -> String {
        word(text, allowed: ".-", limit: 24) ?? "unknown"
    }

    static func osVersion(_ text: String?) -> String {
        let kept = String(String.UnicodeScalarView((text ?? "").unicodeScalars.filter {
            isASCIIAlnum($0) || ".() -".unicodeScalars.contains($0)
        })).trimmingCharacters(in: .whitespaces)
        let cut = String(kept.prefix(48)).trimmingCharacters(in: .whitespaces)
        return cut.isEmpty ? "unknown" : cut
    }

    static func milliseconds(_ text: String) -> Int? {
        let lowered = text.lowercased().replacingOccurrences(of: ",", with: "")
        guard let range = lowered.range(of: "[0-9]+(\\.[0-9]+)?", options: .regularExpression),
              let value = Double(lowered[range]) else { return nil }
        let unit = lowered[range.upperBound...].trimmingCharacters(in: .whitespaces)
        let scale: Double = unit.hasPrefix("ms") ? 1 : unit.hasPrefix("min") ? 60_000 : 1000
        let ms = value * scale
        guard ms.isFinite, ms >= 0 else { return nil }
        return Int(min(ms, 3_600_000))
    }

    private static let replacements: [(String, String)] = [
        ("\\s+", " "),
        ("[A-Za-z][A-Za-z0-9+.-]*://[^\\s]*", "<url>"),
        ("[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}", "<email>"),
        ("[^\\s]*@[^\\s]+", "<email>"),
        ("[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}", "<uuid>"),
        ("(~|\\.{1,2})?/.*$", "<path>"),
        ("\\b[0-9]{1,3}(\\.[0-9]{1,3}){3}\\b", "<ip>"),
        ("\\b[0-9A-Fa-f]{0,4}(:[0-9A-Fa-f]{0,4}){2,7}\\b", "<ip>"),
        ("\"[^\"]*\"|'[^']*'|“[^”]*”|‘[^’]*’", "<text>"),
        ("\\b0x[0-9A-Fa-f]{9,}\\b", "<address>"),
        ("[A-Za-z0-9_+/=-]{33,}", "<token>"),
        ("(?=[A-Za-z0-9_+/=-]*[0-9])(?=[A-Za-z0-9_+/=-]*[A-Za-z])[A-Za-z0-9_+/=-]{16,}", "<token>"),
        ("\\b[0-9]{6,}\\b", "<n>"),
    ]

    static func text(_ raw: String) -> String {
        var out = raw
        for (pattern, placeholder) in replacements {
            out = out.replacingOccurrences(of: pattern, with: placeholder, options: .regularExpression)
        }
        return out.trimmingCharacters(in: .whitespaces)
    }

    static func safeText(_ raw: String) -> String? {
        let scrubbed = String(text(raw).prefix(maxText)).trimmingCharacters(in: .whitespaces)
        guard !scrubbed.isEmpty, serverTakes(scrubbed) else { return nil }
        return scrubbed
    }

    static func serverTakes(_ text: String) -> Bool {
        let refused = [
            "[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}",
            "[^ ]@[^ ]+\\.[A-Za-z]",
            "[A-Za-z][A-Za-z0-9+.-]*://",
            "(^|[^0-9.])[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}($|[^0-9.])",
            "/(var|private|Users|Library|mobile|Containers|Application)/",
            "[A-Za-z0-9_-]{33,}",
        ]
        return text.count <= maxText && !refused.contains { text.range(of: $0, options: .regularExpression) != nil }
    }

    static func encoded(_ report: CrashReport) -> Data? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return try? encoder.encode(report)
    }

    static func fitted(_ report: CrashReport) -> CrashReport? {
        var report = report
        while let data = encoded(report), data.count > maxBytes {
            guard !report.frames.isEmpty else { return nil }
            report.frames.removeLast(max(1, report.frames.count / 4))
        }
        return encoded(report) == nil ? nil : report
    }

    private static func word(_ text: String?, allowed: String, limit: Int) -> String? {
        guard let text, !text.isEmpty, text.count <= limit,
              text.unicodeScalars.allSatisfy({ isASCIIAlnum($0) || allowed.unicodeScalars.contains($0) })
        else { return nil }
        return text
    }

    private static func isASCIIAlnum(_ scalar: Unicode.Scalar) -> Bool {
        ("a"..."z").contains(scalar) || ("A"..."Z").contains(scalar) || ("0"..."9").contains(scalar)
    }

    private static func number(_ value: Any?) -> Int? {
        switch value {
        case let int as Int: return int
        case let number as NSNumber: return Int(exactly: number.doubleValue)
        case let text as String: return Int(text)
        default: return nil
        }
    }
}

struct CrashLetter: Codable, Equatable, Sendable {
    var made: Date
    var tries: Int
    var report: CrashReport
}

enum CrashOutbox {
    static let kept = 20
    static let maxAge: TimeInterval = 30 * 86_400
    static let maxTries = 8
    static let perTurn = 5

    static func adding(_ new: [CrashReport], to pending: [CrashLetter], now: Date) -> [CrashLetter] {
        var out = fresh(pending, now: now)
        for report in new where !out.contains(where: { $0.report == report }) {
            out.append(CrashLetter(made: now, tries: 0, report: report))
        }
        return Array(out.suffix(kept))
    }

    static func fresh(_ pending: [CrashLetter], now: Date) -> [CrashLetter] {
        pending.filter { now.timeIntervalSince($0.made) < maxAge && $0.tries < maxTries }
    }

    static func after(_ letter: CrashLetter, status: Int?) -> CrashLetter? {
        guard let status else { return retried(letter) }
        if (200..<300).contains(status) { return nil }
        if status == 429 || status >= 500 || status == 401 || status == 404 { return retried(letter) }
        return nil
    }

    private static func retried(_ letter: CrashLetter) -> CrashLetter? {
        var letter = letter
        letter.tries += 1
        return letter.tries < maxTries ? letter : nil
    }
}
