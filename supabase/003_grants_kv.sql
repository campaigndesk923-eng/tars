-- Step 3: privileges the signed-in campaign login needs on the adapter tables and functions.
-- (Supabase projects created with "grant API access to new tables automatically" OFF need this.)
-- Least privilege: only the signed-in role, only what the app uses. Anonymous gets nothing. Safe to run twice.
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.kv to authenticated;
revoke all on table public.kv from anon;
grant execute on function public.kv_merge(text, jsonb) to authenticated;
grant execute on function public.kv_batch(jsonb)       to authenticated;
grant execute on function public.kv_backup(text)       to authenticated;
grant execute on function public.kv_clear()            to authenticated;
revoke execute on function public.kv_merge(text, jsonb) from anon;
revoke execute on function public.kv_batch(jsonb)       from anon;
revoke execute on function public.kv_backup(text)       from anon;
revoke execute on function public.kv_clear()            from anon;
