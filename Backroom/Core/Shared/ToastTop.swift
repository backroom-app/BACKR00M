import Foundation

enum ToastTop {
    static func y(safeTop: CGFloat, nowPlayingOpen: Bool, sheetOnTop: Bool, customBars: [CGFloat], barBottom: CGFloat?, barHidden: Bool) -> CGFloat {
        if nowPlayingOpen { return safeTop }
        if sheetOnTop { return safeTop }
        if let lowest = customBars.max() { return lowest }
        if let barBottom, !barHidden { return barBottom }
        return safeTop
    }
}
