#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
home=$root/Views/Shared/ToolbarChrome.swift
[[ -f $home ]] || { print -r -- "one-settings-button: $home is gone; point this guard at the file that holds SettingsTopBarButton."; exit 1 }
grep -q '^struct SettingsTopBarButton' $home || { print -r -- "one-settings-button: SettingsTopBarButton is not in $home"; exit 1 }
hits=$(grep -rnE 'TopBarButton\([^)]*(label: *"Settings"|"gearshape")|TopBarMenu\([^)]*label: *"Settings"' $root --include='*.swift' | grep -v "^$home:")
if [[ -n $hits ]]; then
  print -r -- "Every top-bar Settings button is the one gear, SettingsTopBarButton (ToolbarChrome.swift; owner, Dec 14: no ••• that opens Settings)."
  print -r -- "$hits"; exit 1
fi
