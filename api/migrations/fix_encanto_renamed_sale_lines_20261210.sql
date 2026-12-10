-- 2026-12-10: Encanto store_menus id 2022 was renamed on 2026-12-09 16:17 (PH) by ps-encanto
--   'HT SINJOLLY APPLE 24G' -> 'HT SHINJOLLYI APPLE 24G'  (Encanto cost 39)
-- Old sale lines kept the old name, so the weekly report no longer found the Encanto cost and fell back to
-- the Capital row with the old name (id 1478, cost 44): +5.00 on 2026-12-03 (and +5.00 on 2026-12-01).
-- Only the product name (subcategory) changes; amount, date and buyer stay the same.
-- Run in the Supabase SQL Editor (project nbphdqcyxukavwadmelv). Expect 2 rows in the result.

update bank set subcategory = 'HT SHINJOLLYI APPLE 24G'
 where id in (565545, 566703) and category = 'Pusan Mart Encanto Mart' and subcategory = 'HT SINJOLLY APPLE 24G';

select id, transaction_date, subcategory, payment, quantity
  from bank where id in (565545, 566703) order by id;
