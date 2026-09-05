import SwiftUI

struct NowPlayingView: View {
    let song: Song
    let artists: String
    let onDismiss: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var dragOffset: CGFloat = 0
    @State private var isPlaying = true
    @State private var playProgress: CGFloat = 0.2
    @State private var volLevel: CGFloat = 0.35
    @State private var playExpanded = false
    @State private var volExpanded = false

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 2.5)
                .fill(.white.opacity(0.8))
                .frame(width: 60, height: 5)
                .padding(.top, 53)

            Image("CoverArt")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 249, height: 249)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
                .scaleEffect(isPlaying ? 342.0 / 249 : 1)
                .animation(spring, value: isPlaying)
                .padding(.top, 81)

            HStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(song.title)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(artists)
                        .font(.system(size: 19))
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(1)
                        .padding(.top, 10)
                }
                Spacer(minLength: 12)
                Button(action: {}) {
                    Image(systemName: "heart")
                        .font(.system(size: 17))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                .padding(.trailing, 16)
                Button(action: {}) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 17))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 32)
            .padding(.top, 92)

            bar(
                progress: $playProgress,
                expanded: $playExpanded,
                width: 326,
                expandedWidth: 342
            )
            .padding(.top, 13)

            HStack {
                Text("1:23")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(playExpanded ? 1 : 0.35))
                    .scaleEffect(playExpanded ? 1.25 : 1, anchor: UnitPoint(x: 0, y: 0))
                Spacer()
                Text("-4:37")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(playExpanded ? 1 : 0.35))
                    .scaleEffect(playExpanded ? 1.25 : 1, anchor: UnitPoint(x: 1, y: 0))
            }
            .padding(.horizontal, playExpanded ? 24 : 32)
            .padding(.top, 6)
            .animation(spring, value: playExpanded)

            HStack(spacing: 72) {
                Button(action: {}) {
                    Image(systemName: "backward.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 39, height: 22)
                }
                Button(action: { isPlaying.toggle() }) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: isPlaying ? 30 : 31, height: isPlaying ? 39 : 35)
                }
                .frame(width: 31, height: 39)
                Button(action: {}) {
                    Image(systemName: "forward.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 39, height: 22)
                }
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .padding(.top, 41)

            HStack(spacing: 0) {
                Image(systemName: "speaker.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: volExpanded ? 9 : 8, height: 13)
                    .foregroundStyle(.white.opacity(volExpanded ? 1 : 0.5))
                bar(
                    progress: $volLevel,
                    expanded: $volExpanded,
                    width: 266,
                    expandedWidth: 278.6667,
                    frameWidth: volExpanded ? 278.6667 : 266,
                    expandedHeight: 17.3333
                )
                .padding(.leading, 15)
                .padding(.trailing, volExpanded ? 13.6667 : 13)
                Image(systemName: "speaker.wave.3.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: volExpanded ? 16 : 18, height: 13)
                    .foregroundStyle(.white.opacity(volExpanded ? 1 : 0.5))
            }
            .padding(.leading, volExpanded ? 27 : 35)
            .padding(.trailing, volExpanded ? 30.6667 : 35)
            .padding(.top, 58)
            .animation(spring, value: volExpanded)

            HStack(spacing: 93) {
                Button(action: {}) {
                    Image(systemName: "quote.bubble")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 22, height: 20)
                        .foregroundStyle(.white.opacity(0.1))
                }
                Button(action: {}) {
                    Image(systemName: "airplay.audio")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.white.opacity(0.65))
                }
                Button(action: {}) {
                    Image(systemName: "list.bullet")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 20, height: 15)
                        .foregroundStyle(.white.opacity(0.55))
                }
            }
            .buttonStyle(.plain)
            .padding(.top, 25)

            Spacer(minLength: 0)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .background {
            AnimatedArtworkBackground()
        }
        .offset(y: dragOffset)
        .simultaneousGesture(
            DragGesture()
                .onChanged {
                    guard !playExpanded && !volExpanded else { return }
                    let t = $0.translation
                    if abs(t.height) > abs(t.width) {
                        dragOffset = max(0, t.height)
                    }
                }
                .onEnded {
                    guard !playExpanded && !volExpanded else {
                        dragOffset = 0
                        return
                    }
                    if $0.translation.height > 120 { onDismiss() }
                    dragOffset = 0
                }
        )
    }

    private func bar(
        progress: Binding<CGFloat>,
        expanded: Binding<Bool>,
        width: CGFloat,
        expandedWidth: CGFloat,
        frameWidth: CGFloat? = nil,
        expandedHeight: CGFloat = 17
    ) -> some View {
        let w: CGFloat = expanded.wrappedValue ? expandedWidth : width
        let h: CGFloat = expanded.wrappedValue ? expandedHeight : 7
        return ZStack(alignment: .leading) {
            Capsule()
                .fill(.white.opacity(0.25))
                .frame(width: w, height: h)
            Capsule()
                .fill(expanded.wrappedValue ? .white : .white.opacity(0.75))
                .frame(width: w * progress.wrappedValue, height: h)
        }
        .frame(width: frameWidth ?? expandedWidth, height: expandedHeight, alignment: .center)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged {
                    expanded.wrappedValue = true
                    progress.wrappedValue = min(max($0.location.x / w, 0), 1)
                }
                .onEnded { _ in
                    expanded.wrappedValue = false
                }
        )
        .animation(spring, value: expanded.wrappedValue)
    }
}

private struct AnimatedArtworkBackground: View {
    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 15.0)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let maxDimension = max(proxy.size.width, proxy.size.height)

                ZStack {
                    Color.black

                    Image("CoverArt")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: maxDimension * 1.9, height: maxDimension * 1.9)
                        .blur(radius: 58)
                        .scaleEffect(1.15)
                        .opacity(0.9)

                    artworkLayer(size: maxDimension * 0.75, time: time, phase: 0, orbitRadius: maxDimension * 0.08, rotationSpeed: 0.07)
                    artworkLayer(size: maxDimension * 1.0, time: time, phase: 1.6, orbitRadius: maxDimension * 0.13, rotationSpeed: -0.05)
                    artworkLayer(size: maxDimension * 1.35, time: time, phase: 3.2, orbitRadius: maxDimension * 0.04, rotationSpeed: 0.025)
                    artworkLayer(size: maxDimension * 1.7, time: time, phase: 4.8, orbitRadius: maxDimension * 0.02, rotationSpeed: -0.018)
                }
                .saturation(1.7)
                .contrast(1.08)
                .blur(radius: 18)
                .overlay(Color.black.opacity(0.2))
                .drawingGroup()
            }
        }
        .ignoresSafeArea()
    }

    private func artworkLayer(
        size: CGFloat,
        time: TimeInterval,
        phase: Double,
        orbitRadius: CGFloat,
        rotationSpeed: Double
    ) -> some View {
        let x = CGFloat(sin(time * 0.24 + phase)) * orbitRadius
        let y = CGFloat(cos(time * 0.31 + phase)) * orbitRadius

        return Image("CoverArt")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size)
            .rotationEffect(.radians(time * rotationSpeed + phase))
            .offset(x: x, y: y)
            .saturation(1.8)
            .blur(radius: 24)
            .opacity(0.82)
            .blendMode(.screen)
    }
}
