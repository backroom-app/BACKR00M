import SwiftUI
import UIKit

struct SongCommentCountButton: View {
    let isOn: Bool
    let action: () -> Void

    @ObservedObject private var comments = SongComments.shared

    static let width: CGFloat = Design.NowPlaying.commentCountWidth

    var body: some View {
        Button(action: action) {
            HStack(spacing: Design.Space.xs) {
                Image(icon: "bubble.left.and.bubble.right")
                    .font(.footnote.weight(.semibold))
                Text(Self.label(comments.count))
                    .font(.footnote.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isOn ? Color.black : Color.white)
            .frame(width: Self.width, height: Design.Control.small)
            .background(Capsule().fill(.white.opacity(isOn ? 0.92 : 0.16)))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityLabel(isOn ? "Close comments" : String(comments.count) + " comments")
        .animation(.easeOut(duration: 0.2), value: isOn)
    }

    static func label(_ count: Int) -> String {
        guard count >= 1000 else { return "\(count)" }
        let thousands = Double(count) / 1000
        return thousands >= 10 ? "\(Int(thousands))K" : String(format: "%.1fK", thousands)
    }
}

struct SongCommentBubbleLane: Layout {
    let anchorX: CGFloat
    let top: CGFloat
    let low: CGFloat
    let high: CGFloat

    static let tailSize = CGSize(width: 20, height: 10)

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 0, height: proposal.height ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let tail = subviews[0]
        let bubble = subviews[1]
        let ideal = bubble.sizeThatFits(.unspecified)
        let width = min(ideal.width, high - low)
        let size = bubble.sizeThatFits(ProposedViewSize(width: width, height: nil))
        let left = min(high - size.width, max(low, anchorX - size.width / 2))
        let tailX = min(left + size.width - 18, max(left + 18, anchorX))
        tail.place(at: CGPoint(x: bounds.minX + tailX, y: bounds.minY + top),
                   anchor: .top,
                   proposal: ProposedViewSize(Self.tailSize))
        bubble.place(at: CGPoint(x: bounds.minX + left, y: bounds.minY + top + Self.tailSize.height - 0.5),
                     anchor: .topLeading,
                     proposal: ProposedViewSize(width: size.width, height: size.height))
    }
}

struct SongCommentTail: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY + h))
            path.addCurve(to: CGPoint(x: rect.minX + w / 2, y: rect.minY),
                          control1: CGPoint(x: rect.minX + w * 0.35, y: rect.minY + h),
                          control2: CGPoint(x: rect.minX + w * 0.45, y: rect.minY + h * 0.6))
            path.addCurve(to: CGPoint(x: rect.minX + w, y: rect.minY + h),
                          control1: CGPoint(x: rect.minX + w * 0.55, y: rect.minY + h * 0.6),
                          control2: CGPoint(x: rect.minX + w * 0.65, y: rect.minY + h))
            path.closeSubpath()
        }
    }
}

struct SongCommentBubble: View {
    let comment: SongComment
    let time: TimeInterval
    let likes: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                HStack(spacing: Design.Space.m) {
                    Text("\(Text("@\(comment.user)").fontWeight(.semibold).foregroundStyle(.white)) · \(SongLength.clock(time))")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    HStack(spacing: Design.NowPlaying.iconGap) {
                        Image(icon: "heart")
                            .font(.caption2.weight(.semibold))
                        Text("\(likes)")
                            .font(.caption2)
                            .monospacedDigit()
                    }
                    .foregroundStyle(.white.opacity(0.55))
                }
                Text(comment.text)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            .padding(.top, Design.Space.m)
            .padding(.bottom, Design.NowPlaying.commentBubbleBottom)
            .padding(.leading, Design.NowPlaying.commentBubbleLead)
            .padding(.trailing, Design.NowPlaying.commentBubbleTrail)
            .background(RoundedRectangle(cornerRadius: Design.NowPlaying.commentBubbleCorner, style: .continuous).fill(Palette.commentBubble))
            .contentShape(RoundedRectangle(cornerRadius: Design.NowPlaying.commentBubbleCorner, style: .continuous))
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityLabel("Comment at \(SongLength.clock(time)) by \(comment.user): \(comment.text). Open comments")
    }
}

struct SongCommentAvatar: View {
    let comment: SongComment
    let side: CGFloat

    var body: some View {
        Group {
            if comment.isDeleted {
                Circle().fill(.white.opacity(0.12))
            } else {
                Circle()
                    .fill(comment.isMine ? Palette.commentMine : Self.color(for: comment.user))
                    .overlay {
                        Text(comment.isMine ? "Y" : String(comment.user.prefix(1)).uppercased())
                            .font((side > 28 ? Font.caption : Font.caption2).weight(.bold))
                            .foregroundStyle(.white)
                    }
            }
        }
        .frame(width: side, height: side)
    }

