import Foundation
import Testing
@testable import BackroomCore

struct NetworkPathTests {
    @Test func wifiOnlyBlocksOnlyMeteredLinks() {
        #expect(PlaybackRules.mayPreload(wifiOnly: false, metered: false, lowData: nil), "without Wi-Fi only an unmetered link preloads")
        #expect(PlaybackRules.mayPreload(wifiOnly: false, metered: true, lowData: nil), "without Wi-Fi only a metered link preloads")
        #expect(PlaybackRules.mayPreload(wifiOnly: true, metered: false, lowData: nil), "with Wi-Fi only an unmetered link preloads")
        #expect(PlaybackRules.mayPreload(wifiOnly: true, metered: true, lowData: nil) == false, "with Wi-Fi only a metered link does not preload")
    }

    @Test func unknownLinkCountsAsMetered() {
        #expect(PlaybackRules.mayPreload(wifiOnly: true, metered: nil, lowData: nil) == false, "with Wi-Fi only an unknown link counts as metered")
        #expect(PlaybackRules.mayPreload(wifiOnly: false, metered: nil, lowData: nil), "without Wi-Fi only an unknown link preloads")
    }

    @Test func lowDataModeAlwaysStopsPreloads() {
        #expect(PlaybackRules.mayPreload(wifiOnly: true, metered: false, lowData: true) == false, "Low Data Mode stops preloads with Wi-Fi only")
        #expect(PlaybackRules.mayPreload(wifiOnly: false, metered: false, lowData: true) == false, "Low Data Mode stops preloads with Wi-Fi only off too")
        #expect(PlaybackRules.mayPreload(wifiOnly: true, metered: false, lowData: false), "Low Data Mode off with Wi-Fi only on an unmetered link preloads")
    }
}
