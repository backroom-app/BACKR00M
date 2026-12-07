import Foundation

enum SearchHTTP {
    static func artworkSized(_ raw: String?, to size: Int) -> URL? {
        raw.flatMap { URL(string: $0) }
    }

    static func filled(_ template: String, width: Int, height: Int, format: String = "jpg") -> URL? {
        URL(string: template.replacingOccurrences(of: "{w}", with: String(width)).replacingOccurrences(of: "{h}", with: String(height)))
    }
}

enum Old {
    static func headings(in html: String) -> [(pos: Int, end: Int, name: String)] {
        var out: [(Int, Int, String)] = []
        var i = html.startIndex
        while let h = html.range(of: "<h2", range: i..<html.endIndex),
              let close = html.range(of: "</h2>", range: h.lowerBound..<html.endIndex),
              let tagEnd = html.range(of: ">", range: h.lowerBound..<close.lowerBound) {
            let inner = String(html[tagEnd.upperBound..<close.lowerBound])
            let name = HTMLText.plain(inner)
            if !name.isEmpty {
                out.append((html.distance(from: html.startIndex, to: h.lowerBound),
                            html.distance(from: html.startIndex, to: close.upperBound), name))
            }
            i = close.upperBound
        }
        return out
    }

    static func parseShelves(_ html: String) -> [ApplePageShelf] {
        let heads = headings(in: html)
        var out: [ApplePageShelf] = []
        for (n, h) in heads.enumerated() {
            let l = h.name.lowercased()
            if l.contains("africa") || l.contains("asia pacific") || l.contains("europe")
                || l.contains("latin america") || l.contains("united states") { continue }
            if h.name.count > 40 { continue }
            let segStart = html.index(html.startIndex, offsetBy: h.end)
            let segEnd: String.Index
            if n + 1 < heads.count {
                segEnd = html.index(html.startIndex, offsetBy: heads[n + 1].pos)
            } else { segEnd = html.endIndex }
            let seg = String(html[segStart..<segEnd])
            if l == "top songs" { continue }
            let cards = AppleArtistPageFetch.parseCards(seg)
            if !cards.isEmpty { out.append(ApplePageShelf(heading: h.name, cards: cards)) }
        }
        return out
    }

    static func topSongsSegment(_ html: String) -> String {
        let heads = headings(in: html)
        guard let n = heads.firstIndex(where: { $0.name.lowercased() == "top songs" }) else { return html }
        let start = html.index(html.startIndex, offsetBy: heads[n].end)
        let end = n + 1 < heads.count ? html.index(html.startIndex, offsetBy: heads[n + 1].pos) : html.endIndex
        return String(html[start..<end])
    }

    static func parseTopSongs(_ page: String) -> [String] {
        let html = topSongsSegment(page)
        var out: [String] = []
        var i = html.startIndex
        while let a = html.range(of: "<a", range: i..<html.endIndex) {
            guard let tagEnd = html.range(of: ">", range: a.lowerBound..<html.endIndex) else { break }
            let tag = String(html[a.lowerBound..<tagEnd.upperBound])
            guard tag.contains("music.apple.com"), tag.contains("?i="),
                  let hrefStart = tag.range(of: "href=\"") else {
                i = tagEnd.upperBound
                continue
            }
            let hrefRest = tag[hrefStart.upperBound...]
            guard hrefRest.contains("music.apple.com") else { i = tagEnd.upperBound; continue }
            guard let close = html.range(of: "</a>", range: tagEnd.upperBound..<html.endIndex) else { break }
            let title = HTMLText.plain(String(html[tagEnd.upperBound..<close.lowerBound]))
            if !title.isEmpty, title.count < 120, !out.contains(title) { out.append(title) }
            i = close.upperBound
            if out.count >= 12 { break }
        }
        return out
    }

    static func motion(_ html: String) -> (URL?, URL?) {
        (motionVideoURL(html, key: "motionArtistSquare1x1"), motionPoster(html, key: "motionArtistSquare1x1"))
    }

    static func motionVideoURL(_ html: String, key: String) -> URL? {
        guard let object = AppleArtistPageFetch.jsonText(after: key, in: html), object.hasPrefix("{"),
              let v = object.range(of: "\"video\":\"") else { return nil }
        let rest = object[v.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return URL(string: String(rest[..<end]))
    }

    static func motionPoster(_ html: String, key: String) -> URL? {
        guard let object = AppleArtistPageFetch.jsonText(after: key, in: html), object.hasPrefix("{"),
              let u = object.range(of: "\"url\":\"https://") else { return nil }
        let rest = object[u.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return SearchHTTP.filled("https://" + String(rest[..<end]), width: 1080, height: 1080)
    }
}

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let fixture = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
let card = #"<li class="shelf-grid__list-item"><a href="https://music.apple.com/us/album/one/1">One</a><p class="product-lockup__subtitle x">2020</p></li>"#
let video = #""motionArtistSquare1x1":{"video":"https://mvod.itunes.apple.com/a.m3u8","previewFrame":{"url":"https://is1.mzstatic.com/a/{w}x{h}bb.jpg"}},"#
let pages = [
    fixture,
    "",
    "<h2>Albums</h2>" + card,
    "<h2>Top Songs</h2><a href=\"https://music.apple.com/us/album/x/1?i=2\">Mine</a><h2>Albums</h2>" + card,
    "<h2> </h2>" + card + "<h2>Singles &amp; EPs</h2>" + card + "<h2>Asia Pacific</h2>" + card,
    "<h2 class=\"a\">Café ☕️ Hits</h2>" + card + "<h2>Top Songs</h2><a href=\"https://music.apple.com/us/song/y/3?i=4\">Ünïcode 🎵</a>",
    "<h2>Albums" + card,
    video + "<h2>Albums</h2>" + card,
]
for (n, html) in pages.enumerated() {
    let heads = AppleArtistPageFetch.headings(in: html)
    check(heads.map(\.name) == Old.headings(in: html).map(\.name), "page \(n): heading names differ")
    check(AppleArtistPageFetch.parseShelves(html, heads: heads) == Old.parseShelves(html), "page \(n): shelves differ")
    check(AppleArtistPageFetch.parseTopSongs(html, heads: heads) == Old.parseTopSongs(html), "page \(n): top songs differ")
    check(AppleArtistPageFetch.parseShelves(html) == Old.parseShelves(html), "page \(n): one-argument shelves differ")
    check(AppleArtistPageFetch.parseTopSongs(html) == Old.parseTopSongs(html), "page \(n): one-argument top songs differ")
    let motion = AppleArtistPageFetch.motion(in: html)
    let old = Old.motion(html)
    check(motion.video == old.0 && motion.poster == old.1, "page \(n): header video or poster differs")
}
check(Old.parseShelves(fixture).contains { $0.heading == "Albums" }, "the fixture has an Albums shelf")
check(Old.parseTopSongs(fixture).first == "Patient Zero", "the fixture's top song is Patient Zero")
check(AppleArtistPageFetch.motion(in: pages[7]).video != nil, "a header video is read")

if failures > 0 { exit(1) }
print("artist-page-parse ok")
