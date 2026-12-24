-- Notice for every campus (campus = null): 2027 local fees table (same amounts as the bot FAQ "How much are the local fees?").
-- Safe to run more than once: the notice is matched by its English title and its text is refreshed.

insert into public.campus_notices (campus, title_en, title_ko, body_en, body_ko, pinned, published_at)
select null, '2027 LOCAL FEES', '2027 현지 납부비 안내', '', '', false, now()
where not exists (select 1 from public.campus_notices where title_en = '2027 LOCAL FEES');

update public.campus_notices set
  campus = null,
  title_ko = '2027 현지 납부비 안내',
  body_en = $$2027 local fees — pay in full on day 2 at the Main Office
(Capital: Table 2 / Encanto: Table 1)

[Fees]
- SSP: ₱7,800 (paid again if you extend)
- SSP I-card: ₱4,500
- Visa I-card: ₱4,500 (stays of 60 days or more)
- Deposit: ₱2,000 (room ₱1,500 + key ₱300 + e-money card ₱200)
- Utilities: ₱3,000 every 4 weeks
- Electricity & water: ₱2,400 every 4 weeks (extra use is charged)
- Airport pick-up: ₱1,200

[Visa extension]
- 4 weeks: none
- 8 weeks: ₱5,130
- 12 weeks: ₱11,530
- 16 weeks: ₱15,960
- 20 weeks: ₱20,390
- 24 weeks: ₱24,820

[Total]
- 4 weeks: ₱20,900
- 8 weeks: ₱31,430
- 12 weeks: ₱47,730
- 16 weeks: ₱57,560
- 20 weeks: ₱67,390
- 24 weeks: ₱77,220

[Photos]
- 1 passport photo (student profile)
- 2×2 photo (5 cm × 5 cm): 1 for 4 weeks, 4 for 24 weeks (ECC)

[Stays of 6 months or more]
- CRTV (Certificate of Residence for Temporary Visitors): ₱1,400
- ECC (Emigration Clearance Certificate, needed to leave the Philippines): ₱1,000

Fees can change with immigration rules.
Amounts may differ by nationality.
Chinese / Taiwanese students must apply for the I-card at their first visa extension.$$,
  body_ko = $$2027 현지 납부비 — 2일차에 메인 오피스에서 일시불 완납
(캐피탈: 2번 테이블 / 엔칸토: 1번 테이블)

[항목]
- SSP: 7,800페소 (연장 시 다시 납부)
- SSP I-card: 4,500페소
- 비자 I-card: 4,500페소 (60일 이상 체류)
- 보증금: 2,000페소 (방 1,500 + 열쇠 300 + 이머니 카드 200)
- 공과금(Utilities): 4주마다 3,000페소
- 전기·수도: 4주마다 2,400페소 (초과분 추가 납부)
- 공항 픽업: 1,200페소

[비자 연장비]
- 4주: 없음
- 8주: 5,130페소
- 12주: 11,530페소
- 16주: 15,960페소
- 20주: 20,390페소
- 24주: 24,820페소

[합계]
- 4주: 20,900페소
- 8주: 31,430페소
- 12주: 47,730페소
- 16주: 57,560페소
- 20주: 67,390페소
- 24주: 77,220페소

[사진]
- 여권 사진 1장 (학생 프로필)
- 2×2 사진 (5cm×5cm): 4주 1장 / 24주 4장 (ECC)

[6개월 이상 체류자]
- CRTV (Certificate of Residence for Temporary Visitors, 단기 체류 외국인 거주 증명서): 1,400페소
- ECC (Emigration Clearance Certificate, 필리핀 출국 허가서): 1,000페소

이민국 상황에 따라 변경될 수 있습니다.
국가별로 금액이 상이할 수 있습니다.
중국·대만 학생은 첫 번째 연장 시 I-card 신청이 필요합니다.$$
where title_en = '2027 LOCAL FEES';

select id, coalesce(campus, '(every campus)') as campus, title_ko, published_at from public.campus_notices order by id;
