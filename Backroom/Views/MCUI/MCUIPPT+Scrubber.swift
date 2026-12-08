#if MCUI_NEEDS_NPVM
import Foundation
// 0x1cdf6ef20, 0x1cdf6f1cc, 0x1cdf6f46c, 0x1cdf6f6fc, 0x1cdf6f810
// 0x1cdf6e9bc, 0x1cdf6f7d0
// 0x1cdf6e858, 0x1cdf6f844
// 0x1ce240a2c
// 0x1cdf6e9bc
// 0x1cdf6e9f8, 0x1cdf6ea48, 0x1cdf6ea7c, 0x1cdf6ea90, 0x1cdf6eae8
// 0x1cdf6eb70, 0x1bc16d674ec80000
// 0x1cdf6ed18, 0x1cdf6e858
// 0x1cdf6ed24, 0x1ce1eb600
// 0x1cdf6ef18
// 0x1cdf6efac
// 0x1cdf6efc0
// 0x1cdf6f034
// 0x1cdf6f1cc
// 0x1cdf6f254
// 0x1cdf6f278
// 0x1cdf6f46c
// 0x1cdf6f4f0
// 0x1cdf6f564, 0x0de0b6b3a7640000
// 0x1cdf6f6fc, 0x1cdf6f810
// 0x1cdf6f730
// 0x1cdf6e858
// 0x1ce1ef580, 0x1ce1323f4
@MainActor func fn_1cdf6e9bc<C: MCUI.NowPlayingController>(_ controller: C, _ fraction: Double) async {
    try! await Task.sleep(for: .seconds(2))   // 0x1cdf6eb78, 0x1cdf6ef30
    fn_1cdf6e858(controller, fraction)   // 0x1cdf6ed18
    try! await Task.sleep(for: .seconds(0.1))   // 0x1cdf6ed24, 0x1cdf6f1dc
    controller.viewModel.timeControl.pptScrubberInteractionState.send(.tracking)   // 0x1cdf6efcc
    try! await Task.sleep(for: .seconds(2))   // 0x1cdf6f03c, 0x1cdf6f47c
    controller.viewModel.timeControl.pptScrubberInteractionState.send(.decelerating)   // 0x1cdf6f264
    try! await Task.sleep(for: .seconds(0.1))   // 0x1cdf6f278, 0x1cdf6f70c
    controller.viewModel.timeControl.pptScrubberInteractionState.send(.idle)   // 0x1cdf6f4fc
    try! await Task.sleep(for: .seconds(1))   // 0x1cdf6f56c, 0x1cdf6f820
}
@MainActor func fn_1cdf6e858<C: MCUI.NowPlayingController>(_ a: C, _ f: Double) {
    // 0x1cdf6e918
    let obj = fn_1cdf6e918(a)
    // 0x1cdf6e920
    let v21 = fn_1ce131334(obj)
    // 0x1cdf6e92c
    let d9 = f * 5220.0
    let now = Date()
    let d8 = now.timeIntervalSince1970
    // 0x1cdf6e968
    let arg = MCUI.NPVM.DurationSnapshot(elapsedDuration: d9, duration: 5220.0, bufferedDuration: nil, snapshotTime: d8, rate: 0.0, isLoading: false)
    fn_1ce1323f4(arg, v21)
    // 0x1cdf6e99c
}
// 0x1cdf6e918, 0x1ce247e18
@MainActor func fn_1cdf6e918<C: MCUI.NowPlayingController>(_ a: C) -> MCUI.NPVM.TimeControl {
    a.viewModel.timeControl
}
// 0x1ce131334
func fn_1ce131334(_ a: MCUI.NPVM.TimeControl) -> MCUI.NPVM.PlaybackPosition {
    return a.playbackPosition
}
// 0x1ce1323f4
func fn_1ce1323f4(_ a: MCUI.NPVM.DurationSnapshot?, _ b: MCUI.NPVM.PlaybackPosition) {
    let tc = b.timeControl
    if tc.snapshot == a { return }
    // 0x1ce132540
    fn_1ce132540(b)
    let tc2 = b.timeControl
    if tc2.snapshot != a {
        // 0x1ce132620
        fn_1ce132620(tc2, a)
    } else {
        // 0x1ce132630
        fn_1ce132630(tc2, a)
        fn_1ce130ad0(tc2)
    }
}
// 0x1ce20e878
extension MCUI.NPVM.PlaybackPosition: ObservableObject {}
// 0x1ce132540, 0x1ce132124
func fn_1ce132540(_ a: MCUI.NPVM.PlaybackPosition) {
    a.objectWillChange.send()
}
// 0x1ce132620, 0x1ce132e70
func fn_1ce132620(_ a: MCUI.NPVM.TimeControl, _ b: MCUI.NPVM.DurationSnapshot?) {
    a.snapshot = b
    fn_1ce130ad0(a)
}
// 0x1ce132630
func fn_1ce132630(_ a: MCUI.NPVM.TimeControl, _ b: MCUI.NPVM.DurationSnapshot?) {
    a.snapshot = b
}
// 0x1ce130ad0
func fn_1ce130ad0(_ a: MCUI.NPVM.TimeControl) {
    if let snapshot = a.snapshot, snapshot.rate > 0 {
        if a.lastKnownUnpausedRate == snapshot.rate {
            // 0x1ce130b94
            fn_1ce130b94(a, snapshot.rate)
        } else {
            // 0x1ce130ba0
            fn_1ce130ba0(a, snapshot.rate)
        }
    }
    // 0x1ce130bf8
    let strings = a.strings
    fn_1ce130d7c(a.snapshot, strings)
}
// 0x1ce130b94
func fn_1ce130b94(_ a: MCUI.NPVM.TimeControl, _ b: Double) {
    a.lastKnownUnpausedRate = b
}
// 0x1ce130ba0
func fn_1ce130ba0(_ a: MCUI.NPVM.TimeControl, _ b: Double) {
    a.lastKnownUnpausedRate = b
}
// 0x1ce130d7c
func fn_1ce130d7c(_ a: MCUI.NPVM.DurationSnapshot?, _ b: MCUI.NPVM.TimeControlStrings) {
    if let snapshot = a {
        // 0x1ce1316c8
        b.totalDuration = fn_1ce12b618(b.totalDurationCache, snapshot.duration)
        // 0x1ce1318a4
        b.totalDurationAccessibilityLabel = fn_1ce12b618(b.totalDurationAccessibilityCache, snapshot.duration)
    } else {
        // 0x1ce1316c8
        b.totalDuration = "--:--"
        b.totalDurationCache.second = nil
        b.totalDurationCache.string = nil
        // 0x1ce1318a4
        b.totalDurationAccessibilityLabel = MCUI.NPVM.TimeControlStrings.missingTimeAccessibilityLabel
        b.totalDurationAccessibilityCache.second = nil
        b.totalDurationAccessibilityCache.string = nil
        b.timeElapsed.second = nil
        b.timeElapsed.string = nil
        b.timeRemaining.second = nil
        b.timeRemaining.string = nil
        b.timeElapsedAX.second = nil
        b.timeElapsedAX.string = nil
    }
}
// 0x1ce12b618
func fn_1ce12b618(_ a: MCUI.NPVM.TimestampCache, _ b: Double) -> String {
    let s = Int(b)
    if let cached = a.string, a.second == s { return cached }
    let text = a.format(Double(s))
    a.second = s
    a.string = text
    return text
}
// 0x1ce240a2c

#endif
