-- 0002_enable_rls.sql
-- Turn on Row Level Security and allow public read-only access
-- to reference data and published cases. No public writes.

alter table public.industries enable row level security;
alter table public.case_types enable row level security;
alter table public.cases enable row level security;

create policy "Public can read industries"
  on public.industries
  for select
  to anon, authenticated
  using (true);

create policy "Public can read case types"
  on public.case_types
  for select
  to anon, authenticated
  using (true);

create policy "Public can read published cases"
  on public.cases
  for select
  to anon, authenticated
  using (is_published = true);