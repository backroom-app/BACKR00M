import SwiftUI
import UIKit

@MainActor
enum AlbumLightLayout {
    static let space = "albumPage"
    static let ruleLeading: CGFloat = Design.Album.ruleLeading
    static let ruleTrailing: CGFloat = Design.Album.ruleTrailing
    static let rowPitch: CGFloat = Design.Album.rowPitch

    private static let topKey = "albumLightTop"
    private static let gapKey = "albumLightGap"
    private static let headerKey = "albumLightMinHeader"

    private(set) static var top: CGFloat = stored(topKey) ?? 8.33
    private(set) static var gap: CGFloat = stored(gapKey) ?? -3
    private(set) static var minHeader: CGFloat = stored(headerKey) ?? 400

    static func rowBudget(height: CGFloat) -> Int {
        max(1, Int(((height - minHeader) / rowPitch).rounded(.up)) + 1)
    }

    static func correct(top dTop: CGFloat, gap dGap: CGFloat?, headerHeight: CGFloat) {
        top += dTop
        UserDefaults.standard.set(Double(top), forKey: topKey)
        if let dGap {
            gap += dGap
            UserDefaults.standard.set(Double(gap), forKey: gapKey)
        }
        if headerHeight > 0, headerHeight < minHeader {
            minHeader = headerHeight
            UserDefaults.standard.set(Double(minHeader), forKey: headerKey)
        }
    }

    private static func stored(_ key: String) -> CGFloat? {
        (UserDefaults.standard.object(forKey: key) as? Double).map { CGFloat($0) }
    }
}

@MainActor
final class AlbumLightMatch {
    var pageGlobalY: CGFloat = 0
    private var lightHeader: CGRect?
    private var lightRow: CGFloat?
    private var listHeader: CGRect?
    private var listRow: CGFloat?
    private var settled = false

    func recordLight(header: CGRect) {
        lightHeader = header
    }

    func recordLight(firstRow: CGFloat) {
        lightRow = firstRow
    }

    func recordList(header: CGRect) {
        guard listHeader == nil else { return }
        listHeader = header.offsetBy(dx: 0, dy: -pageGlobalY)
        settle()
    }

    func recordList(firstRow: CGFloat) {
        guard listRow == nil else { return }
        listRow = firstRow - pageGlobalY
        settle()
    }

    private func settle() {
        guard !settled, let lightHeader, let listHeader else { return }
        let rowsPending = lightRow != nil && listRow == nil
        guard !rowsPending else { return }
        settled = true
        let dTop = listHeader.minY - lightHeader.minY
        var dGap: CGFloat?
        if let lightRow, let listRow {
            dGap = (listRow - listHeader.maxY) - (lightRow - lightHeader.maxY)
        }
        AlbumLightLayout.correct(top: dTop, gap: dGap, headerHeight: listHeader.height)
        #if DEBUG
        TouchLog.log(String(format: "album light match top %.2f gap %.2f header list %.2f light %.2f width list %.2f light %.2f",
                            dTop, dGap ?? .nan, listHeader.height, lightHeader.height,
                            listHeader.width, lightHeader.width))
        #endif
    }
}

struct AlbumRowRule: UIViewRepresentable {
    static let color = Color.white.opacity(0.2)

    func makeUIView(context: Context) -> RuleView { RuleView() }
    func updateUIView(_ view: RuleView, context: Context) {}

    final class RuleView: UIView {
        private let line = UIView()

        override var frame: CGRect {
            didSet { setNeedsLayout() }
        }

        override var center: CGPoint {
            didSet { setNeedsLayout() }
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            line.backgroundColor = UIColor(AlbumRowRule.color)
            addSubview(line)
        }

        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            let scale = max(traitCollection.displayScale, 1)
            var root: UIView = self
            while !(root.next is UIViewController), let parent = root.superview { root = parent }
            let edges = convert(CGRect(x: bounds.minX, y: bounds.maxY, width: bounds.width, height: 0), to: root)
            func snap(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
            let pixel = 1 / scale
            let left = snap(edges.minX) - edges.minX
            let right = snap(edges.maxX) - edges.maxX
            let bottom = bounds.maxY + snap(edges.minY) - edges.minY
            UIView.performWithoutAnimation {
                line.frame = CGRect(x: bounds.minX + left, y: bottom - pixel,
                                    width: bounds.width + right - left, height: pixel)
            }
        }
    }
}

struct TransitionEndProbe: UIViewRepresentable {
    let onEnd: () -> Void
    func makeUIView(context: Context) -> ProbeView { ProbeView(onEnd: onEnd) }
    func updateUIView(_ uiView: ProbeView, context: Context) {}

    final class ProbeView: UIView {
        let onEnd: () -> Void
        private var fired = false
        init(onEnd: @escaping () -> Void) {
            self.onEnd = onEnd
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }
        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil, !fired else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.fired, self.window != nil else { return }
                var responder: UIResponder? = self
                while let r = responder, !(r is UIViewController) { responder = r.next }
                let vc = responder as? UIViewController
                let coordinator = vc?.navigationController?.transitionCoordinator
                    ?? vc?.transitionCoordinator
                guard let coordinator else { return self.fire() }
                coordinator.animate(alongsideTransition: nil) { [weak self] _ in self?.fire() }
            }
        }

        private func fire() {
            guard !fired else { return }
            fired = true
            onEnd()
        }
    }
}
