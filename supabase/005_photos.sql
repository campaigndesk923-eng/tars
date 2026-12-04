-- TARS step 5: member photos (private). Signed-in campaign account only; anonymous visitors get nothing.
-- Also includes 004 (cheap polling) so one paste does both. Safe to run twice.
create table if not exists photos (id text primary key, d text not null, updated_at timestamptz not null default now());
alter table photos enable row level security;
drop policy if exists photos_auth on photos;
create policy photos_auth on photos for all to authenticated using (true) with check (true);
grant select, insert, update, delete on photos to authenticated;
revoke all on photos from anon;
