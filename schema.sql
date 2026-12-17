-- Günlük planlar — Supabase schema
-- Run this once in: Supabase dashboard -> SQL Editor -> New query -> Run

-- One row per day, holding that day's whole grid as JSON.
create table if not exists public.days (
  user_id    uuid        not null references auth.users(id) on delete cascade,
  date       date        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, date)
);

-- Small key/value store: the task pool and the pinned routine.
create table if not exists public.meta (
  user_id    uuid        not null references auth.users(id) on delete cascade,
  key        text        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);

-- Row level security: every row is readable and writable only by its owner.
alter table public.days enable row level security;
alter table public.meta enable row level security;

drop policy if exists "own days" on public.days;
create policy "own days" on public.days
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "own meta" on public.meta;
create policy "own meta" on public.meta
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- NOT YET CREATED. Run this later when you want the analysis view.
-- Handy view for analysis: one row per planned block, with a real start time.
-- An AI agent (or you, in the SQL editor) can read this directly.
create or replace view public.planned_blocks as
select
  d.user_id,
  d.date,
  (h.hour)::int                                   as hour,
  b.ord                                           as block_order,
  (b.item->>'text')                               as task,
  coalesce((b.item->>'min')::int, 60)             as minutes,
  (b.item->>'state')                              as status,       -- done / part / miss / null
  coalesce((b.item->>'pin')::boolean, false)      as pinned,
  (b.item->>'carry')                              as carried_from, -- part / miss / null
  (b.item->>'note')                               as note,
  make_time(
    (h.hour)::int,
    least(59, coalesce(sum(coalesce((b2.item->>'min')::int,60))
              filter (where b2.ord < b.ord), 0))::int,
    0
  )                                               as starts_at
from public.days d
cross join lateral jsonb_each(d.data->'rows') as h(hour, blocks)
cross join lateral jsonb_array_elements(h.blocks) with ordinality as b(item, ord)
left join lateral jsonb_array_elements(h.blocks) with ordinality as b2(item, ord) on true
where coalesce(b.item->>'text', '') <> ''
group by d.user_id, d.date, h.hour, b.ord, b.item;
