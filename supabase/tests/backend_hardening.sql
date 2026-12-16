do $$
declare
  problems text[] := '{}';
  passed text[] := '{}';
  r record;
  v uuid := gen_random_uuid();
  w uuid := gen_random_uuid();
  n bigint;
begin
  for r in
    select n.nspname || '.' || p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')' as fn, p.proconfig
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'social_private') and p.prosecdef
  loop
    if not exists (select 1 from unnest(r.proconfig) c where c in ('search_path=""', 'search_path=')) then
      problems := array_append(problems, r.fn || ': SECURITY DEFINER search_path is not empty');
    end if;
  end loop;
  passed := array_append(passed, 'every SECURITY DEFINER function runs with an empty search_path'::text);

  for r in
    select distinct d.defaclobjtype::text as kind, a.grantee::regrole::text as who
    from pg_default_acl d
    cross join lateral aclexplode(d.defaclacl) a
    where d.defaclrole = 'postgres'::regrole
      and d.defaclnamespace = 'public'::regnamespace
      and a.grantee in ('anon'::regrole, 'authenticated'::regrole)
  loop
    problems := array_append(problems, 'default privileges: a new ' || r.kind || ' in public is granted to ' || r.who);
  end loop;
  passed := array_append(passed, 'a new table, sequence or function in public grants nothing to anon or authenticated until a migration says so'::text);

  for r in
    select schemaname || '.' || tablename || ' ' || policyname as pol,
           coalesce(qual, '') || ' ' || coalesce(with_check, '') as body
    from pg_policies where schemaname = 'public'
  loop
    if replace(r.body, '( SELECT auth.uid() AS uid)', '') ~ 'auth\.(uid|jwt|role)\(\)' then
      problems := array_append(problems, r.pol || ': calls auth.uid() per row; wrap it as (select auth.uid())');
    end if;
  end loop;
  passed := array_append(passed, 'no policy re-runs auth.uid() for every row'::text);

  insert into auth.users (id) values (v), (w);
  insert into public.drops (owner, title) values (v, 'mine'), (w, 'theirs');
  insert into public.plays (user_id, title, artist, seconds, played_at) values (v, 'a', 'b', 30, now()), (w, 'c', 'd', 30, now());
  execute 'set local role authenticated';
  perform set_config('request.jwt.claims', json_build_object('sub', v, 'role', 'authenticated')::text, true);
  select count(*) into n from public.drops;
  if n <> 1 then problems := array_append(problems, 'drops: a user sees ' || n || ' drops, not only their own'); end if;
  select count(*) into n from public.plays;
  if n <> 1 then problems := array_append(problems, 'plays: a user sees ' || n || ' plays, not only their own'); end if;
  begin
    insert into public.drops (owner, title) values (w, 'forged');
    problems := array_append(problems, 'drops: a user made a drop for someone else');
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'rewritten policies still limit drops and plays to their owner'::text);

  if cardinality(problems) > 0 then
    raise exception 'FAIL: % problem(s): %', cardinality(problems), array_to_string(problems, ' || ');
  end if;
  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
