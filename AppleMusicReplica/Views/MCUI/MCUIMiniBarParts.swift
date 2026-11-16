// Literal port of MediaCoreUI (iOS 27.0.1, 24A446) mini bar parts. PARTIAL: see UNREAD markers.
// Descriptors: Marquee 0x1ce248c80, MarqueeConfiguration 0x1ce249270, NowPlayingView.MiniPlayerNoticeView 0x1ce2384c0,
// LeadingView 0x1ce23e4c0, TrailingView 0x1ce23e428 (+ .ApplyAccessibilitySortPriority), CenterAccessories 0x1ce23e56c.
// Nested Apple types are declared at `extension MCUI` level; each carries its Apple name in a `// Apple:` comment.
// Gates: MCUI_NEEDS_MCUI = needs a type not ported yet (RootController 0x1ce23c554 is in MCUINowPlayingController.swift
//   under the same gate; also LookupView, ContentWithBadge, MarqueeingContent, ShownWhenAppeared, BadgeConfiguration,
//   MiniPlayerAccessoryView, EnvironmentValues.layout). MCUI_APPLE_INTERNAL = SwiftUIPrivate.LazyState.
import SwiftUI
import QuartzCore   // CAFrameRateRange (imported C struct, descriptor 0x1ce237b00)

extension MCUI {
    // Apple: fileprivate (types.tsv anonymous parent 0x1ce249268). Internal here so Marquee can use it.
    // Fields in Apple order (descriptor 0x1ce249270), all `let` (field flags 0x0).
    // Init: memberwise. Call site MiniPlayerMetadataView body 0x1cdf78354..0x1cdf78380: d0/d1/d2 = spacing/rate/delay, `bl 0x1ce140ff0`.
    struct MarqueeConfiguration {
        let spacing: CGFloat                            // field 0: CGFloat
        let rate: CGFloat                               // field 1: CGFloat
        let delay: Double                               // field 2: Double
        let isAnimating: Bool                           // field 3: Bool
        let preferredFrameRateRange: CAFrameRateRange?  // field 4: CAFrameRateRange?
        let loggingContext: String                      // field 5: String
        // == witness 0x1ce141898 -> helper 0x1ce14d11c; CAFrameRateRange.== is called at 0x1ce14d1c8 (QuartzCore overlay).
        // UNREAD 0x1ce14d11c remaining equality control flow; CAFrameRateRange does conform to Equatable.
    }

    // Apple: Marquee, 0x1ce248c80, internal. Generic over the content (field 0 `content: x`).
    // Fields in Apple order: content (let), isActive: Bool (var), configuration: MarqueeConfiguration (let),
    //   __animationDuration: LazyState<Double> (var, Apple-internal, gated below), _boundsRestrictedEdges: Environment<Set<HorizontalEdge>> (var),
    //   _badge: Environment<BadgeConfiguration?> (var), _canExtendContentPastFrame: Environment<Bool> (var),
    //   _feathering: Environment<[HorizontalEdge: CGFloat]> (var), legacyFeathering: CGFloat? (let).
    // UNREAD 0x1ce248c80 env keypaths for _boundsRestrictedEdges/_badge/_canExtendContentPastFrame/_feathering: keypath objects not read yet.
    // UNREAD BadgeConfiguration 0x1ce249388 (struct, descriptor parent 0x1ce249380): not ported.
    // UNREAD init: call site 0x1cdf7837c (isActive: true, w5 = 1); init address not resolved yet.
    // bodytype: ViewThatFits<TupleContent<Pack{ModifiedContent<ModifiedContent<ContentWithBadge<A, A>, _PaddingLayout>, _AppearanceActionModifier>, Optional<ShownWhenAppeared<ModifiedContent<ModifiedContent<MarqueeingContent<A>, _EnvironmentKeyWritingModifier<SD<HorizontalEdge, CGFloat>>>, _AppearanceActionModifier>, ModifiedContent<ModifiedContent<ContentWithBadge<A, A>, _EnvironmentKeyWritingModifier<Optional<Int>>>, _HiddenModifier>>>}>>
    // UNREAD 0x1ce141d4c body (witness 0x1ce149b14); ContentWithBadge, MarqueeingContent, ShownWhenAppeared not ported yet.
    // UNREAD: generic constraint on Content (View) and the View conformance wait for the body.
    struct Marquee<Content> {
        let content: Content
        var isActive: Bool
        let configuration: MarqueeConfiguration
        let legacyFeathering: CGFloat?
    }

