#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fail=0
copy() {
  rm -rf $tmpdir/tree && mkdir -p $tmpdir/tree
  rsync -a --include='*/' --include='*.swift' --exclude='*' Backroom/ $tmpdir/tree/Backroom/
}
if ! out=$(zsh scripts/module-help.sh 2>&1); then
  print -r -- "FAIL the real tree fails module-help:"; print -r -- "$out"; fail=1
fi
plant() {
  local why=$1 file=$2 from=$3 to=$4
  copy
  local f=$tmpdir/tree/$file
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$f" "$from" "$to" || { print -r -- "FAIL plant text gone ($why): $from"; fail=1; return }
  if AMR_GUARD_ROOT=$tmpdir/tree zsh scripts/module-help.sh >/dev/null 2>&1; then
    print -r -- "FAIL module-help passed $why"; fail=1
  fi
}
plant "a capability asked for with no kind in Core" Backroom/Backend/Modules/ModuleRegistry.swift 'catalogModules(with: "description")' 'catalogModules(with: "karaoke")'
plant "a role capability with no kind in Core" Backroom/Backend/Modules/ModuleRoles.swift 'case .lyrics: ["lyrics", "translate", "romanize"]' 'case .lyrics: ["lyrics", "translate", "romanize", "karaoke"]'
plant "an engine that finds capabilities by itself" Backroom/Backend/Modules/ModuleEngine.swift 'ModuleCapability.of { method in' 'capabilities.append("karaoke"); return ModuleCapability.of { method in'
plant "an engine that checks a type by itself" Backroom/Backend/Modules/ModuleEngine.swift 'if let problem = ModuleKind.typeProblem(' 'if type == "KARAOKE" { throw ModuleError.loadFailed("x") }
        if let problem = ModuleKind.typeProblem('
plant "a sheet that lists only some kinds" Backroom/Views/Settings/ModuleKindsSheet.swift 'ForEach(ModuleKind.allCases, id: \.self)' 'ForEach([ModuleKind.streaming], id: \.self)'
plant "a sheet without the safety rules" Backroom/Views/Settings/ModuleKindsSheet.swift 'lines: ModuleKind.rules' 'lines: []'
plant "a sheet without what a kind can't do" Backroom/Views/Settings/ModuleKindsSheet.swift 'kind.help.does, kind.help.cannot' 'kind.help.does'
plant "a button that no longer opens the sheet" Backroom/Views/Settings/ModulesView.swift '.sheet(isPresented: $showIcons) { ModuleKindsSheet() }' ''
plant "a row icon drawn by hand" Backroom/Views/Settings/ModulesView.swift 'ForEach(kinds, id: \.self) { Image(icon: $0.help.icon) }' 'Image(icon: "radio")'
copy; rm $tmpdir/tree/Backroom/Views/Settings/ModuleKindsSheet.swift
AMR_GUARD_ROOT=$tmpdir/tree zsh scripts/module-help.sh >/dev/null 2>&1 && { print -r -- "FAIL module-help passed with the sheet missing"; fail=1 }
exit $fail
