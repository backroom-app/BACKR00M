#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
sites=(${(f)"$(grep -rlE '\.(data|download|bytes)\((for|from):|dataTask\(with|downloadTask\(with|upload\(for' Backroom --include='*.swift' | grep -vE '/Views/MCUI/|/Views/MusicNP/|/Views/Settings/Chroma/|/Debug/' | sort)"})
(( ${#sites} > 10 )) || { print -r -- "FAIL fewer request sites than expected (${#sites}): the search pattern broke"; exit 1 }
for f in $sites; do
  own=$(grep -nE '\.(data|download|bytes)\((for|from):|dataTask\(with|downloadTask\(with|upload\(for' $f | grep -vE 'ArtworkDownload\.|BoundedFetch\.')
  [[ -n $own ]] || continue
  grep -qE 'NetworkActivity\.note\(|NetworkActivity\.shared\.record\(' $f && continue
  print -r -- "FAIL $f makes its own requests and Network Activity never hears of them (Settings › Network Activity lists every server the app reaches): call NetworkActivity.note(url, purpose)"
  fail=1
done
exit $fail
