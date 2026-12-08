# NowPlayingViewController field map (Nov 18 2026, corrected by wave 13 C1)

Apple's field list (type record 0x1ce24c254, declaration order) and the offsets the designated init 0x1cded4854 actually
writes. Offsets are relative to the start of the object's own fields. The init writes each field through an offset slot in
0x1e790e780..0x1e790eaa0 (and 0x1e6368b90/b98); the slot's VALUE is the offset below. Slot values were read from the cache.

| rel. offset | field | type | how the init sets it |
|---|---|---|---|
| 0x08 | nowPlayingController | A (class-bound) | argument x0, stored last (0x1cded4bb4, slot e790ea90) |
| 0x10 | uiHostingController | UIViewController? | nil (0x1cded4a94) |
| 0x18 | collapsedVC | CollapsedTabAccessoryViewController? | nil (0x1cded4aa0) |
| 0x20 | expandedVC | ExpandedViewController? | nil (0x1cded4aac) |
| 0x28 | subscriptions | Set<AnyCancellable> | empty Set (0x1cded4ac0, value = the empty-Set global) |
| 0x30 | routeObserver | NowPlayingRouteObserver | new object: metadata 0x1cded7d00 + init 0x1cded5a74 (0x1cded4ae8) |
| 0x38 | $__lazy_storage_$_videoPlayerDelegate | NowPlayingVideoPlayerDelegate? | nil (0x1cded4af4); type not in project |
| 0x40 | delegate (16 bytes: weak object word + existential witness word) | weak (any NowPlayingViewControllerDelegate)? | weak nil at 0x40 (0x1cded4b0c), word at 0x48 zeroed (0x1cded4b00) |
| 0x50 | contextMenuInteraction | UIContextMenuInteraction? | nil, plain store (0x1cded4b18); set later to a new UIContextMenuInteraction (0x1cdeecfe4) |
| 0x58 | hostingViewController | weak UIViewController? | weak nil, unknown-object weak init (0x1cded4b2c) |
| 0x60 | $__lazy_storage_$_geometryTrackingView | GeometryTrackingView? | nil, plain store (0x1cded4b38). Lazy getter 0x1ce1b5df8 fills it |
| 0x68 | deferredMiniPlayerChange (2 bytes) | DeferredMiniPlayerChange<A>? | nil = byte 0x68 is 2 (strh #2, 0x1cded4b48) |
| 0x70 | dismissalCancellationAnimator | UIViewPropertyAnimator? | nil (0x1cded4b54) |
| 0x78 | videoFullscreenObserver | AnyCancellable? | nil (0x1cded4b60) |
| 0x80 | backdropView | NowPlayingViewController.BackdropView<A>? | nil (0x1cded4b6c), declared by C3 |
| 0x88 | tabBarSnapshot | UIView? | nil (0x1cded4b78) |
| 0x90 | miniPlayerSnapshotView | UIView? | nil (0x1cded4b84) |
| 0x98 | $__lazy_storage_$_tabBarBackground | UIVisualEffectView? | nil (0x1cded4b90) |
| 0xa0 | miniPlayerAccessoryControlsGeometry | (any PointContainable)? | nil, 40 bytes zero (0x1cded4ba8) |

Settled (wave 16b, T6): the field record order is correct and matches the stores. The earlier conflict came from delegate being
16 bytes (its second word at 0x48 is zeroed by the init), which shifts everything after it by 8. So: 0x50 = contextMenuInteraction,
0x58 = hostingViewController (weak), 0x60 = lazy geometryTrackingView, 0x68 = deferredMiniPlayerChange (2 bytes). Slot values:
0x1e790e7c0 = 0x50, 0x1e790ea88 = 0x58, 0x1e6368b90 = 0x60, 0x1e6368b98 = 0x68, 0x1e790ea90 = 0x08. Evidence for 0x60: the getter
0x1ce1b5df8 reads and stores [self+0x60] and builds a GeometryTrackingView; 0x1ce1b6060 adds that view to the window as an overlay.
The getter's self is NowPlayingViewController (its closure reads the nowPlayingController slot 0x1e790ea90 = 0x08). The getter's
closure captures come from the class metadata (isa of self, +0x50 and +0x58), not from fields. Other uses of cell 0x1e6368b90 (0x60)
read or release a single object pointer (removeFromSuperview, retain), never a 2-byte value, so the 0x60 slot is the view.

Previous version of this file had every row 8 bytes lower than this table (0x0 for nowPlayingController). The init stores
the controller at 0x08, so the old rows were wrong.

Other classes (field records, declaration order):
- ContentViewController 0x1ce24c838: windowProperties: WindowProperties, isActive: Bool, contentView: UIView?, backdropView: UIView?
- CollapsedTabAccessoryViewController 0x1ce24c728 (: ContentViewController): miniPlayerContainer: MiniPlayerContainer, weak presentationViewModel: NowPlayingViewModel.Presentation?
- MiniPlayerContainer 0x1ce24c7b0 (: UIView): weak windowProperties: WindowProperties?, hidesBackground: Bool, stashedBackground: (any Material)?, isActive: Bool, weak tabController: UITabBarController?, subscriptions: Set<AnyCancellable>, isInstalling: Bool, resetIsInstallingTask: Task<Void, Never>?, contentView: UIView?
- AnimationController 0x1ce24c570: nowPlayingVC: NowPlayingViewController<A>, completionBlocks: [(Bool) -> Void], isPrepared: Bool
- DeferredMiniPlayerChange 0x1ce24c968: kind: Kind<A>, animated: Bool; Kind 0x1ce24c9a4: installation, uninstallation
