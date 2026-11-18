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
            static func priority(_ entries: [(name: String, flag: Int16)]) -> Double {
                entries.contains { $0.flag >= 0 && $0.name == "Center" } ? 1.0 : 0.0 // 0x1cdff6670
            }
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

// ===== Wave 4 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated: never compiled until finished and checked.
#if MCUI_UNREAD
// ---- g-marquee: Marquee helpers: 0x1ce14e768/0x1ce1ddd48 = generic metadata accessors; 0x1ce14e750 -> 0x1ce150f0c -> braa 0x1ce1420c0 (contents closure)
// Literal port of 4 arm64e thunks from MediaCoreUI (Marquee.body ViewThatFits closure building).
// Source: scratchpad/g-marquee.s. Pointer-auth (pacia/pacda/braa) has no Swift equivalent;
// each signed pointer is kept as its raw value plus its discriminator, with the instruction noted.
// Nothing here is compiled or run. Symbol names are not assigned where the target is unread.

// === 0x1ce14e750 (closure building the TupleContent; tail-jumps to 0x1ce150f0c)
func thunk_0x1ce14e750(x20: UnsafeRawPointer) -> UInt {
    // 0x1ce14e750 adrp x16, #0x1ce142000 ; add x16, x16, #0xc0  -> x16 = 0x1ce1420c0
    var x16: UInt = 0x1ce1420c0
    // 0x1ce14e758 mov x17, #0xa497
    let x17: UInt = 0xa497
    // 0x1ce14e75c pacia x16, x17   (sign with IA key, discriminator 0xa497; not expressible in Swift)
    // 0x1ce14e760 mov x0, x16      (returns the signed pointer in x0)
    let x0 = x16
    // 0x1ce14e764 b 0x1ce150f0c    (tail jump; followed below in thunk_0x1ce150f0c)
    return thunk_0x1ce150f0c(x0: x0, x20: x20)
}

// === 0x1ce150f0c (tail target of 0x1ce14e750; followed)
// UNREAD 0x1ce1420c0 : the braa target (the signed pointer passed in x0) is the next hop; not followed
func thunk_0x1ce150f0c(x0: UInt, x20: UnsafeRawPointer) -> UInt {
    // 0x1ce150f0c mov x5, x0
    let x5 = x0
    // 0x1ce150f10 ldp x3, x4, [x20, #0x10]
    // 0x1ce150f14 ldp x0, x1, [x20, #0x20]
    // 0x1ce150f18 ldr x2, [x20, #0x30]
    // (context loads from x20 are unread: the layout of x20 is not known)
    // 0x1ce150f1c mov x16, #0xa497
    let x16: UInt = 0xa497
    // 0x1ce150f20 braa x5, x16     (authenticated indirect call to x5 with modifier 0xa497)
    // UNREAD 0x1ce150f24 : block at 0x1ce150f24 (ldp x1,x2,[x20,#0x10]; ldr x0,[x20,#0x20]; b 0x1ce143284)
    //   is not reached by braa; it is a separate path, not ported here.
    _ = (x5, x16)
    return 0 // placeholder: the braa result is not a value this block defines
}

// === 0x1ce14e768 (adrp+pacda, then tail jump to _swift_getGenericMetadata at 0x1d013fd70)
func thunk_0x1ce14e768(x0: UInt, x1: UInt) -> (x0: UInt, x1: UInt, x2: UInt) {
    // 0x1ce14e768 adrp x16, #0x1ce249000 ; add x16, x16, #0x314 -> x16 = 0x1ce249314
    var x16: UInt = 0x1ce249314
    // 0x1ce14e770 mov x17, #0xae86
    let x17: UInt = 0xae86
    // 0x1ce14e774 pacda x16, x17   (sign with DA key, discriminator 0xae86)
    // 0x1ce14e778 mov x2, x16      (x2 = signed metadata pattern at 0x1ce249314)
    let x2 = x16
    // 0x1ce14e77c b _swift_getGenericMetadata (0x1d013fd70)
    // x0 and x1 are passed through untouched. The pattern at 0x1ce249314 is UNREAD.
    // Runtime ABI for the callee (public Swift runtime signature): (request in x0, arguments in x1, descriptor in x2).
    return (x0, x1, x2)
}

