#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
stand=scripts/tests/touchless-probes
app=$PWD/Backroom
touchless=$app/Views/Shared/TouchlessView.swift

guard() {
  python3 - "$@" <<'PY'
import os, re, sys

TAKES_TOUCHES = {
    "AirPlayRoutePicker": ("Views/NowPlaying/AirPlayRoutePicker.swift", "the system AirPlay button"),
    "DotMenuButton": ("Views/NowPlaying/PlaybackMenuContent.swift", "a menu button"),
    "TapMenuButton": ("Views/NowPlaying/PlaybackMenuContent.swift", "a menu button"),
    "NativeDotsMenu": ("Views/Shared/NativeDotsMenu.swift", "a menu button"),
    "SkipSwipeAnchor": ("Views/NowPlaying/LNPopupSkipInstaller.swift", "holds the Now Playing skip swipe"),
    "TrackTitleLabel": ("Views/Album/AlbumSongRow.swift", "a UILabel, which takes no touches itself"),
    "AppleBackdropView": ("Views/NowPlaying/AppleBackdropView.swift", "the Metal backdrop drawn behind Now Playing"),
    "ExportifyWebView": ("Views/Settings/ExportifyImportView.swift", "the Exportify page the user drives"),
    "LoopingVideoView": ("Views/Shared/AnimatedCover.swift", "a moving cover's player"),
}

HOLDS_CONTROLLER = {
    "MiniPlayerSlot": ("Views/NowPlaying/NativeNowPlaying.swift", "holds the Now Playing mini player, which takes touches"),
}

BASES = {
    "TouchlessRepresentable": "UIViewRepresentable",
    "TouchlessControllerRepresentable": "UIViewControllerRepresentable",
}
BASE_FILE = "Views/Shared/TouchlessView.swift"
EXEMPT = ("Views/MCUI/", "Views/Settings/Chroma/")

root = sys.argv[1]
if not os.path.isdir(root):
    print(f"{root}: no such folder, so no probe was read")
    sys.exit(1)
files = []
for d, _, names in os.walk(root):
    for n in names:
        path = os.path.join(d, n)
        rel = os.path.relpath(path, root)
        if n.endswith(".swift") and not rel.startswith(EXEMPT):
            files.append((path, rel))
if not files:
    print(f"{root}: no Swift files, so no probe was read")
    sys.exit(1)

DECL = re.compile(r"\b(struct|class|enum|actor|extension|protocol)\s+([\w.]+)\s*(?:<[^>{]*>)?\s*:\s*([^{]*)\{")
WORD = re.compile(r"\b(UIViewRepresentable|UIViewControllerRepresentable)\b")
HAND = re.compile(r"isUserInteractionEnabled\s*=\s*false")
LISTED = {**{n: ("view", f, why) for n, (f, why) in TAKES_TOUCHES.items()},
          **{n: ("controller", f, why) for n, (f, why) in HOLDS_CONTROLLER.items()}}

def body(t, start):
    depth = 0
    for i in range(start, len(t)):
        if t[i] == "{":
            depth += 1
        elif t[i] == "}":
            depth -= 1
            if depth == 0:
                return i
    return len(t)

def known(rel, m, words):
    kind, name, kinds = m.group(1), m.group(2), m.group(3)
    found = WORD.findall(kinds)
    if len(found) != 1 or words != found:
        return False
    if kind == "protocol":
        return rel == BASE_FILE and BASES.get(name) == found[0]
    if kind != "struct" or name not in LISTED:
        return False
    what, place, _ = LISTED[name]
    plain = "UIViewRepresentable" if what == "view" else "UIViewControllerRepresentable"
    return rel == place and found[0] == plain and re.fullmatch(r"\s*(SwiftUI\s*\.\s*)?" + plain + r"\s*", kinds) is not None

bad = []
declared = {}
for f, rel in files:
    t = open(f).read()
    allowed = set()
    for m in DECL.finditer(t):
        line = t.count("\n", 0, m.start()) + 1
        name = m.group(2).split(".")[-1]
        if m.group(1) == "struct" and name in LISTED:
            declared.setdefault(name, []).append(f"{f}:{line}")
        words = WORD.findall(m.group(3))
        if words and known(rel, m, words):
            allowed.add(m.start(3) + m.group(3).find(words[0]))
        if words or re.search(r"\bTouchless(Controller)?Representable\b", m.group(3)):
            text = t[m.start():body(t, m.end() - 1)]
            if HAND.search(text):
                bad.append(f"{f}:{line}: {name} turns touches off by hand; build its view on TouchlessView")
    for w in WORD.finditer(t):
        if w.start() in allowed:
            continue
        line = t.count("\n", 0, w.start()) + 1
        bad.append(f"{f}:{line}: names {w.group(1)} outside a listed declaration (an alias, a composition, an extension or a type not listed), so its view or its controller's view can take touches; make it a TouchlessRepresentable or TouchlessControllerRepresentable (the compiler then needs a TouchlessView or a TouchlessController), or list why it takes touches with its file (review c, rootcause-4, M9)")
for name, places in declared.items():
    if len(places) > 1:
        bad.append(f"{', '.join(places)}: {name} is declared more than once; a listed name stands for one view in one file")
for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PY
}

