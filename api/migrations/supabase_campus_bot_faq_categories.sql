-- SMEAG bot FAQ by category (백문백답): the bot shows category buttons → question buttons → answer.
-- Adds category + question_<lang> columns, replaces the Red Diary topic entries with 64 short Q&As in 8 languages,
-- and puts the older entries into categories. Needs supabase_campus_bot_faq_i18n.sql first. Safe to run more than once.

alter table public.campus_bot_faq
  add column if not exists category text,
  add column if not exists question_ko text,
  add column if not exists question_ja text,
  add column if not exists question_zh text,
  add column if not exists question_cn text,
  add column if not exists question_vi text,
  add column if not exists question_ru text,
  add column if not exists question_es text;

-- Red Diary entries from supabase_campus_bot_faq_red_diary.sql (replaced by the entries below).
delete from public.campus_bot_faq where category is null and question in (
  'What time is curfew?',
  'Can friends or graduates visit me on campus?',
  'How do I apply for a stay-out or trip?',
  'What are the cafeteria (meal) hours?',
  'What are the gym hours?',
  'What is on each floor of the Capital campus?',
  'Where can I use Wi-Fi?',
  'How does the laundry service work?',
  'How do I ask for a room repair?',
  'How much does it cost to replace a room key or e-money card?',
  'How do Saturday activities work?',
  'Can I change my room?',
  'Warning system: how do warnings work?',
  'Academic guide: class schedule, sparta, mock tests and changes',
  'Hospitals: hospital information and phone numbers',
  'What is the schedule for my first days (new students)?',
  'How much are the local fees (SSP, visa, deposit)?',
  'How are electricity and water charged?',
  'How do visa extension, ACR I-card and ECC work?',
  'Who keeps my passport?',
  'How do I extend my course?',
  'Can I hold (pause) my course?',
  'What are the refund rules?',
  'What do I need to do on checkout (graduation)?'
);

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$What time is curfew?$$, $$11:00 PM every day, weekdays and weekends. No one may enter or leave 11:00 PM–5:00 AM. The time is by the guard house clock.$$,
  $$curfew 통금 귀가 門限 門禁 门禁 giới nghiêm комендантский toque$$, 1010, true,
  $$통금이 몇 시예요?$$, $$門限は何時ですか?$$, $$門禁是幾點?$$, $$门禁是几点?$$, $$Giờ giới nghiêm là mấy giờ?$$, $$Во сколько комендантский час?$$, $$¿A qué hora es el toque de queda?$$,
  $$주중·주말 관계없이 매일 밤 11시(23:00)입니다. 23:00~05:00에는 출입할 수 없으며, 시간은 가드하우스 시계 기준입니다.$$,
  $$平日・週末に関係なく毎日23:00です。23:00〜05:00は出入りできません。時間はガードハウスの時計が基準です。$$,
  $$不論平日或週末，每天晚上11點(23:00)。23:00~05:00不得出入，時間以警衛室時鐘為準。$$,
  $$不论平日或周末，每天晚上11点(23:00)。23:00~05:00不得出入，时间以警卫室时钟为准。$$,
  $$23:00 mỗi ngày, kể cả cuối tuần. Từ 23:00 đến 05:00 không được ra vào. Giờ tính theo đồng hồ phòng bảo vệ.$$,
  $$В 23:00 каждый день, в будни и выходные. С 23:00 до 05:00 входить и выходить нельзя. Время — по часам на посту охраны.$$,
  $$A las 23:00 todos los días, entre semana y fines de semana. De 23:00 a 05:00 no se puede entrar ni salir. La hora es la del reloj de la caseta de guardia.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What time is curfew?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$What happens if I come back after curfew?$$, $$You get 1 warning, and you may not be let in until 5:00 AM.$$,
  $$late curfew 늦게 지각 복귀 遅れ 晚歸 晚归 về trễ опоздание tarde$$, 1020, true,
  $$통금보다 늦게 들어오면 어떻게 돼요?$$, $$門限に遅れたらどうなりますか?$$, $$超過門禁時間回來會怎樣?$$, $$超过门禁时间回来会怎样?$$, $$Về sau giờ giới nghiêm thì sao?$$, $$Что будет, если вернуться после комендантского часа?$$, $$¿Qué pasa si vuelvo después del toque de queda?$$,
  $$경고 1회가 부여되고, 05:00까지 교육센터에 들어오지 못할 수 있습니다.$$,
  $$警告1回となり、05:00まで中に入れない場合があります。$$,
  $$會被警告1次，並可能到05:00前都無法進入。$$,
  $$会被警告1次，并可能到05:00前都无法进入。$$,
  $$Bạn bị 1 cảnh cáo và có thể không được vào cho đến 05:00.$$,
  $$Вы получите 1 предупреждение, и вас могут не пустить до 05:00.$$,
  $$Recibes 1 advertencia y es posible que no te dejen entrar hasta las 05:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What happens if I come back after curfew?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Can friends or graduates visit me?$$, $$Yes: Friday 7:00–8:00 PM, and Saturday, Sunday and holidays. Ask the main office for permission first. Visits are only in the 1st-floor cafe (no dorms or classrooms).$$,
  $$visitor visit friend graduate guest 방문 외부인 친구 수료생 訪問 友達 訪客 访客 khách thăm гость visita$$, 1030, true,
  $$친구나 수료생이 방문할 수 있어요?$$, $$友達や修了生が訪ねてきてもいいですか?$$, $$朋友或結業生可以來找我嗎?$$, $$朋友或结业生可以来找我吗?$$, $$Bạn bè hoặc học viên cũ có thể đến thăm không?$$, $$Могут ли друзья или выпускники прийти ко мне?$$, $$¿Pueden visitarme amigos o graduados?$$,
  $$네. 금요일 19:00~20:00, 토·일·공휴일에 가능합니다. 방문 전 메인 오피스에 사전 허가를 받아야 하고, 1층 카페에서만 만날 수 있습니다(기숙사·강의실 출입 금지).$$,
  $$はい。金曜19:00〜20:00と土・日・祝日に可能です。事前にメインオフィスで許可を取り、1階カフェでのみ会えます(寮・教室は立ち入り禁止)。$$,
  $$可以。週五19:00~20:00及週六、週日、假日。須先向主辦公室申請許可，只能在1樓咖啡廳見面(禁止進入宿舍和教室)。$$,
  $$可以。周五19:00~20:00及周六、周日、假日。须先向主办公室申请许可，只能在1楼咖啡厅见面(禁止进入宿舍和教室)。$$,
  $$Có: thứ Sáu 19:00–20:00, thứ Bảy, Chủ nhật và ngày lễ. Phải xin phép văn phòng chính trước. Chỉ gặp ở quán cà phê tầng 1 (không vào ký túc xá, lớp học).$$,
  $$Да: в пятницу 19:00–20:00, а также в субботу, воскресенье и праздники. Сначала получите разрешение в главном офисе. Встречи только в кафе на 1-м этаже (в общежитие и классы нельзя).$$,
  $$Sí: viernes de 19:00 a 20:00, y sábados, domingos y festivos. Pide permiso antes en la oficina principal. Solo en la cafetería del 1.er piso (no en residencias ni aulas).$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can friends or graduates visit me?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$How do I apply for a weekend stay-out?$$, $$Apply in the app (Stay-out permission) or at Office Table 7 before 5:00 PM on Friday. For a holiday, apply before 5:00 PM the day before. No one else can apply for you.$$,
  $$weekend stay out overnight trip 주말 외박 여행 신청 週末 外泊 週末 外宿 周末 cuối tuần ngủ ngoài выходные ночёвка fin de semana dormir fuera$$, 1040, true,
  $$주말 외박은 어떻게 신청해요?$$, $$週末の外泊はどう申請しますか?$$, $$週末外宿怎麼申請?$$, $$周末外宿怎么申请?$$, $$Đăng ký ngủ ngoài cuối tuần thế nào?$$, $$Как оформить ночёвку вне кампуса на выходные?$$, $$¿Cómo pido dormir fuera el fin de semana?$$,
  $$금요일 17:00 전까지 앱의 [외박 신청서] 또는 오피스 7번 테이블에서 신청하세요. 공휴일은 전날 17:00 전까지입니다. 대리 신청은 안 됩니다.$$,
  $$金曜17:00までにアプリの[外泊申請]またはオフィス7番テーブルで申請してください。祝日は前日17:00までです。代理申請はできません。$$,
  $$請在週五17:00前透過App的[外宿申請]或辦公室7號桌申請。假日則在前一天17:00前。不可代為申請。$$,
  $$请在周五17:00前通过App的[外宿申请]或办公室7号桌申请。假日则在前一天17:00前。不可代为申请。$$,
  $$Đăng ký trong ứng dụng (Xin ngủ ngoài) hoặc tại bàn số 7 văn phòng trước 17:00 thứ Sáu. Ngày lễ thì trước 17:00 ngày hôm trước. Không ai được đăng ký thay.$$,
  $$Подайте заявку в приложении (Ночёвка вне кампуса) или у стола 7 в офисе до 17:00 пятницы. Перед праздником — до 17:00 накануне. За вас подать нельзя.$$,
  $$Solicítalo en la app (Permiso para dormir fuera) o en la Mesa 7 de la oficina antes de las 17:00 del viernes. Para un festivo, antes de las 17:00 del día anterior. Nadie puede pedirlo por ti.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I apply for a weekend stay-out?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$How do I apply for a weekday stay-out?$$, $$At Office Table 7, every day 9:00 AM–6:00 PM. One form covers one night.$$,
  $$weekday stay out overnight 평일 외박 平日 外泊 平日 外宿 ngày thường ngủ ngoài будни ночёвка entre semana dormir fuera$$, 1050, true,
  $$평일 외박은 어떻게 신청해요?$$, $$平日の外泊はどう申請しますか?$$, $$平日外宿怎麼申請?$$, $$平日外宿怎么申请?$$, $$Đăng ký ngủ ngoài ngày thường thế nào?$$, $$Как оформить ночёвку вне кампуса в будни?$$, $$¿Cómo pido dormir fuera entre semana?$$,
  $$매일 09:00~18:00에 오피스 7번 테이블에서 신청합니다. 신청서 1장은 1박입니다.$$,
  $$毎日09:00〜18:00にオフィス7番テーブルで申請します。申請書1枚で1泊です。$$,
  $$每天09:00~18:00在辦公室7號桌申請。一張申請書只能外宿一晚。$$,
  $$每天09:00~18:00在办公室7号桌申请。一张申请书只能外宿一晚。$$,
  $$Tại bàn số 7 văn phòng, mỗi ngày 9:00–18:00. Một đơn cho một đêm.$$,
  $$У стола 7 в офисе, ежедневно 9:00–18:00. Одна форма — одна ночь.$$,
  $$En la Mesa 7 de la oficina, todos los días de 9:00 a 18:00. Un formulario cubre una noche.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I apply for a weekday stay-out?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Can I go on a trip for 2 nights or more?$$, $$Yes, but talk to the senior manager first and get approval, and submit the stay-out / travel plan.$$,
  $$trip travel two nights 2박 여행 이상 旅行 2泊 旅行 两晚 兩晚 du lịch 2 đêm поездка 2 ночи viaje 2 noches$$, 1060, true,
  $$2박 이상 여행 가도 돼요?$$, $$2泊以上の旅行に行ってもいいですか?$$, $$可以去旅行兩晚以上嗎?$$, $$可以去旅行两晚以上吗?$$, $$Có được đi du lịch từ 2 đêm trở lên không?$$, $$Можно уехать на 2 ночи и больше?$$, $$¿Puedo irme de viaje 2 noches o más?$$,
  $$가능합니다. 다만 먼저 선임매니저와 상담해서 승인을 받고, 외박·여행 계획서를 제출해야 합니다.$$,
  $$可能です。ただし先にシニアマネージャーと相談して承認を受け、外泊・旅行計画書を提出してください。$$,
  $$可以，但須先與資深經理面談並取得核准，並繳交外宿/旅行計畫書。$$,
  $$可以，但须先与资深经理面谈并获得批准，并提交外宿/旅行计划书。$$,
  $$Được, nhưng phải gặp quản lý cấp cao để được duyệt trước và nộp kế hoạch ngủ ngoài / du lịch.$$,
  $$Можно, но сначала поговорите со старшим менеджером, получите одобрение и сдайте план поездки.$$,
  $$Sí, pero antes habla con el gerente principal, obtén su aprobación y entrega el plan de viaje.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I go on a trip for 2 nights or more?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$What are the cafeteria hours?$$, $$Monday–Saturday: breakfast 7:45–9:00, lunch 11:45–13:00, dinner 17:45–19:00. Sunday: brunch 10:30–13:00.$$,
  $$meal cafeteria breakfast lunch dinner time 식당 밥 식사 아침 점심 저녁 시간 食堂 食事 餐廳 餐厅 吃饭 nhà ăn bữa ăn столовая comedor$$, 1070, true,
  $$식당은 몇 시에 열어요?$$, $$食堂の時間は?$$, $$餐廳幾點開?$$, $$餐厅几点开?$$, $$Nhà ăn mở lúc mấy giờ?$$, $$Какие часы работы столовой?$$, $$¿Cuál es el horario del comedor?$$,
  $$월~토: 조식 07:45~09:00, 중식 11:45~13:00, 석식 17:45~19:00. 일요일은 브런치 10:30~13:00입니다.$$,
  $$月〜土:朝食 07:45〜09:00、昼食 11:45〜13:00、夕食 17:45〜19:00。日曜はブランチ 10:30〜13:00です。$$,
  $$週一~週六:早餐07:45~09:00、午餐11:45~13:00、晚餐17:45~19:00。週日早午餐10:30~13:00。$$,
  $$周一~周六:早餐07:45~09:00、午餐11:45~13:00、晚餐17:45~19:00。周日早午餐10:30~13:00。$$,
  $$Thứ Hai–thứ Bảy: sáng 7:45–9:00, trưa 11:45–13:00, tối 17:45–19:00. Chủ nhật: brunch 10:30–13:00.$$,
  $$Пн–сб: завтрак 7:45–9:00, обед 11:45–13:00, ужин 17:45–19:00. Воскресенье: бранч 10:30–13:00.$$,
  $$Lunes a sábado: desayuno 7:45–9:00, almuerzo 11:45–13:00, cena 17:45–19:00. Domingo: brunch 10:30–13:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What are the cafeteria hours?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$What are the gym hours?$$, $$Every day: Capital 5:00 AM–12:00 midnight, Encanto 6:00 AM–10:00 PM.$$,
  $$gym fitness hours 헬스장 헬스 운동 ジム 健身房 gym тренажёрный gimnasio$$, 1080, true,
  $$헬스장은 몇 시까지 해요?$$, $$ジムは何時までですか?$$, $$健身房開到幾點?$$, $$健身房开到几点?$$, $$Phòng gym mở đến mấy giờ?$$, $$До скольки работает спортзал?$$, $$¿Hasta qué hora abre el gimnasio?$$,
  $$매일 캐피탈 05:00~24:00, 엔칸토 06:00~22:00입니다.$$,
  $$毎日、キャピタル 05:00〜24:00、エンカント 06:00〜22:00です。$$,
  $$每天 Capital 05:00~24:00，Encanto 06:00~22:00。$$,
  $$每天 Capital 05:00~24:00，Encanto 06:00~22:00。$$,
  $$Mỗi ngày: Capital 5:00–24:00, Encanto 6:00–22:00.$$,
  $$Ежедневно: Capital 5:00–24:00, Encanto 6:00–22:00.$$,
  $$Todos los días: Capital 5:00–24:00, Encanto 6:00–22:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What are the gym hours?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select 'Capital', 'life', $$Where can I use Wi-Fi?$$, $$At Capital: the 1st-floor cafe, the whole 2nd floor, and on the 6th floor the self-study room and the gym.$$,
  $$wifi wi-fi internet 와이파이 인터넷 インターネット 網路 网络 mạng интернет$$, 1090, true,
  $$와이파이는 어디서 돼요?$$, $$Wi-Fiはどこで使えますか?$$, $$哪裡有Wi-Fi?$$, $$哪里有Wi-Fi?$$, $$Wi-Fi dùng được ở đâu?$$, $$Где есть Wi-Fi?$$, $$¿Dónde hay Wi-Fi?$$,
  $$캐피탈: 1층 카페, 2층 전체, 6층 자습실(Self Study Room)과 헬스장입니다.$$,
  $$キャピタル:1階カフェ、2階全体、6階の自習室とジムです。$$,
  $$Capital:1樓咖啡廳、2樓全區、6樓自習室和健身房。$$,
  $$Capital:1楼咖啡厅、2楼全区、6楼自习室和健身房。$$,
  $$Capital: quán cà phê tầng 1, toàn bộ tầng 2, phòng tự học và phòng gym tầng 6.$$,
  $$В Capital: кафе на 1-м этаже, весь 2-й этаж, на 6-м этаже — комната самоподготовки и спортзал.$$,
  $$En Capital: la cafetería del 1.er piso, todo el 2.º piso y, en el 6.º, la sala de estudio y el gimnasio.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Where can I use Wi-Fi?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select 'Capital', 'life', $$What is on each floor of the Capital campus?$$, $$1F cafeteria, laundry, coffee shop, Pusan Mart, Busy Bee · 2F classrooms (blocks A & B), main office, theater, Halls 1–3 · 3F male dorm · 4F male/female and family dorm · 5F female and family dorm · 6F classrooms (blocks C & D), official test center, study lounge, gym, table tennis, billiards.$$,
  $$floor building facilities where office theater 층 층별 시설 어디 위치 오피스 극장 階 施設 樓層 楼层 tầng этаж piso$$, 1100, true,
  $$캐피탈 층별로 뭐가 있어요?$$, $$キャピタルの各階には何がありますか?$$, $$Capital每層樓有什麼?$$, $$Capital每层楼有什么?$$, $$Mỗi tầng ở Capital có gì?$$, $$Что есть на этажах Capital?$$, $$¿Qué hay en cada piso de Capital?$$,
  $$1층 식당·세탁·커피숍·부산마트·Busy Bee / 2층 강의실(블록 A&B)·메인 오피스·극장·Hall 1/2/3 / 3층 남학생 기숙사 / 4층 남·여학생·가족 기숙사 / 5층 여학생·가족 기숙사 / 6층 강의실(블록 C&D)·공인시험장·스터디 라운지·헬스장·탁구장·당구장$$,
  $$1階 食堂・ランドリー・コーヒーショップ・釜山マート・Busy Bee/2階 教室(ブロックA&B)・メインオフィス・シアター・Hall 1/2/3/3階 男子寮/4階 男子・女子・家族寮/5階 女子・家族寮/6階 教室(ブロックC&D)・公式試験会場・自習ラウンジ・ジム・卓球・ビリヤード$$,
  $$1樓 餐廳、洗衣、咖啡店、釜山超市、Busy Bee/2樓 教室(A&B區)、主辦公室、劇場、Hall 1/2/3/3樓 男生宿舍/4樓 男女生及家庭宿舍/5樓 女生及家庭宿舍/6樓 教室(C&D區)、官方考場、自習室、健身房、桌球、撞球$$,
  $$1楼 餐厅、洗衣、咖啡店、釜山超市、Busy Bee/2楼 教室(A&B区)、主办公室、剧场、Hall 1/2/3/3楼 男生宿舍/4楼 男女生及家庭宿舍/5楼 女生及家庭宿舍/6楼 教室(C&D区)、官方考场、自习室、健身房、乒乓球、台球$$,
  $$Tầng 1 nhà ăn, giặt ủi, cà phê, Pusan Mart, Busy Bee · Tầng 2 lớp học (khu A & B), văn phòng chính, hội trường, Hall 1–3 · Tầng 3 KTX nam · Tầng 4 KTX nam/nữ, gia đình · Tầng 5 KTX nữ, gia đình · Tầng 6 lớp học (khu C & D), phòng thi chính thức, phòng tự học, gym, bóng bàn, bi-a.$$,
  $$1 эт.: столовая, прачечная, кофейня, Pusan Mart, Busy Bee · 2 эт.: классы (блоки A и B), главный офис, театр, залы 1–3 · 3 эт.: мужское общежитие · 4 эт.: мужское/женское и семейное · 5 эт.: женское и семейное · 6 эт.: классы (блоки C и D), центр официальных экзаменов, зона самоподготовки, спортзал, настольный теннис, бильярд.$$,
  $$1.º comedor, lavandería, cafetería, Pusan Mart, Busy Bee · 2.º aulas (bloques A y B), oficina principal, teatro, Halls 1–3 · 3.º residencia masculina · 4.º residencia masculina/femenina y familiar · 5.º residencia femenina y familiar · 6.º aulas (bloques C y D), centro de exámenes oficiales, sala de estudio, gimnasio, tenis de mesa, billar.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What is on each floor of the Capital campus?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Where do I drop off my laundry?$$, $$At the Laundry Service on the 1st floor, every day 9:00 AM–9:00 PM. Don't send expensive clothes, and check your laundry when you pick it up. If the laundry has to close, it will be announced in advance.$$,
  $$laundry wash clothes 세탁 빨래 세탁물 洗濯 ランドリー 洗衣 giặt ủi прачечная lavandería$$, 1110, true,
  $$세탁은 어디에 맡겨요?$$, $$洗濯物はどこに出しますか?$$, $$衣服要送去哪裡洗?$$, $$衣服要送去哪里洗?$$, $$Gửi đồ giặt ở đâu?$$, $$Куда сдавать вещи в стирку?$$, $$¿Dónde dejo la ropa para lavar?$$,
  $$1층 Laundry Service에서 매일 09:00~21:00에 맡기고 찾습니다. 고가의 옷은 맡기지 말고 찾을 때 바로 확인하세요. 사정으로 문을 닫는 경우 사전에 공지합니다.$$,
  $$1階のLaundry Serviceで毎日09:00〜21:00に預け・受け取りです。高価な衣類は預けず、受け取り時に確認してください。休業する場合は事前にお知らせします。$$,
  $$在1樓 Laundry Service，每天09:00~21:00送洗和領取。請勿送洗高價衣物，領取時當場確認。若暫停營業會事先公告。$$,
  $$在1楼 Laundry Service，每天09:00~21:00送洗和领取。请勿送洗高价衣物，领取时当场确认。若暂停营业会提前公告。$$,
  $$Tại Laundry Service tầng 1, mỗi ngày 9:00–21:00. Không gửi đồ đắt tiền và kiểm tra ngay khi nhận. Nếu phải đóng cửa sẽ thông báo trước.$$,
  $$В Laundry Service на 1-м этаже, ежедневно 9:00–21:00. Не сдавайте дорогую одежду и проверяйте вещи при получении. О закрытии прачечной сообщат заранее.$$,
  $$En el Laundry Service del 1.er piso, todos los días de 9:00 a 21:00. No envíes ropa cara y revísala al recogerla. Si tiene que cerrar, se avisará con antelación.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Where do I drop off my laundry?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Something in my room is broken. What do I do?$$, $$Fill in the request form in front of Office 6 and write the time you want the visit (9:00 AM–8:00 PM). With your consent, staff can come in with the repair worker even when you are out.$$,
  $$repair broken aircon fix 수리 고장 에어컨 시설 修理 故障 エアコン 維修 维修 冷气 空调 sửa chữa ремонт reparación$$, 1120, true,
  $$방에 고장 난 게 있으면 어떻게 해요?$$, $$部屋の物が壊れたらどうすればいいですか?$$, $$房間東西壞了怎麼辦?$$, $$房间东西坏了怎么办?$$, $$Đồ trong phòng bị hỏng thì làm sao?$$, $$В комнате что-то сломалось. Что делать?$$, $$Algo de mi habitación está roto. ¿Qué hago?$$,
  $$오피스 6번 앞에 있는 요청 폼을 작성하고 원하는 방문 시간(09:00~20:00)을 적어 주세요. 동의하면 방에 없을 때도 직원이 수리기사와 함께 들어가 수리할 수 있습니다.$$,
  $$オフィス6番の前にある依頼フォームに記入し、希望の訪問時間(09:00〜20:00)を書いてください。同意があれば不在時もスタッフが修理担当者と入室できます。$$,
  $$請填寫辦公室6號前的申請表，寫上希望的到訪時間(09:00~20:00)。經你同意，即使不在房間員工也可陪同維修人員進房。$$,
  $$请填写办公室6号前的申请表，写上希望的上门时间(09:00~20:00)。经你同意，即使不在房间员工也可陪同维修人员进房。$$,
  $$Điền phiếu yêu cầu đặt trước văn phòng số 6 và ghi giờ muốn được đến (9:00–20:00). Nếu bạn đồng ý, nhân viên có thể cùng thợ vào sửa khi bạn vắng.$$,
  $$Заполните форму заявки у офиса 6 и укажите удобное время (9:00–20:00). С вашего согласия сотрудник может зайти с мастером в ваше отсутствие.$$,
  $$Rellena el formulario delante de la Oficina 6 e indica la hora que prefieres (9:00–20:00). Con tu consentimiento, el personal puede entrar con el técnico aunque no estés.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Something in my room is broken. What do I do?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$I left my key inside my room.$$, $$Ask the main office or the guard to open it.$$,
  $$key locked inside room left 열쇠 두고 문 잠김 방에 鍵 閉じ込め 鑰匙 锁 chìa khóa quên ключ забыл llave dentro$$, 1130, true,
  $$열쇠를 방에 두고 나왔어요.$$, $$鍵を部屋に置いたまま出てしまいました。$$, $$我把鑰匙忘在房間裡了。$$, $$我把钥匙忘在房间里了。$$, $$Tôi để quên chìa khóa trong phòng.$$, $$Я оставил ключ в комнате.$$, $$Dejé la llave dentro de mi habitación.$$,
  $$메인 오피스나 가드에게 문의하세요.$$,
  $$メインオフィスかガードに連絡してください。$$,
  $$請找主辦公室或警衛幫忙開門。$$,
  $$请找主办公室或警卫帮忙开门。$$,
  $$Hãy nhờ văn phòng chính hoặc bảo vệ mở cửa.$$,
  $$Обратитесь в главный офис или к охране.$$,
  $$Pide a la oficina principal o al guardia que te abran.$$
