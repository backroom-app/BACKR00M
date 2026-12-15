# Views-Onboarding

Folder `Backroom/Views/Onboarding`: 3 files, 28 types, 115 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (17), Debug (4), Views-Shared (4), Backend-Settings (3), Core-Onboarding (2), Views-Settings (2), App (1), Backend-Playback (1).

Its types are used from: App (11), Views-NowPlaying (8), Views-Lyrics (4), Views-Stats (4), Views-Album (3), Views-Library (3), Views-Shared (3), Views-Social (2), Debug (1), Views-Create (1), Views-MCUIHost (1).

## Files

- `Views/Onboarding/OnboardingView.swift`: FirstLaunchView, LegalAgreementText, OnboardingView, TermsAcceptance
- `Views/Onboarding/Tips.swift`: AppTips, ArtistMenuTip, CenteredIconTipStyle, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TrackSwipeTip, View (extension)
- `Views/Onboarding/Tour.swift`: AppRouter, TourController, TourOverlay, TourStep, TourStep (extension)

## Types

### AppRouter (class)

Declared: `Views/Onboarding/Tour.swift:11`

Used by 13 files: `App/BackroomApp.swift` 1, `App/BackroomAppDelegate.swift` 1, `App/ContentView.swift` 1, `Debug/ScreenFacts+Current.swift` 1, `Views/Library/LibraryJump.swift` 2, `Views/Library/LibraryView.swift` 2, `Views/NowPlaying/LNPopupSkipInstaller.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Shared/Toast.swift` 1, `Views/Social/SocialInbox.swift` 2, `Views/Social/SocialProfileCode.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Stats/StatsPageDots.swift` 1

Uses: AppTab, Design, Design.Onboarding, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, TipArea, TipRule, TourController, TourOverlay, TourStep, TrailingSwipeMarker.View

- `static let shared` (Views/Onboarding/Tour.swift:12)
- `var tab: AppTab` (Views/Onboarding/Tour.swift:13)
- `var isPopupOpen` (Views/Onboarding/Tour.swift:14)
- `let tappedAgain` (Views/Onboarding/Tour.swift:15)
- `var recapPending` (Views/Onboarding/Tour.swift:16)
- `func openRecap()` (Views/Onboarding/Tour.swift:18)
- `func takeRecap() -> Bool` (Views/Onboarding/Tour.swift:24)
- `func select(_ next: AppTab)` (Views/Onboarding/Tour.swift:30)

### AppTips (enum)

Declared: `Views/Onboarding/Tips.swift:219`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static func configure()` (Views/Onboarding/Tips.swift:221)

### ArtistMenuTip (struct)

Declared: `Views/Onboarding/Tips.swift:25`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Title.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AppTips, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:26)
- `var title: Text` (Views/Onboarding/Tips.swift:27)
- `var message: Text?` (Views/Onboarding/Tips.swift:28)
- `var image: Image?` (Views/Onboarding/Tips.swift:29)

### CenteredIconTipStyle (struct)

Declared: `Views/Onboarding/Tips.swift:106`

Used by 2 files: `App/ContentView.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `func makeBody(configuration: Configuration) -> some View` (Views/Onboarding/Tips.swift:107)

### FirstLaunchView (struct)

Declared: `Views/Onboarding/OnboardingView.swift:377`

Used by 1 files: `App/BackroomApp.swift` 2

Uses: Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LegalAgreementText, LegalDoc, LegalDocView, OnboardingView, TermsAcceptance, TrailingSwipeMarker.View

- `static var shouldShow: Bool` (Views/Onboarding/OnboardingView.swift:378)
- `var onFinish: () -> Void` (Views/Onboarding/OnboardingView.swift:387)
- `var body: some View` (Views/Onboarding/OnboardingView.swift:391)

### LegalAgreementText (struct)

Declared: `Views/Onboarding/OnboardingView.swift:429`

Used by 1 files: `Views/Create/CreateView.swift` 1

Uses: Design, Design.Onboarding, Design.Space, FileDefaults, FirstLaunchView, LaunchHooks, LegalDoc, LegalDocView, OnboardingView, TermsAcceptance, TrailingSwipeMarker.View

- `var body: some View` (Views/Onboarding/OnboardingView.swift:432)

### LongPressTip (struct)

Declared: `Views/Onboarding/Tips.swift:76`

