import Foundation
import Testing
@testable import BackroomCore

struct FLACTagsTests {
    private func le32(_ value: Int) -> [UInt8] {
        [UInt8(value & 0xFF), UInt8(value >> 8 & 0xFF), UInt8(value >> 16 & 0xFF), UInt8(value >> 24 & 0xFF)]
    }

    private func be32(_ value: Int) -> [UInt8] {
        le32(value).reversed()
    }

    private func block(_ type: UInt8, last: Bool, _ body: [UInt8]) -> [UInt8] {
        let length = body.count
        return [type | (last ? 0x80 : 0), UInt8(length >> 16 & 0xFF), UInt8(length >> 8 & 0xFF), UInt8(length & 0xFF)] + body
    }

    private func streamInfo(bits: Int = 16) -> [UInt8] {
        var body = [UInt8](repeating: 0, count: 34)
        let coded = bits - 1
        body[12] = UInt8(coded >> 4 & 1)
        body[13] = UInt8((coded & 0xF) << 4)
        return body
    }

    private func comments(vendor: String = "ref", _ lines: [String], declared: Int? = nil) -> [UInt8] {
        var out = le32(vendor.utf8.count) + Array(vendor.utf8) + le32(declared ?? lines.count)
        for line in lines { out += le32(line.utf8.count) + Array(line.utf8) }
        return out
    }

    private func picture(type: Int, image: [UInt8]) -> [UInt8] {
        let mime = Array("image/jpeg".utf8)
        return be32(type) + be32(mime.count) + mime + be32(0) + [UInt8](repeating: 0, count: 16) + be32(image.count) + image
    }

    private func file(_ blocks: [(UInt8, [UInt8])], marker: String = "fLaC", tail: [UInt8] = [0xFF, 0xF8, 0, 0]) -> Data {
        var out = Array(marker.utf8)
        for (index, item) in blocks.enumerated() { out += block(item.0, last: index == blocks.count - 1, item.1) }
        return Data(out + tail)
    }

    private func id3(size: Int, footer: Bool = false) -> [UInt8] {
        let sync = [UInt8(size >> 21 & 0x7F), UInt8(size >> 14 & 0x7F), UInt8(size >> 7 & 0x7F), UInt8(size & 0x7F)]
        return Array("ID3".utf8) + [4, 0, footer ? 0x10 : 0] + sync + [UInt8](repeating: 0, count: size + (footer ? 10 : 0))
    }

    @Test func wellFormedFileReadsBack() throws {
        let data = file([(0, streamInfo()), (4, comments(["TITLE=Rehab", "artist=Amy Winehouse", "Album=  Back to Black \n", "TRACKNUMBER=2"]))])
        let tags = try #require(FLACTags.parse(data), "a well-formed file parses")
        #expect(tags["TITLE"] == "Rehab", "an upper-case key reads back")
        #expect(tags["ARTIST"] == "Amy Winehouse", "a lower-case key in the file is found by its upper-case name")
        #expect(tags["ALBUM"] == "Back to Black", "a value is trimmed of spaces and newlines")
        #expect(tags["MISSING", "TRACKNUMBER"] == "2", "the first name that exists wins")
        #expect(tags["MISSING"] == nil, "an absent key reads as nothing")
        #expect(tags.picture == nil, "a file with no picture block has no picture")
    }

