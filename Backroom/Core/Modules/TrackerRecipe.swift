import Foundation

struct TrackerRecipe: Codable, Equatable, Sendable {
    struct Artists: Codable, Equatable, Sendable {
        var url: String = ""
        var format: String?
        var list: String?
        var name: String?
        var id: String?
        var image: String?
        var credit: String?

        init(url: String = "", format: String? = nil, list: String? = nil, name: String? = nil,
             id: String? = nil, image: String? = nil, credit: String? = nil) {
            (self.url, self.format, self.list, self.name, self.id, self.image, self.credit) = (url, format, list, name, id, image, credit)
        }

        init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.init(url: try c.decodeIfPresent(String.self, forKey: .url) ?? "",
                      format: try c.decodeIfPresent(String.self, forKey: .format),
                      list: try c.decodeIfPresent(String.self, forKey: .list),
                      name: try c.decodeIfPresent(String.self, forKey: .name),
                      id: try c.decodeIfPresent(String.self, forKey: .id),
                      image: try c.decodeIfPresent(String.self, forKey: .image),
                      credit: try c.decodeIfPresent(String.self, forKey: .credit))
        }
    }

    struct Era: Codable, Equatable, Sendable {
        var name: String?
        var tracks: String?
        var description: String?
        var image: String?
        var color: String?
        var timeline: String?
    }

    struct Track: Codable, Equatable, Sendable {
        var name: String?
        var era: String?
        var notes: String?
        var length: String?
        var fileDate: String?
        var leakDate: String?
        var availableLength: String?
        var quality: String?
        var type: String?
        var image: String?
        var links: String?
        var link: String?
    }

    struct Tracker: Codable, Equatable, Sendable {
        var url: String = ""
        var format: String?
        var title: String?
        var eras: String?
        var tracks: String?
        var era: Era?
        var track: Track?

        init(url: String = "", format: String? = nil, title: String? = nil, eras: String? = nil,
             tracks: String? = nil, era: Era? = nil, track: Track? = nil) {
            (self.url, self.format, self.title, self.eras, self.tracks, self.era, self.track) = (url, format, title, eras, tracks, era, track)
        }

        init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.init(url: try c.decodeIfPresent(String.self, forKey: .url) ?? "",
                      format: try c.decodeIfPresent(String.self, forKey: .format),
                      title: try c.decodeIfPresent(String.self, forKey: .title),
                      eras: try c.decodeIfPresent(String.self, forKey: .eras),
                      tracks: try c.decodeIfPresent(String.self, forKey: .tracks),
                      era: try c.decodeIfPresent(Era.self, forKey: .era),
                      track: try c.decodeIfPresent(Track.self, forKey: .track))
        }
    }

    struct LinkRule: Codable, Equatable, Sendable {
        var match: String = ""
        var play: String = ""

        init(match: String = "", play: String = "") {
            (self.match, self.play) = (match, play)
        }

        init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.init(match: try c.decodeIfPresent(String.self, forKey: .match) ?? "",
                      play: try c.decodeIfPresent(String.self, forKey: .play) ?? "")
        }
    }

    struct Problem: Equatable, Sendable {
        let path: String
        let message: String

        var line: String { "\(path): \(message)" }
    }

    var id: String = ""
    var name: String = ""
    var version: String?
    var author: String?
    var description: String?
    var hosts: [String] = []
    var artists: Artists?
    var tracker = Tracker()
    var links: [LinkRule]?

    init(id: String = "", name: String = "", version: String? = nil, author: String? = nil, description: String? = nil,
         hosts: [String] = [], artists: Artists? = nil, tracker: Tracker = Tracker(), links: [LinkRule]? = nil) {
        (self.id, self.name, self.version, self.author, self.description) = (id, name, version, author, description)
        (self.hosts, self.artists, self.tracker, self.links) = (hosts, artists, tracker, links)
    }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(id: try c.decodeIfPresent(String.self, forKey: .id) ?? "",
                  name: try c.decodeIfPresent(String.self, forKey: .name) ?? "",
                  version: try c.decodeIfPresent(String.self, forKey: .version),
                  author: try c.decodeIfPresent(String.self, forKey: .author),
                  description: try c.decodeIfPresent(String.self, forKey: .description),
                  hosts: try c.decodeIfPresent([String].self, forKey: .hosts) ?? [],
                  artists: try c.decodeIfPresent(Artists.self, forKey: .artists),
                  tracker: try c.decodeIfPresent(Tracker.self, forKey: .tracker) ?? Tracker(),
                  links: try c.decodeIfPresent([LinkRule].self, forKey: .links))
    }

    static let formats = ["json", "csv"]
    static let addressFolder = "https://built.backroom.invalid/"
    static let linkScheme = "backroom"
    static let linkHost = "tracker-recipe"

    static func reading(_ json: String) throws -> TrackerRecipe {
        try JSONDecoder().decode(TrackerRecipe.self, from: Data(json.utf8))
    }

    static func readingProblem(_ json: String) -> String? {
        do {
            _ = try reading(json)
            return nil
        } catch DecodingError.typeMismatch(_, let context), DecodingError.valueNotFound(_, let context) {
            return "\(place(context.codingPath)): has the wrong kind of value."
        } catch DecodingError.keyNotFound(let key, let context) {
            return "\(place(context.codingPath + [key])): is missing."
        } catch {
            return "It isn't JSON a recipe can be read from (check commas, quotes and brackets)."
        }
    }

    private static func place(_ path: [any CodingKey]) -> String {
        path.isEmpty ? "recipe" : path.map { $0.intValue.map { "[\($0)]" } ?? $0.stringValue }.joined(separator: ".")
    }

    var json: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return (try? encoder.encode(self)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
    }

    var address: URL? {
        URL(string: Self.addressFolder + id + ".js")
    }

    static func isBuilt(_ url: URL) -> Bool {
        url.absoluteString.hasPrefix(addressFolder)
    }

    var problems: [Problem] {
        var found: [Problem] = []
        func add(_ path: String, _ message: String) { found.append(Problem(path: path, message: message)) }
        let taken = Set(DefaultModules.everything.map(\.id))
        if id.range(of: #"^[a-z0-9][a-z0-9-]{1,39}$"#, options: .regularExpression) == nil {
            add("id", "use 2 to 40 lowercase letters, digits and dashes, like \"mytracker\".")
        } else if taken.contains(id) {
            add("id", "\"\(id)\" is a Backroom module's name. Pick another.")
        }
        if name.trimmingCharacters(in: .whitespaces).isEmpty { add("name", "give the module the name people will see.") }
        let named = hosts.compactMap(ModuleHosts.name)
        if hosts.isEmpty { add("hosts", "list every server the module reads, like \"api.mytracker.net\".") }
        for (index, host) in hosts.enumerated() where ModuleHosts.name(host) == nil {
            add("hosts[\(index)]", "\"\(host)\" isn't a server name. Write only the name, like \"api.mytracker.net\", with no https:// or path.")
        }
        check(address: tracker.url, at: "tracker.url", hosts: named, add: add)
        if let format = tracker.format, !Self.formats.contains(format) {
            add("tracker.format", "use \"json\" or \"csv\".")
        }
        if tracker.format != "csv", tracker.eras == nil, tracker.tracks == nil {
            add("tracker", "say where the songs are: \"eras\" (a list of eras, each with its songs) or \"tracks\" (one list of songs; \"\" for the whole answer).")
        }
        if let artists {
            check(address: artists.url, at: "artists.url", hosts: named, add: add)
            if let format = artists.format, !Self.formats.contains(format) { add("artists.format", "use \"json\" or \"csv\".") }
            if !tracker.url.contains("{id}") {
                add("tracker.url", "put {id} where the artist's id goes, so each artist opens their own tracker.")
            }
        }
        for (index, rule) in (links ?? []).enumerated() {
            if (try? NSRegularExpression(pattern: rule.match)) == nil || rule.match.isEmpty {
                add("links[\(index)].match", "isn't a pattern that can be read.")
            }
            if rule.play != "{0}" {
                let filled = rule.play.replacingOccurrences(of: #"\{\d\}"#, with: "x", options: .regularExpression)
                if !Self.onServers(filled, hosts: named) {
                    add("links[\(index)].play", "must be an https address on one of the module's servers, with {1}, {2}... for the parts the pattern found, or \"{0}\" for the link itself.")
                }
            }
        }
        return found
    }

    private func check(address: String, at path: String, hosts: [String], add: (String, String) -> Void) {
        if address.isEmpty { add(path, "is missing."); return }
        let filled = address.replacingOccurrences(of: "{id}", with: "x")
        guard let url = URL(string: filled), url.scheme == "https" else {
            add(path, "must be a full https address.")
            return
        }
        if !ModuleHosts.allows(url, hosts: hosts) {
            add(path, "its server \(url.host ?? "") must be in hosts.")
        }
    }

    private static func onServers(_ address: String, hosts: [String]) -> Bool {
        guard let url = URL(string: address), url.scheme == "https" else { return false }
        return ModuleHosts.allows(url, hosts: hosts)
    }

    var script: String? {
        guard problems.isEmpty else { return nil }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        guard let data = try? encoder.encode(self), var recipe = String(data: data, encoding: .utf8) else { return nil }
        recipe = recipe.replacingOccurrences(of: "\u{2028}", with: "\\u2028").replacingOccurrences(of: "\u{2029}", with: "\\u2029")
        let exports = [
            "id: RECIPE.id", "name: RECIPE.name", "version: RECIPE.version || '1.0.0'", "type: 'TRACKER'",
            "author: RECIPE.author || null", "hosts: RECIPE.hosts",
            "description: RECIPE.description || 'Made in Backroom from a tracker recipe.'",
            "recipe: RECIPE", "readTracker: readTracker", "resolveLinks: resolveLinks",
        ] + (artists == nil ? [] : ["getArtists: getArtists"])
        return """
        /* @8spine-meta
         * type: TRACKER
         * category: modules
         */
        const RECIPE = \(recipe);
        \(TrackerRecipeRuntime.code)
        return {
            \(exports.joined(separator: ",\n    ")),
        };
        """
    }

    var handOff: URL? {
        guard let data = json.data(using: .utf8) else { return nil }
        var parts = URLComponents()
        parts.scheme = Self.linkScheme
        parts.host = Self.linkHost
        parts.queryItems = [URLQueryItem(name: "r", value: Self.base64URL(data))]
        return parts.url
    }

    static func handedOff(_ url: URL) -> String? {
        guard url.scheme == linkScheme, url.host == linkHost,
              let value = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "r" })?.value,
              let data = fromBase64URL(value), data.count <= 200_000 else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func fromReply(_ reply: String) -> String? {
        if let range = reply.range(of: #"backroom://tracker-recipe\?r=[A-Za-z0-9_\-]+"#, options: .regularExpression),
           let url = URL(string: String(reply[range])), let json = handedOff(url) {
            return json
        }
        guard let start = reply.firstIndex(of: "{"), let end = reply.lastIndex(of: "}"), start < end else { return nil }
        return String(reply[start...end])
    }

    private static func base64URL(_ data: Data) -> String {
        data.base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static func fromBase64URL(_ text: String) -> Data? {
        var plain = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while plain.count % 4 != 0 { plain += "=" }
        return Data(base64Encoded: plain)
    }
}