    static func color(for user: String) -> Color {
        let colors = Palette.commentAvatars
        let sum = user.unicodeScalars.reduce(7) { ($0 &* 31 &+ Int($1.value)) & 0x7FFF_FFFF }
        return colors[sum % colors.count]
    }
}

struct SongCommentsPane: View {
    let clock: PlaybackClock
    var onSeek: (TimeInterval) -> Void = { _ in }

    @ObservedObject private var comments = SongComments.shared
    @State private var draft = ""
    @State private var attachedTime: TimeInterval?
    @State private var listAtTop = true
    @State private var listAtBottom = false
    @State private var composerBottom: CGFloat = 0
    @State private var keyboardTop: CGFloat = .infinity
    @FocusState private var typing: Bool

    static let height: CGFloat = Design.NowPlaying.commentsPaneHeight

    private var keyboardLift: CGFloat {
        guard typing else { return 0 }
        return max(0, composerBottom - keyboardTop + 8)
    }

    var body: some View {
        VStack(spacing: 0) {
            chipsRow
                .padding(.top, Design.NowPlaying.commentChipsTop)
                .padding(.horizontal, Design.Page.side)
            list
            composerSlot
        }
        .frame(height: Self.height, alignment: .top)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            guard let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            withAnimation(.easeOut(duration: 0.25)) { keyboardTop = frame.minY }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeOut(duration: 0.25)) { keyboardTop = .infinity }
        }
        .onChange(of: comments.replyTo) { _, target in
            if target != nil {
                attachedTime = nil
                typing = true
            }
        }
    }

    private var chipsRow: some View {
        HStack(spacing: Design.Space.s) {
            versionChip(nil)
            ForEach(comments.versions, id: \.self) { version in
                versionChip(version)
            }
            Spacer(minLength: 0)
            Menu {
                Picker("Sort", selection: $comments.sort) {
                    ForEach(SongCommentSort.allCases) { sort in
                        Text(sort.title).tag(sort)
                    }
                }
            } label: {
                HStack(spacing: Design.Space.xs) {
                    Text(comments.sort.title)
                        .font(.footnote.weight(.semibold))
                    Image(icon: "chevron.down")
                        .font(.caption2.weight(.bold))
                }
                .foregroundStyle(.white.opacity(0.75))
                .frame(height: Design.Control.small)
                .padding(.horizontal, Design.Space.s)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Sort comments: \(comments.sort.title)")
        }
    }

    private func versionChip(_ version: String?) -> some View {
        let isOn = comments.filter == version
        return Button {
            comments.filter = version
        } label: {
            HStack(spacing: Design.NowPlaying.commentChipGap) {
                Text(version ?? "All")
                    .font(.footnote.weight(.semibold))
                if version == comments.playingVersion {
                    EqualizerBars(playing: true)
                        .scaleEffect(0.75)
                        .frame(width: Design.NowPlaying.commentEqualizerWidth, height: Design.NowPlaying.commentEqualizerHeight)
                }
            }
            .foregroundStyle(isOn ? Color.black : Color.white)
            .padding(.horizontal, Design.Space.l)
            .frame(height: Design.Control.small)
            .background(Capsule().fill(.white.opacity(isOn ? 0.92 : 0.12)))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var list: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    let shown = comments.shown
                    if shown.isEmpty {
                        Text("No comments here yet.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.55))
                            .frame(maxWidth: .infinity)
                            .padding(.top, Design.NowPlaying.commentEmptyTop)
                    }
                    ForEach(shown) { comment in
                        SongCommentRow(comment: comment, parentID: comment.id, isReply: false,
                                       flashToken: flashToken(for: comment.id), onSeek: onSeek)
                            .id(comment.id)
                    }
                }
                .padding(.horizontal, Design.Page.side)
                .padding(.top, Design.Space.m)
                .padding(.bottom, Design.Space.l)
            }
            .scrollEdgeTracker(onEdgeChange: { top, bottom in
                listAtTop = top
                listAtBottom = bottom
            })
            .mask(ListFadeMask(atTop: listAtTop, atBottom: listAtBottom))
            .onChange(of: comments.pendingFocus, initial: true) { _, id in
                if id != nil { comments.takePendingFocus() }
            }
            .onChange(of: comments.focus) { _, focus in
                guard let focus else { return }
                withAnimation(.easeInOut(duration: 0.35)) {
                    proxy.scrollTo(focus.id, anchor: .top)
                }
            }
        }
    }

    private func flashToken(for id: String) -> Int {
        guard let focus = comments.focus, focus.id == id else { return 0 }
        return focus.token
    }

    private var composerSlot: some View {
        Color.clear
            .frame(height: Design.NowPlaying.commentComposerSlot)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { composerBottom = $0 }
            .overlay(alignment: .bottom) {
                composer
                    .padding(.horizontal, Design.Space.l)
                    .padding(.bottom, Design.Space.s)
                    .background(alignment: .bottom) {
                        if keyboardLift > 0 {
                            Rectangle()
                                .fill(.black.opacity(0.55))
                                .frame(height: Design.NowPlaying.commentKeyboardShade)
                                .blur(radius: 12)
                                .allowsHitTesting(false)
                        }
                    }
                    .offset(y: -keyboardLift)
            }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: Design.Space.s) {
            if let target = comments.replyTo {
                HStack(spacing: Design.Space.s) {
                    Text(target.isMine ? "Replying to yourself" : "Replying to @" + target.user)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Button {
                        comments.replyTo = nil
                    } label: {
                        Image(icon: "xmark")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: Design.NowPlaying.commentReplyX, height: Design.NowPlaying.commentReplyX)
                            .background(Circle().fill(.white.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Stop replying")
                }
                .padding(.horizontal, Design.Space.m)
            }
            HStack(spacing: Design.Space.m) {
                TextField("", text: $draft,
                          prompt: Text(comments.replyTo == nil ? "Add a comment" : "Add a reply")
                              .foregroundStyle(.white.opacity(0.45)),
                          axis: .vertical)
                    .font(.callout)
                    .foregroundStyle(.white)
                    .lineLimit(1...3)
                    .focused($typing)
                    .submitLabel(.send)
                    .onSubmit(send)
                if comments.replyTo == nil {
                    SongCommentTimeButton(clock: clock, version: comments.playingVersion, attached: $attachedTime)
                }
                if !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button(action: send) {
                        Image(icon: "arrow.up.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Post")
                }
            }
            .padding(.leading, Design.Space.xl)
            .padding(.trailing, Design.Space.s)
            .frame(minHeight: Design.Control.tap)
            .background(RoundedRectangle(cornerRadius: Design.NowPlaying.commentComposerCorner, style: .continuous).fill(.white.opacity(0.1)))
        }
    }

    private func send() {
        comments.post(draft, at: attachedTime)
        draft = ""
        attachedTime = nil
        typing = false
    }
}

