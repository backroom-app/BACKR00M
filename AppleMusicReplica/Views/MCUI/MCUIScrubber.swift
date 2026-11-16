// Literal port of MediaCoreUI/Scrubber.swift (iOS 27.0.1, 24A446). Every line cites the address it was read from.
// Membership: the only reference to "MediaCoreUI/Scrubber.swift" is 0x1ce06db9c, the fatalError (line 0x908 = 2312) in
// WindowPropertiesReader's init(coder:) (0x1ce06db68). That function sits between ScrubberWindowPropertiesModifier (0x1ce06d958)
// and ScrubberBlendModeModifier (0x1ce06ec88), so the file spans at least Scrubber (0x1ce0614ac) ... ScrubberAccessibilityModifier (0x1ce073064).
// Run of code seen in that span (conformance witnesses): Scrubber, Scrubber.CompanionViews(.AccessoryButton), ViewThatExists,
// CustomAccessoriesStyle, SensitivityLabel, CenterCompanionView, AccessoryViewsPriorityPool, ScrubberStateChangeModifier,
// ScrubberHoverEffectModifier, TimedView, ScrubberBufferingMask, SectionDelimiterModifier, MarkersModifier, ScrubberTooltipModifier(+ContentView, NonAnimatingOffset),
// ScrubberTooltipContent, ScrubberWindowPropertiesModifier, WindowPropertiesReader, ScrubberBlendModeModifier, ScrubContext, ScrubberReader, ScrubberSection ...
// (ScrubberSection/Marker/Proxy/Loading* may be other files; not decided here.)
// NOT in the app target yet. Only what was read instruction by instruction is written; everything else is a `// UNREAD` comment.
//
// Depends on (other files): ScrubberViewModel, ScrubberInteractionViewModel, ScrubberProxy, ScrubberLoadingConfiguration,
// ScrubberSection, ScrubberMarker.Value, ScrubberTapAction, MediaTimelineControl, ScrubberAccessibilityModifier, ScrubberBufferingMask,
// ScrubberHoverEffectModifier, ScrubberOverlayTextModifier, MarkersModifier, SectionDelimiterModifier, ScrubState

import SwiftUI

// MARK: - ScrubberBlendModeModifier (descriptor 0x1ce24217c; body 0x1ce06ec88)

extension MCUI {
    struct ScrubberBlendModeModifier: ViewModifier {
        @Environment(\.colorSchemeContrast) var contrast   // field _contrast; ColorSchemeContrast metadata read at 0x1ce06ecb0 (keypath leaf not named in the binary)

        func body(content: Content) -> some View {
            // 0x1ce06ed48 reads contrast, 0x1ce06ed5c builds ColorSchemeContrast.standard (slot 0x1e0108590),
            // 0x1ce06ed7c calls ColorSchemeContrast.== ; result selects the blend mode at 0x1ce06edfc:
            //   equal   -> BlendMode.plusLighter (slot 0x1e010b4f8)
            //   notEqual -> BlendMode.normal     (slot 0x1e010b530)
            content.blendMode(contrast == .standard ? .plusLighter : .normal)   // _BlendModeEffect via ModifiedContent at 0x1ce06ee24
        }
    }
}
// bodytype: ModifiedContent<_ViewModifier_Content<ScrubberBlendModeModifier>, _BlendModeEffect>

// MARK: - ScrubberWindowPropertiesModifier (descriptor 0x1ce241fd4, anonymous parent 0x1ce241fcc; body thunk 0x1ce06d958 -> 0x1ce06d51c)

// extension MCUI {
//     fileprivate struct ScrubberWindowPropertiesModifier: ViewModifier {
        // needs ScrubberViewModel (other file): let viewModel: ScrubberViewModel          // field `viewModel`

//         func body(content: Content) -> some View {
            // 0x1ce06d618 loads viewModel.interactionModel (ScrubberViewModel field 0, +0x10); 0x1ce06d674 wraps it in Bindable (Observable).
            // 0x1ce06d690 keypath 0x1ce202c60: ScrubberInteractionViewModel -> Optional<CGFloat-like> (getter 0x1cdf09588)  [windowWidth]
            // 0x1ce06d708 keypath 0x1ce202c88: ScrubberInteractionViewModel -> Optional<Int>        (getter 0x1cdf095bc)  [name not in the binary]
            // 0x1ce06d744 Alignment.center; 0x1ce06d7b0 ModifiedContent<_, _BackgroundModifier<WindowPropertiesReader>>
            // needs ScrubberViewModel, ScrubberInteractionViewModel, WindowPropertiesReader (other file):
            //   @Bindable var interaction = viewModel.interactionModel
            //   content.background(WindowPropertiesReader(windowWidth: $interaction.windowWidth, maximumFramesPerSecond: $interaction.<UNREAD name of 0x1ce202c88 leaf>), alignment: .center)
            // UNREAD 0x1ce06d7d0.. tail (exact background overload used)
