#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
ranged=$app/Backend/Playback/RangedDownload.swift
range=$app/Backend/Playback/HTTPRange.swift
grep -qF 'RangeTotal.verdict(total, most: TrackDownloader.maxDownloadBytes, free: DiskSpace.free())' $ranged || { print -r -- "FAIL a gated song download trusts the server's size, with no byte limit and no free-space check"; fail=1 }
checked=$(grep -nF 'RangeTotal.verdict(' $ranged | head -1 | cut -d: -f1)
pieces=$(grep -nF 'fetchPiece(url, at:' $ranged | grep -vF 'func ' | head -1 | cut -d: -f1)
written=$(grep -nF 'try sink.write(first, at: 0)' $ranged | head -1 | cut -d: -f1)
if [[ -z $checked || -z $pieces || -z $written || $checked -ge $pieces || $checked -ge $written ]]; then
  print -r -- "FAIL a gated song download writes or fetches pieces before checking the server's size"; fail=1
fi
grep -qF 'case .noRoom: throw CocoaError(.fileWriteOutOfSpace)' $ranged || { print -r -- "FAIL a gated song download too big for the free space does not say the phone is out of space"; fail=1 }
grep -nE '1024 \* 1024 \* 1024|1 << 3[0-9]|4_294_967_296' $ranged && { print -r -- "FAIL RangedDownload keeps its own copy of the download byte limit"; fail=1 }
piece=$(awk '/func fetch\(/ { c = 1 } c { print } c && /^    }$/ { exit }' $ranged)
print -r -- "$piece" | grep -qF 'await BoundedFetch.answer(for: URLRequest(url: url, bytes: start...end), limit: Int(end - start + 1), onlyTooBigRefused: false)' || { print -r -- "FAIL a gated song piece is read whole into memory before its size is checked, so a host can answer a range with far more than the piece"; fail=1 }
print -r -- "$piece" | grep -qF 'try Task.checkCancellation()' || { print -r -- "FAIL a cancelled gated song piece is reported as a host failure"; fail=1 }
grep -nF 'URLSession' $ranged && { print -r -- "FAIL RangedDownload reads a piece around the capped read"; fail=1 }
print -r -- "$piece" | grep -qF 'if status == 200, start == 0 { throw WholeFile() }' || { print -r -- "FAIL a host that ignores the range and answers the first piece with the whole song is reported as a failure, so every such song over one piece (512 KB) fails"; fail=1 }
retry=$(awk '/func fetchRetrying\(/ { c = 1 } c { print } c && /^    }$/ { exit }' $ranged)
print -r -- "$retry" | grep -qF 'catch let whole as WholeFile { throw whole }' || { print -r -- "FAIL a host that ignores the range is asked for the whole song twice before the plain download"; fail=1 }
whole=$(awk '/static func download\(/ { c = 1 } c { print } c && /^    }$/ { exit }' $ranged)
print -r -- "$whole" | grep -qF 'catch is WholeFile {' || { print -r -- "FAIL a gated song whose host ignores the range does not fall back to the plain download"; fail=1 }
print -r -- "$whole" | grep -qF 'return try await TrackDownloader.download(from: url, to: dest, progress: progress)' || { print -r -- "FAIL a gated song whose host ignores the range is not saved through the plain download (byte limit and free-space check)"; fail=1 }
need=$(grep -nF 'state.contentRange = (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Range")' $app/Backend/Support/BoundedFetch.swift)
[[ -n $need ]] || { print -r -- "FAIL the capped read does not keep the answer's Content-Range, so a gated song can't learn its size from a capped piece"; fail=1 }
{
  print -r -- '#if canImport(FoundationNetworking)'
  print -r -- 'import FoundationNetworking'
  print -r -- '#endif'
  print -r -- 'enum ModuleServerKeys { static func headers(for url: URL) -> [String: String]? { nil } }'
  cat $range
} > $tmpdir/HTTPRange.swift
out=$tmpdir/ranged-download-size-test
if ! swiftc -swift-version 6 -o "$out" $tmpdir/HTTPRange.swift scripts/tests/ranged-download-size/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the ranged download size test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
