#!/bin/zsh
root=${AMR_GUARD_ROOT:-${0:A:h}/..}
kind=$root/Backroom/Core/Modules/ModuleKind.swift
engine=$root/Backroom/Backend/Modules/ModuleEngine.swift
sheet=$root/Backroom/Views/Settings/ModuleKindsSheet.swift
screen=$root/Backroom/Views/Settings/ModulesView.swift
fail=0
complain() { print -r -- "module-help: $1"; fail=1 }
listed=$(awk '/static let methods:/ { on = 1 } on { print } on && /^    \]/ { exit }' $kind | grep -oE '^        \("[a-zA-Z]+"' | grep -oE '[a-zA-Z]+')
[[ -n $listed ]] || { print -r -- "module-help: no capability list in $kind"; exit 1 }
grep -q 'ModuleCapability.of' $engine || complain "ModuleEngine finds capabilities its own way, not through ModuleCapability.of (Core), so a new kind can skip What the Icons Mean"
hits=$(grep -nE 'capabilities\.append|if type == "' $engine)
[[ -z $hits ]] || complain "ModuleEngine names a capability or type outside ModuleKind.swift:
$hits"
grep -q 'ModuleKind.typeProblem' $engine || complain "ModuleEngine checks module types outside ModuleKind.typeProblem"
roles=$(awk '/var capabilities: Set<String>/ { on = 1 } on { print } on && /^    }/ { exit }' $root/Backroom/Backend/Modules/ModuleRoles.swift | grep -oE '"[a-zA-Z]+"' | tr -d '"' | sort -u)
for name in ${(f)roles}; do
  print -r -- "$listed" | grep -qx -- "$name" || complain "role capability \"$name\" is not in ModuleCapability.methods, so its modules have no entry in What the Icons Mean"
done
caps=$(grep -rhoE 'hasCapability\("[a-zA-Z]+"\)|catalogModules\(with: "[a-zA-Z]+"\)' $root/Backroom 2>/dev/null | grep -oE '"[a-zA-Z]+"' | tr -d '"' | sort -u)
for name in ${(f)caps}; do
  print -r -- "$listed" | grep -qx -- "$name" || complain "capability \"$name\" is asked for but not in ModuleCapability.methods, so What the Icons Mean has no entry for it"
done
[[ -f $sheet ]] || { complain "$sheet is missing"; exit $fail }
grep -q 'ForEach(ModuleKind.allCases' $sheet || complain "What the Icons Mean does not list every ModuleKind (ForEach(ModuleKind.allCases ...))"
grep -q 'lines: ModuleKind.rules)' $sheet || complain "What the Icons Mean does not show the safety rules (ModuleKind.rules)"
grep -q 'kind.help.does' $sheet && grep -q 'kind.help.cannot' $sheet || complain "What the Icons Mean leaves out what a kind does or can't do"
grep -q 'showIcons = true' $screen && grep -q 'sheet(isPresented: $showIcons) { ModuleKindsSheet() }' $screen || complain "the What the Icons Mean button no longer opens ModuleKindsSheet"
grep -nE 'Image\(icon: "' $screen | grep -v 'list.bullet.rectangle' >/dev/null && complain "ModulesView draws a module icon by hand; row icons come from ModuleKind.help.icon"
grep -q 'help.icon' $screen || complain "module rows do not draw their icons from ModuleKind.help.icon"
exit $fail
