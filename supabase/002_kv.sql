-- TARS on Supabase, step 2 (adapter tables). Run once in SQL Editor after 001. Safe to run twice.
create table if not exists kv (
  path text primary key,                 -- e.g. list/c0, tags/c3, settings/main, bk/2026-12-05/list/c0
  data jsonb not null default '{}',
  updated_at timestamptz not null default now()
);
alter table kv enable row level security;
drop policy if exists kv_auth on kv;
create policy kv_auth on kv for all to authenticated using (true) with check (true);
revoke all on kv from anon;

-- Merge keys into one document in a single atomic statement: two people saving different members at once never overwrite each other.
create or replace function kv_merge(p text, d jsonb) returns void language sql security invoker as $$
  insert into kv(path,data) values (p,d)
  on conflict (path) do update set data = kv.data || excluded.data, updated_at = now();
$$;

create or replace function kv_batch(ops jsonb) returns void language plpgsql security invoker as $$
declare o jsonb;
begin
  for o in select * from jsonb_array_elements(ops) loop
    if o->>'op' = 'del' then delete from kv where path = o->>'path';
    elsif o->>'op' = 'update' then perform kv_merge(o->>'path', coalesce(o->'data','{}'::jsonb));
    else insert into kv(path,data) values (o->>'path', coalesce(o->'data','{}'::jsonb))
         on conflict (path) do update set data = excluded.data, updated_at = now();
    end if;
  end loop;
end $$;

-- Daily safety copy kept inside the database (also download a backup file from Setup).
create or replace function kv_backup(label text) returns integer language plpgsql security invoker as $$
declare n integer;
begin
  delete from kv where path like 'bk/' || label || '/%';
  insert into kv(path,data) select 'bk/' || label || '/' || path, data from kv where path not like 'bk/%';
  get diagnostics n = row_count;
  delete from kv where path like 'bk/%' and path < 'bk/' || to_char(now() - interval '14 days','YYYY-MM-DD');
  return n;
end $$;

create or replace function kv_clear() returns void language sql security invoker as $$
  delete from kv where path not like 'bk/%';
$$;