Used by 1 files: `Views/Library/LibraryListsView.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:77)
- `var title: Text` (Views/Onboarding/Tips.swift:78)
- `var message: Text?` (Views/Onboarding/Tips.swift:79)
- `var image: Image?` (Views/Onboarding/Tips.swift:80)

### LyricMeaningTip (struct)

Declared: `Views/Onboarding/Tips.swift:39`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:40)
- `var title: Text` (Views/Onboarding/Tips.swift:41)
- `var message: Text?` (Views/Onboarding/Tips.swift:42)
- `var image: Image?` (Views/Onboarding/Tips.swift:43)

### LyricsAttachTip (struct)

Declared: `Views/Onboarding/Tips.swift:69`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:70)
- `var title: Text` (Views/Onboarding/Tips.swift:71)
- `var message: Text?` (Views/Onboarding/Tips.swift:72)
- `var image: Image?` (Views/Onboarding/Tips.swift:73)

### LyricsOffsetTip (struct)

Declared: `Views/Onboarding/Tips.swift:62`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:63)
- `var title: Text` (Views/Onboarding/Tips.swift:64)
- `var message: Text?` (Views/Onboarding/Tips.swift:65)
- `var image: Image?` (Views/Onboarding/Tips.swift:66)

### LyricsReloadTip (struct)

Declared: `Views/Onboarding/Tips.swift:48`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:49)
- `var title: Text` (Views/Onboarding/Tips.swift:50)
- `var message: Text?` (Views/Onboarding/Tips.swift:51)
- `var image: Image?` (Views/Onboarding/Tips.swift:52)

### LyricsStarTip (struct)

Declared: `Views/Onboarding/Tips.swift:55`

Used by: no other file.

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:56)
- `var title: Text` (Views/Onboarding/Tips.swift:57)
- `var message: Text?` (Views/Onboarding/Tips.swift:58)
- `var image: Image?` (Views/Onboarding/Tips.swift:59)

### MiniBarFrame (class)

Declared: `Views/Onboarding/Tips.swift:239`

Used by 6 files: `App/ContentView.swift` 1, `Views/MCUIHost/MCUIMount.swift` 1, `Views/Onboarding/Tour.swift` 2, `Views/Shared/TabBarStripBlocker.swift` 1, `Views/Shared/UniversalButton.swift` 1, `Views/Stats/StatsPageDots.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static let shared` (Views/Onboarding/Tips.swift:240)
- `private(set) var frame: CGRect` (Views/Onboarding/Tips.swift:241)
- `weak var bar: UIView?` (Views/Onboarding/Tips.swift:242)
- `weak var tabBar: UIView?` (Views/Onboarding/Tips.swift:243)
- `private(set) var tabFrame: CGRect` (Views/Onboarding/Tips.swift:244)
- `private(set) var lane: BottomStack.Lane?` (Views/Onboarding/Tips.swift:245)

### MiniBarTip (struct)

Declared: `Views/Onboarding/Tips.swift:9`

Used by 2 files: `App/ContentView.swift` 2, `Views/Onboarding/Tour.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static var tourRunning: Bool` (Views/Onboarding/Tips.swift:11)
- `var rules: [Rule]` (Views/Onboarding/Tips.swift:12)
- `var title: Text` (Views/Onboarding/Tips.swift:13)
- `var message: Text?` (Views/Onboarding/Tips.swift:14)
- `var image: Image?` (Views/Onboarding/Tips.swift:15)

### MiniBarTipAnchor (struct)

Declared: `Views/Onboarding/Tips.swift:386`

Used by 1 files: `App/ContentView.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `let enabled: Bool` (Views/Onboarding/Tips.swift:388)
- `var body: some View` (Views/Onboarding/Tips.swift:390)

### NowPlayingSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:18`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Title.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:19)
- `var title: Text` (Views/Onboarding/Tips.swift:20)
- `var message: Text?` (Views/Onboarding/Tips.swift:21)
- `var image: Image?` (Views/Onboarding/Tips.swift:22)

### OnboardingView (struct)

Declared: `Views/Onboarding/OnboardingView.swift:6`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: Design, Design.Onboarding, Design.Space, FileDefaults, FirstLaunchView, LaunchHooks, LegalAgreementText, LegalDoc, LegalDocView, TermsAcceptance, TrailingSwipeMarker.View

