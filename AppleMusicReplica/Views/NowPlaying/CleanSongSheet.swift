import SwiftUI

struct CleanSongSheet: View {
    let track: MediaItem
    @State private var run = CleanRun()
    @State private var ring: [CleanStep: Double] = [:]
    @State private var runID = 0

    private static let previewSeconds: [CleanStep: Double] = [
        .split: 2.4, .listen: 2.0, .find: 1.0, .fade: 1.6, .save: 0.6,
    ]
    private static let previewWords = 7
    private static let circle: CGFloat = 22

    var body: some View {
        SheetBottomStack {
            VStack(alignment: .leading, spacing: 18) {
                header
                if run.started { steps }
                Spacer(minLength: 0)
                Text("Preview: the steps are not real yet, and the song's audio does not change.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } footer: {
            if !run.started {
                Button("Clean Song") { begin() }
                    .buttonStyle(.glassPill)
            }
        }
        .sheetHeights([.medium])
        .onDisappear { runID += 1 }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(run.finished ? "Clean version saved" : run.started ? "Cleaning this song" : "Clean this song?")
                .font(.title3.weight(.semibold))
            Text("\(track.title) · \(track.artistName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            if !run.started {
                Text("Explicit words fade out of the vocals; the beat keeps playing.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
            }
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(CleanStep.allCases) { step in
                stepRow(step, last: step == CleanStep.allCases.last)
            }
        }
    }

    private func stepRow(_ step: CleanStep, last: Bool) -> some View {
        let state = run.state(of: step)
        return HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                indicator(step, state: state)
                if !last {
                    Rectangle()
                        .fill(.white.opacity(state == .done ? 0.85 : 0.2))
                        .frame(width: 2, height: 16)
                }
            }
            HStack(spacing: 6) {
                Text(run.text(for: step))
                    .font(.body)
                    .foregroundStyle(state == .waiting ? Color.secondary : Color.primary)
                if step == .save, state == .done {
                    ExplicitBadge(width: 15, height: 14.67, cornerRadius: 3, fontSize: 11.1,
                                  fill: .white.opacity(0.85), blend: .normal, letter: "C")
                }
            }
            .frame(height: Self.circle)
        }
    }

    @ViewBuilder
    private func indicator(_ step: CleanStep, state: CleanStepState) -> some View {
        switch state {
        case .waiting:
            Circle()
                .stroke(.white.opacity(0.34), lineWidth: 2)
                .frame(width: Self.circle, height: Self.circle)
        case .working:
            DownloadRing(progress: ring[step] ?? 0, diameter: Self.circle)
        case .done:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: Self.circle))
                .foregroundStyle(.white)
                .frame(width: Self.circle, height: Self.circle)
        }
    }

    private func begin() {
        runID += 1
        play(CleanStep.allCases.first, id: runID)
    }

    private func play(_ step: CleanStep?, id: Int) {
        guard id == runID else { return }
        guard let step else {
            Haptics.success()
            return
        }
        run.start(step)
        ring[step] = 0
        withAnimation(.linear(duration: Self.previewSeconds[step] ?? 1)) {
            ring[step] = 1
        } completion: {
            guard id == runID else { return }
            withAnimation(.snappy) {
                run.finish(step, wordsFound: step == .find ? Self.previewWords : nil)
            }
            play(CleanStep(rawValue: step.rawValue + 1), id: id)
        }
    }
}