mkdir -p $tmpdir/bad/Views/Shared $tmpdir/bad/Views/NowPlaying $tmpdir/bad/Views/MCUIOther $tmpdir/bad/Views/Other/Chroma
cat > $tmpdir/bad/Views/Shared/Bad.swift <<'SWIFT'
import SwiftUI

struct FinderProbe: UIViewRepresentable {
    func makeUIView(context: UIViewRepresentableContext<Self>) -> ProbeView { ProbeView() }
    func updateUIView(_ uiView: ProbeView, context: Context) {}
    final class ProbeView: TouchlessView {}
}

struct LaterProbe {}

extension LaterProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { UIView() }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct SpelledProbe: SwiftUI.UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { UIView() }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct HandProbe: TouchlessRepresentable {
    func makeUIView(context: Context) -> TouchlessView {
        let view = TouchlessView()
        view.isUserInteractionEnabled = false
        return view
    }
    func updateUIView(_ uiView: TouchlessView, context: Context) {}
}

protocol QuietRepresentable: UIViewRepresentable {}

struct HostProbe: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}

struct LaterHost {}

extension LaterHost: SwiftUI.UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}

struct AlbumZoomProbe: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ProbeController { ProbeController() }
    func updateUIViewController(_ probe: ProbeController, context: Context) {}
    final class ProbeController: UIViewController {
        override func loadView() {
            view = TouchlessView()
        }
    }
}

typealias Representable = UIViewRepresentable
typealias Host = UIViewControllerRepresentable
typealias Both = View & UIViewControllerRepresentable

enum Kinds {
    typealias Nested = SwiftUI.UIViewControllerRepresentable
}

struct AliasHost: Host {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}

struct MiniPlayerSlot: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}

struct TwoKinds: UIViewRepresentable, Equatable {
    func makeUIView(context: Context) -> UIView { UIView() }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
SWIFT
cat > $tmpdir/bad/Views/NowPlaying/AirPlayRoutePicker.swift <<'SWIFT'
import SwiftUI

struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { UIView() }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

extension AirPlayRoutePicker {
    typealias Again = UIViewRepresentable
}
SWIFT
cat > $tmpdir/bad/Views/NowPlaying/NativeNowPlaying.swift <<'SWIFT'
import SwiftUI

struct MiniPlayerSlot: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}

enum Elsewhere {
    struct MiniPlayerSlot: UIViewControllerRepresentable {
        func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
        func updateUIViewController(_ controller: UIViewController, context: Context) {}
    }
}
SWIFT
cat > $tmpdir/bad/Views/MCUIOther/Slipped.swift <<'SWIFT'
struct SlippedProbe: UIViewRepresentable {}
SWIFT
cat > $tmpdir/bad/Views/Other/Chroma/Slipped.swift <<'SWIFT'
struct ChromaNamedProbe: UIViewRepresentable {}
SWIFT

