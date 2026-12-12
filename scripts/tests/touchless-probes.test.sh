#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
stand=scripts/tests/touchless-probes
app=$PWD/Backroom
touchless=$app/Views/Shared/TouchlessView.swift

guard() {
  python3 - "$@" <<'PY'
import os, re, sys

TAKES_TOUCHES = {
    "AirPlayRoutePicker": "the system AirPlay button",
    "DotMenuButton": "a menu button",
    "TapMenuButton": "a menu button",
    "NativeDotsMenu": "a menu button",
    "SkipSwipeAnchor": "holds the Now Playing skip swipe",
    "TrackTitleLabel": "a UILabel, which takes no touches itself",
    "AppleBackdropView": "the Metal backdrop drawn behind Now Playing",
    "LoopingVideoView": "a moving cover's player",
}

HOLDS_CONTROLLER = {
    "MiniPlayerSlot": "holds the Now Playing mini player, which takes touches",
    "AlbumZoomProbe": "its controller's view is a TouchlessView (ProbeController.loadView)",
}
TOUCHLESS_CONTROLLER = {"AlbumZoomProbe"}

files = []
for root in sys.argv[1:]:
    if os.path.isfile(root):
        files.append(root)
        continue
    for d, _, names in os.walk(root):
        for n in names:
            path = os.path.join(d, n)
            if n.endswith(".swift") and "/Views/MCUI/" not in path and "/Chroma/" not in path:
                files.append(path)

DECL = re.compile(r"\b(struct|class|enum|actor|extension|protocol)\s+([\w.]+)\s*(?:<[^>{]*>)?\s*:\s*([^{]*)\{")
PLAIN = re.compile(r"\b(?:SwiftUI\s*\.\s*)?UIViewRepresentable\b")
CONTROLLER = re.compile(r"\b(?:SwiftUI\s*\.\s*)?UIViewControllerRepresentable\b")
TOUCHLESS_ROOT = re.compile(r"\bview\s*=\s*TouchlessView\(\)")
ANY = re.compile(r"\b(?:UIViewRepresentable|UIViewControllerRepresentable|TouchlessRepresentable)\b")
ALIAS = re.compile(r"\btypealias\s+(\w+)\s*=\s*(?:SwiftUI\s*\.\s*)?UIViewRepresentable\b")
HAND = re.compile(r"isUserInteractionEnabled\s*=\s*false")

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

bad = []
for f in files:
    t = open(f).read()
    for m in ALIAS.finditer(t):
        line = t.count("\n", 0, m.start()) + 1
        bad.append(f"{f}:{line}: {m.group(1)} renames UIViewRepresentable, so a probe could take touches without being named here")
    for m in DECL.finditer(t):
        kind, name, kinds = m.group(1), m.group(2).split(".")[-1], m.group(3)
        if not ANY.search(kinds):
            continue
        line = t.count("\n", 0, m.start()) + 1
        if kind == "protocol":
            if not (name == "TouchlessRepresentable" and f.endswith("Views/Shared/TouchlessView.swift")):
                bad.append(f"{f}:{line}: {name} is a second kind of representable; probes are TouchlessRepresentable")
            continue
        text = t[m.start():body(t, m.end() - 1)]
        if HAND.search(text):
            bad.append(f"{f}:{line}: {name} turns touches off by hand; build its view on TouchlessView")
        if CONTROLLER.search(kinds):
            if name not in HOLDS_CONTROLLER:
                bad.append(f"{f}:{line}: {name} is a UIViewControllerRepresentable, so its controller's view can take touches; give it a TouchlessView root (loadView) and list it, or list why it takes touches (review c, rootcause-4)")
            elif name in TOUCHLESS_CONTROLLER and not TOUCHLESS_ROOT.search(text):
                bad.append(f"{f}:{line}: {name} is listed as touchless, but its controller's loadView does not set view = TouchlessView()")
        if PLAIN.search(kinds) and name not in TAKES_TOUCHES:
            bad.append(f"{f}:{line}: {name} is a UIViewRepresentable, so its view can take touches; make it a TouchlessRepresentable (the compiler then needs a TouchlessView) or list why it takes touches")
for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PY
}

cat > $tmpdir/Bad.swift <<'SWIFT'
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
    final class ProbeController: UIViewController {}
}

typealias Representable = UIViewRepresentable
SWIFT
cat > $tmpdir/Good.swift <<'SWIFT'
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

struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { UIView() }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct MiniPlayerSlot: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}

private struct AlbumZoomProbe: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ProbeController { ProbeController() }
    func updateUIViewController(_ probe: ProbeController, context: Context) {}
    final class ProbeController: UIViewController {
        override func loadView() {
            view = TouchlessView()
        }
    }
}
SWIFT

out=$(guard $tmpdir/Bad.swift)
for want in 'FinderProbe is a UIViewRepresentable' 'LaterProbe is a UIViewRepresentable' 'SpelledProbe is a UIViewRepresentable' \
    'HandProbe turns touches off by hand' 'QuietRepresentable is a second kind' 'Representable renames UIViewRepresentable'; do
  [[ $out == *$want* ]] || { print -r -- "the check misses: $want"; fail=1 }
done
for want in 'HostProbe is a UIViewControllerRepresentable' 'LaterHost is a UIViewControllerRepresentable' \
    'AlbumZoomProbe is listed as touchless, but'; do
  [[ $out == *$want* ]] || { print -r -- "the check misses: $want"; fail=1 }
done
out=$(guard $tmpdir/Good.swift) || { print -r -- "the check flags probes that are TouchlessRepresentable, or a listed view:"; print -r -- "$out"; fail=1 }

if [[ ! -f $touchless ]]; then
  print "No TouchlessView: probes (views that only find or mark something) need one base that can't take touches (review K1)"
  exit 1
fi
others=$(grep -E '^import ' $touchless | grep -vxE 'import (UIKit|SwiftUI)')
[[ -z $others ]] || { print -r -- "TouchlessView imports more than UIKit and SwiftUI, so the stand-in can't build it: $others"; fail=1 }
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

out=$(guard Backroom) || { print "Probes take touches, so a full-size one blocks the screen under it (owner, Dec 12: the album page couldn't be pressed after Edit closed; review K1, review2-4):"; print -r -- "$out"; fail=1 }
exit $fail
