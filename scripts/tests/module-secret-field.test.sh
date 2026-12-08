#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/AppleMusicReplica
view=$app/Views/Settings/ModulesView.swift
fail=0
control=$(awk '/func control\(for setting: ModuleSetting\)/,/^    }$/' $view)
[[ -n $control ]] || { echo "FAIL ModulesView.control(for:) not found (moved?)"; exit 1 }
print -r -- "$control" | awk '
  /case "(secret|password)", "(secret|password)":/ { secret = 1; next }
  secret && /case |default:/ { exit }
  secret && /SecureField\(setting\.label/ { found = 1 }
  END { exit found ? 0 : 1 }
' || { echo "FAIL a module setting of type secret or password is typed into a SecureField"; fail=1 }
loose=$(awk '
  /(TextField|SecureField)\(/ { open[NR] = $0; plain[NR] = 0; caps[NR] = 0 }
  { for (n in open) if (NR - n <= 4) { if ($0 ~ /\.autocorrectionDisabled\(\)/) plain[n] = 1; if ($0 ~ /\.textInputAutocapitalization\(\.never\)/) caps[n] = 1 } }
  END { for (n in open) if (!plain[n] || !caps[n]) print FILENAME ":" n ": " open[n] }
' $view)
[[ -z $loose ]] || { echo "FAIL every module text field has autocorrect and auto-capitals off:"; print -r -- "$loose"; fail=1 }
exit $fail