// === 0x1ce14e780 (adrp+pacda, then tail jump to 0x1cdeb0b24)
// UNREAD 0x1cdeb0b24 : tail-jump target; not followed (only one target was requested)
func thunk_0x1ce14e780() -> UInt {
    // 0x1ce14e780 adrp x16, #0x1ce249000 ; add x16, x16, #0x2ac -> x16 = 0x1ce2492ac
    var x16: UInt = 0x1ce2492ac
    // 0x1ce14e788 mov x17, #0xae86
    let x17: UInt = 0xae86
    // 0x1ce14e78c pacda x16, x17   (DA key, discriminator 0xae86)
    // 0x1ce14e790 mov x4, x16      (x4 = signed pointer to 0x1ce2492ac)
    let x4 = x16
    // 0x1ce14e794 b 0x1cdeb0b24    (tail jump; target UNREAD)
    return x4
}

// === 0x1ce1ddd48 (adrp+pacda, then tail jump to _swift_getGenericMetadata at 0x1d013fd70)
// 0x1ce1ddd60 pacibsp belongs to the next function, not this one.
func thunk_0x1ce1ddd48(x0: UInt, x1: UInt) -> (x0: UInt, x1: UInt, x2: UInt) {
    // 0x1ce1ddd48 adrp x16, #0x1ce24d000 ; add x16, x16, #0x6f4 -> x16 = 0x1ce24d6f4
    var x16: UInt = 0x1ce24d6f4
    // 0x1ce1ddd50 mov x17, #0xae86
    let x17: UInt = 0xae86
    // 0x1ce1ddd54 pacda x16, x17   (DA key, discriminator 0xae86)
    // 0x1ce1ddd58 mov x2, x16      (x2 = signed metadata pattern at 0x1ce24d6f4)
    let x2 = x16
    // 0x1ce1ddd5c b _swift_getGenericMetadata (0x1d013fd70)
    // x0 and x1 pass through. The pattern at 0x1ce24d6f4 is UNREAD.
    return (x0, x1, x2)
}
// ---- 1cdff6670: ApplyAccessibilitySortPriority.body: priority 1.0 if an entry named "Center", else 0
// Literal-control-flow port of 0x1cdff6670 (MediaCoreUI TrailingView.ApplyAccessibilitySortPriority.body(content:)).
// Source: scratchpad/d-1cdff6670.s (179 lines). 0x1cdff6930 is `b 0x1cdff6670`, not a separate body.
// NOT compiled. Not built. Internal SwiftUI/MediaCoreUI types are shown by their symbol names only.
import SwiftUI

extension TrailingView.ApplyAccessibilitySortPriority {

