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
func fn_1cdf6e858(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: AnyObject, _ f: Double) {
    // 0x1cdf6e88c
    let obj = unread_1cdf6e918(c, e)
    let v21 = fn_1ce131334(unread_1cdf6e920(obj) as! MCUI.NPVM.TimeControl)
    // 0x1cdf6e92c
    let d9 = f * 5220.0
    let now = Date()
    let d8 = now.timeIntervalSince1970
    // 0x1cdf6e968
    let arg = MCUI.NPVM.DurationSnapshot(elapsedDuration: d9, duration: 5220.0, bufferedDuration: nil, snapshotTime: d8, rate: 0.0, isLoading: false)
    fn_1ce1323f4(arg, v21)
    // 0x1cdf6e99c
}
// UNREAD 0x1cdf6e918
func unread_1cdf6e918(_ a: Any, _ b: AnyObject) -> AnyObject { fatalError("UNREAD 0x1cdf6e918") }
// UNREAD 0x1cdf6e920
func unread_1cdf6e920(_ a: AnyObject) -> Any { fatalError("UNREAD 0x1cdf6e920") }
// 0x1ce131334
func fn_1ce131334(_ a: MCUI.NPVM.TimeControl) -> MCUI.NPVM.PlaybackPosition {
    return a.playbackPosition
}
// 0x1ce1323f4
func fn_1ce1323f4(_ a: MCUI.NPVM.DurationSnapshot?, _ b: MCUI.NPVM.PlaybackPosition) {
    let tc = b.timeControl
    if tc.snapshot == a { return }
    // UNREAD 0x1ce132540
    unread_1ce132540(b)
    let tc2 = b.timeControl
    if tc2.snapshot != a {
        // UNREAD 0x1ce132620
        unread_1ce132620(tc2, a)
    } else {
        // UNREAD 0x1ce132630
        unread_1ce132630(tc2, a)
        fn_1ce130ad0(tc2)
    }
}
// UNREAD 0x1ce132540
func unread_1ce132540(_ a: MCUI.NPVM.PlaybackPosition) { fatalError("UNREAD 0x1ce132540") }
// UNREAD 0x1ce132620
func unread_1ce132620(_ a: MCUI.NPVM.TimeControl, _ b: MCUI.NPVM.DurationSnapshot?) { fatalError("UNREAD 0x1ce132620") }
// UNREAD 0x1ce132630
func unread_1ce132630(_ a: MCUI.NPVM.TimeControl, _ b: MCUI.NPVM.DurationSnapshot?) { fatalError("UNREAD 0x1ce132630") }
// 0x1ce130ad0
func fn_1ce130ad0(_ a: MCUI.NPVM.TimeControl) {
    if let snapshot = a.snapshot, snapshot.rate > 0 {
        if a.lastKnownUnpausedRate == snapshot.rate {
            // UNREAD 0x1ce130b94
            unread_1ce130b94(a, snapshot.rate)
        } else {
            // UNREAD 0x1ce130ba0
            unread_1ce130ba0(a, snapshot.rate)
        }
    }
    // 0x1ce130bf8
    let strings = a.strings
    fn_1ce130d7c(a.snapshot, strings)
}
// UNREAD 0x1ce130b94
func unread_1ce130b94(_ a: MCUI.NPVM.TimeControl, _ b: Double) { fatalError("UNREAD 0x1ce130b94") }
// UNREAD 0x1ce130ba0
func unread_1ce130ba0(_ a: MCUI.NPVM.TimeControl, _ b: Double) { fatalError("UNREAD 0x1ce130ba0") }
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
// UNREAD 0x1ce240a2c

#endif
