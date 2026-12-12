#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
tmpdir=$(mktemp -d)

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

CLASS = re.compile(r"\bclass\s+(\w+)\s*(?:<[^>{]*>)?\s*:\s*([\w.]+)")
STRUCT = re.compile(r"\bstruct\s+(\w+)\s*(?:<[^>{]*>)?\s*:\s*([^{]*)\{")
MAKE = re.compile(r"func\s+makeUIView\s*\(\s*context:\s*Context\s*\)\s*->\s*([\w.]+)")
HAND = re.compile(r"isUserInteractionEnabled\s*=\s*false")

texts = {f: open(f).read() for f in files}
classes = {}
for f, t in texts.items():
    for m in CLASS.finditer(t):
        classes.setdefault(m.group(1), []).append((f, m.start(), m.group(2).split(".")[-1]))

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

def candidates(name, f, lo, hi):
    found = classes.get(name, [])
    inside = [c for c in found if c[0] == f and lo <= c[1] <= hi]
    if inside:
        return inside
    same = [c for c in found if c[0] == f]
    return same or found

def touchless(name, f, lo, hi, seen=()):
    if name == "TouchlessView":
        return True
    if name in seen:
        return False
    found = candidates(name, f, lo, hi)
    return bool(found) and all(touchless(sup, cf, 0, len(texts[cf]), seen + (name,)) for cf, _, sup in found)

bad = []
for f, t in texts.items():
    for m in STRUCT.finditer(t):
        kinds = m.group(2)
        if "UIViewRepresentable" not in kinds and "UIViewControllerRepresentable" not in kinds:
            continue
        end = body(t, m.end() - 1)
        text = t[m.start():end]
        line = t.count("\n", 0, m.start()) + 1
        name = m.group(1)
        if HAND.search(text):
            bad.append(f"{f}:{line}: {name} turns touches off by hand; build its view on TouchlessView")
        if "UIViewRepresentable" not in kinds or name in TAKES_TOUCHES:
            continue
        make = MAKE.search(text)
        if not make:
            continue
        view = make.group(1).split(".")[-1]
        if not touchless(view, f, m.start(), end):
            bad.append(f"{f}:{line}: {name} makes a {view}, which can take touches; make it a TouchlessView or list why it takes touches")
for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PY
}

cat > $tmpdir/Bad.swift <<'SWIFT'
import SwiftUI

struct FinderProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> ProbeView { ProbeView() }
    func updateUIView(_ uiView: ProbeView, context: Context) {}
    final class ProbeView: UIView {}
}

struct HandProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
SWIFT
cat > $tmpdir/Good.swift <<'SWIFT'
import SwiftUI

struct FinderProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> ProbeView { ProbeView() }
    func updateUIView(_ uiView: ProbeView, context: Context) {}
    final class ProbeView: MarkerBase {}
}

class MarkerBase: TouchlessView {}

struct ContainerProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> TouchlessView { TouchlessView() }
    func updateUIView(_ uiView: TouchlessView, context: Context) {}
}
SWIFT

out=$(guard $tmpdir/Bad.swift)
[[ $out == *'FinderProbe makes a ProbeView'* ]] || { print "the check misses a probe whose view can take touches"; fail=1 }
[[ $out == *'HandProbe turns touches off by hand'* ]] || { print "the check misses a probe that turns touches off by hand"; fail=1 }
out=$(guard $tmpdir/Good.swift) || { print -r -- "the check flags probes built on TouchlessView:"; print -r -- "$out"; fail=1 }
rm -rf $tmpdir

if [[ ! -f Backroom/Views/Shared/TouchlessView.swift ]]; then
  print "No TouchlessView: probes (views that only find or mark something) need one base that can't take touches (review K1)"
  fail=1
else
  src=$(<Backroom/Views/Shared/TouchlessView.swift)
  [[ $src == *'hitTest('*'-> UIView? { nil }'* ]] || { print "TouchlessView must never be hit"; fail=1 }
  [[ $src == *'isUserInteractionEnabled'*'get { false }'* ]] || { print "TouchlessView must always report touches off"; fail=1 }
fi

out=$(guard Backroom) || { print "Probes take touches, so a full-size one blocks the screen under it (owner, Dec 12: the album page couldn't be pressed after Edit closed; review K1):"; print -r -- "$out"; fail=1 }
exit $fail