    // 0x1cdff6670 prologue: saves x19-x28, d8-d9; x21 = content (x0), x27 = Self metadata (x1), x22 = sret (x8)
    func body(content: _ViewModifier_Content<Self>) -> some View {

        // 0x1cdff66a0-0x1cdff66a8: x22 = sret, x0 = 0 -> EnvironmentValues metadata accessor -> x23
        let envMetadata = EnvironmentValues.self

        // 0x1cdff66ac-0x1cdff6718: value witness size (VWT +0x40) of EnvironmentValues -> stack temp at x25
        //   0x1cdff6704 blraa through global " ©S" (x17 = 0x1e8d38a30): UNREAD, target not named.
        // 0x1cdff6720-0x1cdff6744: self field at metadata+0x24 (ldrsw) -> x20; witness fn at [x20] (x19) called
        //   with x0 = temp, discriminator 0xd983.
        //   0x1cdee07b4 (unnamed) is called with x8 = temp before that: UNREAD, unnamed.
        var envTemp = /* UNREAD 0x1cdee07b4 + witness 0xd983: fills a stack temp of EnvironmentValues */ ()

        // 0x1cdff6748-0x1cdff6768: witness at (x24 + 8), disc 0x4f8, called with x0 = temp, x1 = envMetadata
        //   -> result in stack slot x29-0x68 -> x23 (bridge object).
        // 0x1ce11a738 (unnamed) on that bridge object -> array x20. Then swift_bridgeObjectRelease(x23).
        let items: [TrailingEntry] = /* UNREAD 0x1ce11a738: converts the witness result to an array */ []
        // TrailingEntry = element of stride 24: String at +0x00 (x25,x26), Int16 at +0x10 (w24, signed).
        // Field names UNREAD: only layout and use are known from the loop.

        // 0x1cdff677c: d8 = 0.0 (movi v8.2d, #0)
        var priority: Double = 0.0

        // 0x1cdff6778-0x1cdff6780: count = [array+0x10]; cbz -> skip loop (0x1cdff6898)
        // 0x1cdff6788-0x1cdff6798: x19 = index 0; x23 = "Center" small string (bytes 43 65 6E 74 65 72);
        //   x22 = 0xE600000000000000 (small-string discriminator for count 6)
        for entry in items {
            // 0x1cdff67f8-0x1cdff6800: w24 = entry.flag
            // 0x1cdff67fc tbnz w24,#31 -> 0x1cdff67a4: negative flag -> copy/destroy and continue (0x1cdff67d4)
            if entry.flag < 0 {
                continue
            }

            // 0x1cdff6800-0x1cdff6808: fast raw-bits compare of entry.name with "Center" (x25==x23 && x26==x22)
            if entry.name == "Center" {
                // 0x1cdff6860 -> 0x1cdff6890: fmov d8, #1.0; loop exit (0x1cdff6894)
                priority = 1.0
                break
            }

            // 0x1cdff680c-0x1cdff6824: _stringCompareWithSmolCheck(name, "Center", expecting: w4 = 0)
            //   -> w27 result. Enum-case mapping for raw 0 is UNREAD (not confirmed as .equal).
            // 0x1cdff6858: tbz w27,#0 -> continue loop; otherwise 0x1cdff6890 (priority = 1.0, exit)
            if _stringCompareWithSmolCheck(entry.name, "Center", expecting: /* UNREAD raw 0 */ 0) {
                priority = 1.0
                break
            }
        }

        // 0x1cdff689c: swift_bridgeObjectRelease(x20) (the array)
        // 0x1cdff68a0-0x1cdff68b8: _ViewModifier_Content<Self> conformance table lookups (swift_getWitnessTable)
        //   and metadata accessor 0x1d0149f00 for _ViewModifier_Content<Self>; View witness table via page 0x1e0108000+0xe30.
        // 0x1cdff6900-0x1cdff6904: x0 = content, x8 = x22 (sret), d0 = priority (v0 <- d8)
        // 0x1cdff6904: bl accessibilitySortPriority(_:) with the two witness tables.
        return content.accessibilitySortPriority(priority)
    }
}

// UNREAD: TrailingEntry is an inferred name for the 24-byte element (String + Int16). Its real type is not named here.
// UNREAD: the meaning of the Int16 flag (negative = skipped) is not established by this function alone.
// Unnamed bl targets, address only: 0x1cdee07b4, 0x1ce11a738, 0x1cdeee444 (outlined copy of element),
//   0x1cdeef228 (outlined destroy of element/constant). Named: _stringCompareWithSmolCheck (0x1d013ed40),
//   accessibilitySortPriority (0x1d0178180), swift_bridgeObjectRelease (0x1d013fab0), swift_getWitnessTable (0x1d013fe10).
#endif // wave 4

// ===== Wave 5 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- 1ce1420c0: Marquee contents (partial): ContentWithBadge + padding(.trailing, -8 / 0 / table) + appearance action 0x1ce150ed0
// PARTIAL literal port of MediaCoreUI 0x1ce1420c0 (arm64): closure building Marquee.body ViewThatFits(in: .horizontal) contents.
// Source: scratchpad/d-1ce1420c0.s (662 lines, all read). Not compiled, not a runnable port.
// Known body type: ViewThatFits<TupleContent<Pack{ModifiedContent<ModifiedContent<ContentWithBadge<A,A>,_PaddingLayout>,_AppearanceActionModifier>, Optional<...>}>>
// Float constants decoded: 8.0 (fmov d8,#8.0 @0x1ce14278c, default); -8.0 (eor sign bit @0x1ce1427bc, passed as padding length);
//   0.0 (x1=0, w2=0 => Optional<CGFloat> present, @0x1ce14296c path / @0x1ce1427c8 entry); table value (ldr d8 @0x1ce1427ac) UNREAD (array contents not read).
// Unannotated calls are UNREAD. No names guessed.

// --- Element 0: Pack{ ModifiedContent<ModifiedContent<ContentWithBadge<A,A>, _PaddingLayout>, _AppearanceActionModifier> }