    #if MCUI_NEEDS_MCUI
    // Apple: NowPlayingView.MiniPlayerNoticeView, descriptor 0x1ce2384c0.
    // FRAME (Apple order): lookupID: NowPlayingLookupID; _windowProperties: Environment<WindowProperties>;
    // _layout: Environment<DeviceMetrics.Layout?>. Init is memberwise; lookup construction 0x1cdf349a8..0x1cdf349b8.
    struct MiniPlayerNoticeView<A: NowPlayingController>: View {
        var lookupID: NowPlayingLookupID
        @Environment(NPVM.WindowProperties.self) var windowProperties
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // bodytype: ModifiedContent<ModifiedContent<ModifiedContent<NowPlayingView.LookupView<A>, _PaddingLayout>, _PaddingLayout>, _FrameLayout>
        // Body witness 0x1cdf34cd4 -> 0x1cdf34888: LookupView(lookupID), .padding(.leading, specs[+8]),
        // .padding(.trailing, specs[+0x18]), .frame(width: windowProperties[+0x50], height: windowProperties[+0x58], alignment: .center).
        // 0x1cdf349c4/0x1cdf34a38: specs.padding.leading / specs.padding.trailing (descriptor 0x1ce23e3e0).
        // 0x1cdf34b18/0x1cdf34b5c: windowProperties.miniPlayerContainerSize.width / .height (descriptor 0x1ce23e0cc).
        // 0x1ce1c7998 LookupView.init(id:): copies id, initializes RootController via 0x1cdebdf88.
        var body: some View {
            // 0x1cdf34928..0x1cdf34988: layout bit mask 0x13 selects compactSpecs, otherwise regularSpecs.
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs
            LookupView<A>(id: lookupID)                             // 0x1cdf349b8
                .padding(.leading, specs.padding.leading)           // 0x1cdf34a18
                .padding(.trailing, specs.padding.trailing)         // 0x1cdf34aa4
                .frame(width: windowProperties.miniPlayerContainerSize.width,
                       height: windowProperties.miniPlayerContainerSize.height,
                       alignment: .center)                        // 0x1cdf34bd4
        }
    }
    // Apple: NowPlayingView.LookupView, descriptor 0x1ce24cd34.
    // FRAME: id: NowPlayingLookupID, _controller: RootController<A>; init 0x1ce1c7998.
    struct LookupView<A: NowPlayingController>: View {
        var id: NowPlayingLookupID
        @RootController<A> var controller
        // bodytype: Optional<A.Lookup.Lookup> (bodytype.py cannot render this associated-type witness).
        var body: A.Lookup.Lookup? {
            let provider = controller.viewProvider                  // 0x1ce1c8478..0x1ce1c849c
            // 0x1cdeebf70 -> 0x1cdeea158: firstIndex(of:), nil when absent, lookup.view(atIndex:) when present.
            guard let index = provider.ids.firstIndex(of: id) else { return nil }
            return provider.lookup.view(atIndex: index)             // 0x1cdeea200..0x1cdeea280
        }
    }

