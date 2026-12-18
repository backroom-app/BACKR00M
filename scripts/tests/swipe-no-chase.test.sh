#!/bin/zsh
cd "${0:A:h}/../.."
bad=0
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
for f in Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Onboarding/Tips.swift; do
  [[ -f $f ]] || { print "FAIL $f is gone; point this test at the file that holds that code now"; bad=1 }
done
grep -q 'dotsMaxX\|setDots(' Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Stats/StatsPageDots.swift && { print "FAIL the Import audio button still waits for the dots to measure themselves (they chase each other mid-swipe)"; bad=1 }
grep -qE 'FloatingButtonFrame|FloatingLift' Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Shared/UniversalButton.swift && { print "FAIL the dots still read another bottom-row button's frame, so the two can chase each other"; bad=1 }

block() {
  awk -v start="$2" 'index($0, start) == 1 { on = 1 } on { print } on && /^    }$/ { exit }' $1
}

pinned() {
  local tips=$1 name=$2 start=$3 expected=$4
  [[ $(awk -v start="$start" 'index($0, start) == 1 { n++ } END { print n + 0 }' $tips) == 1 ]] || { print -r -- "FAIL MiniBarFrame.$name is declared more than once or not at all, so the pinned copy may not be the one that runs (review N1)"; return 1 }
  [[ "$(block $tips $start)" == "$expected" ]] || { print -r -- "FAIL MiniBarFrame.$name changed: it reads the bar's own motion, line by line as pinned here, and hands the raw facts to BarWatch (review M1). Move any new decision into BarWatch in Core, where BarWatchTests checks it"; return 1 }
}

tips_checks() {
  local tips=$1 fail=0
  grep -q 'PageSlideDriver\|BarFollow' $tips && { print "FAIL the dots and button still re-measure the music bar through an old driver instead of MiniBarFrame's frame reader"; fail=1 }
  grep -qE 'Timer\(|DispatchQueue\.main\.async|withAnimation' $tips && { print "FAIL the music bar's place is polled, read again on a later turn or eased by SwiftUI: read it when the bar or tab bar moves (layer observation), then every frame from the layers' on-screen state while they animate, and publish it as read (owner, Dec 16: the dots overlap the music bar)"; fail=1 }
  grep -qF 'BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, tabBar: tabBar,' $tips || { print "FAIL MiniBarFrame watches the bar's capsule glass (BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, ...)): the accessories are placed from it, so it moving inside a still bar must move them (review c, guards-3)"; fail=1 }
  grep -qF 'watches = layers.flatMap { layer in BarWatch.Fact.allCases.map { observe(layer, $0) } }' $tips || { print "FAIL MiniBarFrame observes every BarWatch.Fact on every watched layer"; fail=1 }
  local pair
  for pair in position:position bounds:bounds transform:transform opacity:opacity hidden:isHidden; do
    grep -qF "case .${pair%%:*}: return layer.observe(\.${pair#*:}) { [weak self] _, _ in self?.layerChanged() }" $tips || { print "FAIL BarWatch.Fact.${pair%%:*} is observed through the layer's ${pair#*:} and starts the frame reader (review c, guards-3)"; fail=1 }
  done
  python3 $here/swipe-no-chase/writes.py $tips || fail=1
  pinned $tips 'start()' '    private func start() {' '    private func start() {
        watch()
        moved()
    }' || fail=1
  pinned $tips 'watch()' '    private func watch() {' '    private func watch() {
        let layers = BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, tabBar: tabBar,
                                    parent: { $0.superview }, children: { $0.subviews }).map(\.layer)
        let ids = layers.map(ObjectIdentifier.init)
        guard ids != watched else { return }
        watched = ids
        watchedLayers = layers
        watches = layers.flatMap { layer in BarWatch.Fact.allCases.map { observe(layer, $0) } }
    }' || fail=1
  pinned $tips 'observe(_:_:)' '    private func observe(' '    private func observe(_ layer: CALayer, _ fact: BarWatch.Fact) -> NSKeyValueObservation {
        switch fact {
        case .position: return layer.observe(\.position) { [weak self] _, _ in self?.layerChanged() }
        case .bounds: return layer.observe(\.bounds) { [weak self] _, _ in self?.layerChanged() }
        case .transform: return layer.observe(\.transform) { [weak self] _, _ in self?.layerChanged() }
        case .opacity: return layer.observe(\.opacity) { [weak self] _, _ in self?.layerChanged() }
        case .hidden: return layer.observe(\.isHidden) { [weak self] _, _ in self?.layerChanged() }
        }
    }' || fail=1
  pinned $tips 'layerChanged()' '    nonisolated private func layerChanged() {' '    nonisolated private func layerChanged() {
        MainActor.assumeIsolated {
            guard !changePending else { return }
            changePending = true
            Task { @MainActor in
                changePending = false
                watch()
                moved()
            }
        }
    }' || fail=1
  pinned $tips 'moved()' '    private func moved() {' '    private func moved() {
        track = BarTrack()
        read()
        guard link == nil else { return }
        let link = CADisplayLink(target: FrameTick(self), selector: #selector(FrameTick.tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }' || fail=1
  pinned $tips 'tick()' '    fileprivate func tick() {' '    fileprivate func tick() {
        let changed = read()
        let running = watchedLayers.flatMap { $0.animationKeys() ?? [] }
        guard !track.keepsTicking(animating: running, changed: changed) else { return }
        link?.invalidate()
        link = nil
        let window = bar?.window ?? tabBar?.window
        memory.see(window.flatMap { BottomStack.rest(bar: frame, tabBar: tabFrame, screen: $0.bounds) })
        #if DEBUG
        if let tabBar { Self.logTabParts(tabBar) }
        TouchLog.log("bottom stack settled bar=\(frame) tab=\(tabFrame) lane=\(lane.map { "\($0.minX)...\($0.maxX) bottom \($0.maxY)" } ?? "nil")")
        #endif
    }' || fail=1
  pinned $tips 'read()' '    private func read() -> Bool {' '    private func read() -> Bool {
        let target = shownBar
        guard target != frame || tabMoved else { return false }
        frame = target
        refreshStack()
        return true
    }' || fail=1
  pinned $tips 'onScreen(_:)' '    private static func onScreen(' '    private static func onScreen(_ view: UIView) -> CGRect {
        guard let window = view.window else { return .null }
        guard let layer = view.layer.presentation(), let screen = window.layer.presentation() else {
            return view.convert(view.bounds, to: nil)
        }
        return layer.convert(layer.bounds, to: screen)
    }' || fail=1
  return $fail
}

