#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
gated=(sign-upload finish-upload sign-play lantern lantern-claim)
fail=0

problems() {
  local root=$1 name
  for name in $gated; do
    local index=$root/supabase/functions/$name/index.ts
    grep -q "guarded(incoming, \"$name\", gate," $index 2>/dev/null ||
      print -r -- "$name: index.ts must serve through guarded(incoming, \"$name\", gate, ...)"
    grep -q 'const gate = gateFromEnv(adminRpc);' $index 2>/dev/null ||
      print -r -- "$name: index.ts must build its gate with gateFromEnv(adminRpc)"
    grep -q "\"$name\"" $root/supabase/functions/_shared/attest-gate.ts ||
      print -r -- "$name: missing from the gate's Purpose list"
    grep -q "static let attestedFunctions: Set<String> = \[.*\"$name\"" $root/Backroom/Backend/Create/CreateService.swift ||
      print -r -- "$name: the app does not sign requests to it (CreateService.attestedFunctions)"
  done
  grep -q 'guarded(incoming, "sign-play", gate, (req) =>' $root/supabase/functions/sign-play/index.ts &&
    ! grep -q '}), sharedPlay)' $root/supabase/functions/sign-play/index.ts &&
    print -r -- "sign-play: share-link plays from the web must stay open (sharedPlay)"
  grep -q 'gated: CreateService.attestedFunctions' $root/Backroom/Backend/Support/AppAttest.swift ||
    print -r -- "AppAttest.headers must sign the functions CreateService lists"
  grep -q 'for (k, v) in await AppAttest.headers(path: path, body: req.httpBody)' $root/Backroom/Backend/Create/CreateService.swift ||
    print -r -- "CreateService.call must sign the exact body it sends (AppAttest.headers(path:body: req.httpBody))"
  grep -q 'mode === "off" || req.method === "OPTIONS"' $root/supabase/functions/_shared/attest-gate.ts ||
    print -r -- "the gate must do nothing while APP_ATTEST_MODE is off"
}

probe=$tmpdir/probe
reset() {
  rm -rf $probe; mkdir -p $probe/supabase/functions/_shared $probe/Backroom/Backend/Create
  for name in $gated; do cp -R supabase/functions/$name $probe/supabase/functions/; done
  cp supabase/functions/_shared/attest-gate.ts $probe/supabase/functions/_shared/
  mkdir -p $probe/Backroom/Backend/Support
  cp Backroom/Backend/Support/AppAttest.swift $probe/Backroom/Backend/Support/
  cp Backroom/Backend/Create/CreateService.swift $probe/Backroom/Backend/Create/
}
caught() {
  [[ -n $(problems $probe) ]] || { print -r -- "FAIL not caught: $1"; fail=1 }
}

reset
[[ -z $(problems $probe) ]] || { print -r -- "FAIL the real files are flagged:"; problems $probe; fail=1 }
for name in $gated; do
  reset; sed -i.bak "s/guarded(incoming, \"$name\", gate, /(/" $probe/supabase/functions/$name/index.ts; caught "$name served without the gate"
  reset; sed -i.bak "/static let attestedFunctions/s/\"$name\", //; /static let attestedFunctions/s/, \"$name\"\]/]/" $probe/Backroom/Backend/Create/CreateService.swift; caught "the app stopped signing $name"
done
reset; sed -i.bak 's/}), sharedPlay)/}))/' $probe/supabase/functions/sign-play/index.ts; caught "share-link plays need an app check"
reset; sed -i.bak 's/body: req.httpBody)/body: nil)/' $probe/Backroom/Backend/Create/CreateService.swift; caught "the app signs no body"
reset; sed -i.bak 's/mode === "off" || //' $probe/supabase/functions/_shared/attest-gate.ts; caught "the gate checks while off"
reset; sed -i.bak 's/gated: CreateService.attestedFunctions/gated: []/' $probe/Backroom/Backend/Support/AppAttest.swift; caught "the app signs nothing"

[[ $fail -eq 0 ]] && print -r -- "app-attest-gated: ok"
exit $fail
