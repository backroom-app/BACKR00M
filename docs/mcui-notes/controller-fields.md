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
| 0x40 | delegate | weak NowPlayingViewControllerDelegate? | weak nil, unknown-object weak init (0x1cded4b0c) |
| 0x48 | contextMenuInteraction | UIContextMenuInteraction? | nil, plain zero (0x1cded4b04) |
| 0x50 | $__lazy_storage_$_geometryTrackingView | GeometryTrackingView? | nil, plain zero (0x1cded4b18) |
| 0x58 | hostingViewController | weak UIViewController? | weak nil, unknown-object weak init (0x1cded4b2c) |
| 0x60 | deferredMiniPlayerChange | DeferredMiniPlayerChange<A>? | nil: zero at 0x60, tag 2 at 0x68 (0x1cded4b38, 0x1cded4b48) |
| 0x70 | dismissalCancellationAnimator | UIViewPropertyAnimator? | nil (0x1cded4b54) |
| 0x78 | videoFullscreenObserver | AnyCancellable? | nil (0x1cded4b60) |
| 0x80 | backdropView | NowPlayingViewController.BackdropView<A>? | nil (0x1cded4b6c), declared by C3 |
| 0x88 | tabBarSnapshot | UIView? | nil (0x1cded4b78) |
| 0x90 | miniPlayerSnapshotView | UIView? | nil (0x1cded4b84) |
| 0x98 | $__lazy_storage_$_tabBarBackground | UIVisualEffectView? | nil (0x1cded4b90) |
| 0xa0 | miniPlayerAccessoryControlsGeometry | (any PointContainable)? | nil, 40 bytes zero (0x1cded4ba8) |

Settled (K1, wave 14): 0x50 = geometryTrackingView, 0x58 = hostingViewController. The init stores a plain nil at 0x50 (slot
0x1e790e7c0, value 0x50, a strong field) and a weak nil at 0x58 (slot 0x1e790ea88, value 0x58, a weak field). hostingViewController is
the only weak field besides delegate (0x40), so it is the one at 0x58. The field record decode lists hostingViewController before
geometryTrackingView, which would put them the other way round; that record order disagrees with the stores and is not trusted. The
Swift declarations already list geometryTrackingView before hostingViewController and need no change. Slot values re-read from the cache.

Previous version of this file had every row 8 bytes lower than this table (0x0 for nowPlayingController). The init stores
the controller at 0x08, so the old rows were wrong.

Other classes (field records, declaration order):
- ContentViewController 0x1ce24c838: windowProperties: WindowProperties, isActive: Bool, contentView: UIView?, backdropView: UIView?
- CollapsedTabAccessoryViewController 0x1ce24c728 (: ContentViewController): miniPlayerContainer: MiniPlayerContainer, weak presentationViewModel: NowPlayingViewModel.Presentation?
- MiniPlayerContainer 0x1ce24c7b0 (: UIView): weak windowProperties: WindowProperties?, hidesBackground: Bool, stashedBackground: (any Material)?, isActive: Bool, weak tabController: UITabBarController?, subscriptions: Set<AnyCancellable>, isInstalling: Bool, resetIsInstallingTask: Task<Void, Never>?, contentView: UIView?
- AnimationController 0x1ce24c570: nowPlayingVC: NowPlayingViewController<A>, completionBlocks: [(Bool) -> Void], isPrepared: Bool
- DeferredMiniPlayerChange 0x1ce24c968: kind: Kind<A>, animated: Bool; Kind 0x1ce24c9a4: installation, uninstallation