//         }
//     }
// }
// bodytype: ModifiedContent<_ViewModifier_Content<ScrubberWindowPropertiesModifier>, _BackgroundModifier<WindowPropertiesReader>>

// MARK: - WindowPropertiesReader (descriptor 0x1ce241f70; UIViewControllerRepresentable; makeUIViewController 0x1ce06da74 region)
// Fields: _windowWidth: Binding<?>? (<?>y<?>SgG), _maximumFramesPerSecond: Binding<Int?> (<?>ySiSgG)
// UNREAD makeUIViewController/updateUIViewController (0x1ce06da74...), WindowPropertiesReaderViewController (descriptor 0x1ce241904) and its init(coder:) 0x1ce06db68 (fatalError, Scrubber.swift line 0x908).
// bodytype: Never

// MARK: - Scrubber (descriptor 0x1ce2418b0; View witness: body 0x1ce0614ac -> 0x1ce05dd60; init 0x1ce0614b0)
// Everything here is commented because it needs ScrubberViewModel / ScrubberProxy / ScrubberLoadingConfiguration / ScrubberSection /
// ScrubberMarker.Value / ScrubberTapAction (other files). Generic over three accessory views (x, q_, q0_), each `View` (metadata 0x1ce05dcc0).
//
// Stored properties, in order (field descriptor 0x1ce2418b0+16):
//   _viewModel                  State<ScrubberViewModel>             +0x00  (wrappedValue getter 0x1ce05d890 = State.wrappedValue; init stores (obj, nil) at 0x1ce061704, obj = ScrubberViewModel.init via 0x1ce079b20)
//   _proxy                      Environment<ScrubberProxy?>          +0x10  (Environment(Observable) init at 0x1ce061564, tag byte at +0x18)
//   _contrast                   Environment<ColorSchemeContrast>     keypath 0x1ce2011b0 (leaf getter 0x1d02011d2 not named)
//   _isTooltipEnabled           Environment<Bool>                    keypath 0x1ce2011e8 -> EnvironmentKey __Key_scrubberTooltipEnabled
//   _timeLabelsVisible          Environment<Bool>                    keypath 0x1ce201210 -> __Key_scrubberTimeLabelsVisible
//   _tooltipMeasuresInterval    Environment<Bool>                    keypath 0x1ce201238 -> __Key_scrubberTooltipMeasuresInterval
//   duration                    Double?
//   loadingConfiguration        ScrubberLoadingConfiguration
//   playbackRate                Double
//   sections                    [ScrubberSection]
//   markers                     [ScrubberMarker.Value]
//   customLeadingAccessory      x
//   customCenterAccessory       q_
//   customTrailingAccessory     q0_
//
// Initializer read at 0x1ce0614b0 (parameter roles inferred only where the code proves them):
//   duration = (durationParam != nil && durationParam! > 0) ? durationParam : nil      // 0x1ce06162c..0x1ce061658 (cmp nil flag, fcmp #0.0, csel)
//   loadingConfiguration = param (3 bytes + 8 bytes + 1 byte copied)                    // 0x1ce06165c..0x1ce06167c
//   playbackRate = param                                                                 // 0x1ce061688
//   sections = param                                                                     // 0x1ce061698
//   markers = [] (empty array storage constant, slot 0x1e0169448)                        // 0x1ce0616a8
//   field at +0x70 (customCenterAccessory) = result of calling a @ViewBuilder closure    // 0x1ce0616c0
// UNREAD: the other init overloads, which parameter feeds sections vs. markers vs. leading/trailing accessory, ScrubberViewModel.init arguments (0x1ce079b20).
//
// body (0x1ce05dd60, ~990 instructions; nested closures in other functions). Outer chain proven by bodytype, in source order:
//   VStack(alignment: .center, spacing: <UNREAD>) { <closure 0x1ce05ecd0, UNREAD> }                       // 0x1ce05e658 HorizontalAlignment.center, VStack.init 0x1ce05e688; closure captures (Bool at +0x2b0 = `viewModel.<Double @0x58 of ScrubberPlayhead via keypath 0x1ce2012e8> == 0`, 0x1ce05e5b8..0x1ce05e624)
//   .modifier(ScrubberBlendModeModifier())                                                                  // 0x1ce05e6e0 (uses keypath 0x1ce201 1b0 store at 0x1ce05e694: the `_contrast` environment is forwarded)
//   .overlay(alignment: .center) { <closure 0x1ce060f68> }                                                  // 0x1ce05e730 Alignment.center, overlay 0x1ce05e794
//   .onChange(of: Bool, initial: <UNREAD>) { <closure 0x1ce07aba4 thunk, UNREAD> }                         // 0x1ce05e8b0; the Bool is read at 0x1ce05e7b8..0x1ce05e7cc from the Environment at field +0x54 (_tooltipMeasuresInterval)
//   .modifier(ScrubberStateChangeModifier(viewModel:duration:loadingConfiguration:playbackRate:sections:markers:proxy:))  // 0x1ce05ebd0
//   .onGeometryChange(for: CGFloat.self) { <UNREAD transform> } action: { <closure 0x1ce07ac60 thunk, UNREAD> }  // 0x1ce05eb28
//   .modifier(ScrubberWindowPropertiesModifier(viewModel:))                                                 // 0x1ce05ebd0 region
//   .environment(\.layoutDirection, <UNREAD value>)                                                         // keypath 0x1ce201350 (<?> -> <?>), .environment 0x1ce05ec6c
//
// Overlay closure (0x1ce060f68), read in full:
//   if isTooltipEnabled {                                  // field +0x4c Environment<Bool>.wrappedValue (0x1ce061040), tbz at 0x1ce06104c
//       GeometryReader { <closure 0x1ce080d78 with captured Scrubber copy, UNREAD> }   // allocObject 0x1ce06108c, partial apply 0x1ce0610c4
//   }                                                      // else Optional.none (x16 = 0, x22 = 0 at 0x1ce061044)
// Resulting type: Optional<GeometryReader<ModifiedContent<Color, ScrubberTooltipModifier>>>.
//
// UNREAD 0x1ce05ecd0 (VStack content: TimelineView<AnimationTimelineSchedule,...> { MediaTimelineControl + ScrubberAccessibilityModifier, _AllowsHitTestingModifier,
//        _MaskAlignmentEffect<ScrubberBufferingMask>, ScrubberHoverEffectModifier, AutomationModifier, MarkersModifier, _ScaleEffect, SectionDelimiterModifier,
//        _AnimationModifier<Double>, ScrubberOverlayTextModifier, .id(Date), _PaddingLayout }, Scrubber.CompanionViews { _OffsetEffect, _AnimationModifier<ScrubState>, _ScaleEffect, _AnimationModifier<Double> })
// bodytype: Scrubber	ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<some(onChange)<ModifiedContent<ModifiedContent<VStack<TupleContent<Pack{TimelineView<AnimationTimelineSchedule, ModifiedContent<some(onChange)<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<MediaTimelineControl, ScrubberAccessibilityModifier>, _AllowsHitTestingModifier>, _MaskAlignmentEffect<ScrubberBufferingMask>>, ScrubberHoverEffectModifier>, AutomationModifier>, MarkersModifier>, _ScaleEffect>, SectionDelimiterModifier>, _AnimationModifier<Double>>, ScrubberOverlayTextModifier>, Date>, _PaddingLayout>>, ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<Scrubber.CompanionViews<A, <?q>, <?q>, <?0>>, _OffsetEffect>, _AnimationModifier<ScrubState>>, _ScaleEffect>, _AnimationModifier<Double>>}>>, ScrubberBlendModeModifier>, _OverlayModifier<Optional<GeometryReader<ModifiedContent<Color, ScrubberTooltipModifier>>>>>, Bool>, ScrubberStateChangeModifier>, _GeometryActionModifier<CGFloat>>, ScrubberWindowPropertiesModifier>, _EnvironmentKeyWritingModifier<LayoutDirection>>

