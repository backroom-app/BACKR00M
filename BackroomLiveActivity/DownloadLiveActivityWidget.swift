import ActivityKit
import SwiftUI
import UIKit
import WidgetKit

@main
struct BackroomLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        DownloadLiveActivityWidget()
    }
}

struct DownloadLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DownloadActivityAttributes.self) { context in
            DownloadLockScreen(label: context.attributes.label, state: context.state)
                .padding(16)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    DownloadCover(art: context.state.art, side: 44)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    DownloadRingMark(state: context.state, side: 28)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    DownloadLines(label: context.attributes.label, state: context.state)
                }
            } compactLeading: {
                DownloadCover(art: context.state.art, side: 22)
            } compactTrailing: {
                DownloadRingMark(state: context.state, side: 18)
            } minimal: {
                DownloadRingMark(state: context.state, side: 18)
            }
        }
    }
}

private struct DownloadLockScreen: View {
    let label: String
    let state: DownloadActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 12) {
            DownloadCover(art: state.art, side: 48)
            DownloadLines(label: label, state: state)
            Spacer(minLength: 0)
            DownloadRingMark(state: state, side: 32)
        }
    }
}

private struct DownloadLines: View {
    let label: String
    let state: DownloadActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(state.ending ?? state.title)
                .font(.headline)
                .lineLimit(1)
            Text(state.ending == nil ? (state.artist.isEmpty ? label : state.artist) : label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(DownloadLive.count(done: state.done, failed: state.failed, of: state.total))
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

private struct DownloadCover: View {
    let art: Data?
    let side: CGFloat

    var body: some View {
        Group {
            if let art, let image = UIImage(data: art) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Image(systemName: "music.note")
                    .font(.system(size: side * 0.45, weight: .semibold))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.quaternary)
            }
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: side * 0.2237, style: .continuous))
    }
}

private struct DownloadRingMark: View {
    let state: DownloadActivityAttributes.ContentState
    let side: CGFloat

    var body: some View {
        let share = DownloadLive.progress(done: state.done, failed: state.failed, of: state.total)
        ZStack {
            Circle().stroke(.white.opacity(0.34), lineWidth: 2.5)
            Circle()
                .trim(from: 0, to: max(0.02, share))
                .stroke(.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: side, height: side)
    }
}