here=${0:A:h}
app=Backroom
tips=$app/Views/Onboarding/Tips.swift
tips_checks $tips || bad=1

plant() {
  local name=$1 original=$2 replacement=$3 why=$4
  local text="$(<$tips)"
  [[ $text == *"$original"* ]] || { print -r -- "FAIL plant $name: '$original' is no longer in $tips; plant the same bug in the code as it is now"; bad=1; return }
  print -r -- "${text/"$original"/$replacement}" > $tmpdir/$name.swift
  tips_checks $tmpdir/$name.swift >/dev/null && { print -r -- "FAIL plant $name is not caught: $why"; bad=1 }
}

plant tick-once 'guard !track.keepsTicking(animating: running, changed: changed) else { return }' 'guard false else { return }' "the frame reader stops on its first frame, before the bar's move has run (the Dec 12 bug: read once when the bar moves)"
plant no-link '        let link = CADisplayLink(target: FrameTick(self), selector: #selector(FrameTick.tick))
        link.add(to: .main, forMode: .common)
        self.link = link
' '' "the bar is read only when a layer changes, so its move is missed (owner, Dec 16)"
plant model-frame 'guard let layer = view.layer.presentation(), let screen = window.layer.presentation() else {' 'guard let layer = Optional(view.layer), let screen = Optional(window.layer) else {' "the layer's end place is read instead of where it is on screen, so the accessories jump ahead of the bar"
plant ease 'frame = target
        refreshStack()' 'withAnimation(.smooth) {
            frame = target
            refreshStack()
        }' "the place read on screen is eased again by SwiftUI, so the accessories trail the bar"
plant poll '        guard link == nil else { return }
' '        guard link == nil else { return }
        _ = Timer(timeInterval: 0.25, repeats: true) { _ in }
' "the bar is polled"
plant later '        read()
        guard link == nil' '        read()
        DispatchQueue.main.async { self.read() }
        guard link == nil' "the bar is read again on a later turn"
plant watch-no-moved '                watch()
                moved()' '                watch()' "a layer change no longer starts the frame reader"
plant change-in-pass '            guard !changePending else { return }
            changePending = true
            Task { @MainActor in
                changePending = false
                watch()
                moved()
            }' '            watch()
            moved()' "a layer change publishes inside the pass that changed the layer, so SwiftUI waits on its own update lock and the app freezes (owner's phone, Dec 18 07:16)"
plant start-no-moved '    private func start() {
        watch()
        moved()' '    private func start() {
        watch()' "a new music bar is never read until it moves"
plant reset-track '        track = BarTrack()
' '' "a second move while the reader runs inherits the first move's still count"
plant frame-elsewhere '        watched = ids
' '        watched = ids
        frame = shownBar
' "the bar's place is set outside the reader, a second way"
plant lane-elsewhere '        watched = ids
' '        watched = ids
        refreshStack()
' "the lane is set outside the reader, a second way"
plant w-self-lane '        watched = ids
' '        watched = ids
        self.lane = nil
' "the lane is cleared outside the reader"
plant x-extension '#endif
}

@MainActor
private final class FrameTick' '#endif
}

extension MiniBarFrame {
    func snap() { frame = .null }
}

@MainActor
private final class FrameTick' "an extension in the same file writes the bar's place a second way"
plant o-position '        switch fact {
' '        if fact == .position { return layer.observe(\.position) { _, _ in } }
        switch fact {
' "the most common move (position) no longer starts the frame reader"
plant keys-none 'let running = watchedLayers.flatMap { $0.animationKeys() ?? [] }' 'let running: [String] = []' "the running animations are never read, so a spring that holds still at its turn stops the reader"

[[ $bad == 0 ]] && print "ok   the dots, the button and the music bar never feed each other back; the bar is read on screen every frame while it moves, as pinned, and $(grep -c '^plant [a-z]' ${0:A}) planted bugs are caught"
exit $bad
