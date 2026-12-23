-- Notice for Capital campus: SMEAG E-MAX SERVICE (rent a car, BYD eMAX) price list.
-- Safe to run more than once: the notice is matched by its English title and its text is refreshed.

insert into public.campus_notices (campus, title_en, title_ko, body_en, body_ko, pinned, published_at)
select 'Capital', 'SMEAG E-MAX SERVICE', 'SMEAG E-MAX 서비스 (차량 렌트)', '', '', false, now()
where not exists (select 1 from public.campus_notices where title_en = 'SMEAG E-MAX SERVICE');

update public.campus_notices set
  title_ko = 'SMEAG E-MAX 서비스 (차량 렌트)',
  body_en = $$Rent a car – BYD eMAX (max. 6 persons per car)

TRANSPORTATION ONLY: all rates are for transportation only. Entrance fees, activity fees, meals and other personal expenses are not included.

[For student's activity – Cebu City & Mactan, per car]
- 60 min ₱390
- 90 min ₱580
- 2 hrs ₱770
- 3 hrs ₱1,200
- 4 hrs ₱1,600
- 5 hrs ₱2,000
- 6 hrs ₱2,400
- 7 hrs ₱2,800
- 8 hrs ₱3,200
- 9 hrs ₱3,600
- 10 hrs ₱4,000
- 11 hrs ₱4,400
- 12 hrs ₱4,800
- 24 hrs ₱6,000

[For service to airport – sending, price per person]
- 1 person: one way ₱800 / round trip ₱1,200
- 2 persons: one way ₱600 / round trip ₱1,000
- 3 persons: one way ₱500 / round trip ₱800
- 4–6 persons: one way ₱400 / round trip ₱550
- No parking fee for one-way sending.
- Round trip: a parking / waiting fee may be charged depending on the waiting time at the airport.

[Club Filipino] ₱2,800 (based on 7 hours, per car)

[South Cebu, per car]
- Moalboal or Oslob (based on 10 hours) ₱4,800
- Moalboal + Oslob (based on 17 hours) ₱5,800
- 2 days 1 night (based on 30 hours) ₱8,000
- One-way is not available.

[Use of service]
- Book in the SMEAG Campus app (E-MAX service), or pay at our office via E-MONEY (Table No. 2), 8:30 AM – 5:00 PM, Monday to Friday.
- Pickup place: SMEAG CAPITAL.
- Trips using CCLEX (3rd bridge): an additional toll of ₱107 per way (the amount may vary) is paid directly by the passenger.

Split the rent with your friends and enjoy the ride!$$,
  body_ko = $$차량 렌트 – BYD eMAX (차량 1대당 최대 6명)

교통편 전용: 모든 요금은 차량 이용료만 포함합니다. 입장료, 액티비티 비용, 식사 및 기타 개인 경비는 포함되지 않습니다.

[학생 액티비티용 – 세부시티 & 막탄, 차량 1대 기준]
- 60분 ₱390
- 90분 ₱580
- 2시간 ₱770
- 3시간 ₱1,200
- 4시간 ₱1,600
- 5시간 ₱2,000
- 6시간 ₱2,400
- 7시간 ₱2,800
- 8시간 ₱3,200
- 9시간 ₱3,600
- 10시간 ₱4,000
- 11시간 ₱4,400
- 12시간 ₱4,800
- 24시간 ₱6,000

[공항 샌딩 – 1인당 요금]
- 1명: 편도 ₱800 / 왕복 ₱1,200
- 2명: 편도 ₱600 / 왕복 ₱1,000
- 3명: 편도 ₱500 / 왕복 ₱800
- 4~6명: 편도 ₱400 / 왕복 ₱550
- 편도 샌딩은 주차비가 없습니다.
- 왕복은 공항 대기 시간에 따라 주차비·대기비가 추가될 수 있습니다.

[클럽 필리피노] ₱2,800 (7시간 기준, 차량 1대)

[남부 투어, 차량 1대 기준]
- 모알보알 또는 오슬롭 (10시간 기준) ₱4,800
- 모알보알 + 오슬롭 (17시간 기준) ₱5,800
- 1박 2일 (30시간 기준) ₱8,000
- 편도는 이용할 수 없습니다.

[이용 방법]
- SMEAG 캠퍼스 앱(E-MAX 서비스)에서 신청하거나, 오피스 2번 테이블에서 이머니로 결제하세요. 월~금 오전 8:30 ~ 오후 5:00.
- 픽업 장소: SMEAG CAPITAL
- CCLEX(3번째 다리) 이용 시 통행료 편도 ₱107(금액 상이할 수 있음)은 탑승자가 직접 지불합니다.

친구들과 함께 나눠 타고 즐겁게 이동하세요!$$
where title_en = 'SMEAG E-MAX SERVICE';
