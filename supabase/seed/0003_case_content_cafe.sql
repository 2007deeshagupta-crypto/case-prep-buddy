-- 0003_case_content_cafe.sql
-- Hidden content for: The Lane of Eight Cafés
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
  select id into c from public.cases where slug = 'the-lane-of-eight-cafes';

  delete from public.case_answer_keys where case_id = c;
  delete from public.case_hints where case_id = c;
  delete from public.case_facts where case_id = c;
  delete from public.case_stages where case_id = c;

  -- Stages
  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 1, 'clarify', 'Clarify the problem',
    'Answer only what is asked, using the facts table. If something is not listed, say it is the same as competitors or that you do not have the data. Never invent a fact that changes the case.',
    null)
  returning id into s_clarify;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 2, 'structure', 'Build a structure',
    'Let the candidate present a structure without interrupting. A good structure splits profit into revenue and costs, revenue into customers x average bill, and costs into fixed and variable. It should be MECE and tailored to a cafe.',
    'Take a moment to structure your approach.')
  returning id into s_structure;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 3, 'analysis', 'Find the cause',
    'Reveal the hidden cause only when the candidate asks about the customer journey, the evening rush, or how orders and billing work. Use the hint ladder one step at a time if they are stuck.',
    'Everything you have checked is the same as competitors. Where would you look next?')
  returning id into s_analysis;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 4, 'quant', 'Size the lost revenue',
    'Give the numbers in the question. Let the candidate calculate. Check the arithmetic against the answer key.',
    'At peak, the client''s counter serves one customer every 90 seconds. Competitors serve 60 customers an hour. Peak is 4 hours a day and the average bill is Rs 250. How much revenue does the client lose per day?')
  returning id into s_quant;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 5, 'recommend', 'Recommend',
    'Ask for a short recommendation with risks and a next step.',
    'What would you recommend to the owner?')
  returning id into s_recommend;

  -- Facts (reveal only if asked)
  insert into public.case_facts (case_id, stage_id, topic, fact, reveal_mode) values
    (c, s_clarify, 'ownership', 'Standalone cafe, not a chain.', 'on_ask'),
    (c, s_clarify, 'duration', 'Profit has been low since opening, about 2 years, roughly half of competitors.', 'on_ask'),
    (c, s_clarify, 'customers', 'Students and young professionals who want good coffee and a place to sit.', 'on_ask'),
    (c, s_clarify, 'other revenue', 'None. Dine-in only.', 'on_ask'),
    (c, s_clarify, 'average bill', 'Rs 250, same as competitors.', 'on_ask'),
    (c, s_clarify, 'customers per day', 'Client serves about 360 a day. Competitors serve about 440.', 'on_ask'),
    (c, s_clarify, 'daily revenue', 'Competitors earn about Rs 1.1 lakh a day. The client earns about Rs 90,000.', 'on_ask'),
    (c, s_clarify, 'profit', 'Competitors earn about Rs 24,000 a day. The client earns about Rs 12,000.', 'on_ask'),
    (c, s_clarify, 'prices menu promotions', 'Same as competitors.', 'on_ask'),
    (c, s_clarify, 'opening hours', 'Same as competitors, 9 am to 11 pm.', 'on_ask'),
    (c, s_clarify, 'location and seating', 'Same street, same size, same number of seats.', 'on_ask'),
    (c, s_clarify, 'costs', 'Ingredients are about 40 percent of revenue. Fixed costs (rent, staff, utilities) are about Rs 42,000 a day, same as competitors.', 'on_ask'),
    (c, s_clarify, 'footfall', 'Same for everyone. Many people want to come in during the evening rush.', 'on_ask'),
    (c, s_analysis, 'hidden cause', 'During the 6 pm to 10 pm rush, the client has a single counter for ordering and billing, with a token system. Competitors use table service with QR-code ordering. Queues build up, and about 1 in 3 customers who want to be served at peak leave without ordering.', 'gated');

  -- Hint ladder (use one step at a time)
  insert into public.case_hints (case_id, stage_id, step, hint) values
    (c, s_analysis, 1, 'What happens inside the cafe during the evening rush?'),
    (c, s_analysis, 2, 'Think about how a customer gets their order, from walking in to paying.'),
    (c, s_analysis, 3, 'The client has one counter for ordering and billing, and competitors do not.');

  -- Answer keys
  insert into public.case_answer_keys (case_id, stage_id, kind, content) values
    (c, s_structure, 'insight', '{"points": ["Profit = Revenue - Costs, with a reason for where to start", "Revenue = number of customers x average bill", "Costs split into fixed (rent, staff) and variable (ingredients)", "Internal factors (price, menu, hours, seating, service process) vs external (location, competition, footfall)", "Early hypothesis: fewer customers are served, so the problem is revenue, not cost", "MECE and tailored to a cafe"]}'),
    (c, s_quant, 'quant', '{"steps": ["Client capacity: 3600 / 90 = 40 customers per hour", "Gap: 60 - 40 = 20 customers per hour x 4 hours = 80 customers per day", "Revenue lost: 80 x Rs 250 = Rs 20,000 per day"], "answer": "Rs 20,000 per day", "follow_up": "Ingredients cost 40 percent, so lost profit = 60 percent x 20,000 = Rs 12,000 per day. That equals the profit gap of 24,000 - 12,000, so this one cause explains the whole difference.", "so_what": "The cafe is limited by its billing counter, not demand or seats. Fixed costs do not change, so an 18 percent revenue gap (20,000 of 1.1 lakh) becomes a 50 percent profit gap."}'),
    (c, s_recommend, 'recommendation', '{"points": ["Add QR-code ordering and payment, and open a second billing counter at peak", "Use order-ready alerts or table service so queues move faster", "Recovering the 80 lost customers adds about Rs 20,000 a day in revenue, about Rs 12,000 in profit", "Risk: some regulars may prefer the counter, and staff need training", "Next step: pilot at evening peak for 2 weeks and track customers served, walk-aways and wait time"]}'),
    (c, s_recommend, 'insight', '{"probes": ["Why did you choose to start with revenue (or costs)?", "Which of those branches would you check first, and why?", "Everything you have checked is the same as competitors. What would you look at next?", "How would you measure whether this is the real cause?", "If you could only make one change, what would it be?", "What are the risks of your recommendation?"]}');
end $$;