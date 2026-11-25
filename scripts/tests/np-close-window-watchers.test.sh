#!/bin/zsh
cd "${0:A:h}/../.."
f=Packages/LNPopupController/LNPopupController/LNPopupController/Private/GestureRecognizers/LNPopupInteractionPanGestureRecognizer.m
awk '/shouldRequireFailureOfGestureRecognizer:\(UIGestureRecognizer \*\)otherGestureRecognizer$/ { inside = 1 }
     inside && /isKindOfClass:UIWindow.class\]\)/ { found = 1 }
     inside && /^}/ { exit }
     END { exit !found }' "$f" || { print "FAIL: Now Playing's close swipe must not wait on screen-wide touch watchers (UIWindow exemption in $f)"; exit 1 }
print "np-close-window-watchers: ok"
