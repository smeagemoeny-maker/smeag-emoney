-- Campus app: "Review reward" request (Departure). The student sends the link of a review they wrote;
-- staff check it and approve with a reward (30% off the electricity bill, or one free night).
-- The reward is kept in payload->>'reward'. Run once in the Supabase SQL editor.
alter table public.campus_requests drop constraint if exists campus_requests_type_check;
alter table public.campus_requests add constraint campus_requests_type_check check (type in (
  'activity', 'room_change', 'cleaning', 'clinic', 'overnight',
  'graduation', 'checkout', 'pickup', 'car_rental', 'course_change', 'refund', 'review'));