    // Apple: fileprivate LeadingView (descriptor 0x1ce23e4c0, anonymous parent 0x1ce23e4a0).
    // FRAME: _controller: RootController<A>, _layout: Environment<DeviceMetrics.Layout?>; init: synthesized wrappers.
    struct LeadingView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // bodytype: ModifiedContent<ModifiedContent<NowPlayingView.MiniPlayerAccessoryView<A, NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile>, _EnvironmentKeyWritingModifier<Optional<Font>>>, AccessibilityAttachmentModifier>
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs // 0x1cdff635c..0x1cdff63bc
            MiniPlayerAccessoryView<A, NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile>(
                layout: controller.miniPlayerAccessoryLayout.large.leading, // 0x1cdff63d0..0x1cdff6400
                accessoryModifier: NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile(),
                itemAlignment: .center, spacing: 0,
                defaultItemSize: specs.leadingAccessorySize,
                frameAlignment: .leading)                          // 0x1cdff6434..0x1cdff6484
                .font(specs.leadingAccessoryFont)                  // 0x1cdff64c8
                .accessibilitySortPriority(0)                      // 0x1cdff6554
        }
    }

    // Apple: fileprivate TrailingView (descriptor 0x1ce23e428, anonymous parent 0x1ce23e408).
    // FRAME: _controller: RootController<A>, _layout: Environment<DeviceMetrics.Layout?>; init: synthesized wrappers.
    struct TrailingView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // bodytype: ModifiedContent<some(labelStyle)<ModifiedContent<ModifiedContent<NowPlayingView.MiniPlayerAccessoryView<A, NowPlayingMiniPlayerAccessoryForegroundStyle.Primary>, _EnvironmentKeyWritingModifier<Optional<Font>>>, _EnvironmentKeyWritingModifier<Image.Scale>>, IconOnlyLabelStyle>, TrailingView.ApplyAccessibilitySortPriority<A>>
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs // 0x1cdeb8e68..0x1cdeb8ed4
            // 0x1cdeb8ee8..0x1cdeb8fd0: unlike specs, nil selects the large trailing layout.
            let accessoryLayout = (layout == .compact || layout == .compactLandscape)
                ? controller.miniPlayerAccessoryLayout.standard.trailing
                : controller.miniPlayerAccessoryLayout.large.trailing
            MiniPlayerAccessoryView<A, NowPlayingMiniPlayerAccessoryForegroundStyle.Primary>(
                layout: accessoryLayout,
                accessoryModifier: NowPlayingMiniPlayerAccessoryForegroundStyle.Primary(),
                itemAlignment: .center, spacing: specs.trailingAccessorySpacing,
                defaultItemSize: specs.trailingAccessorySize,
                frameAlignment: .trailing)                         // 0x1cdeb8fe0..0x1cdeb9044
                .font(specs.trailingAccessoryFont)                 // 0x1cdeb9074
                .imageScale(specs.trailingAccessoryScale)          // 0x1cdeb90c4
                .labelStyle(IconOnlyLabelStyle())                   // 0x1cdeb913c
                .modifier(ApplyAccessibilitySortPriority(layout: accessoryLayout)) // 0x1cdeb9198..0x1cdeb91e4
        }

        // Apple: TrailingView.ApplyAccessibilitySortPriority, descriptor 0x1ce23e604.
        // FRAME (Apple order): layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>;
        // _environment: Environment<EnvironmentValues>. Init: memberwise layout closure.
        struct ApplyAccessibilitySortPriority {
            var layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
            @Environment(\.self) var environment
            // UNREAD 0x1cdff6930 body(content:).
        }
    }

    // Apple: fileprivate CenterAccessories (descriptor 0x1ce23e56c, anonymous parent 0x1ce23e54c).
    // FRAME: _controller: RootController<A>, _layout: Environment<DeviceMetrics.Layout?>; init: synthesized wrappers.
    struct CenterAccessories<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // bodytype: ModifiedContent<ModifiedContent<some(buttonStyle)<ModifiedContent<NowPlayingView.MiniPlayerAccessoryView<A, EmptyModifier>, _EnvironmentKeyWritingModifier<Optional<Font>>>, NowPlayingMiniPlayerMacButtonStyle>, _FrameLayout>, _TraitWritingModifier<LayoutPriorityTraitKey>>
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs // 0x1cdff5dd4..0x1cdff5e34
            MiniPlayerAccessoryView<A, EmptyModifier>(
                layout: controller.miniPlayerAccessoryLayout.large.metadata.trailing, // 0x1cdff5e48..0x1cdff5e84
                accessoryModifier: EmptyModifier(), itemAlignment: .center, spacing: 0,
                defaultItemSize: specs.trailingAccessorySize,
                frameAlignment: .trailing)                         // 0x1cdff5eb8..0x1cdff5f00
                .font(specs.trailingAccessoryFont)                 // 0x1cdff5f34
                .buttonStyle(NowPlayingMiniPlayerMacButtonStyle(isActive: true,
                                                              isPressed: .constant(false))) // 0x1cdff5f98..0x1cdff5fec
                .frame(height: 1, alignment: .center)               // 0x1cdff609c
                .layoutPriority(-1)                                // 0x1cdff6108
        }
    }
    // Apple: NowPlayingMiniPlayerAccessoryForegroundStyle, descriptor 0x1ce23e640 (empty namespace enum).
    enum NowPlayingMiniPlayerAccessoryForegroundStyle {
        // Apple: NowPlayingMiniPlayerAccessoryForegroundStyle.Primary, descriptor 0x1ce23e65c; FRAME: no fields, init().
        struct Primary: ViewModifier {
            // bodytype: ModifiedContent<_ViewModifier_Content<NowPlayingMiniPlayerAccessoryForegroundStyle.Primary>, _ForegroundStyleModifier<Color>>
            func body(content: Content) -> some View {
                content.foregroundStyle(Color.primary)             // 0x1cdff6ec4..0x1cdff6f54
            }
        }
        // Apple: NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile, descriptor 0x1ce23e530; FRAME: no fields, init().
        struct SecondaryMobile: ViewModifier {
            // bodytype: ModifiedContent<_ViewModifier_Content<NowPlayingMiniPlayerAccessoryForegroundStyle.SecondaryMobile>, _ForegroundStyleModifier<_OpacityShapeStyle<MiniPlayerVibrantStyle>>>
            func body(content: Content) -> some View {
                content.foregroundStyle(MiniPlayerVibrantStyle(opacityLight: 1, opacityDark: 1)
                    .opacity(0.35))                                // 0x1cdff6f58..0x1cdff6ff4; opacity float bits 0x3eb33333
            }
        }
    }
    // Apple: MiniPlayerVibrantStyle, descriptor 0x1ce23dcec. FRAME: opacityLight: CGFloat, opacityDark: CGFloat; init memberwise.
    struct MiniPlayerVibrantStyle: ShapeStyle {
        var opacityLight: CGFloat
        var opacityDark: CGFloat
        // resolve(in:) witness 0x1cdfe8254 -> 0x1cdfe8070; GOTs 0x1e0106870 = light,
        // 0x1e010b4d8 = plusDarker, 0x1e010b4f8 = plusLighter. No source-over substitution.
        func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
            let isLight = environment.colorScheme == .light        // 0x1cdfe8138..0x1cdfe8174
            return (isLight ? Color.black : Color.white)
                .opacity(isLight ? opacityLight : opacityDark)     // 0x1cdfe81a4..0x1cdfe81d8
                .blendMode(isLight ? .plusDarker : .plusLighter)    // 0x1cdfe81e4..0x1cdfe8230
        }
    }
    #endif
}

