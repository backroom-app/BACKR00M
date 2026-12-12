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
  grep -q 'PageSlideDriver\|BarFollow' $tips && { print "FAIL the dots and button still re-measure the music bar every frame instead of one system-eased move"; fail=1 }
  local update=$(block $tips '    private func update(')
  if ! print -r -- "$update" | grep -q 'withAnimation(BottomStack.follow(motion, placed: lane)' || [[ $(print -r -- "$update" | grep -cE '(frame|lane) = ') -gt 1 ]]; then
    print "FAIL the music bar's new place reaches the dots and the row in more than one way, some of them without animation (a snap): set it once, inside withAnimation(BottomStack.follow(motion, placed: lane) ...)"
    fail=1
  fi
  grep -qE 'Timer\(|DispatchQueue\.main\.async' $tips && { print "FAIL the music bar's place is polled or read again on a later turn: read it when the bar or tab bar moves (layer observation) and follow with the bar's own move (BarMotion)"; fail=1 }
  grep -qF 'BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, tabBar: tabBar,' $tips || { print "FAIL MiniBarFrame watches the bar's capsule glass (BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, ...)): the row is placed from it, so it moving inside a still bar must move the row (review c, guards-3)"; fail=1 }
  grep -qF 'watches = layers.flatMap { layer in BarWatch.Fact.allCases.map { observe(layer, $0) } }' $tips || { print "FAIL MiniBarFrame observes every BarWatch.Fact on every watched layer"; fail=1 }
  local pair
  for pair in position:position bounds:bounds transform:transform opacity:opacity hidden:isHidden; do
    grep -qF "case .${pair%%:*}: return layer.observe(\.${pair#*:}) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }" $tips || { print "FAIL BarWatch.Fact.${pair%%:*} is observed through the layer's ${pair#*:} and reports the layer's motion (review c, guards-3)"; fail=1 }
  done
  grep -qF 'withAnimation(BottomStack.follow(motion, placed: lane).map { Self.animation($0) }) {' $tips || { print "FAIL the row moves with the bar's own motion, turned into an animation by MiniBarFrame.animation (review c, tests-4)"; fail=1 }
  grep -qF '.interpolatingSpring(mass: mass, stiffness: stiffness, damping: damping, initialVelocity: velocity)' $tips && grep -qF 'case let .curve(x1, y1, x2, y2, seconds): .timingCurve(x1, y1, x2, y2, duration: seconds)' $tips || { print "FAIL MiniBarFrame.animation copies the bar's spring and curve with every value"; fail=1 }
  python3 $here/swipe-no-chase/writes.py $tips || fail=1
  [[ $(grep -c 'update(' $tips) == 3 ]] || { print "FAIL MiniBarFrame places the row in exactly two places: update(.system) once when it starts watching, and update(BarMotion.following(...)) when the bar moves (review M1)"; fail=1 }
  pinned $tips 'start()' '    private func start() {' '    private func start() {
        watch()
        update(.system)
    }' || fail=1
  pinned $tips 'watch()' '    private func watch() {' '    private func watch() {
        let layers = BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, tabBar: tabBar,
                                    parent: { $0.superview }, children: { $0.subviews }).map(\.layer)
        let ids = layers.map(ObjectIdentifier.init)
        guard ids != watched else { return }
        watched = ids
        watches = layers.flatMap { layer in BarWatch.Fact.allCases.map { observe(layer, $0) } }
    }' || fail=1
  pinned $tips 'observe(_:_:)' '    private func observe(' '    private func observe(_ layer: CALayer, _ fact: BarWatch.Fact) -> NSKeyValueObservation {
        switch fact {
        case .position: return layer.observe(\.position) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }
        case .bounds: return layer.observe(\.bounds) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }
        case .transform: return layer.observe(\.transform) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }
        case .opacity: return layer.observe(\.opacity) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }
        case .hidden: return layer.observe(\.isHidden) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }
        }
    }' || fail=1
  pinned $tips 'update(_:)' '    private func update(' '    private func update(_ motion: BarMotion) {
        let target = shownBar
        guard target != frame || tabMoved else { return }
        withAnimation(BottomStack.follow(motion, placed: lane).map { Self.animation($0) }) {
            frame = target
            refreshStack()
        }
    }' || fail=1
  pinned $tips 'animation(_:)' '    private static func animation(' '    private static func animation(_ motion: BarMotion) -> Animation {
        switch motion {
        case .system: .smooth
        case let .spring(mass, stiffness, damping, velocity):
            .interpolatingSpring(mass: mass, stiffness: stiffness, damping: damping, initialVelocity: velocity)
        case let .curve(x1, y1, x2, y2, seconds): .timingCurve(x1, y1, x2, y2, duration: seconds)
        }
    }' || fail=1
  pinned $tips 'moved' '    nonisolated private func moved(' '    nonisolated private func moved(_ found: BarMotion?) {
        MainActor.assumeIsolated {
            watch()
            update(BarMotion.following(found, inheritedSeconds: UIView.inheritedAnimationDuration))
        }
    }' || fail=1
  pinned $tips 'motion(of:)' '    nonisolated private static func motion(of layer: CALayer)' '    nonisolated private static func motion(of layer: CALayer) -> BarMotion? {
        BarWatch.motion(among: (layer.animationKeys() ?? []).compactMap { key in layer.animation(forKey: key).map { move(key, $0) } })
    }' || fail=1
  pinned $tips 'move(_:_:)' '    nonisolated private static func move(_ key: String' '    nonisolated private static func move(_ key: String, _ animation: CAAnimation) -> BarWatch.Move {
        let spring = (animation as? CASpringAnimation).map {
            BarWatch.Move.Spring(mass: Double($0.mass), stiffness: Double($0.stiffness),
                                 damping: Double($0.damping), velocity: Double($0.initialVelocity))
        }
        return BarWatch.move(key: key, spring: spring, points: animation.timingFunction.map(points) ?? [], seconds: animation.duration)
    }' || fail=1
  pinned $tips 'points(_:)' '    nonisolated private static func points(' '    nonisolated private static func points(_ timing: CAMediaTimingFunction) -> [[Double]] {
        (0..<4).map { index in
            var point: [Float] = [0, 0]
            timing.getControlPoint(at: index, values: &point)
            return point.map { Double($0) }
        }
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

