-- 0005_case_content_gaming.sql
-- Hidden content for: Level Up Cards
-- Safe to re-run: clears this case's content first.

do $$
declare
  c uuid;
  s_approach uuid;
  s_sizing uuid;
  s_segment uuid;
  s_product uuid;
  s_adoption uuid;
  s_risk uuid;
  s_recommend uuid;
begin
  select id into c from public.cases where slug = 'level-up-cards';

  delete from public.case_answer_keys where case_id = c;
  delete from public.case_hints where case_id = c;
  delete from public.case_facts where case_id = c;
  delete from public.case_stages where case_id = c;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 1, 'structure', 'Approach the problem',
    'Ask how the candidate would approach it. If they skip market sizing, ask how big the opportunity is. Move on only when they have finished.',
    null)
  returning id into s_approach;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 2, 'quant', 'Size the market',
    'Let the candidate size gamers in India. Accept different age ranges or percentages if the reasoning is sound. These figures are assumptions: reward clear logic and correct arithmetic, not a match with the reference numbers.',
    'Estimate how many gamers there are in India.')
  returning id into s_sizing;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 3, 'analysis', 'Segment the gamers',
    'Let the candidate propose segments first. If they propose casual, mid-core and pro, give the reference split. If they propose other segments, ask them to estimate the split and accept sensible assumptions.',
    'How would you segment these gamers, and roughly how do they split?')
  returning id into s_segment;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 4, 'brainstorm', 'Design the product',
    'Product type is open. Prepaid or credit card is the obvious route, but other ideas are acceptable. Use the hint ladder one step at a time if they are stuck.',
    'What financial product would you design for these segments?')
  returning id into s_product;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 5, 'analysis', 'Why would gamers adopt it',
    'Look for rewards gamers care about instead of generic cashback, and a clear reason to choose it over a normal card.',
    'Why would a gamer choose this over a normal credit card?')
  returning id into s_adoption;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 6, 'analysis', 'Affordability and risk',
    'Many gamers are students without formal income. Look for use of spending and digital payment history, parent-controlled options for under 18s, and awareness of regulation, fraud and over-spending.',
    'Many gamers are students without income. How would you handle that, and what are the biggest risks?')
  returning id into s_risk;

  insert into public.case_stages (case_id, position, stage_type, title, interviewer_instructions, candidate_question)
  values (c, 7, 'recommend', 'Recommend',
    'Ask for a short wrap-up recommendation.',
    'Give me a short wrap-up recommendation.')
  returning id into s_recommend;

  insert into public.case_facts (case_id, stage_id, topic, fact, reveal_mode) values
    (c, s_approach, 'market', 'India only.', 'on_ask'),
    (c, s_approach, 'client', 'An established financial services firm with banking and cards experience, but nothing gaming-related today.', 'on_ask'),
    (c, s_approach, 'gamer definition', 'Anyone who plays regularly on mobile, console or PC.', 'on_ask'),
    (c, s_approach, 'budget and timeline', 'Not fixed. The CEO wants a first product concept and a plan to test it.', 'on_ask'),
    (c, s_approach, 'product type', 'Open. The client is flexible and wants a recommendation.', 'on_ask'),
    (c, s_sizing, 'population', 'Use roughly 1.4 billion.', 'on_ask'),
    (c, s_sizing, 'age groups that play most', 'People aged 15 to 35, about 40 percent of the population.', 'on_ask'),
    (c, s_sizing, 'share who are gamers', 'The candidate should make and justify an assumption. Accept 30 to 50 percent if the reasoning is sensible (smartphone use, cheap data, popularity of mobile games).', 'gated'),
    (c, s_segment, 'segment split', 'If the candidate proposes casual, mid-core and pro: roughly 65 percent casual (low spending), 25 percent mid-core (regular, occasional spending), 10 percent pro (tournament players, high spending). For other segments, ask them to estimate the split.', 'gated'),
    (c, s_segment, 'flexibility rule', 'If asked something not listed, say you do not have that data or ask the candidate to make a reasonable assumption. Never invent a fact that changes the case.', 'gated');

  insert into public.case_hints (case_id, stage_id, step, hint) values
    (c, s_sizing, 1, 'Start with the population and narrow down step by step.'),
    (c, s_sizing, 2, 'Population, then the age group that plays, then the share who are gamers.'),
    (c, s_product, 1, 'What do gamers spend money on, and how could a financial product fit into that?'),
    (c, s_product, 2, 'Think about how gamers pay for things today, and what a card could add.');

  insert into public.case_answer_keys (case_id, stage_id, kind, content) values
    (c, s_approach, 'insight', '{"points": ["Market size: population, then relevant age group, then gamers", "Segmentation by engagement and spending, with a clear choice of which to target first", "Product that fits gaming habits (prepaid or credit card is the obvious route)", "Why gamers would adopt it, such as gaming rewards instead of generic cashback", "Risk and affordability for people with little formal income", "Bonus: partnerships with studios and platforms, regulation, how to pilot", "MECE and specific to gamers, not a generic launch framework"]}'),
    (c, s_sizing, 'quant', '{"assumptions_note": "These figures are assumptions. Reward clear logic and correct arithmetic, not a match with these numbers.", "steps": ["Population aged 15 to 35: 1.4 billion x 40 percent = 560 million", "Gamers at an assumed 40 percent: 560 million x 40 percent = 224 million", "Segments at an assumed 65/25/10: casual about 146 million, mid-core 56 million, pro about 22 million"], "answer": "About 224 million gamers", "so_what": "The market is large, but most gamers are casual, low spenders. The best early target may be mid-core and pro, who spend more and are likelier to value a dedicated product. Casual gamers can be served with a simple, low-limit offer."}'),
    (c, s_recommend, 'recommendation', '{"points": ["Product: a gaming-linked card that works on game stores and in-game purchases. Prepaid for casual and younger users, credit for adult, higher-spending users", "Rewards: gaming rewards instead of plain cashback, such as in-game currency, bonus coins, skins, or discounts on subscriptions and battle passes, tiered by spend", "Segments: casual get prepaid or low-limit cards, mid-core get standard limits, pro get higher limits linked to spending", "Risk approach: assess customers using spending and digital payment history, since many gamers are students without formal income", "Age rule: credit is for adults only. Users under 18 get parent-controlled prepaid options", "Risks: regulation, fraud, over-spending, and dependence on game partners", "Next step: partner with one or two gaming platforms or studios and pilot with a small group before a full launch"]}'),
    (c, s_recommend, 'insight', '{"probes": ["Why did you start with market size?", "Why did you pick that age range?", "How did you arrive at that percentage of gamers?", "Which segment would you target first, and why?", "Why would a gamer choose this over a normal credit card?", "Many gamers are students without income. How would you handle that?", "What are the biggest risks of this launch?"]}');
end $$;