# Views-Onboarding

Folder `Backroom/Views/Onboarding`: 3 files, 28 types, 112 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (19), Debug (4), Views-Shared (4), Backend-Create (3), Backend-Settings (3), Core-Onboarding (2), Views-Settings (2), App (1), Backend-Playback (1).

Its types are used from: App (10), Views-NowPlaying (6), Views-Lyrics (5), Views-Album (3), Views-Library (3), Views-Shared (3), Views-Stats (3), Debug (1), Views-Create (1), Views-MCUIHost (1), Views-Social (1).

## Files

- `Views/Onboarding/OnboardingView.swift`: FirstLaunchView, LegalAgreementText, OnboardingView, TermsAcceptance
- `Views/Onboarding/Tips.swift`: AppTips, ArtistMenuTip, CenteredIconTipStyle, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, StatsSwipeTip, TipArea, TipCard, TipParking, TrackSwipeTip, View (extension)
- `Views/Onboarding/Tour.swift`: AppRouter, TourController, TourOverlay, TourStep, TourStep (extension)

## Types

### AppRouter (class)

Declared: `Views/Onboarding/Tour.swift:11`

Used by 10 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 1, `Debug/ScreenFacts+Current.swift` 1, `Views/Library/LibraryJump.swift` 2, `Views/Library/LibraryView.swift` 1, `Views/NowPlaying/LNPopupSkipInstaller.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Shared/Toast.swift` 1, `Views/Social/SocialProfileCode.swift` 1, `Views/Stats/StatsPageDots.swift` 1

Uses: AppTab, Design, Design.Onboarding, Design.Page, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, SocialFriends.State, TipArea, TipRule, TourController, TourOverlay, TourStep, TrailingSwipeMarker.View

- `static let shared` (Views/Onboarding/Tour.swift:12)
- `var tab: AppTab` (Views/Onboarding/Tour.swift:13)
- `var isPopupOpen` (Views/Onboarding/Tour.swift:14)
- `let tappedAgain` (Views/Onboarding/Tour.swift:15)
- `func select(_ next: AppTab)` (Views/Onboarding/Tour.swift:17)

### AppTips (enum)

Declared: `Views/Onboarding/Tips.swift:219`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static func configure()` (Views/Onboarding/Tips.swift:221)

### ArtistMenuTip (struct)

Declared: `Views/Onboarding/Tips.swift:25`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 3

Uses: AppTips, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:26)
- `var title: Text` (Views/Onboarding/Tips.swift:27)
- `var message: Text?` (Views/Onboarding/Tips.swift:28)
- `var image: Image?` (Views/Onboarding/Tips.swift:29)

### CenteredIconTipStyle (struct)

Declared: `Views/Onboarding/Tips.swift:106`

Used by 2 files: `App/ContentView.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `func makeBody(configuration: Configuration) -> some View` (Views/Onboarding/Tips.swift:107)

### FirstLaunchView (struct)

Declared: `Views/Onboarding/OnboardingView.swift:377`

Used by 1 files: `App/BackroomApp.swift` 2

Uses: Design, Design.Onboarding, Design.Page, Design.Space, FileDefaults, LaunchHooks, LegalAgreementText, LegalDoc, LegalDocView, OnboardingView, SocialFriends.State, TermsAcceptance, TrailingSwipeMarker.View

- `static var shouldShow: Bool` (Views/Onboarding/OnboardingView.swift:378)
- `var onFinish: () -> Void` (Views/Onboarding/OnboardingView.swift:387)
- `var body: some View` (Views/Onboarding/OnboardingView.swift:391)

### LegalAgreementText (struct)

Declared: `Views/Onboarding/OnboardingView.swift:429`

Used by 1 files: `Views/Create/CreateView.swift` 1

Uses: Design, Design.Onboarding, Design.Page, Design.Space, FileDefaults, FirstLaunchView, LaunchHooks, LegalDoc, LegalDocView, OnboardingView, SocialFriends.State, TermsAcceptance, TrailingSwipeMarker.View

- `var body: some View` (Views/Onboarding/OnboardingView.swift:432)

