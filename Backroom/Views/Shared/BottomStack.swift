import CoreGraphics
import Foundation

enum BottomStack {
    struct Lane: Equatable {
        var minX: CGFloat
        var maxX: CGFloat
        var maxY: CGFloat
    }

    struct Insets: Equatable {
        var leading: CGFloat
        var trailing: CGFloat
        var bottom: CGFloat
    }

    struct Rest: Equatable, Codable {
        var minX: CGFloat
        var maxX: CGFloat
        var gap: CGFloat
        var screenWidth: CGFloat

        var floats: Bool { maxX - minX < screenWidth - 1 }
    }

    struct Memory {
        private var rests: [Rest]
        private let save: (Data) -> Void

        init(saved: Data?, save: @escaping (Data) -> Void) {
            rests = (saved.flatMap { try? JSONDecoder().decode([Rest].self, from: $0) } ?? []).filter(\.floats)
            self.save = save
        }

        func rest(width: CGFloat) -> Rest? {
            rests.first { $0.screenWidth == width }
        }

        mutating func see(_ seen: Rest?) {
            guard let seen, rest(width: seen.screenWidth) != seen else { return }
            rests.removeAll { $0.screenWidth == seen.screenWidth }
            rests.append(seen)
            if let data = try? JSONEncoder().encode(rests) { save(data) }
        }
    }

    struct Layer: Equatable {
        var hidden: Bool
        var alpha: CGFloat
    }

    static func shows(_ layers: [Layer]) -> Bool {
        !layers.isEmpty && !layers.contains(where: \.hidden) && layers.reduce(1) { $0 * $1.alpha } > 0.01
    }

    static func barGlass(view: CGRect, capsule: CGRect?) -> CGRect {
        guard let capsule, shown(capsule) else { return view }
        return capsule
    }

    static func measuredGap(bar: CGRect, tabBar: CGRect) -> CGFloat? {
        guard shown(bar), shown(tabBar) else { return nil }
        let gap = tabBar.minY - bar.maxY
        return gap > 0 ? gap : nil
    }

    static func rest(bar: CGRect, tabBar: CGRect, screen: CGRect) -> Rest? {
        guard let gap = measuredGap(bar: bar, tabBar: tabBar), floats(bar, in: screen) else { return nil }
        return Rest(minX: bar.minX, maxX: bar.maxX, gap: gap, screenWidth: screen.width)
    }

    static let unmeasuredGap: CGFloat = Design.Space.m

    static func glass(parts: [CGRect], tabBar: CGRect) -> CGRect {
        guard shown(tabBar) else { return .null }
        let bounds = tabBar.insetBy(dx: -0.5, dy: -0.5)
        return parts
            .filter { shown($0) && $0.width < tabBar.width - 1 && bounds.contains($0) }
            .reduce(CGRect.null) { $0.union($1) }
    }

    static func lane(bar: CGRect, tabBar: CGRect, screen: CGRect, remembered: Rest?, tabGlass: CGRect = .null) -> Lane? {
        let bar = spans(bar, screen) ? bar : .null
        guard let top = [bar, tabBar].filter(shown).map(\.minY).min() else { return nil }
        let kept = remembered.flatMap { $0.screenWidth == screen.width && $0.floats ? $0 : nil }
        let edgeBar = bar.width < screen.width - 1 ? bar : .null
        let moving = measuredGap(bar: edgeBar, tabBar: tabBar).map {
            Rest(minX: edgeBar.minX, maxX: edgeBar.maxX, gap: $0, screenWidth: screen.width)
        }
        guard let edges = rest(bar: bar, tabBar: tabBar, screen: screen) ?? kept ?? moving
                ?? glassRest(tabGlass, screen: screen) else { return nil }
        return Lane(minX: edges.minX, maxX: edges.maxX, maxY: top - edges.gap)
    }

    private static func glassRest(_ glass: CGRect, screen: CGRect) -> Rest? {
        guard floats(glass, in: screen) else { return nil }
        return Rest(minX: glass.minX, maxX: glass.maxX, gap: unmeasuredGap, screenWidth: screen.width)
    }

    struct ScrollRoom {
        private var held: CGFloat?
        private var pageHeight: CGFloat = 0

        mutating func room(wanted: CGFloat, pageHeight: CGFloat) -> CGFloat {
            if pageHeight != self.pageHeight { held = nil }
            self.pageHeight = pageHeight
            let kept = max(held ?? wanted, wanted)
            held = kept
            return kept
        }
    }

    static func insets(lane: Lane, page: CGRect, push: CGFloat) -> Insets? {
        guard lane.maxX <= page.width + 0.5, lane.maxY <= page.maxY + 0.5, lane.maxY > page.minY else { return nil }
        return Insets(leading: lane.minX + push, trailing: page.width - lane.maxX, bottom: page.maxY - lane.maxY)
    }

    static let sheetGap: CGFloat = Design.Space.ml
    static let unplaced = Insets(leading: Design.Space.xl, trailing: Design.Space.xl, bottom: Design.Space.xl)

    static func sheetInsets(box: CGRect, page: CGRect) -> Insets {
        guard shown(box), shown(page), box.minX >= page.minX, box.maxX <= page.maxX else {
            return Insets(leading: Design.List.side, trailing: Design.List.side, bottom: sheetGap)
        }
        return Insets(leading: box.minX - page.minX, trailing: page.maxX - box.maxX, bottom: sheetGap)
    }

    struct Margins: Equatable {
        var top: CGFloat
        var left: CGFloat
        var bottom: CGFloat
        var right: CGFloat
    }

    static func slidingListMargins(kept: Margins, safe: Margins, side: CGFloat) -> Margins {
        Margins(top: max(.zero, kept.top - safe.top), left: side,
                bottom: max(.zero, kept.bottom - safe.bottom), right: side)
    }

    struct LiftCopies {
        private var order: [UUID] = []
        private var frames: [UUID: CGRect] = [:]
        private var shownCopies: Set<UUID> = []

        var current: UUID? { order.last }
        var frame: CGRect { current.flatMap { frames[$0] } ?? .null }
        var pageShown: Bool { current.map(shownCopies.contains) ?? false }

        mutating func arrive(_ copy: UUID) {
            if !order.contains(copy) { order.append(copy) }
        }

        mutating func leave(_ copy: UUID) {
            order.removeAll { $0 == copy }
            frames[copy] = nil
            shownCopies.remove(copy)
        }

        mutating func place(_ newFrame: CGRect, for copy: UUID) {
            frames[copy] = newFrame
        }

        mutating func setShown(_ shown: Bool, for copy: UUID) {
            if shown { shownCopies.insert(copy) } else { shownCopies.remove(copy) }
        }
    }

    private static func shown(_ frame: CGRect) -> Bool {
        !frame.isNull && frame.width > 0 && frame.height > 0
    }

    private static func spans(_ frame: CGRect, _ screen: CGRect) -> Bool {
        shown(frame) && frame.minX >= screen.minX && frame.maxX <= screen.maxX
    }

    private static func floats(_ frame: CGRect, in screen: CGRect) -> Bool {
        spans(frame, screen) && frame.width < screen.width - 1
            && abs((frame.minX - screen.minX) - (screen.maxX - frame.maxX)) <= 2
    }
}