mkdir -p $tmpdir/good/Views/Shared $tmpdir/good/Views/NowPlaying $tmpdir/good/Views/Album $tmpdir/good/Views/MCUI $tmpdir/good/Views/Settings/Chroma
cat > $tmpdir/good/Views/Shared/TouchlessView.swift <<'SWIFT'
protocol TouchlessRepresentable: UIViewRepresentable where UIViewType: TouchlessView {}
protocol TouchlessControllerRepresentable: UIViewControllerRepresentable where UIViewControllerType: TouchlessController {}
SWIFT
cat > $tmpdir/good/Views/Shared/Probes.swift <<'SWIFT'
import SwiftUI

struct FinderProbe: TouchlessRepresentable {
    func makeUIView(context: Context) -> ProbeView { ProbeView() }
    func updateUIView(_ uiView: ProbeView, context: Context) {}
    final class ProbeView: TouchlessView {}
}

struct ZoomSource<Content: View>: TouchlessRepresentable {
    func makeUIView(context: Context) -> TouchlessView { TouchlessView() }
    func updateUIView(_ uiView: TouchlessView, context: Context) {}
}
SWIFT
cat > $tmpdir/good/Views/NowPlaying/AirPlayRoutePicker.swift <<'SWIFT'
import SwiftUI

struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: UIViewRepresentableContext<Self>) -> UIView { UIView() }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
SWIFT
cat > $tmpdir/good/Views/NowPlaying/NativeNowPlaying.swift <<'SWIFT'
import SwiftUI

struct MiniPlayerSlot: SwiftUI.UIViewControllerRepresentable {
    func makeUIViewController(context: UIViewControllerRepresentableContext<Self>) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}
SWIFT
cat > $tmpdir/good/Views/Album/AlbumZoomPush.swift <<'SWIFT'
import SwiftUI

private struct AlbumZoomProbe: TouchlessControllerRepresentable {
    func makeUIViewController(context: Context) -> TouchlessController { TouchlessController() }
    func updateUIViewController(_ probe: TouchlessController, context: Context) {}
}
SWIFT
cat > $tmpdir/good/Views/MCUI/Port.swift <<'SWIFT'
struct PortHost: UIViewControllerRepresentable {}
SWIFT
cat > $tmpdir/good/Views/Settings/Chroma/Port.swift <<'SWIFT'
struct ChromaView: UIViewRepresentable {}
SWIFT

out=$(guard $tmpdir/bad)
for want in 'Bad.swift:3: names UIViewRepresentable' 'Bad.swift:11: names UIViewRepresentable' 'Bad.swift:16: names UIViewRepresentable' \
    'HandProbe turns touches off by hand' 'Bad.swift:30: names UIViewRepresentable' 'Bad.swift:54: names UIViewRepresentable' \
    'Bad.swift:72: names UIViewRepresentable'; do
  [[ $out == *$want* ]] || { print -r -- "FAIL the check misses: $want"; fail=1 }
done
for want in 'Bad.swift:32: names UIViewControllerRepresentable' 'Bad.swift:39: names UIViewControllerRepresentable' \
    'Bad.swift:44: names UIViewControllerRepresentable' 'Bad.swift:55: names UIViewControllerRepresentable' \
    'Bad.swift:56: names UIViewControllerRepresentable' 'Bad.swift:59: names UIViewControllerRepresentable' \
    'Bad.swift:67: names UIViewControllerRepresentable' 'AirPlayRoutePicker.swift:9: names UIViewRepresentable' \
    'Slipped.swift:1: names UIViewRepresentable' 'MiniPlayerSlot is declared more than once'; do
  [[ $out == *$want* ]] || { print -r -- "FAIL the check misses: $want"; fail=1 }
done
[[ $(print -r -- "$out" | grep -c 'Slipped.swift:1: names') == 2 ]] || { print -r -- "FAIL the check skips a folder named like MCUI or Chroma that is not the port"; fail=1 }
out=$(guard $tmpdir/good) || { print -r -- "FAIL the check flags probes that are TouchlessRepresentable or TouchlessControllerRepresentable, a listed view in its file, or the ports:"; print -r -- "$out"; fail=1 }
out=$(guard $tmpdir/none 2>&1) && { print -r -- "FAIL the check passes a folder that is not there"; fail=1 }
mkdir -p $tmpdir/empty
out=$(guard $tmpdir/empty 2>&1) && { print -r -- "FAIL the check passes a folder with no Swift files"; fail=1 }

