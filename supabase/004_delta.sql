-- Step 4: cheap change feed so 20 devices do not each re-download every mark every 30 seconds.
-- Returns only marks whose client timestamp "u" is newer than the given value. Safe to run twice.
create or replace function kv_marks_since(since bigint)
returns table(path text, k text, v jsonb) language sql security invoker stable as $$
  select kv.path, e.key, e.value
  from kv, jsonb_each(kv.data) e
  where kv.path like 'tags/%' and e.key like 'm%'
    and (case when jsonb_typeof(e.value->'u')='number' then (e.value->>'u')::numeric else 0 end) > since;
$$;
grant execute on function public.kv_marks_since(bigint) to authenticated;
revoke execute on function public.kv_marks_since(bigint) from anon;