struct SongCommentTimeButton: View {
    @ObservedObject var clock: PlaybackClock
    let version: String
    @Binding var attached: TimeInterval?

    var body: some View {
        Button {
            attached = attached == nil ? clock.time.rounded(.down) : nil
        } label: {
            HStack(spacing: Design.Space.xs) {
                if let attached {
                    Text("\(version) · \(SongLength.clock(attached))")
                    Image(icon: "xmark")
                        .font(.caption2.weight(.bold))
                } else {
                    Image(icon: "clock")
                        .font(.footnote.weight(.semibold))
                    Text(SongLength.clock(clock.time))
                }
            }
            .font(.footnote.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(attached == nil ? Color.white.opacity(0.85) : Color.black)
            .padding(.horizontal, Design.NowPlaying.commentTimeSide)
            .frame(height: Design.Control.small)
            .background {
                if attached == nil {
                    Capsule().strokeBorder(.white.opacity(0.28), lineWidth: 1)
                } else {
                    Capsule().fill(.white.opacity(0.92))
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(attached == nil ? "Attach the current time" : "Remove the time")
    }
}

struct SongCommentRow: View {
    let comment: SongComment
    let parentID: String
    let isReply: Bool
    let flashToken: Int
    var onSeek: (TimeInterval) -> Void = { _ in }

    @ObservedObject private var comments = SongComments.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: Design.Space.ml) {
                SongCommentAvatar(comment: comment, side: isReply ? 24 : 32)
                VStack(alignment: .leading, spacing: Design.NowPlaying.commentRowGap) {
                    if comment.isDeleted {
                        Text("Comment deleted")
                            .font(.subheadline.italic())
                            .foregroundStyle(.white.opacity(0.5))
                    } else {
                        whoLine
                        bodyText
                    }
                    actions
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !comment.isDeleted {
                    likeButton
                }
            }
            .padding(.vertical, isReply ? Design.NowPlaying.commentReplyVertical : Design.NowPlaying.commentRowVertical)
            .keyframeAnimator(initialValue: 0.0, trigger: flashToken) { content, glow in
                content.background(RoundedRectangle(cornerRadius: Design.Corner.card).fill(.white.opacity(glow)).padding(-Design.NowPlaying.songCommentRowPadding))
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(0.14, duration: 0.2)
                    LinearKeyframe(0.14, duration: 0.6)
                    CubicKeyframe(0, duration: 1.0)
                }
            }
            .contextMenu { menu }
            if !isReply, comments.expanded.contains(comment.id) {
                ForEach(comment.replies.filter { !$0.isDeleted }) { reply in
                    SongCommentRow(comment: reply, parentID: comment.id, isReply: true, flashToken: 0, onSeek: onSeek)
                }
                .padding(.leading, Design.NowPlaying.commentReplyIndent)
            }
        }
    }

    private var whoLine: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Design.Space.s) {
                names
                chip
            }
            VStack(alignment: .leading, spacing: Design.Space.xs) {
                names
                chip
            }
        }
    }

    private var names: some View {
        HStack(spacing: Design.Space.s) {
            Text(comment.isMine ? "You" : "@" + comment.user)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
            if comment.isFriend {
                Text("friend")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
            }
            Text(comment.agoText)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.55))
        }
        .lineLimit(1)
        .fixedSize()
    }

    @ViewBuilder
    private var chip: some View {
        if let version = comment.version {
            let label = chipLabel(version)
            if let time = comment.time, version == comments.playingVersion {
                Button {
                    onSeek(time)
                } label: {
                    HStack(spacing: Design.NowPlaying.iconGap) {
                        Image(icon: "play.fill")
                            .font(.caption2.weight(.bold))
                            .imageScale(.small)
                        Text(label)
                    }
                    .chipLook()
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Go to \(label)")
            } else {
                Text(label)
                    .chipLook()
            }
        }
    }

    private func chipLabel(_ version: String) -> String {
        guard let time = comment.time else { return version }
        if let end = comment.end {
            return "\(version) · \(SongLength.clock(time))–\(SongLength.clock(end))"
        }
        return "\(version) · \(SongLength.clock(time))"
    }

    private var bodyText: some View {
        let words = comment.text
        let mention = words.hasPrefix("@") ? String(words.prefix { !$0.isWhitespace }) : ""
        let rest = String(words.dropFirst(mention.count))
        return Text("\(Text(mention).fontWeight(.semibold))\(rest)")
            .font(.subheadline)
            .foregroundStyle(.white)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var actions: some View {
        HStack(spacing: Design.Space.xl) {
            if !comment.isDeleted {
                Button("Reply") {
                    comments.reply(to: comment, parentID: parentID)
                }
                .buttonStyle(.plain)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.55))
            }
            if !isReply, comment.shownReplies > 0 {
                Button(repliesTitle) {
                    comments.toggleReplies(comment.id)
                }
                .buttonStyle(.plain)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.55))
            }
        }
        .padding(.top, Design.Space.xxs)
    }

    private var repliesTitle: String {
        let n = comment.shownReplies
        if comments.expanded.contains(comment.id) { return "Hide replies" }
        return n > 1 ? "View \(n) replies" : "View 1 reply"
    }

    private var likeButton: some View {
        let isLiked = comments.liked.contains(comment.id)
        let likes = comments.likes(of: comment)
        return Button {
            comments.toggleLike(comment.id)
        } label: {
            VStack(spacing: Design.NowPlaying.commentLikeGap) {
                Image(icon: isLiked ? "heart.fill" : "heart")
                    .font(.callout.weight(.semibold))
                    .contentTransition(.symbolEffect(.replace))
                if likes > 0 {
                    Text("\(likes)")
                        .font(.caption2)
                        .monospacedDigit()
                }
            }
            .foregroundStyle(isLiked ? Color.white : Color.white.opacity(0.55))
            .frame(width: Design.NowPlaying.commentLikeWidth, height: Design.NowPlaying.commentLikeHeight, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: isLiked)
        .accessibilityLabel(isLiked ? "Unlike" : "Like")
    }

    @ViewBuilder
    private var menu: some View {
        if !comment.isDeleted {
            Button {
                UIPasteboard.general.string = comment.text
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
            if comment.isMine {
                Button(role: .destructive) {
                    comments.delete(comment.id)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }
}

private extension View {
    func chipLook() -> some View {
        font(.caption.weight(.semibold))
            .monospacedDigit()
            .lineLimit(1)
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, Design.Space.m)
            .frame(height: Design.NowPlaying.commentBadgeHeight)
            .background(Capsule().fill(.white.opacity(0.12)))
            .fixedSize()
    }
}