plant v6-system 'update(BarMotion.following(found, inheritedSeconds: UIView.inheritedAnimationDuration))' 'update(.system)' "the row moves with the system curve on every bar move, not the bar's own"
plant v6-nothing-found 'update(BarMotion.following(found, inheritedSeconds: UIView.inheritedAnimationDuration))' 'update(BarMotion.following(nil, inheritedSeconds: 0))' "the bar's motion is read and then dropped (the old bug)"
plant v6-extra 'watch()
        update(.system)' 'watch()
        update(.system)
        update(.system)' "a text-shape plant: a second update(.system) right after the first returns at the guard and changes nothing a person sees; it is held because the row is placed in exactly two places"
plant v6-watch-update '        watched = ids
' '        watched = ids
        update(.system)
' "the row is placed again with the system curve whenever the watched views change"
plant frame-elsewhere '        watched = ids
' '        watched = ids
        frame = shownBar
' "the row's place is set outside the bar's motion, so it snaps"
plant lane-elsewhere '        watched = ids
' '        watched = ids
        refreshStack()
' "the row's lane is set outside the bar's motion, so it snaps"
plant v1 'getControlPoint(at: index,' 'getControlPoint(at: 0,' "every control point is read as the fixed first point"
plant v1-three '(0..<4).map { index in' '(1..<4).map { index in' "three control points are read, so no curve is copied"
plant v1-unread '            timing.getControlPoint(at: index, values: &point)
' '' "the control points are never read"
plant v4 'return point.map { Double($0) }' 'return point.reversed().map { Double($0) }' "each control point's x and y are swapped"
plant v2 'seconds: animation.duration)' 'seconds: 0)' "the bar's move is read with no length, so the row snaps"
plant v3 'velocity: Double($0.initialVelocity))' 'velocity: 0)' "the spring's speed at the start is dropped"
plant v3-mass 'mass: Double($0.mass), stiffness: Double($0.stiffness),' 'mass: Double($0.stiffness), stiffness: Double($0.mass),' "the spring's mass and stiffness are swapped"
plant v7 'return BarWatch.move(key: key, spring: spring,' 'return BarWatch.move(key: key, spring: nil,' "a spring is never read as a spring"
plant v7-cast '(animation as? CASpringAnimation).map {' '(nil as CASpringAnimation?).map {' "a spring is never read as a spring"
plant no-curve 'points: animation.timingFunction.map(points) ?? []' 'points: []' "the bar's curve is never read"
plant newest-first 'compactMap { key in layer.animation(forKey: key).map { move(key, $0) } }' 'compactMap { key in layer.animation(forKey: key).map { move(key, $0) } }.reversed()' "the oldest animation on the layer is handed over as the newest"