### LongPressTip (struct)

Declared: `Views/Onboarding/Tips.swift:76`

Used by 1 files: `Views/Library/LibraryListsView.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:77)
- `var title: Text` (Views/Onboarding/Tips.swift:78)
- `var message: Text?` (Views/Onboarding/Tips.swift:79)
- `var image: Image?` (Views/Onboarding/Tips.swift:80)

### LyricMeaningTip (struct)

Declared: `Views/Onboarding/Tips.swift:39`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:40)
- `var title: Text` (Views/Onboarding/Tips.swift:41)
- `var message: Text?` (Views/Onboarding/Tips.swift:42)
- `var image: Image?` (Views/Onboarding/Tips.swift:43)

### LyricsAttachTip (struct)

Declared: `Views/Onboarding/Tips.swift:69`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:70)
- `var title: Text` (Views/Onboarding/Tips.swift:71)
- `var message: Text?` (Views/Onboarding/Tips.swift:72)
- `var image: Image?` (Views/Onboarding/Tips.swift:73)

### LyricsOffsetTip (struct)

Declared: `Views/Onboarding/Tips.swift:62`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:63)
- `var title: Text` (Views/Onboarding/Tips.swift:64)
- `var message: Text?` (Views/Onboarding/Tips.swift:65)
- `var image: Image?` (Views/Onboarding/Tips.swift:66)

### LyricsReloadTip (struct)

Declared: `Views/Onboarding/Tips.swift:48`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:49)
- `var title: Text` (Views/Onboarding/Tips.swift:50)
- `var message: Text?` (Views/Onboarding/Tips.swift:51)
- `var image: Image?` (Views/Onboarding/Tips.swift:52)

### LyricsStarTip (struct)

Declared: `Views/Onboarding/Tips.swift:55`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:56)
- `var title: Text` (Views/Onboarding/Tips.swift:57)
- `var message: Text?` (Views/Onboarding/Tips.swift:58)
- `var image: Image?` (Views/Onboarding/Tips.swift:59)

### MiniBarFrame (class)

Declared: `Views/Onboarding/Tips.swift:239`

Used by 6 files: `App/ContentView.swift` 1, `Views/MCUIHost/MCUIMount.swift` 1, `Views/Onboarding/Tour.swift` 2, `Views/Shared/TabBarStripBlocker.swift` 1, `Views/Shared/UniversalButton.swift` 1, `Views/Stats/StatsPageDots.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static let shared` (Views/Onboarding/Tips.swift:240)
- `private(set) var frame: CGRect` (Views/Onboarding/Tips.swift:241)
- `weak var bar: UIView?` (Views/Onboarding/Tips.swift:242)
- `weak var tabBar: UIView?` (Views/Onboarding/Tips.swift:243)
- `private(set) var tabFrame: CGRect` (Views/Onboarding/Tips.swift:244)
- `private(set) var lane: BottomStack.Lane?` (Views/Onboarding/Tips.swift:245)

### MiniBarTip (struct)

Declared: `Views/Onboarding/Tips.swift:9`

Used by 2 files: `App/ContentView.swift` 2, `Views/Onboarding/Tour.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static var tourRunning: Bool` (Views/Onboarding/Tips.swift:11)
- `var rules: [Rule]` (Views/Onboarding/Tips.swift:12)
- `var title: Text` (Views/Onboarding/Tips.swift:13)
- `var message: Text?` (Views/Onboarding/Tips.swift:14)
- `var image: Image?` (Views/Onboarding/Tips.swift:15)

### MiniBarTipAnchor (struct)

Declared: `Views/Onboarding/Tips.swift:386`

Used by 1 files: `App/ContentView.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `let enabled: Bool` (Views/Onboarding/Tips.swift:388)
- `var body: some View` (Views/Onboarding/Tips.swift:390)

### NowPlayingSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:18`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 3

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:19)
- `var title: Text` (Views/Onboarding/Tips.swift:20)
- `var message: Text?` (Views/Onboarding/Tips.swift:21)
- `var image: Image?` (Views/Onboarding/Tips.swift:22)

