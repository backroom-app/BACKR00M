import SwiftUI
import UIKit

struct AlbumActionRow<Third: View>: View {
    let hasThird: Bool
    var hidesSide = false
    let onPlay: () -> Void
    let onShuffle: () -> Void
    @ViewBuilder let third: () -> Third

    var body: some View {
        HStack(spacing: Design.Album.actionRowSpacing) {
            if hasThird {
                CircleActionButton(icon: "shuffle", action: onShuffle).hiddenWhile(hidesSide)
                ActionPill(icon: "play.fill", title: "Play", action: onPlay)
            } else {
                ActionPill(icon: "shuffle", title: "Shuffle", transparent: true, action: onShuffle).hiddenWhile(hidesSide)
                ActionPill(icon: "play.fill", title: "Play", transparent: true, action: onPlay)
            }
            third()
        }
    }
}

/// Dark circular header action (shuffle / download / +): 48pt circle,
/// control-background fill, white glyph — the trace's side buttons.
extension View {
    func actionGlass<S: Shape>(in shape: S) -> some View {
        modifier(ActionGlass(shape: shape))
    }

    func removeDownloadsDialog(isPresented: Binding<Bool>,
                               onlyRemoveDownload: @escaping () -> Void,
                               deleteFromLibrary: (() -> Void)?) -> some View {
        confirmationDialog(
            "Do you want to remove this album from your downloads or delete it from your library?",
            isPresented: isPresented,
            titleVisibility: .visible
        ) {
            Button("Only Remove Download", role: .destructive, action: onlyRemoveDownload)
            if let deleteFromLibrary {
                Button("Delete from Library", role: .destructive, action: deleteFromLibrary)
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct EraActionRow: View {
    let items: [MediaItem]
    let downloadItems: [MediaItem]
    let onDownload: () -> Void
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    @State private var confirmRemove = false

    var body: some View {
        let phase = AlbumDownloads.phase(downloadItems)
        AlbumActionRow(
            hasThird: true,
            onPlay: { StartPlayback.album(items, shuffled: false) },
            onShuffle: { StartPlayback.album(items, shuffled: true) }
        ) {
            AlbumDownloadControl(phase: phase, fraction: AlbumDownloads.fraction(downloadItems)) {
                switch phase {
                case .downloaded: confirmRemove = true
                case .idle: onDownload()
                case .estimating, .downloading: break
                }
            }
            .removeDownloadsDialog(isPresented: $confirmRemove,
                                   onlyRemoveDownload: removeDownloads,
                                   deleteFromLibrary: nil)
        }
    }

    private func removeDownloads() {
        let ids = downloadItems.map(\.id)
        Task { await AlbumOfflineCopies.remove(ids) }
    }
}

struct ListActionSection<Content: View, Footer: View>: View {
    var header: String?
    let content: () -> Content
    let footer: () -> Footer

    init(header: String? = nil,
         @ViewBuilder content: @escaping () -> Content,
         @ViewBuilder footer: @escaping () -> Footer) {
        self.header = header
        self.content = content
        self.footer = footer
    }

    var body: some View {
        Section {
            content()
                .frame(maxWidth: .infinity)
                .background(RowUnclip())
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        } header: {
            if let header { Text(header) }
        } footer: {
            footer()
        }
        .listSectionSpacing(.custom(ListBoxGap.points))
    }
}

enum ListBoxGap {
    static let points: CGFloat = Design.List.boxGap
}

extension View {
    func listBoxGap() -> some View {
        listSectionSpacing(.custom(ListBoxGap.points))
    }
}

extension ListActionSection where Footer == Text? {
    init(header: String? = nil, footer: String?,
         @ViewBuilder content: @escaping () -> Content) {
        self.init(header: header, content: content) { footer.map { Text($0) } }
    }
}

extension ListActionSection where Footer == EmptyView {
    init(header: String? = nil,
         @ViewBuilder content: @escaping () -> Content) {
        self.init(header: header, content: content) { EmptyView() }
    }
}

struct CircleActionButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            // 19pt, not 17: the reference's shuffle glyph inks out at
            // 22.67 x 18.00pt against our 20.33 x 16.33pt at 17pt (same
            // 1.11x on both axes), so 17 left the glyph visibly small in
            // its 48pt circle.
            Image(icon: icon)
                .font(.system(size: Design.Album.actionCircleGlyph, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: Design.Album.actionCircle, height: Design.Album.actionCircle)
                .actionGlass(in: Circle())
        }
        .buttonStyle(.plain)
    }
}

struct ActionPill: View {
    let icon: String
    let title: String
    var transparent = false
    let action: () -> Void
    @Environment(\.wheelDrawsGlass) private var wheelDrawsGlass

    var body: some View {
        Button(action: action) {
            // Traced against the 2026-10-27 reference: the pill's whole ink
            // run (glyph + "Play") is 53pt wide and 16.67pt tall, which
            // lands at 18pt semibold — 20pt overshot it by ~2pt per glyph
            // (owner: "spacing and font size" on this row).
            // 17.5, not 18: the ink run measured 168.30-223.30 (55.00) against
            // the reference's 169.30-222.30 (53.00) — the glyph 13.70 vs
            // 13.40 and "Play" 33.00 vs 31.30 — so a centred 18pt block was
            // 1pt out on each side (owner: play button too far right).
            HStack(spacing: Design.Space.s) {
                Image(icon: icon)
                    .font(.system(size: Design.Album.actionPillFont, weight: .semibold))
                Text(title)
                    .font(.system(size: Design.Album.actionPillFont, weight: .semibold))
            }
            .foregroundStyle(transparent ? .white : .black)
            .frame(width: Design.Album.actionPillWidth, height: Design.Album.actionPillHeight)
            .background(transparent || wheelDrawsGlass ? Color.clear : Color.white, in: Capsule())
            .actionGlass(in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

extension EnvironmentValues {
    @Entry var wheelDrawsGlass = false
}

private struct ActionGlass<S: Shape>: ViewModifier {
    let shape: S
    @Environment(\.wheelDrawsGlass) private var wheelDrawsGlass

    func body(content: Content) -> some View {
        if wheelDrawsGlass {
            content.contentShape(shape)
        } else {
            content.glassEffect(.clear.interactive(), in: shape)
        }
    }
}

struct WheelCart {
    let left: AnyView
    let center: AnyView
    var right: AnyView?
    var hidesSides = false
    var hidesCenter = false
}

struct ActionWheel: View {
    let carts: [WheelCart]
    var startsOnSecond = false
    var onFace: ((Int) -> Void)?
    @State private var angle: Double = 0
    @State private var base: Double = 0
    @State private var heading: Double = 1
    @State private var ticksPerHalfTurn: Double = ActionWheel.ticks
    @State private var driver = FrameDriver()
    @State private var drag: PageSwipeDrag = {
        var drag = PageSwipeDrag()
        drag.pageWidth = ActionWheel.span
        return drag
    }()

    static let tilt = 70.0
    static let radius: CGFloat = 118.33 / sin(tilt * .pi / 180)
    static let lift: CGFloat = 7
    static let camera: Double = 300
    static let span: CGFloat = 200
    static let flickPerTurn: CGFloat = 850
    static let maxExtraTurns = 5
    static let settle: Double = 1.4
    static let ticks: Double = 1
    static let pairShift: CGFloat = (radius * sin(tilt * .pi / 180) + Design.Album.actionCircle / 2 - Design.Album.actionPillWidth / 2) / 2
    static let fastTicks: Double = 5
    private static let slots: [(angle: Double, wide: Bool, group: Int, role: Int)] = [
        (-tilt, false, 0, 0), (0, true, 0, 1), (tilt, false, 0, 2),
        (180 - tilt, false, 1, 0), (180, true, 1, 1), (180 + tilt, false, 1, 2)
    ]

    var body: some View {
        let shown = carts.count > 1 ? 6 : 3
        ZStack {
            ForEach(0..<shown, id: \.self) { i in
                let slot = Self.slots[i]
                let cart = carts[cartIndex(group: slot.group)]
                if let view = content(cart: cart, role: slot.role) {
                    view.modifier(WheelSlot(rest: slot.angle, spin: angle, wide: slot.wide, facing: Double(slot.group) * 180,
                                            shift: cart.right == nil ? Self.pairShift : 0,
                                            glass: !(cart.hidesSides && slot.role != 1) && !(cart.hidesCenter && slot.role == 1)))
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: Design.Album.actionWheelHeight, maxHeight: Design.Album.actionWheelHeight)
        .contentShape(Rectangle())
        .environment(\.wheelDrawsGlass, true)
        .pageSwipe(pageCount: carts.count, onChanged: changed, onEnded: ended)
        .onAppear {
            if startsOnSecond && carts.count > 1 && angle == 0 { angle = 180 }
            holdSpinForCapture()
        }
        .onDisappear { driver.stop() }
        .onChange(of: Self.face(angle), initial: true) { _, face in onFace?(face) }
    }

    static func face(_ angle: Double) -> Int {
        abs(Int((angle / 180).rounded())) % 2
    }

    static func springCurve(_ t: Double) -> Double {
        let time = t * settle
        let omega = 2 * Double.pi / 0.55
        let zeta = 0.8
        let damped = omega * (1 - zeta * zeta).squareRoot()
        let decay = exp(-zeta * omega * time)
        return 1 - decay * (cos(damped * time) + zeta * omega / damped * sin(damped * time))
    }

    private func holdSpinForCapture() {
        #if DEBUG
        if let held = ProcessInfo.processInfo.environment["AMR_WHEELSPIN"].flatMap(Double.init) {
            angle = held
        }
        #endif
    }

    private func content(cart: WheelCart, role: Int) -> AnyView? {
        switch role {
        case 0: cart.left
        case 1: cart.center
        default: cart.right
        }
    }

    private func cartIndex(group: Int) -> Int {
        let n = carts.count
        let step = Int((-angle / 180).rounded())
        let frontGroup = ((step % 2) + 2) % 2
        let cart = group == frontGroup ? step : step + (heading > 0 ? 1 : -1)
        return ((cart % n) + n) % n
    }

    private func changed(_ dx: CGFloat) {
        if !drag.dragging {
            driver.stop()
            base = angle
            ticksPerHalfTurn = Self.ticks
            PageSwipeHaptic.prepare()
        }
        _ = drag.changed(dx, index: 1, count: 3)
        if dx != 0 { heading = dx < 0 ? 1 : -1 }
        turn(to: base + Double(min(1, max(-1, dx / Self.span))) * 180)
    }

    private func ended(_ velocity: CGFloat) {
        let (target, _) = drag.ended(velocity: velocity, index: 1, count: 3)
        let dest: Double
        if target == 1 {
            dest = (angle / 180).rounded() * 180
        } else {
            let extra = min(Self.maxExtraTurns, max(0, Int((abs(velocity) - PageSwipeLanding.flickSpeed) / Self.flickPerTurn)))
            let halfTurns = Double(1 + extra)
            dest = target > 1
                ? ((angle / 180).rounded(.down) - halfTurns + 1) * 180
                : ((angle / 180).rounded(.up) + halfTurns - 1) * 180
            _ = drag.landed(target)
        }
        drag.dragX = 0
        drag.settled()
        let distance = abs(dest - angle) / 180
        let spins = distance > 1
        ticksPerHalfTurn = spins ? Self.fastTicks : Self.ticks
        let duration: CFTimeInterval = spins ? 0.45 + 0.3 * distance : Self.settle
        let curve: (Double) -> Double = spins ? { FrameDriver.easeOut($0) } : { ActionWheel.springCurve($0) }
        driver.run(from: angle, to: dest, duration: duration, curve: curve) { turn(to: $0) }
    }

    private func turn(to value: Double) {
        let notch = 180 / ticksPerHalfTurn
        if (value / notch).rounded() != (angle / notch).rounded() {
            PageSwipeHaptic.tick()
        }
        angle = value
    }
}

private struct WheelSlot: ViewModifier, Animatable {
    let rest: Double
    var spin: Double
    let wide: Bool
    let facing: Double
    var shift: CGFloat = 0
    var glass = true

    nonisolated var animatableData: Double {
        get { spin }
        set { spin = newValue }
    }

    func body(content: Content) -> some View {
        let radians = (rest + spin) * .pi / 180
        let depth = cos(radians)
        let front = cos(ActionWheel.tilt * .pi / 180)
        let lit = min(1, max(0, (depth + 0.35) / (front + 0.35)))
        let behind: Double = max(0, front - depth) * ActionWheel.radius
        let scale: Double = ActionWheel.camera / (ActionWheel.camera + behind)
        let lean: Double = (spin + facing) * .pi / 180
        let around: Double = Double(ActionWheel.radius) * sin(radians)
        let slide: Double = Double(shift) * cos(lean)
        let x: Double = (around + slide) * scale
        let y: Double = -max(0, front - depth) * Double(ActionWheel.lift)
        let side: Double = wide ? 160 : 48
        let width: Double = side * scale
        let height: Double = 48 * scale
        let outline = TiltedCapsule(lean: lean)
        let shaped = content
            .allowsHitTesting(lit > 0.9)
            .frame(width: wide ? 160 : 48, height: Design.Album.actionCircle)
            .scaleEffect(scale)
            .frame(width: width, height: height)
            .projectionEffect(ProjectionTransform(TiltedCapsule.transform(lean: lean, width: width, height: height)))
            .clipShape(outline)
        Group {
            if glass {
                shaped
                    .background(wide ? Color.white : Color.clear, in: outline)
                    .glassEffect(wide ? Glass.clear.tint(.white).interactive() : Glass.clear.interactive(), in: outline)
            } else {
                shaped
            }
        }
        .opacity(lit)
        .offset(x: x, y: y)
        .zIndex(depth)
    }
}

struct TiltedCapsule: Shape {
    var lean: Double
    static let eye: Double = 400

    var animatableData: EmptyAnimatableData {
        get { EmptyAnimatableData() }
        set {}
    }

    static func transform(lean: Double, width: Double, height: Double) -> CATransform3D {
        var perspective = CATransform3DIdentity
        perspective.m34 = -1 / eye
        let toCenter = CATransform3DMakeTranslation(-width / 2, -height / 2, 0)
        let turn = CATransform3DMakeRotation(lean, 0, 1, 0)
        let back = CATransform3DMakeTranslation(width / 2, height / 2, 0)
        return CATransform3DConcat(CATransform3DConcat(CATransform3DConcat(toCenter, turn), perspective), back)
    }

    func path(in rect: CGRect) -> Path {
        let t = Self.transform(lean: lean, width: rect.width, height: rect.height)
        let r = min(rect.width, rect.height) / 2
        let left = rect.minX + r
        let right = rect.maxX - r
        let midY = rect.midY
        var points: [CGPoint] = []
        let steps = 24
        for i in 0...steps {
            let a = -Double.pi / 2 + Double.pi * Double(i) / Double(steps)
            points.append(CGPoint(x: right + r * cos(a), y: midY + r * sin(a)))
        }
        for i in 0...steps {
            let a = Double.pi / 2 + Double.pi * Double(i) / Double(steps)
            points.append(CGPoint(x: left + r * cos(a), y: midY + r * sin(a)))
        }
        var path = Path()
        for (i, p) in points.enumerated() {
            let x = Double(p.x - rect.minX), y = Double(p.y - rect.minY)
            let w = x * t.m14 + y * t.m24 + t.m44
            let q = CGPoint(x: rect.minX + (x * t.m11 + y * t.m21 + t.m41) / w,
                            y: rect.minY + (x * t.m12 + y * t.m22 + t.m42) / w)
            if i == 0 { path.move(to: q) } else { path.addLine(to: q) }
        }
        path.closeSubpath()
        return path
    }
}

struct RowUnclip: UIViewRepresentable {
    func makeUIView(context: Context) -> UnclipView {
        let view = UnclipView()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: UnclipView, context: Context) {}

    static func dismantleUIView(_ uiView: UnclipView, coordinator: ()) {
        uiView.putBack()
    }

    final class UnclipView: UIView {
        private var release = ClipRelease<ObjectIdentifier>()
        private let held = NSHashTable<UIView>.weakObjects()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            putBack()
            if window != nil { unclip() }
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            unclip()
        }

        func putBack() {
            let back = Set(release.restore())
            held.allObjects.filter { back.contains(ObjectIdentifier($0)) }.forEach { $0.clipsToBounds = true }
            held.removeAllObjects()
        }

        private func unclip() {
            var chain: [UIView] = []
            var next = superview
            while let view = next {
                chain.append(view)
                next = view.superview
            }
            let links = chain.map {
                ClipRelease<ObjectIdentifier>.Link(id: ObjectIdentifier($0), clips: $0.clipsToBounds,
                                                   isCell: $0 is UICollectionViewCell || $0 is UITableViewCell)
            }
            let now = Set(release.release(up: links))
            for view in chain where now.contains(ObjectIdentifier(view)) {
                #if DEBUG
                TouchLog.log("row unclip \(type(of: view)) clipped the glass swell")
                #endif
                view.clipsToBounds = false
                held.add(view)
            }
        }
    }
}
