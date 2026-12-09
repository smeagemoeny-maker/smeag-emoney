-- Housekeeping sign-up (campus app request type "cleaning"): each 30-minute slot can be booked by only one
-- student per campus (chosen in the form) and day. campus.mjs already checks this before saving;
-- this index stops two students who press "send" at the same moment from both getting the slot.
-- Older room-cleaning requests (no "campus" in the payload) are left out, so this runs on the existing data.
-- Run once in the Supabase SQL Editor.
create unique index if not exists campus_requests_hk_slot
    on public.campus_requests ((payload->>'campus'), (payload->>'date'), (payload->>'slot'))
 where type = 'cleaning'
   and status in ('submitted', 'reviewing', 'approved', 'done')
   and payload ? 'campus';
