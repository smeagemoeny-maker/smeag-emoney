-- Pusan Mart: sales records are locked, and every sale keeps the list price of its moment (2026-12-29).
-- Run in the Supabase SQL Editor (project nbphdqcyxukavwadmelv). Needs supabase_pusanmart_sale_unit_cost.sql
-- (already live). All or nothing, and safe to run again.
--
-- 1. bank.list_price: undiscounted selling price of a Pusan Mart barcode line at the sale (unit_cost and the paid
--    amount are already fixed). Existing rows get today's list price, so reports keep the numbers they show now.
-- 2. bank: a Pusan Mart sale row can no longer be deleted, and its item, quantity, amount, date, cost ... can no
--    longer be changed by anyone. Still allowed: card number / name / running balance (card replacement, balance
--    repair), and filling in a unit_cost or list_price that is still empty.
-- 3. pusanmart_daily_cost and PusanmartPayments: a saved day / payment can no longer be changed or deleted.
-- To correct something on purpose, an admin must disable the trigger here in the SQL Editor, e.g.
--   alter table public.bank disable trigger bank_pusanmart_sale_lock;  ... fix ...  enable trigger ...;

begin;

alter table public.bank add column if not exists list_price numeric(14, 2);

create or replace function public.pusanmart_sale_list_price(p_category text, p_name text, p_unit_price numeric default null)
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
    select m.payment
      from k
      join public.store_menus m
        on upper(trim(m."Campus")) = any (k.lists)
       and upper(regexp_replace(trim(coalesce(m.s_menu, '')), '\s+', ' ', 'g')) = k.name_key
     order by array_position(k.lists, upper(trim(m."Campus"))),
              (p_unit_price is not null and round(m.payment, 2) = round(p_unit_price, 2)) desc,
              m.id
     limit 1
$$;

-- Replaces the 2026-12-10 trigger function: unit_cost as before, plus list_price.
create or replace function public.bank_pusanmart_unit_cost()
returns trigger
language plpgsql
set search_path = public
as $$
begin
    if lower(coalesce(new.transaction_type, '')) = 'decrease'
       and lower(trim(coalesce(new.category, ''))) in ('pusan mart mart', 'pusan mart encanto mart') then
        if new.unit_cost is null then
            new.unit_cost := public.pusanmart_sale_unit_cost(new.category, new.subcategory,
                                                             new.payment / nullif(new.quantity, 0));
        end if;
        if new.list_price is null then
            new.list_price := public.pusanmart_sale_list_price(new.category, new.subcategory,
                                                               new.payment / nullif(new.quantity, 0));
        end if;
    end if;
    return new;
end;
$$;

update public.bank b
   set list_price = public.pusanmart_sale_list_price(b.category, b.subcategory, b.payment / nullif(b.quantity, 0))
 where b.list_price is null
   and lower(coalesce(b.transaction_type, '')) = 'decrease'
   and lower(trim(coalesce(b.category, ''))) in ('pusan mart mart', 'pusan mart encanto mart');

create or replace function public.bank_pusanmart_sale_lock()
returns trigger
language plpgsql
set search_path = public
as $$
begin
    if tg_op = 'UPDATE' then
        if (new.id, new.campus, new.category, new.subcategory, new.transaction_type, new.payment, new.quantity,
            new.transaction_date, new.transaction_source, new.remark, new."order")
           is not distinct from
           (old.id, old.campus, old.category, old.subcategory, old.transaction_type, old.payment, old.quantity,
            old.transaction_date, old.transaction_source, old.remark, old."order")
           and (old.unit_cost is null or new.unit_cost is not distinct from old.unit_cost)
           and (old.list_price is null or new.list_price is not distinct from old.list_price) then
            return new;
        end if;
    end if;
    raise exception 'Pusan Mart sales cannot be edited or deleted (bank id %).', old.id using errcode = 'PT409';
end;
$$;

drop trigger if exists bank_pusanmart_sale_lock on public.bank;
create trigger bank_pusanmart_sale_lock
    before update or delete on public.bank
    for each row
    when (lower(regexp_replace(trim(coalesce(old.category, '')), '\s+', ' ', 'g'))
          in ('pusan mart', 'pusan mart mart', 'pusan mart encanto', 'pusan mart encanto mart'))
    execute function public.bank_pusanmart_sale_lock();

create or replace function public.pusanmart_record_lock()
returns trigger
language plpgsql
set search_path = public
as $$
begin
    raise exception 'Saved Pusan Mart settlement records cannot be changed or deleted (%).', tg_table_name
        using errcode = 'PT409';
end;
$$;

drop trigger if exists pusanmart_daily_cost_lock on public.pusanmart_daily_cost;
create trigger pusanmart_daily_cost_lock
    before update or delete on public.pusanmart_daily_cost
    for each row execute function public.pusanmart_record_lock();

drop trigger if exists pusanmart_payments_lock on public."PusanmartPayments";
create trigger pusanmart_payments_lock
    before update of center, allpayments, register_days, bank_order or delete on public."PusanmartPayments"
    for each row execute function public.pusanmart_record_lock();

commit;

notify pgrst, 'reload schema';

-- Check: every row should have a list price, and three lock triggers should be listed.
select category, count(*) as rows, count(unit_cost) as with_cost, count(list_price) as with_list_price
  from public.bank
 where lower(coalesce(transaction_type, '')) = 'decrease'
   and lower(trim(coalesce(category, ''))) in ('pusan mart mart', 'pusan mart encanto mart')
 group by category order by category;
