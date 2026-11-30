#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/page-swipe-one-path.sh ZZSwipeGuardProbe.swift 'func probe() { let target = caught ? 1 : (armed ? 2 : 1) }'
[[ $code -ne 0 ]] || { print "page-swipe guard missed a hand-made landing rule"; exit 1 }
probe_run scripts/page-swipe-one-path.sh ZZSwipeHapticProbe.swift 'struct P { var d = PageSwipeDrag(); let h = UIImpactFeedbackGenerator(style: .soft) }'
[[ $code -ne 0 ]] || { print "page-swipe guard missed a page swipe with its own haptic"; exit 1 }
probe_run scripts/page-swipe-one-path.sh ZZSwipeSidewaysProbe.swift 'func probe(_ v: DragGesture.Value) { if v.translation.width > 60 { next() } }'
[[ $code -ne 0 ]] || { print "page-swipe guard missed a hand-made sideways swipe"; exit 1 }
probe_run scripts/page-swipe-one-path.sh ZZSwipeAreaProbe.swift 'struct P: View { @State var d = PageSwipeDrag(); var body: some View { Color.red.gesture(HorizontalPageSwipe(pageCount: 2, onChanged: { _ in }, onEnded: { _ in })) } }'
[[ $code -ne 0 ]] || { print "page-swipe guard missed a page swipe that only listens on the page itself"; exit 1 }
probe_run scripts/page-swipe-one-path.sh ../Views/Shared/SwipePager.swift "$(cat AppleMusicReplica/Views/Shared/SwipePager.swift; print 'func zz(_ drag: inout PageSwipeDrag) { _ = drag.ended(velocity: 0, index: 0, count: 2) }')"
[[ $code -ne 0 ]] || { print "page-swipe guard missed a pager animating its page by hand"; exit 1 }
probe_run scripts/page-swipe-one-path.sh Stats/RadioView.swift "$(cat AppleMusicReplica/Views/Stats/RadioView.swift; print 'struct ZZ: View { @State private var drag = PageSwipeDrag(); var body: some View { Color.red.offset(x: drag.dragX) } }')"
[[ $code -ne 0 ]] || { print "page-swipe guard let a page keep its drag in the view (every finger move rebuilds the pages)"; exit 1 }
probe_run scripts/page-swipe-one-path.sh ZZSwipePanProbe.swift 'final class P: NSObject { @objc func handle(_ pan: UIPanGestureRecognizer) { let moved = pan.translation(in: pan.view); if moved.x > 60 { next() } } }'
[[ $code -ne 0 ]] || { print "page-swipe guard missed a hand-made UIKit pan swipe"; exit 1 }
probe_run scripts/page-swipe-one-path.sh MCUIHost/MCUIMount.swift "$(cat AppleMusicReplica/Views/MCUIHost/MCUIMount.swift; print 'final class ZZOtherSwipe: NSObject { @objc func handle(_ pan: UIPanGestureRecognizer) { let moved = pan.translation(in: pan.view); if moved.x > 60 { next() } } }')"
[[ $code -ne 0 ]] || { print "page-swipe guard let a swipe outside MCUIMiniSwipe through in MCUIMount.swift"; exit 1 }
probe_run scripts/page-swipe-one-path.sh MCUIHost/MCUIMount.swift "$(cat AppleMusicReplica/Views/MCUIHost/MCUIMount.swift)"
[[ $code -eq 0 ]] || { print "page-swipe guard should let the Music app mini bar swipe (MCUIMiniSwipe) through"; exit 1 }
scripts/page-swipe-one-path.sh || exit 1
