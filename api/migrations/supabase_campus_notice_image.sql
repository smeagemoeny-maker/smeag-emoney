-- Notices can show an image (opened from the notice title in the student app).
-- image_url: https://... or a path in the app such as /campus/img/emax-rent-a-car.png. Safe to run more than once.

alter table public.campus_notices add column if not exists image_url text;

update public.campus_notices set image_url = '/campus/img/emax-rent-a-car.png'
where title_en = 'SMEAG E-MAX SERVICE';
