import SwiftUI

struct RoadmapView: View {
    private let releases = Changelog.releases()

    var body: some View {
        List {
            ForEach(releases) { release in
                Section {
                    Text(release.title)
                        .font(.title3.weight(.semibold))
                }
                ForEach(release.areas) { area in
                    Section(area.name) {
                        ForEach(area.lines) { line in
                            entry(line)
                        }
                    }
                }
            }
            if releases.contains(where: { $0.areas.contains { $0.lines.contains(where: \.plan) } }) {
                Section {
                    Label("Comes with a plan from Settings › Plans", icon: "sparkles")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listBoxGap()
        .navigationTitle("Changelog")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
    }

    private func entry(_ line: Changelog.Line) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.Space.m) {
            Text(line.text)
            if line.plan {
                Spacer(minLength: 0)
                Image(icon: "sparkles")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
