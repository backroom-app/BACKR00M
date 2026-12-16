#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
check() {
  local root=$1 f=0
  local back=$root/Backroom/Backend/Lyrics/LyricTranslation.swift pane=$root/Backroom/Views/Lyrics/LyricsPane.swift
  local reg=$root/Backroom/Backend/Modules/ModuleRegistry.swift
  [[ $(grep -c 'LyricLineAlign.answer(' $back) -ge 3 ]] || { print -r -- "every translation or romanization reply (module, on-device, Latin letters) must go through LyricLineAlign.answer, which drops a reply with other lines"; f=1 }
  grep -qE 'LyricLineAlign\.answer\(reply\?\.lines, to: ask\)' $back || { print -r -- "the module's translation is used without the line check"; f=1 }
  grep -qE 'await onDevice\(ask\.lines, from: language, to: target\), to: ask\)' $back || { print -r -- "the on-device fallback is used without the line check"; f=1 }
  grep -q 'LyricLineAlign.ask(texts, only: LyricLineAlign.needsRomanizing)' $back || { print -r -- "romanization must ask only lines that are not in Latin letters"; f=1 }
  grep -q 'guard translate || romanize else { return nil }' $back || { print -r -- "lyrics must not be sent anywhere while both switches are off"; f=1 }
  grep -q 'lyricsSources.filter { $0.hasCapability("translate") }, method: "translateLines"' $reg || { print -r -- "translations come from the user's lyrics modules in their order"; f=1 }
  grep -q 'lyricsSources.filter { $0.hasCapability("romanize") }, method: "romanizeLines"' $reg || { print -r -- "romanizations come from the user's lyrics modules in their order"; f=1 }
  grep -q 'await LyricTranslation.annotated(shown, for: track)' $pane || { print -r -- "the lyrics pane must add translations after the meanings, on the same copy"; f=1 }
  grep -q 'let shown = LyricShown.lines(text: line.text, romanized: line.romanized, hasWords: !line.words.isEmpty, romanizedMain: mod.romanizedMain)' $pane || { print -r -- "the lyrics pane must pick the big and small line through LyricShown"; f=1 }
  grep -q 'lineText(Self.bigLine(line, shown), isActive: isActive,' $pane || { print -r -- "the big synced line must be the one LyricShown picks"; f=1 }
  grep -q 'if let small = shown.small {' $pane || { print -r -- "the lyrics pane does not show the small line"; f=1 }
  return $f
}
check . || { print -r -- "FAIL the real tree fails the lyric translation check"; fail=1 }
plant() {
  local why=$1 file=$2 from=$3 to=$4
  local target=$probe_root/$file
  cp "$target" "$probe_root/kept.plant"
  if python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$target" "$from" "$to"; then
    check $probe_root >/dev/null && { print -r -- "FAIL the check passed $why"; fail=1 }
  else
    print -r -- "FAIL plant text gone ($why)"; fail=1
  fi
  mv "$probe_root/kept.plant" "$target"
}

plant "a module reply used without the line check" Backroom/Backend/Lyrics/LyricTranslation.swift 'LyricLineAlign.answer(reply?.lines, to: ask)' 'reply?.lines'
plant "the on-device reply used without the line check" Backroom/Backend/Lyrics/LyricTranslation.swift 'LyricLineAlign.answer(await onDevice(ask.lines, from: language, to: target), to: ask)' 'await onDevice(ask.lines, from: language, to: target)'
plant "every line sent for romanizing" Backroom/Backend/Lyrics/LyricTranslation.swift 'LyricLineAlign.ask(texts, only: LyricLineAlign.needsRomanizing)' 'LyricLineAlign.ask(texts)'
plant "lyrics sent with both switches off" Backroom/Backend/Lyrics/LyricTranslation.swift 'guard translate || romanize else { return nil }' 'guard true else { return nil }'
plant "translations from any module" Backroom/Backend/Modules/ModuleRegistry.swift 'lyricsSources.filter { $0.hasCapability("translate") }, method: "translateLines"' 'registry.installed, method: "translateLines"'
plant "the pane translating the sheet before its meanings" Backroom/Views/Lyrics/LyricsPane.swift 'await LyricTranslation.annotated(shown, for: track)' 'await LyricTranslation.annotated(sheet, for: track)'
plant "no small line shown" Backroom/Views/Lyrics/LyricsPane.swift 'if let small = shown.small {' 'if let small = Optional<String>.none {'
plant "the original always big" Backroom/Views/Lyrics/LyricsPane.swift 'lineText(Self.bigLine(line, shown), isActive: isActive,' 'lineText(line, isActive: isActive,'
plant "the Main choice ignored" Backroom/Views/Lyrics/LyricsPane.swift 'romanizedMain: mod.romanizedMain)' 'romanizedMain: false)'
exit $fail
