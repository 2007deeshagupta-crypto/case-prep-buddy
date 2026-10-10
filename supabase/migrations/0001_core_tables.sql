-- 0001_core_tables.sql
-- First core tables for Case Buddy: industries, case_types, cases.

create table public.industries (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  created_at timestamptz not null default now()
);

create table public.case_types (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  created_at timestamptz not null default now()
);

create table public.cases (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  summary text,
  domain text not null default 'consulting'
    check (domain in ('consulting', 'finance')),
  difficulty text not null
    check (difficulty in ('easy', 'medium', 'hard')),
  case_type_id uuid references public.case_types(id),
  industry_id uuid references public.industries(id),
  opening_prompt text,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

create index cases_case_type_id_idx on public.cases(case_type_id);
create index cases_industry_id_idx on public.cases(industry_id);
create index cases_difficulty_idx on public.cases(difficulty);