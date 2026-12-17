import Foundation
import Testing
@testable import BackroomCore

struct LyricLookTests {
    @Test func theCurrentLineIsWholeSharpAndLifted() {
        let look = LyricLook.line(at: 4, active: 4, synced: true, scrolling: false, reduceMotion: false)
        #expect(look.scale == 1 && look.blur == 0 && look.alpha == 1, "Chroma: the current line is full size, sharp and bright")
        #expect(look.lift == LyricLook.lift && look.glow == LyricLook.glow, "Chroma: the current line glows and rises a little")
        #expect(look.delay == 0)
    }

    @Test func otherLinesShrinkDimAndBlurMoreWithDistance() {
        let near = LyricLook.line(at: 5, active: 4, synced: true, scrolling: false, reduceMotion: false)
        let far = LyricLook.line(at: 7, active: 4, synced: true, scrolling: false, reduceMotion: false)
        #expect(near.scale == 0.97 && far.scale == 0.97, "Chroma's otherScale default is 97%")
        #expect(near.alpha == 0.30, "Chroma's dim default is 30")
        #expect(near.blur > 0 && far.blur > near.blur, "the blur grows with distance from the current line")
        #expect(near.lift == 0 && near.glow == 0)
        let before = LyricLook.line(at: 1, active: 4, synced: true, scrolling: false, reduceMotion: false)
        #expect(before == far, "lines before and after the current one look the same at the same distance")
    }

    @Test func theBlurStopsGrowingFarAway() {
        let far = LyricLook.line(at: 40, active: 0, synced: true, scrolling: false, reduceMotion: false)
        #expect(far.blur == LyricLook.blurMost)
    }

    @Test func eachLineWaitsAFortiethOfASecondMoreThanTheOneBefore() {
        let next = LyricLook.line(at: 5, active: 4, synced: true, scrolling: false, reduceMotion: false)
        let third = LyricLook.line(at: 7, active: 4, synced: true, scrolling: false, reduceMotion: false)
        #expect(abs(next.delay - 0.04) < 1e-9 && abs(third.delay - 0.12) < 1e-9, "Chroma's cascade: 0.04 s per line")
        let far = LyricLook.line(at: 90, active: 4, synced: true, scrolling: false, reduceMotion: false)
        #expect(abs(far.delay - Double(LyricLook.cascadeMost) * 0.04) < 1e-9, "far lines do not wait seconds")
    }

    @Test func scrollingByHandShowsTheLinesSharp() {
        let look = LyricLook.line(at: 9, active: 4, synced: true, scrolling: true, reduceMotion: false)
        #expect(look.blur == 0 && look.alpha == LyricLook.dim)
    }

    @Test func reduceMotionDropsTheMovement() {
        let other = LyricLook.line(at: 6, active: 4, synced: true, scrolling: false, reduceMotion: true)
        let current = LyricLook.line(at: 4, active: 4, synced: true, scrolling: false, reduceMotion: true)
        #expect(other.delay == 0 && other.scale == 1 && current.lift == 0)
    }

    @Test func beforeTheFirstLineEveryLineWaits() {
        let first = LyricLook.line(at: 0, active: nil, synced: true, scrolling: false, reduceMotion: false)
        #expect(first.alpha == LyricLook.dim && first.blur == LyricLook.blurStep)
    }

    @Test func unsyncedLyricsStayAStillBlock() {
        let look = LyricLook.line(at: 3, active: nil, synced: false, scrolling: false, reduceMotion: false)
        #expect(look == LyricLook.Line(scale: 1, blur: 0, alpha: LyricLook.unsyncedAlpha, lift: 0, glow: 0, delay: 0))
    }

    @Test func theSecondLineIsTwentyFourThirtiethsOfTheLine() {
        #expect(LyricLook.secondSize(forLine: 30) == 24)
    }

    @Test func aWordFillsAcrossItsOwnTime() {
        #expect(LyricLook.fill(start: 10, end: 12, now: 9) == 0)
        #expect(LyricLook.fill(start: 10, end: 12, now: 11) == 0.5)
        #expect(LyricLook.fill(start: 10, end: 12, now: 13) == 1)
        #expect(LyricLook.fill(start: 10, end: 10, now: 10) == 1, "a word with no length lights at its start")
    }

    @Test func theFillRunsOnBetweenClockTicksButNotPastOne() {
        let stamp = Date(timeIntervalSinceReferenceDate: 100)
        #expect(abs(LyricLook.now(clock: 10, stampedAt: stamp, at: stamp.addingTimeInterval(0.1)) - 10.1) < 1e-6)
        #expect(LyricLook.now(clock: 10, stampedAt: stamp, at: stamp.addingTimeInterval(5)) == 10 + LyricLook.tickReach, "a pause stops the ticks, so the fill runs at most one tick ahead")
        #expect(LyricLook.now(clock: 10, stampedAt: stamp, at: stamp.addingTimeInterval(-1)) == 10)
    }