if [[ ! -f $touchless ]]; then
  print "FAIL no TouchlessView: probes (views that only find or mark something) need one base that can't take touches (review K1)"
  exit 1
fi
grep -qE '^class TouchlessController: UIViewController' $touchless || { print -r -- "FAIL no TouchlessController: a controller probe needs a base whose view is always a TouchlessView, checked by the compiler (review M9)"; fail=1 }
others=$(grep -E '^import ' $touchless | grep -vxE 'import (UIKit|SwiftUI)')
[[ -z $others ]] || { print -r -- "FAIL TouchlessView imports more than UIKit and SwiftUI, so the stand-in can't build it: $others"; fail=1 }
sed -E 's/^import (UIKit|SwiftUI)$/import Foundation/' $touchless > $tmpdir/TouchlessView.swift

if swiftc -suppress-warnings -o $tmpdir/touchless $stand/StandIn.swift $tmpdir/TouchlessView.swift $stand/main.swift >$tmpdir/build.log 2>&1; then
  SWIFT_BACKTRACE=enable=no $tmpdir/touchless || fail=1
else
  print "TouchlessView and TouchlessRepresentable don't build with a probe built on them. If the error names a UIKit or SwiftUI member TouchlessView now uses, the stand-in ($stand/StandIn.swift) may need that member:"; tail -15 $tmpdir/build.log; fail=1
fi

refused() {
  { print -r -- 'import Foundation'; print -r -- "$2" } > $tmpdir/Probe.swift
  if swiftc -typecheck $stand/StandIn.swift $tmpdir/TouchlessView.swift $tmpdir/Probe.swift >$tmpdir/probe.log 2>&1; then
    print -r -- "FAIL $1: it builds"; fail=1
  elif ! grep -E "error: " $tmpdir/probe.log | grep -qE "$3"; then
    print -r -- "FAIL $1: refused for another reason (if it names a member TouchlessView now uses, the stand-in $stand/StandIn.swift may need it):"; tail -5 $tmpdir/probe.log; fail=1
  fi
}
refused "a view built on TouchlessView takes touches again through hitTest" \
  'final class Open: TouchlessView { override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { self } }' "overrides a 'final'"
refused "a view built on TouchlessView turns touches back on" \
  'final class Open: TouchlessView { override var isUserInteractionEnabled: Bool { get { true } set {} } }' "overrides a 'final'"
refused "a TouchlessRepresentable makes a view that can take touches" \
  'struct Plain: TouchlessRepresentable { func makeUIView(context: Context) -> UIView { UIView(frame: .zero) }; func updateUIView(_ uiView: UIView, context: Context) {} }' "inherit from 'TouchlessView'"
refused "a controller built on TouchlessController loads another view" \
  'final class Open: TouchlessController { override func loadView() { super.loadView() } }' "overrides a 'final'"
refused "a controller built on TouchlessController swaps its view" \
  'final class Open: TouchlessController { override var view: UIView! { get { UIView(frame: .zero) } set {} } }' "overrides a 'final'"
refused "a controller built on TouchlessController sets another view itself" \
  'final class Open: TouchlessController { func swap() { view = UIView(frame: .zero) } }' "'view' is unavailable"
refused "code holding a TouchlessController sets another view" \
  'func swap(_ controller: TouchlessController) { controller.view = UIView(frame: .zero) }' "'view' is unavailable"
refused "code holding a TouchlessController reads its view as a plain view" \
  'func read(_ controller: TouchlessController) -> UIView { controller.view }' "'view' is unavailable"
refused "a TouchlessControllerRepresentable holds a controller whose view can take touches" \
  'struct Plain: TouchlessControllerRepresentable { func makeUIViewController(context: Context) -> UIViewController { UIViewController() }; func updateUIViewController(_ controller: UIViewController, context: Context) {} }' "inherit from 'TouchlessController'"

out=$(guard $app) || { print "Probes take touches, so a full-size one blocks the screen under it (owner, Dec 12: the album page couldn't be pressed after Edit closed; review K1, review2-4, M9):"; print -r -- "$out"; fail=1 }
exit $fail
