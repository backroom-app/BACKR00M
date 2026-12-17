#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
check() {
  local root=$1 f=0
  local pane=$root/Backroom/Views/Lyrics/LyricsPane.swift
  grep -q 'look: LyricLook.line(at: index, active: active, synced: lyrics.isSynced,' $pane || { print -r -- "every lyric line takes its scale, blur, dim, lift and glow from LyricLook.line"; f=1 }
  grep -q 'scrolling: userScrolling, reduceMotion: reduceMotion))' $pane || { print -r -- "the look must know when the finger scrolls and when Reduce Motion is on"; f=1 }
  grep -q '\.blur(radius: CGFloat(look.blur))' $pane || { print -r -- "other lines are blurred by their distance (Chroma's gaussian blur)"; f=1 }
  grep -q '\.animation(.easeInOut(duration: LyricLook.blurChange), value: look.blur)' $pane || { print -r -- "the blur changes over Chroma's 0.6 s"; f=1 }
  grep -q '\.scaleEffect(CGFloat(look.scale), anchor:' $pane || { print -r -- "other lines are scaled to Chroma's 97%"; f=1 }
  grep -q '\.opacity(look.alpha)' $pane || { print -r -- "other lines are dimmed by Chroma's dim"; f=1 }
  grep -q '\.offset(y: -CGFloat(look.lift))' $pane || { print -r -- "the current line rises by Chroma's lift"; f=1 }
  grep -q 'dampingFraction: LyricLook.springDamping).delay(look.delay), value: look)' $pane || { print -r -- "a line change is Chroma's spring, each line waiting its cascade delay"; f=1 }
  grep -q '\.textRenderer(LyricFillRenderer(dim: LyricLook.dim, glow: CGFloat(look.glow), resting: !playing))' $pane || { print -r -- "the big line is drawn by the fill renderer (word sweep and glow)"; f=1 }
  grep -q 'SungWord(fill: LyricLook.fill(start: word.start, end: word.end, now: now))' $pane || { print -r -- "each word's fill comes from LyricLook.fill across its own time"; f=1 }
  grep -q 'now: LyricLook.now(clock: lyricNow, stampedAt: lyricStamp, at: timeline.date, playing: playing))' $pane || { print -r -- "the word sweep runs between clock ticks through LyricLook.now"; f=1 }
  grep -q 'let progress = LyricLook.progress(of: gap, now: lyricNow)' $pane || { print -r -- "a long gap between verses shows Chroma's break dots"; f=1 }
  grep -q 'LyricLook.secondSize(forLine: Double(Design.Lyrics.lyricsLineFontSize))' $pane || { print -r -- "the translation and romanized lines are 24/30 of the line size"; f=1 }
  grep -q 'foregroundColor(.white.opacity(' $pane && { print -r -- "lyric lines are dimmed as a whole by LyricLook, not by a hand opacity on the text"; f=1 }
  return $f
}
check . || { print -r -- "FAIL the real tree fails the Chroma lyrics check"; fail=1 }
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
pane=Views/Lyrics/LyricsPane.swift
plant "no blur on other lines" Backroom/$pane '.blur(radius: CGFloat(look.blur))' '.blur(radius: 0)'
plant "no scale on other lines" Backroom/$pane '.scaleEffect(CGFloat(look.scale), anchor:' '.scaleEffect(1, anchor:'
plant "no cascade" Backroom/$pane '.delay(look.delay), value: look)' ', value: look)'
plant "the old Apple fade back" Backroom/$pane 'return Text(line.text)' 'return Text(line.text).foregroundColor(.white.opacity(0.42))'
plant "words lit at their start, no sweep" Backroom/$pane 'SungWord(fill: LyricLook.fill(start: word.start, end: word.end, now: now))' 'SungWord(fill: word.start <= now ? 1 : 0)'
plant "no break dots" Backroom/$pane 'let progress = LyricLook.progress(of: gap, now: lyricNow)' 'let progress = Optional<Double>.none'
plant "blur kept while scrolling" Backroom/$pane 'scrolling: userScrolling, reduceMotion: reduceMotion))' 'scrolling: false, reduceMotion: reduceMotion))'
exit $fail
