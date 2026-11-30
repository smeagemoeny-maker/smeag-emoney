-- Office: nationality for every student (REGISTRATION / MODIFY INFO / INFORMATION / ID card).
-- Paste into the Supabase SQL Editor (project nbph...) and run once. Safe to run again.

alter table public.person add column if not exists nationality text;
alter table public.person_graduate_backup add column if not exists nationality text;

-- Fill from the setup-sheet import history (latest import per person), only where still empty.
update public.person p
set nationality = upper(trim(i.nat))
from (
  select distinct on (person_id) person_id, nat
  from public.person_import
  where person_id is not null and nullif(trim(nat), '') is not null
  order by person_id, imported_at desc
) i
where i.person_id = p.id
  and nullif(trim(p.nationality), '') is null;

-- Make PostgREST see the new column right away.
notify pgrst, 'reload schema';