plant w-self-frame '        watched = ids
' '        watched = ids
        self.frame = shownBar
' "the row's place is set through self outside the bar's motion, so it snaps"
plant w-self-lane '        watched = ids
' '        watched = ids
        self.lane = nil
' "the row's lane is cleared outside the bar's motion, so it snaps"
plant w-refresh-space '        watched = ids
' '        watched = ids
        refreshStack() 
' "the lane is set outside the bar's motion, spelled with a trailing space"
plant w-refresh-if '        watched = ids
' '        watched = ids
        if bar != nil { refreshStack() }
' "the lane is set outside the bar's motion, inside an if"
plant w-moved '        watched = ids
' '        watched = ids
        moved(nil)
' "the row is placed again with no motion read whenever the watched views change"
plant x-extension '#endif
}

struct MiniBarTipAnchor: View {' '#endif
}

extension MiniBarFrame {
    func snap() { frame = .null }
}

struct MiniBarTipAnchor: View {' "an extension in the same file writes the row's place with no animation"
plant u-snap 'Self.animation($0) }) {
            frame = target
            refreshStack()
        }' 'Self.animation($0) }) {
        }
        frame = target
        refreshStack()' "the animation is given nothing to animate and the place is set after it: the snap itself"
plant u-refresh-after '            frame = target
            refreshStack()
        }' '            frame = target
        }
        refreshStack()' "the lane is set after the animation, so the dots and the row jump"
plant u-transaction '            frame = target
            refreshStack()
' '            withTransaction(Transaction(animation: nil)) {
                frame = target
                refreshStack()
            }
' "the place is set inside a transaction that turns the animation off"
plant u-system '        let target = shownBar
        guard' '        let motion = BarMotion.system
        let target = shownBar
        guard' "the bar's motion is replaced by the system curve before it is used"
plant u-tab 'guard target != frame || tabMoved else' 'guard target != frame else' "a tab bar move with the music bar still no longer moves the row"
plant o-position '        switch fact {
' '        if fact == .position { return layer.observe(\.position) { [weak self] _, _ in self?.moved(nil) } }
        switch fact {
' "the most common move (position) reports no motion again (the old bug)"
plant a-system 'switch motion {
        case .system: .smooth' 'switch BarMotion.system {
        case .system: .smooth' "every motion is turned into the system curve"
plant a-swapped 'case let .spring(mass, stiffness, damping, velocity):' 'case let .spring(stiffness, mass, damping, velocity):' "the spring's mass and stiffness are swapped when they become an animation"
plant a-linear 'case .system: .smooth' 'case .system: .linear' "the system move becomes a straight line"
plant a-velocity '        case let .spring(mass, stiffness, damping, velocity):
' '        case .spring(_, _, _, let velocity) where velocity <= 100: .smooth
        case let .spring(mass, stiffness, damping, velocity):
' "the spring is followed only when it starts fast"
plant a-curve-extra '        case let .curve(x1, y1, x2, y2, seconds): .timingCurve(' '        case let .curve(x1, y1, x2, y2, _) where x1 >= 0: .timingCurve(x1, y1, x2, y2, duration: 0.25)
        case let .curve(x1, y1, x2, y2, seconds): .timingCurve(' "the curve's length is replaced by a fixed 0.25 s"
plant x-second-update '    private func update(_ motion: BarMotion) {' '    private func update(_ motion: BarMotion, _ unused: Void = ()) {
        frame = shownBar
    }

    private func update(_ motion: BarMotion) {' "a second update with the same start, so the pinned one is not the one that runs"

[[ $bad == 0 ]] && print "ok   the dots, the button and the music bar never feed each other back; the bar's own motion is read as pinned, and $(grep -c '^plant [a-z]' ${0:A}) planted bugs are caught"
exit $bad