// ===== Wave 3 Haiku micro-ports (Nov 16 2026). Pseudo-Swift, gated: never compiled until each is finished and checked.
#if MCUI_UNREAD
// ---- 0x1ce141d4c: Marquee.body: ViewThatFits(in: .horizontal) shell; contents in unread 0x1ce14e750
// Port of MediaCoreUI Marquee<Content>.body, arm64 0x1ce141d4c (witness 0x1ce149b14).
// Source: scratchpad/d-1ce141d4c.s (223 lines). Type-level skeleton only.
// The view values come from closure 0x1ce14e750, which is not in the listing: UNREAD.
// Not compiled. Not verified against the binary beyond the listing.

extension Marquee {
    var body: some View {
        // 0x1ce141d4c-0x1ce141d74: prologue. self (x0) kept in x19. sret x8 saved to sp+0x18. Self metadata x20 live.
        // UNREAD 0x1ce141d78-0x1ce141d80: ldrsw [self+0x28] gives an offset from x20; pair at +0x30 loaded to x21,x22. Meaning not decoded.

        // 0x1ce141d84: bl Axis.Set.horizontal getter, result w0 kept at sp+0x14 (ViewThatFits axis).
        let axis: Axis.Set = .horizontal

        // 0x1ce141d8c-0x1ce141d90: x20,x21,x22 stashed in frame (x29-0x70, x29-0x60). Not used later.

        // 0x1ce141d94-0x1ce141da8: two words a = self+0x10, b = second word (x19 = b, x20 = a). Stored as [a,a,b,b] at sp+0x90 via st2.

        // 0x1ce141db8: bl 0x1ce14e768(buffer [a,a,b,b]) -> T1.
        // UNREAD 0x1ce14e768: unnamed. Result T1 is used as ContentWithBadge-like content. Name not confirmed (body type says ContentWithBadge<A, A>).

        // 0x1ce141dc0-0x1ce141dec: M1 = ModifiedContent<T1, P>.
        //   P = [0x1e0107000+0x3a0] (symbol label "P"; body type says _PaddingLayout, not confirmed by symbol).

        // 0x1ce141df0-0x1ce141e04: M2 = ModifiedContent<M1, Q>.
        //   Q = [0x1e0109000+0x888] (body type says _AppearanceActionModifier, not confirmed by symbol).
        //   M2 is tuple element 0.

        // 0x1ce141e04: bl 0x1ce14e780(a, b) -> Tb.
        // UNREAD 0x1ce14e780: unnamed two-argument helper. Tb not named.

        // 0x1ce141e0c-0x1ce141e2c: R1 = concrete type via accessor 0x1cdeb0ba8 (descriptor 0x1e790c4d0, arg 0x1ce2102e0). Name not known.

        // 0x1ce141e34-0x1ce141e4c: M3a = ModifiedContent<Tb, R1>; M3 = ModifiedContent<M3a, Q>.

        // 0x1ce141e50-0x1ce141e68: R2 = concrete type via accessor 0x1cdeb0ba8 (descriptor 0x1e790c488, arg 0x1ce1eb0d50). Name not known.

        // 0x1ce141e6c-0x1ce141e90: M4a = ModifiedContent<T1, R2>.
        //   M4 = ModifiedContent<M4a, R3>, R3 = [0x1e0104000+0xdd0]. Name not known.

        // 0x1ce141e94-0x1ce141eac: witness table (ViewBuilder/View conformance) via swift_getWitnessTable for Tb.
        // 0x1ce141eb4-0x1ce141f24: remaining witness tables for M1/M2/M3/M4 and their View conformances.
        //   Witness tables are not named here beyond swift_getWitnessTable calls.

        // 0x1ce141f94-0x1ce141f9c: pack buffer at sp+0x90 = (M3, M4), with their witness tables at sp+0xa0.

        // 0x1ce141fa8: bl 0x1ce1ddd48(pack [M3, M4]) -> X.
        // UNREAD 0x1ce1ddd48: unnamed result builder helper. X not named.

        // 0x1ce141fb8-0x1ce141fc0: Optional<X> metadata via $sSqMa. Stored at x29-0x98.

        // 0x1ce141fc8-0x1ce141fd0: TupleContent<Pack{M2, Optional<X>}> metadata, arity 2 (x29-0xa0 = M2, x29-0x98 = Optional<X>).
        //   Matches the known body type shape: TupleContent<Pack{ModifiedContent<ModifiedContent<...>, ...>, Optional<...>}>.

        // 0x1ce141ff0-0x1ce14204c: witness tables for the tuple elements and Optional<X>.

        // 0x1ce14205c-0x1ce142074: witness table for TupleContent<...>.

        // 0x1ce142078-0x1ce14209c: closure fn ptr 0x1ce14e750 (pacia-signed), context at x29-0x90, sret = sp+0x18 (x8), axis, TupleContent type metadata.

        return ViewThatFits(in: axis) {
            // UNREAD 0x1ce14e750: closure body. Not in listing. Builds the TupleContent value {M2, Optional<X>} from captured values.
            // UNREAD x29-0x90 (closure context): bytes there are not written in the listing.
        }
        // 0x1ce142098: bl ViewThatFits.init(in:content:) 0x1d01483a0, result returned via sret.
        // 0x1ce1420bc: retab.
    }
}
// ---- 0x1ce14d11c: MarqueeConfiguration == (PARTIAL: dump stopped at first ret 0x1ce14d160)
// Literal port of MediaCoreUI 0x1ce14d11c (arm64). Field names UNREAD: only byte layout is known.
// x0 = lhs pointer, x1 = rhs pointer. Returns Bool in w0.
// The success path (tbz target 0x1ce14d164) is UNREAD: the disassembly stopped at the ret at 0x1ce14d160,
// and the 0x1ce14d164 block was not in the funcdis output. The return-true line below is an inference
// from the tbz branch, not decoded.

