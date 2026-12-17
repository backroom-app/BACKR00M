#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
pane=$app/Views/Lyrics/LyricsPane.swift
fail=0
has() { grep -qF -- "$2" $1 || { print -r -- "FAIL $3"; fail=1 } }
lacks() { grep -qF -- "$2" $1 && { print -r -- "FAIL $3"; fail=1 } }

lacks $pane 'lit.addFilter(.shadow(' "the lit words are drawn through the glow's shadow filter, so a frame where that filtered layer is late shows the sung line with its lit words missing (owner: the active line draws half done for a frame mid line-change)"
has $pane 'halo.addFilter(.shadow(color: .white.opacity(0.5), radius: glow, options: .shadowOnly))' "the glow is drawn alone, as a shadow-only layer under the lit words"
has $pane 'halo.draw(run)' "the glow layer draws the run's shadow"
has $pane 'lit.draw(run)' "the lit words are drawn plainly, with no filter on their context"

exit $fail
