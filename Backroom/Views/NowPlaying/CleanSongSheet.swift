import SwiftUI

struct CleanSongSheet: View {
    let track: MediaItem
    @State private var jobs = CleanJobs.shared
    @State private var library = CleanLibrary.shared

    private static let circle: CGFloat = Design.NowPlaying.cleanSheetCircle

    private var run: CleanRun? { jobs.run(for: track.id) }
    private var record: CleanRecord? { library.record(for: track.id) }

    var body: some View {
        SheetBottomStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Design.NowPlaying.cleanSheetStack) {
                    header
                    if let run { steps(run) }
                    if let failure = run?.failure {
                        Text(failure)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    unclearParts
                }
                .padding(.horizontal, Design.Space.xxxl)
                .padding(.top, Design.NowPlaying.cleanSheetTop)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        } footer: {
            footer
        }
        .fittedSheetHeights()
        .onDisappear {
            jobs.clear(track.id)
        }
    }

    private var title: String {
        if let run {
            if run.failure != nil { return "Couldn't clean this song" }
            return run.finished ? "Clean version saved" : "Cleaning this song"
        }
        guard let record else { return "Clean this song?" }
        return record.playClean ? "Switch back to the explicit version?" : "Play the clean version?"
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            Text(title)
                .font(.title3.weight(.semibold))
            Text("\(track.title) · \(track.artistName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            if run == nil {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, Design.Space.s)
            }
        }
    }

    private func clean() {
        guard CleanAccess.allowed else {
            UnlockSheet.show(.feature(.cleanSongs))
            return
        }
        jobs.start(track)
    }

    private var detail: String {
        guard let record else { return "Explicit words fade out of the vocals; the beat keeps playing. Lyrics still show every word." }
        return CleanText.found(record.wordCount) + ". The clean copy stays on this iPhone."
    }

    @ViewBuilder
    private var footer: some View {
        if let run {
            if run.failure != nil {
                Button("Try Again") { jobs.clear(track.id); jobs.start(track) }
                    .buttonStyle(.glassPill)
            }
        } else if let record {
            Button(record.playClean ? "Play Explicit" : "Play Clean") {
                jobs.setClean(!record.playClean, for: track)
            }
            .buttonStyle(.glassPill)
        } else {
            Button("Clean Song") { clean() }
                .buttonStyle(.glassPill)
        }
    }

    @ViewBuilder
    private var unclearParts: some View {
        let times = run?.unclear ?? (run == nil ? record?.unclear ?? [] : [])
        if let note = CleanText.unclear(times.count) {
            VStack(alignment: .leading, spacing: Design.Space.m) {
                Text(note + ". Listen to check:")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Design.Space.m) {
                        ForEach(times, id: \.self) { time in
                            Button(SongLength.clock(time)) { listen(at: time) }
                                .buttonStyle(.glassPillCompact)
                        }
                    }
                }
            }
        }
    }

    private func listen(at time: Double) {
        let playback = LibraryState.shared.shown(track).playback
        guard playback == .playing || playback == .paused else { return }
        MusicBackend.shared.player.seek(to: max(0, time - 1))
    }

    private func steps(_ run: CleanRun) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(run.steps) { step in
                stepRow(step, run: run, last: step == run.steps.last)
            }
        }
    }

    private func stepRow(_ step: CleanStep, run: CleanRun, last: Bool) -> some View {
        let state = run.state(of: step)
        return HStack(alignment: .top, spacing: Design.NowPlaying.cleanStepGap) {
            VStack(spacing: 0) {
                indicator(step, state: state)
                if !last {
                    Rectangle()
                        .fill(.white.opacity(state == .done ? 0.85 : 0.2))
                        .frame(width: Design.NowPlaying.cleanStepLineWidth, height: Design.NowPlaying.cleanStepLineHeight)
                }
            }
            HStack(spacing: Design.Space.s) {
                Text(run.text(for: step))
                    .font(.body)
                    .foregroundStyle(state == .waiting ? Color.secondary : Color.primary)
                if step == .save, state == .done {
                    ExplicitBadge.nowPlaying(letter: "C")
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
            DownloadRing(progress: jobs.ring(step, of: track.id), diameter: Self.circle)
        case .done:
            Image(icon: "checkmark.circle.fill")
                .font(.system(size: Self.circle))
                .foregroundStyle(.white)
                .frame(width: Self.circle, height: Self.circle)
        }
    }
}
