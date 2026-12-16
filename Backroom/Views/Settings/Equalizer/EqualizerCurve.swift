import SwiftUI

struct EqualizerCurve: View {
    let settings: EQSettings
    @Binding var selected: Int?
    let change: (EQSettings) -> Void

    private static let gridGains: [Double] = [-12, -6, 0, 6, 12]
    private static let gridFrequencies: [Double] = [100, 1000, 10000]

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                Canvas { context, canvas in
                    drawGrid(in: &context, size: canvas)
                    drawCurve(in: &context, size: canvas)
                }
                ForEach(Array(dots.enumerated()), id: \.offset) { index, band in
                    dot(index: index, band: band, size: size)
                }
            }
            .coordinateSpace(.named(Self.space))
            .gesture(pinch)
        }
        .frame(height: Design.Equalizer.curveHeight)
        .background(Palette.controlBackground, in: RoundedRectangle(cornerRadius: Design.Equalizer.curveCorner, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: Design.Equalizer.curveCorner, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Equalizer curve")
        .accessibilityValue(EQText.headroom(EQHeadroom(settings)))
    }

    private static let space = "equalizerCurve"

    private var dots: [EQBand] {
        settings.mode == .graphic ? EQGraphic.bands(settings.graphicGains) : settings.bands
    }

    private func point(_ band: EQBand, size: CGSize) -> CGPoint {
        let x = EQCurveScale.x(band.frequency)
        let gain = band.kind.hasGain ? band.gain : EQResponse.decibels(settings.activeBands, at: band.frequency)
        return CGPoint(x: x * size.width, y: EQCurveScale.y(gain) * size.height)
    }

    private func dot(index: Int, band: EQBand, size: CGSize) -> some View {
        let picked = selected == index
        return Circle()
            .fill(picked ? ModSettings.accent : Color.white.opacity(band.on ? 1 : 0.35))
            .overlay(Circle().stroke(Color.black.opacity(0.4), lineWidth: Design.Equalizer.dotRing))
            .frame(width: Design.Equalizer.dotSide, height: Design.Equalizer.dotSide)
            .frame(width: Design.Equalizer.dotTouch, height: Design.Equalizer.dotTouch)
            .contentShape(Circle())
            .position(point(band, size: size))
            .highPriorityGesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .named(Self.space))
                    .onChanged { drag in
                        selected = index
                        move(index, to: drag.location, size: size)
                    }
            )
            .onTapGesture { selected = picked ? nil : index }
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                guard settings.mode == .parametric, let selected, settings.bands.indices.contains(selected) else { return }
                var next = settings
                next.bands[selected] = EQCurveScale.pinched(pinchStart ?? settings.bands[selected], by: value.magnification)
                if pinchStart == nil { pinchStart = settings.bands[selected] }
                change(next)
            }
            .onEnded { _ in pinchStart = nil }
    }

    @State private var pinchStart: EQBand?

    private func move(_ index: Int, to location: CGPoint, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let x = location.x / size.width, y = location.y / size.height
        var next = settings
        switch settings.mode {
        case .parametric:
            guard next.bands.indices.contains(index) else { return }
            next.bands[index] = EQCurveScale.dragged(next.bands[index], toX: x, y: y)
        case .graphic:
            guard next.graphicGains.indices.contains(index) else { return }
            next.graphicGains[index] = (EQCurveScale.gain(y: y) * 10).rounded() / 10
        }
        change(next)
    }

    private func drawGrid(in context: inout GraphicsContext, size: CGSize) {
        var lines = Path()
        for gain in Self.gridGains {
            let y = EQCurveScale.y(gain) * size.height
            lines.move(to: CGPoint(x: 0, y: y))
            lines.addLine(to: CGPoint(x: size.width, y: y))
        }
        for frequency in Self.gridFrequencies {
            let x = EQCurveScale.x(frequency) * size.width
            lines.move(to: CGPoint(x: x, y: 0))
            lines.addLine(to: CGPoint(x: x, y: size.height))
        }
        context.stroke(lines, with: .color(Palette.separator), lineWidth: Design.Equalizer.gridLine)
        for frequency in Self.gridFrequencies {
            let label = Text(EQText.shortFrequency(frequency)).font(.caption2).foregroundStyle(.secondary)
            context.draw(label, at: CGPoint(x: EQCurveScale.x(frequency) * size.width, y: size.height),
                         anchor: .bottomLeading)
        }
    }

    private func drawCurve(in context: inout GraphicsContext, size: CGSize) {
        let count = max(Int(size.width / 2), 2)
        let gains = EQResponse.curve(settings.activeBands, count: count)
        let frequencies = EQResponse.frequencies(count: count)
        var path = Path()
        for (index, gain) in gains.enumerated() {
            let point = CGPoint(x: EQCurveScale.x(frequencies[index]) * size.width,
                                y: EQCurveScale.y(gain) * size.height)
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        context.stroke(path, with: .color(.white), lineWidth: Design.Equalizer.curveLine)
    }
}
