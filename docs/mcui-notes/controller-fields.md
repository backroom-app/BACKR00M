# NowPlayingViewController field map (Nov 18 2026)

Apple's field list (type record 0x1ce24c254, declaration order) and the layout Swift gives it.
Offsets are relative to the start of NowPlayingViewController's own fields. The code reads them from
offset slots in the 0x1e790e780..0x1e790eaa0 range; each slot's VALUE is the relative offset below.

| rel. offset | field | type |
|---|---|---|
| 0x00 | nowPlayingController | A (class-bound) |
| 0x08 | uiHostingController | UIViewController? |
| 0x10 | collapsedVC | CollapsedTabAccessoryViewController? |
| 0x18 | expandedVC | ExpandedViewController? |
| 0x20 | subscriptions | Set<AnyCancellable> |
| 0x28 | routeObserver | NowPlayingRouteObserver |
| 0x30 | $__lazy_storage_$_videoPlayerDelegate | NowPlayingVideoPlayerDelegate? (lazy var videoPlayerDelegate) |
| 0x38 | delegate | weak NowPlayingViewControllerDelegate? (@objc protocol, 8 bytes) |
| 0x40 | contextMenuInteraction | UIContextMenuInteraction? |
| 0x48 | hostingViewController | weak UIViewController? |
| 0x50 | $__lazy_storage_$_geometryTrackingView | GeometryTrackingView? (lazy var geometryTrackingView) |
| 0x58 | deferredMiniPlayerChange | DeferredMiniPlayerChange<A>? (kind: .installation/.uninstallation, animated: Bool) |
| 0x70 | dismissalCancellationAnimator | UIViewPropertyAnimator? |
| 0x78 | videoFullscreenObserver | AnyCancellable? |
| 0x80 | backdropView | NowPlayingViewController.BackdropView<A>? |
| 0x88 | tabBarSnapshot | UIView? |
| 0x90 | miniPlayerSnapshotView | UIView? |
| 0x98 | $__lazy_storage_$_tabBarBackground | UIVisualEffectView? (lazy var tabBarBackground) |
| 0xa0 | miniPlayerAccessoryControlsGeometry | (any PointContainable)? |

Derived from the field list plus Swift's in-order layout (all sizes 8 except deferredMiniPlayerChange 0x18 and the last
existential). It matches every slot value seen (0x0..0xa0 with no 0x60/0x68). Check before relying on a row: a slot
passed to swift_weakInit/weakAssign must be 0x38 or 0x48; the init's controller argument should land in 0x00.

Slot values read from the cache:
e780=0x0 e788=0x40 e790=0x38 e7a0=0xa0 e7a8=0x98 e7b0=0x70 e7b8=0x78 e7c0=0x50 e7c8=0x88 e7d0=0x28 e7d8=0x30
e880=0x18 e888=0x20 e898=0x10 e8a0=0x80 ea88=0x58 ea90=0x8 eaa0=0x90 (e798, e890, ea80, ea98 = 0x0)
e9a8..e9d8 = 0x38 0x28 0x8 0x20 0x30 0x10 0x18 (another class, likely MiniPlayerContainer)

Other classes (field records, declaration order):
- ContentViewController 0x1ce24c838: windowProperties: WindowProperties, isActive: Bool, contentView: UIView?, backdropView: UIView?
- CollapsedTabAccessoryViewController 0x1ce24c728 (: ContentViewController): miniPlayerContainer: MiniPlayerContainer, weak presentationViewModel: NowPlayingViewModel.Presentation?
- MiniPlayerContainer 0x1ce24c7b0 (: UIView): weak windowProperties: WindowProperties?, hidesBackground: Bool, stashedBackground: (any Material)?, isActive: Bool, weak tabController: UITabBarController?, subscriptions: Set<AnyCancellable>, isInstalling: Bool, resetIsInstallingTask: Task<Void, Never>?, contentView: UIView?
- AnimationController 0x1ce24c570: nowPlayingVC: NowPlayingViewController<A>, completionBlocks: [(Bool) -> Void], isPrepared: Bool
- DeferredMiniPlayerChange 0x1ce24c968: kind: Kind<A>, animated: Bool; Kind 0x1ce24c9a4: installation, uninstallation