// 0x1ce142120-0x1ce142128  UNREAD 0x1ce14e768 (generic-arg pack [x3,x3], request 0xff) -> T0. Inferred ContentWithBadge<A,A> only because both args are x3 and known type matches; not confirmed.
// 0x1ce142140              T1 = ModifiedContent<T0, P0>. P0 = class at 0x1e0107000+0x3a0 (symbol shows only "P"). Known type says _PaddingLayout; not confirmed here.
// 0x1ce142160              T2 = ModifiedContent<T1, AA>. AA = [0x1e0109000+0x888]. Known type says _AppearanceActionModifier; not confirmed here.

// --- Element 1 candidate chain (feeds Optional<X>)

// 0x1ce142178-0x1ce142198  UNREAD 0x1ce14e780(x3,x4) -> x27. UNREAD 0x1cdeb0ba8(desc 0x1e790c4d0+, 0x1ce210000+0x2e0) -> W1 (witness/descriptor).
// 0x1ce1421a8              T3 = ModifiedContent<x27, W1>.
// 0x1ce1421bc              T4 = ModifiedContent<T3, AA>.
// 0x1ce1421c4-0x1ce1421d4  UNREAD 0x1cdeb0ba8(desc 0x1e790c488+, 0x1ce1eb000+0xd50) -> W2.
// 0x1ce1421e0              T5 = ModifiedContent<T0, W2>.
// 0x1ce1421f0-0x1ce1421fc  T6 = ModifiedContent<T5, C0>. C0 = class at 0x1e0104000+0xdd0 (name not read).

// --- Tuple and Optional

// 0x1ce142320-0x1ce142340  pack args: (T4, T6).
// 0x1ce142348              X = UNREAD 0x1ce1ddd48(request 0xff, [T4, T6]). Identity of X not read.
// 0x1ce142354-0x1ce14236c  Optional<X> via $sSqMa (0x1d013e280) -> O.
// 0x1ce142378-0x1ce142380  TupleContent metadata via swift_getTupleTypeMetadata2(T2, O). Matches known outer tuple type.

// --- Value construction (partly decoded)

// 0x1ce142694              Edge.Set.trailing getter (0x1d014a7c0) -> E = .trailing. The arg-taking call at 0x1ce142690 (0x1cdec7280) is UNREAD.
// 0x1ce1426a8              UNREAD 0x1ce14e738(x23,x21) -> Marquee<..> metadata (generic args not named).
// 0x1ce1426c4              UNREAD 0x1cdedae08(field @Marquee+0x38, Bool). Branch: false -> length 0.0 path (0x1ce142718).
// 0x1ce1426e4-0x1ce142700  UNREAD 0x1ce001be8 (field @Marquee+0x30); UNREAD 0x1ce140f20(w0=1) -> flag; UNREAD bridgeObjectRelease.
// 0x1ce142728-0x1ce142748  UNREAD 0x1ce001db4 (field @Marquee+0x34 pair, 0x20 bytes), branch on its result.
// 0x1ce142770-0x1ce1427b4  UNREAD 0x1ce001fa8 (field @Marquee+0x3c). If count==0: length uses 8.0 (fmov @0x1ce14278c). Else UNREAD 0x1ce095de4(w0=1) and array element d8 (table value, UNREAD).
// 0x1ce1427b8-0x1ce1427bc  Length = -d8 (sign flip) => -8.0 on default path.
// 0x1ce1427c8-0x1ce1427ec  padding: View.padding(_:_:) (0x1d014ba00) with edges = E (.trailing), length = Optional<CGFloat> {value = 0.0 or -8.0 or table value, tag w2=0 (present)}, self = (UNREAD receiver; x19 not traced to its producer), Self metadata = x21/x26 (not named).

// --- Modifier applied after padding (onAppear)

// 0x1ce142808-0x1ce142818  UNREAD 0x1ee6b5000+0xa88 heap box (size 0x20), captures [x1 original arg, x24]; not decoded further.
// 0x1ce142824-0x1ce142830  Box fields stored; UNREAD 0x1e0107000+0x390 metadata constant.
// 0x1ce142888-0x1ce142894  View.onAppear(perform:) (0x1d014ba40); perform fn = 0x1ce150ed0 (pacia), context = box. Closure body at 0x1ce150ed0 is UNREAD (not in this asm). Receiver not traced.

