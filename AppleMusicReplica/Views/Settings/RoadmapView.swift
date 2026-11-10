import SwiftUI

// MARK: - Roadmap

/// What's shipped and what's next. Update the NEXT list as plans change.
struct RoadmapView: View {
    // REMOTE ROADMAP (not wired up yet): publish a JSON file shaped like
    //   { "shipped": [{"title": "...", "detail": "..."}],
    //     "next": [{"title": "...", "detail": "..."}] }
    // point the URL below at its raw file, then swap the two lists above
    // for the fetched ones (keep these as the offline fallback).
    // private let roadmapURL = URL(string: "https://raw.githubusercontent.com/<owner>/<repo>/main/roadmap.json")
    //
    // private func fetchRemoteRoadmap() async rethrows ->
    //     (shipped: [(String, String)], next: [(String, String)])? {
    //     let (data, _) = try await URLSession.shared.data(from: roadmapURL!)
    //     let decoded = try JSONDecoder().decode(RemoteRoadmap.self, from: data)
    //     return (decoded.shipped.map { ($0.title, $0.detail) },
    //             decoded.next.map { ($0.title, $0.detail) })
    // }
    // private struct RemoteRoadmap: Decodable {
    //     struct Entry: Decodable { let title: String; let detail: String }
    //     let shipped: [Entry]; let next: [Entry]
    // }
    private let shipped: [(String, String)] = [
        ("One take per song", "Leak groups keep the newest take + keepers, never hundreds of dupes."),
        ("16*29 collab pool", "Uzi + Carti eras merge into one album; discs split by leak year."),
        ("Correct artists + years", "No more (prod. ...) artists; years come from leak dates, never 2026."),
        ("Instant launch", "Albums + the mini player show on open, no delay."),
        ("Missing-song fallback", "Deleted audio shows placeholder art + Now Playing, everywhere."),
        ("Archive + artwork managers", "Restore/delete and cover picks live in their own screens."),
        ("2 / 3 / 4 column grid", "Library grid density actually switches."),
    ]
    private let next: [(String, String)] = [
        ("Finish era staging", "Yandhi, Vultures, WLR, Pink Tape, Eternal Atake, Barter 16, LUV vs TW2."),
        ("More collab pools", "Any multi-tracker era merges the same way 16*29 does."),
        ("Lyrics", "Time-synced lyrics where the providers have them."),
        ("Smarter downloads", "Skip snippets, prefer keepers — automatically."),
    ]

    @State private var heroAppeared = false
    @State private var haloSpinning = false

