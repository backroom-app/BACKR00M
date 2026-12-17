#!/bin/zsh
cd "${0:A:h}/../.."
check=scripts/tests/split-private-access/check.py
python3 -I $check Backroom || { print "FAIL split-private-access: a private member of Type.swift / Type+Part.swift is used from another file of that type (Swift allows private only inside one file)"; exit 1 }
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fam() {
  rm -rf $tmpdir/root && mkdir -p $tmpdir/root/V
  print -r -- "$1" > $tmpdir/root/V/Foo.swift
  print -r -- "$2" > $tmpdir/root/V/Foo+Part.swift
}
caught() {
  fam "$1" "$2"
  out=$(python3 -I $check $tmpdir/root)
  if [[ $? -eq 0 || $out != *"$3 is "* ]]; then print -r -- "FAIL split-private-access: missed $4"; exit 1; fi
}
clean() {
  fam "$1" "$2"
  out=$(python3 -I $check $tmpdir/root) || { print -r -- "$out"; print -r -- "FAIL split-private-access: false alarm on $3"; exit 1 }
}
caught 'struct Foo { private static let gap = 1 }' 'extension Foo { var a: Int { Self.gap } }' gap "Self.x"
caught 'struct Foo { private var gap = 1 }' 'extension Foo { var a: Int { self.gap } }' gap "self.x"
caught 'struct Foo { private static let gap = 1 }' 'extension Foo { var a: Int { Foo.gap } }' gap "TypeName.x"
caught 'struct Foo { private var gap: Int { 1 } }' 'extension Foo { var a: some View { Text("\(gap)").padding(gap) } }' gap "a bare use"
caught 'struct Foo { private func bump(_ x: Int) -> Int { x } }' 'extension Foo { var a: Int { bump(2) } }' bump "a private func call"
caught 'struct Foo { private struct Row { } }' 'extension Foo { var a: some View { Row() } }' Row "a private nested type"
caught 'struct Foo { private(set) var count = 0 }' 'extension Foo { mutating func a() { count += 1 } }' count "a write to private(set)"
caught 'class Foo { fileprivate(set) var on = false }' 'extension Foo { func a() { self.on = true } }' on "a write to fileprivate(set)"
caught 'class Foo { fileprivate(set) var on = false }' 'extension Foo { func a() { on.toggle() } }' on "a toggle of fileprivate(set)"
caught 'struct Foo { @State private var shown = false }' 'extension Foo { var a: some View { Toggle("", isOn: $shown) } }' shown "@State private var"
caught 'struct Foo { @Environment(\.dismiss) private var dismiss }' 'extension Foo { func a() { dismiss() } }' dismiss "@Environment(...) private var"
caught 'struct Foo { static private let pad = 2 }' 'extension Foo { var a: Int { Self.pad } }' pad "static private let"
caught 'struct Foo { }
private extension Foo { var lift: Int { 3 } }' 'extension Foo { var a: Int { lift } }' lift "a member of a private extension"
caught 'struct Foo { fileprivate let tint = 1 }' 'extension Foo { var a: Int { tint } }' tint "fileprivate let"
clean 'struct Foo { private func apply(_ x: Int) { } }' 'extension Foo { func a() { LibraryState.shared.apply(.favorite) } }' "another type's method of the same name"
clean 'struct Foo { private func year(from d: Int) -> Int { d } }' 'extension Foo { func a(album: Album) -> Int { let ys = list.map(\.year); let year = album.year; return year } }' "keypaths, member access and a local let"
clean 'struct Foo { private var gap = 1 }' 'extension Foo { func a(gap: Int) -> Int { gap } }' "a parameter of the same name"
clean 'struct Foo { private var gap = 1 }' 'extension Foo { var a: some View { items.map { gap in gap } } }' "a closure parameter of the same name"
clean 'struct Foo { private var gap = 1 }' 'extension Foo { func a() { make(gap: 2) } // gap
  var b: String { "gap" } }' "a call label, a comment and a string"
clean 'struct Foo { private var gap = 1 }' 'extension Foo { private var gap: Int { 2 }
  var a: Int { gap } }' "the other file's own private member"
clean 'struct Foo { private(set) var count = 0 }' 'extension Foo { var a: Int { count + 1 } }' "a read of private(set)"
clean 'struct Foo { private var gap = 1 }' 'struct Bar { var a: Int { gap } }' "a file of another type"
app=$PWD/Backroom
rm -rf $tmpdir/root && mkdir -p $tmpdir/root
cp -R $app/Views/Search $tmpdir/root/
sed -i.bak 's/^    static let rowInsets = /    private static let rowInsets = /' $tmpdir/root/Search/SearchView.swift && rm -f $tmpdir/root/Search/SearchView.swift.bak
out=$(python3 -I $check $tmpdir/root)
[[ $? -ne 0 && $out == *"rowInsets is private"* ]] || { print "FAIL split-private-access: missed SearchView.rowInsets made private again"; exit 1 }
print "split-private-access: ok"
