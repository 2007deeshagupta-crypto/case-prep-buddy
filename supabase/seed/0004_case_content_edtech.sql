-- 0004_case_content_edtech.sql
-- Hidden content for: Installs Without Subscribers
-- Safe to re-run: clears this case's content first.

do $$
declare
  c uuid;
  s_clarify uuid;
  s_structure uuid;
  s_analysis uuid;
  s_quant uuid;
  s_recommend uuid;
begin
  select id into c from public.cases where slug = 'installs-without-subscribers';

  delete from public.case_answer_keys where case_id = c;
  delete from public.case_hints where case_id = c;
  delete from public.case_facts where case_id = c;
  delete from public.case_stages where case_id = c;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 1, 'clarify', 'Clarify the problem',
    'Answer only what is asked, using the facts table. If something is not listed, say it is the same as the competitor or that you do not have the data. Never invent a fact that changes the case.',
    null)
  returning id into s_clarify;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 2, 'structure', 'Build a structure',
    'Let the candidate present a structure without interrupting. A good structure splits revenue into paying students x price, and paying students into a funnel: installs, trial sign-ups, paid conversions. It should be MECE and tailored to a subscription app.',
    'Take a moment to structure your approach.')
  returning id into s_structure;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 3, 'analysis', 'Find the cause',
    'Reveal conversion rates only when the candidate asks about conversion or the funnel. Reveal the hidden cause only when they ask what happens during the trial. Use the hint ladder one step at a time if they are stuck.',
    'Price, marketing and sign-ups are the same as the competitor. Where would you look next?')
  returning id into s_analysis;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 4, 'quant', 'Size the revenue gap',
    'If the candidate has not uncovered the conversion rates, give them here. Let them calculate. Check the arithmetic against the answer key.',
    'This year both companies had 5 lakh trial sign-ups. The competitor converts 10 percent and the client converts 8 percent. Each student pays Rs 5,000. How big is the revenue gap, and what causes it?')
  returning id into s_quant;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 5, 'recommend', 'Recommend',
    'Ask for a short recommendation with risks and a next step.',
    'What would you recommend to the CEO?')
  returning id into s_recommend;

  insert into public.case_facts (case_id, stage_id, topic, fact, reveal_mode) values
    (c, s_clarify, 'business model', 'Yearly subscription at Rs 5,000 per student. Same price as the competitor.', 'on_ask'),
    (c, s_clarify, 'revenue and renewals', 'Revenue counts only new subscriptions in the year. Ignore renewals for this case.', 'on_ask'),
    (c, s_clarify, 'how students join', 'They install the app, start a free trial, then either pay or leave.', 'on_ask'),
    (c, s_clarify, 'competitor', 'Comparable: same subjects, same age group, same marketing channels.', 'on_ask'),
    (c, s_clarify, 'market growth', 'Yes. Trial sign-ups grew 25 percent for both companies.', 'on_ask'),
    (c, s_clarify, 'trial sign-ups', 'Last year each company had about 4 lakh. This year each has about 5 lakh.', 'on_ask'),
    (c, s_clarify, 'marketing and installs', 'Similar for both. Marketing is not the problem.', 'on_ask'),
    (c, s_clarify, 'trial cost', 'The longer trial with live doubt-solving costs about Rs 20 per trial user.', 'on_ask'),
    (c, s_clarify, 'margins', 'Contribution margin is 60 percent of revenue.', 'on_ask'),
    (c, s_clarify, 'goal and timeline', 'Grow revenue by about 25 percent (Rs 5 Cr) within 12 months.', 'on_ask'),
    (c, s_analysis, 'conversion', 'The competitor converts 10 percent in both years. The client converted 10 percent last year and 8 percent this year.', 'gated'),
    (c, s_analysis, 'hidden cause', 'This year the client cut its free trial from 14 days to 7 and moved live doubt-solving behind the paywall to save cost. The competitor kept the 14-day trial with live doubt-solving.', 'gated');

  insert into public.case_hints (case_id, stage_id, step, hint) values
    (c, s_analysis, 1, 'What happens to a student during the free trial?'),
    (c, s_analysis, 2, 'Compare how many trial users become paying students at each company.'),
    (c, s_analysis, 3, 'The client shortened its trial from 14 to 7 days and moved doubt-solving behind the paywall.');

  insert into public.case_answer_keys (case_id, stage_id, kind, content) values
    (c, s_structure, 'insight', '{"points": ["Revenue = number of paying students x price", "Paying students as a funnel: installs, trial sign-ups, paid conversions", "Price as a separate branch to check", "Internal factors (marketing, product, trial experience) vs external (market demand, competitor actions)", "Early hypothesis: the client converts fewer trial users into paying students than the competitor", "MECE and tailored to a subscription app"]}'),
    (c, s_quant, 'quant', '{"steps": ["Competitor: 5,00,000 x 10 percent = 50,000 students x Rs 5,000 = Rs 25 Cr", "Client: 5,00,000 x 8 percent = 40,000 students x Rs 5,000 = Rs 20 Cr", "Gap: 10,000 students x Rs 5,000 = Rs 5 Cr"], "answer": "Rs 5 Cr gap, caused by conversion of 8 percent vs 10 percent", "follow_up": "Last year the client had 4 lakh sign-ups at 10 percent = 40,000 students = Rs 20 Cr. This year sign-ups grew 25 percent but conversion fell, so students stayed at 40,000. The competitor kept 10 percent and went from 40,000 to 50,000.", "so_what": "A 2-point drop in conversion looks small, but it cancelled all of the client growth. Sign-ups and price were the same, so the whole gap comes from the trial experience."}'),
    (c, s_recommend, 'recommendation', '{"points": ["Restore the 14-day trial and bring back live doubt-solving during the trial", "Track trial activity (lessons completed, doubts asked) and nudge inactive students", "Getting conversion back to 10 percent recovers 10,000 students = Rs 5 Cr revenue, or Rs 3 Cr contribution at 60 percent margin", "Cost of longer trial: 5 lakh x Rs 20 = Rs 1 Cr. Net gain about Rs 2 Cr a year", "Risk: live sessions may be hard to scale at peak, and some trial users will not be serious buyers", "Next step: A/B test the restored trial on part of the traffic for a month before full rollout"]}'),
    (c, s_recommend, 'insight', '{"probes": ["Why did you choose to break revenue down this way?", "Which part of the funnel would you check first, and why?", "Price, marketing and sign-ups are the same as the competitor. Where would you look next?", "What does that number tell you?", "Would cutting the price fix this? Why or why not?", "What are the risks of your recommendation?"]}');
end $$;