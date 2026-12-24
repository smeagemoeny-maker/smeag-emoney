-- January 2027 activity dates (departure time, Philippine time).
update public.campus_catalog set starts_at = '2027-01-02 09:00+08' where kind = 'activity' and lower(title_en) = lower('Bluewater Day Use');
update public.campus_catalog set starts_at = '2027-01-09 13:00+08' where kind = 'activity' and lower(title_en) = lower('Papa Kit''s Marina and Fishing Lagoon');
update public.campus_catalog set starts_at = '2027-01-16 13:00+08' where kind = 'activity' and lower(title_en) = lower('Cebu Ocean Park & SM Seaside Shopping');
update public.campus_catalog set starts_at = '2027-01-23 12:00+08' where kind = 'activity' and lower(title_en) = lower('Anjo World');

select id, title_ko, fee, active, campus, capacity, starts_at at time zone 'Asia/Manila' as starts_ph
  from public.campus_catalog where kind = 'activity' order by starts_at nulls last, sort;
