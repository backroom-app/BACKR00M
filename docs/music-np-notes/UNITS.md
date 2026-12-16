# Port units: status (one line each; the coordinator updates this)

Done (parse only): P10 artwork view (custom background factory must be set), P21/P22 route and attribution, P33 headers/footer, P5 mini gestures, P7 layout (its alternate paths 0x1006b2d8c/2fd8/324c are P30), P1 mount/session, P3 bottom player, P8 background, P9 content view, P15 show/hide, P17 audio badge, P18 transport, P19 shuffle/repeat, P20 transitions, P23 title stack, P25 time control, P27 bottom scrubber, P28 volume (stub: no slider code exported), P31 backdrop, P34/P35 queue layout and empty state, P33 queue cell (file landed)
Running: P4, P6, P11, P12, P13, P14, P16, P24, P26, P29, P30, P32, P36, P37, P38; reader: palette-transition-2
Blocked: P2 open/close (needs UIKitCore's _UISheetAnimationController; Ghidra analysis of UIKitCore running); P39 static lyrics (not exported)

Next, in order
1. When all running units land: one integration pass (Opus): name check across files (types defined once, properties used = properties defined), resolve the cross-unit needs listed in each unit's report (WIRING.md), apply WIRING.md.
2. P2 from UIKitCore's sheet animator + palette reads.
3. First real compile: IPA job on GitHub Actions; fix its errors.