// MARK: - Other types in this file's run, not ported (UNREAD)
// UNREAD Scrubber.CompanionViews (0x1ce24203c; body 0x1ce064eb4), .AccessoryButton (0x1ce2425f8; body 0x1ce064da0), ViewThatExists 0x1ce06523c, CustomAccessoriesStyle 0x1ce0654a4,
//        SensitivityLabel 0x1ce0660b0, CenterCompanionView 0x1ce066454, AccessoryViewsPriorityPool 0x1ce067b3c (+Position 0x1ce066b28),
//        ScrubberStateChangeModifier 0x1ce068a84 (-> 0x1ce067b40), ScrubberHoverEffectModifier 0x1ce068a88, TimedView 0x1ce068e44, ScrubberBufferingMask 0x1ce0692b4,
//        SectionDelimiterModifier 0x1ce069ff8 (+DelimiterShape 0x1ce069dfc), MarkersModifier 0x1ce06adc4 (+Marker 0x1ce06ab9c, MarkerTransition, MarkerLayout),
//        ScrubberTooltipModifier 0x1ce06c438 (+NonAnimatingOffset 0x1ce06c5d8, ContentView 0x1ce06c994), ScrubberTooltipContent 0x1ce06d4e0, ScrubContext 0x1ce06eec4, ScrubberReader 0x1ce06f4d4.
