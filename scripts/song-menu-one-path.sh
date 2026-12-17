#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom}
baseline=${SONG_MENU_BASELINE:-scripts/song-menu-one-path.baseline}
current=$(grep -rnE 'ShareKit\.song\(' "$root" --include='*.swift' | grep -v '/SongMenu\.swift:' | grep -v '/MCUI/' | grep -v '/MusicNP/' | sed -E 's/:[0-9]+:[[:space:]]*/\t/' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Holding a song shows the one shared song menu: .songMenu(song) (SongMenu: Add to Playlist, Share), not its own Add to Playlist / Share buttons:"
  print -r -- "$new"; exit 1
fi
