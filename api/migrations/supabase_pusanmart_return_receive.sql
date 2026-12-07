-- Return (반품) to another Pusan Mart also stocks it IN at that store.
-- Run AFTER supabase_pusanmart_stock_out.sql. Paste into the Supabase SQL Editor (project nbph...) and run once.
-- Safe to run again (replaces pos_stock_out with the same signature).
--
-- kind 'return' with consignee:
--   'Encanto' -> +qty at store_menus Campus 'PUSAN MART ENCANTO'
--   'Capital' -> +qty at store_menus Campus 'PUSAN MART'
--   anything else (e.g. 'Banilad') -> only lowers the sending store, as before.
-- The receiving product is found by the same barcode, else by the same name (only if exactly one matches).
-- No match / same store -> the whole return is rolled back with a clear message.
-- The receiving side gets kind 'in' rows (same ref_no, consignee = sending store, note 'Return from ...').
-- Result: { refNo, moves: [sending rows], received: [receiving rows] }.

create or replace function public.pos_stock_out(
    p_campus      text,
    p_kind        text,
    p_lines       jsonb,
    p_consignee   text,
    p_approved_by text default null,
    p_note        text default null,
    p_staff       text default null
)
returns jsonb
language plpgsql
set search_path = public, extensions
as $$
declare
    v_ref      text;
    v_line     jsonb;
    v_pid      bigint;
    v_tid      bigint;
    v_qty      integer;
    v_charges  numeric;
    v_product  public.store_menus%rowtype;
    v_target   public.store_menus%rowtype;
    v_before   integer;
    v_tbefore  integer;
    v_move     public.pusanmart_stock_moves%rowtype;
    v_moves    jsonb := '[]'::jsonb;
    v_recv     jsonb := '[]'::jsonb;
    v_note     text := nullif(left(trim(coalesce(p_note, '')), 200), '');
    v_cons     text := nullif(left(trim(coalesce(p_consignee, '')), 120), '');
    v_appr     text := nullif(left(trim(coalesce(p_approved_by, '')), 60), '');
    v_to_store text;
    v_pairs    jsonb := '{}'::jsonb;   -- source product id -> receiving product id
    v_cnt      integer;
