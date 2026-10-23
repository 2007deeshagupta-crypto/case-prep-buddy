-- 0004_case_content.sql
-- Hidden case content. RLS is ON and there are NO policies,
-- so the public key can read nothing. Only server code with the
-- secret (service role) key can access these tables.

create table public.case_stages (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.cases(id) on delete cascade,
  position int not null,
  stage_type text not null
    check (stage_type in ('clarify', 'structure', 'analysis', 'quant', 'brainstorm', 'recommend')),
  title text not null,
  interviewer_instructions text,
  candidate_question text,
  unique (case_id, position)
);

create table public.case_facts (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.cases(id) on delete cascade,
  stage_id uuid references public.case_stages(id) on delete set null,
  topic text not null,
  fact text not null,
  reveal_mode text not null default 'on_ask'
    check (reveal_mode in ('on_ask', 'gated'))
);

create table public.case_hints (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.cases(id) on delete cascade,
  stage_id uuid references public.case_stages(id) on delete cascade,
  step int not null,
  hint text not null,
  unique (stage_id, step)
);

create table public.case_answer_keys (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.cases(id) on delete cascade,
  stage_id uuid references public.case_stages(id) on delete set null,
  kind text not null
    check (kind in ('quant', 'insight', 'recommendation', 'mistake', 'terminology')),
  content jsonb not null
);

create index case_stages_case_id_idx on public.case_stages(case_id);
create index case_facts_case_id_idx on public.case_facts(case_id);
create index case_hints_case_id_idx on public.case_hints(case_id);
create index case_answer_keys_case_id_idx on public.case_answer_keys(case_id);

alter table public.case_stages enable row level security;
alter table public.case_facts enable row level security;
alter table public.case_hints enable row level security;
alter table public.case_answer_keys enable row level security;