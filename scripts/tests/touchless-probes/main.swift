import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL \(what)"); failed = true }
}

final class Marker: TouchlessView {}

struct Probe: TouchlessRepresentable {
    func makeUIView(context: Context) -> Marker { Marker(frame: .zero) }
    func updateUIView(_ uiView: Marker, context: Context) {}
}

struct SpelledProbe: TouchlessRepresentable {
    func makeUIView(context: UIViewRepresentableContext<Self>) -> TouchlessView { TouchlessView(frame: .zero) }
    func updateUIView(_ uiView: TouchlessView, context: UIViewRepresentableContext<Self>) {}
}

let point = CGPoint(x: 1, y: 1)
let base = TouchlessView(frame: .zero)
check(base.hitTest(point, with: nil) == nil, "TouchlessView is never hit")
check(!base.isUserInteractionEnabled, "TouchlessView reports touches off")
base.isUserInteractionEnabled = true
check(!base.isUserInteractionEnabled, "turning touches on does not turn them on")
check(base.hitTest(point, with: nil) == nil, "a TouchlessView with touches turned on is still never hit")
let marker = Marker(frame: .zero)
marker.isUserInteractionEnabled = true
check(marker.hitTest(point, with: nil) == nil, "a view built on TouchlessView is never hit")
let made = Probe().makeUIView(context: UIViewRepresentableContext())
check(made.hitTest(point, with: nil) == nil, "a TouchlessRepresentable's view is never hit")
let spelled = SpelledProbe().makeUIView(context: UIViewRepresentableContext())
check(spelled.hitTest(point, with: nil) == nil, "a TouchlessRepresentable that spells out its context is never hit")
final class Finder: TouchlessController {}

struct ControllerProbe: TouchlessControllerRepresentable {
    func makeUIViewController(context: Context) -> Finder { Finder() }
    func updateUIViewController(_ uiViewController: Finder, context: Context) {}
}

struct BareProbe: TouchlessControllerRepresentable {
    func makeUIViewController(context: Context) -> TouchlessController { TouchlessController() }
    func updateUIViewController(_ uiViewController: TouchlessController, context: Context) {}
}

func swap(_ controller: UIViewController) { controller.view = UIView(frame: .zero) }

let finder: UIViewController = Finder()
check(finder.view is TouchlessView, "a TouchlessController's view is a TouchlessView")
check(finder.view.hitTest(point, with: nil) == nil, "a TouchlessController's view is never hit")
swap(finder)
check(finder.view is TouchlessView, "a TouchlessController keeps its TouchlessView when another view is set through UIViewController")
let late: UIViewController = Finder()
swap(late)
check(late.view is TouchlessView, "a TouchlessController set through UIViewController before it loads still ends with a TouchlessView")
let held: UIViewController = ControllerProbe().makeUIViewController(context: UIViewControllerRepresentableContext())
check(held.view.hitTest(point, with: nil) == nil, "a TouchlessControllerRepresentable's view is never hit")
let bare: UIViewController = BareProbe().makeUIViewController(context: UIViewControllerRepresentableContext())
check(bare.view is TouchlessView && bare.view.hitTest(point, with: nil) == nil, "a TouchlessControllerRepresentable that hands over TouchlessController itself shows a TouchlessView that is never hit")
exit(failed ? 1 : 0)