where not exists (select 1 from public.campus_bot_faq where question = 'I left my key inside my room.');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$I lost my room key.$$, $$Ask for a new key at the main office. The replacement costs ₱300.$$,
  $$lost key room key replace fee 열쇠 분실 재발급 비용 鍵 紛失 鑰匙 遺失 钥匙 丢失 mất chìa khóa потерял ключ perdí la llave$$, 1140, true,
  $$방 열쇠를 잃어버렸어요.$$, $$部屋の鍵をなくしました。$$, $$我的房間鑰匙不見了。$$, $$我的房间钥匙丢了。$$, $$Tôi bị mất chìa khóa phòng.$$, $$Я потерял ключ от комнаты.$$, $$Perdí la llave de mi habitación.$$,
  $$메인 오피스에서 재발급을 신청하세요. 재발급 비용은 300페소입니다.$$,
  $$メインオフィスで再発行を申請してください。再発行費用は300ペソです。$$,
  $$請到主辦公室申請補發，費用300披索。$$,
  $$请到主办公室申请补办，费用300比索。$$,
  $$Đăng ký làm lại tại văn phòng chính. Phí ₱300.$$,
  $$Закажите новый ключ в главном офисе. Стоимость ₱300.$$,
  $$Pide una llave nueva en la oficina principal. Cuesta ₱300.$$
where not exists (select 1 from public.campus_bot_faq where question = 'I lost my room key.');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Can I change my room?$$, $$Apply by Wednesday each week, in the app (Room change) or with the admin manager. Each change costs ₱500.$$,
  $$room change move roommate 방 이동 바꾸고 룸메이트 部屋 変更 換房 换房 đổi phòng смена комнаты cambio de habitación$$, 1150, true,
  $$방을 바꾸고 싶어요.$$, $$部屋を変えたいです。$$, $$我想換房間。$$, $$我想换房间。$$, $$Tôi muốn đổi phòng.$$, $$Я хочу сменить комнату.$$, $$Quiero cambiar de habitación.$$,
  $$매주 수요일까지 앱의 [방 이동] 또는 행정매니저에게 신청하세요. 이동할 때마다 500페소입니다.$$,
  $$毎週水曜日までにアプリの[部屋移動]または管理マネージャーに申請してください。移動ごとに500ペソです。$$,
  $$每週三前透過App的[換房]或向行政經理申請。每次500披索。$$,
  $$每周三前通过App的[换房]或向行政经理申请。每次500比索。$$,
  $$Đăng ký trước thứ Tư hằng tuần trong ứng dụng (Đổi phòng) hoặc với quản lý hành chính. Mỗi lần ₱500.$$,
  $$Подайте заявку до среды в приложении (Смена комнаты) или у административного менеджера. Каждая смена — ₱500.$$,
  $$Solicítalo antes del miércoles en la app (Cambio de habitación) o con el gerente administrativo. Cada cambio cuesta ₱500.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I change my room?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$How do I join the Saturday activity?$$, $$Sign up and pay by 5:00 PM on Friday. The place changes every week; see the life board and the notices in the elevators. SMEAG is not responsible for accidents outside the campus.$$,
  $$activity saturday sign up 액티비티 토요일 신청 アクティビティ 土曜 活動 週六 周六 hoạt động thứ bảy активности суббота actividades sábado$$, 1160, true,
  $$토요일 액티비티는 어떻게 신청해요?$$, $$土曜日のアクティビティはどう申し込みますか?$$, $$週六活動怎麼報名?$$, $$周六活动怎么报名?$$, $$Đăng ký hoạt động thứ Bảy thế nào?$$, $$Как записаться на субботнюю активность?$$, $$¿Cómo me apunto a la actividad del sábado?$$,
  $$금요일 오후 5시 전까지 신청과 결제를 하세요. 장소는 매주 바뀌며 생활 게시판과 엘리베이터 공지에서 확인할 수 있습니다. 교육센터 외부에서의 사고는 교육센터가 책임지지 않습니다.$$,
  $$金曜17:00までに申し込みと支払いをしてください。場所は毎週変わり、生活掲示板とエレベーターの掲示で確認できます。校外での事故は学校の責任外です。$$,
  $$請在週五17:00前報名並付款。地點每週不同，請看生活公告欄和電梯公告。校外發生的事故學校不負責。$$,
  $$请在周五17:00前报名并付款。地点每周不同，请看生活公告栏和电梯公告。校外发生的事故学校不负责。$$,
  $$Đăng ký và thanh toán trước 17:00 thứ Sáu. Địa điểm thay đổi hằng tuần, xem bảng tin sinh hoạt và thông báo trong thang máy. Trường không chịu trách nhiệm tai nạn bên ngoài.$$,
  $$Запишитесь и оплатите до 17:00 пятницы. Место меняется каждую неделю — смотрите доску объявлений и лифты. SMEAG не отвечает за происшествия вне кампуса.$$,
  $$Inscríbete y paga antes de las 17:00 del viernes. El lugar cambia cada semana; mira el tablón y los avisos de los ascensores. SMEAG no responde de accidentes fuera del campus.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I join the Saturday activity?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Can I visit another student's room?$$, $$No. Visiting another student's room is 1 warning even if they are the same sex. Entering a room of the opposite sex or the family floor means expulsion for both students.$$,
  $$other room visit friend room same sex 다른 방 친구 방 방문 他の部屋 別人房間 别人房间 phòng khác другая комната otra habitación$$, 1170, true,
  $$다른 학생 방에 놀러 가도 돼요?$$, $$他の学生の部屋に遊びに行ってもいいですか?$$, $$可以去其他同學的房間嗎?$$, $$可以去其他同学的房间吗?$$, $$Có được sang phòng học viên khác không?$$, $$Можно ходить в комнату другого студента?$$, $$¿Puedo ir a la habitación de otro estudiante?$$,
  $$안 됩니다. 동성이라도 본인 방 이외의 다른 방을 방문하면 경고 1회입니다. 이성이나 가족 기숙사 방에 들어가면 두 사람 모두 퇴교입니다.$$,
  $$できません。同性でも自分以外の部屋を訪問すると警告1回です。異性や家族寮の部屋に入ると2人とも退学です。$$,
  $$不行。即使是同性，進入自己以外的房間也會警告1次。進入異性或家庭宿舍房間，兩人都會退學。$$,
  $$不行。即使是同性，进入自己以外的房间也会警告1次。进入异性或家庭宿舍房间，两人都会退学。$$,
  $$Không. Vào phòng người khác bị 1 cảnh cáo dù cùng giới. Vào phòng khác giới hoặc tầng gia đình thì cả hai bị đuổi học.$$,
  $$Нет. Посещение чужой комнаты — 1 предупреждение, даже если это человек вашего пола. Вход в комнату противоположного пола или на семейный этаж — отчисление обоих.$$,
  $$No. Entrar en la habitación de otro es 1 advertencia aunque sea del mismo sexo. Entrar en una habitación del sexo opuesto o del piso familiar supone la expulsión de ambos.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I visit another student''s room?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'life', $$Where can I smoke?$$, $$Only in the designated smoking areas. Smoking in the dorm or anywhere else (including e-cigarettes) is 2 warnings.$$,
  $$smoke smoking cigarette vape e-cigarette 담배 흡연 전자담배 タバコ 喫煙 吸菸 吸烟 抽烟 hút thuốc курить fumar$$, 1180, true,
  $$담배는 어디서 피울 수 있어요?$$, $$タバコはどこで吸えますか?$$, $$哪裡可以抽菸?$$, $$哪里可以抽烟?$$, $$Hút thuốc ở đâu?$$, $$Где можно курить?$$, $$¿Dónde puedo fumar?$$,
  $$지정된 흡연 장소에서만 가능합니다. 기숙사나 그 외 장소에서 흡연하면(전자담배 포함) 경고 2회입니다.$$,
  $$指定の喫煙場所のみです。寮やそれ以外の場所での喫煙(電子タバコ含む)は警告2回です。$$,
  $$只能在指定吸菸區。在宿舍或其他地方吸菸(含電子菸)會警告2次。$$,
  $$只能在指定吸烟区。在宿舍或其他地方吸烟(含电子烟)会警告2次。$$,
  $$Chỉ ở khu vực hút thuốc được chỉ định. Hút trong ký túc xá hoặc nơi khác (kể cả thuốc lá điện tử) bị 2 cảnh cáo.$$,
  $$Только в отведённых местах. Курение в общежитии или в других местах (включая электронные сигареты) — 2 предупреждения.$$,
  $$Solo en las zonas habilitadas. Fumar en la residencia u otro lugar (incluido el cigarrillo electrónico) son 2 advertencias.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Where can I smoke?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select 'Capital', 'academic', $$What time do classes start and end?$$, $$Regular classes run 8:40 AM–6:05 PM, Monday to Friday: 1st 8:40, 2nd 9:30, 3rd 10:25, 4th 11:15, 5th 13:00, 6th 13:50, 7th 14:45, 8th 15:35, 9th 16:30, 10th 17:20.$$,
  $$class time start end schedule timetable 수업 시간 시작 끝 시간표 授業 時間割 上課 課表 课表 giờ học расписание horario clases$$, 1190, true,
  $$수업은 몇 시에 시작하고 끝나요?$$, $$授業は何時に始まって何時に終わりますか?$$, $$幾點開始上課、幾點下課?$$, $$几点开始上课、几点下课?$$, $$Lớp học bắt đầu và kết thúc lúc mấy giờ?$$, $$Во сколько начинаются и заканчиваются занятия?$$, $$¿A qué hora empiezan y terminan las clases?$$,
  $$정규수업은 월~금 08:40~18:05입니다. 1교시 08:40, 2교시 09:30, 3교시 10:25, 4교시 11:15, 5교시 13:00, 6교시 13:50, 7교시 14:45, 8교시 15:35, 9교시 16:30, 10교시 17:20$$,
  $$正規授業は月〜金 08:40〜18:05です。1限08:40、2限09:30、3限10:25、4限11:15、5限13:00、6限13:50、7限14:45、8限15:35、9限16:30、10限17:20$$,
  $$正規課程週一~週五 08:40~18:05:第1堂08:40、第2堂09:30、第3堂10:25、第4堂11:15、第5堂13:00、第6堂13:50、第7堂14:45、第8堂15:35、第9堂16:30、第10堂17:20$$,
  $$正规课程周一~周五 08:40~18:05:第1节08:40、第2节09:30、第3节10:25、第4节11:15、第5节13:00、第6节13:50、第7节14:45、第8节15:35、第9节16:30、第10节17:20$$,
  $$Lớp chính khóa thứ Hai–thứ Sáu 8:40–18:05: tiết 1 8:40, tiết 2 9:30, tiết 3 10:25, tiết 4 11:15, tiết 5 13:00, tiết 6 13:50, tiết 7 14:45, tiết 8 15:35, tiết 9 16:30, tiết 10 17:20.$$,
  $$Обычные занятия пн–пт 8:40–18:05: 1-е 8:40, 2-е 9:30, 3-е 10:25, 4-е 11:15, 5-е 13:00, 6-е 13:50, 7-е 14:45, 8-е 15:35, 9-е 16:30, 10-е 17:20.$$,
  $$Las clases regulares son de lunes a viernes, 8:40–18:05: 1.ª 8:40, 2.ª 9:30, 3.ª 10:25, 4.ª 11:15, 5.ª 13:00, 6.ª 13:50, 7.ª 14:45, 8.ª 15:35, 9.ª 16:30, 10.ª 17:20.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What time do classes start and end?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$How long is one class?$$, $$45 minutes.$$,
  $$class length minutes 몇 분 수업 시간 45 分 分鐘 分钟 phút минут minutos$$, 1200, true,
  $$수업 하나는 몇 분이에요?$$, $$1コマは何分ですか?$$, $$一堂課多久?$$, $$一节课多久?$$, $$Một tiết học bao lâu?$$, $$Сколько длится одно занятие?$$, $$¿Cuánto dura una clase?$$,
  $$45분입니다.$$,
  $$45分です。$$,
  $$45分鐘。$$,
  $$45分钟。$$,
  $$45 phút.$$,
  $$45 минут.$$,
  $$45 minutos.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How long is one class?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$When is Morning Sparta?$$, $$6:40–8:00 AM, Monday to Friday (vocabulary and grammar). It is mandatory for IELTS, TOEIC and TOEFL students.$$,
  $$morning sparta time 모닝 스파르타 아침 朝 スパルタ 早晨 斯巴達 斯巴达 sparta sáng утренняя sparta mañana$$, 1210, true,
  $$모닝 스파르타는 언제예요?$$, $$モーニングスパルタはいつですか?$$, $$早晨斯巴達是什麼時候?$$, $$早晨斯巴达是什么时候?$$, $$Sparta sáng lúc nào?$$, $$Когда утренняя Sparta?$$, $$¿Cuándo es la Sparta de mañana?$$,
  $$월~금 06:40~08:00(단어·문법)입니다. IELTS·TOEIC·TOEFL 학생은 필수로 참석해야 합니다.$$,
  $$月〜金 06:40〜08:00(単語・文法)です。IELTS・TOEIC・TOEFLの学生は必須です。$$,
  $$週一~週五 06:40~08:00(單字與文法)。IELTS、TOEIC、TOEFL學生必須參加。$$,
  $$周一~周五 06:40~08:00(单词和语法)。IELTS、TOEIC、TOEFL学生必须参加。$$,
  $$6:40–8:00 sáng, thứ Hai–thứ Sáu (từ vựng & ngữ pháp). Bắt buộc với học viên IELTS, TOEIC, TOEFL.$$,
  $$6:40–8:00, пн–пт (лексика и грамматика). Обязательна для студентов IELTS, TOEIC и TOEFL.$$,
  $$6:40–8:00, de lunes a viernes (vocabulario y gramática). Obligatoria para estudiantes de IELTS, TOEIC y TOEFL.$$
