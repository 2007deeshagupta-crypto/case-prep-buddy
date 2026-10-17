-- 0001_sample_cases.sql
-- Sample data for development. Safe to run more than once.

insert into public.industries (name) values
  ('Retail'),
  ('Healthcare'),
  ('Banking')
on conflict (name) do nothing;

insert into public.case_types (name, description) values
  ('Profitability', 'Why are profits falling, and how do we fix it?'),
  ('Market Entry', 'Should the client enter a new market, and how?'),
  ('Growth Strategy', 'How can the client grow revenue or market share?')
on conflict (name) do nothing;

insert into public.cases
  (slug, title, summary, domain, difficulty, case_type_id, industry_id, opening_prompt, is_published)
select
  'coffee-chain-profit-decline',
  'Coffee Chain Profit Decline',
  'A regional coffee chain has stable revenue but falling profits.',
  'consulting',
  'easy',
  (select id from public.case_types where name = 'Profitability'),
  (select id from public.industries where name = 'Retail'),
  'Our client is a regional coffee chain with 120 stores. Revenue has been stable for two years, but profits have fallen by 25%. The CEO wants to know why, and what to do about it.',
  true
on conflict (slug) do nothing;

insert into public.cases
  (slug, title, summary, domain, difficulty, case_type_id, industry_id, opening_prompt, is_published)
select
  'diagnostic-centre-market-entry',
  'Diagnostic Centre Market Entry',
  'A hospital group considers opening diagnostic centres in a new city.',
  'consulting',
  'medium',
  (select id from public.case_types where name = 'Market Entry'),
  (select id from public.industries where name = 'Healthcare'),
  'Our client is a hospital group that wants to open a chain of outpatient diagnostic centres in a new city. Should it enter this market, and if so, how?',
  true
on conflict (slug) do nothing;

insert into public.cases
  (slug, title, summary, domain, difficulty, case_type_id, industry_id, opening_prompt, is_published)
select
  'bank-sme-growth-draft',
  'Bank SME Growth (Draft)',
  'Draft case. Should stay hidden from the public.',
  'consulting',
  'hard',
  (select id from public.case_types where name = 'Growth Strategy'),
  (select id from public.industries where name = 'Banking'),
  'Draft only. Not ready for users.',
  false
on conflict (slug) do nothing;