### OnboardingView (struct)

Declared: `Views/Onboarding/OnboardingView.swift:6`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: Design, Design.Onboarding, Design.Page, Design.Space, FileDefaults, FirstLaunchView, LaunchHooks, LegalAgreementText, LegalDoc, LegalDocView, SocialFriends.State, TermsAcceptance, TrailingSwipeMarker.View

- `static let completedKey` (Views/Onboarding/OnboardingView.swift:7)
- `static var shouldShow: Bool` (Views/Onboarding/OnboardingView.swift:9)
- `var onFinish: () -> Void` (Views/Onboarding/OnboardingView.swift:16)
- `var body: some View` (Views/Onboarding/OnboardingView.swift:22)

### QualityTip (struct)

Declared: `Views/Onboarding/Tips.swift:90`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:91)
- `var title: Text` (Views/Onboarding/Tips.swift:92)
- `var message: Text?` (Views/Onboarding/Tips.swift:93)
- `var image: Image?` (Views/Onboarding/Tips.swift:94)

### QueueSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:32`

Used by 1 files: `Views/NowPlaying/UpNextList.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:33)
- `var title: Text` (Views/Onboarding/Tips.swift:34)
- `var message: Text?` (Views/Onboarding/Tips.swift:35)
- `var image: Image?` (Views/Onboarding/Tips.swift:36)

### StatsSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:97`

Used by 1 files: `Views/Stats/RadioView.swift` 2

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, TipArea, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `var rules: [Rule]` (Views/Onboarding/Tips.swift:98)
- `var title: Text` (Views/Onboarding/Tips.swift:99)
- `var message: Text?` (Views/Onboarding/Tips.swift:100)
- `var image: Image?` (Views/Onboarding/Tips.swift:101)

### TermsAcceptance (enum)

Declared: `Views/Onboarding/OnboardingView.swift:368`

Used by: no other file.

Uses: Design, Design.Onboarding, Design.Page, Design.Space, FileDefaults, FirstLaunchView, LaunchHooks, LegalAgreementText, LegalDoc, LegalDocView, OnboardingView, SocialFriends.State, TrailingSwipeMarker.View

- `static let key` (Views/Onboarding/OnboardingView.swift:369)
- `static let currentVersion` (Views/Onboarding/OnboardingView.swift:370)
- `static func needsAcceptance(acceptedVersion: Int) -> Bool` (Views/Onboarding/OnboardingView.swift:372)

### TipArea (enum)

Declared: `Views/Onboarding/Tips.swift:137`

Used by 1 files: `Views/Onboarding/Tour.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipCard, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static var screen: CGRect` (Views/Onboarding/Tips.swift:138)
- `static var top: CGFloat` (Views/Onboarding/Tips.swift:139)
- `static var bottomBars: [CGRect]` (Views/Onboarding/Tips.swift:140)

### TipCard (struct)

Declared: `Views/Onboarding/Tips.swift:180`

Used by: no other file.

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipParking, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `let image: Image?` (Views/Onboarding/Tips.swift:181)
- `let title: Text?` (Views/Onboarding/Tips.swift:182)
- `let message: Text?` (Views/Onboarding/Tips.swift:183)
- `let onClose: () -> Void` (Views/Onboarding/Tips.swift:184)
- `var body: some View` (Views/Onboarding/Tips.swift:186)

### TipParking (enum)

Declared: `Views/Onboarding/Tips.swift:128`

Used by: no other file.

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipRule, TouchLog, TrackSwipeTip, TrailingSwipeMarker.View

- `static func park(_ id: String)` (Views/Onboarding/Tips.swift:131)
- `static func unpark(_ id: String)` (Views/Onboarding/Tips.swift:132)
- `static func isParked(_ id: String) -> Bool` (Views/Onboarding/Tips.swift:133)

### TourController (class)

Declared: `Views/Onboarding/Tour.swift:80`

Used by 1 files: `App/BackroomApp.swift` 3

