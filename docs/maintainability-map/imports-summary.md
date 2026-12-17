# Backroom import map (Backroom/**/*.swift)
Files 450, lines 109758. Cells are files/lines.
Overall: 450 files, 109758 lines: FOUNDATION 140/13824 (31%/12.6%), NEAR 31/6006 (6.9%/5.5%), UI 239/78496 (53%/71.5%), MEDIA 19/6058 (4.2%/5.5%), OTHER 21/5374 (4.7%/4.9%).
### Top-level
|folder|files|lines|FOUNDATION|NEAR|UI|MEDIA|OTHER|
|-|-|-|-|-|-|-|-|
|App|3|981|1/7|0/0|2/974|0/0|0/0|
|Backend|187|32337|102/10602|30/5672|21/5155|17/5800|17/5108|
|Debug|8|1611|1/45|0/0|7/1566|0/0|0/0|
|Views|249|74321|35/3049|1/334|207/70414|2/258|4/266|
|Vitrine|3|508|1/121|0/0|2/387|0/0|0/0|
### Backend/*
|folder|files|lines|FOUNDATION|NEAR|UI|MEDIA|OTHER|
|-|-|-|-|-|-|-|-|
|Backend/Albums|5|725|3/283|0/0|0/0|2/442|0/0|
|Backend/Artwork|13|3726|8/1111|0/0|3/1480|2/1135|0/0|
|Backend/AudioFiles|4|760|2/439|0/0|0/0|2/321|0/0|
|Backend/Clean|10|1468|5/578|1/225|1/93|2/467|1/105|
|Backend/Create|5|1312|3/381|0/0|1/71|1/860|0/0|
|Backend/Downloads|4|294|3/141|0/0|1/153|0/0|0/0|
|Backend/Duplicates|3|325|2/110|0/0|0/0|1/215|0/0|
|Backend/History|15|2405|12/1686|1/37|1/89|0/0|1/593|
|Backend/Import|2|415|1/235|0/0|0/0|1/180|0/0|
|Backend/LastFM|3|461|0/0|3/461|0/0|0/0|0/0|
|Backend/Library|25|5165|15/802|6/1800|1/68|1/789|2/1706|
|Backend/Lyrics|7|1184|5/357|1/134|0/0|1/693|0/0|
|Backend/Models|3|442|3/442|0/0|0/0|0/0|0/0|
|Backend/Modules|8|1981|4/698|1/40|0/0|0/0|3/1243|
|Backend/Playback|21|3371|6/299|3/242|6/1930|4/698|2/202|
|Backend/Search|23|4182|14/1848|7/1796|2/538|0/0|0/0|
|Backend/Settings|2|263|0/0|0/0|2/263|0/0|0/0|
|Backend/State|2|470|0/0|1/38|0/0|0/0|1/432|
|Backend/Store|12|1781|6/461|5/877|1/443|0/0|0/0|
|Backend/Support|17|1432|9/627|1/22|2/27|0/0|5/756|
|Backend/Tracker|3|175|1/104|0/0|0/0|0/0|2/71|
### Views/*
|folder|files|lines|FOUNDATION|NEAR|UI|MEDIA|OTHER|
|-|-|-|-|-|-|-|-|
|Views/Album|24|7782|3/320|0/0|21/7462|0/0|0/0|
|Views/Artist|9|1876|4/371|0/0|5/1505|0/0|0/0|
|Views/Create|4|708|2/36|0/0|2/672|0/0|0/0|
|Views/History|7|1489|0/0|0/0|7/1489|0/0|0/0|
|Views/Library|13|3519|2/106|0/0|11/3413|0/0|0/0|
|Views/Lyrics|3|928|0/0|0/0|3/928|0/0|0/0|
|Views/MCUI|62|25718|5/290|1/334|55/25075|0/0|1/19|
|Views/MCUIHost|5|1065|1/110|0/0|4/955|0/0|0/0|
|Views/NowPlaying|39|14398|5/766|0/0|32/13374|2/258|0/0|
|Views/Onboarding|4|1126|1/16|0/0|3/1110|0/0|0/0|
|Views/QueueTab|3|680|0/0|0/0|3/680|0/0|0/0|
|Views/Search|5|2008|2/101|0/0|3/1907|0/0|0/0|
|Views/Settings|18|2820|0/0|0/0|18/2820|0/0|0/0|
|Views/Shared|34|4691|9/914|0/0|25/3777|0/0|0/0|
|Views/Social|9|2979|0/0|0/0|9/2979|0/0|0/0|
|Views/Stats|5|1290|1/19|0/0|4/1271|0/0|0/0|
|Views/Trackers|5|1244|0/0|0/0|2/997|0/0|3/247|
### 30 largest (name lines class; full paths in imports.tsv)
|a|b|c|
|-|-|-|
|MCUINowPlayingView.swift 5951 UI|SearchView.swift 1475 UI|SearchService.swift 829 NEAR|
|MCUIScrubber.swift 3475 UI|MCUIArtwork.swift 1404 UI|ModuleEngine.swift 810 OTHER|
|MCUIWaveform.swift 1911 UI|OnlineArtistView.swift 1202 UI|ArtistCatalogView.swift 792 UI|
|AlbumDetailView.swift 1894 UI|SharedGlassController.swift 1156 UI|LibraryScanner.swift 789 MEDIA|
|PopupTransition.swift 1653 UI|MCUINowPlayingView+MiniPlayerContent.swift 1075 UI|AnimatedArtworkService.swift 785 MEDIA|
|NowPlayingView.swift 1626 UI|OfflineDownloadManager.swift 997 OTHER|LyricVideoRenderer.swift 784 UI|
|BackdropEngine.swift 1624 UI|SocialProfile.swift 917 UI|MediaLibrary.swift 778 NEAR|
|MCUINowPlayingViewController.swift 1550 UI|CreateService.swift 860 MEDIA|LocalAlbumView.swift 763 UI|
|MCUINowPlayingViewModel.swift 1531 UI|MCUICustomArtworkBackgroundLayer.swift 846 UI|RadioView.swift 740 UI|
|PlaybackCoordinator.swift 1526 UI|NativeMorphDriver.swift 834 UI|DatabaseStore.swift 709 OTHER|
### NEAR extras (31 files; a file can use several)
|import|files|use|
|Combine|18|ObservableObject/@Published in stores and settings (LastFMSettings, ScrobbleService, SearchService, MediaLibrary, FavoritesStore, PlaylistStore, LibraryMirrors); sinks in CleanPipeline, StartPlayback|
|os|9|os_log and Logger (Search/*, ModuleSearchFanout, SavedFile); Locked.swift is the os unfair lock wrapper|
|CryptoKit, CoreGraphics|6, 1|SHA256 cache and file keys (PreloadStore, Store, AppDataRegistry, CredentialsFile, HistoryHash); Insecure.MD5 for the LastFM signature; CGFloat in AlbumOrder|
Note: OTHER (21) extras are TrackerKit 9, Observation 4, Security 2, JavaScriptCore 2, StoreKit, Network, Darwin, Crypto, _SwiftMedia_SwiftUI. 18 OTHER files also show Foundation. MEDIA (19) extras: AVFoundation 15, MediaPlayer 3, Accelerate 2, Metal, CoreML, Speech, CoreMedia, QuartzCore and others.
### Packages and project.yml
- Packages/ has 5 Package.swift: LNPopupController, LNPopupUI, LNSwiftUIUtils, LNSystemMarqueeLabel (vendored UI libs, one patched), TrackerKit (9 swift files, own README, has TrackerKitTests testTarget; the only SwiftPM target that tests on its own).
- project.yml: app target Backroom (type application, iOS 26, Swift 6.0) with sources Backroom/ + docs/legal resources; deps LNPopupUI (embedded) and TrackerKit (static). One app target only, no framework or SwiftPM target for app logic.
### BackroomTests/
- 85 entries, 83 test files with `@testable import Backroom`, 82 import XCTest; other imports UIKit 4, AVFoundation 4, Combine 2, Observation 1, CryptoKit 1. All tests run via the app module on an iOS host; none build on Linux. Also targets MenuLabUITests (ui-testing).