// UNREAD 0x1ce14d11c: whole function. Type name, field names and the exact == signature are not decoded.
// Context claim "calls CAFrameRateRange.== at 0x1ce14d1c8" is NOT in this function: no bl/call instruction here.
func marqueeConfigurationEqual_1ce14d11c(_ x0: UnsafeRawPointer, _ x1: UnsafeRawPointer) -> Bool {
    // 0x1ce14d11c-0x1ce14d128: d0=[x0+0], d1=[x1+0], fcmp, b.ne -> return false (NaN compares unequal)
    if x0.load(fromByteOffset: 0, as: Double.self) != x1.load(fromByteOffset: 0, as: Double.self) {
        return false
    }
    // 0x1ce14d12c-0x1ce14d138: d0=[x0+8], d1=[x1+8], fcmp, b.ne -> return false
    if x0.load(fromByteOffset: 8, as: Double.self) != x1.load(fromByteOffset: 8, as: Double.self) {
        return false
    }
    // 0x1ce14d13c-0x1ce14d148: d0=[x0+0x10], d1=[x1+0x10], fcmp, b.ne -> return false
    if x0.load(fromByteOffset: 0x10, as: Double.self) != x1.load(fromByteOffset: 0x10, as: Double.self) {
        return false
    }
    // 0x1ce14d14c-0x1ce14d158: w8=[x0+0x18], w9=[x1+0x18], w8 = w8 ^ w9, tbz bit0 -> success (0x1ce14d164)
    // Only bit 0 of the byte is compared (a Bool-like flag). Non-zero bit0 difference -> false.
    let a = x0.load(fromByteOffset: 0x18, as: UInt8.self)
    let b = x1.load(fromByteOffset: 0x18, as: UInt8.self)
    if (a ^ b) & 1 != 0 {
        return false  // 0x1ce14d15c: mov w0,#0; ret
    }
    // UNREAD 0x1ce14d164: success block not decoded; inferred return true (w0=1).
    return true
}
#endif // wave 3