Uses: AppRouter, AppTab, Design, Design.Onboarding, Design.Page, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, SocialFriends.State, TipArea, TipRule, TourOverlay, TourStep, TrailingSwipeMarker.View

- `static let shared` (Views/Onboarding/Tour.swift:81)
- `private(set) var steps: [TourStep]` (Views/Onboarding/Tour.swift:83)
- `private(set) var index` (Views/Onboarding/Tour.swift:84)
- `private(set) var isRunning` (Views/Onboarding/Tour.swift:85)
- `private(set) var isMoving` (Views/Onboarding/Tour.swift:87)
- `private(set) var spotlight: CGRect?` (Views/Onboarding/Tour.swift:88)
- `private(set) var pressPoint: CGPoint?` (Views/Onboarding/Tour.swift:90)
- `var current: TourStep?` (Views/Onboarding/Tour.swift:95)
- `static var forcedAtLaunch: Bool` (Views/Onboarding/Tour.swift:98)
- `func start(_ steps: [TourStep] = TourStep.all)` (Views/Onboarding/Tour.swift:106)
- `func next()` (Views/Onboarding/Tour.swift:116)
- `func back()` (Views/Onboarding/Tour.swift:121)
- `func finish()` (Views/Onboarding/Tour.swift:126)

### TourOverlay (struct)

Declared: `Views/Onboarding/Tour.swift:189`

Used by: no other file.

Uses: AppRouter, AppTab, Design, Design.Onboarding, Design.Page, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, SocialFriends.State, TipArea, TipRule, TourController, TourStep, TrailingSwipeMarker.View

- `var body: some View` (Views/Onboarding/Tour.swift:192)

### TourStep (struct)

Declared: `Views/Onboarding/Tour.swift:30`; extended: `Views/Onboarding/Tour.swift:42`

Used by: no other file.

Uses: AppRouter, AppTab, Design, Design.Onboarding, Design.Page, Design.Space, LaunchHooks, MiniBarFrame, MiniBarTip, MusicBackend, PageSwipeLanding, SocialFriends.State, TipArea, TipRule, TourController, TourOverlay, TrailingSwipeMarker.View

- `let id` (Views/Onboarding/Tour.swift:31)
- `var symbol: String` (Views/Onboarding/Tour.swift:32)
- `var title: String` (Views/Onboarding/Tour.swift:33)
- `var message: String` (Views/Onboarding/Tour.swift:34)
- `var spotlight: () -> CGRect?` (Views/Onboarding/Tour.swift:36)
- `var pressesSpotlight` (Views/Onboarding/Tour.swift:38)
- `var action: () async -> Void` (Views/Onboarding/Tour.swift:39)
- `static var all: [TourStep]` (Views/Onboarding/Tour.swift:44)

### TrackSwipeTip (struct)

Declared: `Views/Onboarding/Tips.swift:83`

Used by 2 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumSongRow.swift` 1

Uses: AppTips, ArtistMenuTip, BarMotion, BarWatch, BarWatch.Fact, BarWatch.Move, BarWatch.Move.Spring, BottomStack, BottomStack.Layer, BottomStack.Memory, CenteredIconTipStyle, Design, Design.Onboarding, Design.Space, FileDefaults, LaunchHooks, LongPressTip, LyricMeaningTip, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsStarTip, MiniBarFrame, MiniBarTip, MiniBarTipAnchor, ModSettings, NowPlayingSwipeTip, QualityTip, QueueSwipeTip, SocialFriends.State, StatsSwipeTip, TipArea, TipCard, TipParking, TipRule, TouchLog, TrailingSwipeMarker.View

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

### action (21 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:159`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:57`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:323`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:138`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:81`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:81`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:120`
- TourStep: `Views/Onboarding/Tour.swift:39`

### all (3 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:12`
- DefaultModules: `Core/Modules/DefaultModules.swift:14`
- TourStep: `Views/Onboarding/Tour.swift:44`

### back (2 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:21`
- TourController: `Views/Onboarding/Tour.swift:121`

### bar (2 types)

- MiniBarFrame: `Views/Onboarding/Tips.swift:242`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:7`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Store/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Store.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:147`

