import Foundation

enum TagText {
    static let longest = 500

    static func capped(_ text: String) -> String {
        let head = text.prefix(longest)
        return head.endIndex == text.endIndex ? text : String(head)
    }

    static func cappedLine(_ text: String) -> String {
        let head = text.prefix(longest)
        let start = head.firstIndex { !$0.isWhitespace } ?? head.endIndex
        let end = head[start...].firstIndex(where: \.isNewline) ?? head.endIndex
        return end == text.endIndex ? text : String(head[..<end])
    }
}

extension MediaItem {
    func withCappedTags() -> MediaItem {
        var item = self
        item.title = TagText.cappedLine(title)
        item.artistName = TagText.cappedLine(artistName)
        item.albumTitle = albumTitle.map(TagText.cappedLine)
        item.albumArtistName = albumArtistName.map(TagText.cappedLine)
        item.genre = genre.map(TagText.capped)
        return item
    }
}
