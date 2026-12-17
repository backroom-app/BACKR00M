import Foundation
import Testing
@testable import BackroomCore

struct ToastTopBarTests {
    @Test func placement() {
        let safeTop: CGFloat = 59
        let barBottom: CGFloat = 113
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: false, sheetOnTop: false, customBars: [], barBottom: barBottom, barHidden: false) == barBottom, "a toast sits under the screen's top bar")
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: false, sheetOnTop: false, customBars: [], barBottom: barBottom, barHidden: true) == safeTop, "a toast moves up to the status bar when the top bar hides on scroll")
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: false, sheetOnTop: false, customBars: [], barBottom: nil, barHidden: false) == safeTop, "a screen without a top bar shows the toast under the status bar")
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: true, sheetOnTop: false, customBars: [], barBottom: barBottom, barHidden: false) == safeTop, "over Now Playing the toast sits under the status bar")
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: false, sheetOnTop: false, customBars: [140, 120], barBottom: barBottom, barHidden: false) == 140, "a screen with its own top bar shows the toast under its lowest edge")
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: false, sheetOnTop: true, customBars: [], barBottom: 520, barHidden: false) == safeTop, "over a sheet the toast stays at the top of the screen, not under the sheet's own top bar")
        #expect(ToastTop.y(safeTop: safeTop, nowPlayingOpen: false, sheetOnTop: true, customBars: [560], barBottom: nil, barHidden: false) == safeTop, "a sheet's own top bar mark does not pull the toast down either")
    }
}