- `static let completedKey` (Views/Onboarding/OnboardingView.swift:7)
- `static var shouldShow: Bool` (Views/Onboarding/OnboardingView.swift:9)
- `var onFinish: () -> Void` (Views/Onboarding/OnboardingView.swift:16)
- `var body: some View` (Views/Onboarding/OnboardingView.swift:22)

### QualityTip (struct)

Declared: `Views/Onboarding/Tips.swift:90`

Used by 1 files: `Views/Album/AlbumDetailView+Subtitle.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:91)
- `var title: Text` (Views/Onboarding/Tips.swift:92)
- `var message: Text?` (Views/Onboarding/Tips.swift:93)
- `var image: Image?` (Views/Onboarding/Tips.swift:94)

### QueueSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:32`

Used by 1 files: `Views/NowPlaying/UpNextList.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:33)
- `var title: Text` (Views/Onboarding/Tips.swift:34)
- `var message: Text?` (Views/Onboarding/Tips.swift:35)
- `var image: Image?` (Views/Onboarding/Tips.swift:36)

### StatsSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:97`

Used by 1 files: `Views/Stats/RadioView.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:98)
- `var title: Text` (Views/Onboarding/Tips.swift:99)
- `var message: Text?` (Views/Onboarding/Tips.swift:100)
- `var image: Image?` (Views/Onboarding/Tips.swift:101)

### TermsAcceptance (enum)

Declared: `Views/Onboarding/OnboardingView.swift:368`

Used by: no other file.

Uses: Design, Design.Onboarding, Design.Space, FileDefaults, FirstLaunchView, LaunchHooks, LegalAgreementText, LegalDoc, LegalDocView, OnboardingView, TrailingSwipeMarker.View

- `static let key` (Views/Onboarding/OnboardingView.swift:369)
- `static let currentVersion` (Views/Onboarding/OnboardingView.swift:370)
- `static func needsAcceptance(acceptedVersion: Int) -> Bool` (Views/Onboarding/OnboardingView.swift:372)

### TipArea (enum)

Declared: `Views/Onboarding/Tips.swift:137`

Used by 1 files: `Views/Onboarding/Tour.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static var screen: CGRect` (Views/Onboarding/Tips.swift:138)
- `static var top: CGFloat` (Views/Onboarding/Tips.swift:139)
- `static var bottomBars: [CGRect]` (Views/Onboarding/Tips.swift:140)

### TipCard (struct)

Declared: `Views/Onboarding/Tips.swift:180`

Used by: no other file.

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `let image: Image?` (Views/Onboarding/Tips.swift:181)
- `let title: Text?` (Views/Onboarding/Tips.swift:182)
- `let message: Text?` (Views/Onboarding/Tips.swift:183)
- `let onClose: () -> Void` (Views/Onboarding/Tips.swift:184)
- `var body: some View` (Views/Onboarding/Tips.swift:186)

### TipParking (enum)

Declared: `Views/Onboarding/Tips.swift:128`

Used by: no other file.

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static func park(_ id: String)` (Views/Onboarding/Tips.swift:131)
- `static func unpark(_ id: String)` (Views/Onboarding/Tips.swift:132)
- `static func isParked(_ id: String) -> Bool` (Views/Onboarding/Tips.swift:133)

### TourController (class)

Declared: `Views/Onboarding/Tour.swift:93`

Used by 1 files: `App/BackroomApp.swift` 3

Uses: AppRouter, AppTab, Design, Design.Onboarding, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, TipArea, TipRule, TourOverlay, TourStep, TrailingSwipeMarker.View

- `static let shared` (Views/Onboarding/Tour.swift:94)
- `private(set) var steps: [TourStep]` (Views/Onboarding/Tour.swift:96)
- `private(set) var index` (Views/Onboarding/Tour.swift:97)
- `private(set) var isRunning` (Views/Onboarding/Tour.swift:98)
- `private(set) var isMoving` (Views/Onboarding/Tour.swift:100)
- `private(set) var spotlight: CGRect?` (Views/Onboarding/Tour.swift:101)
- `private(set) var pressPoint: CGPoint?` (Views/Onboarding/Tour.swift:103)
- `var current: TourStep?` (Views/Onboarding/Tour.swift:108)
- `static var forcedAtLaunch: Bool` (Views/Onboarding/Tour.swift:111)
- `func start(_ steps: [TourStep] = TourStep.all)` (Views/Onboarding/Tour.swift:119)
- `func next()` (Views/Onboarding/Tour.swift:129)
- `func back()` (Views/Onboarding/Tour.swift:134)
- `func finish()` (Views/Onboarding/Tour.swift:139)

