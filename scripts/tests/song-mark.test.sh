#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
row=$app/Views/Album/AlbumSongRow.swift

check() {
  local file=$1 bad=0
  grep -qF 'SongMark.of(loading: loading.shows(.id(song.sourceID)), active: isActive)' $file || { print -r -- "FAIL the row does not ask SongMark whether it shows the ring or the playing bars ($file)"; bad=1 }
  local stray
  stray=$(awk '/^struct EqualizerBars/ { exit } /case \.[a-z]+/ { match($0, /case \.[a-z]+/); last = substr($0, RSTART + 6, RLENGTH - 6) } /EqualizerBars\(playing:/ && last != "bars" { print FILENAME ":" FNR } /(LoadingRingView|FittedLoadingRing)\(/ && last != "ring" { print FILENAME ":" FNR }' $file)
  [[ -n $stray ]] && { print -r -- "FAIL the playing bars or the loading ring are drawn outside their SongMark case, so both can show at once:"; print -r -- "$stray"; bad=1 }
  grep -qF '.songLoading(' $file && { print -r -- "FAIL the row lays the loading ring over its cover apart from the playing bars ($file)"; bad=1 }
  grep -qF '.animation(nil, value: mark)' $file || { print -r -- "FAIL the swap between the ring and the playing bars can fade, so both show for a moment ($file)"; bad=1 }
  return $bad
}

check $row || fail=1

sed 's/case \.bars/case .number/' $row > $tmpdir/planted-bars.swift
check $tmpdir/planted-bars.swift >/dev/null && { print -r -- "FAIL the check misses playing bars drawn outside the bars case"; fail=1 }
sed 's/\.animation(nil, value: mark)//' $row > $tmpdir/planted-fade.swift
check $tmpdir/planted-fade.swift >/dev/null && { print -r -- "FAIL the check misses a fade between the ring and the bars"; fail=1 }

[[ $fail -eq 0 ]] && print "song mark: ok"
exit $fail
