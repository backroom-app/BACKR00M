-- Backend hardening (Dec 16, claude/r6-backend-security). Test: supabase/tests/backend_hardening.sql.
-- Safe to run more than once: every step checks or leaves alone what is already done.

-- 1. user_bytes was the one SECURITY DEFINER function still resolving names through public.
--    Its body already names public.tracks in full, so an empty search_path changes nothing it reads.
do $$
begin
  if to_regprocedure('public.user_bytes(uuid)') is not null then
    alter function public.user_bytes(uuid) set search_path = '';
  end if;
end $$;

-- 2. A table, sequence or function a later migration creates in public gets no rights for
--    signed-in or signed-out users until that migration grants them on purpose. Before this,
--    every new table was readable and writable by any signed-in user the moment it existed,
--    held back only by remembering to enable row level security.
alter default privileges for role postgres in schema public revoke all on tables from anon, authenticated;
alter default privileges for role postgres in schema public revoke all on sequences from anon, authenticated;
alter default privileges for role postgres in schema public revoke all on functions from public, anon, authenticated;

-- 3. Row level security policies called auth.uid() once per row (Supabase advisor
--    auth_rls_initplan, 23 policies live). Wrapped as (select auth.uid()) it runs once per
--    query. Same rows allowed, same rows refused; rewritten from each policy's own text so a
--    policy that differs on the live project is rewritten from what is there.
do $$
declare
  r record;
  keep constant text := '( SELECT auth.uid() AS uid)';
  q text;
  c text;
  sql text;
begin
  for r in
    select p.polname, cl.relname,
           pg_get_expr(p.polqual, p.polrelid) as qual,
           pg_get_expr(p.polwithcheck, p.polrelid) as chk
    from pg_policy p
    join pg_class cl on cl.oid = p.polrelid
    join pg_namespace n on n.oid = cl.relnamespace
    where n.nspname = 'public'
  loop
    q := regexp_replace(replace(r.qual, keep, chr(1)), 'auth\.uid\(\)', '(select auth.uid())', 'g');
    c := regexp_replace(replace(r.chk, keep, chr(1)), 'auth\.uid\(\)', '(select auth.uid())', 'g');
    q := replace(q, chr(1), keep);
    c := replace(c, chr(1), keep);
    if q is distinct from r.qual or c is distinct from r.chk then
      sql := format('alter policy %I on public.%I', r.polname, r.relname);
      if r.qual is not null then sql := sql || format(' using (%s)', q); end if;
      if r.chk is not null then sql := sql || format(' with check (%s)', c); end if;
      execute sql;
    end if;
  end loop;
end $$;