// --- Branch on Marquee field byte at [x25+0x24] == 1  (0x1ce1428c8-0x1ce142960)
// 0x1ce1428cc-0x1ce142958  if == 1: UNREAD 0x1ce1ddda4(x24 ctx, x23, x8, x25, x28, x27 closures 0x1ce150ef4 / 0x1ce150f24 signed) -> w1=0.
// 0x1ce142960-0x1ce142968  else: w1=1.

// --- Remaining (witness-table plumbing and calls, not view constants)
// 0x1ce14296c-0x1ce142a28  UNREAD blraa witness calls on x3 (X or Pack type), UNREAD 0x1ce1ddda4 result use.
// 0x1ce142a34-0x1ce142a64  Field read at [meta+0x30] (offset 0x30 of an UNREAD metadata) -> UNREAD.
// 0x1ce142a74-0x1ce142a88  UNREAD 0x1cdec023c(x0=ptr,x1=2,x2,x8) (w1=2; meaning not read).
// 0x1ce142a8c-0x1ce142aa0  UNREAD witness call on [x25+8].
// 0x1ce142aa4-0x1ce142ab8  UNREAD witness call on [x26+8].
// 0x1ce142abc-0x1ce142ae8  UNREAD witness calls (two more, same pattern).
// 0x1ce142aec-0x1ce142b0c  epilogue.
#endif // wave 5

// ===== Wave 6 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- g-w6small: 0x1cded7c40 = bridgeObjectRelease tail; 0x1cdec023c TRUNCATED dump (redo); 0x1ce150ed0 logs "Marquee did appear as RegularContent" via 0x1ce14305c
// Literal port of g-w6small.s. Not built or compiled. Anything not in the file is marked UNREAD.

// 0x1cded7c40
// mov x0, x1
// b _swift_bridgeObjectRelease
@_silgen_name("swift_bridgeObjectRelease")
func swift_bridgeObjectRelease(_ object: UnsafeMutableRawPointer?)

func fn_1cded7c40(x1: UnsafeMutableRawPointer?) {
    swift_bridgeObjectRelease(x1)  // x0 = x1, tail call: releases the bridge object, result discarded
}
// UNREAD 0x1cded7c48 listed after the b in the file, but not reached from the entry 0x1cded7c40; not ported as part of it

// 0x1cdec023c
// cbz x1, #0x1cdec03a0
// pacibsp
func fn_1cdec023c(x1: UInt) {
    // UNREAD 0x1cdec03a0 branch target when x1 == 0; not in file
    // pacibsp: sign LR (prologue); no Swift equivalent
    // UNREAD 0x1cdec0244 onward: rest of body not in file, so the 0x41-byte value is not confirmed
}

// 0x1ce150ed0
// pacibsp; stp x29, x30, [sp, #-0x10]!; mov x29, sp   (prologue, no Swift equivalent)
// ldp x0, x1, [x20, #0x10]
// adrp x2, 0x1ce277000; add x2, x2, #0x430   -> cstring at 0x1ce277430:
//   "[Context: %{public}s] Marquee did appear as RegularContent"
// bl 0x1ce14305c
// ldp x29, x30, [sp], #0x10; retab   (epilogue, no Swift equivalent)
func fn_1ce150ed0(x20: UnsafeRawPointer) {
    let x0 = x20.load(fromByteOffset: 0x10, as: UInt.self)
    let x1 = x20.load(fromByteOffset: 0x18, as: UInt.self)
    let x2 = UnsafeRawPointer(bitPattern: 0x1ce277430)  // format string address, not dereferenced here
    _ = (x0, x1, x2)
    // UNREAD 0x1ce14305c callee not in file; x0, x1 (String pair from x20+0x10) and x2 (format) are passed to it; its purpose is not established
}
// ---- 1cdec7280: Marquee contents helper: 33-byte record (KeyPath 0x1ce210288 + zeros) after a vtable call
// Literal port of 0x1cdec7280 (MediaCoreUI, arm64e). Not compiled.
// Registers modeled as UInt / raw pointers. Unresolved callees are passed in as closures or marked UNREAD.

typealias Reg = UInt

// 0x1cdec7280-0x1cdec7298: pacibsp, sub sp,#0x60, save x19-x24/x29/x30, add x29. No Swift equivalent.