    @Test func aLongGapBetweenVersesGetsABreak() {
        let lines = [
            LyricLine(time: 2, text: "one", words: [LyricWord(start: 2, end: 4, text: "one")]),
            LyricLine(time: 12, text: "two", words: [LyricWord(start: 12, end: 13, text: "two")]),
            LyricLine(time: 14, text: "three", words: [LyricWord(start: 14, end: 15, text: "three")]),
        ]
        #expect(LyricLook.breaks(in: lines) == [LyricLook.Break(before: 1, from: 4, to: 12)], "a break from the end of the last word to the next line; a short gap gets none")
    }

    @Test func aLongIntroAndABlankLineGetBreaks() {
        let lines = [
            LyricLine(time: 8, text: "hello"),
            LyricLine(time: 10, text: " "),
            LyricLine(time: 20, text: "back"),
            LyricLine(time: 30, text: "line only"),
        ]
        #expect(LyricLook.breaks(in: lines) == [
            LyricLook.Break(before: 0, from: 0, to: 8),
            LyricLook.Break(before: 2, from: 10, to: 20),
        ], "line-synced lines with words have no known end, so only an intro and a blank line make a break")
    }

    @Test func theBreakDotsFillOneAfterAnother() {
        let gap = LyricLook.Break(before: 1, from: 0, to: 9)
        #expect(LyricLook.progress(of: gap, now: -1) == nil && LyricLook.progress(of: gap, now: 9) == nil)
        let half = LyricLook.progress(of: gap, now: 4.5) ?? 0
        #expect(LyricLook.dot(0, progress: half) == 1)
        #expect(abs(LyricLook.dot(1, progress: half) - (LyricLook.dim + (1 - LyricLook.dim) * 0.5)) < 1e-9)
        #expect(LyricLook.dot(2, progress: half) == LyricLook.dim)
    }

    @Test func aPausedSongsFillStaysAtThePausedTime() {
        let stamp = Date(timeIntervalSince1970: 1000)
        #expect(LyricLook.now(clock: 10, stampedAt: stamp, at: stamp.addingTimeInterval(5), playing: false) == 10)
        #expect(LyricLook.now(clock: 10, stampedAt: stamp, at: stamp.addingTimeInterval(5), playing: true) == 10 + LyricLook.tickReach)
    }

    @Test func playingOnIsNoJumpButAScrubOrSeekIs() {
        #expect(!LyricLook.jumped(from: 10, to: 10.2, after: 0.2, playing: true))
        #expect(!LyricLook.jumped(from: 10, to: 40.5, after: 30.5, playing: true), "a long wait between ticks while playing is no jump")
        #expect(LyricLook.jumped(from: 10, to: 30, after: 0.2, playing: true), "a scrub forward")
        #expect(LyricLook.jumped(from: 30, to: 10, after: 0.2, playing: true), "a scrub back")
        #expect(LyricLook.jumped(from: 10, to: 12, after: 3, playing: false), "a paused clock only moves by a seek")
        #expect(!LyricLook.jumped(from: 10, to: 10.5, after: 3, playing: false), "half a second is close enough to follow smoothly")
    }

    @Test func aScrubGlideEndsBeforeTheNextClockTick() {
        #expect(LyricLook.scrubGlide > 0, "a scrub moves the lines, it does not snap them")
        #expect(LyricLook.scrubGlide <= LyricLook.tickReach, "each glide ends before the scrub's next step, so the lines keep up")
        #expect(LyricLook.scrubGlide < LyricLook.lineChange)
    }

    @Test func aPausedFillRestsAtTheNearestGapBetweenLetters() {
        let edges = [0.2, 0.45, 0.7, 1.0]
        #expect(LyricLook.restingFill(0.5, edges: edges) == 0.45)
        #expect(LyricLook.restingFill(0.6, edges: edges) == 0.7)
        #expect(LyricLook.restingFill(0.08, edges: edges) == 0, "nearer the word's start than its first letter's end")
        #expect(LyricLook.restingFill(0.9, edges: edges) == 1)
        #expect(LyricLook.restingFill(0, edges: edges) == 0 && LyricLook.restingFill(1, edges: edges) == 1)
        #expect(LyricLook.restingFill(0.37, edges: []) == 0, "a word with no letters known rests at an end")
    }
}
