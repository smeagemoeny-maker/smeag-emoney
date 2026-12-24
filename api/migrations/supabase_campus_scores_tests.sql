-- Mock test scores: allow every SMEAG course test, not only IELTS / TOEFL.
alter table public.campus_scores drop constraint if exists campus_scores_test_check;
alter table public.campus_scores add constraint campus_scores_test_check
  check (test in ('ESL', 'IELTS', 'TOEFL', 'TOEIC', 'BUSINESS', 'SPEAKING MASTER', 'ESL JUNIOR FAMILY PROGRAM'));

select conname, pg_get_constraintdef(oid) from pg_constraint where conrelid = 'public.campus_scores'::regclass and contype = 'c';