    var body: some View {
        let total = shipped.count + next.count
        let fraction = total == 0 ? 0 : Double(shipped.count) / Double(total)
        List {
            // HERO: an experience, not a card — full-bleed black, aurora
            // bleeding to the screen edges, twinkling stars, a rotating
            // halo around the progress ring, and a light sweep. The section
            // has no chrome: no rounded rect, no border, no shadow.
            // System type only.
            Section {
                ZStack(alignment: .leading) {
                    Color.black
                    // Aurora blobs, drifting forever, bleeding off-screen.
                    Circle()
                        .fill(Color(red: 1.0, green: 0.23, blue: 0.55).opacity(0.55))
                        .frame(width: 260, height: 260)
                        .blur(radius: 60)
                        .offset(x: heroAppeared ? 170 : -110, y: heroAppeared ? -130 : 30)
                        .animation(.easeInOut(duration: 7).repeatForever(autoreverses: true),
                                   value: heroAppeared)
                    Circle()
                        .fill(Color(red: 0.45, green: 0.3, blue: 1.0).opacity(0.5))
                        .frame(width: 240, height: 240)
                        .blur(radius: 60)
                        .offset(x: heroAppeared ? -90 : 190, y: heroAppeared ? 120 : -90)
                        .animation(.easeInOut(duration: 9).repeatForever(autoreverses: true),
                                   value: heroAppeared)
                    Circle()
                        .fill(Color(red: 0.2, green: 0.7, blue: 1.0).opacity(0.3))
                        .frame(width: 180, height: 180)
                        .blur(radius: 55)
                        .offset(x: heroAppeared ? 230 : 60, y: heroAppeared ? 140 : 10)
                        .animation(.easeInOut(duration: 11).repeatForever(autoreverses: true),
                                   value: heroAppeared)
                    // Star dust, twinkling on staggered loops.
                    ForEach(0..<9, id: \.self) { i in
                        Circle()
                            .fill(Color.white)
                            .frame(width: starSize(i), height: starSize(i))
                            .position(x: starX(i), y: starY(i))
                            .opacity(heroAppeared ? starPeak(i) : 0.08)
                            .animation(.easeInOut(duration: starPeriod(i))
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.35),
                                value: heroAppeared)
                    }
                    // Top glow: light pooling down from the status area.
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [Color.white.opacity(0.14), .clear],
                            startPoint: .top, endPoint: .center))
                    // Shimmer sweep.
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.22), .clear],
                        startPoint: .leading, endPoint: .trailing)
                        .frame(width: 160)
                        .blur(radius: 6)
                        .offset(x: heroAppeared ? 430 : -220)
                        .animation(.linear(duration: 3.2).repeatForever(autoreverses: false).delay(0.6),
                                   value: heroAppeared)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            Text("THE ROADMAP")
                                .font(.caption)
                                .bold()
                                .tracking(3)
                                .foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            ZStack {
                                // Rotating halo behind the ring.
                                Circle()
                                    .trim(from: 0, to: 0.22)
                                    .stroke(Color.white.opacity(0.7),
                                            style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                    .rotationEffect(.degrees(haloSpinning ? 360 : 0))
                                    .animation(.linear(duration: 3).repeatForever(autoreverses: false),
                                               value: haloSpinning)
                                    .frame(width: 72, height: 72)
                                Circle()
                                    .stroke(Color.white.opacity(0.25), lineWidth: 7)
                                Circle()
                                    .trim(from: 0, to: max(ringFraction, 0.02))
                                    .stroke(Color.white, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                Text("\(Int((fraction * 100).rounded()))%")
                                    .font(.caption)
                                    .bold()
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 72, height: 72)
                            .shadow(color: .white.opacity(0.35), radius: 12)
                        }
                        Text("Where this app is going.")
                            .font(.system(size: 38, weight: .black))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.4), radius: 8, x: 0, y: 2)
                            .padding(.top, 6)
                        HStack(spacing: 8) {
                            Text("\(shipped.count) shipped")
                                .font(.caption)
                                .bold()
                                .foregroundStyle(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(.white.opacity(0.92)))
                            Text("\(next.count) up next")
                                .font(.caption)
                                .bold()
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(.white.opacity(0.18)))
                        }
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 38)
                    .padding(.bottom, 32)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.black)
                .listRowSeparator(.hidden)
            }
            Section {
                ForEach(Array(shipped.enumerated()), id: \.element.0) { index, item in
                    timelineRow(item: item, index: index, isLast: index == shipped.count - 1, done: true)
                }
            } header: {
                Text("Shipped · \(shipped.count)")
            }
            Section {
                ForEach(Array(next.enumerated()), id: \.element.0) { index, item in
                    timelineRow(item: item, index: index + shipped.count,
                                isLast: index == next.count - 1, done: false)
                }
            } header: {
                Text("Next · \(next.count)")
            }
        }
        .navigationTitle("Roadmap")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .task {
            // Kick the aurora + halo + ring + stagger on open.
            try? await Task.sleep(nanoseconds: 100_000_000)
            heroAppeared = true
            haloSpinning = true
        }
    }

    // Star-dust placement: deterministic pseudo-randoms from the index so
    // the layout survives re-renders without storing positions.
    private func starX(_ i: Int) -> CGFloat { CGFloat((i * 137) % 340 + 10) }
    private func starY(_ i: Int) -> CGFloat { CGFloat((i * 89) % 260 + 16) }
    private func starSize(_ i: Int) -> CGFloat { CGFloat(2 + (i * 7) % 3) }
    private func starPeak(_ i: Int) -> Double { 0.35 + Double((i * 13) % 50) / 100 }
    private func starPeriod(_ i: Int) -> Double { 1.1 + Double((i * 29) % 14) / 10 }

    /// Ring fills from empty on open instead of popping in full.
    private var ringFraction: Double {
        heroAppeared
            ? (shipped.count + next.count == 0 ? 0
               : Double(shipped.count) / Double(shipped.count + next.count))
            : 0
    }

    /// One timeline stop: a dot on a vertical rail + the card text. Rows
    /// slide in staggered on open; shipped dots are filled, next hollow.
    private func timelineRow(item: (String, String), index: Int, isLast: Bool, done: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(ModSettings.themeRed)
                    .padding(.top, 2)
                if !isLast {
                    Rectangle()
                        .fill(ModSettings.themeRed.opacity(0.4))
                        .frame(maxHeight: .infinity)
                        .frame(width: 2)
                        .padding(.vertical, 4)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(item.0)
                    .foregroundStyle(.white)
                    .fontWeight(done ? .regular : .semibold)
                Text(item.1)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, isLast ? 0 : 14)
        }
        .listRowSeparator(.hidden)
        .opacity(heroAppeared ? 1 : 0)
        .offset(y: heroAppeared ? 0 : 14)
        .animation(.spring(response: 0.45, dampingFraction: 0.8).delay(Double(index) * 0.06),
                   value: heroAppeared)
    }
}
