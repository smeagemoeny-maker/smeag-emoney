-- SMEAG Campus app: Entrance > Airport pickup ('arrival') and Departure > E-MAX service ('pickup') with a driver + live map.
-- 1) campus_requests.type accepts 'arrival' (airport pickup on arrival). Keeps 'review' from supabase_campus_review.sql.
-- 2) campus_rides: the driver the office assigned to a pickup / drop-off request, the last position of the
--    student and of the driver, and the meeting-place pin. One row per request.
-- Read/written only by api/src/campus.mjs with the service key (RLS on, no anon/authenticated access).
-- Safe to run more than once.

-- ---------- 1) allow the 'arrival' request type ----------
do $$
declare c text;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.campus_requests'::regclass and contype = 'c' and pg_get_constraintdef(oid) ilike '%graduation%'
  loop
    execute format('alter table public.campus_requests drop constraint %I', c);
  end loop;
end $$;

alter table public.campus_requests add constraint campus_requests_type_check check (type in (
  'activity', 'room_change', 'cleaning', 'clinic', 'overnight',
  'graduation', 'checkout', 'pickup', 'arrival', 'car_rental', 'course_change', 'refund', 'review'));

-- ---------- 2) rides ----------
create table if not exists public.campus_rides (
  request_id   bigint primary key references public.campus_requests(id) on delete cascade,
  driver_name  text not null,
  driver_phone text not null,
  vehicle      text,
  driver_key   text not null,                 -- secret part of the driver's link; a new driver gets a new key
  student_lat  double precision,
  student_lng  double precision,
  student_acc  integer,                       -- GPS accuracy in metres
  student_at   timestamptz,
  driver_lat   double precision,
  driver_lng   double precision,
  driver_acc   integer,
  driver_at    timestamptz,
  meet_lat     double precision,              -- meeting place pin (student, driver or office)
  meet_lng     double precision,
  meet_label   text,
  meet_by      text check (meet_by in ('student', 'driver', 'office')),
  meet_at      timestamptz,
  assigned_by  text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

alter table public.campus_rides enable row level security;
revoke all on public.campus_rides from anon, authenticated;
grant select, insert, update, delete on public.campus_rides to service_role;
