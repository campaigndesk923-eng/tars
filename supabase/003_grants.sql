-- TARS on Supabase, step 3: privileges for the signed-in campaign account only.
-- Needed because "Grant API access to new tables automatically" was left off (on purpose).
-- Anonymous visitors get nothing. Safe to run twice.
grant usage on schema public to authenticated;
grant select, insert, update, delete on kv, members, marks, settings, audit to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on function kv_merge(text, jsonb), kv_batch(jsonb), kv_backup(text), kv_clear(), save_mark(jsonb) to authenticated;
revoke all on kv, members, marks, settings, audit from anon;