### TourOverlay (struct)

Declared: `Views/Onboarding/Tour.swift:202`

Used by: no other file.

Uses: AppRouter, AppTab, Design, Design.Onboarding, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, TipArea, TipRule, TourController, TourStep, TrailingSwipeMarker.View

- `var body: some View` (Views/Onboarding/Tour.swift:205)

### TourStep (struct)

Declared: `Views/Onboarding/Tour.swift:43`; extended: `Views/Onboarding/Tour.swift:55`

Used by: no other file.

Uses: AppRouter, AppTab, Design, Design.Onboarding, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, TipArea, TipRule, TourController, TourOverlay, TrailingSwipeMarker.View

- `let id` (Views/Onboarding/Tour.swift:44)
- `var symbol: String` (Views/Onboarding/Tour.swift:45)
- `var title: String` (Views/Onboarding/Tour.swift:46)
- `var message: String` (Views/Onboarding/Tour.swift:47)
- `var spotlight: () -> CGRect?` (Views/Onboarding/Tour.swift:49)
- `var pressesSpotlight` (Views/Onboarding/Tour.swift:51)
- `var action: () async -> Void` (Views/Onboarding/Tour.swift:52)
- `static var all: [TourStep]` (Views/Onboarding/Tour.swift:57)

### TrackSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:83`

Used by 2 files: `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumSongRow.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:84)
- `var title: Text` (Views/Onboarding/Tips.swift:85)
- `var message: Text?` (Views/Onboarding/Tips.swift:86)
- `var image: Image?` (Views/Onboarding/Tips.swift:87)

## Extensions here of types from elsewhere

### View (a system type)

Extended in: `Views/Onboarding/Tips.swift:143`

- `func anchoredTip(_ tip: (any Tip)?, works: Bool = true, arrowEdge: Edge = .top) -> some View` (Views/Onboarding/Tips.swift:144)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (22 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:158`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:25`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:295`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:48`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:100`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:90`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:112`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:151`
- TourStep: `Views/Onboarding/Tour.swift:52`

### all (3 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:12`
- DefaultModules: `Core/Modules/DefaultModules.swift:14`
- TourStep: `Views/Onboarding/Tour.swift:57`

### back (2 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:21`
- TourController: `Views/Onboarding/Tour.swift:134`

### bar (2 types)

- MiniBarFrame: `Views/Onboarding/Tips.swift:242`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:7`

### configure (2 types)

- AppTips: `Views/Onboarding/Tips.swift:221`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:96`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:576`
- CleanRun: `Core/Clean/CleanRun.swift:110`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:108`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### currentVersion (2 types)

- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:4`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:370`

### enabled (8 types)

- AppleSignInFlag: `Views/Create/CreateView.swift:22`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:58`
- LaunchHooks: `Debug/LaunchHooks.swift:17`
- MiniBarTipAnchor: `Views/Onboarding/Tips.swift:388`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:106`
- SongComments: `Views/NowPlaying/SongComments.swift:80`, `Views/NowPlaying/SongComments.swift:82`
- SwipePager: `Views/Shared/SwipePager.swift:22`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:17`

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:54`
- CleanRun: `Core/Clean/CleanRun.swift:127`
- CommentOutbox: `Core/Comments/CommentWire.swift:258`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:139`

### frame (2 types)

- FrameVideoSource: `Views/Shared/AnimatedCover.swift:280`
- MiniBarFrame: `Views/Onboarding/Tips.swift:241`

### image (20 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:22`
- Covers: `Backend/Artwork/Covers.swift:43`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Artwork/ImageStore.swift:60`
- ImageStore: `Backend/Artwork/ImageStore.swift:146`
- LongPressTip: `Views/Onboarding/Tips.swift:80`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:43`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:73`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:66`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:52`
- LyricsStarTip: `Views/Onboarding/Tips.swift:59`
- MiniBarTip: `Views/Onboarding/Tips.swift:15`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:22`
- ProfileQR: `Views/Social/SocialProfileCode.swift:7`
- QualityTip: `Views/Onboarding/Tips.swift:94`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:36`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:101`
- TipCard: `Views/Onboarding/Tips.swift:181`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:87`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:97`

