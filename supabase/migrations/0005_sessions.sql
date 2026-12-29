-- 0005_sessions.sql
-- Practice sessions, messages and per-stage timing.
-- Each user can only see and change their own data.

create table public.practice_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  case_id uuid not null references public.cases(id),
  mode text not null default 'interviewer'
    check (mode in ('interviewer', 'coach', 'live')),
  status text not null default 'in_progress'
    check (status in ('in_progress', 'completed', 'abandoned')),
  current_stage_id uuid references public.case_stages(id),
  hint_step int not null default 0,
  revealed_fact_ids uuid[] not null default '{}',
  target_seconds int,
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  total_seconds int
);

create table public.session_messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.practice_sessions(id) on delete cascade,
  role text not null check (role in ('interviewer', 'candidate', 'system')),
  content text not null,
  stage_id uuid references public.case_stages(id),
  created_at timestamptz not null default now()
);

create table public.session_stage_times (
  session_id uuid not null references public.practice_sessions(id) on delete cascade,
  stage_id uuid not null references public.case_stages(id),
  seconds int not null default 0,
  primary key (session_id, stage_id)
);

create index practice_sessions_user_id_idx on public.practice_sessions(user_id);
create index session_messages_session_id_idx on public.session_messages(session_id);

alter table public.practice_sessions enable row level security;
alter table public.session_messages enable row level security;
alter table public.session_stage_times enable row level security;

-- Sessions: own rows only
create policy "Users read own sessions"
  on public.practice_sessions for select to authenticated
  using (auth.uid() = user_id);

create policy "Users create own sessions"
  on public.practice_sessions for insert to authenticated
  with check (auth.uid() = user_id);

create policy "Users update own sessions"
  on public.practice_sessions for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Messages: only inside the user's own sessions
create policy "Users read own messages"
  on public.session_messages for select to authenticated
  using (exists (
    select 1 from public.practice_sessions s
    where s.id = session_id and s.user_id = auth.uid()
  ));

create policy "Users add own messages"
  on public.session_messages for insert to authenticated
  with check (exists (
    select 1 from public.practice_sessions s
    where s.id = session_id and s.user_id = auth.uid()
  ));

-- Stage times: only inside the user's own sessions
create policy "Users read own stage times"
  on public.session_stage_times for select to authenticated
  using (exists (
    select 1 from public.practice_sessions s
    where s.id = session_id and s.user_id = auth.uid()
  ));

create policy "Users write own stage times"
  on public.session_stage_times for insert to authenticated
  with check (exists (
    select 1 from public.practice_sessions s
    where s.id = session_id and s.user_id = auth.uid()
  ));

create policy "Users update own stage times"
  on public.session_stage_times for update to authenticated
  using (exists (
    select 1 from public.practice_sessions s
    where s.id = session_id and s.user_id = auth.uid()
  ));