begin
    if p_kind not in ('pullout', 'transfer', 'return') then
        raise sqlstate 'PT400' using message = 'kind must be pullout, transfer or return.';
    end if;
    if v_cons is null then
        raise sqlstate 'PT400' using message = 'Consignee (branch / stock room / supplier) is required.';
    end if;
    if p_lines is null or jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then
        raise sqlstate 'PT400' using message = 'Add at least one product.';
    end if;
    if jsonb_array_length(p_lines) > 300 then
        raise sqlstate 'PT400' using message = 'Too many lines (max 300).';
    end if;
    if (select count(distinct (l ->> 'product_id')) from jsonb_array_elements(p_lines) l) <> jsonb_array_length(p_lines) then
        raise sqlstate 'PT400' using message = 'The same product is listed twice: combine the quantities into one line.';
    end if;

    -- receiving Pusan Mart for a return
    if p_kind = 'return' then
        v_to_store := case upper(v_cons) when 'ENCANTO' then 'PUSAN MART ENCANTO' when 'CAPITAL' then 'PUSAN MART' end;
        if v_to_store is not null and upper(coalesce(p_campus, '')) = v_to_store then
            raise sqlstate 'PT400' using message = 'Cannot return to the same store (' || v_cons || ').';
        end if;
    end if;

    -- find the receiving product for every line (barcode first, then a unique name)
    if v_to_store is not null then
        for v_line in select * from jsonb_array_elements(p_lines) loop
            v_pid := (v_line ->> 'product_id')::bigint;
            select * into v_product from public.store_menus where id = v_pid;
            if not found then
                raise sqlstate 'PT404' using message = 'Product ' || v_pid || ' not found.';
            end if;
            v_tid := null;
            if nullif(to_jsonb(v_product) ->> 'barcode', '') is not null then
                select m.id into v_tid from public.store_menus m
                 where upper(m."Campus") = v_to_store and to_jsonb(m) ->> 'barcode' = to_jsonb(v_product) ->> 'barcode'
                 order by m.id limit 1;
            end if;
            if v_tid is null then
                select count(*), min(m.id) into v_cnt, v_tid from public.store_menus m
                 where upper(m."Campus") = v_to_store and lower(trim(m.s_menu)) = lower(trim(v_product.s_menu));
                if v_cnt <> 1 then v_tid := null; end if;
            end if;
            if v_tid is null then
                raise sqlstate 'PT400' using message = '"' || coalesce(v_product.s_menu, '') || '" is not registered at ' || v_cons ||
                    ' (no product with the same barcode / name). Register it there first.';
            end if;
            v_pairs := v_pairs || jsonb_build_object(v_pid::text, v_tid);
        end loop;
    end if;

    -- lock all products (sending + receiving) first, in id order (no deadlock with checkout / other stock moves)
    perform 1 from public.store_menus
     where id in (select (l ->> 'product_id')::bigint from jsonb_array_elements(p_lines) l
                  union select (value)::text::bigint from jsonb_each(v_pairs))
     order by id for update;

    v_ref := 'SO' || lpad(nextval('public.pusanmart_stock_out_seq')::text, 5, '0');

    for v_line in select * from jsonb_array_elements(p_lines) loop
        v_pid     := (v_line ->> 'product_id')::bigint;
        v_qty     := (v_line ->> 'quantity')::integer;
        v_charges := nullif(v_line ->> 'charges', '')::numeric;
        if v_qty is null or v_qty <= 0 or v_qty > 100000 then
            raise sqlstate 'PT400' using message = 'Quantity must be 1 or more (product ' || v_pid || ').';
        end if;
        if v_charges is not null and (v_charges < 0 or v_charges > 10000000) then
            raise sqlstate 'PT400' using message = 'Charges must be 0 or more (product ' || v_pid || ').';
        end if;

        select * into v_product from public.store_menus where id = v_pid;
        if not found then
            raise sqlstate 'PT404' using message = 'Product ' || v_pid || ' not found.';
        end if;
        if upper(coalesce(v_product."Campus", '')) <> upper(coalesce(p_campus, '')) then
            raise sqlstate 'PT400' using message = '"' || coalesce(v_product.s_menu, '') || '" is not a ' || coalesce(p_campus, '') || ' product.';
        end if;
        v_before := coalesce(v_product.stock, 0);
        if v_qty > v_before then
            raise sqlstate 'PT409' using message = '"' || coalesce(v_product.s_menu, '') || '": cannot take out ' || v_qty || ', only ' || v_before || ' in stock.';
        end if;

        update public.store_menus set stock = v_before - v_qty where id = v_pid;

        insert into public.pusanmart_stock_moves (product_id, campus, category, product_name, barcode, kind, quantity,
                                                  unit_cost, note, stock_before, stock_after, staff,
                                                  ref_no, consignee, approved_by, charges)
        values (v_pid, v_product."Campus", v_product.m_menu, v_product.s_menu,
                nullif(to_jsonb(v_product) ->> 'barcode', ''), p_kind, v_qty,
                nullif(to_jsonb(v_product) ->> 'cost', '')::numeric, v_note, v_before, v_before - v_qty, p_staff,
                v_ref, v_cons, v_appr, v_charges)
        returning * into v_move;
        v_moves := v_moves || to_jsonb(v_move);

        -- stock it in at the receiving Pusan Mart
        if v_to_store is not null then
            v_tid := (v_pairs ->> v_pid::text)::bigint;
            select * into v_target from public.store_menus where id = v_tid;
            v_tbefore := coalesce(v_target.stock, 0);
            update public.store_menus set stock = v_tbefore + v_qty where id = v_tid;
            insert into public.pusanmart_stock_moves (product_id, campus, category, product_name, barcode, kind, quantity,
                                                      unit_cost, note, stock_before, stock_after, staff,
                                                      ref_no, consignee, approved_by)
            values (v_tid, v_target."Campus", v_target.m_menu, v_target.s_menu,
                    nullif(to_jsonb(v_target) ->> 'barcode', ''), 'in', v_qty,
                    nullif(to_jsonb(v_target) ->> 'cost', '')::numeric,
                    left('Return from ' || coalesce(v_product."Campus", '') || ' (' || v_ref || ')' || coalesce(' · ' || v_note, ''), 200),
                    v_tbefore, v_tbefore + v_qty, p_staff, v_ref, v_product."Campus", v_appr)
            returning * into v_move;
            v_recv := v_recv || to_jsonb(v_move);
        end if;
    end loop;

    return jsonb_build_object('refNo', v_ref, 'moves', v_moves, 'received', v_recv);
end;
$$;

revoke execute on function public.pos_stock_out(text, text, jsonb, text, text, text, text) from public, anon, authenticated;
grant  execute on function public.pos_stock_out(text, text, jsonb, text, text, text, text) to service_role;
