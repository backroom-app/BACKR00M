import Foundation

enum TrackerRecipeBrief {
    static let example = TrackerRecipe(
        id: "mytracker", name: "My Tracker", version: "1.0.0", author: "My Tracker team",
        description: "Every artist on mytracker.net.",
        hosts: ["api.mytracker.net", "cdn.mytracker.net"],
        artists: .init(url: "https://api.mytracker.net/artists", format: "json", list: "data",
                       name: "name", id: "slug", image: "photo", credit: "editors"),
        tracker: .init(url: "https://api.mytracker.net/trackers/{id}", format: "json", title: "title", eras: "eras",
                       era: .init(name: "name", tracks: "songs", description: "about", image: "cover"),
                       track: .init(name: "title", notes: "notes", length: "length", leakDate: "leaked",
                                    quality: "quality", type: "type", links: "files", link: "url")),
        links: [.init(match: #"^https://mytracker\.net/f/(\w+)$"#, play: "https://cdn.mytracker.net/audio/{1}.mp3")])

    static let fields = """
    id: the module's name in code: 2 to 40 lowercase letters, digits and dashes.
    name, version, author, description: what people see.
    hosts: every server the module reads or plays from, as exact names (no https://, no path, no wildcards). Backroom blocks every other server.
    artists (optional): the site's artist list.
      url: https address of the list. format: "json" (default) or "csv".
      list: dot path to the array in the JSON ("" or missing for the whole answer).
      name, id, image, credit: the field of each entry holding that value (for csv: the column header).
    tracker: one artist's tracker.
      url: https address; {id} is replaced by the artist's id (or by what the user typed when there is no artist list).
      format: "json" (default) or "csv".
      title: dot path to the tracker's name.
      eras: dot path to a list of eras; each era's fields come from era: name, tracks (path to its songs), description, image, color, timeline.
      tracks: instead of eras, dot path to one list of songs ("" for the whole answer); track.era names the field holding each song's era.
      track: which field holds name, era, notes, length, fileDate, leakDate, availableLength, quality, type, image, links (a link, a list of links, or text with links in it) and link (the url field inside each link object).
    links (optional): how a song's link becomes a playable file. Each rule: match (a regular expression run on the link) and play (an https address on one of hosts, with {1}, {2}... for the parts match captured, or "{0}" for the link itself). The first rule that matches wins.
    """

    static func text(site: String, recipe: TrackerRecipe?, problems: [String], report: String?) -> String {
        var parts = [
            "Write a Backroom tracker recipe: JSON that tells the Backroom music app how to read a music tracker site. Backroom turns the recipe into a module; nobody writes code.",
            "The site: \(site.isEmpty ? "(the user will say)" : site)",
            "Read the site's pages or API to find where its artist list and trackers are, then fill in the recipe.",
            "Fields:\n" + fields,
            "Example:\n" + example.json,
        ]
        if let recipe { parts.append("The recipe so far:\n" + recipe.json) }
        if !problems.isEmpty { parts.append("Backroom found these problems:\n" + problems.map { "- " + $0 }.joined(separator: "\n")) }
        if let report, !report.isEmpty { parts.append("Last test in Backroom:\n" + report) }
        parts.append("Answer with the recipe JSON only. If you can open links, you may also give it as backroom://tracker-recipe?r= followed by the JSON in base64url, which opens it in Backroom.")
        return parts.joined(separator: "\n\n")
    }
}
