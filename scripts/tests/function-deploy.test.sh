#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
open=(apple-notifications sign-play stripe-webhook send-push purge-removed scrobble)
fail=0

problems() {
  local root=$1 config=$1/supabase/config.toml
  if [[ ! -f $config ]]; then
    print -r -- "supabase/config.toml is missing, so a plain deploy turns JWT checking on for every function"
    return
  fi
  grep -qE '^project_id[[:space:]]*=[[:space:]]*"[A-Za-z0-9_.-]+"' $config || print -r -- "supabase/config.toml has no project_id"
  local lines=$(awk '
    /^[[:space:]]*\[/ { section = $0; gsub(/[[:space:]]/, "", section); next }
    section ~ /^\[functions\.[A-Za-z0-9_-]+\]$/ && /^[[:space:]]*verify_jwt[[:space:]]*=/ {
      value = $0; sub(/^[^=]*=[[:space:]]*/, "", value); sub(/[[:space:]]*(#.*)?$/, "", value)
      print substr(section, 12, length(section) - 12) " " value
    }' $config)
  local name want got
  for dir in $root/supabase/functions/*(/N); do
    name=${dir:t}
    [[ -f $dir/index.ts ]] || continue
    want=true
    (( ${open[(Ie)$name]} )) && want=false
    got=(${(f)"$(print -r -- "$lines" | awk -v n=$name '$1 == n { print $2 }')"})
    if (( ${#got} != 1 )); then
      print -r -- "$name: supabase/config.toml needs exactly one verify_jwt = $want line under [functions.$name]"
    elif [[ $got[1] != $want ]]; then
      print -r -- "$name: verify_jwt is $got[1], must be $want"
    fi
  done
  for name in ${(f)"$(print -r -- "$lines" | awk 'NF { print $1 }')"}; do
    [[ -f $root/supabase/functions/$name/index.ts ]] || print -r -- "$name: listed in supabase/config.toml but has no function folder"
  done
  local reads=$(cd $root && grep -rnE 'Deno\.(readTextFile|readFile|open|readDir)(Sync)?\(' supabase/functions --include='*.ts' 2>/dev/null | grep -v '\.test\.ts:')
  [[ -z $reads ]] || print -r -- "function code reads files at run time; a deploy uploads only what the code imports: $reads"
}

found=$(problems .)
[[ -z $found ]] || { print -r -- "FAIL deploy settings:"; print -r -- "$found"; fail=1 }

probe=$tmpdir/probe
reset() {
  rm -rf $probe
  mkdir -p $probe/supabase
  cp -R supabase/functions $probe/supabase/functions
  cp supabase/config.toml $probe/supabase/config.toml 2>/dev/null || cat > $probe/supabase/config.toml <<EOF
project_id = "probe"
$(for d in supabase/functions/*(/N); do [[ -f $d/index.ts ]] || continue; print -r -- "[functions.${d:t}]"; (( ${open[(Ie)${d:t}]} )) && print -r -- "verify_jwt = false" || print -r -- "verify_jwt = true"; done)
EOF
}
caught() {
  local what=$1
  [[ -n $(problems $probe) ]] || { print -r -- "FAIL not caught: $what"; fail=1 }
}

reset
[[ -z $(problems $probe) ]] || { print -r -- "FAIL a good probe was flagged:"; problems $probe; fail=1 }
reset; rm $probe/supabase/config.toml; caught "no config.toml"
reset; sed -i.bak '/^project_id/d' $probe/supabase/config.toml; caught "no project_id"
for name in $open; do
  reset; awk -v s="[functions.$name]" '$0 == s { skip = 1; print; next } /^\[/ { skip = 0 } !(skip && /verify_jwt/)' $probe/supabase/config.toml > $tmpdir/c && mv $tmpdir/c $probe/supabase/config.toml; caught "$name lost its verify_jwt line"
  reset; awk -v s="[functions.$name]" '$0 == s { on = 1; print; next } /^\[/ { on = 0 } on && /verify_jwt/ { print "verify_jwt = true"; next } { print }' $probe/supabase/config.toml > $tmpdir/c && mv $tmpdir/c $probe/supabase/config.toml; caught "$name turned JWT checking back on"
done
reset; awk '$0 == "[functions.lantern]" { on = 1; print; next } /^\[/ { on = 0 } on && /verify_jwt/ { print "verify_jwt = false"; next } { print }' $probe/supabase/config.toml > $tmpdir/c && mv $tmpdir/c $probe/supabase/config.toml; caught "lantern with JWT checking off"
reset; mkdir -p $probe/supabase/functions/new-thing; print -r -- 'Deno.serve(() => new Response("ok"));' > $probe/supabase/functions/new-thing/index.ts; caught "a new function with no line"
reset; print -r -- '[functions.gone]' >> $probe/supabase/config.toml; print -r -- 'verify_jwt = true' >> $probe/supabase/config.toml; caught "a listed function with no folder"
reset; print -r -- 'export const k = await Deno.readTextFile(new URL("./k.pub", import.meta.url));' > $probe/supabase/functions/_shared/reads.ts; caught "a file read at run time"

[[ $fail -eq 0 ]] && print -r -- "function-deploy: ok"
exit $fail
