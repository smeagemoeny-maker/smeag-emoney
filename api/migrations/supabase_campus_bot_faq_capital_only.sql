-- SMEAG bot FAQ: the current Q&As (Red Diary, 백문백답) are written for the Capital campus.
-- The bot already answers each student only from FAQ rows of their own campus plus rows without a campus
-- (campusBot.mjs activeFaq), so marking these rows 'Capital' keeps them away from Encanto students.
-- App / e-money questions (category 'app') stay for every campus: the app works the same everywhere.
-- Encanto Q&As can then be added with campus = 'Encanto'. Safe to run more than once.

update public.campus_bot_faq set campus = 'Capital'
where campus is null and coalesce(category, '') <> 'app';

-- Check: how many active Q&As each campus sees.
select coalesce(campus, '(every campus)') as campus, count(*) as questions
from public.campus_bot_faq where active
group by 1 order by 1;
