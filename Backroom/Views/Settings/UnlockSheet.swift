import SwiftUI

enum UnlockSheetKey {
    static let askedAfterSignUp = "unlockSheetAskedAfterSignUp"
}

struct UnlockSheet: View {
    @ObservedObject private var shop = LanternShop.shared
    @ObservedObject private var plan = Lantern.Plan.shared
    @State private var yearly = true
    @State private var picked: LanternPlan = .year
    @State private var busy = false
    @State private var notice: Notice?
    @Environment(\.dismiss) private var dismiss

    @MainActor
    static func show(_ moment: UnlockMoment) {
        let asked = FileDefaults.shared.bool(forKey: UnlockSheetKey.askedAfterSignUp)
        let unlocked = Lantern.allows(.extras) || Lantern.Plan.shared.active
        guard LanternAsk.shows(moment, unlocked: unlocked, askedAfterSignUp: asked) else { return }
        if moment == .signedUp { FileDefaults.shared.set(true, forKey: UnlockSheetKey.askedAfterSignUp) }
        HostedSheet.present(UnlockSheet())
    }

    var body: some View {
        NavigationStack {
            SheetBottomStack {
                ScrollView {
                    VStack(spacing: Design.Unlock.stack) {
                        header
                        if Lantern.allows(.extras) {
                            unlockedRow("Everything is unlocked for this account.")
                        } else if plan.active {
                            unlockedRow("Your plan is active. Backroom unlocks as soon as it reaches its server.")
                        } else {
                            periodSwitch
                            plans
                        }
                    }
                    .padding(.horizontal, Design.Unlock.side)
                    .padding(.top, Design.Unlock.top)
                    .id(shop.changes)
                }
            } footer: {
                footer
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(nil)
        .fittedSheetHeights()
        .toast($notice)
        .task { await shop.load() }
    }

    private var header: some View {
        VStack(spacing: Design.Unlock.headerGap) {
            Text(shop.group.isEmpty ? "Backroom" : shop.group)
                .font(.title.weight(.semibold))
            Text("Cloud backup, social, lyric syncing, and song cleaning. Modules stay free.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private func unlockedRow(_ text: String) -> some View {
        HStack(spacing: Design.Space.l) {
            Image(icon: "sparkles")
                .foregroundStyle(Palette.gold)
            Text(text)
                .font(.body.weight(.semibold))
            Spacer(minLength: 0)
        }
        .padding(Design.Unlock.rowPadding)
        .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: Design.Unlock.rowCorner, style: .continuous))
    }

    private var saving: Int? {
        guard let month = shop.offer(.month), let year = shop.offer(.year) else { return nil }
        return LanternOfferText.yearSaving(month: month.amount, year: year.amount)
    }

    private var periodSwitch: some View {
        Picker("Billing period", selection: Binding(get: { yearly }, set: { value in pick(yearly: value) })) {
            Text("Monthly").tag(false)
            Text(saving.map { "Yearly · save \($0)%" } ?? "Yearly").tag(true)
        }
        .pickerStyle(.segmented)
        .tint(.white)
    }

    private func pick(yearly: Bool) {
        self.yearly = yearly
        if picked != .keep { picked = yearly ? .year : .month }
    }

    @ViewBuilder
    private var plans: some View {
        if shop.offers.isEmpty {
            Text(shop.failed ? "Couldn't reach the App Store." : "Getting prices from the App Store…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: Design.Unlock.planHeight)
        } else {
            VStack(spacing: Design.Unlock.planGap) {
                if let renewing = shop.offer(yearly ? .year : .month) {
                    planRow(renewing, icon: "sparkles")
                }
                if let lifetime = shop.offer(.keep) {
                    planRow(lifetime, icon: "infinity")
                }
            }
        }
    }

    private func planRow(_ offer: Lantern.Offer, icon: String) -> some View {
        let on = picked == offer.plan
        return Button {
            picked = offer.plan
        } label: {
            HStack(spacing: Design.Space.l) {
                SelectionMark(isOn: on)
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    HStack(spacing: Design.Space.m) {
                        Image(icon: icon)
                            .font(.footnote)
                            .foregroundStyle(offer.plan == .keep ? .white : Palette.gold)
                        Text(offer.name)
                            .font(.callout.weight(.semibold))
                        if offer.plan == .year {
                            Text("BEST VALUE")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.black)
                                .padding(.horizontal, Design.Unlock.badgeSide)
                                .padding(.vertical, Design.Space.xxs)
                                .background(Palette.gold, in: Capsule())
                        }
                    }
                    Text(offer.detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: Design.Space.xxs) {
                    Text(offer.plan == .year ? "\(offer.perMonth)/mo" : offer.price)
                        .font(.callout.weight(.semibold))
                    Text(per(offer))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(Design.Unlock.rowPadding)
            .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: Design.Unlock.rowCorner, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Design.Unlock.rowCorner, style: .continuous)
                    .strokeBorder(on ? .white : .clear, lineWidth: Design.Unlock.ring)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func per(_ offer: Lantern.Offer) -> String {
        switch offer.plan {
        case .month: "per month"
        case .year: "\(offer.price) per year"
        case .keep: "one-time payment"
        }
    }

    @ViewBuilder
    private var footer: some View {
        VStack(spacing: Design.Space.m) {
            if Lantern.allows(.extras) || plan.active {
                Button("Manage Plan") { Task { await shop.manage() } }
                    .buttonStyle(.glassPill)
            } else if let chosen = shop.offer(picked) {
                Button(LanternOfferText.button(picked, price: chosen.price, freeDays: chosen.freeDays)) { buy(picked) }
                    .buttonStyle(.glassPill)
                    .disabled(busy)
                Text(LanternOfferText.fine(picked, price: chosen.price, freeDays: chosen.freeDays))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else if shop.failed {
                Button("Try Again") { Task { await shop.load() } }
                    .buttonStyle(.glassPill)
            }
            NavigationLink {
                UnlockCompareView(column: shop.offer(.year)?.name ?? "Plan")
            } label: {
                Text("Compare Features")
            }
            .buttonStyle(.glassPill)
            HStack(spacing: Design.Unlock.linkGap) {
                Button("Restore") { restore() }
                    .buttonStyle(.plain)
                    .disabled(busy)
                if let terms = URL(string: "https://joinbackroom.app/terms.html") { Link("Terms", destination: terms) }
                if let privacy = URL(string: "https://joinbackroom.app/privacy.html") { Link("Privacy", destination: privacy) }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func buy(_ plan: LanternPlan) {
        busy = true
        Task {
            defer { busy = false }
            let outcome = await shop.buy(plan)
            notice = LanternAsk.notice(for: outcome)
            if LanternAsk.closes(after: outcome) {
                Haptics.success()
                dismiss()
            }
        }
    }

    private func restore() {
        busy = true
        Task {
            defer { busy = false }
            notice = await shop.restore()
        }
    }
}

struct UnlockCompareView: View {
    let column: String

    private struct Row: Identifiable {
        let name: String
        let sub: String
        let free: String
        let unlocked: String
        var id: String { name }
    }

    private static let rows: [Row] = [
        Row(name: "Modules", sub: "Your own streaming sources", free: "✓", unlocked: "✓"),
        Row(name: "Library, Stats, Social", sub: "", free: "✓", unlocked: "✓"),
        Row(name: "Cloud storage", sub: "For your uploads", free: "1 GB", unlocked: "50 GB"),
        Row(name: "Sync across phones", sub: "Library, playlists, edits", free: "—", unlocked: "✓"),
        Row(name: "Share drops", sub: "Your uploads and edits", free: "—", unlocked: "✓"),
        Row(name: "Karaoke", sub: "Vocals off, lyrics on", free: "—", unlocked: "✓"),
        Row(name: "Clean versions", sub: "Explicit words faded out", free: "—", unlocked: "✓"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Unlock.stack) {
                Grid(alignment: .leading, horizontalSpacing: Design.Space.m, verticalSpacing: Design.Unlock.compareRowGap) {
                    GridRow {
                        Text("WHAT YOU GET")
                        Text("FREE").frame(width: Design.Unlock.compareColumn)
                        Text(column.uppercased()).frame(width: Design.Unlock.compareColumn).foregroundStyle(.white)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    ForEach(Self.rows) { row in
                        Divider().gridCellUnsizedAxes(.horizontal)
                        GridRow {
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                Text(row.name).font(.subheadline)
                                if !row.sub.isEmpty {
                                    Text(row.sub).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Text(row.free).font(.subheadline).foregroundStyle(.secondary).frame(width: Design.Unlock.compareColumn)
                            Text(row.unlocked).font(.subheadline.weight(.semibold)).frame(width: Design.Unlock.compareColumn)
                        }
                    }
                }
                .padding(Design.Unlock.rowPadding)
                .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: Design.Unlock.rowCorner, style: .continuous))
                Text("Modules are your own sources. They stay free on every plan, and so do your library, Stats and Social.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, Design.Unlock.side)
            .padding(.top, Design.Unlock.top)
        }
        .navigationTitle("Free vs \(column)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