    @Test func firstValueOfARepeatedKeyWinsAndEmptyOnesAreSkipped() throws {
        let data = file([(0, streamInfo()), (4, comments(["GENRE=Soul", "GENRE=Pop", "COMMENT=", "COMMENT=Live", "NOEQUALS", "=orphan"]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["GENRE"] == "Soul", "the first of two equal keys is kept")
        #expect(tags["COMMENT"] == "Live", "a zero-length value does not claim the key")
        #expect(tags["NOEQUALS"] == nil, "a line with no equals sign is skipped")
    }

    @Test func valueContainingEqualsKeepsTheRest() throws {
        let data = file([(0, streamInfo()), (4, comments(["TITLE=A=B"]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TITLE"] == "A=B", "only the first equals sign splits the line")
    }

    @Test func missingMarkerGivesNothing() {
        let bad = file([(0, streamInfo()), (4, comments(["TITLE=x"]))], marker: "fLaX")
        #expect(FLACTags.parse(bad) == nil, "a file without fLaC is refused")
        #expect(FLACTags.parse(Data()) == nil, "empty data is refused")
        #expect(FLACTags.parse(Data("fLaC".utf8)) == nil, "a bare marker is refused")
        #expect(FLACMetadata.blocks(bad) == nil, "the block reader refuses it too")
    }

    @Test func smallestFileSizeBoundary() {
        let streamOnly = Data(Array("fLaC".utf8) + block(0, last: true, streamInfo()))
        #expect(streamOnly.count == 42, "the stream-info-only header is 42 bytes")
        #expect(FLACTags.parse(streamOnly) == nil, "42 bytes with no audio after it is refused")
        let withAudio = streamOnly + Data([0xFF])
        #expect(FLACTags.parse(withAudio) != nil, "one byte more than the header is enough")
    }

    @Test func truncatedBlockHeaderGivesNothing() {
        let whole = file([(0, streamInfo()), (4, comments(["TITLE=x"]))], tail: [])
        let cutInHeader = Data(whole.prefix(42 + 2))
        #expect(FLACTags.parse(cutInHeader) == nil, "data that ends inside a block header is refused")
        var notLast = Array("fLaC".utf8) + block(0, last: false, streamInfo())
        notLast += [0x04, 0x00, 0x00]
        #expect(FLACTags.parse(Data(notLast)) == nil, "a block header of three bytes is refused")
    }

    @Test func blockLengthPastTheEndGivesNothing() {
        var bytes = Array("fLaC".utf8) + block(0, last: false, streamInfo())
        let body = comments(["TITLE=x"])
        bytes += [0x84, 0x00, UInt8(body.count >> 8), UInt8(body.count + 1)] + body
        #expect(FLACTags.parse(Data(bytes)) == nil, "a block that claims one byte more than there is is refused")
        var exact = Array("fLaC".utf8) + block(0, last: false, streamInfo())
        exact += block(4, last: true, body)
        #expect(FLACTags.parse(Data(exact)) != nil, "a block that ends exactly at the end of the data is accepted")
        var huge = Array("fLaC".utf8) + block(0, last: false, streamInfo())
        huge += [0x84, 0xFF, 0xFF, 0xFF, 1, 2, 3]
        #expect(FLACTags.parse(Data(huge)) == nil, "a 16 MB claim over a few bytes is refused")
    }

    @Test func lastBlockEndsTheHeaderEvenWithBytesAfter() throws {
        let data = file([(0, streamInfo()), (4, comments(["TITLE=x"]))], tail: [UInt8](repeating: 0x55, count: 100))
        let found = try #require(FLACMetadata.blocks(data), "blocks read")
        #expect(found.blocks.count == 2, "reading stops at the block marked last")
        #expect(found.blocks.map(\.type) == [0, 4], "block types are read without the last flag")
        #expect(found.blocks[1].isLast && !found.blocks[0].isLast, "the last flag is kept per block")
        #expect(found.audioStart == data.count - 100, "audio starts right after the last block")
    }

    @Test func zeroLengthCommentBlockGivesNoFields() throws {
        let data = file([(0, streamInfo()), (4, [])])
        let tags = try #require(FLACTags.parse(data), "an empty comment block still parses the file")
        #expect(tags.fields.isEmpty, "an empty comment block gives no fields")
    }

    @Test func zeroLengthCommentLineIsHarmless() throws {
        let body = le32(0) + le32(2) + le32(0) + le32(7) + Array("TITLE=x".utf8)
        let data = file([(0, streamInfo()), (4, body)])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TITLE"] == "x", "a zero-length comment line is skipped and the next one is read")
        #expect(tags.fields.count == 1, "the zero-length line adds no field")
    }

    @Test func hugeDeclaredCountStopsAtTheData() throws {
        let data = file([(0, streamInfo()), (4, comments(["TITLE=x", "ARTIST=y"], declared: 0x7FFF_FFFF))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TITLE"] == "x" && tags["ARTIST"] == "y", "the comments that are there are read")
        #expect(tags.fields.count == 2, "reading stops when the data runs out")
    }

    @Test func commentLengthPastTheBlockStopsReading() throws {
        var body = le32(0) + le32(3) + le32(7) + Array("TITLE=x".utf8) + le32(500) + Array("ARTIST=y".utf8)
        body += le32(7) + Array("ALBUM=z".utf8)
        let data = file([(0, streamInfo()), (4, body)])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TITLE"] == "x", "a comment before the bad one is kept")
        #expect(tags["ARTIST"] == nil && tags["ALBUM"] == nil, "nothing after a comment that overruns the block is read")
    }

    @Test func commentLengthEndingExactlyAtTheBlockEndIsRead() throws {
        let data = file([(0, streamInfo()), (4, comments(["TITLE=x"]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TITLE"] == "x", "a last comment that fills the block to its final byte is read")
    }

    @Test func vendorStringPastTheBlockIsHarmless() throws {
        let body = le32(9999) + Array("short".utf8)
        let data = file([(0, streamInfo()), (4, body)])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags.fields.isEmpty, "a vendor length past the block gives no fields")
    }

    @Test func tooShortCommentBlocksAreHarmless() throws {
        for body in [[UInt8](), [1], [0, 0, 0], le32(0), le32(0) + [1, 0]] {
            let data = file([(0, streamInfo()), (4, body)])
            let tags = try #require(FLACTags.parse(data), "parses with a cut comment block of \(body.count) bytes")
            #expect(tags.fields.isEmpty, "a comment block cut after \(body.count) bytes gives no fields")
        }
    }

    @Test func invalidUTF8InAValueDoesNotCrash() throws {
        let line: [UInt8] = Array("TITLE=".utf8) + [0xFF, 0xFE, 0x41]
        let body = le32(0) + le32(1) + le32(line.count) + line
        let data = file([(0, streamInfo()), (4, body)])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TITLE"]?.hasSuffix("A") == true, "bad bytes become replacement characters and the rest is kept")
    }

    @Test func frontCoverBeatsAnEarlierPicture() throws {
        let other: [UInt8] = [1, 2, 3]
        let front: [UInt8] = [9, 9, 9, 9]
        let data = file([(0, streamInfo()), (6, picture(type: 0, image: other)), (6, picture(type: 3, image: front)), (6, picture(type: 4, image: [7]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags.picture == Data(front), "a front cover replaces an earlier picture and later ones do not replace it")
    }

    @Test func firstPictureIsKeptWhenThereIsNoFrontCover() throws {
        let data = file([(0, streamInfo()), (6, picture(type: 0, image: [1, 2])), (6, picture(type: 4, image: [3, 4]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags.picture == Data([1, 2]), "with no front cover the first picture stays")
    }

    @Test func brokenPicturesAreSkipped() throws {
        let good = picture(type: 3, image: [5, 6])
        let cuts: [[UInt8]] = [
            [], Array(good.prefix(6)), Array(good.prefix(good.count - 1)),
            be32(3) + be32(100000) + [1, 2, 3],
            picture(type: 3, image: [])
        ]
        for body in cuts {
            let data = file([(0, streamInfo()), (4, comments(["TITLE=x"])), (6, body)])
            let tags = try #require(FLACTags.parse(data), "a file with a broken picture still parses")
            #expect(tags.picture == nil, "a picture cut at \(body.count) bytes or with no image is ignored")
            #expect(tags["TITLE"] == "x", "tags next to a broken picture still read")
        }
    }

    @Test func id3PrefixIsSkipped() throws {
        let data = Data(id3(size: 20)) + file([(0, streamInfo()), (4, comments(["TITLE=x"]))])
        #expect(FLACMetadata.id3v2Length(data) == 30, "a 20-byte ID3 tag is 30 bytes with its header")
        let tags = try #require(FLACTags.parse(data), "a file with an ID3 tag in front parses")
        #expect(tags["TITLE"] == "x", "tags read after the ID3 tag")
        let footed = Data(id3(size: 20, footer: true)) + file([(0, streamInfo()), (4, comments(["TITLE=y"]))])
        #expect(FLACMetadata.id3v2Length(footed) == 40, "a footer adds ten bytes")
        #expect(FLACTags.parse(footed)?["TITLE"] == "y", "tags read after an ID3 tag with a footer")
    }

    @Test func id3LengthIsCappedAndNeedsATag() {
        #expect(FLACMetadata.id3v2Length(Data(id3(size: 5).prefix(12))) == 12, "an ID3 size past the data ends at the data")
        #expect(FLACMetadata.id3v2Length(Data("ID3".utf8)) == 0, "fewer than ten bytes is no tag")
        #expect(FLACMetadata.id3v2Length(Data(repeating: 0x41, count: 20)) == 0, "no ID3 letters is no tag")
        #expect(FLACTags.parse(Data(id3(size: 400))) == nil, "a file that is all ID3 tag is refused")
    }

    @Test func sliceOfLargerDataParses() throws {
        let inner = file([(0, streamInfo()), (4, comments(["TITLE=x"]))])
        let outer = Data([1, 2, 3, 4, 5]) + inner
        let slice = outer.dropFirst(5)
        #expect(slice.startIndex == 5, "the slice does not start at zero")
        #expect(FLACTags.parse(slice)?["TITLE"] == "x", "a slice that starts past zero parses")
    }

    @Test func bitsPerSampleFromStreamInfo() {
        for bits in [8, 16, 20, 24, 32] {
            let data = file([(0, streamInfo(bits: bits)), (4, comments(["TITLE=x"]))])
            #expect(FLACMetadata.bitsPerSample(data) == bits, "\(bits) bits per sample read back")
        }
        let wrongSize = file([(0, [UInt8](repeating: 0, count: 33)), (4, comments(["TITLE=x"]))])
        #expect(FLACMetadata.bitsPerSample(wrongSize) == nil, "a stream info block that is not 34 bytes gives nothing")
        let notFirst = file([(4, comments(["TITLE=x"])), (0, streamInfo())])
        #expect(FLACMetadata.bitsPerSample(notFirst) == nil, "a first block that is not stream info gives nothing")
        #expect(FLACMetadata.bitsPerSample(Data()) == nil, "empty data gives nothing")
    }

    @Test func readingAMissingFileGivesNothing() {
        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString + ".flac")
        #expect(FLACTags.read(url) == nil, "a file that does not exist gives nothing")
    }

    @Test func readingAFileOnDiskMatchesParsing() throws {
        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString + ".flac")
        defer { try? FileManager.default.removeItem(at: url) }
        try file([(0, streamInfo()), (4, comments(["TITLE=Disk"]))]).write(to: url)
        #expect(FLACTags.read(url)?["TITLE"] == "Disk", "a file on disk reads the same as its bytes")
    }

    @Test func everyCutOfAGoodFileIsHandled() throws {
        let tail: [UInt8] = [0xFF, 0xF8, 0, 0]
        let whole = file([(0, streamInfo()), (4, comments(["TITLE=x", "ARTIST=y"])), (6, picture(type: 3, image: [1, 2, 3]))], tail: tail)
        let headerEnd = whole.count - tail.count
        for length in 0...whole.count {
            let tags = FLACTags.parse(Data(whole.prefix(length)))
            if length < headerEnd {
                #expect(tags == nil, "a file cut at \(length) bytes, before the end of its last block, is refused")
            } else {
                #expect(tags?["TITLE"] == "x" && tags?["ARTIST"] == "y", "a file cut at \(length) bytes, after its last block, reads its tags")
                #expect(tags?.picture == Data([1, 2, 3]), "a file cut at \(length) bytes, after its last block, reads its cover")
            }
        }
    }

    @Test func twoCommentBlocksKeepTheFirstValueOfAKey() throws {
        let data = file([(0, streamInfo()), (4, comments(["TITLE=First", "ARTIST=Amy"])), (4, comments(["TITLE=Second", "ALBUM=Frank"]))])
        let tags = try #require(FLACTags.parse(data), "a file with two comment blocks parses")
        #expect(tags["TITLE"] == "First", "a key in both comment blocks keeps the first block's value")
        #expect(tags["ARTIST"] == "Amy", "a key only in the first block is read")
        #expect(tags["ALBUM"] == "Frank", "a key only in the second block is read")
    }

    @Test func aSecondFrontCoverDoesNotReplaceTheFirst() throws {
        let data = file([(0, streamInfo()), (6, picture(type: 3, image: [1, 1])), (6, picture(type: 3, image: [2, 2]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags.picture == Data([1, 1]), "the first front cover is kept when a second one follows")
    }

    @Test func id3SizeBytesIgnoreTheirTopBit() throws {
        var tag = id3(size: 20)
        tag[9] |= 0x80
        let data = Data(tag) + file([(0, streamInfo()), (4, comments(["TITLE=x"]))])
        #expect(FLACMetadata.id3v2Length(data) == 30, "a size byte with its top bit set is read as seven bits")
        #expect(FLACTags.parse(data)?["TITLE"] == "x", "tags read after an ID3 tag whose size byte has its top bit set")
    }

    @Test func nonASCIIKeysAreFoundByTheirUpperCaseName() throws {
        let data = file([(0, streamInfo()), (4, comments(["título=Rehab", "ÄLBUM=Frank"]))])
        let tags = try #require(FLACTags.parse(data), "parses")
        #expect(tags["TÍTULO"] == "Rehab", "a lower-case accented key is found by its upper-case name")
        #expect(tags["ÄLBUM"] == "Frank", "an upper-case accented key reads back")
    }
}
