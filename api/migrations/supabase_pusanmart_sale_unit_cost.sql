-- Pusan Mart: keep each sale line's unit cost as it was at the moment of sale (2026-12-10).
-- Run in the Supabase SQL Editor (project nbphdqcyxukavwadmelv). Includes the 2026-12-10 rename fix.
-- Safe to run again.
--
-- Why: the weekly report (주간보고 / mart Pay List / office REPORT) looked up the unit cost by product NAME in the
-- CURRENT store_menus list every time it was opened. Renaming a product or editing its cost changed past reports
-- (2026-12-03 Encanto cost +5.00 after 'HT SINJOLLY APPLE 24G' was renamed on 2026-12-09).
--
-- What this does:
--   1. bank.unit_cost: unit cost of a Pusan Mart barcode sale line, fixed when the row is written.
--   2. A BEFORE INSERT trigger fills it for new Pusan Mart sale rows (category 'Pusan Mart Mart' = Capital store,
--      'Pusan Mart Encanto Mart' = Encanto store). pos_checkout itself is not changed.
--      Rule = the report's rule: the store's own list first, then the Capital list and the old hand-made list,
--      then the other Pusan Mart; cost 0 or empty counts as not entered (unit_cost stays null).
--   3. Fills existing sale rows with the same rule from today's lists, so every report already printed keeps
--      its numbers from now on.
-- A row with unit_cost null (no cost known when sold) is still costed from the current list, so entering a
-- missing cost later still fixes those past days, as before.
-- To correct a wrong snapshot: update bank set unit_cost = <right cost> where id = <row id>;

alter table public.bank add column if not exists unit_cost numeric(14, 2);

drop function if exists public.pusanmart_sale_unit_cost(text, text);

-- Two products can share a name (e.g. two SHARPENERs at ₱25 and ₱38): the one whose price equals the price
-- paid per unit wins, then the lowest id.
create or replace function public.pusanmart_sale_unit_cost(p_category text, p_name text, p_unit_price numeric default null)
returns numeric
language sql
stable
set search_path = public
as $$
    with k as (
        select upper(regexp_replace(trim(coalesce(p_name, '')), '\s+', ' ', 'g')) as name_key,
               case when lower(trim(p_category)) = 'pusan mart encanto mart'
                    then array['PUSAN MART ENCANTO', 'PUSAN MART', 'PUSAN MART (OLD)']
                    else array['PUSAN MART', 'PUSAN MART (OLD)', 'PUSAN MART ENCANTO'] end as lists
    )
    select m.cost
      from k
      join public.store_menus m
        on upper(trim(m."Campus")) = any (k.lists)
       and upper(regexp_replace(trim(coalesce(m.s_menu, '')), '\s+', ' ', 'g')) = k.name_key
     where m.cost > 0
     order by array_position(k.lists, upper(trim(m."Campus"))),
              (p_unit_price is not null and round(m.payment, 2) = round(p_unit_price, 2)) desc,
              m.id
     limit 1
$$;

create or replace function public.bank_pusanmart_unit_cost()
returns trigger
language plpgsql
set search_path = public
as $$
begin
    if new.unit_cost is null
       and lower(coalesce(new.transaction_type, '')) = 'decrease'
       and lower(trim(coalesce(new.category, ''))) in ('pusan mart mart', 'pusan mart encanto mart') then
        new.unit_cost := public.pusanmart_sale_unit_cost(new.category, new.subcategory,
                                                         new.payment / nullif(new.quantity, 0));
    end if;
    return new;
end;
$$;

drop trigger if exists bank_pusanmart_unit_cost on public.bank;
create trigger bank_pusanmart_unit_cost
    before insert on public.bank
    for each row execute function public.bank_pusanmart_unit_cost();

-- First the 2026-12-10 rename fix (same as fix_encanto_renamed_sale_lines_20261210.sql; no-op if already run),
-- so those two rows get the Encanto cost 39 and not the Capital 44.
update public.bank set subcategory = 'HT SHINJOLLYI APPLE 24G'
 where id in (565545, 566703) and category = 'Pusan Mart Encanto Mart' and subcategory = 'HT SINJOLLY APPLE 24G';

-- Existing sale rows (about 2,200 on 2026-12-10).
update public.bank b
   set unit_cost = public.pusanmart_sale_unit_cost(b.category, b.subcategory, b.payment / nullif(b.quantity, 0))
 where b.unit_cost is null
   and lower(coalesce(b.transaction_type, '')) = 'decrease'
   and lower(trim(coalesce(b.category, ''))) in ('pusan mart mart', 'pusan mart encanto mart');

-- Cost changed AFTER these rows were sold: give them back the cost they were sold at.
--   Encanto id 2471 'JINJU Quattro Sausage 50g': 63.75 until ps-encanto set 70 on 2026-12-10 16:27 (PH).
--   (The 12/10 09:24 weekly report used 63.75: 12/3 x4, 12/7 x3, 12/8 x1, 12/9 x1.)
update public.bank
   set unit_cost = 63.75
 where category = 'Pusan Mart Encanto Mart'
   and lower(coalesce(transaction_type, '')) = 'decrease'
   and upper(trim(subcategory)) = 'JINJU QUATTRO SAUSAGE 50G'
   and transaction_date < '2026-12-10 08:27:32+00';

notify pgrst, 'reload schema';

-- Check: rows with / without a fixed unit cost per store.
select category, count(*) as rows, count(unit_cost) as with_cost, count(*) - count(unit_cost) as no_cost
  from public.bank
 where lower(coalesce(transaction_type, '')) = 'decrease'
   and lower(trim(coalesce(category, ''))) in ('pusan mart mart', 'pusan mart encanto mart')
 group by category order by category;
