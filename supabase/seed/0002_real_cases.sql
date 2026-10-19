-- 0002_real_cases.sql
-- First three real cases (candidate-visible fields only).
-- Safe to run more than once.

insert into public.industries (name) values
  ('Food & Beverage'),
  ('EdTech'),
  ('Financial Services')
on conflict (name) do nothing;

insert into public.cases
  (slug, title, summary, domain, difficulty, case_type_id, industry_id, opening_prompt, is_published)
select
  'the-lane-of-eight-cafes',
  'The Lane of Eight Cafés',
  'A Pune café earns about half the profit of its seven similar neighbours. Find out why.',
  'consulting',
  'medium',
  (select id from public.case_types where name = 'Profitability'),
  (select id from public.industries where name = 'Food & Beverage'),
  'Our client owns a café on a popular street in Pune. There are eight similar cafés on this street. The client''s profit is only about half of what the others earn. The owner wants to know why and what to do about it. How would you start?',
  true
on conflict (slug) do nothing;

insert into public.cases
  (slug, title, summary, domain, difficulty, case_type_id, industry_id, opening_prompt, is_published)
select
  'installs-without-subscribers',
  'Installs Without Subscribers',
  'A maths-learning app''s revenue is flat while its closest rival grows 25%.',
  'consulting',
  'medium',
  (select id from public.case_types where name = 'Growth Strategy'),
  (select id from public.industries where name = 'EdTech'),
  'Our client is Ankur Learning, a subscription app that teaches maths to Class 9 and 10 students. Last year its revenue was ₹20 Cr. This year it is still ₹20 Cr. Its closest competitor grew from ₹20 Cr to ₹25 Cr. The CEO wants to know why Ankur isn''t growing and how to fix it. How would you start?',
  true
on conflict (slug) do nothing;

insert into public.cases
  (slug, title, summary, domain, difficulty, case_type_id, industry_id, opening_prompt, is_published)
select
  'level-up-cards',
  'Level Up Cards',
  'A financial services company wants to launch a product for gamers in India.',
  'consulting',
  'medium',
  (select id from public.case_types where name = 'Market Entry'),
  (select id from public.industries where name = 'Financial Services'),
  'Our client is a financial services company. They want to launch a financial product aimed at gamers in India. How would you go about this?',
  true
on conflict (slug) do nothing;