#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
tmpdir=$probe_root/plants
view=$probe_root/Backroom/Views/Settings/ModulesView.swift
roles=$probe_root/Backroom/Backend/Modules/ModuleRoles.swift
fail=0

check() {
  local v=$1 r=$2 list moves
  list=$(awk '/private var installedInOrder/ {on=1} on {print} on && /^    }$/ {exit}' $v)
  moves=$(awk '/private func moveModules/ {on=1} on {print} on && /^    }$/ {exit}' $v)
  [[ -n $list && -n $moves ]] || { print -r -- "the Modules screen has its list and its move"; return 1 }
  [[ $list == *'ModuleRoles.listed(in: registry.installed)'* && $list != *'ModuleRole.allCases'* ]] \
    || { print -r -- "the Modules screen shows the one saved list order, not role by role (owner: can't reorder modules; a module dragged across roles snapped back):"; print -r -- "$list"; return 1 }
  [[ $moves == *'ModuleRoles.move(from: Array(from), to: to, in: registry.installed)'* && $moves != *'setOrder'* ]] \
    || { print -r -- "a drag saves the one list order, never role by role:"; print -r -- "$moves"; return 1 }
  grep -q 'ModuleRank.listOrder(' $r && grep -q 'ModuleRank.roleOrder(' $r \
    || { print -r -- "each role's order is read from the one list (ModuleRank.listOrder, ModuleRank.roleOrder)"; return 1 }
}

out=$(check $view $roles) || { print -r -- "FAIL $out"; fail=1 }

if (( ! fail )); then
  plant() {
    local name=$1 file=$2 from=$3 to=$4
    mkdir -p $tmpdir/$name
    cp $view $tmpdir/$name/view.swift; cp $roles $tmpdir/$name/roles.swift
    python3 - $tmpdir/$name/$file "$from" "$to" <<'PY' || { print -r -- "FAIL plant $name could not be placed"; fail=1; return }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1:
    sys.exit(1)
open(p, "w").write(s.replace(a, b))
PY
    check $tmpdir/$name/view.swift $tmpdir/$name/roles.swift >/dev/null && { print -r -- "FAIL the check misses plant $name"; fail=1 }
  }
  plant per-role view.swift 'ModuleRoles.move(from: Array(from), to: to, in: registry.installed)' 'ModuleRoles.setOrder([], role: .streaming)'
  plant role-list view.swift 'ModuleRoles.listed(in: registry.installed)' 'ModuleRole.allCases.flatMap { ModuleRoles.eligible($0, in: registry.installed) }'
  plant own-role-order roles.swift 'ModuleRank.roleOrder(' 'ModuleRank.ordered('
fi
(( fail )) || print "ok   the Modules screen keeps one list order and every role reads it"
exit $fail