### isMoving (2 types)

- LyricVideoRenderer.Background: `Backend/Artwork/LyricVideoRenderer.swift:16`
- TourController: `Views/Onboarding/Tour.swift:100`

### isRunning (3 types)

- ScanQueue: `Backend/Library/ScanQueue.swift:2`
- TourController: `Views/Onboarding/Tour.swift:98`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:33`

### lane (3 types)

- BottomStack: `Core/Shared/BottomStack.swift:81`
- MiniBarFrame: `Views/Onboarding/Tips.swift:245`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:19`

### makeBody (7 types)

- CenteredIconTipStyle: `Views/Onboarding/Tips.swift:107`
- DimPressStyle: `Views/NowPlaying/PressStyles.swift:37`
- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:45`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:18`
- PopoverStepButtonStyle: `Views/Shared/ArrowPopover.swift:27`
- SocialMoveLabel: `Views/Social/SocialProfile.swift:764`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

### message (24 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- ChatSend: `Core/Models/ChatThreads.swift:155`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:12`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- EmptiedFolder: `Core/Library/LibraryArchive.swift:20`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:22`
- LongPressTip: `Views/Onboarding/Tips.swift:79`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:42`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:72`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:65`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:51`
- LyricsStarTip: `Views/Onboarding/Tips.swift:58`
- MiniBarTip: `Views/Onboarding/Tips.swift:14`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:21`
- QualityTip: `Views/Onboarding/Tips.swift:93`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:35`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:154`
- SocialChats: `Views/Social/SocialChats.swift:47`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:151`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:47`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### next (10 types)

- DeezerProfile.Page: `Core/Import/ImportBatch.swift:33`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- NewestAnswerByKey: `Core/Work/Newest.swift:42`
- ScreenSettle: `Core/Support/NamedScreen.swift:155`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:11`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:11`
- TourController: `Views/Onboarding/Tour.swift:129`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:11`

### onClose (4 types)

- CoverEditButtons: `Views/Album/AlbumEditPieces.swift:32`
- TipCard: `Views/Onboarding/Tips.swift:184`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:134`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:78`

### onFinish (2 types)

- FirstLaunchView: `Views/Onboarding/OnboardingView.swift:387`
- OnboardingView: `Views/Onboarding/OnboardingView.swift:16`

### rules (14 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:26`
- LongPressTip: `Views/Onboarding/Tips.swift:77`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:40`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:70`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:63`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:49`
- LyricsStarTip: `Views/Onboarding/Tips.swift:56`
- MiniBarTip: `Views/Onboarding/Tips.swift:12`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:19`
- QualityTip: `Views/Onboarding/Tips.swift:91`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:33`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:11`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:98`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:84`

### screen (2 types)

- LaunchHooks: `Debug/LaunchHooks.swift:60`
- TipArea: `Views/Onboarding/Tips.swift:138`

### shouldShow (2 types)

- FirstLaunchView: `Views/Onboarding/OnboardingView.swift:378`
- OnboardingView: `Views/Onboarding/OnboardingView.swift:9`

### spotlight (2 types)

- TourController: `Views/Onboarding/Tour.swift:101`
- TourStep: `Views/Onboarding/Tour.swift:49`

### start (25 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:25`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:122`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:221`
- Lantern: `Backend/Support/Lantern+Device.swift:68`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- PushDevices: `Backend/Support/PushDevices.swift:18`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:311`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:119`

### steps (3 types)

- CleanRun: `Core/Clean/CleanRun.swift:99`
- ImportService: `Core/Import/LibraryImportFile.swift:86`
- TourController: `Views/Onboarding/Tour.swift:96`

### symbol (4 types)

- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:59`
- HomePage.TopButton: `Core/Library/HomePage.swift:30`
- LyricReload: `Core/Lyrics/LyricReload.swift:13`
- TourStep: `Views/Onboarding/Tour.swift:45`

### tab (4 types)

- AppRouter: `Views/Onboarding/Tour.swift:13`
- LaunchHooks: `Debug/LaunchHooks.swift:77`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:63`
- ScreenFacts: `Debug/ScreenFacts.swift:5`

### tabBar (2 types)

- MiniBarFrame: `Views/Onboarding/Tips.swift:243`
- TabBarStripBlockerView: `Views/Shared/TabBarStripBlocker.swift:49`

### top (5 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`
