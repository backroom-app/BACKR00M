#!/bin/zsh
cd "${0:A:h}/../.."
hits=$(grep -rnE "_displayCornerRadius|destinationOut|ScreenVignette" Backroom/Views/Create)
if [[ -n $hits ]]; then
  print "Create darkens the screen edges (owner, Dec 11: no black effects around the screen borders in Create):"
  print -r -- "$hits"
  exit 1
fi
print "create backdrop ok"
