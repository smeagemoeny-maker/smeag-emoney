-- 2026-12-02: Encanto Pusan Mart sale lines recorded under a product name that was renamed afterwards,
-- so the weekly report could not find their unit cost. Only the product name (subcategory) changes;
-- amount, date and buyer stay the same. Each row is changed only if it still has the old name.
--   chana chocolate70g()               -> ghana chocolate 70g()               (store_menus id 2271, cost 89.25)
--   A Cafela Black                     -> A Cafela Black / Sweet americano    (store_menus id 2418, cost 84)
--   cool piece can peach flavor 230ml  -> Cool Piece Can (peach flavor) 230ml (store_menus id 2296, cost 46)
-- Run in the Supabase SQL Editor (project nbphdqcyxukavwadmelv). Expect 4 rows in the result.

update bank set subcategory = 'ghana chocolate 70g()'
 where id in (564301, 566075) and category = 'Pusan Mart Encanto Mart' and subcategory = 'chana chocolate70g()';

update bank set subcategory = 'A Cafela Black / Sweet americano'
 where id = 565703 and category = 'Pusan Mart Encanto Mart' and subcategory = 'A Cafela Black';

update bank set subcategory = 'Cool Piece Can (peach flavor) 230ml'
 where id = 565532 and category = 'Pusan Mart Encanto Mart' and subcategory = 'cool piece can peach flavor 230ml';

select id, transaction_date, subcategory, payment, quantity
  from bank where id in (564301, 566075, 565703, 565532) order by id;