// 0x1cdec729c-0x1cdec72ac: argument shuffle
//   x19 = x4, x20 = x3, x21 = x2, x22 = x1, x1 = x0, x23 = x8 (indirect out pointer)
//   x8 = x2
func port_1cdec7280(
    x0: Reg, x1: Reg, x2: UnsafeMutableRawPointer, x3: Reg, x4: Reg,
    x8: UnsafeMutableRawPointer,
    // UNREAD 0x1cdec72b8-0x1cdec72d4: ldr x16,[x2-8]!; autda (key 0x2e3f<<48, disc = x2-8); ldr x8,[x16,#0x20]!;
    // blraa x8,x16 (disc 0x48d8<<48). Virtual dispatch through a vtable slot on x2. Callee not resolved.
    // Caller supplies it: receives out=x8 (x0 in callee) and x0 (x1 in callee), self=x2.
    vcall: (UnsafeMutableRawPointer, Reg) -> Void,
    // UNREAD 0x1ce14e768: called with x0=0, x1=&[x22,x21,x20,x19] (4 words). Not in the .s file.
    // Must return a pointer whose Int32 at +0x34 is read below.
    runtimeCall: (Reg, UnsafePointer<Reg>) -> UnsafeRawPointer,
    // UNREAD 0x1d013fd80 (swift_getKeyPath): pattern = adrp 0x1ce210000 + 0x288. The second argument (x1)
    // is never set in this function after the bl to 0x1ce14e768, so it is undefined per the arm64 ABI.
    getKeyPath: (UnsafeRawPointer) -> UnsafeRawPointer
) {
    // 0x1cdec72b4-0x1cdec72c8 and 0x1cdec72d8-0x1cdec72e0: the four saved args go to the stack array
    //   [0]=x22(orig x1), [1]=x21(orig x2), [2]=x20(orig x3), [3]=x19(orig x4)
    var args: [Reg] = [x1, Reg(bitPattern: x2), x3, x4]

    // 0x1cdec72cc-0x1cdec72d4: out = x23 (x0 for the call), x1 for the call = orig x0
    vcall(x8, x0)

    // 0x1cdec72e4-0x1cdec72e8: x1 = sp (&args), x0 = 0, bl 0x1ce14e768
    let meta = args.withUnsafeMutableBufferPointer { buf in
        runtimeCall(0, UnsafePointer(buf.baseAddress!))
    }

    // 0x1cdec72ec-0x1cdec72f0: x8 = sign-extended Int32 at [meta+0x34]; x19 = x23 + x8
    let off = Int(meta.load(fromByteOffset: 0x34, as: Int32.self))
    let x19 = x8 + off

    // 0x1cdec72f4-0x1cdec72fc: x0 = keypath pattern at 0x1ce210288; bl swift_getKeyPath
    // UNREAD: x1 for swift_getKeyPath, see parameter note above.
    let keyPath = getKeyPath(UnsafeRawPointer(bitPattern: 0x1ce210288)!)

    // 0x1cdec7300: stp x0, xzr, [x19]   -> keyPath at +0, 0 at +8
    x19.storeBytes(of: UInt(bitPattern: keyPath), toByteOffset: 0, as: UInt.self)
    x19.storeBytes(of: UInt(0), toByteOffset: 8, as: UInt.self)
    // 0x1cdec7304: stp xzr, xzr, [x19,#0x10]  -> 0 at +0x10, 0 at +0x18
    x19.storeBytes(of: UInt(0), toByteOffset: 0x10, as: UInt.self)
    x19.storeBytes(of: UInt(0), toByteOffset: 0x18, as: UInt.self)
    // 0x1cdec7308: strb wzr, [x19,#0x20] -> 0 at +0x20
    x19.storeBytes(of: UInt8(0), toByteOffset: 0x20, as: UInt8.self)

    // 0x1cdec730c-0x1cdec7320: epilogue (restore x19-x24, x29/x30, retab). Returns nothing.
}

// Summary: writes the indirect out struct via a virtual call, then writes a 33-byte record
// at out + Int32(meta+0x34): a KeyPath object at +0, zeros at +8..+0x18, and a zero flag byte at +0x20.
// Still UNREAD: the vtable callee, the 0x1ce14e768 callee, and the swift_getKeyPath x1 argument.
#endif // wave 6