where not exists (select 1 from public.campus_bot_faq where question = 'When is Morning Sparta?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$When is Evening Sparta?$$, $$7:00–8:35 PM, Monday to Wednesday (exam skills and techniques).$$,
  $$evening sparta night 이브닝 스파르타 저녁 夜 イブニング 晚間 晚间 斯巴達 sparta tối вечерняя sparta noche$$, 1220, true,
  $$이브닝 스파르타는 언제예요?$$, $$イブニングスパルタはいつですか?$$, $$晚間斯巴達是什麼時候?$$, $$晚间斯巴达是什么时候?$$, $$Sparta tối lúc nào?$$, $$Когда вечерняя Sparta?$$, $$¿Cuándo es la Sparta de noche?$$,
  $$월~수 19:00~20:35(공인시험 대비 스킬과 테크닉)입니다.$$,
  $$月〜水 19:00〜20:35(公式試験対策)です。$$,
  $$週一~週三 19:00~20:35(官方考試技巧)。$$,
  $$周一~周三 19:00~20:35(官方考试技巧)。$$,
  $$19:00–20:35, thứ Hai–thứ Tư (kỹ năng làm bài thi).$$,
  $$19:00–20:35, пн–ср (навыки и техники для экзаменов).$$,
  $$19:00–20:35, de lunes a miércoles (técnicas para el examen).$$
where not exists (select 1 from public.campus_bot_faq where question = 'When is Evening Sparta?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$What if I'm late for class?$$, $$More than 5 minutes late counts as absent, and you can't join that class.$$,
  $$late class minutes 지각 늦으면 遅刻 遲到 迟到 đi trễ опоздание llegar tarde$$, 1230, true,
  $$수업에 지각하면 어떻게 돼요?$$, $$授業に遅刻したらどうなりますか?$$, $$上課遲到會怎樣?$$, $$上课迟到会怎样?$$, $$Đi học trễ thì sao?$$, $$Что будет, если опоздать на занятие?$$, $$¿Qué pasa si llego tarde a clase?$$,
  $$수업 시작 후 5분이 지나면 결석 처리되고 그 수업에 들어갈 수 없습니다.$$,
  $$開始から5分を過ぎると欠席扱いになり、その授業には入れません。$$,
  $$超過5分鐘算缺席，且不能進該堂課。$$,
  $$超过5分钟算缺勤，并且不能进该节课。$$,
  $$Trễ quá 5 phút tính là vắng và không được vào lớp đó.$$,
  $$Опоздание больше чем на 5 минут считается пропуском, и на занятие не пускают.$$,
  $$Más de 5 minutos tarde cuenta como falta y no puedes entrar a esa clase.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What if I''m late for class?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$When is the weekly mock test?$$, $$Every Thursday at 7:00 PM sharp, by the guard house clock. You can't enter after it starts. Missing it is 1 warning each time.$$,
  $$weekly mock test thursday exam 주간 모의시험 목요일 시험 模擬試験 木曜 模擬考 模拟考 週四 周四 thi thử пробный тест examen de práctica$$, 1240, true,
  $$주간 모의시험은 언제예요?$$, $$週間模擬試験はいつですか?$$, $$每週模擬考是什麼時候?$$, $$每周模拟考是什么时候?$$, $$Thi thử hằng tuần lúc nào?$$, $$Когда еженедельный пробный тест?$$, $$¿Cuándo es el examen de práctica semanal?$$,
  $$매주 목요일 19:00 정각(가드하우스 시계 기준)입니다. 시작 후에는 입실할 수 없고, 미응시하면 횟수당 경고 1회입니다.$$,
  $$毎週木曜19:00ちょうど(ガードハウスの時計基準)です。開始後は入室できず、未受験は1回ごとに警告1回です。$$,
  $$每週四19:00準時(以警衛室時鐘為準)。開始後不得入場，缺考每次警告1次。$$,
  $$每周四19:00准时(以警卫室时钟为准)。开始后不得入场，缺考每次警告1次。$$,
  $$Thứ Năm hằng tuần, 19:00 đúng (theo đồng hồ phòng bảo vệ). Bắt đầu rồi không được vào. Bỏ thi mỗi lần bị 1 cảnh cáo.$$,
  $$Каждый четверг ровно в 19:00 по часам охраны. После начала вход закрыт. Каждый пропуск — 1 предупреждение.$$,
  $$Cada jueves a las 19:00 en punto, según el reloj de la caseta de guardia. No se entra una vez empezado. Faltar es 1 advertencia cada vez.$$
where not exists (select 1 from public.campus_bot_faq where question = 'When is the weekly mock test?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$Do I take the mock test in my first week?$$, $$If your first class was on a Wednesday or Thursday, the first week's test is optional. Otherwise you must take it.$$,
  $$first week mock test new 첫 주 모의시험 신입 初週 模擬試験 第一週 模擬考 第一周 tuần đầu thi thử первая неделя тест primera semana$$, 1250, true,
  $$첫 주에도 모의시험을 봐야 해요?$$, $$最初の週も模擬試験を受けますか?$$, $$第一週也要考模擬考嗎?$$, $$第一周也要考模拟考吗?$$, $$Tuần đầu có phải thi thử không?$$, $$Нужно ли сдавать пробный тест в первую неделю?$$, $$¿Tengo que hacer el examen de práctica la primera semana?$$,
  $$수요일이나 목요일에 첫 수업을 시작했다면 첫 주 시험은 선택입니다. 그 외에는 응시해야 합니다.$$,
  $$水曜か木曜に初回授業を始めた場合、初週の試験は任意です。それ以外は受験が必要です。$$,
  $$如果你是週三或週四才開始上課，第一週可自由參加；其他情況都必須參加。$$,
  $$如果你是周三或周四才开始上课，第一周可自由参加；其他情况都必须参加。$$,
  $$Nếu bạn bắt đầu học vào thứ Tư hoặc thứ Năm thì tuần đầu không bắt buộc. Còn lại phải thi.$$,
  $$Если ваше первое занятие было в среду или четверг, тест первой недели — по желанию. В остальных случаях он обязателен.$$,
  $$Si tu primera clase fue miércoles o jueves, el de la primera semana es opcional. Si no, es obligatorio.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Do I take the mock test in my first week?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$When is the graduation ceremony?$$, $$Every Friday 6:00–7:00 PM (speeches and activity).$$,
  $$graduation ceremony speech friday 수료식 졸업식 스피치 금요일 修了式 結業式 结业式 lễ tốt nghiệp выпускной graduación$$, 1260, true,
  $$수료식은 언제예요?$$, $$修了式はいつですか?$$, $$結業式是什麼時候?$$, $$结业式是什么时候?$$, $$Lễ tốt nghiệp lúc nào?$$, $$Когда выпускная церемония?$$, $$¿Cuándo es la ceremonia de graduación?$$,
  $$매주 금요일 18:00~19:00(스피치 및 액티비티)입니다.$$,
  $$毎週金曜18:00〜19:00(スピーチとアクティビティ)です。$$,
  $$每週五18:00~19:00(演講與活動)。$$,
  $$每周五18:00~19:00(演讲和活动)。$$,
  $$Thứ Sáu hằng tuần 18:00–19:00 (phát biểu và hoạt động).$$,
  $$Каждую пятницу 18:00–19:00 (речи и активность).$$,
  $$Cada viernes de 18:00 a 19:00 (discursos y actividad).$$
where not exists (select 1 from public.campus_bot_faq where question = 'When is the graduation ceremony?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$How do I change my teacher or class time?$$, $$Talk to your SA teacher and fill in the change form on Thursday, 9:00 AM–6:00 PM. It is free. You can change once every 2 weeks, up to 2 classes. Students with fewer warnings, longer stays and better attendance get priority.$$,
  $$change teacher class time 선생님 변경 바꾸고 수업 변경 시간 先生 変更 換老師 换老师 đổi giáo viên сменить преподавателя cambiar profesor$$, 1270, true,
  $$선생님이나 수업 시간을 바꾸고 싶어요.$$, $$先生や授業時間を変えたいです。$$, $$我想換老師或上課時間。$$, $$我想换老师或上课时间。$$, $$Tôi muốn đổi giáo viên hoặc giờ học.$$, $$Как сменить преподавателя или время занятия?$$, $$¿Cómo cambio de profesor o de horario?$$,
  $$매주 목요일 09:00~18:00에 SA 선생님과 면담 후 변경신청서를 작성하세요. 비용은 없습니다. 2주에 1회, 최대 2개 수업까지 바꿀 수 있고, 경고 횟수·장기 재학·출석률 순으로 우선순위가 정해집니다.$$,
  $$毎週木曜09:00〜18:00にSA先生と面談し、変更申請書を書いてください。費用はかかりません。2週間に1回、最大2コマまで変更でき、警告回数・在籍期間・出席率の順で優先されます。$$,
  $$每週四09:00~18:00與SA老師面談後填寫換課申請表，免費。每2週可換1次，最多2堂，依警告次數、在學時間、出席率排定優先順序。$$,
  $$每周四09:00~18:00与SA老师面谈后填写换课申请表，免费。每2周可换1次，最多2节，按警告次数、在读时间、出勤率排定优先顺序。$$,
  $$Gặp giáo viên SA và điền đơn vào thứ Năm 9:00–18:00. Miễn phí. Được đổi 2 tuần 1 lần, tối đa 2 lớp. Ưu tiên người ít cảnh cáo, học lâu và đi học đều.$$,
  $$Поговорите с SA-преподавателем и заполните форму в четверг 9:00–18:00. Бесплатно. Менять можно раз в 2 недели, до 2 занятий. Приоритет — у тех, у кого меньше предупреждений, дольше срок и лучше посещаемость.$$,
  $$Habla con tu profesor SA y rellena el formulario el jueves de 9:00 a 18:00. Es gratis. Puedes cambiar una vez cada 2 semanas, hasta 2 clases. Tienen prioridad quienes tienen menos advertencias, más tiempo y mejor asistencia.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I change my teacher or class time?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$Can I change my course?$$, $$Yes. Apply Monday–Wednesday at the office. It costs ₱500, plus any price difference. You must meet the entry level of the new course.$$,
  $$change course ielts toeic esl 코스 변경 바꾸고 コース 変更 課程 变更 換課程 đổi khóa сменить курс cambiar curso$$, 1280, true,
  $$코스를 바꾸고 싶어요.$$, $$コースを変えたいです。$$, $$我想換課程。$$, $$我想换课程。$$, $$Tôi muốn đổi khóa học.$$, $$Можно сменить курс?$$, $$¿Puedo cambiar de curso?$$,
  $$가능합니다. 월~수요일에 오피스에서 신청하세요. 변경비 500페소가 부과되고 코스 차액을 납부해야 합니다. 새 코스의 입교 조건을 충족해야 합니다.$$,
  $$可能です。月〜水曜にオフィスで申請してください。変更費500ペソとコースの差額がかかります。新しいコースの入学条件を満たす必要があります。$$,
  $$可以。週一~週三到辦公室申請，變更費500披索並補課程差價。須符合新課程的入學條件。$$,
  $$可以。周一~周三到办公室申请，变更费500比索并补课程差价。须符合新课程的入学条件。$$,
  $$Được. Đăng ký thứ Hai–thứ Tư tại văn phòng. Phí ₱500 và trả phần chênh lệch giá. Phải đạt điều kiện đầu vào của khóa mới.$$,
  $$Да. Подайте заявку в офисе с понедельника по среду. Стоимость ₱500 плюс разница в цене. Нужно соответствовать входному уровню нового курса.$$,
  $$Sí. Solicítalo de lunes a miércoles en la oficina. Cuesta ₱500 más la diferencia de precio. Debes cumplir el nivel de entrada del nuevo curso.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I change my course?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$Can I change my level?$$, $$Yes, apply Monday–Wednesday. Inside ESL it is free; other level changes cost ₱500 (several changes at once are charged ₱500 only once). You must meet the entry level. Module changes are only for IELTS.$$,
  $$change level up 레벨 변경 레벨업 올리고 レベル 変更 級別 级别 đổi trình độ сменить уровень cambiar nivel$$, 1290, true,
  $$레벨을 바꾸고 싶어요.$$, $$レベルを変えたいです。$$, $$我想換級別。$$, $$我想换级别。$$, $$Tôi muốn đổi trình độ.$$, $$Можно сменить уровень?$$, $$¿Puedo cambiar de nivel?$$,
  $$월~수요일에 신청하면 됩니다. ESL 안에서 레벨 변경은 무료이고, 그 외는 500페소입니다(여러 항목을 동시에 바꿔도 1회만 부과). 입교 조건을 충족해야 하며, 모듈 변경은 IELTS만 가능합니다.$$,
  $$月〜水曜に申請してください。ESL内のレベル変更は無料、それ以外は500ペソです(複数同時でも1回分)。入学条件を満たす必要があり、モジュール変更はIELTSのみです。$$,
  $$週一~週三申請。ESL內的級別變更免費，其他為500披索(同時多項只收1次)。須符合入學條件，模組變更僅限IELTS。$$,
  $$周一~周三申请。ESL内的级别变更免费，其他为500比索(同时多项只收1次)。须符合入学条件，模块变更仅限IELTS。$$,
  $$Được, đăng ký thứ Hai–thứ Tư. Trong ESL miễn phí; trường hợp khác ₱500 (đổi nhiều mục cùng lúc chỉ tính 1 lần). Phải đạt điều kiện đầu vào. Đổi module chỉ áp dụng cho IELTS.$$,
  $$Да, подача пн–ср. Внутри ESL бесплатно, иначе ₱500 (несколько изменений сразу — ₱500 один раз). Нужно соответствовать входному уровню. Смена модуля — только в IELTS.$$,
  $$Sí, solicítalo de lunes a miércoles. Dentro de ESL es gratis; en otros casos ₱500 (varios cambios a la vez se cobran una sola vez). Debes cumplir el nivel de entrada. El cambio de módulo solo existe en IELTS.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I change my level?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$Can I add extra 1:1 classes?$$, $$Yes, if a teacher is free. Daytime: 5 times a week ₱5,000. Night: 3 times a week ₱3,000. You can arrange the teacher, schedule and content. No classes on holidays, and no refund if you cancel.$$,
  $$extra class additional 1:1 one on one price 추가 수업 1:1 비용 追加授業 加課 加课 lớp thêm доп занятия clase extra$$, 1300, true,
  $$1:1 수업을 추가할 수 있어요?$$, $$1:1授業を追加できますか?$$, $$可以加1:1課嗎?$$, $$可以加1:1课吗?$$, $$Có học thêm lớp 1:1 được không?$$, $$Можно добавить занятия 1:1?$$, $$¿Puedo añadir clases 1:1 extra?$$,
  $$가능한 강사가 있으면 됩니다. 주간 주 5회 5,000페소, 야간 주 3회 3,000페소입니다. 원하는 강사와 일정·내용을 조정할 수 있습니다. 공휴일에는 수업이 없고, 취소 시 환불되지 않습니다.$$,
  $$空いている講師がいれば可能です。日中 週5回5,000ペソ、夜間 週3回3,000ペソ。講師・日程・内容は調整できます。祝日は授業がなく、キャンセル時の返金はありません。$$,
  $$有空堂老師就可以。白天每週5次5,000披索，晚上每週3次3,000披索。可與老師協調時間和內容。假日不上課，取消不退費。$$,
  $$有空闲老师就可以。白天每周5次5,000比索，晚上每周3次3,000比索。可与老师协调时间和内容。假日不上课，取消不退费。$$,
  $$Được, nếu có giáo viên trống. Ban ngày 5 buổi/tuần ₱5,000, buổi tối 3 buổi/tuần ₱3,000. Có thể chọn giáo viên, lịch và nội dung. Ngày lễ không học, hủy không hoàn tiền.$$,
  $$Да, если есть свободный преподаватель. Днём 5 раз в неделю ₱5,000, вечером 3 раза в неделю ₱3,000. Преподавателя, время и содержание можно согласовать. В праздники занятий нет, при отмене деньги не возвращаются.$$,
  $$Sí, si hay un profesor libre. De día: 5 veces por semana ₱5,000. De noche: 3 veces por semana ₱3,000. Puedes acordar profesor, horario y contenido. No hay clase en festivos y no se reembolsa si cancelas.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I add extra 1:1 classes?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$Are there classes on public holidays?$$, $$No regular classes. Make-up group classes (movies/drama, IELTS, TOEIC, TOEFL etc.) may be offered and are posted on the academic board.$$,
  $$holiday class public holiday 공휴일 수업 휴일 祝日 授業 假日 上課 ngày lễ học праздник занятия festivo clase$$, 1310, true,
  $$공휴일에도 수업해요?$$, $$祝日も授業がありますか?$$, $$假日有上課嗎?$$, $$假日有上课吗?$$, $$Ngày lễ có học không?$$, $$Есть ли занятия в праздники?$$, $$¿Hay clases en festivos?$$,
  $$정규수업은 없습니다. 대체 그룹 수업(영화·드라마, IELTS, TOEIC, TOEFL 등)이 있을 수 있으며 아카데믹 게시판에 미리 공지됩니다.$$,
  $$正規授業はありません。振替のグループ授業(映画・ドラマ、IELTS、TOEIC、TOEFLなど)がある場合はアカデミック掲示板でお知らせします。$$,
  $$沒有正規課程。可能會有補課團體課(電影/影集、IELTS、TOEIC、TOEFL等)，會公告在學術公告欄。$$,
  $$没有正规课程。可能会有补课小组课(电影/电视剧、IELTS、TOEIC、TOEFL等)，会公告在学术公告栏。$$,
  $$Không có lớp chính khóa. Có thể có lớp nhóm thay thế (phim, IELTS, TOEIC, TOEFL…), thông báo trên bảng tin học tập.$$,
  $$Обычных занятий нет. Могут быть групповые замены (фильмы, IELTS, TOEIC, TOEFL и др.) — о них сообщают на учебной доске.$$,
  $$No hay clases regulares. Puede haber clases de grupo sustitutas (películas, IELTS, TOEIC, TOEFL, etc.), que se anuncian en el tablón académico.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Are there classes on public holidays?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$How do I get a certificate?$$, $$You get one if you attend at least 80% of your classes.$$,
  $$certificate attendance completion 수료증 출석 修了証 結業證書 结业证书 chứng chỉ сертификат certificado$$, 1320, true,
  $$수료증은 어떻게 받아요?$$, $$修了証はどうやってもらえますか?$$, $$怎麼拿到結業證書?$$, $$怎么拿到结业证书?$$, $$Làm sao nhận chứng chỉ?$$, $$Как получить сертификат?$$, $$¿Cómo obtengo el certificado?$$,
  $$출석률 80% 이상이면 발급됩니다.$$,
  $$出席率80%以上で発行されます。$$,
  $$出席率達80%以上即可領取。$$,
  $$出勤率达到80%以上即可领取。$$,
  $$Được cấp nếu đi học từ 80% trở lên.$$,
  $$Выдаётся при посещаемости не ниже 80%.$$,
  $$Se entrega si asistes al menos al 80% de las clases.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I get a certificate?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$When do I get my level test result and timetable?$$, $$The next morning (day 2) at 8:00 AM from your SA teacher, in the theater.$$,
  $$level test result timetable first day 레벨테스트 결과 시간표 언제 レベルテスト 結果 分級測驗 分级测试 kết quả kiểm tra результат теста resultado prueba$$, 1330, true,
  $$레벨테스트 결과랑 시간표는 언제 받아요?$$, $$レベルテストの結果と時間割はいつもらえますか?$$, $$分級測驗結果和課表什麼時候拿?$$, $$分级测试结果和课表什么时候拿?$$, $$Khi nào nhận kết quả kiểm tra và thời khóa biểu?$$, $$Когда я получу результат теста и расписание?$$, $$¿Cuándo recibo el resultado de la prueba y mi horario?$$,
  $$다음 날(2일차) 아침 08:00에 극장에서 SA 선생님에게 받습니다.$$,
  $$翌日(2日目)の朝08:00にシアターでSA先生から受け取ります。$$,
  $$隔天(第2天)早上08:00在劇場向SA老師領取。$$,
  $$第二天(第2天)早上08:00在剧场向SA老师领取。$$,
  $$Sáng hôm sau (ngày 2) lúc 8:00, nhận từ giáo viên SA tại hội trường.$$,
  $$На следующее утро (день 2) в 8:00 у SA-преподавателя в театре.$$,
  $$A la mañana siguiente (día 2) a las 8:00, de tu profesor SA en el teatro.$$
where not exists (select 1 from public.campus_bot_faq where question = 'When do I get my level test result and timetable?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$How do I get my textbooks?$$, $$After your classes are assigned, choose the books with your 1:1 teacher and buy them at the academic office (you can pay with e-money). You can't buy books for a course you are not registered in.$$,
  $$textbook book buy material 교재 책 구매 教材 本 課本 课本 sách учебник libro$$, 1340, true,
  $$교재는 어떻게 사요?$$, $$教材はどうやって買いますか?$$, $$課本怎麼買?$$, $$课本怎么买?$$, $$Mua sách học thế nào?$$, $$Как получить учебники?$$, $$¿Cómo consigo los libros?$$,
  $$수업 배정 후 1:1 선생님과 상의해서 교재를 정하고 아카데믹 오피스에서 구매합니다(이머니 결제 가능). 등록하지 않은 코스의 교재는 구매할 수 없습니다.$$,
  $$授業が決まったら1:1の先生と相談して教材を選び、アカデミックオフィスで購入します(E-money可)。登録していないコースの教材は購入できません。$$,
  $$課程分配後與1:1老師討論選定課本，到學術辦公室購買(可用E-money)。未報名的課程課本不能買。$$,
  $$课程分配后与1:1老师讨论选定课本，到学术办公室购买(可用E-money)。未报名课程的课本不能买。$$,
  $$Sau khi xếp lớp, chọn sách cùng giáo viên 1:1 và mua ở văn phòng học vụ (trả bằng e-money được). Không mua được sách của khóa bạn không đăng ký.$$,
  $$После распределения занятий выберите учебники с преподавателем 1:1 и купите их в учебном офисе (можно оплатить e-money). Учебники для курса, на который вы не записаны, купить нельзя.$$,
  $$Cuando tengas tus clases, elige los libros con tu profesor 1:1 y cómpralos en la oficina académica (puedes pagar con e-money). No puedes comprar libros de un curso en el que no estás inscrito.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I get my textbooks?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$How do I register for the official IELTS test?$$, $$At the main office, at least 2 weeks before the test date. Bring a copy of your passport and fill in the form. No refund after the deadline, and late registration is not possible.$$,
  $$ielts official test register exam apply 아이엘츠 공인시험 접수 신청 IELTS 試験 申し込み 考試 报名 報名 đăng ký thi регистрация экзамен inscripción examen$$, 1350, true,
  $$IELTS 공인시험은 어떻게 접수해요?$$, $$IELTS公式試験はどう申し込みますか?$$, $$IELTS官方考試怎麼報名?$$, $$IELTS官方考试怎么报名?$$, $$Đăng ký thi IELTS chính thức thế nào?$$, $$Как записаться на официальный IELTS?$$, $$¿Cómo me inscribo al examen oficial de IELTS?$$,
  $$시험일 2주 전까지 메인 오피스에서 등록합니다. 여권 사본을 가져와 신청서를 작성하세요. 마감 후에는 환불과 등록이 모두 불가합니다.$$,
  $$試験日の2週間前までにメインオフィスで登録します。パスポートのコピーを持参し申込書を記入してください。締切後は返金も登録もできません。$$,
  $$考試日2週前在主辦公室登記，帶護照影本並填寫申請表。截止後不能退費也不能報名。$$,
  $$考试日2周前在主办公室登记，带护照复印件并填写申请表。截止后不能退费也不能报名。$$,
  $$Tại văn phòng chính, ít nhất 2 tuần trước ngày thi. Mang bản sao hộ chiếu và điền đơn. Quá hạn thì không hoàn tiền và không đăng ký được.$$,
  $$В главном офисе, не позднее чем за 2 недели до экзамена. Принесите копию паспорта и заполните форму. После срока — ни возврата, ни регистрации.$$,
  $$En la oficina principal, al menos 2 semanas antes del examen. Trae una copia del pasaporte y rellena el formulario. Pasado el plazo no hay reembolso ni inscripción.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I register for the official IELTS test?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$How do I register for the official TOEFL test?$$, $$At the main office, at least 2 weeks before the test date. You need your ETS TOEFL website account. If SMEAG registers for you, there is no refund.$$,
  $$toefl official test register ets 토플 공인시험 접수 TOEFL 申し込み 報名 报名 đăng ký TOEFL регистрация TOEFL inscripción TOEFL$$, 1360, true,
  $$TOEFL 공인시험은 어떻게 접수해요?$$, $$TOEFL公式試験はどう申し込みますか?$$, $$TOEFL官方考試怎麼報名?$$, $$TOEFL官方考试怎么报名?$$, $$Đăng ký thi TOEFL chính thức thế nào?$$, $$Как записаться на официальный TOEFL?$$, $$¿Cómo me inscribo al examen oficial de TOEFL?$$,
  $$시험일 2주 전까지 메인 오피스에서 등록합니다. ETS TOEFL 웹사이트 계정이 필요합니다. SMEAG 대행으로 접수하면 환불되지 않습니다.$$,
  $$試験日の2週間前までにメインオフィスで登録します。ETS TOEFLサイトのアカウントが必要です。SMEAGが代行した場合は返金できません。$$,
  $$考試日2週前在主辦公室登記，需要ETS TOEFL網站帳號。由SMEAG代辦報名不退費。$$,
  $$考试日2周前在主办公室登记，需要ETS TOEFL网站账号。由SMEAG代办报名不退费。$$,
  $$Tại văn phòng chính, ít nhất 2 tuần trước ngày thi. Cần tài khoản trên trang ETS TOEFL. Nếu SMEAG đăng ký giúp thì không hoàn tiền.$$,
  $$В главном офисе, не позднее чем за 2 недели до экзамена. Нужен аккаунт на сайте ETS TOEFL. Если регистрирует SMEAG, деньги не возвращаются.$$,
  $$En la oficina principal, al menos 2 semanas antes. Necesitas tu cuenta del sitio ETS TOEFL. Si SMEAG te inscribe, no hay reembolso.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I register for the official TOEFL test?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'academic', $$Does SMEAG pay for an official IELTS / TOEFL test?$$, $$Yes, once, if you register for an IELTS (5.5–7.0) or TOEFL (60–100) score course for 12 weeks or more in total. The test is in week 10. It is not given if you have 3 or more warnings (academic + life); if you reach 3 after the test, you pay the fee yourself.$$,
  $$free official test fee support 12 weeks score course 공인시험비 지원 무료 12주 試験料 支援 考試費 补助 補助 hỗ trợ phí thi оплата экзамена apoyo examen$$, 1370, true,
  $$IELTS·TOEFL 공인시험비를 지원받을 수 있어요?$$, $$IELTS・TOEFLの公式試験料の支援はありますか?$$, $$IELTS/TOEFL官方考試費有補助嗎?$$, $$IELTS/TOEFL官方考试费有补助吗?$$, $$SMEAG có hỗ trợ phí thi IELTS / TOEFL không?$$, $$Оплачивает ли SMEAG официальный IELTS / TOEFL?$$, $$¿SMEAG paga un examen oficial de IELTS / TOEFL?$$,
  $$IELTS(5.5~7.0) 또는 TOEFL(60~100) 점수반을 총 12주 이상 등록하면 공인시험비를 1회 지원합니다(10주차 시험). 경고가 3회 이상(아카데믹+생활)이면 지원되지 않으며, 시험 후 3회가 되면 시험비를 직접 내야 합니다.$$,
  $$IELTS(5.5〜7.0)またはTOEFL(60〜100)のスコアコースを合計12週以上登録すると、公式試験料を1回支援します(10週目に受験)。警告が3回以上(アカデミック+生活)だと支援されず、試験後に3回になった場合は自己負担です。$$,
  $$報名IELTS(5.5~7.0)或TOEFL(60~100)分數班合計12週以上，可補助1次官方考試費(第10週考試)。警告達3次以上(學術+生活)不補助；考試後累計到3次須自付考試費。$$,
  $$报名IELTS(5.5~7.0)或TOEFL(60~100)分数班合计12周以上，可补助1次官方考试费(第10周考试)。警告达3次以上(学术+生活)不补助；考试后累计到3次须自付考试费。$$,
  $$Có, 1 lần, nếu đăng ký khóa điểm IELTS (5.5–7.0) hoặc TOEFL (60–100) tổng cộng từ 12 tuần. Thi vào tuần 10. Không hỗ trợ nếu có từ 3 cảnh cáo (học tập + sinh hoạt); nếu đủ 3 sau kỳ thi thì tự trả phí.$$,
  $$Да, один раз, если вы записаны на курс с целевым баллом IELTS (5.5–7.0) или TOEFL (60–100) в сумме на 12 недель и больше. Экзамен на 10-й неделе. Не оплачивается при 3 и более предупреждениях (учебные + бытовые); если их станет 3 после экзамена, оплата за ваш счёт.$$,
  $$Sí, una vez, si te inscribes en un curso de puntuación IELTS (5.5–7.0) o TOEFL (60–100) durante 12 semanas o más en total. El examen es en la semana 10. No se da con 3 o más advertencias (académicas + de convivencia); si llegas a 3 después del examen, pagas tú.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Does SMEAG pay for an official IELTS / TOEFL test?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$Warning system: how do warnings work?$$, $$Warning system

Academic warnings
- Regular classes (45 minutes each): 8 absences = 1 warning, 10 absences = 2 warnings, 12 absences = 3 warnings (1–7 absences: no notice).
- Sparta classes (first 4 weeks): ESL 2 absences, other courses 4 absences = 1 warning. Punching in for someone else = 1 warning for both students.
- Missing the weekly mock test = 1 warning each time.
- Academic warnings count up to 3.

Life warnings
- 1 warning: visiting another student's room (same sex), going out or staying out without permission, coming back after curfew, not following a guard's instructions, meeting a teacher or Filipino staff outside without approval (get the form from your SA teacher and submit it first), taking cafeteria food or items into the dorm, using fire or heating appliances.
- 2 warnings: smoking in the dorm or outside smoking areas (incl. e-cigarettes), loud noise or fighting, swearing at students or teachers, minor damage to school property, empty bottles or cigarette butts found in a room (everyone in the room), forging or filling in someone else's stay-out form.
- 3 warnings: indecent behavior, bringing alcohol in, sneaking out against the rules, trying to bribe a guard.
- Expulsion with no refund: 5 warnings, drinking / gambling / theft on campus, crossing the red line or entering a room of the opposite sex or the family floor (both students), misusing an e-money card, violence or threats, sexual harassment, money dealings or private relationships with Filipino staff.

What happens
1st and 2nd warning: written warning + no class change for 2 weeks. 3rd: + free official test support stops. 4th: + parents / agency are told. 5th: expulsion (leave within 48 hours).

Reset: 12 weeks after a warning is issued, 1 warning is removed. Academic warnings: if you have more than 3, you may still have 3 after one is removed.$$,
  $$warning warnings system penalty absence absent late expel expelled expulsion reset punishment 경고 제도 경고제도 벌점 결석 퇴교 리셋 차감 징계 警告 警告制度 欠席 退学 処分 警告制度 缺席 退學 退学 cảnh cáo chế độ vắng mặt đuổi học предупреждение предупреждений система пропуск отчисление advertencia advertencias sistema ausencia expulsión$$, 1380, true,
  $$경고 제도 전체 보기$$, $$警告制度の全体$$, $$警告制度總覽$$, $$警告制度总览$$, $$Toàn bộ chế độ cảnh cáo$$, $$Система предупреждений целиком$$, $$Sistema de advertencias completo$$,
  $$경고 제도

학사(아카데믹) 경고
- 정규수업(1회 45분) 결석 8회 = 경고 1회, 10회 = 경고 2회, 12회 = 경고 3회 (결석 1~7회는 통보 없음)
- 스파르타 수업(최초 4주): ESL은 결석 2회, 그 외 코스는 결석 4회부터 경고 1회. 펀치카드 대리 출석은 두 사람 모두 경고 1회
- 주간 모의시험 미응시: 횟수당 경고 1회
- 학사 경고는 최대 3회까지 반영

생활 경고
- 경고 1회: 동성 학생의 다른 방 방문, 무단 외출·외박, 통금 미준수, 가드 지시 불이행, 승인 없이 선생님·필리핀 직원과 외부 만남(미리 SA 선생님에게 폼을 받아 제출해야 함), 식당 음식·물품 기숙사 반입, 화기·전열기구 사용
- 경고 2회: 기숙사 내부나 지정 장소 외 흡연(전자담배 포함), 고성방가·소란, 학생·선생님에게 욕설·시비, 기물 파손, 방에서 빈 술병·담배꽁초 발견(호실 인원 전원), 외출·외박 신청서 위조·대리 작성
- 경고 3회: 풍기문란, 주류 반입, 규정을 어기고 몰래 외출·외박 시도, 가드 매수 시도
- 퇴교(환불 없음): 경고 5회 누적, 교내 음주·도박·절도, 이성·가족 기숙사 경계선(Red line)을 넘거나 방 출입(동반 퇴교), E-money 카드 부정 사용, 폭행·협박, 성희롱, 필리핀 직원과 돈거래·부적절한 관계

위반 시 조치
1~2차: 서면 경고 + 2주간 수업 변경 금지 / 3차: + 무료 공인시험 지원 중단 / 4차: + 부모님·유학원 통보 / 5차: 퇴교(48시간 이내 퇴실)

리셋: 경고가 발부된 날부터 12주가 지나면 경고 1개가 차감됩니다. 단, 학사 경고는 3개 이상인 경우 1개가 차감되어도 3개로 남을 수 있습니다.$$,
  $$警告制度

アカデミック警告
- 正規授業(1コマ45分)の欠席8回=警告1回、10回=警告2回、12回=警告3回(欠席1〜7回は通知なし)
- スパルタ授業(最初の4週間):ESLは欠席2回、その他のコースは欠席4回から警告1回。パンチカードでの代理出席は2人とも警告1回
- 週間模擬試験の未受験:1回ごとに警告1回
- アカデミック警告は最大3回まで反映

生活警告
- 警告1回:同性の他の学生の部屋への訪問、無断外出・外泊、門限違反、ガードの指示に従わない、許可なく先生・フィリピン人スタッフと校外で会う(事前にSA先生からフォームをもらって提出)、食堂の食べ物・物品を寮に持ち込む、火気・電熱器具の使用
- 警告2回:寮内や指定場所以外での喫煙(電子タバコ含む)、騒音・騒ぎ、学生・先生への暴言、備品の破損、部屋で空き瓶・吸い殻が見つかった場合(部屋の全員)、外出・外泊申請書の偽造・代筆
- 警告3回:風紀を乱す行為、酒類の持ち込み、規則を破って外出・外泊しようとした場合、ガードの買収
- 退学(返金なし):警告5回、校内での飲酒・賭博・窃盗、異性・家族寮の境界線(Red line)を越える・部屋に入る(双方退学)、E-moneyカードの不正使用、暴力・脅迫、セクハラ、フィリピン人スタッフとの金銭取引・不適切な関係

違反時の措置
1〜2回目:書面警告+2週間授業変更不可/3回目:+無料公式試験サポート停止/4回目:+保護者・留学エージェントへ通知/5回目:退学(48時間以内に退寮)

リセット:警告の発行日から12週間経つと警告が1つ減ります。ただしアカデミック警告が3つ以上ある場合、1つ減っても3つのままのことがあります。$$,
  $$警告制度

學術警告
- 正規課程(每堂45分鐘)缺席8次=警告1次，10次=警告2次，12次=警告3次(缺席1~7次不另行通知)
- 斯巴達課程(前4週):ESL缺席2次、其他課程缺席4次起警告1次。用打卡卡代替他人出席，兩人都警告1次
- 未參加每週模擬考:每次警告1次
- 學術警告最多計3次

生活警告
- 警告1次:進入同性其他學生房間、未經許可外出/外宿、未遵守門禁、不聽從警衛指示、未經核准在校外與老師或菲律賓員工見面(須先向SA老師領表格並繳交)、把餐廳食物或物品帶進宿舍、使用明火或電熱器具
- 警告2次:在宿舍或非指定區域吸菸(含電子菸)、大聲喧嘩或鬧事、辱罵學生或老師、損壞學校物品、房內發現空酒瓶或菸蒂(同房全員)、偽造或代填外出/外宿申請書
- 警告3次:有傷風化的行為、攜帶酒類入校、違規偷偷外出/外宿、企圖收買警衛
- 退學(不退費):警告累計5次、校內飲酒/賭博/偷竊、越過異性或家庭宿舍界線(Red line)或進入其房間(雙方退學)、不當使用E-money卡、暴力或威脅、性騷擾、與菲律賓員工金錢往來或不當關係

違規處理
第1~2次:書面警告+2週內不可換課/第3次:+停止免費官方考試補助/第4次:+通知家長與留學代辦/第5次:退學(48小時內退宿)

重置:警告發出12週後會扣除1次警告。但學術警告若有3次以上，扣除1次後仍可能維持3次。$$,
  $$警告制度

学术警告
- 正规课程(每节45分钟)缺勤8次=警告1次，10次=警告2次，12次=警告3次(缺勤1~7次不另行通知)
- 斯巴达课程(前4周):ESL缺勤2次、其他课程缺勤4次起警告1次。用打卡卡替他人签到，两人都警告1次
- 未参加每周模拟考:每次警告1次
- 学术警告最多计3次

生活警告
- 警告1次:进入同性其他学生房间、未经许可外出/外宿、未遵守门禁、不听从警卫指示、未经批准在校外与老师或菲律宾员工见面(须先向SA老师领表格并提交)、把餐厅食物或物品带进宿舍、使用明火或电热器具
- 警告2次:在宿舍或非指定区域吸烟(含电子烟)、大声喧哗或闹事、辱骂学生或老师、损坏学校物品、房内发现空酒瓶或烟头(同房全员)、伪造或代填外出/外宿申请书
- 警告3次:有伤风化的行为、带酒入校、违规偷偷外出/外宿、企图收买警卫
- 退学(不退费):警告累计5次、校内饮酒/赌博/偷窃、越过异性或家庭宿舍界线(Red line)或进入其房间(双方退学)、违规使用E-money卡、暴力或威胁、性骚扰、与菲律宾员工金钱往来或不当关系

违规处理
第1~2次:书面警告+2周内不可换课/第3次:+停止免费官方考试补助/第4次:+通知家长和留学中介/第5次:退学(48小时内退宿)

重置:警告发出12周后会扣除1次警告。但学术警告如果有3次以上，扣除1次后仍可能保持3次。$$,
  $$Chế độ cảnh cáo

Cảnh cáo học tập
- Lớp chính khóa (mỗi tiết 45 phút): vắng 8 lần = 1 cảnh cáo, 10 lần = 2 cảnh cáo, 12 lần = 3 cảnh cáo (vắng 1–7 lần: không thông báo).
- Lớp Sparta (4 tuần đầu): ESL vắng 2 lần, các khóa khác vắng 4 lần = 1 cảnh cáo. Bấm thẻ điểm danh hộ người khác = cả hai bị 1 cảnh cáo.
- Không thi thử hằng tuần: mỗi lần 1 cảnh cáo.
- Cảnh cáo học tập tính tối đa 3 lần.

Cảnh cáo sinh hoạt
- 1 cảnh cáo: vào phòng học viên khác (cùng giới), ra ngoài hoặc ngủ ngoài không xin phép, về sau giờ giới nghiêm, không làm theo bảo vệ, gặp giáo viên hoặc nhân viên người Philippines bên ngoài khi chưa được duyệt (lấy mẫu đơn từ giáo viên SA và nộp trước), mang đồ ăn hoặc đồ dùng nhà ăn về ký túc xá, dùng lửa hoặc thiết bị sưởi điện.
- 2 cảnh cáo: hút thuốc trong ký túc xá hoặc ngoài khu vực cho phép (kể cả thuốc lá điện tử), gây ồn ào, chửi bới học viên hoặc giáo viên, làm hư hỏng tài sản, phát hiện chai rượu rỗng hoặc tàn thuốc trong phòng (cả phòng), giả mạo hoặc viết hộ đơn ra ngoài/ngủ ngoài.
- 3 cảnh cáo: hành vi khiếm nhã nơi công cộng, mang rượu vào trường, lén ra ngoài trái quy định, mua chuộc bảo vệ.
- Đuổi học, không hoàn tiền: 5 cảnh cáo, uống rượu / cờ bạc / trộm cắp trong trường, vượt vạch đỏ hoặc vào phòng khác giới hay tầng gia đình (cả hai), dùng sai thẻ e-money, bạo lực hoặc đe dọa, quấy rối tình dục, giao dịch tiền bạc hoặc quan hệ không đúng mực với nhân viên người Philippines.

Hình thức xử lý
Lần 1–2: cảnh cáo bằng văn bản + không được đổi lớp trong 2 tuần. Lần 3: + ngừng hỗ trợ thi chính thức miễn phí. Lần 4: + báo cho phụ huynh / trung tâm du học. Lần 5: đuổi học (rời trường trong 48 giờ).

Xóa cảnh cáo: 12 tuần sau ngày nhận cảnh cáo sẽ được trừ 1 cảnh cáo. Riêng cảnh cáo học tập, nếu có trên 3 thì sau khi trừ vẫn có thể còn 3.$$,
  $$Система предупреждений

Учебные предупреждения
- Обычные занятия (по 45 минут): 8 пропусков = 1 предупреждение, 10 = 2, 12 = 3 (1–7 пропусков — без уведомления).
- Занятия Sparta (первые 4 недели): ESL — 2 пропуска, другие курсы — 4 пропуска = 1 предупреждение. Отметка карточкой за другого — по 1 предупреждению обоим.
- Пропуск еженедельного пробного теста — 1 предупреждение за каждый раз.
- Учебных предупреждений засчитывается не больше 3.

Предупреждения за быт
- 1 предупреждение: посещение комнаты другого студента (своего пола), выход или ночёвка без разрешения, возвращение после комендантского часа, невыполнение указаний охраны, встреча с преподавателем или филиппинским сотрудником вне школы без разрешения (заранее возьмите форму у SA-преподавателя и сдайте её), вынос еды или вещей из столовой в общежитие, использование огня или электронагревателей.
- 2 предупреждения: курение в общежитии или вне мест для курения (включая электронные сигареты), шум и ссоры, оскорбления студентов или преподавателей, порча имущества, пустые бутылки или окурки в комнате (всем жильцам), подделка или заполнение чужой заявки на выход/ночёвку.
- 3 предупреждения: непристойное поведение, пронос алкоголя, тайный выход в обход правил, попытка подкупить охранника.
- Отчисление без возврата денег: 5 предупреждений, алкоголь / азартные игры / кража в кампусе, пересечение красной линии или вход в комнату противоположного пола или на семейный этаж (обоим), неправомерное использование карты e-money, насилие или угрозы, сексуальные домогательства, денежные дела или личные отношения с филиппинскими сотрудниками.

Последствия
1-е и 2-е: письменное предупреждение + 2 недели без смены занятий. 3-е: + прекращается бесплатная поддержка официального экзамена. 4-е: + уведомление родителей / агентства. 5-е: отчисление (выезд в течение 48 часов).

Сброс: через 12 недель после выдачи предупреждения снимается 1 предупреждение. Учебные: если у вас их больше 3, после снятия одного может остаться 3.$$,
  $$Sistema de advertencias

Advertencias académicas
- Clases regulares (45 minutos cada una): 8 faltas = 1 advertencia, 10 faltas = 2, 12 faltas = 3 (1–7 faltas: sin aviso).
- Clases Sparta (primeras 4 semanas): ESL 2 faltas, otros cursos 4 faltas = 1 advertencia. Fichar por otra persona = 1 advertencia para ambos.
- No hacer el examen de práctica semanal = 1 advertencia cada vez.
- Las advertencias académicas cuentan hasta 3.

Advertencias de convivencia
- 1 advertencia: entrar en la habitación de otro estudiante (mismo sexo), salir o dormir fuera sin permiso, volver después del toque de queda, no seguir las indicaciones del guardia, quedar fuera con un profesor o empleado filipino sin aprobación (pide antes el formulario a tu profesor SA y entrégalo), llevar comida u objetos del comedor a la residencia, usar fuego o aparatos de calefacción.
- 2 advertencias: fumar en la residencia o fuera de las zonas permitidas (incluido el cigarrillo electrónico), ruido o peleas, insultar a estudiantes o profesores, daños leves a la propiedad, botellas vacías o colillas en la habitación (todos los de la habitación), falsificar o rellenar el formulario de salida de otra persona.
- 3 advertencias: conducta indecente, introducir alcohol, escaparse saltándose las normas, intentar sobornar a un guardia.
- Expulsión sin reembolso: 5 advertencias, beber / apostar / robar en el campus, cruzar la línea roja o entrar en una habitación del sexo opuesto o del piso familiar (ambos), uso indebido de la tarjeta e-money, violencia o amenazas, acoso sexual, tratos de dinero o relaciones personales con empleados filipinos.

Consecuencias
1.ª y 2.ª: advertencia por escrito + 2 semanas sin cambio de clases. 3.ª: + se suspende el apoyo para el examen oficial gratuito. 4.ª: + se informa a los padres / la agencia. 5.ª: expulsión (salir en 48 horas).

Reinicio: 12 semanas después de emitida una advertencia se elimina 1. Advertencias académicas: si tienes más de 3, puedes seguir con 3 después de que se elimine una.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Warning system: how do warnings work?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$How many absences give a warning?$$, $$Counted in regular 45-minute classes: 8 absences = 1 warning, 10 = 2 warnings, 12 = 3 warnings. 1–7 absences: no notice.$$,
  $$absence absent how many warning 결석 몇 번 경고 欠席 何回 缺席 缺勤 幾次 几次 vắng bao nhiêu пропуски сколько faltas cuántas$$, 1390, true,
  $$결석 몇 번이면 경고예요?$$, $$何回欠席すると警告ですか?$$, $$缺席幾次會被警告?$$, $$缺勤几次会被警告?$$, $$Vắng bao nhiêu buổi thì bị cảnh cáo?$$, $$Сколько пропусков дают предупреждение?$$, $$¿Cuántas faltas dan una advertencia?$$,
  $$정규수업(1회 45분) 기준으로 결석 8회 = 경고 1회, 10회 = 경고 2회, 12회 = 경고 3회입니다. 결석 1~7회는 별도 통보가 없습니다.$$,
  $$正規授業(1コマ45分)基準で、欠席8回=警告1回、10回=警告2回、12回=警告3回です。欠席1〜7回は通知がありません。$$,
  $$以正規課程(每堂45分鐘)計算:缺席8次=警告1次，10次=警告2次，12次=警告3次。缺席1~7次不另行通知。$$,
  $$按正规课程(每节45分钟)计算:缺勤8次=警告1次，10次=警告2次，12次=警告3次。缺勤1~7次不另行通知。$$,
  $$Tính theo tiết chính khóa 45 phút: vắng 8 lần = 1 cảnh cáo, 10 lần = 2, 12 lần = 3. Vắng 1–7 lần: không thông báo.$$,
  $$Считаются обычные занятия по 45 минут: 8 пропусков = 1 предупреждение, 10 = 2, 12 = 3. 1–7 пропусков — без уведомления.$$,
  $$Se cuentan las clases regulares de 45 minutos: 8 faltas = 1 advertencia, 10 = 2, 12 = 3. 1–7 faltas: sin aviso.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How many absences give a warning?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$What if I skip Sparta class?$$, $$In the first 4 weeks: ESL 2 absences, other courses 4 absences = 1 warning. Punching in for someone else = 1 warning for both students.$$,
  $$sparta absence warning 스파르타 결석 경고 スパルタ 欠席 斯巴達 斯巴达 缺席 缺勤 sparta vắng sparta пропуск sparta falta$$, 1400, true,
  $$스파르타 수업에 빠지면 어떻게 돼요?$$, $$スパルタ授業を休むとどうなりますか?$$, $$斯巴達課缺席會怎樣?$$, $$斯巴达课缺勤会怎样?$$, $$Vắng lớp Sparta thì sao?$$, $$Что будет, если пропустить Sparta?$$, $$¿Qué pasa si falto a Sparta?$$,
  $$최초 4주 동안 ESL은 결석 2회, 그 외 코스는 결석 4회부터 경고 1회입니다. 펀치카드로 대리 출석하면 두 사람 모두 경고 1회입니다.$$,
  $$最初の4週間、ESLは欠席2回、その他のコースは欠席4回から警告1回です。パンチカードで代理出席すると2人とも警告1回です。$$,
  $$前4週:ESL缺席2次、其他課程缺席4次起警告1次。用打卡卡代替他人出席，兩人都警告1次。$$,
  $$前4周:ESL缺勤2次、其他课程缺勤4次起警告1次。用打卡卡替他人签到，两人都警告1次。$$,
  $$Trong 4 tuần đầu: ESL vắng 2 lần, khóa khác vắng 4 lần = 1 cảnh cáo. Bấm thẻ hộ người khác = cả hai bị 1 cảnh cáo.$$,
  $$Первые 4 недели: ESL — 2 пропуска, другие курсы — 4 пропуска = 1 предупреждение. Отметка карточкой за другого — по 1 предупреждению обоим.$$,
  $$En las primeras 4 semanas: ESL 2 faltas, otros cursos 4 faltas = 1 advertencia. Fichar por otro = 1 advertencia para ambos.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What if I skip Sparta class?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$Do warnings ever go away?$$, $$Yes. 12 weeks after a warning is issued, 1 warning is removed. Academic warnings: if you have more than 3, you may still have 3 after one is removed.$$,
  $$warning removed reset disappear 12 weeks 경고 삭제 리셋 차감 없어져 警告 消える リセット 警告 消除 重置 xóa cảnh cáo снять предупреждение eliminar advertencia$$, 1410, true,
  $$경고는 없어지나요?$$, $$警告は消えますか?$$, $$警告會消除嗎?$$, $$警告会消除吗?$$, $$Cảnh cáo có được xóa không?$$, $$Снимаются ли предупреждения?$$, $$¿Las advertencias desaparecen?$$,
  $$네. 경고가 발부된 날부터 12주가 지나면 경고 1개가 차감됩니다. 단, 학사 경고는 3개 이상이면 1개가 차감되어도 3개로 남을 수 있습니다.$$,
  $$はい。警告の発行日から12週間経つと1つ減ります。ただしアカデミック警告が3つ以上ある場合、1つ減っても3つのままのことがあります。$$,
  $$會。警告發出12週後扣除1次。但學術警告若有3次以上，扣除1次後仍可能維持3次。$$,
  $$会。警告发出12周后扣除1次。但学术警告如果有3次以上，扣除1次后仍可能保持3次。$$,
  $$Có. 12 tuần sau ngày nhận cảnh cáo sẽ được trừ 1. Riêng cảnh cáo học tập, nếu có trên 3 thì sau khi trừ vẫn có thể còn 3.$$,
  $$Да. Через 12 недель после выдачи снимается 1 предупреждение. Учебные: если их больше 3, после снятия может остаться 3.$$,
  $$Sí. 12 semanas después de emitida se elimina 1 advertencia. Académicas: si tienes más de 3, puedes seguir con 3 tras eliminar una.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Do warnings ever go away?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$What happens when I get a warning?$$, $$1st and 2nd: written warning + no class change for 2 weeks. 3rd: + free official test support stops. 4th: + your parents / agency are told. 5th: expulsion with no refund (leave within 48 hours).$$,
  $$what happens warning steps consequence 경고 받으면 조치 단계 警告 措置 警告 後果 处理 hậu quả cảnh cáo последствия consecuencias$$, 1420, true,
  $$경고를 받으면 어떻게 되나요?$$, $$警告を受けるとどうなりますか?$$, $$被警告會怎樣?$$, $$被警告会怎样?$$, $$Bị cảnh cáo thì sao?$$, $$Что бывает после предупреждения?$$, $$¿Qué pasa si recibo una advertencia?$$,
  $$1~2차: 서면 경고 + 2주간 수업 변경 불가 / 3차: + 무료 공인시험 지원 중단 / 4차: + 부모님·유학원 통보 / 5차: 환불 없이 퇴교(48시간 이내 퇴실)$$,
  $$1〜2回目:書面警告+2週間授業変更不可/3回目:+無料公式試験サポート停止/4回目:+保護者・エージェントへ通知/5回目:返金なしで退学(48時間以内に退寮)$$,
  $$第1~2次:書面警告+2週內不可換課/第3次:+停止免費官方考試補助/第4次:+通知家長與代辦/第5次:退學不退費(48小時內退宿)$$,
  $$第1~2次:书面警告+2周内不能换课/第3次:+停止免费官方考试补助/第4次:+通知家长和中介/第5次:退学不退费(48小时内退宿)$$,
  $$Lần 1–2: cảnh cáo bằng văn bản + không đổi lớp trong 2 tuần. Lần 3: + ngừng hỗ trợ thi chính thức miễn phí. Lần 4: + báo phụ huynh / trung tâm. Lần 5: đuổi học, không hoàn tiền (rời trường trong 48 giờ).$$,
  $$1-е и 2-е: письменное предупреждение + 2 недели без смены занятий. 3-е: + прекращается бесплатная поддержка экзамена. 4-е: + уведомление родителей / агентства. 5-е: отчисление без возврата денег (выезд в течение 48 часов).$$,
  $$1.ª y 2.ª: advertencia escrita + 2 semanas sin cambio de clases. 3.ª: + se suspende el apoyo para el examen oficial. 4.ª: + se informa a padres / agencia. 5.ª: expulsión sin reembolso (salir en 48 horas).$$
where not exists (select 1 from public.campus_bot_faq where question = 'What happens when I get a warning?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$Can I drink or bring alcohol?$$, $$No. Drinking on campus = expulsion with no refund. Bringing alcohol in = 3 warnings. Empty bottles found in a room = 2 warnings for everyone in the room.$$,
  $$drinking alcohol beer bring 술 음주 주류 반입 맥주 お酒 飲酒 喝酒 飲酒 饮酒 酒 rượu uống алкоголь пить alcohol beber$$, 1430, true,
  $$기숙사에서 술 마셔도 돼요?$$, $$寮でお酒を飲んでもいいですか?$$, $$宿舍可以喝酒嗎?$$, $$宿舍可以喝酒吗?$$, $$Có được uống rượu trong trường không?$$, $$Можно ли пить алкоголь в общежитии?$$, $$¿Puedo beber alcohol en la residencia?$$,
  $$안 됩니다. 교내 음주는 환불 없이 퇴교, 주류 반입은 경고 3회, 방에서 빈 술병이 발견되면 호실 인원 전원 경고 2회입니다.$$,
  $$できません。校内での飲酒は返金なしで退学、酒類の持ち込みは警告3回、部屋で空き瓶が見つかると部屋の全員が警告2回です。$$,
  $$不行。校內飲酒退學不退費，帶酒入校警告3次，房內發現空酒瓶同房全員警告2次。$$,
  $$不行。校内饮酒退学不退费，带酒入校警告3次，房内发现空酒瓶同房全员警告2次。$$,
  $$Không. Uống rượu trong trường = đuổi học, không hoàn tiền. Mang rượu vào = 3 cảnh cáo. Có chai rỗng trong phòng = cả phòng 2 cảnh cáo.$$,
  $$Нет. Алкоголь в кампусе — отчисление без возврата денег. Пронос алкоголя — 3 предупреждения. Пустые бутылки в комнате — по 2 предупреждения всем жильцам.$$,
  $$No. Beber en el campus = expulsión sin reembolso. Introducir alcohol = 3 advertencias. Botellas vacías en la habitación = 2 advertencias para todos los de la habitación.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I drink or bring alcohol?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$Can I go to a room of the opposite sex?$$, $$No. Crossing the red line or entering a room of the opposite sex or the family floor = expulsion for both students.$$,
  $$opposite sex room red line girlfriend boyfriend 이성 방 레드라인 여자 남자 異性 部屋 異性 房間 异性 房间 khác giới противоположный пол sexo opuesto$$, 1440, true,
  $$이성 방에 가도 돼요?$$, $$異性の部屋に行ってもいいですか?$$, $$可以去異性的房間嗎?$$, $$可以去异性的房间吗?$$, $$Có được vào phòng khác giới không?$$, $$Можно ли заходить в комнату противоположного пола?$$, $$¿Puedo entrar en una habitación del sexo opuesto?$$,
  $$안 됩니다. 이성·가족 기숙사 경계선(Red line)을 넘거나 방에 들어가면 두 사람 모두 퇴교입니다.$$,
  $$できません。異性・家族寮の境界線(Red line)を越えたり部屋に入ったりすると、双方退学です。$$,
  $$不行。越過異性或家庭宿舍界線(Red line)或進入房間，雙方退學。$$,
  $$不行。越过异性或家庭宿舍界线(Red line)或进入房间，双方退学。$$,
  $$Không. Vượt vạch đỏ hoặc vào phòng khác giới hay tầng gia đình = cả hai bị đuổi học.$$,
  $$Нет. Пересечение красной линии или вход в комнату противоположного пола или на семейный этаж — отчисление обоих.$$,
  $$No. Cruzar la línea roja o entrar en una habitación del sexo opuesto o del piso familiar = expulsión de ambos.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I go to a room of the opposite sex?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$Can I meet a teacher or staff outside school?$$, $$Only with approval: get the form from your SA teacher and submit it first. Without approval = 1 warning. Money dealings or private relationships with Filipino staff = expulsion.$$,
  $$meet teacher staff outside date form 선생님 직원 외부 만남 밖에서 先生 外で 会う 老師 校外 見面 见面 gặp giáo viên bên ngoài встреча с преподавателем вне quedar con profesor fuera$$, 1450, true,
  $$선생님이나 직원을 밖에서 만나도 돼요?$$, $$先生やスタッフと外で会ってもいいですか?$$, $$可以在校外和老師見面嗎?$$, $$可以在校外和老师见面吗?$$, $$Có được gặp giáo viên bên ngoài không?$$, $$Можно встретиться с преподавателем вне школы?$$, $$¿Puedo quedar con un profesor fuera de la escuela?$$,
  $$승인을 받아야 합니다. 미리 SA 선생님에게 폼을 받아 제출하세요. 승인 없이 만나면 경고 1회, 필리핀 직원과 돈거래나 부적절한 관계는 퇴교입니다.$$,
  $$許可が必要です。事前にSA先生からフォームをもらって提出してください。許可なしは警告1回、フィリピン人スタッフとの金銭取引や不適切な関係は退学です。$$,
  $$須經核准:先向SA老師領表格並繳交。未經核准警告1次；與菲律賓員工金錢往來或不當關係則退學。$$,
  $$须经批准:先向SA老师领表格并提交。未经批准警告1次；与菲律宾员工金钱往来或不当关系则退学。$$,
  $$Chỉ khi được duyệt: lấy mẫu đơn từ giáo viên SA và nộp trước. Không duyệt = 1 cảnh cáo. Giao dịch tiền hoặc quan hệ riêng với nhân viên Philippines = đuổi học.$$,
  $$Только с разрешения: заранее возьмите форму у SA-преподавателя и сдайте её. Без разрешения — 1 предупреждение. Денежные дела или личные отношения с филиппинскими сотрудниками — отчисление.$$,
  $$Solo con aprobación: pide antes el formulario a tu profesor SA y entrégalo. Sin aprobación = 1 advertencia. Tratos de dinero o relaciones personales con empleados filipinos = expulsión.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I meet a teacher or staff outside school?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$What gives 1 warning?$$, $$Visiting another student's room (same sex), going out or staying out without permission, coming back after curfew, not following a guard's instructions, meeting a teacher or staff outside without approval, taking cafeteria food or items into the dorm, using fire or heating appliances.$$,
  $$one warning list 1 경고 1회 행동 警告1回 警告1次 1 cảnh cáo 1 предупреждение 1 advertencia$$, 1460, true,
  $$경고 1회는 어떤 행동이에요?$$, $$警告1回になる行為は?$$, $$哪些行為警告1次?$$, $$哪些行为警告1次?$$, $$Hành vi nào bị 1 cảnh cáo?$$, $$За что дают 1 предупреждение?$$, $$¿Qué da 1 advertencia?$$,
  $$동성 학생의 다른 방 방문, 무단 외출·외박, 통금 미준수, 가드 지시 불이행, 승인 없이 선생님·직원과 외부 만남, 식당 음식·물품 기숙사 반입, 화기·전열기구 사용$$,
  $$同性の他の学生の部屋への訪問、無断外出・外泊、門限違反、ガードの指示に従わない、許可なく先生・スタッフと校外で会う、食堂の食べ物・物品を寮に持ち込む、火気・電熱器具の使用$$,
  $$進入同性其他學生房間、未經許可外出/外宿、未遵守門禁、不聽從警衛指示、未經核准在校外與老師或員工見面、把餐廳食物或物品帶進宿舍、使用明火或電熱器具$$,
  $$进入同性其他学生房间、未经许可外出/外宿、未遵守门禁、不听从警卫指示、未经批准在校外与老师或员工见面、把餐厅食物或物品带进宿舍、使用明火或电热器具$$,
  $$Vào phòng học viên khác (cùng giới), ra ngoài/ngủ ngoài không xin phép, về sau giờ giới nghiêm, không nghe bảo vệ, gặp giáo viên/nhân viên bên ngoài khi chưa duyệt, mang đồ ăn/đồ dùng nhà ăn về ký túc xá, dùng lửa hoặc thiết bị sưởi điện.$$,
  $$Посещение комнаты другого студента (своего пола), выход или ночёвка без разрешения, возвращение после комендантского часа, невыполнение указаний охраны, встреча с преподавателем или сотрудником вне школы без разрешения, вынос еды или вещей из столовой в общежитие, огонь или электронагреватели.$$,
  $$Entrar en la habitación de otro estudiante (mismo sexo), salir o dormir fuera sin permiso, volver tras el toque de queda, no seguir al guardia, quedar fuera con un profesor o empleado sin aprobación, llevar comida u objetos del comedor a la residencia, usar fuego o calefactores.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What gives 1 warning?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$What gives 2 warnings?$$, $$Smoking in the dorm or outside smoking areas (incl. e-cigarettes), loud noise or fighting, swearing at students or teachers, minor damage to school property, empty bottles or cigarette butts in a room (everyone in the room), forging or filling in someone else's stay-out form.$$,
  $$two warnings list 2 경고 2회 행동 警告2回 警告2次 2 cảnh cáo 2 предупреждения 2 advertencias$$, 1470, true,
  $$경고 2회는 어떤 행동이에요?$$, $$警告2回になる行為は?$$, $$哪些行為警告2次?$$, $$哪些行为警告2次?$$, $$Hành vi nào bị 2 cảnh cáo?$$, $$За что дают 2 предупреждения?$$, $$¿Qué da 2 advertencias?$$,
  $$기숙사 내부나 지정 장소 외 흡연(전자담배 포함), 고성방가·소란, 학생·선생님에게 욕설·시비, 기물 파손, 방에서 빈 술병·담배꽁초 발견(호실 인원 전원), 외출·외박 신청서 위조·대리 작성$$,
  $$寮内や指定場所以外での喫煙(電子タバコ含む)、騒音・騒ぎ、学生・先生への暴言、備品の破損、部屋で空き瓶・吸い殻が見つかった場合(部屋の全員)、外出・外泊申請書の偽造・代筆$$,
  $$在宿舍或非指定區域吸菸(含電子菸)、大聲喧嘩或鬧事、辱罵學生或老師、損壞學校物品、房內發現空酒瓶或菸蒂(同房全員)、偽造或代填外出/外宿申請書$$,
  $$在宿舍或非指定区域吸烟(含电子烟)、大声喧哗或闹事、辱骂学生或老师、损坏学校物品、房内发现空酒瓶或烟头(同房全员)、伪造或代填外出/外宿申请书$$,
  $$Hút thuốc trong ký túc xá hoặc ngoài khu vực cho phép (kể cả thuốc lá điện tử), gây ồn ào, chửi bới học viên/giáo viên, làm hư tài sản, có chai rỗng hoặc tàn thuốc trong phòng (cả phòng), giả mạo hoặc viết hộ đơn ra ngoài/ngủ ngoài.$$,
  $$Курение в общежитии или вне мест для курения (включая электронные сигареты), шум и ссоры, оскорбления студентов или преподавателей, порча имущества, пустые бутылки или окурки в комнате (всем жильцам), подделка или заполнение чужой заявки на выход.$$,
  $$Fumar en la residencia o fuera de las zonas permitidas (incluido el cigarrillo electrónico), ruido o peleas, insultar a estudiantes o profesores, daños a la propiedad, botellas vacías o colillas en la habitación (todos), falsificar o rellenar el formulario de salida de otro.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What gives 2 warnings?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$What gives 3 warnings?$$, $$Indecent behavior, bringing alcohol in, sneaking out against the rules, trying to bribe a guard.$$,
  $$three warnings list 3 경고 3회 행동 警告3回 警告3次 3 cảnh cáo 3 предупреждения 3 advertencias$$, 1480, true,
  $$경고 3회는 어떤 행동이에요?$$, $$警告3回になる行為は?$$, $$哪些行為警告3次?$$, $$哪些行为警告3次?$$, $$Hành vi nào bị 3 cảnh cáo?$$, $$За что дают 3 предупреждения?$$, $$¿Qué da 3 advertencias?$$,
  $$풍기문란, 주류 반입, 규정을 어기고 몰래 외출·외박 시도, 가드 매수 시도$$,
  $$風紀を乱す行為、酒類の持ち込み、規則を破ってこっそり外出・外泊しようとした場合、ガードの買収$$,
  $$有傷風化的行為、攜帶酒類入校、違規偷偷外出/外宿、企圖收買警衛$$,
  $$有伤风化的行为、带酒入校、违规偷偷外出/外宿、企图收买警卫$$,
  $$Hành vi khiếm nhã, mang rượu vào trường, lén ra ngoài trái quy định, mua chuộc bảo vệ.$$,
  $$Непристойное поведение, пронос алкоголя, тайный выход в обход правил, попытка подкупить охранника.$$,
  $$Conducta indecente, introducir alcohol, escaparse saltándose las normas, intentar sobornar a un guardia.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What gives 3 warnings?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'warning', $$What gets me expelled?$$, $$Expulsion with no refund: 5 warnings, drinking / gambling / theft on campus, crossing the red line or entering a room of the opposite sex or the family floor (both students), misusing an e-money card, violence or threats, sexual harassment, money dealings or private relationships with Filipino staff.$$,
  $$expulsion expelled kicked out 퇴교 퇴학 쫓겨 退学 退學 退学 đuổi học отчисление expulsión$$, 1490, true,
  $$어떤 경우 퇴교돼요?$$, $$どんな場合に退学になりますか?$$, $$什麼情況會退學?$$, $$什么情况会退学?$$, $$Trường hợp nào bị đuổi học?$$, $$За что отчисляют?$$, $$¿Qué causa la expulsión?$$,
  $$환불 없이 퇴교: 경고 5회 누적, 교내 음주·도박·절도, 이성·가족 기숙사 경계선(Red line)을 넘거나 방 출입(동반 퇴교), 이머니 카드 부정 사용, 폭행·협박, 성희롱, 필리핀 직원과 돈거래·부적절한 관계$$,
  $$返金なしで退学:警告5回、校内での飲酒・賭博・窃盗、異性・家族寮の境界線(Red line)越え・部屋への出入り(双方退学)、E-moneyカードの不正使用、暴力・脅迫、セクハラ、フィリピン人スタッフとの金銭取引・不適切な関係$$,
  $$退學不退費:警告累計5次、校內飲酒/賭博/偷竊、越過異性或家庭宿舍界線(Red line)或進入房間(雙方退學)、不當使用E-money卡、暴力或威脅、性騷擾、與菲律賓員工金錢往來或不當關係$$,
  $$退学不退费:警告累计5次、校内饮酒/赌博/偷窃、越过异性或家庭宿舍界线(Red line)或进入房间(双方退学)、违规使用E-money卡、暴力或威胁、性骚扰、与菲律宾员工金钱往来或不当关系$$,
  $$Đuổi học, không hoàn tiền: 5 cảnh cáo, uống rượu / cờ bạc / trộm cắp trong trường, vượt vạch đỏ hoặc vào phòng khác giới hay tầng gia đình (cả hai), dùng sai thẻ e-money, bạo lực hoặc đe dọa, quấy rối tình dục, giao dịch tiền hoặc quan hệ không đúng mực với nhân viên Philippines.$$,
  $$Отчисление без возврата денег: 5 предупреждений, алкоголь / азартные игры / кража в кампусе, пересечение красной линии или вход в комнату противоположного пола или на семейный этаж (обоим), неправомерное использование карты e-money, насилие или угрозы, сексуальные домогательства, денежные дела или личные отношения с филиппинскими сотрудниками.$$,
  $$Expulsión sin reembolso: 5 advertencias, beber / apostar / robar en el campus, cruzar la línea roja o entrar en una habitación del sexo opuesto o del piso familiar (ambos), uso indebido de la tarjeta e-money, violencia o amenazas, acoso sexual, tratos de dinero o relaciones personales con empleados filipinos.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What gets me expelled?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$How much are the local fees?$$, $$Local fees 2027 (paid in full on day 2 at Main Office Table 2)
- SSP ₱7,800 (paid again if you extend)
- SSP I-card ₱4,500
- Visa I-card ₱4,500 (stays of 60 days or more)
- Deposit ₱2,000 (room ₱1,500, key ₱300, e-money card ₱200)
- Utilities ₱3,000 every 4 weeks
- Electricity & water ₱2,400 every 4 weeks (excess paid extra)
- Airport pick-up ₱1,200
- Visa: 4 weeks none, 8 weeks ₱5,130, 12 weeks ₱11,530, 16 weeks ₱15,960, 20 weeks ₱20,390, 24 weeks ₱24,820
- Photos: 1 passport photo (student profile); 2×2 photo: 1 for 4 weeks, 4 for 24 weeks (ECC)
Total: 4 weeks ₱20,900 · 8 weeks ₱31,430 · 12 weeks ₱47,730 · 16 weeks ₱57,560 · 20 weeks ₱67,390 · 24 weeks ₱77,220
Fees can change with immigration rules.
Amounts may differ by nationality.$,
  $$local fee fees ssp visa i-card icard deposit utilities airport pickup total cost price how much 현지납부비 현지비용 로컬피 비자 보증금 공과금 합계 비용 얼마 現地費用 ビザ 保証金 當地費用 当地费用 簽證 签证 押金 phí địa phương thị thực tiền cọc местные сборы виза депозит tasas locales visado depósito$$, 1500, true,
  $$현지 납부비는 얼마예요?$$, $$現地費用はいくらですか?$$, $$當地費用多少?$$, $$当地费用多少?$$, $$Phí địa phương bao nhiêu?$$, $$Сколько стоят местные сборы?$$, $$¿Cuánto son las tasas locales?$$,
  $$2027 현지 납부비 (2일차에 메인 오피스 2번 테이블에서 일시불)
- SSP 7,800페소 (연장 시 다시 납부)
- SSP I-card 4,500페소
- 비자 I-card 4,500페소 (60일 이상 체류)
- 보증금 2,000페소 (방 1,500 + 열쇠 300 + 이머니 카드 200)
- 공과금(Utilities) 4주마다 3,000페소
- 전기·수도 4주마다 2,400페소 (초과분 추가 납부)
- 공항 픽업 1,200페소
- 비자: 4주 없음, 8주 5,130, 12주 11,530, 16주 15,960, 20주 20,390, 24주 24,820페소
- 사진: 여권 사진 1장(학생 프로필), 2×2 사진 4주 1장 / 24주 4장(ECC)
합계: 4주 20,900 · 8주 31,430 · 12주 47,730 · 16주 57,560 · 20주 67,390 · 24주 77,220페소
이민국 상황에 따라 변경될 수 있습니다.
국가별로 금액이 상이할 수 있습니다.$,
  $$2027年 現地費用(2日目にメインオフィス2番テーブルで一括払い)
- SSP 7,800ペソ(延長時は再度支払い)
- SSP I-card 4,500ペソ
- ビザ I-card 4,500ペソ(60日以上滞在)
- 保証金 2,000ペソ(部屋1,500+鍵300+E-moneyカード200)
- 光熱共益費(Utilities)4週ごとに3,000ペソ
- 電気・水道 4週ごとに2,400ペソ(超過分は追加払い)
- 空港ピックアップ 1,200ペソ
- ビザ:4週なし、8週5,130、12週11,530、16週15,960、20週20,390、24週24,820ペソ
- 写真:パスポート写真1枚(学生プロフィール)、2×2写真は4週1枚/24週4枚(ECC)
合計:4週20,900・8週31,430・12週47,730・16週57,560・20週67,390・24週77,220ペソ
入国管理局の状況により変わることがあります。
国籍によって金額が異なる場合があります。$,
  $$2027 當地費用(第2天在主辦公室2號桌一次繳清)
- SSP 7,800披索(延長時需再繳)
- SSP I-card 4,500披索
- 簽證 I-card 4,500披索(停留60天以上)
- 押金 2,000披索(房間1,500+鑰匙300+E-money卡200)
- 公共費用(Utilities)每4週3,000披索
- 水電費每4週2,400披索(超出部分另付)
- 機場接機 1,200披索
- 簽證:4週無、8週5,130、12週11,530、16週15,960、20週20,390、24週24,820披索
- 照片:護照照片1張(學生資料)，2×2照片4週1張/24週4張(ECC)
合計:4週20,900・8週31,430・12週47,730・16週57,560・20週67,390・24週77,220披索
費用可能依移民局規定變動。
金額可能依國籍而有所不同。$,
  $$2027 当地费用(第2天在主办公室2号桌一次性缴清)
- SSP 7,800比索(延长时需再缴)
- SSP I-card 4,500比索
- 签证 I-card 4,500比索(停留60天以上)
- 押金 2,000比索(房间1,500+钥匙300+E-money卡200)
- 公共费用(Utilities)每4周3,000比索
- 水电费每4周2,400比索(超出部分另付)
- 机场接机 1,200比索
- 签证:4周无、8周5,130、12周11,530、16周15,960、20周20,390、24周24,820比索
- 照片:护照照片1张(学生资料)，2×2照片4周1张/24周4张(ECC)
合计:4周20,900・8周31,430・12周47,730・16周57,560・20周67,390・24周77,220比索
费用可能根据移民局规定变动。
金额可能因国籍而有所不同。$,
  $$Phí địa phương 2027 (nộp đủ vào ngày 2 tại bàn số 2 văn phòng chính)
- SSP ₱7,800 (nộp lại khi gia hạn)
- SSP I-card ₱4,500
- Visa I-card ₱4,500 (ở từ 60 ngày trở lên)
- Tiền cọc ₱2,000 (phòng ₱1,500, chìa khóa ₱300, thẻ e-money ₱200)
- Phí tiện ích ₱3,000 mỗi 4 tuần
- Điện & nước ₱2,400 mỗi 4 tuần (vượt mức trả thêm)
- Đón sân bay ₱1,200
- Visa: 4 tuần không có, 8 tuần ₱5,130, 12 tuần ₱11,530, 16 tuần ₱15,960, 20 tuần ₱20,390, 24 tuần ₱24,820
- Ảnh: 1 ảnh hộ chiếu (hồ sơ học viên); ảnh 2×2: 1 tấm cho 4 tuần, 4 tấm cho 24 tuần (ECC)
Tổng: 4 tuần ₱20,900 · 8 tuần ₱31,430 · 12 tuần ₱47,730 · 16 tuần ₱57,560 · 20 tuần ₱67,390 · 24 tuần ₱77,220
Phí có thể thay đổi theo quy định của cục di trú.
Số tiền có thể khác nhau tùy quốc tịch.$,
  $$Местные сборы 2027 (оплачиваются полностью на 2-й день у стола 2 главного офиса)
- SSP ₱7,800 (при продлении оплачивается снова)
- SSP I-card ₱4,500
- Visa I-card ₱4,500 (пребывание от 60 дней)
- Депозит ₱2,000 (комната ₱1,500, ключ ₱300, карта e-money ₱200)
- Коммунальные услуги ₱3,000 каждые 4 недели
- Электричество и вода ₱2,400 каждые 4 недели (сверх нормы — доплата)
- Встреча в аэропорту ₱1,200
- Виза: 4 недели — нет, 8 недель ₱5,130, 12 недель ₱11,530, 16 недель ₱15,960, 20 недель ₱20,390, 24 недели ₱24,820
- Фото: 1 фото на паспорт (профиль студента); фото 2×2: 1 шт. на 4 недели, 4 шт. на 24 недели (ECC)
Итого: 4 недели ₱20,900 · 8 недель ₱31,430 · 12 недель ₱47,730 · 16 недель ₱57,560 · 20 недель ₱67,390 · 24 недели ₱77,220
Суммы могут меняться по правилам иммиграционной службы.
Суммы могут отличаться в зависимости от гражданства.$,
  $$Tasas locales 2027 (se pagan completas el día 2 en la Mesa 2 de la oficina principal)
- SSP ₱7,800 (se vuelve a pagar si amplías)
- SSP I-card ₱4,500
- Visa I-card ₱4,500 (estancias de 60 días o más)
- Depósito ₱2,000 (habitación ₱1,500, llave ₱300, tarjeta e-money ₱200)
- Servicios ₱3,000 cada 4 semanas
- Luz y agua ₱2,400 cada 4 semanas (el exceso se paga aparte)
- Recogida en el aeropuerto ₱1,200
- Visado: 4 semanas nada, 8 semanas ₱5,130, 12 semanas ₱11,530, 16 semanas ₱15,960, 20 semanas ₱20,390, 24 semanas ₱24,820
- Fotos: 1 foto de pasaporte (perfil del estudiante); foto 2×2: 1 para 4 semanas, 4 para 24 semanas (ECC)
Total: 4 semanas ₱20,900 · 8 semanas ₱31,430 · 12 semanas ₱47,730 · 16 semanas ₱57,560 · 20 semanas ₱67,390 · 24 semanas ₱77,220
Las tasas pueden cambiar según las normas de inmigración.
Los importes pueden variar según la nacionalidad.$
where not exists (select 1 from public.campus_bot_faq where question = 'How much are the local fees?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$When and where do I pay the local fees?$$, $$On day 2 (Tuesday), in full, at Main Office Table 2 by 5:00 PM.$$,
  $$when where pay local fee day 2 table 2 납부 언제 어디 현지비 支払い いつ どこ 繳費 缴费 何時 什么时候 nộp phí khi nào оплатить когда где pagar cuándo dónde$$, 1510, true,
  $$현지 납부비는 언제 어디서 내요?$$, $$現地費用はいつどこで払いますか?$$, $$當地費用什麼時候在哪裡繳?$$, $$当地费用什么时候在哪里缴?$$, $$Nộp phí địa phương khi nào, ở đâu?$$, $$Когда и где оплачивать местные сборы?$$, $$¿Cuándo y dónde pago las tasas locales?$$,
  $$2일차(화요일) 17:00까지 메인 오피스 2번 테이블에서 일시불로 완납합니다.$$,
  $$2日目(火曜)17:00までにメインオフィス2番テーブルで一括払いします。$$,
  $$第2天(週二)17:00前在主辦公室2號桌一次繳清。$$,
  $$第2天(周二)17:00前在主办公室2号桌一次性缴清。$$,
  $$Ngày 2 (thứ Ba), nộp đủ tại bàn số 2 văn phòng chính trước 17:00.$$,
  $$На 2-й день (вторник), полностью, у стола 2 главного офиса до 17:00.$$,
  $$El día 2 (martes), completas, en la Mesa 2 de la oficina principal antes de las 17:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'When and where do I pay the local fees?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$What is the deposit and when do I get it back?$$, $$₱2,000 (room ₱1,500, key ₱300, e-money card ₱200). You get it back at checkout (Thursday 2:00 PM – Friday 5:00 PM at the main office) together with your passport, minus any unpaid bills or lost items.$$,
  $$deposit return 보증금 반환 돌려 保証金 返却 押金 退還 退还 tiền cọc trả lại депозит вернуть depósito devolver$$, 1520, true,
  $$보증금은 얼마고 언제 돌려받아요?$$, $$保証金はいくらで、いつ返ってきますか?$$, $$押金多少?什麼時候退?$$, $$押金多少?什么时候退?$$, $$Tiền cọc bao nhiêu, khi nào được trả lại?$$, $$Какой депозит и когда его вернут?$$, $$¿Cuánto es el depósito y cuándo me lo devuelven?$$,
  $$2,000페소(방 1,500 + 열쇠 300 + 이머니 카드 200)입니다. 퇴실 정산(목 14:00~금 17:00, 메인 오피스) 때 여권과 함께 돌려받으며, 미납 요금이나 분실 물품이 있으면 차감됩니다.$$,
  $$2,000ペソ(部屋1,500+鍵300+E-moneyカード200)です。退寮精算時(木14:00〜金17:00、メインオフィス)にパスポートと一緒に返却され、未払いや紛失があれば差し引かれます。$$,
  $$2,000披索(房間1,500+鑰匙300+E-money卡200)。退宿結算時(週四14:00~週五17:00，主辦公室)與護照一起退還，有未繳費用或遺失物品會扣除。$$,
  $$2,000比索(房间1,500+钥匙300+E-money卡200)。退宿结算时(周四14:00~周五17:00，主办公室)与护照一起退还，有未缴费用或丢失物品会扣除。$$,
  $$₱2,000 (phòng ₱1,500, chìa khóa ₱300, thẻ e-money ₱200). Nhận lại khi trả phòng (thứ Năm 14:00 – thứ Sáu 17:00, văn phòng chính) cùng hộ chiếu, trừ các khoản chưa trả hoặc đồ bị mất.$$,
  $$₱2,000 (комната ₱1,500, ключ ₱300, карта e-money ₱200). Возвращается при выезде (четверг 14:00 – пятница 17:00, главный офис) вместе с паспортом, за вычетом неоплаченных счетов и утерянных вещей.$$,
  $$₱2,000 (habitación ₱1,500, llave ₱300, tarjeta e-money ₱200). Se devuelve al salir (jueves 14:00 – viernes 17:00, oficina principal) junto con el pasaporte, menos facturas pendientes u objetos perdidos.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What is the deposit and when do I get it back?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$How are electricity and water charged?$$, $$Electricity & water: ₱2,400 every 4 weeks, paid with your local fees. If you use more, the excess is charged (electricity ₱20 per kWh, water ₱10 per day). If you use less, there is no refund. At checkout you get a final bill; pay it by its due date (₱10 per day penalty if late). You can ask for a detailed breakdown.$$,
  $$electricity water bill utility charge power kwh 전기 수도 전기세 수도세 요금 공과금 전기요금 電気 水道 電気代 電費 电费 水費 水费 tiền điện tiền nước электричество вода счёт electricidad agua factura$$, 1530, true,
  $$전기·수도 요금은 어떻게 내요?$$, $$電気・水道代はどうなりますか?$$, $$水電費怎麼算?$$, $$水电费怎么算?$$, $$Tiền điện nước tính thế nào?$$, $$Как оплачиваются электричество и вода?$$, $$¿Cómo se cobran la luz y el agua?$$,
  $$전기·수도: 4주마다 2,400페소를 현지 납부비와 함께 냅니다. 더 많이 쓰면 초과분이 부과되고(전기 1kWh당 20페소, 수도 1일 10페소), 덜 사용해도 환불은 없습니다. 퇴실 시 정산 고지서가 나오며 만기일 전까지 납부해야 합니다(늦으면 1일 10페소 페널티). 요청하면 세부 내역을 확인할 수 있습니다.$$,
  $$電気・水道:4週ごとに2,400ペソを現地費用と一緒に支払います。多く使うと超過分が請求され(電気1kWhあたり20ペソ、水道1日10ペソ)、少なく使っても返金はありません。退寮時に精算書が出るので期限までに支払ってください(遅れると1日10ペソのペナルティ)。希望すれば明細を確認できます。$$,
  $$水電費:每4週2,400披索，與當地費用一起繳。用量超過會加收(電費每度20披索，水費每天10披索)，用得少也不退費。退宿時會發結算單，請在到期日前繳清(逾期每天罰10披索)。可申請查看明細。$$,
  $$水电费:每4周2,400比索，与当地费用一起缴。用量超过会加收(电费每度20比索，水费每天10比索)，用得少也不退费。退宿时会发结算单，请在到期日前缴清(逾期每天罚10比索)。可申请查看明细。$$,
  $$Điện & nước: ₱2,400 mỗi 4 tuần, nộp cùng phí địa phương. Dùng nhiều hơn thì trả thêm phần vượt (điện ₱20/kWh, nước ₱10/ngày). Dùng ít hơn cũng không được hoàn tiền. Khi trả phòng sẽ có hóa đơn quyết toán, hãy trả trước hạn (trễ phạt ₱10/ngày). Có thể yêu cầu xem chi tiết.$$,
  $$Электричество и вода: ₱2,400 каждые 4 недели вместе с местными сборами. Если расход больше, доплачивается превышение (электричество ₱20 за кВт·ч, вода ₱10 в день). Если меньше — деньги не возвращаются. При выезде выдаётся итоговый счёт; оплатите его до срока (штраф ₱10 в день за просрочку). Детализацию можно запросить.$$,
  $$Luz y agua: ₱2,400 cada 4 semanas, junto con las tasas locales. Si consumes más, se cobra el exceso (luz ₱20 por kWh, agua ₱10 por día). Si consumes menos, no hay reembolso. Al salir recibes una factura final; págala antes de su vencimiento (₱10 de recargo por día de retraso). Puedes pedir el desglose.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How are electricity and water charged?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$How do visa extension, ACR I-card and ECC work?$$, $$Visa & immigration (fees follow the Bureau of Immigration and can change)
- Visa extension: your visa must be extended every month, and SMEAG does it for you. At the first extension, pay for all extensions up to your return date, in pesos only. Fees already paid to immigration are not refunded if you leave early. Travelling outside the Philippines? Tell the visa staff at least 2 weeks before your extension.
- ACR I-card: issued at your 2nd visa extension, ₱4,500 (pesos only).
- ECC: needed if you stayed 6 months or more; processed 3 weeks before you leave. Bring four 2×2 photos and ₱1,000. You must go to immigration yourself (fingerprints; wear neat clothes).
- Annual fee: foreigners who entered between January and October pay ₱810 between January and March of the next year.
- SSP: valid for your registered period only (max 6 months). A new school needs a new SSP.
You may also handle immigration yourself, but then you are responsible for it.$$,
  $$visa extension extend acr i-card icard ecc immigration ssp annual fee 비자 비자연장 연장 아이카드 이민국 연회비 ビザ 延長 入国管理局 簽證 签证 延簽 延签 移民局 gia hạn visa thị thực di trú виза продление иммиграция visado extensión inmigración$$, 1540, true,
  $$비자 연장·ACR I-card·ECC는 어떻게 해요?$$, $$ビザ延長・ACR I-card・ECCはどうなりますか?$$, $$延簽、ACR I-card、ECC怎麼辦?$$, $$延签、ACR I-card、ECC怎么办?$$, $$Gia hạn visa, ACR I-card, ECC thế nào?$$, $$Как работают продление визы, ACR I-card и ECC?$$, $$¿Cómo funcionan la extensión del visado, la ACR I-card y el ECC?$$,
  $$비자·이민국 업무 (비용은 이민국 발표에 따라 변경될 수 있음)
- 비자 연장: 비자는 매월 연장해야 하며 교육센터에서 일괄 연장합니다. 첫 연장 때 귀국일까지의 연장 비용을 일시불로 내야 하고, 페소로만 납부할 수 있습니다. 이민국에 이미 낸 비용은 조기 귀국해도 환불되지 않습니다. 필리핀 외 다른 나라 여행 계획이 있으면 비자 연장 최소 2주 전에 비자 담당 직원에게 알려 주세요.
- ACR I-card: 두 번째 비자 연장 때 발급, 4,500페소(페소만 가능)
- ECC: 필리핀에 6개월 이상 체류한 경우 필요, 출국 3주 전에 진행. 2×2 사진 4장과 1,000페소 준비. 지문 날인 때문에 본인이 직접 이민국에 가야 하며 단정한 복장 필요
- Annual fee: 1~10월에 입국한 외국인은 다음 해 1~3월에 810페소 납부
- SSP: 등록 기간만큼만 유효(최대 6개월). 학원을 옮기면 새로 발급받아야 함
이민국 업무를 개별로 처리할 수도 있지만, 이 경우 모든 책임은 학생에게 있습니다.$$,
  $$ビザ・入国管理局関連(費用は入国管理局の発表により変わることがあります)
- ビザ延長:ビザは毎月延長が必要で、学校がまとめて延長します。初回延長時に帰国日までの延長費用を一括で支払い、ペソのみ可。入国管理局に支払った費用は早期帰国でも返金されません。フィリピン以外の国へ旅行する予定があれば、ビザ延長の2週間前までにビザ担当者に伝えてください。
- ACR I-card:2回目のビザ延長時に発行、4,500ペソ(ペソのみ)
- ECC:フィリピンに6か月以上滞在した場合に必要、出国3週間前に手続き。2×2写真4枚と1,000ペソを用意。指紋押捺のため本人が入国管理局へ行く必要があり、きちんとした服装で
- Annual fee:1〜10月に入国した外国人は翌年1〜3月に810ペソを納付
- SSP:登録期間のみ有効(最大6か月)。学校を移る場合は再発行が必要
個人で手続きすることもできますが、その場合の責任はすべて本人にあります。$$,
  $$簽證與移民局事務(費用依移民局公告可能變動)
- 簽證延長:簽證每月都要延長，由學校統一辦理。第一次延長時須一次付清到回國日為止的延簽費用，只收披索。已繳給移民局的費用，提前回國也不退。若計劃到菲律賓以外的國家旅行，請在延簽前至少2週告知簽證負責人。
- ACR I-card:第二次延簽時辦理，4,500披索(只收披索)
- ECC:在菲律賓停留6個月以上者需要，出境前3週辦理。準備2×2照片4張和1,000披索。須本人親自到移民局按指紋，請穿著整齊
- Annual fee:1~10月入境的外國人須在隔年1~3月繳810披索
- SSP:只在登記期間有效(最長6個月)。換學校須重新辦理
也可以自行辦理移民局事務，但所有責任由學生自負。$$,
  $$签证与移民局事务(费用根据移民局公告可能变动)
- 签证延期:签证每月都要延期，由学校统一办理。第一次延期时须一次付清到回国日为止的延签费用，只收比索。已交给移民局的费用，提前回国也不退。如计划去菲律宾以外的国家旅行，请在延签前至少2周告知签证负责人。
- ACR I-card:第二次延签时办理，4,500比索(只收比索)
- ECC:在菲律宾停留6个月以上者需要，出境前3周办理。准备2×2照片4张和1,000比索。须本人亲自到移民局按指纹，请穿着整齐
- Annual fee:1~10月入境的外国人须在次年1~3月缴纳810比索
- SSP:只在登记期间有效(最长6个月)。换学校须重新办理
也可以自行办理移民局事务，但所有责任由学生自负。$$,
  $$Visa & di trú (phí theo Cục Di trú và có thể thay đổi)
- Gia hạn visa: visa phải gia hạn hằng tháng, trường làm giúp bạn. Lần gia hạn đầu tiên, trả một lần cho tất cả các lần gia hạn đến ngày về nước, chỉ nhận peso. Phí đã nộp cho cục di trú không hoàn lại nếu về sớm. Có kế hoạch đi nước khác ngoài Philippines? Báo nhân viên visa ít nhất 2 tuần trước kỳ gia hạn.
- ACR I-card: cấp ở lần gia hạn visa thứ 2, ₱4,500 (chỉ nhận peso).
- ECC: cần nếu ở Philippines từ 6 tháng trở lên; làm 3 tuần trước khi rời đi. Mang 4 ảnh 2×2 và ₱1,000. Phải tự đến cục di trú (lấy dấu vân tay; ăn mặc lịch sự).
- Phí thường niên: người nước ngoài nhập cảnh từ tháng 1 đến tháng 10 nộp ₱810 trong tháng 1–3 năm sau.
- SSP: chỉ có hiệu lực trong thời gian đăng ký (tối đa 6 tháng). Chuyển trường phải làm SSP mới.
Bạn có thể tự làm thủ tục di trú, nhưng khi đó bạn tự chịu trách nhiệm.$$,
  $$Виза и иммиграция (сборы устанавливает иммиграционное бюро, они могут меняться)
- Продление визы: визу нужно продлевать каждый месяц, SMEAG делает это за вас. При первом продлении оплатите все продления до даты отъезда, только в песо. Уплаченное в иммиграцию не возвращается при досрочном отъезде. Едете за пределы Филиппин? Сообщите сотруднику по визам минимум за 2 недели до продления.
- ACR I-card: оформляется при 2-м продлении визы, ₱4,500 (только песо).
- ECC: нужен, если вы пробыли 6 месяцев и больше; оформляется за 3 недели до отъезда. Нужны четыре фото 2×2 и ₱1,000. В иммиграцию нужно прийти лично (отпечатки пальцев; опрятная одежда).
- Ежегодный сбор: иностранцы, въехавшие с января по октябрь, платят ₱810 с января по март следующего года.
- SSP: действует только на зарегистрированный срок (максимум 6 месяцев). В новой школе нужен новый SSP.
Можно оформлять всё самостоятельно, но тогда ответственность на вас.$$,
  $$Visado e inmigración (las tasas las fija la Oficina de Inmigración y pueden cambiar)
- Extensión del visado: el visado se extiende cada mes y SMEAG lo hace por ti. En la primera extensión pagas todas las extensiones hasta tu fecha de regreso, solo en pesos. Lo ya pagado a inmigración no se devuelve si te vas antes. ¿Vas a viajar fuera de Filipinas? Avisa al encargado de visados al menos 2 semanas antes de la extensión.
- ACR I-card: se emite en la 2.ª extensión del visado, ₱4,500 (solo pesos).
- ECC: necesario si estuviste 6 meses o más; se tramita 3 semanas antes de irte. Lleva cuatro fotos 2×2 y ₱1,000. Debes ir en persona a inmigración (huellas dactilares; ropa formal).
- Tasa anual: los extranjeros que entraron entre enero y octubre pagan ₱810 entre enero y marzo del año siguiente.
- SSP: válido solo para tu periodo registrado (máx. 6 meses). En una escuela nueva necesitas un SSP nuevo.
Puedes hacer los trámites tú mismo, pero entonces la responsabilidad es tuya.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do visa extension, ACR I-card and ECC work?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$Who keeps my passport?$$, $$SMEAG keeps your passport (to prevent loss and for visa extensions) and gives it back 2–3 days before you leave, together with your deposit. You may keep it yourself, but you must bring it to the office in time for each visa extension (there is no reminder). If you are leaving the Philippines (even for a trip), tell the admin manager and the visa staff your exact date at least 2 weeks before.$$,
  $$passport keep return safe 여권 보관 반환 パスポート 保管 護照 护照 保管 hộ chiếu паспорт pasaporte$$, 1550, true,
  $$여권은 누가 보관해요?$$, $$パスポートは誰が保管しますか?$$, $$護照由誰保管?$$, $$护照由谁保管?$$, $$Ai giữ hộ chiếu của tôi?$$, $$Кто хранит мой паспорт?$$, $$¿Quién guarda mi pasaporte?$$,
  $$여권은 분실 방지와 비자 연장을 위해 교육센터에서 일괄 보관하고, 출국 2~3일 전에 보증금과 함께 돌려드립니다. 본인이 보관해도 되지만, 비자 연장 시기에 맞춰 직접 사무실에 제출해야 합니다(별도 통보 없음). 필리핀을 떠날 예정이면(여행 포함) 최소 2주 전에 정확한 출국일과 일정을 행정매니저와 비자 담당 직원에게 알려 주세요.$$,
  $$パスポートは紛失防止とビザ延長のため学校でまとめて保管し、出国2〜3日前に保証金と一緒にお返しします。自分で保管してもかまいませんが、ビザ延長の時期に合わせて自分でオフィスへ提出してください(通知はありません)。フィリピンを出る予定がある場合(旅行を含む)は、少なくとも2週間前に正確な出国日と日程を管理マネージャーとビザ担当者に伝えてください。$$,
  $$為防止遺失並辦理延簽，護照由學校統一保管，出境前2~3天連同押金一起歸還。也可以自己保管，但須配合延簽時間自行交到辦公室(不另行通知)。若要離開菲律賓(包括旅行)，請至少2週前把準確的出境日期與行程告知行政經理和簽證負責人。$$,
  $$为防止丢失并办理延签，护照由学校统一保管，出境前2~3天连同押金一起归还。也可以自己保管，但须配合延签时间自行交到办公室(不另行通知)。如果要离开菲律宾(包括旅行)，请至少2周前把准确的出境日期和行程告知行政经理和签证负责人。$$,
  $$Trường giữ hộ chiếu của bạn (để tránh mất và để gia hạn visa) và trả lại 2–3 ngày trước khi bạn rời đi, cùng với tiền cọc. Bạn có thể tự giữ, nhưng phải tự mang đến văn phòng đúng lúc gia hạn visa (không có nhắc nhở). Nếu rời Philippines (kể cả đi du lịch), hãy báo ngày chính xác cho quản lý hành chính và nhân viên visa ít nhất 2 tuần trước.$$,
  $$SMEAG хранит ваш паспорт (чтобы он не потерялся и для продления визы) и возвращает его за 2–3 дня до отъезда вместе с депозитом. Можно хранить самому, но к каждому продлению визы нужно вовремя принести его в офис (напоминаний нет). Если уезжаете из Филиппин (даже в поездку), сообщите точную дату административному менеджеру и сотруднику по визам минимум за 2 недели.$$,
  $$SMEAG guarda tu pasaporte (para evitar pérdidas y para las extensiones del visado) y te lo devuelve 2–3 días antes de irte, junto con el depósito. Puedes guardarlo tú, pero debes llevarlo a la oficina a tiempo para cada extensión (no hay recordatorio). Si vas a salir de Filipinas (aunque sea de viaje), di tu fecha exacta al gerente administrativo y al encargado de visados al menos 2 semanas antes.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Who keeps my passport?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$How do I extend my course?$$, $$To extend: apply 4 weeks before your course ends and pay 2 weeks before it ends. If it isn't paid 2 weeks before the end, the extension is cancelled automatically.$$,
  $$extend extension longer stay more weeks 연장 연장신청 기간 연장 延長 延長申請 延長 延长 续课 gia hạn khóa học продлить продление ampliar extensión$$, 1560, true,
  $$연수 기간을 연장하고 싶어요.$$, $$期間を延長したいです。$$, $$我想延長課程。$$, $$我想延长课程。$$, $$Tôi muốn gia hạn khóa học.$$, $$Как продлить обучение?$$, $$¿Cómo amplío mi curso?$$,
  $$연장 신청: 수업 종료 4주 전에 신청하고 종료 2주 전까지 입금해야 합니다. 종료 2주 전까지 입금되지 않으면 자동 취소됩니다.$$,
  $$延長:コース終了の4週間前に申請し、終了2週間前までに入金してください。終了2週間前までに入金がない場合は自動キャンセルになります。$$,
  $$延長:請在課程結束前4週申請，並在結束前2週付款。結束前2週仍未付款，會自動取消。$$,
  $$延长:请在课程结束前4周申请，并在结束前2周付款。结束前2周仍未付款，会自动取消。$$,
  $$Gia hạn: đăng ký 4 tuần trước khi khóa học kết thúc và thanh toán 2 tuần trước khi kết thúc. Nếu chưa thanh toán trước 2 tuần, việc gia hạn sẽ tự động bị hủy.$$,
  $$Продление: подайте заявку за 4 недели до окончания курса и оплатите за 2 недели до окончания. Если оплаты нет за 2 недели до конца, продление автоматически отменяется.$$,
  $$Para ampliar: solicítalo 4 semanas antes de que termine tu curso y paga 2 semanas antes del final. Si no está pagado 2 semanas antes, la ampliación se cancela automáticamente.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I extend my course?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$Can I hold (pause) my course?$$, $$Holding (pausing) your course is possible for 4 weeks or more. The remaining period minus 2 weeks is kept for you. You must come back within 6 months; if you cancel instead, the refund rules apply.$$,
  $$hold holding pause break stop come back later 홀딩 수업홀딩 중단 휴학 잠시 ホールディング 休止 中断 暫停 暂停 保留 tạm dừng bảo lưu пауза заморозить pausa congelar$$, 1570, true,
  $$수업을 홀딩할 수 있어요?$$, $$授業をホールディングできますか?$$, $$可以暫停課程嗎?$$, $$可以暂停课程吗?$$, $$Có bảo lưu khóa học được không?$$, $$Можно заморозить курс?$$, $$¿Puedo congelar mi curso?$$,
  $$수업 홀딩은 4주 이상일 때 가능합니다. 잔여 기간에서 2주를 제외한 나머지가 보장됩니다. 6개월 이내에 다시 입교해야 하며, 취소를 원하면 환불 규정에 따라 환불합니다.$$,
  $$授業のホールディング(休止)は4週間以上から可能です。残り期間から2週間を除いた分が保証されます。6か月以内に再入学する必要があり、キャンセルする場合は返金規定に従います。$$,
  $$課程保留(暫停)須4週以上。保留剩餘期間扣除2週後的部分。須在6個月內回校；若要取消，則依退費規定辦理。$$,
  $$课程保留(暂停)须4周以上。保留剩余期间扣除2周后的部分。须在6个月内回校；如要取消，则按退费规定办理。$$,
  $$Bảo lưu (tạm dừng) khóa học: được khi từ 4 tuần trở lên. Thời gian còn lại trừ 2 tuần sẽ được giữ cho bạn. Phải quay lại trong vòng 6 tháng; nếu hủy thì áp dụng quy định hoàn tiền.$$,
  $$Заморозить курс можно на 4 недели и больше. За вами сохраняется оставшийся срок минус 2 недели. Вернуться нужно в течение 6 месяцев; если вместо этого отменяете — действуют правила возврата.$$,
  $$Puedes congelar (pausar) tu curso por 4 semanas o más. Se te guarda el periodo restante menos 2 semanas. Debes volver en 6 meses; si en cambio cancelas, se aplican las normas de reembolso.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I hold (pause) my course?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$What are the refund rules?$$, $$Refund rules
- After 50% of the course period has passed: no refund (visa and I-card fees are refunded 100% if not yet filed with immigration).
- Refunds are in 4-week units: 60% of the remaining fees.
- Processed within 30 days through your agency (registration fee and SSP are not refunded).
- If you must cancel because of your own illness or a death in your immediate family: 50% of the remaining weeks, whenever you tell us (doctor's certificate needed).
- Course / room type change: 60% of the difference per week (₱500 change fee each time).$$,
  $$refund refunds cancel cancellation money back leave early 환불 환불규정 취소 조기귀국 返金 キャンセル 退費 退费 取消 hoàn tiền hủy возврат денег отмена reembolso cancelación$$, 1580, true,
  $$환불 규정이 어떻게 돼요?$$, $$返金規定は?$$, $$退費規定是什麼?$$, $$退费规定是什么?$$, $$Quy định hoàn tiền thế nào?$$, $$Какие правила возврата?$$, $$¿Cuáles son las normas de reembolso?$$,
  $$환불 규정
- 코스 개강 후 전체 기간의 50%가 지나면 환불 불가 (VISA, I-card는 이민국에 접수 전이면 100% 환불)
- 4주 단위로 환불 신청 가능: 잔여 비용의 60% 환불
- 모든 환불은 30일 내 처리, 수속처(유학원)를 통해 환불 (등록비와 SSP 발급비 제외)
- 학업이 불가능한 본인 질병이나 직계가족 사망으로 취소하는 경우: 통보 시점과 관계없이 잔여 주수의 50% 환불 (의사 진단서 필수)
- 코스·기숙사 인실 변경: 1주 단위로 차액의 60% 지급 (변경비 매회 500페소)$$,
  $$返金規定
- コース開始後、全期間の50%を過ぎると返金不可(ビザ・I-cardは入国管理局に未申請なら100%返金)
- 4週間単位で返金申請可能:残り費用の60%を返金
- 返金は30日以内に処理、留学エージェントを通じて返金(登録料とSSP発行費は除く)
- 学業が続けられない本人の病気や直系家族の死亡によるキャンセル:通知時期に関係なく残り週数の50%を返金(医師の診断書が必要)
- コース・部屋タイプの変更:1週間単位で差額の60%(変更手数料は毎回500ペソ)$$,
  $$退費規定
- 開課後超過全部期間的50%不予退費(簽證、I-card若尚未送交移民局可100%退費)
- 以4週為單位申請退費:退還剩餘費用的60%
- 所有退費在30天內處理，透過代辦退款(註冊費與SSP辦理費除外)
- 因本人疾病無法上課或直系親屬過世而必須取消:不論何時通知，退還剩餘週數的50%(須附醫師診斷書)
- 變更課程或房型:以週為單位退還差額的60%(每次變更費500披索)$$,
  $$退费规定
- 开课后超过全部期间的50%不予退费(签证、I-card如尚未提交移民局可100%退费)
- 以4周为单位申请退费:退还剩余费用的60%
- 所有退费在30天内处理，通过中介退款(注册费和SSP办理费除外)
- 因本人疾病无法上课或直系亲属去世而必须取消:不论何时通知，退还剩余周数的50%(须附医生诊断书)
- 变更课程或房型:按周退还差额的60%(每次变更费500比索)$$,
  $$Quy định hoàn tiền
- Đã qua 50% thời gian khóa học: không hoàn tiền (phí visa và I-card hoàn 100% nếu chưa nộp cho cục di trú).
- Hoàn tiền theo đơn vị 4 tuần: 60% số phí còn lại.
- Xử lý trong 30 ngày qua trung tâm du học của bạn (không hoàn phí đăng ký và SSP).
- Phải hủy vì bệnh của bản thân hoặc người thân trực hệ qua đời: hoàn 50% số tuần còn lại, bất kể lúc nào báo (cần giấy bác sĩ).
- Đổi khóa / loại phòng: hoàn 60% chênh lệch theo tuần (phí đổi ₱500 mỗi lần).$$,
  $$Правила возврата
- После того как прошло 50% срока курса — возврата нет (сборы за визу и I-card возвращаются на 100%, если ещё не поданы в иммиграцию).
- Возврат по 4 недели: 60% оставшейся суммы.
- Оформляется в течение 30 дней через ваше агентство (регистрационный сбор и SSP не возвращаются).
- Если приходится отменить из-за собственной болезни или смерти близкого родственника: 50% за оставшиеся недели, когда бы вы ни сообщили (нужна справка врача).
- Смена курса / типа комнаты: 60% разницы за неделю (₱500 за каждую смену).$$,
  $$Normas de reembolso
- Pasado el 50% del curso: sin reembolso (las tasas de visado e I-card se devuelven al 100% si aún no se presentaron a inmigración).
- Reembolsos por bloques de 4 semanas: 60% de lo que queda.
- Se tramita en 30 días a través de tu agencia (la matrícula y el SSP no se devuelven).
- Si debes cancelar por enfermedad propia o fallecimiento de un familiar directo: 50% de las semanas restantes, sin importar cuándo avises (con certificado médico).
- Cambio de curso / tipo de habitación: 60% de la diferencia por semana (₱500 por cada cambio).$$
where not exists (select 1 from public.campus_bot_faq where question = 'What are the refund rules?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$What is the schedule for my first days?$$, $$First days at SMEAG
Arrival day: airport pick-up → campus → welcome kit (room key, schedule, temporary ID) → rest.
Day 1 (Monday): 7:45 breakfast; 8:30–12:00 level test (bring your passport, a pen, the Student Information sheet and a 5×5 cm photo); 12:00 meet your SA teacher at the theater; 13:00–15:00 orientation; from 15:30 Ayala Mall tour (money exchange, photos, SIM card), then free time. Under-18s come back with the manager; adults must be back by 11:00 PM.
Day 2 (Tuesday): 8:00 get your level test result and timetable from your SA teacher (theater); classes start 8:40; pay the local fees in full at Main Office Table 2 by 5:00 PM.$$,
  $$new student first day arrival orientation level test schedule ayala tour 신입생 첫날 도착 오리엔테이션 레벨테스트 일정 아얄라 新入生 初日 オリエンテーション レベルテスト 新生 第一天 入學 入学 新生 học viên mới ngày đầu kiểm tra trình độ новый студент первый день ориентация estudiante nuevo primer día orientación$$, 1590, true,
  $$신입생 첫날 일정이 어떻게 돼요?$$, $$新入生の最初の日程は?$$, $$新生前幾天的行程?$$, $$新生前几天的日程?$$, $$Lịch những ngày đầu thế nào?$$, $$Какое расписание первых дней?$$, $$¿Cuál es el horario de los primeros días?$$,
  $$신입생 일정
도착 당일: 공항 픽업 → 교육센터 도착 → 웰컴키트(방 열쇠, 신입생 일정표, 임시 ID) 수령 → 휴식
1일차(월요일): 07:45 아침식사 / 08:30~12:00 레벨테스트(준비물: 여권, 필기구, Student Information, 5×5cm 사진) / 12:00 극장에서 SA 선생님과 만남 / 13:00~15:00 오리엔테이션 / 15:30부터 아얄라몰 투어(환전, 사진 촬영, 유심 구매) 후 자유시간. 미성년자는 매니저와 함께 복귀, 성인은 23:00까지 스스로 복귀
2일차(화요일): 08:00 극장에서 SA 선생님에게 레벨테스트 결과와 시간표 수령 / 08:40 수업 시작 / 17:00까지 메인 오피스 2번 테이블에서 현지 납부비 일시불 완납$$,
  $$新入生の日程
到着日:空港ピックアップ→キャンパス到着→ウェルカムキット(部屋の鍵、日程表、仮ID)受け取り→休憩
1日目(月曜):07:45 朝食/08:30〜12:00 レベルテスト(持ち物:パスポート、筆記用具、Student Information、5×5cmの写真)/12:00 シアターでSA先生と顔合わせ/13:00〜15:00 オリエンテーション/15:30からアヤラモールツアー(両替、写真撮影、SIM購入)の後、自由時間。未成年はマネージャーと一緒に帰校、成人は23:00までに各自帰校
2日目(火曜):08:00 シアターでSA先生からレベルテスト結果と時間割を受け取る/08:40 授業開始/17:00までにメインオフィス2番テーブルで現地費用を一括払い$$,
  $$新生行程
抵達當天:機場接機→抵達學校→領取歡迎包(房間鑰匙、新生行程表、臨時ID)→休息
第1天(週一):07:45早餐/08:30~12:00分級測驗(攜帶護照、文具、Student Information、5×5cm照片)/12:00在劇場與SA老師見面/13:00~15:00新生說明會/15:30起阿亞拉購物中心導覽(換錢、拍照、買SIM卡)後自由活動。未成年者與經理一起回校，成人須在23:00前自行回校
第2天(週二):08:00在劇場向SA老師領取分級測驗結果與課表/08:40開始上課/17:00前在主辦公室2號桌一次繳清當地費用$$,
  $$新生日程
抵达当天:机场接机→到达学校→领取欢迎包(房间钥匙、新生日程表、临时ID)→休息
第1天(周一):07:45早餐/08:30~12:00分级测试(携带护照、文具、Student Information、5×5cm照片)/12:00在剧场与SA老师见面/13:00~15:00新生说明会/15:30起阿亚拉商场参观(换钱、拍照、买SIM卡)后自由活动。未成年人与经理一起回校，成人须在23:00前自行回校
第2天(周二):08:00在剧场向SA老师领取分级测试结果和课表/08:40开始上课/17:00前在主办公室2号桌一次性缴清当地费用$$,
  $$Những ngày đầu ở SMEAG
Ngày đến: đón ở sân bay → về trường → nhận bộ chào mừng (chìa khóa phòng, lịch trình, thẻ tạm) → nghỉ ngơi.
Ngày 1 (thứ Hai): 7:45 ăn sáng; 8:30–12:00 kiểm tra trình độ (mang hộ chiếu, bút, phiếu Student Information, ảnh 5×5 cm); 12:00 gặp giáo viên SA ở hội trường; 13:00–15:00 định hướng; từ 15:30 tham quan Ayala Mall (đổi tiền, chụp ảnh, mua SIM) rồi tự do. Dưới 18 tuổi về cùng quản lý; người lớn tự về trước 23:00.
Ngày 2 (thứ Ba): 8:00 nhận kết quả kiểm tra và thời khóa biểu từ giáo viên SA (hội trường); 8:40 bắt đầu học; nộp đủ phí địa phương tại bàn số 2 văn phòng chính trước 17:00.$$,
  $$Первые дни в SMEAG
День приезда: встреча в аэропорту → кампус → приветственный набор (ключ от комнаты, расписание, временный ID) → отдых.
День 1 (понедельник): 7:45 завтрак; 8:30–12:00 тест уровня (возьмите паспорт, ручку, анкету Student Information и фото 5×5 см); 12:00 встреча с SA-преподавателем в театре; 13:00–15:00 ориентация; с 15:30 поездка в Ayala Mall (обмен денег, фото, SIM-карта), потом свободное время. Несовершеннолетние возвращаются с менеджером; взрослые — сами до 23:00.
День 2 (вторник): 8:00 результаты теста и расписание у SA-преподавателя (театр); занятия с 8:40; до 17:00 полностью оплатите местные сборы у стола 2 главного офиса.$$,
  $$Primeros días en SMEAG
Día de llegada: recogida en el aeropuerto → campus → kit de bienvenida (llave de la habitación, horario, ID temporal) → descanso.
Día 1 (lunes): 7:45 desayuno; 8:30–12:00 prueba de nivel (trae el pasaporte, un bolígrafo, la hoja Student Information y una foto de 5×5 cm); 12:00 conoces a tu profesor SA en el teatro; 13:00–15:00 orientación; desde las 15:30 visita a Ayala Mall (cambio de dinero, fotos, tarjeta SIM) y tiempo libre. Los menores vuelven con el gerente; los adultos deben volver antes de las 23:00.
Día 2 (martes): 8:00 recibes el resultado de la prueba y tu horario del profesor SA (teatro); clases desde las 8:40; paga todas las tasas locales en la Mesa 2 de la oficina principal antes de las 17:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What is the schedule for my first days?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'fees', $$What do I need to do on checkout?$$, $$Checkout procedure
- Thursday of your last week: you get the checkout notice.
- 3 days before you leave: room inspection with staff.
- Thursday 2:00 PM – Friday 5:00 PM (may change with holidays): go to the main office, pay the electricity & water bill, return your e-money card, and get your passport and deposit back.
- When you leave, return your student ID, room key and ID case to security. Lost e-money card ₱200, lost room key ₱300.
- Go to the airport on your own.
- After checkout you are treated as a graduate and can't enter the campus without the senior manager's permission.$$,
  $$checkout check out leaving graduation last week deposit return procedure clearance 퇴실 퇴실절차 졸업 마지막주 보증금 반환 정산 退寮 卒業 保証金 退宿 結業 结业 押金 trả phòng tốt nghiệp tiền cọc выезд выпуск депозит salida graduación depósito$$, 1600, true,
  $$퇴실할 때 뭘 해야 해요?$$, $$退寮時に何をすればいいですか?$$, $$退宿要做什麼?$$, $$退宿要做什么?$$, $$Khi trả phòng cần làm gì?$$, $$Что нужно сделать при выезде?$$, $$¿Qué tengo que hacer al salir?$$,
  $$퇴실 절차
- 퇴실하는 주 목요일: 퇴실안내서 발부
- 퇴실 3일 전: 교육센터 직원과 기숙사 점검
- 목요일 14:00 ~ 금요일 17:00 (공휴일에 따라 바뀔 수 있음): 메인 오피스에서 전기·수도 요금 납부, 이머니 카드 반납 후 여권과 보증금 수령
- 퇴실할 때 학생 ID, 방 열쇠, ID 케이스를 Security staff에게 반납. 이머니 카드 분실 200페소, 방 열쇠 분실 300페소
- 공항까지는 본인이 직접 이동
- 퇴실 후에는 졸업생으로 처리되며, 선임매니저의 허가 없이는 교육센터에 들어올 수 없습니다.$$,
  $$退寮の手続き
- 退寮する週の木曜日:退寮案内書を発行
- 退寮3日前:スタッフと一緒に部屋の点検
- 木曜14:00〜金曜17:00(祝日により変わる場合あり):メインオフィスで電気・水道代を支払い、E-moneyカードを返却してパスポートと保証金を受け取る
- 退寮時に学生ID、部屋の鍵、IDケースをSecurity staffに返却。E-moneyカード紛失200ペソ、部屋の鍵紛失300ペソ
- 空港へは各自で移動
- 退寮後は卒業生扱いとなり、シニアマネージャーの許可なくキャンパスに入れません。$$,
  $$退宿流程
- 退宿當週週四:發放退宿通知書
- 退宿前3天:與學校員工一起檢查房間
- 週四14:00~週五17:00(遇假日可能變動):到主辦公室繳清水電費、歸還E-money卡，領回護照與押金
- 離開時把學生證、房間鑰匙、證件套交給Security staff。E-money卡遺失200披索，房間鑰匙遺失300披索
- 請自行前往機場
- 退宿後視為結業生，未經資深經理許可不得進入校區。$$,
  $$退宿流程
- 退宿当周周四:发放退宿通知书
- 退宿前3天:与学校员工一起检查房间
- 周四14:00~周五17:00(遇假日可能变动):到主办公室缴清水电费、归还E-money卡，领回护照和押金
- 离开时把学生证、房间钥匙、证件套交给Security staff。E-money卡丢失200比索，房间钥匙丢失300比索
- 请自行前往机场
- 退宿后视为结业生，未经资深经理许可不得进入校区。$$,
  $$Thủ tục trả phòng
- Thứ Năm của tuần cuối: nhận giấy thông báo trả phòng.
- 3 ngày trước khi đi: kiểm tra phòng cùng nhân viên.
- Thứ Năm 14:00 – thứ Sáu 17:00 (có thể đổi vì ngày lễ): đến văn phòng chính trả tiền điện nước, trả thẻ e-money và nhận lại hộ chiếu, tiền cọc.
- Khi rời đi, trả thẻ học viên, chìa khóa phòng và bao thẻ cho bảo vệ. Mất thẻ e-money ₱200, mất chìa khóa ₱300.
- Tự di chuyển ra sân bay.
- Sau khi trả phòng, bạn được xem là đã tốt nghiệp và không được vào trường nếu không có phép của quản lý cấp cao.$$,
  $$Порядок выезда
- Четверг последней недели: выдаётся уведомление о выезде.
- За 3 дня до отъезда: проверка комнаты вместе с сотрудником.
- Четверг 14:00 – пятница 17:00 (может сдвигаться из-за праздников): в главном офисе оплатите счёт за электричество и воду, сдайте карту e-money и получите паспорт и депозит.
- При отъезде сдайте охране студенческий ID, ключ от комнаты и чехол для ID. Потеря карты e-money ₱200, ключа ₱300.
- До аэропорта добирайтесь самостоятельно.
- После выезда вы считаетесь выпускником и не можете войти в кампус без разрешения старшего менеджера.$$,
  $$Proceso de salida
- Jueves de tu última semana: recibes el aviso de salida.
- 3 días antes de irte: revisión de la habitación con el personal.
- Jueves 14:00 – viernes 17:00 (puede cambiar por festivos): en la oficina principal paga la factura de luz y agua, devuelve la tarjeta e-money y recoge tu pasaporte y el depósito.
- Al irte, devuelve al personal de seguridad tu ID de estudiante, la llave y la funda del ID. Tarjeta e-money perdida ₱200, llave perdida ₱300.
- Ve al aeropuerto por tu cuenta.
- Después de la salida se te considera graduado y no puedes entrar al campus sin permiso del gerente principal.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What do I need to do on checkout?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'health', $$Hospitals: hospital information and phone numbers$$, $$Hospitals
- Cebu Doctors' University Hospital: (032) 253-7511
- The Hospital at MAAYO: (032) 888-2662
- University of Cebu Medical Center (UCMed, Korean nurse): (032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental (Korean dentist): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

Emergency (911 team): Capital 0995-621-0224, Encanto 0977-441-7426$$,
  $$hospital hospitals clinic doctor dentist dental sick emergency 911 phone number 병원 병원정보 정보 의사 치과 아파요 응급 전화번호 病院 病院情報 歯科 救急 醫院 医院 資訊 信息 牙科 急診 急诊 bệnh viện thông tin nha khoa cấp cứu больница больницы стоматолог скорая hospital hospitales dentista urgencias$$, 1610, true,
  $$병원 정보와 전화번호$$, $$病院情報と電話番号$$, $$醫院資訊與電話$$, $$医院信息与电话$$, $$Thông tin bệnh viện và số điện thoại$$, $$Больницы и телефоны$$, $$Hospitales y teléfonos$$,
  $$병원 정보
- Cebu Doctors' University Hospital: 032) 253-7511
- The Hospital at MAAYO: 032) 888-2662
- University of Cebu Medical Center (UCMed, 한국인 간호사 상주): 032) 517-0888 / 카카오톡 ucmedkorean
- Starwhite Dental (한국인 치과의사): 032) 420-0870 / 0915-915-5597 / 카카오톡 74dental

응급(911팀): 캐피탈 0995-621-0224, 엔칸토 0977-441-7426$$,
  $$病院情報
- Cebu Doctors' University Hospital:(032) 253-7511
- The Hospital at MAAYO:(032) 888-2662
- University of Cebu Medical Center(UCMed、韓国人看護師常駐):(032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental(韓国人歯科医):(032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

緊急(911チーム):キャピタル 0995-621-0224、エンカント 0977-441-7426$$,
  $$醫院資訊
- Cebu Doctors' University Hospital:(032) 253-7511
- The Hospital at MAAYO:(032) 888-2662
- University of Cebu Medical Center(UCMed，有韓籍護理師):(032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental(韓籍牙醫):(032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

緊急(911小組):Capital 0995-621-0224，Encanto 0977-441-7426$$,
  $$医院信息
- Cebu Doctors' University Hospital:(032) 253-7511
- The Hospital at MAAYO:(032) 888-2662
- University of Cebu Medical Center(UCMed，有韩籍护士):(032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental(韩籍牙医):(032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

紧急(911小组):Capital 0995-621-0224，Encanto 0977-441-7426$$,
  $$Thông tin bệnh viện
- Cebu Doctors' University Hospital: (032) 253-7511
- The Hospital at MAAYO: (032) 888-2662
- University of Cebu Medical Center (UCMed, có y tá người Hàn): (032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental (nha sĩ người Hàn): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

Khẩn cấp (đội 911): Capital 0995-621-0224, Encanto 0977-441-7426$$,
  $$Больницы
- Cebu Doctors' University Hospital: (032) 253-7511
- The Hospital at MAAYO: (032) 888-2662
- University of Cebu Medical Center (UCMed, есть корейская медсестра): (032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental (корейский стоматолог): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

Экстренная помощь (команда 911): Capital 0995-621-0224, Encanto 0977-441-7426$$,
  $$Hospitales
- Cebu Doctors' University Hospital: (032) 253-7511
- The Hospital at MAAYO: (032) 888-2662
- University of Cebu Medical Center (UCMed, enfermera coreana): (032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental (dentista coreano): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

Emergencias (equipo 911): Capital 0995-621-0224, Encanto 0977-441-7426$$
where not exists (select 1 from public.campus_bot_faq where question = 'Hospitals: hospital information and phone numbers');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'health', $$Is there a hospital with Korean-speaking staff?$$, $$University of Cebu Medical Center (UCMed) has a Korean nurse: (032) 517-0888 / KakaoTalk ucmedkorean.$$,
  $$korean hospital nurse korean speaking 한국어 한국인 병원 간호사 韓国語 病院 韓語 韩语 醫院 医院 bệnh viện tiếng Hàn корейский больница hospital coreano$$, 1620, true,
  $$한국어 되는 병원 있어요?$$, $$韓国語が通じる病院はありますか?$$, $$有會說韓語的醫院嗎?$$, $$有会说韩语的医院吗?$$, $$Có bệnh viện nói tiếng Hàn không?$$, $$Есть ли больница с корейскоговорящим персоналом?$$, $$¿Hay un hospital con personal que hable coreano?$$,
  $$University of Cebu Medical Center(UCMed)에 한국인 간호사가 상주합니다: 032) 517-0888 / 카카오톡 ucmedkorean$$,
  $$University of Cebu Medical Center(UCMed)に韓国人看護師が常駐しています:(032) 517-0888 / KakaoTalk ucmedkorean$$,
  $$University of Cebu Medical Center(UCMed)有韓籍護理師:(032) 517-0888 / KakaoTalk ucmedkorean$$,
  $$University of Cebu Medical Center(UCMed)有韩籍护士:(032) 517-0888 / KakaoTalk ucmedkorean$$,
  $$University of Cebu Medical Center (UCMed) có y tá người Hàn: (032) 517-0888 / KakaoTalk ucmedkorean.$$,
  $$В University of Cebu Medical Center (UCMed) есть корейская медсестра: (032) 517-0888 / KakaoTalk ucmedkorean.$$,
  $$El University of Cebu Medical Center (UCMed) tiene una enfermera coreana: (032) 517-0888 / KakaoTalk ucmedkorean.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Is there a hospital with Korean-speaking staff?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'health', $$Where is a dentist?$$, $$Starwhite Dental (Korean dentist): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental.$$,
  $$dentist dental tooth toothache 치과 이 치통 歯科 歯 牙科 牙痛 nha khoa răng стоматолог зуб dentista muela$$, 1630, true,
  $$치과는 어디 가요?$$, $$歯医者はどこですか?$$, $$牙醫在哪裡?$$, $$牙医在哪里?$$, $$Nha sĩ ở đâu?$$, $$Где стоматолог?$$, $$¿Dónde hay un dentista?$$,
  $$Starwhite Dental(한국인 치과의사): 032) 420-0870 / 0915-915-5597 / 카카오톡 74dental$$,
  $$Starwhite Dental(韓国人歯科医):(032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental$$,
  $$Starwhite Dental(韓籍牙醫):(032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental$$,
  $$Starwhite Dental(韩籍牙医):(032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental$$,
  $$Starwhite Dental (nha sĩ người Hàn): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental.$$,
  $$Starwhite Dental (корейский стоматолог): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental.$$,
  $$Starwhite Dental (dentista coreano): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Where is a dentist?');

insert into public.campus_bot_faq (campus, category, question, answer, keywords, sort, active,
  question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'health', $$Who do I call in an emergency?$$, $$SMEAG 911 team: Capital 0995-621-0224, Encanto 0977-441-7426.$$,
  $$emergency 911 urgent call ambulance 응급 911 긴급 구급차 救急 緊急 急診 急诊 緊急 紧急 cấp cứu khẩn cấp экстренная скорая emergencia urgencia$$, 1640, true,
  $$응급 상황엔 어디로 연락해요?$$, $$緊急時はどこに連絡しますか?$$, $$緊急情況打給誰?$$, $$紧急情况打给谁?$$, $$Khẩn cấp thì gọi ai?$$, $$Куда звонить в экстренной ситуации?$$, $$¿A quién llamo en una emergencia?$$,
  $$SMEAG 911팀: 캐피탈 0995-621-0224, 엔칸토 0977-441-7426$$,
  $$SMEAG 911チーム:キャピタル 0995-621-0224、エンカント 0977-441-7426$$,
  $$SMEAG 911小組:Capital 0995-621-0224，Encanto 0977-441-7426$$,
  $$SMEAG 911小组:Capital 0995-621-0224，Encanto 0977-441-7426$$,
  $$Đội 911 của SMEAG: Capital 0995-621-0224, Encanto 0977-441-7426.$$,
  $$Команда SMEAG 911: Capital 0995-621-0224, Encanto 0977-441-7426.$$,
  $$Equipo 911 de SMEAG: Capital 0995-621-0224, Encanto 0977-441-7426.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Who do I call in an emergency?');

-- Older entries: category and translated questions.
update public.campus_bot_faq set category = 'app', question_ko = $$이머니는 어떻게 충전해요?$$, question_ja = $$E-moneyはどうやってチャージしますか?$$, question_zh = $$E-money怎麼儲值?$$, question_cn = $$E-money怎么充值?$$, question_vi = $$Nạp e-money thế nào?$$, question_ru = $$Как пополнить e-money?$$, question_es = $$¿Cómo recargo mi e-money?$$
where question = 'How do I top up my e-money?';
update public.campus_bot_faq set category = 'app', question_ko = $$학생 카드로 어디서 결제할 수 있어요?$$, question_ja = $$学生カードはどこで使えますか?$$, question_zh = $$學生卡可以在哪裡付款?$$, question_cn = $$学生卡可以在哪里付款?$$, question_vi = $$Thẻ học viên thanh toán được ở đâu?$$, question_ru = $$Где можно платить студенческой картой?$$, question_es = $$¿Dónde puedo pagar con mi tarjeta de estudiante?$$
where question = 'Where can I pay with my student card?';
update public.campus_bot_faq set category = 'app', question_ko = $$카드를 잃어버렸어요. 어떻게 해요?$$, question_ja = $$カードをなくしました。どうすればいいですか?$$, question_zh = $$卡片遺失了怎麼辦?$$, question_cn = $$卡丢了怎么办?$$, question_vi = $$Tôi làm mất thẻ, phải làm sao?$$, question_ru = $$Я потерял карту. Что делать?$$, question_es = $$Perdí mi tarjeta. ¿Qué hago?$$
where question = 'I lost my card. What should I do?';
update public.campus_bot_faq set category = 'app', question_ko = $$퇴실할 때 남은 이머니는 어떻게 돌려받아요?$$, question_ja = $$帰国時に残ったE-moneyはどう返金されますか?$$, question_zh = $$離開時剩下的E-money怎麼退?$$, question_cn = $$离开时剩下的E-money怎么退?$$, question_vi = $$Khi về, e-money còn lại được hoàn thế nào?$$, question_ru = $$Как вернуть остаток e-money при отъезде?$$, question_es = $$¿Cómo recupero el e-money que me queda al irme?$$
where question = 'How do I get my remaining e-money back when I leave?';
update public.campus_bot_faq set category = 'app', question_ko = $$신청한 건 언제 결제돼요?$$, question_ja = $$申請の料金はいつ引き落とされますか?$$, question_zh = $$申請什麼時候扣款?$$, question_cn = $$申请什么时候扣款?$$, question_vi = $$Khi nào yêu cầu bị trừ tiền?$$, question_ru = $$Когда списываются деньги за заявку?$$, question_es = $$¿Cuándo se cobra mi solicitud?$$
where question = 'When is my request charged?';
update public.campus_bot_faq set category = 'app', question_ko = $$공항 픽업은 어떻게 신청해요?$$, question_ja = $$空港ピックアップはどう申し込みますか?$$, question_zh = $$機場接機怎麼申請?$$, question_cn = $$机场接机怎么申请?$$, question_vi = $$Đặt đón sân bay thế nào?$$, question_ru = $$Как заказать встречу в аэропорту?$$, question_es = $$¿Cómo reservo la recogida en el aeropuerto?$$
where question = 'How do I book an airport pickup?';
update public.campus_bot_faq set category = 'academic', question_ko = $$모의시험 점수는 어디서 봐요?$$, question_ja = $$模擬試験の点数はどこで見られますか?$$, question_zh = $$模擬考成績在哪裡看?$$, question_cn = $$模拟考成绩在哪里看?$$, question_vi = $$Xem điểm thi thử ở đâu?$$, question_ru = $$Где мои результаты пробных тестов?$$, question_es = $$¿Dónde veo mis notas del examen de práctica?$$
where question = 'Where are my mock test scores?';
update public.campus_bot_faq set category = 'life', question_ko = $$입실·퇴실 규정이 어떻게 돼요?$$, question_ja = $$入寮・退寮のルールは?$$, question_zh = $$入住和退宿規定是什麼?$$, question_cn = $$入住和退宿规定是什么?$$, question_vi = $$Quy định nhận phòng và trả phòng thế nào?$$, question_ru = $$Какие правила заселения и выезда?$$, question_es = $$¿Cuáles son las normas de entrada y salida?$$
where question = 'What are the check-in and check-out rules?';
update public.campus_bot_faq set category = 'app', question_ko = $$구글 리뷰 이벤트가 있어요?$$, question_ja = $$Googleレビューのイベントはありますか?$$, question_zh = $$有Google評論活動嗎?$$, question_cn = $$有Google评论活动吗?$$, question_vi = $$Có sự kiện đánh giá Google không?$$, question_ru = $$Есть ли акция за отзыв в Google?$$, question_es = $$¿Hay un evento de reseñas en Google?$$
where question = 'Is there a Google review event?';
