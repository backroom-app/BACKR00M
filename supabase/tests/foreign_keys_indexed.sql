do $$
declare
  problems text[] := '{}';
  passed text[] := '{}';
  r record;
begin
  for r in
    select n.nspname || '.' || t.relname as tbl, c.conname,
           array_to_string(array(select a.attname from unnest(c.conkey) k join pg_attribute a
                                   on a.attrelid = c.conrelid and a.attnum = k), ', ') as cols
      from pg_constraint c
      join pg_class t on t.oid = c.conrelid
      join pg_namespace n on n.oid = t.relnamespace
     where c.contype = 'f' and n.nspname in ('public', 'social_private')
       and not exists (
         select 1 from pg_index i
          where i.indrelid = c.conrelid
            and (i.indkey::int2[])[0:cardinality(c.conkey) - 1] @> c.conkey
            and (i.indkey::int2[])[0:cardinality(c.conkey) - 1] <@ c.conkey
            and (i.indpred is null
                 or (cardinality(c.conkey) = 1 and pg_get_expr(i.indpred, i.indrelid) =
                     '(' || (select quote_ident(a.attname) from pg_attribute a
                              where a.attrelid = c.conrelid and a.attnum = c.conkey[1]) || ' IS NOT NULL)'))
       )
     order by 1, 2
  loop
    problems := array_append(problems, r.tbl || '(' || r.cols || ') for ' || r.conname);
  end loop;
  if cardinality(problems) > 0 then
    raise exception 'FAIL: % foreign key(s) with no index that starts with their columns, so deleting the row they point to scans the whole table: %',
      cardinality(problems), array_to_string(problems, ' || ');
  end if;
  passed := array_append(passed, 'every foreign key in public and social_private has an index that starts with its columns'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
