import Foundation
import TrackerKit

enum ModuleTracker {
    static func json(_ reply: Any?) -> Data? {
        switch reply {
        case let text as String:
            let data = Data(text.utf8)
            return (try? JSONSerialization.jsonObject(with: data)) is [String: Any] ? data : nil
        case let fields as [String: Any]:
            return JSONSerialization.isValidJSONObject(fields) ? try? JSONSerialization.data(withJSONObject: fields) : nil
        default:
            return nil
        }
    }

    static func artists(_ reply: Any?) -> [Artist] {
        (reply as? [Any] ?? []).compactMap { entry in
            guard let fields = entry as? [String: Any],
                  let name = text(fields["name"]),
                  let id = text(fields["id"]) ?? text(fields["sheetId"]) ?? text(fields["source"]) else { return nil }
            return Artist(name: name, sheetId: id, credit: text(fields["credit"]),
                          linksWork: number(fields["linksWork"]), updated: number(fields["updated"]),
                          isBest: fields["best"] as? Bool ?? false,
                          imageURL: text(fields["image"]).flatMap { $0.hasPrefix("https://") ? $0 : nil })
        }
    }

    private static func text(_ value: Any?) -> String? {
        let text = (value as? String ?? (value as? NSNumber)?.stringValue)?.trimmingCharacters(in: .whitespacesAndNewlines)
        return text?.isEmpty == false ? text : nil
    }

    private static func number(_ value: Any?) -> Int {
        (value as? NSNumber)?.intValue ?? 0
    }
}
