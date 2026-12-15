-- Local fees FAQ: add 'amounts may differ by nationality' line (safe to re-run)
update public.campus_bot_faq set
  answer = answer || E'\n' || $$Amounts may differ by nationality.$$,
  answer_ko = answer_ko || E'\n' || $$국가별로 금액이 상이할 수 있습니다.$$,
  answer_ja = answer_ja || E'\n' || $$国籍によって金額が異なる場合があります。$$,
  answer_zh = answer_zh || E'\n' || $$金額可能依國籍而有所不同。$$,
  answer_cn = answer_cn || E'\n' || $$金额可能因国籍而有所不同。$$,
  answer_vi = answer_vi || E'\n' || $$Số tiền có thể khác nhau tùy quốc tịch.$$,
  answer_ru = answer_ru || E'\n' || $$Суммы могут отличаться в зависимости от гражданства.$$,
  answer_es = answer_es || E'\n' || $$Los importes pueden variar según la nacionalidad.$$
where question = 'How much are the local fees?'
  and answer_ko not like '%국가별로 금액이 상이%';
