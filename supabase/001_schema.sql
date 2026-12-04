-- TARS on Supabase (Postgres). Run once in Supabase > SQL Editor. Versioned: 001.
create table if not exists members (
  idx         integer primary key,            -- stable position, same as today's list index
  member_id   text,                           -- club member id from the file
  name        text not null,
  area        text,
  phone       text,
  email       text,
  known       boolean not null default false, -- in the candidate's contacts
  history     smallint not null default 0,
  votes       text    not null default '',    -- e.g. PPO = 2022,2024,2025
  updated_at  timestamptz not null default now()
);
create unique index if not exists members_member_id_uq on members(member_id) where member_id is not null and member_id <> '';

create table if not exists marks (            -- one row per member: simultaneous users never collide
  idx         integer primary key references members(idx) on delete cascade,
  stance      smallint check (stance between 0 and 5),
  called_on   date, messaged_on date, nudged_on date, reminded_on date,
  voted       boolean not null default false,
  dnc         boolean not null default false,
  skipped     boolean not null default false,
  note        text check (char_length(note) <= 500),
  issue       text,
  u           bigint not null default 0,      -- client timestamp: newest write wins
  updated_at  timestamptz not null default now()
);

create table if not exists settings (key text primary key, value jsonb not null, updated_at timestamptz not null default now());

create table if not exists audit (id bigserial primary key, at timestamptz not null default now(), who text, action text, detail jsonb);

-- Idempotent, conflict-safe save: only apply if the incoming write is newer.
create or replace function save_mark(p jsonb) returns void language plpgsql security invoker as $$
begin
  insert into marks(idx,stance,called_on,messaged_on,nudged_on,reminded_on,voted,dnc,skipped,note,issue,u)
  values ((p->>'idx')::int,(p->>'stance')::smallint,(p->>'called_on')::date,(p->>'messaged_on')::date,(p->>'nudged_on')::date,(p->>'reminded_on')::date,
          coalesce((p->>'voted')::boolean,false),coalesce((p->>'dnc')::boolean,false),coalesce((p->>'skipped')::boolean,false),p->>'note',p->>'issue',coalesce((p->>'u')::bigint,0))
  on conflict (idx) do update set stance=excluded.stance,called_on=excluded.called_on,messaged_on=excluded.messaged_on,nudged_on=excluded.nudged_on,
     reminded_on=excluded.reminded_on,voted=excluded.voted,dnc=excluded.dnc,skipped=excluded.skipped,note=excluded.note,issue=excluded.issue,u=excluded.u,updated_at=now()
  where marks.u <= excluded.u;
end $$;

-- Least privilege: nobody anonymous. Only the signed-in campaign account can read or write.
alter table members  enable row level security;
alter table marks    enable row level security;
alter table settings enable row level security;
alter table audit    enable row level security;
create policy members_auth  on members  for all to authenticated using (true) with check (true);
create policy marks_auth    on marks    for all to authenticated using (true) with check (true);
create policy settings_auth on settings for all to authenticated using (true) with check (true);
create policy audit_ins     on audit    for insert to authenticated with check (true);
create policy audit_sel     on audit    for select to authenticated using (true);
revoke all on members, marks, settings, audit from anon;
-- Live updates for the screens:
alter publication supabase_realtime add table marks;
