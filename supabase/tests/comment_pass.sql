do $$
declare
  a uuid := gen_random_uuid();
  l uuid := gen_random_uuid();
  m uuid := gen_random_uuid();
  u uuid;
  s uuid;
  c uuid;
  i integer;
  ent record;
  st record;
  n bigint;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated', now() from unnest(array[a, l, m]) x;
  perform public.set_grant(l, 'lifetime', null, null);
  insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment, last_transaction_id, expires_at)
    values ('pass_' || m, m, 'backroom.lantern.month', 'pro', 'Production', 'pass_' || m, now() + interval '3 days');
  perform public.recompute_entitlement(m);

  foreach u in array array[a, l, m] loop
    for i in 1..21 loop
      insert into public.songs (title, artist) values ('Pass ' || i, 'Artist') returning id into s;
      insert into public.comments (song_id, author_id, client_key, body) values (s, u, gen_random_uuid(), 'words ' || i) returning id into c;
      perform public.decide_comment(c, 'publish', i <> 21 or u <> a, null);
      if u = a and i = 19 then
        select count(*) into n from public.pro_passes where user_id = a;
        if n <> 0 then raise exception 'FAIL: a pass came before 20 rewarded songs'; end if;
      end if;
    end loop;
  end loop;
  passed := array_append(passed, 'no pass before 20 rewarded songs'::text);

  select * into ent from public.entitlements where user_id = a;
  if ent.source is distinct from 'grant' or ent.plan <> 'pro' or ent.pro_until < now() + interval '6 days' then
    raise exception 'FAIL: the comment pass wrote %, not a 7-day pro grant', row_to_json(ent);
  end if;
  select count(*) into n from public.pro_passes where user_id = a;
  if n <> 1 then raise exception 'FAIL: % comment passes for one user', n; end if;
  passed := array_append(passed, 'the comment pass is a grant with a 7-day end'::text);

  perform public.recompute_entitlement(a);
  select * into st from public.lantern_state(a);
  select * into ent from public.entitlements where user_id = a;
  if st.tier <> 'pro' or ent.source is distinct from 'grant' or ent.pro_until < now() + interval '6 days' then
    raise exception 'FAIL: recompute_entitlement overwrote the comment pass: % %', row_to_json(st), row_to_json(ent);
  end if;
  passed := array_append(passed, 'Lantern''s recompute leaves the comment pass alone'::text);

  select * into st from public.lantern_state(l);
  if st.tier <> 'lifetime' then raise exception 'FAIL: a comment pass lowered a lifetime grant to %', st.tier; end if;
  passed := array_append(passed, 'a comment pass never lowers lifetime'::text);

  select * into ent from public.entitlements where user_id = m;
  if ent.pro_until < now() + interval '6 days' or ent.source is distinct from 'grant' then
    raise exception 'FAIL: a comment pass over a plan ending in 3 days left %', row_to_json(ent);
  end if;
  update public.apple_transactions set revoked_at = now() where user_id = m;
  perform public.recompute_entitlement(m);
  select * into ent from public.entitlements where user_id = m;
  if ent.pro_until > now() + interval '8 days' or ent.source is distinct from 'grant' or ent.plan <> 'pro' then
    raise exception 'FAIL: a refund next to a comment pass left %', row_to_json(ent);
  end if;
  passed := array_append(passed, 'a comment pass over a paid plan keeps only its own 7 days'::text);

  insert into public.songs (title, artist) values ('Pass more', 'Artist') returning id into s;
  insert into public.comments (song_id, author_id, client_key, body) values (s, a, gen_random_uuid(), 'more') returning id into c;
  select pro_until into ent from public.entitlements where user_id = a;
  perform public.decide_comment(c, 'publish', true, null);
  if (select pro_until from public.entitlements where user_id = a) <> ent.pro_until then
    raise exception 'FAIL: a second pass was given';
  end if;
  passed := array_append(passed, 'one comment pass per account'::text);

  select count(*) into n from information_schema.tables
   where (table_schema, table_name) in (('public', 'song_comments'), ('public', 'song_comment_reactions'), ('public', 'recording_notes'),
                                        ('public', 'recording_note_votes'), ('public', 'pro_pass_songs'), ('social_private', 'comment_posts'));
  if n <> 0 then raise exception 'FAIL: % of the Dec 2 comment tables are still there', n; end if;
  select count(*) into n from information_schema.columns
   where table_schema = 'public' and table_name = 'reports' and column_name in ('comment_id', 'note_id', 'reported_words');
  if n <> 0 then raise exception 'FAIL: reports still has % Dec 2 comment columns', n; end if;
  passed := array_append(passed, 'the Dec 2 comment tables and report columns are gone'::text);

  raise notice 'ALL PASSED (%): %', cardinality(passed), array_to_string(passed, '; ');
end $$;