### currentVersion (2 types)

- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:4`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:370`

### enabled (8 types)

- AppleSignInFlag: `Views/Create/CreateView.swift:21`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:58`
- LaunchHooks: `Debug/LaunchHooks.swift:17`
- MiniBarTipAnchor: `Views/Onboarding/Tips.swift:388`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:106`
- SongComments: `Views/NowPlaying/SongComments.swift:70`, `Views/NowPlaying/SongComments.swift:72`
- SwipePager: `Views/Shared/SwipePager.swift:22`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:17`

### finish (9 types)

- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:211`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:126`

### frame (2 types)

- FrameVideoSource: `Views/Shared/AnimatedCover.swift:282`
- MiniBarFrame: `Views/Onboarding/Tips.swift:241`

### image (19 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:24`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Store/ImageStore.swift:58`
- ImageStore: `Backend/Store/ImageStore.swift:179`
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

### index (5 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:281`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:84`

### isMoving (2 types)

- LyricVideoRenderer.Background: `Backend/Artwork/LyricVideoRenderer.swift:16`
- TourController: `Views/Onboarding/Tour.swift:87`

### isRunning (3 types)

- ScanQueue: `Backend/Library/ScanQueue.swift:2`
- TourController: `Views/Onboarding/Tour.swift:85`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:33`

### key (23 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:34`
- AlbumEditionKey: `Core/Library/AlbumEditionKey.swift:19`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:104`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:88`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:28`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:20`
- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:398`
- ArtworkStore.ArtworkAlbumRecord: `Backend/Artwork/ArtworkStore.swift:29`
- BarWatch.Move: `Core/Shared/BarMotion.swift:41`
- DatabaseStore.MergeMember: `Backend/Library/DatabaseStore.swift:41`
- FavoritesFile: `Core/Library/FavoritesFile.swift:18`
- HistoryHash: `Backend/History/HistoryHash.swift:4`
- Lantern: `Backend/Support/Lantern.swift:81`
- LastFMClient.Session: `Backend/LastFM/LastFMClient.swift:8`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:121`
- LibraryPin: `Core/Library/LibraryPinList.swift:17`
- LoadingSong: `Core/Playback/PlaybackRules.swift:109`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:25`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:32`
- SocialSongFind: `Core/Create/SocialSongFind.swift:22`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:369`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:8`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:18`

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
- SocialMoveLabel: `Views/Social/SocialProfile.swift:732`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

### message (21 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- LibraryScanner.EmptiedFolder: `Backend/Library/LibraryScanner.swift:121`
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
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:142`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:135`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:34`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### next (6 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- LyricTurn: `Backend/Lyrics/LyricLookup.swift:19`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- ScreenSettle: `Core/Support/NamedScreen.swift:152`
- SocialRecapStep: `Views/Social/SocialRecapReveal.swift:12`
- TourController: `Views/Onboarding/Tour.swift:116`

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
- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:332`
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
- StatsSwipeTip: `Views/Onboarding/Tips.swift:98`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:84`

### screen (2 types)

- LaunchHooks: `Debug/LaunchHooks.swift:60`
- TipArea: `Views/Onboarding/Tips.swift:138`

### shouldShow (2 types)

- FirstLaunchView: `Views/Onboarding/OnboardingView.swift:378`
- OnboardingView: `Views/Onboarding/OnboardingView.swift:9`

### spotlight (2 types)

- TourController: `Views/Onboarding/Tour.swift:88`
- TourStep: `Views/Onboarding/Tour.swift:36`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:188`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Store/ImageStore.swift:249`
- Lantern: `Backend/Support/Lantern+Device.swift:59`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:308`
- StatsDay: `Views/Stats/StatsGraph.swift:11`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### steps (3 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:43`
- TourController: `Views/Onboarding/Tour.swift:83`

### symbol (3 types)

- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:92`
- HomePage.TopButton: `Core/Library/HomePage.swift:30`
- TourStep: `Views/Onboarding/Tour.swift:32`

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
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:41`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`
