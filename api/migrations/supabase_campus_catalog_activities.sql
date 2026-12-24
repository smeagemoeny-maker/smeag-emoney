-- Activities from the SMEAG activity brochure (Activity.pdf): name, price, details.
-- Dates (starts_at) and capacity are left for the office to set in Campus Office > 가격과 항목.
-- Rows that already exist with the same English name are updated (date / capacity kept); others are added.
-- Basketball has no price in the brochure: it is added as fee 0 and NOT open for requests (active = false).

with v(sort, title_en, title_ko, fee, active, detail_en, detail_ko) as (values
  (1, 'Cebu City Tour', '세부 시티투어', 1000, true,
   'Sirao Garden, Little Kyoto, Cebu Tops. Departure 13:00 from SMEAG Lobby, back at SMEAG 18:30. Included: transportation, entrance fees, snacks & drinks. Schedule may change or be cancelled due to weather or traffic.',
   '시라오 가든, 리틀 교토, 세부 탑스. 13:00 SMEAG 로비 출발, 18:30 SMEAG 도착. 포함: 교통, 입장료, 간식·음료. 날씨나 교통 상황에 따라 일정이 바뀌거나 취소될 수 있습니다.'),
  (2, 'Cebu Safari', '세부 사파리', 2000, true,
   'Cebu Safari & Adventure Park. Departure 09:00 from SMEAG Lobby, back at SMEAG 18:30. Included: transportation, entrance fee, lunch, snacks & drinks. Not included: adventure rides (ATV, zip line, sky bike, etc.) - ask at the entrance. Schedule may change or be cancelled due to weather or traffic.',
   '세부 사파리 & 어드벤처 파크. 09:00 SMEAG 로비 출발, 18:30 SMEAG 도착. 포함: 교통, 입장료, 점심, 간식·음료. 불포함: 어드벤처 라이딩(ATV, 짚라인, 스카이 바이크 등) - 원하면 입구에서 문의. 날씨나 교통 상황에 따라 일정이 바뀌거나 취소될 수 있습니다.'),
  (3, 'Cebu Ocean Park & SM Seaside Shopping', '세부 오션파크 & SM 시사이드 쇼핑', 1400, true,
   'Departure 13:00 from SMEAG Lobby; leaving Ocean Park at 17:30 (meet at the Ocean Park entrance). Please come 10 minutes early. Included: transportation, entrance fee, snacks & drinks. Not included: snorkeling, stingray interaction, sea trek, fish spa (PHP 100), penguin feeding & photo (PHP 700). Schedule may change or be cancelled due to weather or traffic.',
   '13:00 SMEAG 로비 출발, 17:30 오션파크 출발(오션파크 입구 집합). 10분 전까지 집합해 주세요. 포함: 교통, 입장료, 간식·음료. 불포함: 스노클링, 가오리 체험, 씨트렉, 피쉬 스파(₱100), 펭귄 먹이주기·사진(₱700). 날씨나 교통 상황에 따라 일정이 바뀌거나 취소될 수 있습니다.'),
  (4, 'Anjo World', '안조 월드', 1500, true,
   'Theme park. Departure 12:00 from SMEAG Lobby, back at SMEAG 18:30. Included: Snow World entrance, popcorn & water, transportation, entrance fee, snacks & drinks. Some rides may not be operating. Schedule may change or be cancelled due to weather or traffic.',
   '놀이공원. 12:00 SMEAG 로비 출발, 18:30 SMEAG 도착. 포함: 스노우 월드 입장, 팝콘·물, 교통, 입장료, 간식·음료. 현장 상황에 따라 운영하지 않는 기구가 있을 수 있습니다. 날씨나 교통 상황에 따라 일정이 바뀌거나 취소될 수 있습니다.'),
  (5, 'Bonita Home for Girls (Volunteer)', '보니타 홈 봉사활동', 800, true,
   'Volunteer activity. Departure 13:00 from SMEAG M.P.R, back at SMEAG 18:30. Orientation and consent forms at 13:00, then introductions, presentations, snacks and games. Child protection policy: no photos or videos, no interviewing, no gifts or money, careful words, everything stays confidential.',
   '봉사활동. 13:00 SMEAG M.P.R 출발, 18:30 SMEAG 도착. 13:00 오리엔테이션·동의서 작성 후 자기소개, 발표, 간식, 게임. 아동 보호 정책: 사진·영상 촬영 금지, 인터뷰 금지, 선물·돈 전달 금지, 말 조심, 모든 내용 비밀 유지.'),
  (6, 'Papa Kit''s Marina and Fishing Lagoon', '파파킷츠 (아웃도어)', 1700, true,
   'Departure 13:00 from SMEAG Lobby; leaving Papa Kit''s at 16:30 (meet at the entrance). Included: Ride Them All package (zip line, sky bike, hamster wheel, jungle obstacle, horseback riding, stress wall, wall climbing, hanging bridge - what is open is checked on the day). Not included: swimming pool PHP 150, fishing PHP 150, kayak PHP 250, Silot Bay cruise PHP 850. Bring extra clothes if you want to play in the water.',
   '13:00 SMEAG 로비 출발, 16:30 파파킷츠 출발(입구 집합). 포함: 라이드 뎀 올 패키지(짚라인, 스카이 바이크, 햄스터 휠, 정글 장애물, 승마, 스트레스 월, 암벽 등반, 출렁다리 - 당일 운영 여부는 현장 확인). 불포함: 수영장 ₱150, 낚시 ₱150, 카약 ₱250, 실롯 베이 크루즈 ₱850. 물놀이를 하려면 여벌 옷을 챙겨 주세요.'),
  (7, 'Bluewater Day Use', '블루워터 데이유즈', 2000, true,
   'Bluewater Maribago resort. Departure 09:00 from SMEAG Lobby; leaving Bluewater at 16:00 (meet at the entrance). Included: lunch buffet 11:00-14:00, 1 free drink, swimming pool and outdoor shower, private beach, free cottage, 1 towel per person (return it). SMEAG students: kayak 13:00-15:00, first come first served - ask the manager.',
   '블루워터 마리바고 리조트. 09:00 SMEAG 로비 출발, 16:00 블루워터 출발(입구 집합). 포함: 점심 뷔페 11:00~14:00, 음료 1잔, 수영장·야외 샤워실, 프라이빗 비치, 무료 코티지, 1인 수건 1장(반납). SMEAG 학생 혜택: 카약 13:00~15:00 선착순 - 매니저에게 문의.'),
  (8, 'Basketball', '농구', 0, false,
   'Departure 12:00 from SMEAG Lobby, back at SMEAG 17:00. Two games of 5 vs 5 with snack breaks; students not playing can play volleyball on the next court. First-aid kit ready. Contact your manager and teacher on the day.',
   '12:00 SMEAG 로비 출발, 17:00 SMEAG 도착. 5대5 경기 2게임, 중간 간식 시간. 경기에 참여하지 않는 학생은 옆 코트에서 배구 가능. 구급상자 준비. 당일 매니저·선생님에게 문의.')
),
upd as (
  update public.campus_catalog c
     set title_ko = v.title_ko, detail_en = v.detail_en, detail_ko = v.detail_ko,
         fee = v.fee, fee_unit = 'once', sort = v.sort
    from v
   where c.kind = 'activity' and lower(c.title_en) = lower(v.title_en)
  returning c.id
)
insert into public.campus_catalog (kind, campus, title_en, title_ko, detail_en, detail_ko, fee, fee_unit, active, sort)
select 'activity', 'Capital', v.title_en, v.title_ko, v.detail_en, v.detail_ko, v.fee, 'once', v.active, v.sort
  from v
 where not exists (select 1 from public.campus_catalog c where c.kind = 'activity' and lower(c.title_en) = lower(v.title_en));

select id, sort, title_en, title_ko, fee, campus, active, starts_at from public.campus_catalog where kind = 'activity' order by sort, id;
