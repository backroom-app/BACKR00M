import Foundation

enum WorkSafeWords {
    static let version = 1

    enum Kind: String, CaseIterable, Sendable {
        case profanity, slur, sexual, drugs, violence
    }

    static let roots: [String: Kind] = [
        "fuck": .profanity, "shit": .profanity, "bitch": .profanity, "cunt": .profanity,
        "nigg": .slur, "fagg": .slur, "whore": .sexual, "pussy": .sexual,
        "motherf": .profanity, "dickhead": .profanity, "asshole": .profanity,
    ]

    static let words: [String: Kind] = {
        var all: [String: Kind] = [:]
        func add(_ kind: Kind, _ list: [String]) { for word in list { all[word] = kind } }
        add(.profanity, [
            "ass", "arse", "damn", "goddamn", "dammit", "bastard", "bullshit", "crap", "piss",
            "pissed", "prick", "twat", "wanker", "bollocks", "jackass", "dumbass", "badass", "smartass",
            "wtf", "stfu", "fck", "fuk", "shyt", "biatch", "bish", "dick", "douche",
        ])
        add(.slur, [
            "nigga", "niggas", "nigger", "niggaz", "fag", "faggot", "dyke", "retard", "retarded",
            "spic", "chink", "kike", "wetback", "tranny", "coon", "gook", "beaner",
        ])
        add(.sexual, [
            "sex", "sexy", "cock", "cocks", "tits", "titties", "titty", "boobs", "booty", "cum",
            "horny", "porn", "thot", "thots", "hoe", "hoes", "slut", "skeet", "dicks", "pussies",
            "freaky", "stripper", "strippers", "orgasm", "blowjob", "jizz", "milf", "deepthroat", "twerk",
        ])
        add(.drugs, [
            "weed", "kush", "blunt", "blunts", "marijuana", "molly", "xan", "xans", "xanax",
            "codeine", "perc", "percs", "percocet", "percocets", "oxy", "oxycodone", "coke", "cocaine",
            "heroin", "meth", "pills", "stoned", "tweaking", "geeked", "ecstasy", "lsd", "shrooms",
            "fentanyl", "zaza",
        ])
        add(.violence, [
            "kill", "killer", "murder", "murderer", "shoot", "shooter", "gun", "glock", "choppa",
            "draco", "pistol", "rifle", "bullet", "opps", "opp", "stab", "slaughter", "strap",
            "strapped", "blick",
        ])
        return all
    }()

    static let suffixes = ["", "s", "es", "ed", "d", "er", "ers", "in", "ing", "y", "ies", "z"]

    static func normalized(_ raw: String) -> String {
        let folded = raw.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        var out = ""
        var last: Character?
        var run = 0
        for character in folded {
            guard character.isLetter || character == "*" else { continue }
            if character == last {
                run += 1
                if run >= 2 { continue }
            } else {
                run = 0
            }
            out.append(character)
            last = character
        }
        return out
    }

    static func collapsed(_ word: String) -> String {
        var out = ""
        for character in word where character != out.last { out.append(character) }
        return out
    }

    static func kind(of raw: String) -> Kind? {
        let word = normalized(raw)
        guard !word.isEmpty else { return nil }
        if word.contains("*"), word.contains(where: \.isLetter) { return .profanity }
        if let kind = words[word] { return kind }
        for suffix in suffixes where !suffix.isEmpty && word.hasSuffix(suffix) {
            let stem = String(word.dropLast(suffix.count))
            if stem.count >= 3, let kind = words[stem] { return kind }
        }
        let single = collapsed(word)
        for (root, kind) in roots where word.contains(root) || single.contains(root) { return kind }
        return nil
    }

    static func isExplicit(_ raw: String) -> Bool { kind(of: raw) != nil }

    static func count(in line: String) -> Int {
        line.split(whereSeparator: { $0.isWhitespace || $0 == "-" || $0 == "/" }).filter { isExplicit(String($0)) }.count
    }
}
