#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
root=$PWD
bin=
for d in "$(pg_config --bindir 2>/dev/null)" /usr/lib/postgresql/*/bin /opt/homebrew/opt/postgresql@*/bin /usr/local/opt/postgresql@*/bin /opt/homebrew/bin /usr/local/bin /Applications/Postgres.app/Contents/Versions/latest/bin; do
  [ -n "$d" ] && [ -x "$d/initdb" ] && [ -x "$d/pg_ctl" ] && [ -x "$d/psql" ] && { bin=$d; break; }
done
[ -n "$bin" ] || { scripts/skip-step.sh "supabase rules: skipped, no local Postgres (initdb, pg_ctl, psql) found"; exit; }
as=
if [ "$(id -u)" = 0 ]; then
  id postgres >/dev/null 2>&1 && command -v runuser >/dev/null 2>&1 || { scripts/skip-step.sh "supabase rules: skipped, running as root with no postgres user"; exit; }
  as="runuser -u postgres --"
fi
tmpdir=$(mktemp -d) || exit 1
trap '$as "$bin/pg_ctl" -D "$tmpdir/db" -m immediate stop >/dev/null 2>&1; rm -rf "$tmpdir"' EXIT
chmod 755 "$tmpdir"
[ -n "$as" ] && chown postgres "$tmpdir"
$as "$bin/initdb" -D "$tmpdir/db" -A trust -U postgres --no-sync >"$tmpdir/initdb.log" 2>&1 || { cat "$tmpdir/initdb.log"; exit 1; }
$as "$bin/pg_ctl" -D "$tmpdir/db" -o "-k $tmpdir -c listen_addresses= -F" -w -l "$tmpdir/server.log" start >/dev/null || { cat "$tmpdir/server.log"; exit 1; }
psql="$bin/psql -h $tmpdir -U postgres -d postgres -X -q -v ON_ERROR_STOP=1"
$psql -f "$root/scripts/supabase-local-stub.sql" >/dev/null || exit 1
for m in "$root"/supabase/migrations/*.sql; do
  out=$($psql -f "$m" 2>&1) || { echo "supabase rules: migration $(basename "$m") fails:"; echo "$out" | grep -m5 -A2 ERROR; exit 1; }
done
fail=0
tests=$*
[ -n "$tests" ] || tests=$(ls "$root"/supabase/tests/*.sql)
for t in $tests; do
  out=$($bin/psql -h "$tmpdir" -U postgres -d postgres -X -q -c "begin" -f "$t" -c "rollback" 2>&1)
  if echo "$out" | grep -q "ALL PASSED"; then
    echo "pass $(basename "$t")"
  else
    echo "FAIL $(basename "$t"):"; echo "$out" | grep -E "ERROR|FAIL|CONTEXT" | head -6
    fail=1
  fi
done
exit $fail
