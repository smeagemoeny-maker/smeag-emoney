-- SMEAG bot FAQ: Red Diary 2027 update -> 100 Q&As (백문백답) in 8 languages.

-- Updates 36 existing entries to the 2027 Red Diary (EN/KO written from the 2027 Red Diary, 6 other languages translated). Applied 2026-12-23.
-- The 27 new Q&As (ids 109-135) were added separately; this file only updates existing rows. Safe to run more than once.



update public.campus_bot_faq set answer = $faq$Send an "E-money settlement" request under Departure before your checkout day (after Graduation check and Checkout time). The office (Table 2 or 3) pays out the remaining balance in cash and releases your card.$faq$, answer_ko = $faq$퇴실 전에 [퇴실] 메뉴에서 졸업 확인 → 퇴실 시간 신청 다음에 [이머니 정산]을 신청하세요. 오피스(2번·3번 테이블)에서 남은 잔액을 현금으로 돌려드리고 카드를 반납 처리합니다.$faq$, answer_ja = $faq$退寮日の前に、[退寮]メニューで卒業確認 → 退寮時間の申請に続けて[Eマネー精算]を申請してください。オフィス（2番・3番テーブル）で残高を現金でお返しし、カードの返却手続きをします。$faq$, answer_zh = $faq$退宿日之前，請在[退宿]選單依序完成畢業確認 → 退宿時間申請，再申請[電子錢包結算]。辦公室（2號、3號桌）會以現金退還剩餘餘額，並辦理卡片歸還。$faq$, answer_cn = $faq$退宿日之前，请在[退宿]菜单依次完成毕业确认 → 退宿时间申请，再申请[电子钱包结算]。办公室（2号、3号桌）会以现金退还剩余余额，并办理卡片归还。$faq$, answer_vi = $faq$Gửi yêu cầu "Quyết toán ví điện tử" trong mục [Rời trường] trước ngày trả phòng (sau Kiểm tra tốt nghiệp và Giờ trả phòng). Văn phòng (Table 2 hoặc 3) sẽ trả lại số dư còn lại bằng tiền mặt và thu hồi thẻ của bạn.$faq$, answer_ru = $faq$Отправьте заявку «Расчёт по e-money» в разделе [Отъезд] до дня выезда (после «Проверки выпуска» и «Времени выезда»). Офис (Table 2 или 3) выдаст остаток наличными и закроет вашу карту.$faq$, answer_es = $faq$Envía una solicitud de "Liquidación de e-money" en [Salida] antes de tu día de salida (después de Revisión de graduación y Hora de salida). La oficina (Table 2 o 3) te devuelve el saldo restante en efectivo y da de baja tu tarjeta.$faq$ where id = 4;

update public.campus_bot_faq set answer = $faq$Go to Requests > Entrance > Airport pickup and enter the date, time and flight number before you fly (₱1,200, part of the local fees). Once the office assigns a driver, the card shows the driver's phone and a live map with the meeting place. For the ride back to the airport when you leave, use Departure > E-MAX service.$faq$, answer_ko = $faq$출국 전에 [신청] > [입실] > [공항 픽업]에서 날짜, 시간, 항공편 번호를 입력하세요(₱1,200, 현지 납부비에 포함). 오피스가 기사를 배정하면 기사 전화번호와 미팅 장소가 있는 실시간 지도가 표시됩니다. 퇴실할 때 공항으로 가는 차량은 [퇴실] > [E-MAX 서비스]에서 신청합니다.$faq$, answer_ja = $faq$出発前に[申請] > [入寮] > [空港ピックアップ]で日付、時間、便名を入力してください（₱1,200、現地費用に含まれます）。オフィスがドライバーを手配すると、ドライバーの電話番号と待ち合わせ場所が分かるリアルタイム地図が表示されます。退寮時に空港へ行く車は[退寮] > [E-MAXサービス]で申し込みます。$faq$, answer_zh = $faq$出發前請到[申請] > [入宿] > [機場接機]輸入日期、時間和航班號碼（₱1,200，包含在當地費用中）。辦公室安排司機後，會顯示司機電話和標示集合地點的即時地圖。退宿時要去機場的車，請在[退宿] > [E-MAX服務]申請。$faq$, answer_cn = $faq$出发前请到[申请] > [入宿] > [机场接机]输入日期、时间和航班号（₱1,200，包含在当地费用中）。办公室安排司机后，会显示司机电话和标示集合地点的实时地图。退宿时要去机场的车，请在[退宿] > [E-MAX服务]申请。$faq$, answer_vi = $faq$Vào [Yêu cầu > Nhập trường > Đón sân bay] và nhập ngày, giờ, số hiệu chuyến bay trước khi bay (₱1,200, nằm trong phí địa phương). Khi văn phòng phân công tài xế, thẻ sẽ hiện số điện thoại tài xế và bản đồ trực tiếp với điểm hẹn. Để ra sân bay khi về nước, dùng [Rời trường > Dịch vụ E-MAX].$faq$, answer_ru = $faq$Откройте [Заявки > Заезд > Встреча в аэропорту] и укажите дату, время и номер рейса до вылета (₱1,200, входит в местные сборы). Когда офис назначит водителя, в карточке появятся телефон водителя и карта в реальном времени с местом встречи. Чтобы доехать до аэропорта при отъезде, используйте [Отъезд > Сервис E-MAX].$faq$, answer_es = $faq$Ve a [Solicitudes > Llegada > Recogida en el aeropuerto] e indica la fecha, la hora y el número de vuelo antes de volar (₱1,200, incluido en las tarifas locales). Cuando la oficina asigne un conductor, la tarjeta mostrará su teléfono y un mapa en vivo con el punto de encuentro. Para ir al aeropuerto cuando te vayas, usa [Salida > Servicio E-MAX].$faq$ where id = 6;

update public.campus_bot_faq set category = $faq$life$faq$, question_ko = $faq$구글 리뷰 이벤트가 있어요?$faq$, question_ja = $faq$Googleレビューのイベントはありますか？$faq$, question_zh = $faq$有Google評論活動嗎？$faq$, question_cn = $faq$有Google评论活动吗？$faq$, question_vi = $faq$Có sự kiện đánh giá Google không?$faq$, question_ru = $faq$Есть ли акция за отзыв в Google?$faq$, question_es = $faq$¿Hay un evento de reseñas en Google?$faq$ where id = 108;

update public.campus_bot_faq set answer = $faq$Graduates, visitors and students from other campuses may visit Monday–Friday 12:00–8:00 PM. Visits are only on the 1st and 2nd floors (no dorms or classrooms). If you want to visit another SMEAG campus, get permission at the main office first.$faq$, answer_ko = $faq$수료생, 외부 방문객, 타 캠퍼스 학생은 월~금 12:00~20:00에 방문할 수 있습니다. 방문은 1~2층에서만 가능하며 기숙사와 강의실에는 들어갈 수 없습니다. 내가 다른 SMEAG 캠퍼스를 방문하려면 먼저 메인 오피스에서 허가를 받아야 합니다.$faq$, answer_ja = $faq$卒業生、外部の訪問者、他キャンパスの学生は月〜金 12:00〜午後8:00に訪問できます。訪問は1〜2階のみで、寮や教室には入れません。自分が他のSMEAGキャンパスを訪問したい場合は、先にメインオフィスで許可をもらってください。$faq$, answer_zh = $faq$結業生、外部訪客和其他校區的學生可在週一至週五 12:00〜晚上8:00 來訪。訪問僅限1〜2樓，不能進入宿舍和教室。如果你想去其他SMEAG校區，請先到主辦公室取得許可。$faq$, answer_cn = $faq$结业生、外部访客和其他校区的学生可在周一至周五 12:00〜晚上8:00 来访。访问仅限1〜2楼，不能进入宿舍和教室。如果你想去其他SMEAG校区，请先到主办公室取得许可。$faq$, answer_vi = $faq$Học viên đã tốt nghiệp, khách và học viên từ campus khác có thể đến thăm từ thứ Hai đến thứ Sáu, 12:00–8:00 PM. Chỉ được thăm ở tầng 1 và tầng 2 (không vào ký túc xá hay phòng học). Nếu bạn muốn đến campus SMEAG khác, hãy xin phép văn phòng chính trước.$faq$, answer_ru = $faq$Выпускники, гости и студенты других кампусов могут приходить с понедельника по пятницу, 12:00–8:00 PM. Посещение только на 1-м и 2-м этажах (без общежития и классов). Если хотите посетить другой кампус SMEAG, сначала получите разрешение в главном офисе.$faq$, answer_es = $faq$Exalumnos, visitantes y estudiantes de otros campus pueden visitar de lunes a viernes, 12:00–8:00 PM. Las visitas son solo en los pisos 1 y 2 (no en dormitorios ni aulas). Si quieres visitar otro campus de SMEAG, pide permiso primero en la oficina principal.$faq$ where id = 35;

update public.campus_bot_faq set answer = $faq$1. Attend the safety education in the theater, every Friday (or the day before a public holiday) 12:40–1:00 PM. If you miss it, get the "SMEAG Safety Education" form at Office Table 6 or use the QR code (12:40–3:00 PM). 2. Submit your stay-out / travel form (in the app: Requests > Campus life > Stay-out permission). No one else can fill it in for you. Long holidays follow the same rule.$faq$, answer_ko = $faq$1. 매주 금요일(또는 공휴일 전날) 12:40~13:00 극장에서 하는 안전교육에 참석하세요. 참석하지 못했다면 오피스 6번 테이블에서 'SMEAG Safety Education' 양식을 받아 제출하거나 QR 코드로 제출합니다(12:40~15:00). 2. 외박·여행 신청서를 제출하세요(앱: [신청] > [생활] > [외박 신청서]). 대리 작성은 안 됩니다. 장기 연휴도 같은 규정입니다.$faq$, answer_ja = $faq$1. 毎週金曜日（または祝日の前日）12:40〜午後1:00に劇場で行う安全教育に参加してください。参加できなかった場合は、オフィス6番テーブルで「SMEAG Safety Education」用紙をもらうか、QRコードで提出してください（12:40〜午後3:00）。2. 外泊・旅行申請書を提出してください（アプリ：[申請] > [キャンパス生活] > [外泊申請]）。他の人が代わりに記入することはできません。長期連休も同じルールです。$faq$, answer_zh = $faq$1. 每週五（或國定假日前一天）12:40〜下午1:00 在劇場參加安全教育。如果沒參加，請到辦公室6號桌領取「SMEAG Safety Education」表格，或用QR碼提交（12:40〜下午3:00）。2. 提交外宿・旅行申請表（App：[申請] > [校園生活] > [外宿申請]）。不能請別人代填。長假也適用相同規定。$faq$, answer_cn = $faq$1. 每周五（或公共假日前一天）12:40〜下午1:00 在剧场参加安全教育。如果没参加，请到办公室6号桌领取“SMEAG Safety Education”表格，或用二维码提交（12:40〜下午3:00）。2. 提交外宿・旅行申请表（App：[申请] > [校园生活] > [外宿申请]）。不能请别人代填。长假也适用相同规定。$faq$, answer_vi = $faq$1. Tham gia buổi giáo dục an toàn tại hội trường (theater) vào mỗi thứ Sáu (hoặc ngày trước ngày lễ) 12:40–1:00 PM. Nếu bỏ lỡ, hãy lấy mẫu "SMEAG Safety Education" tại Office Table 6 hoặc dùng mã QR (12:40–3:00 PM). 2. Nộp đơn ngủ ngoài / du lịch (trong app: [Yêu cầu > Đời sống > Xin ngủ ngoài]). Không ai được điền thay bạn. Kỳ nghỉ dài cũng áp dụng quy định này.$faq$, answer_ru = $faq$1. Пройдите инструктаж по безопасности в зале (theater) каждую пятницу (или накануне праздника) 12:40–1:00 PM. Если пропустили, возьмите форму «SMEAG Safety Education» у Office Table 6 или используйте QR-код (12:40–3:00 PM). 2. Подайте форму ночёвки вне кампуса / поездки (в приложении: [Заявки > Жизнь в кампусе > Ночёвка вне кампуса]). Никто не может заполнить её за вас. Для длинных праздников правило то же.$faq$, answer_es = $faq$1. Asiste a la charla de seguridad en el teatro, todos los viernes (o el día antes de un feriado) 12:40–1:00 PM. Si te la pierdes, pide el formulario "SMEAG Safety Education" en Office Table 6 o usa el código QR (12:40–3:00 PM). 2. Entrega tu formulario de dormir fuera / viaje (en la app: [Solicitudes > Vida en el campus > Permiso para dormir fuera]). Nadie puede llenarlo por ti. En vacaciones largas aplica la misma regla.$faq$ where id = 36;

update public.campus_bot_faq set answer = $faq$Only in person at the main office, 9:00 AM–6:00 PM. One form covers one night. Staying out more than 2 nights needs a manager's approval.$faq$, answer_ko = $faq$메인 오피스 방문 신청만 가능합니다(09:00~18:00). 한 번 신청에 1박만 허용되며, 2일을 넘는 외박은 매니저 승인이 필요합니다.$faq$, answer_ja = $faq$メインオフィスで直接申請する場合のみ可能です（午前9:00〜午後6:00）。1枚の申請で1泊のみです。2泊を超える外泊はマネージャーの承認が必要です。$faq$, answer_zh = $faq$只能親自到主辦公室申請（上午9:00〜下午6:00）。一份申請只限1晚。外宿超過2晚需要經理核准。$faq$, answer_cn = $faq$只能亲自到主办公室申请（上午9:00〜下午6:00）。一份申请只限1晚。外宿超过2晚需要经理批准。$faq$, answer_vi = $faq$Chỉ đăng ký trực tiếp tại văn phòng chính, 9:00 AM–6:00 PM. Mỗi đơn áp dụng cho một đêm. Ngủ ngoài hơn 2 đêm cần quản lý phê duyệt.$faq$, answer_ru = $faq$Только лично в главном офисе, 9:00 AM–6:00 PM. Одна форма — одна ночь. Для ночёвки вне кампуса больше 2 ночей нужно одобрение менеджера.$faq$, answer_es = $faq$Solo en persona en la oficina principal, 9:00 AM–6:00 PM. Un formulario cubre una noche. Dormir fuera más de 2 noches necesita la aprobación de un manager.$faq$ where id = 37;

update public.campus_bot_faq set answer = $faq$Monday–Saturday: breakfast 7:45–9:00, lunch 11:45–13:00, dinner 17:45–19:00. Sunday: brunch 10:30–13:00, dinner 17:45–19:00.$faq$, answer_ko = $faq$월~토: 아침 07:45~09:00, 점심 11:45~13:00, 저녁 17:45~19:00. 일요일: 브런치 10:30~13:00, 저녁 17:45~19:00.$faq$, answer_ja = $faq$月〜土：朝食 7:45〜9:00、昼食 11:45〜13:00、夕食 17:45〜19:00。日曜日：ブランチ 10:30〜13:00、夕食 17:45〜19:00。$faq$, answer_zh = $faq$週一至週六：早餐 7:45〜9:00、午餐 11:45〜13:00、晚餐 17:45〜19:00。週日：早午餐 10:30〜13:00、晚餐 17:45〜19:00。$faq$, answer_cn = $faq$周一至周六：早餐 7:45〜9:00、午餐 11:45〜13:00、晚餐 17:45〜19:00。周日：早午餐 10:30〜13:00、晚餐 17:45〜19:00。$faq$, answer_vi = $faq$Thứ Hai–thứ Bảy: bữa sáng 7:45–9:00, bữa trưa 11:45–13:00, bữa tối 17:45–19:00. Chủ nhật: bữa sáng muộn (brunch) 10:30–13:00, bữa tối 17:45–19:00.$faq$, answer_ru = $faq$Понедельник–суббота: завтрак 7:45–9:00, обед 11:45–13:00, ужин 17:45–19:00. Воскресенье: бранч 10:30–13:00, ужин 17:45–19:00.$faq$, answer_es = $faq$Lunes a sábado: desayuno 7:45–9:00, almuerzo 11:45–13:00, cena 17:45–19:00. Domingo: brunch 10:30–13:00, cena 17:45–19:00.$faq$ where id = 39;

update public.campus_bot_faq set answer = $faq$At Capital: the 1st-floor coffee shop, the 2nd-floor lobby, and on the 6th floor the study lounge and the gym.$faq$, answer_ko = $faq$캐피탈: 1층 커피숍, 2층 로비, 6층 스터디라운지와 헬스장에서 됩니다.$faq$, answer_ja = $faq$キャピタル：1階のコーヒーショップ、2階のロビー、6階の自習ラウンジとジムで使えます。$faq$, answer_zh = $faq$Capital校區：1樓咖啡店、2樓大廳，以及6樓的自習室和健身房。$faq$, answer_cn = $faq$Capital校区：1楼咖啡店、2楼大厅，以及6楼的自习室和健身房。$faq$, answer_vi = $faq$Tại Capital: quán cà phê tầng 1, sảnh tầng 2, và ở tầng 6 có phòng tự học (study lounge) và phòng gym.$faq$, answer_ru = $faq$В Capital: кофейня на 1-м этаже, лобби на 2-м этаже, а на 6-м этаже — зона для самостоятельных занятий (study lounge) и спортзал.$faq$, answer_es = $faq$En Capital: la cafetería del 1.er piso, el lobby del 2.º piso y, en el 6.º piso, la sala de estudio (study lounge) y el gimnasio.$faq$ where id = 41;

update public.campus_bot_faq set answer = $faq$1F cafeteria, laundry, coffee shop, MPR, Pusan Mart, Busy Bee · 2F classrooms (blocks A & B), main office, theater, Halls 1–3 · 3F male dorm · 4F male/female and family dorm · 5F female and family dorm · 6F classrooms (blocks C & D), official test center, study lounge, gym, table tennis, billiards. Address: E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_ko = $faq$1층 식당, 세탁실, 커피숍, MPR, 부산마트, Busy Bee · 2층 강의실(A·B블록), 메인 오피스, 극장, Hall 1~3 · 3층 남학생 기숙사 · 4층 남·여학생 및 가족 기숙사 · 5층 여학생 및 가족 기숙사 · 6층 강의실(C·D블록), 공인시험장, 스터디라운지, 헬스장, 탁구장, 당구장. 주소: E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_ja = $faq$1階 食堂、ランドリー、コーヒーショップ、MPR、Pusan Mart、Busy Bee · 2階 教室（A・Bブロック）、メインオフィス、劇場、Hall 1〜3 · 3階 男子寮 · 4階 男子・女子寮と家族寮 · 5階 女子寮と家族寮 · 6階 教室（C・Dブロック）、公式試験センター、自習ラウンジ、ジム、卓球、ビリヤード。住所：E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_zh = $faq$1樓 餐廳、洗衣房、咖啡店、MPR、Pusan Mart、Busy Bee · 2樓 教室（A、B區）、主辦公室、劇場、Hall 1〜3 · 3樓 男生宿舍 · 4樓 男女生宿舍及家庭宿舍 · 5樓 女生宿舍及家庭宿舍 · 6樓 教室（C、D區）、官方考場、自習室、健身房、桌球、撞球。地址：E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_cn = $faq$1楼 餐厅、洗衣房、咖啡店、MPR、Pusan Mart、Busy Bee · 2楼 教室（A、B区）、主办公室、剧场、Hall 1〜3 · 3楼 男生宿舍 · 4楼 男女生宿舍及家庭宿舍 · 5楼 女生宿舍及家庭宿舍 · 6楼 教室（C、D区）、官方考场、自习室、健身房、乒乓球、台球。地址：E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_vi = $faq$Tầng 1: căng tin, giặt ủi, quán cà phê, MPR, Pusan Mart, Busy Bee · Tầng 2: phòng học (khu A & B), văn phòng chính, hội trường (theater), Hall 1–3 · Tầng 3: ký túc xá nam · Tầng 4: ký túc xá nam/nữ và gia đình · Tầng 5: ký túc xá nữ và gia đình · Tầng 6: phòng học (khu C & D), trung tâm thi chính thức, phòng tự học, gym, bóng bàn, bi-a. Địa chỉ: E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_ru = $faq$1F: столовая, прачечная, кофейня, MPR, Pusan Mart, Busy Bee · 2F: классы (блоки A и B), главный офис, зал (theater), Hall 1–3 · 3F: мужское общежитие · 4F: мужское/женское и семейное общежитие · 5F: женское и семейное общежитие · 6F: классы (блоки C и D), официальный тестовый центр, зона для занятий, спортзал, настольный теннис, бильярд. Адрес: E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$, answer_es = $faq$1F: comedor, lavandería, cafetería, MPR, Pusan Mart, Busy Bee · 2F: aulas (bloques A y B), oficina principal, teatro, Halls 1–3 · 3F: dormitorio masculino · 4F: dormitorio masculino/femenino y familiar · 5F: dormitorio femenino y familiar · 6F: aulas (bloques C y D), centro oficial de exámenes, sala de estudio, gimnasio, ping-pong, billar. Dirección: E. Osmena St. cor. Bataan St., Guadalupe, Cebu City 6000.$faq$ where id = 42;

update public.campus_bot_faq set answer = $faq$Fill in the request form at the main office and write the time you want the visit (9:00 AM–8:00 PM). With your consent, maintenance, security or office staff can do the work even when you are out.$faq$, answer_ko = $faq$메인 오피스에서 신청서를 작성하고 원하는 방문 시간을 적어 주세요(09:00~20:00). 동의하시면 학생이 없어도 시설·보안·오피스 직원이 작업할 수 있습니다.$faq$, answer_ja = $faq$メインオフィスで申請書に記入し、希望する訪問時間を書いてください（午前9:00〜午後8:00）。同意していただければ、不在中でも設備・警備・オフィスのスタッフが作業できます。$faq$, answer_zh = $faq$請到主辦公室填寫申請表，並寫上希望的到訪時間（上午9:00〜晚上8:00）。如果你同意，即使你不在，維修、保全或辦公室人員也可以進行作業。$faq$, answer_cn = $faq$请到主办公室填写申请表，并写上希望的上门时间（上午9:00〜晚上8:00）。如果你同意，即使你不在，维修、保安或办公室人员也可以进行作业。$faq$, answer_vi = $faq$Điền phiếu yêu cầu tại văn phòng chính và ghi thời gian bạn muốn nhân viên đến (9:00 AM–8:00 PM). Nếu bạn đồng ý, nhân viên bảo trì, bảo vệ hoặc văn phòng có thể làm việc ngay cả khi bạn vắng mặt.$faq$, answer_ru = $faq$Заполните форму заявки в главном офисе и укажите удобное время визита (9:00 AM–8:00 PM). С вашего согласия ремонтники, охрана или сотрудники офиса могут выполнить работу, даже если вас нет в комнате.$faq$, answer_es = $faq$Llena el formulario de solicitud en la oficina principal y escribe la hora en que quieres la visita (9:00 AM–8:00 PM). Con tu permiso, el personal de mantenimiento, seguridad u oficina puede hacer el trabajo aunque no estés.$faq$ where id = 44;

update public.campus_bot_faq set answer = $faq$During the day ask a manager; at night ask the guard.$faq$, answer_ko = $faq$낮에는 매니저에게, 밤에는 가드에게 문의하세요.$faq$, answer_ja = $faq$昼間はマネージャーに、夜はガードに聞いてください。$faq$, answer_zh = $faq$白天請找經理，晚上請找警衛。$faq$, answer_cn = $faq$白天请找经理，晚上请找保安。$faq$, answer_vi = $faq$Ban ngày hỏi quản lý; ban đêm hỏi bảo vệ.$faq$, answer_ru = $faq$Днём обращайтесь к менеджеру, ночью — к охраннику.$faq$, answer_es = $faq$De día pregunta a un manager; de noche, al guardia.$faq$ where id = 45;

update public.campus_bot_faq set answer = $faq$Activities are every Saturday. Sign up and pay at Office Table 7 by Friday (cash only). The place changes every week; see the life board and the notices in the elevators. You can also send Requests > Campus life > Activity sign-up. SMEAG is not responsible for accidents outside the campus.$faq$, answer_ko = $faq$액티비티는 매주 토요일에 있습니다. 금요일까지 오피스 7번 테이블에서 신청하고 결제하세요(현금만). 장소는 매주 바뀌며 생활 게시판과 엘리베이터 공지에서 확인할 수 있습니다. 앱 [신청] > [생활] > [액티비티 신청]도 가능합니다. 교육센터 밖에서 일어난 사고는 책임지지 않습니다.$faq$, answer_ja = $faq$アクティビティは毎週土曜日です。金曜日までにオフィス7番テーブルで申し込み、支払いをしてください（現金のみ）。場所は毎週変わるので、生活掲示板とエレベーター内のお知らせを確認してください。アプリの[申請] > [キャンパス生活] > [アクティビティ申込]からも申し込めます。キャンパス外での事故についてSMEAGは責任を負いません。$faq$, answer_zh = $faq$活動每週六舉行。請在週五前到辦公室7號桌報名並付款（只收現金）。地點每週不同，請看生活公告欄和電梯內的公告。也可以在App的[申請] > [校園生活] > [活動報名]申請。校外發生的意外，SMEAG不負責任。$faq$, answer_cn = $faq$活动每周六举行。请在周五前到办公室7号桌报名并付款（只收现金）。地点每周不同，请看生活公告栏和电梯里的通知。也可以在App的[申请] > [校园生活] > [活动报名]申请。校外发生的意外，SMEAG不承担责任。$faq$, answer_vi = $faq$Hoạt động diễn ra vào mỗi thứ Bảy. Đăng ký và thanh toán tại Office Table 7 trước thứ Sáu (chỉ tiền mặt). Địa điểm thay đổi mỗi tuần; xem bảng tin đời sống và thông báo trong thang máy. Bạn cũng có thể gửi [Yêu cầu > Đời sống > Đăng ký hoạt động]. SMEAG không chịu trách nhiệm về tai nạn bên ngoài campus.$faq$, answer_ru = $faq$Мероприятия проходят каждую субботу. Запишитесь и оплатите у Office Table 7 до пятницы (только наличные). Место меняется каждую неделю; смотрите доску объявлений и объявления в лифтах. Также можно отправить [Заявки > Жизнь в кампусе > Запись на мероприятия]. SMEAG не несёт ответственности за несчастные случаи вне кампуса.$faq$, answer_es = $faq$Las actividades son todos los sábados. Inscríbete y paga en Office Table 7 hasta el viernes (solo efectivo). El lugar cambia cada semana; mira el tablón de vida estudiantil y los avisos en los ascensores. También puedes enviar [Solicitudes > Vida en el campus > Inscripción a actividades]. SMEAG no se hace responsable de accidentes fuera del campus.$faq$ where id = 48;

update public.campus_bot_faq set answer = $faq$6:40–8:00 AM, Monday to Friday (vocabulary and grammar). Sparta classes are mandatory for every course in your first 4 weeks; attendance under 90% = 1 warning.$faq$, answer_ko = $faq$월~금 06:40~08:00(어휘·문법)입니다. 모든 코스는 코스 시작 첫 4주 동안 스파르타 수업이 의무이며, 출석률이 90% 미만이면 경고 1회입니다.$faq$, answer_ja = $faq$月〜金の午前6:40〜8:00です（語彙・文法）。どのコースも最初の4週間はスパルタクラスが必須で、出席率が90%未満だと警告1回です。$faq$, answer_zh = $faq$週一至週五 上午6:40〜8:00（字彙・文法）。所有課程在前4週都必須上斯巴達課，出席率低於90% = 警告1次。$faq$, answer_cn = $faq$周一至周五 上午6:40〜8:00（词汇・语法）。所有课程在前4周都必须上斯巴达课，出勤率低于90% = 警告1次。$faq$, answer_vi = $faq$6:40–8:00 AM, thứ Hai đến thứ Sáu (từ vựng và ngữ pháp). Lớp Sparta là bắt buộc với mọi khóa học trong 4 tuần đầu; chuyên cần dưới 90% = 1 cảnh cáo.$faq$, answer_ru = $faq$6:40–8:00 AM, с понедельника по пятницу (лексика и грамматика). Занятия Sparta обязательны для всех курсов в первые 4 недели; посещаемость ниже 90% = 1 предупреждение.$faq$, answer_es = $faq$6:40–8:00 AM, de lunes a viernes (vocabulario y gramática). Las clases Sparta son obligatorias en todos los cursos durante tus primeras 4 semanas; asistencia menor al 90% = 1 advertencia.$faq$ where id = 53;

update public.campus_bot_faq set answer = $faq$7:00–8:35 PM, Monday to Wednesday (skills and techniques for the official exam). Mandatory in your first 4 weeks, like Morning Sparta.$faq$, answer_ko = $faq$월~수 19:00~20:35(공인시험 기술·전략)입니다. 모닝 스파르타처럼 첫 4주 동안 의무입니다.$faq$, answer_ja = $faq$月〜水の午後7:00〜8:35です（公式試験のスキルとテクニック）。モーニングスパルタと同じく、最初の4週間は必須です。$faq$, answer_zh = $faq$週一至週三 晚上7:00〜8:35（官方考試的技巧與策略）。和晨間斯巴達一樣，前4週必須參加。$faq$, answer_cn = $faq$周一至周三 晚上7:00〜8:35（官方考试的技巧与策略）。和早间斯巴达一样，前4周必须参加。$faq$, answer_vi = $faq$7:00–8:35 PM, thứ Hai đến thứ Tư (kỹ năng và chiến thuật cho kỳ thi chính thức). Bắt buộc trong 4 tuần đầu, giống Morning Sparta.$faq$, answer_ru = $faq$7:00–8:35 PM, с понедельника по среду (навыки и техники для официального экзамена). Обязательно в первые 4 недели, как и Morning Sparta.$faq$, answer_es = $faq$7:00–8:35 PM, de lunes a miércoles (habilidades y técnicas para el examen oficial). Obligatoria en tus primeras 4 semanas, igual que Morning Sparta.$faq$ where id = 54;

update public.campus_bot_faq set answer = $faq$Yes. Apply Monday–Wednesday. The service charge is ₱500 (plus any price difference); it is free if you changed in advance through your agency or on your first day. You must meet the entry level of the new course. Several changes at once are charged ₱500 only once.$faq$, answer_ko = $faq$네. 월~수요일에 신청하세요. 서비스비는 500페소(차액 별도)이며, 에이전시를 통해 미리 변경했거나 입교 첫날 변경하면 면제됩니다. 새 코스의 입교 조건을 충족해야 하고, 여러 항목을 동시에 변경하면 500페소는 1회만 부과됩니다.$faq$, answer_ja = $faq$はい。月〜水曜日に申請してください。手数料は₱500（差額は別途）です。エージェントを通じて事前に変更した場合や入学初日に変更した場合は無料です。新しいコースの入学レベルを満たす必要があります。複数の項目を同時に変更しても₱500は1回だけです。$faq$, answer_zh = $faq$可以。請在週一至週三申請。手續費₱500（差額另計）；若事先透過代辦變更或在入學第一天變更則免費。必須達到新課程的入學程度。同時變更多個項目，₱500只收一次。$faq$, answer_cn = $faq$可以。请在周一至周三申请。手续费₱500（差额另计）；若事先通过中介变更或在入学第一天变更则免费。必须达到新课程的入学水平。同时变更多个项目，₱500只收一次。$faq$, answer_vi = $faq$Có. Đăng ký từ thứ Hai đến thứ Tư. Phí dịch vụ là ₱500 (cộng phần chênh lệch giá nếu có); miễn phí nếu bạn đã đổi trước qua công ty du học hoặc vào ngày đầu tiên. Bạn phải đạt trình độ đầu vào của khóa mới. Đổi nhiều thứ cùng lúc chỉ tính ₱500 một lần.$faq$, answer_ru = $faq$Да. Подавайте заявку с понедельника по среду. Сбор — ₱500 (плюс разница в цене, если есть); бесплатно, если вы сменили курс заранее через агентство или в первый день. Нужно соответствовать входному уровню нового курса. За несколько изменений сразу ₱500 берётся только один раз.$faq$, answer_es = $faq$Sí. Solicítalo de lunes a miércoles. El cargo es de ₱500 (más la diferencia de precio, si hay); es gratis si cambiaste antes a través de tu agencia o el primer día. Debes tener el nivel de entrada del nuevo curso. Varios cambios a la vez se cobran ₱500 una sola vez.$faq$ where id = 60;

update public.campus_bot_faq set answer = $faq$Yes, if a teacher is free. Daytime 5 times a week ₱5,000 · night 4 times a week ₱4,000 · night 3 times a week ₱3,000. You can arrange the teacher, schedule and content. No classes on holidays and no refund for them; no refund if you cancel.$faq$, answer_ko = $faq$가용 강사가 있으면 가능합니다. 주간 주 5회 5,000페소 · 야간 주 4회 4,000페소 · 야간 주 3회 3,000페소. 강사, 스케줄, 수업 내용을 조정할 수 있습니다. 공휴일에는 수업이 없고 그에 대한 환불도 없으며, 취소 시 환불되지 않습니다.$faq$, answer_ja = $faq$空いている講師がいれば可能です。昼間 週5回 ₱5,000 · 夜 週4回 ₱4,000 · 夜 週3回 ₱3,000。講師、スケジュール、内容を調整できます。祝日は授業がなく、その分の返金もありません。キャンセルしても返金されません。$faq$, answer_zh = $faq$有空堂老師就可以。白天 每週5次 ₱5,000 · 晚上 每週4次 ₱4,000 · 晚上 每週3次 ₱3,000。可以調整老師、時間和上課內容。國定假日沒有課，也不退費；取消也不退費。$faq$, answer_cn = $faq$有空闲老师就可以。白天 每周5次 ₱5,000 · 晚上 每周4次 ₱4,000 · 晚上 每周3次 ₱3,000。可以调整老师、时间和上课内容。公共假日没有课，也不退款；取消也不退款。$faq$, answer_vi = $faq$Có, nếu còn giáo viên trống lịch. Ban ngày 5 buổi/tuần ₱5,000 · buổi tối 4 buổi/tuần ₱4,000 · buổi tối 3 buổi/tuần ₱3,000. Bạn có thể chọn giáo viên, lịch học và nội dung. Không có lớp vào ngày lễ và không hoàn tiền cho các ngày đó; không hoàn tiền nếu bạn hủy.$faq$, answer_ru = $faq$Да, если есть свободный преподаватель. Днём 5 раз в неделю ₱5,000 · вечером 4 раза в неделю ₱4,000 · вечером 3 раза в неделю ₱3,000. Можно выбрать преподавателя, расписание и содержание. В праздники занятий нет и деньги за них не возвращаются; при отмене возврата нет.$faq$, answer_es = $faq$Sí, si hay un profesor disponible. De día 5 veces por semana ₱5,000 · de noche 4 veces por semana ₱4,000 · de noche 3 veces por semana ₱3,000. Puedes elegir profesor, horario y contenido. No hay clases en feriados ni reembolso por ellos; no hay reembolso si cancelas.$faq$ where id = 62;

update public.campus_bot_faq set answer = $faq$At the main office, at least 2 weeks before the test date. Bring a copy of your passport and fill in the form. No refund after you apply, and late registration is not possible. UKVI test: paid by credit card (contact IRC).$faq$, answer_ko = $faq$메인 오피스에서 공인 시험일 2주 전까지 접수하세요. 여권 사본을 가져와 신청서를 작성합니다. 접수 후 환불 불가, 마감 후 등록 불가입니다. UKVI 시험은 신용카드 결제입니다(IRC 문의).$faq$, answer_ja = $faq$メインオフィスで、試験日の2週間前までに申し込んでください。パスポートのコピーを持ってきて申請書に記入します。申し込み後の返金はできず、締め切り後の登録もできません。UKVI試験：クレジットカード払い（IRCに問い合わせ）。$faq$, answer_zh = $faq$請在考試日2週前到主辦公室報名。帶護照影本並填寫申請表。報名後不退費，截止後也不能報名。UKVI考試：用信用卡付款（請洽IRC）。$faq$, answer_cn = $faq$请在考试日2周前到主办公室报名。带护照复印件并填写申请表。报名后不退款，截止后也不能报名。UKVI考试：用信用卡付款（请咨询IRC）。$faq$, answer_vi = $faq$Tại văn phòng chính, ít nhất 2 tuần trước ngày thi. Mang theo bản sao hộ chiếu và điền mẫu đơn. Không hoàn tiền sau khi đăng ký, và không thể đăng ký muộn. Bài thi UKVI: thanh toán bằng thẻ tín dụng (liên hệ IRC).$faq$, answer_ru = $faq$В главном офисе, не позднее чем за 2 недели до даты экзамена. Возьмите копию паспорта и заполните форму. После подачи заявки деньги не возвращаются, поздняя регистрация невозможна. Экзамен UKVI: оплата кредитной картой (обращайтесь в IRC).$faq$, answer_es = $faq$En la oficina principal, al menos 2 semanas antes de la fecha del examen. Trae una copia de tu pasaporte y llena el formulario. No hay reembolso después de inscribirte y no se aceptan inscripciones tardías. Examen UKVI: se paga con tarjeta de crédito (contacta a IRC).$faq$ where id = 67;

update public.campus_bot_faq set answer = $faq$At the main office, at least 10 days before the test date. You need your ETS TOEFL website account. If SMEAG registers for you, there is no refund.$faq$, answer_ko = $faq$메인 오피스에서 공인 시험일 10일 전까지 접수하세요. ETS TOEFL 웹사이트 계정이 필요합니다. SMEAG 대행으로 접수하면 환불되지 않습니다.$faq$, answer_ja = $faq$メインオフィスで、試験日の10日前までに申し込んでください。ETS TOEFLウェブサイトのアカウントが必要です。SMEAGが代わりに登録した場合、返金はありません。$faq$, answer_zh = $faq$請在考試日10天前到主辦公室報名。需要ETS TOEFL網站帳號。由SMEAG代為報名的話，不予退費。$faq$, answer_cn = $faq$请在考试日10天前到主办公室报名。需要ETS TOEFL网站账号。由SMEAG代为报名的话，不予退款。$faq$, answer_vi = $faq$Tại văn phòng chính, ít nhất 10 ngày trước ngày thi. Bạn cần có tài khoản trên trang web ETS TOEFL. Nếu SMEAG đăng ký giúp bạn thì không được hoàn tiền.$faq$, answer_ru = $faq$В главном офисе, не позднее чем за 10 дней до даты экзамена. Нужен ваш аккаунт на сайте ETS TOEFL. Если SMEAG регистрирует вас, возврата нет.$faq$, answer_es = $faq$En la oficina principal, al menos 10 días antes de la fecha del examen. Necesitas tu cuenta en la web de ETS TOEFL. Si SMEAG te inscribe, no hay reembolso.$faq$ where id = 68;

update public.campus_bot_faq set answer = $faq$Warning system

Academic warnings
- Regular classes (45 minutes each): 8 absences = 1 warning, 10 absences = 2 warnings, 12 absences = 3 warnings (1–7 absences: no notice).
- Sparta classes (first 4 weeks): attendance under 90% = 1 warning (ESL 2 absences, other courses 4 absences). Attending for someone else = 1 warning for both students.
- Missing the weekly mock test = 1 warning each time. Random answers on a mock test count as giving up the test = 1 warning.
- Academic warnings count up to 3.

Life warnings
- 1 warning: visiting another student's room (same sex), going out or staying out without permission or without the safety education, false information on a stay-out / travel plan, coming back after curfew, not following a guard's instructions, meeting a teacher or Filipino staff outside without approval, using or taking kitchen utensils without permission, using electric burners or heaters, bringing cooking appliances into the dorm or a classroom.
- 2 warnings: smoking outside smoking areas (incl. e-cigarettes and shisha), loud noise, abusive or violent behavior toward students or teachers, damage to school property (plus a fine), going out during a suspension, alcohol bottles or cigarette butts / ash found in a room (everyone in the room), not reporting an e-money card error, filling in someone else's stay-out form or writing false facts.
- 3 warnings: inappropriate or intimate behavior between couples, bringing alcohol in, sneaking out against the rules, trying to bribe a guard.
- Expulsion with no refund (within 48 hours): 5 warnings, drinking / gambling / theft on campus, crossing the red line or entering a room of the opposite sex or the family floor (both students), illegal use of an e-money card, violence, threats or shouting at managers and staff, serious damage or defamation, improper conduct or private meetings with staff, sexual harassment, telling others your tuition fee.

What happens
1st and 2nd warning: written warning + no class change for 2 weeks. 3rd: + free tuition / official test support stops. 4th: + parents / agency are told. 5th: expulsion.

Reset: a warning is reset 12 weeks after it was issued. If you change or extend into a 12-week score course (guarantee or free official test), your warnings are reset in its first week.$faq$, answer_ko = $faq$경고 제도

학사 경고
- 정규수업(각 45분): 결석 8회 = 경고 1회, 10회 = 경고 2회, 12회 = 경고 3회 (1~7회: 통보 없음).
- 스파르타 수업(첫 4주): 출석률 90% 미만 = 경고 1회(ESL 결석 2회, 그 외 코스 결석 4회). 다른 학생 대신 출석하면 양쪽 모두 경고 1회.
- 주간 모의시험 미응시 = 회당 경고 1회. 모의시험 무작위 답안은 시험 포기로 보고 경고 1회.
- 학사 경고는 최대 3회까지 부여됩니다.

생활 경고
- 경고 1회: 동성이라도 다른 학생 방 방문, 무단 외출·외박 또는 안전교육 없이 외박, 외출·외박·여행 일정 허위 기재, 통금 미준수, 가드 지시 불이행, 승인 없이 강사·필리핀 직원과 외부에서 만남, 주방용품 무단 사용·반출, 전기 가열기구 사용, 조리기구 기숙사·강의실 반입.
- 경고 2회: 지정 장소 외 흡연(전자담배·물담배 포함), 과도한 소음, 학생·강사에게 폭언·폭력, 학교 재산 파손(벌금 부과), 외출금지 기간 중 외출, 방에서 술병·담배꽁초·담뱃재 발견(해당 호실 전원), 이머니 카드 오류 미보고, 외출·외박 신청서 대리 작성·허위 기재.
- 경고 3회: 커플 간 부적절하거나 지나치게 친밀한 행동, 주류 반입, 부정한 방법으로 외출·외박 시도, 가드 매수 시도.
- 퇴교(환불 불가, 48시간 이내): 경고 5회, 캠퍼스 내 음주·도박·절도, 이성·가족 기숙사 경계선 침범 또는 객실 출입(양쪽 모두), 이머니 카드 불법 사용, 매니저·직원에 대한 폭력·위협·고성, 심각한 손괴·명예훼손, 직원과의 부적절한 행위·사적 만남, 성희롱, 본인 수업료 정보 공개.

조치
1·2차: 서면 경고 + 2주간 수업 변경 금지. 3차: + 무료 수업료·공인시험 응시료 지원 중단. 4차: + 부모님·유학원 통보. 5차: 퇴교.

리셋: 경고는 발행일로부터 12주 후 리셋됩니다. 12주 이상 시험 점수반(보장반·시험비 지원반)으로 변경·연장하면 시작 주에 경고가 리셋됩니다.$faq$, answer_ja = $faq$警告制度

学業警告
- 通常授業（各45分）：欠席8回 = 警告1回、10回 = 警告2回、12回 = 警告3回（1〜7回：通知なし）。
- スパルタクラス（最初の4週間）：出席率90%未満 = 警告1回（ESLは欠席2回、その他のコースは欠席4回）。他の学生の代わりに出席すると両方に警告1回。
- 毎週の模擬試験を受けない = 1回ごとに警告1回。模擬試験でのでたらめな解答は試験放棄とみなし警告1回。
- 学業警告は最大3回までです。

生活警告
- 警告1回：他の学生の部屋への訪問（同性でも）、無断外出・外泊または安全教育なしの外泊、外泊・旅行計画の虚偽記載、門限後の帰寮、ガードの指示に従わない、許可なく講師やフィリピン人スタッフと外で会う、キッチン用品の無断使用・持ち出し、電気コンロやヒーターの使用、調理器具の寮・教室への持ち込み。
- 警告2回：喫煙所以外での喫煙（電子タバコ・シーシャ含む）、大きな騒音、学生や講師への暴言・暴力、学校の備品の破損（罰金あり）、外出禁止期間中の外出、部屋で酒瓶・吸い殻・灰が見つかる（部屋の全員）、Eマネーカードのエラーを報告しない、他人の外泊申請書の代筆や虚偽記載。
- 警告3回：カップル間の不適切・過度に親密な行為、酒類の持ち込み、規則に反して抜け出す、ガードへの買収行為。
- 返金なしの退学（48時間以内）：警告5回、キャンパス内での飲酒・賭博・窃盗、レッドラインを越える・異性の部屋や家族フロアに入る（双方）、Eマネーカードの不正使用、マネージャーやスタッフへの暴力・脅迫・怒鳴る行為、深刻な破損や名誉毀損、スタッフとの不適切な行為や私的な面会、セクハラ、自分の授業料を他人に教える。

措置
1回目・2回目：書面警告 + 2週間クラス変更不可。3回目：+ 授業料無料・公式試験のサポート停止。4回目：+ 保護者・エージェントに通知。5回目：退学。

リセット：警告は発行から12週間後にリセットされます。12週間のスコアコース（保証コースまたは公式試験無料コース）に変更・延長すると、その最初の週に警告がリセットされます。$faq$, answer_zh = $faq$警告制度

學業警告
- 一般課程（每堂45分鐘）：缺席8次 = 警告1次，10次 = 警告2次，12次 = 警告3次（1〜7次：不通知）。
- 斯巴達課（前4週）：出席率低於90% = 警告1次（ESL缺席2次，其他課程缺席4次）。代替別人出席 = 雙方各警告1次。
- 沒參加每週模擬考 = 每次警告1次。模擬考亂答視為放棄考試 = 警告1次。
- 學業警告最多累計3次。

生活警告
- 警告1次：去其他學生房間（即使同性）、未經許可外出或外宿、未上安全教育就外宿、外宿・旅行計畫填寫不實、門禁後才回來、不聽從警衛指示、未經核准在校外與老師或菲律賓員工見面、擅自使用或拿走廚房用品、使用電爐或暖氣、把烹飪器具帶進宿舍或教室。
- 警告2次：在吸菸區以外吸菸（含電子菸和水煙）、大聲喧嘩、對學生或老師辱罵或施暴、損壞學校財物（另加罰款）、禁足期間外出、房間內發現酒瓶或菸蒂・菸灰（該房間全員）、電子錢包卡出錯未回報、代填他人外宿申請表或填寫不實。
- 警告3次：情侶間不當或過度親密的行為、帶酒進來、違規偷溜出去、試圖賄賂警衛。
- 退學且不退費（48小時內）：警告5次、校內飲酒・賭博・偷竊、越過紅線或進入異性房間或家庭樓層（雙方）、非法使用電子錢包卡、對經理和員工施暴・威脅・大吼、嚴重損壞或毀謗、與員工有不當行為或私下見面、性騷擾、把自己的學費告訴別人。

處分
第1、2次：書面警告 + 2週內不能換課。第3次：+ 停止免費學費・官方考試補助。第4次：+ 通知家長・代辦。第5次：退學。

重置：警告在發出12週後重置。如果變更或延長到12週的分數課程（保證班或官方考試免費班），警告會在該課程第一週重置。$faq$, answer_cn = $faq$警告制度

学业警告
- 常规课程（每节45分钟）：缺勤8次 = 警告1次，10次 = 警告2次，12次 = 警告3次（1〜7次：不通知）。
- 斯巴达课（前4周）：出勤率低于90% = 警告1次（ESL缺勤2次，其他课程缺勤4次）。替别人出勤 = 双方各警告1次。
- 没参加每周模拟考 = 每次警告1次。模拟考乱答视为放弃考试 = 警告1次。
- 学业警告最多累计3次。

生活警告
- 警告1次：去其他学生房间（即使同性）、未经许可外出或外宿、未上安全教育就外宿、外宿・旅行计划填写不实、门禁后才回来、不听从保安指示、未经批准在校外与老师或菲律宾员工见面、擅自使用或拿走厨房用品、使用电炉或取暖器、把烹饪器具带进宿舍或教室。
- 警告2次：在吸烟区以外吸烟（含电子烟和水烟）、大声喧哗、对学生或老师辱骂或施暴、损坏学校财物（另加罚款）、禁足期间外出、房间内发现酒瓶或烟头・烟灰（该房间全员）、电子钱包卡出错未报告、代填他人外宿申请表或填写不实。
- 警告3次：情侣间不当或过度亲密的行为、带酒进来、违规偷溜出去、试图贿赂保安。
- 开除且不退款（48小时内）：警告5次、校内饮酒・赌博・偷窃、越过红线或进入异性房间或家庭楼层（双方）、非法使用电子钱包卡、对经理和员工施暴・威胁・大吼、严重损坏或诽谤、与员工有不当行为或私下见面、性骚扰、把自己的学费告诉别人。

处分
第1、2次：书面警告 + 2周内不能换课。第3次：+ 停止免费学费・官方考试补助。第4次：+ 通知家长・中介。第5次：开除。

重置：警告在发出12周后重置。如果变更或延长到12周的分数课程（保证班或官方考试免费班），警告会在该课程第一周重置。$faq$, answer_vi = $faq$Hệ thống cảnh cáo

Cảnh cáo học tập
- Lớp chính khóa (mỗi lớp 45 phút): vắng 8 lần = 1 cảnh cáo, vắng 10 lần = 2 cảnh cáo, vắng 12 lần = 3 cảnh cáo (vắng 1–7 lần: không thông báo).
- Lớp Sparta (4 tuần đầu): chuyên cần dưới 90% = 1 cảnh cáo (ESL vắng 2 lần, các khóa khác vắng 4 lần). Điểm danh hộ = cả hai học viên đều bị 1 cảnh cáo.
- Bỏ bài thi thử hằng tuần = 1 cảnh cáo mỗi lần. Chọn đáp án bừa trong bài thi thử bị xem là bỏ thi = 1 cảnh cáo.
- Cảnh cáo học tập tính tối đa 3 lần.

Cảnh cáo đời sống
- 1 cảnh cáo: vào phòng học viên khác (cùng giới), ra ngoài hoặc ngủ ngoài khi chưa xin phép hoặc chưa học giáo dục an toàn, khai sai thông tin trong kế hoạch ngủ ngoài / du lịch, về trễ sau giờ giới nghiêm, không làm theo hướng dẫn của bảo vệ, gặp giáo viên hoặc nhân viên người Philippines bên ngoài khi chưa được phép, dùng hoặc lấy dụng cụ nhà bếp khi chưa được phép, dùng bếp điện hoặc máy sưởi, mang thiết bị nấu ăn vào ký túc xá hoặc phòng học.
- 2 cảnh cáo: hút thuốc ngoài khu vực cho phép (kể cả thuốc lá điện tử và shisha), gây ồn lớn, có lời nói hoặc hành vi bạo lực với học viên hoặc giáo viên, làm hỏng tài sản của trường (kèm tiền phạt), ra ngoài trong thời gian bị đình chỉ, phát hiện chai rượu hoặc đầu lọc / tàn thuốc trong phòng (tất cả người trong phòng), không báo lỗi thẻ ví điện tử, điền đơn ngủ ngoài cho người khác hoặc khai sai sự thật.
- 3 cảnh cáo: hành vi không phù hợp hoặc thân mật giữa các cặp đôi, mang rượu vào trường, lén ra ngoài trái quy định, tìm cách hối lộ bảo vệ.
- Đuổi học không hoàn tiền (trong vòng 48 giờ): 5 cảnh cáo, uống rượu / cờ bạc / trộm cắp trong campus, vượt vạch đỏ hoặc vào phòng người khác giới hay tầng gia đình (cả hai học viên), sử dụng thẻ ví điện tử trái phép, bạo lực, đe dọa hoặc quát tháo quản lý và nhân viên, gây thiệt hại nghiêm trọng hoặc phỉ báng, hành vi không đúng mực hoặc gặp riêng nhân viên, quấy rối tình dục, tiết lộ học phí của mình cho người khác.

Hậu quả
Cảnh cáo lần 1 và 2: cảnh cáo bằng văn bản + không được đổi lớp trong 2 tuần. Lần 3: + dừng hỗ trợ học phí miễn phí / thi chính thức. Lần 4: + thông báo cho phụ huynh / công ty du học. Lần 5: đuổi học.

Xóa cảnh cáo: cảnh cáo được xóa sau 12 tuần kể từ ngày nhận. Nếu bạn đổi sang hoặc gia hạn khóa điểm số 12 tuần (cam kết điểm hoặc thi chính thức miễn phí), cảnh cáo sẽ được xóa trong tuần đầu của khóa đó.$faq$, answer_ru = $faq$Система предупреждений

Учебные предупреждения
- Обычные занятия (по 45 минут): 8 пропусков = 1 предупреждение, 10 пропусков = 2 предупреждения, 12 пропусков = 3 предупреждения (1–7 пропусков: без уведомления).
- Занятия Sparta (первые 4 недели): посещаемость ниже 90% = 1 предупреждение (ESL — 2 пропуска, другие курсы — 4 пропуска). Отметка за другого студента = по 1 предупреждению обоим.
- Пропуск еженедельного пробного теста = 1 предупреждение каждый раз. Случайные ответы на пробном тесте считаются отказом от теста = 1 предупреждение.
- Учебные предупреждения считаются максимум до 3.

Предупреждения за быт и поведение
- 1 предупреждение: посещение комнаты другого студента (того же пола), выход или ночёвка вне кампуса без разрешения или без инструктажа по безопасности, ложные данные в плане ночёвки / поездки, возвращение после комендантского часа, невыполнение указаний охранника, встреча с преподавателем или филиппинским сотрудником вне школы без разрешения, использование или вынос кухонной посуды без разрешения, использование электроплиток или обогревателей, принос кухонных приборов в общежитие или класс.
- 2 предупреждения: курение вне мест для курения (включая электронные сигареты и кальян), сильный шум, грубость или насилие по отношению к студентам или преподавателям, порча школьного имущества (плюс штраф), выход во время отстранения, бутылки из-под алкоголя или окурки / пепел в комнате (все жильцы комнаты), несообщение об ошибке карты e-money, заполнение формы ночёвки за другого или ложные сведения.
- 3 предупреждения: неподобающее или интимное поведение пар, принос алкоголя, тайный выход в нарушение правил, попытка подкупить охранника.
- Отчисление без возврата денег (в течение 48 часов): 5 предупреждений, алкоголь / азартные игры / кража в кампусе, пересечение красной линии или вход в комнату противоположного пола или на семейный этаж (оба студента), незаконное использование карты e-money, насилие, угрозы или крик на менеджеров и сотрудников, серьёзный ущерб или клевета, неподобающее поведение или личные встречи с сотрудниками, сексуальные домогательства, разглашение стоимости своего обучения.

Последствия
1-е и 2-е предупреждение: письменное предупреждение + запрет смены класса на 2 недели. 3-е: + прекращается бесплатное обучение / поддержка официального экзамена. 4-е: + сообщают родителям / агентству. 5-е: отчисление.

Сброс: предупреждение снимается через 12 недель после выдачи. Если вы переходите или продлеваетесь на 12-недельный курс с баллом (гарантия или бесплатный официальный экзамен), предупреждения сбрасываются в его первую неделю.$faq$, answer_es = $faq$Sistema de advertencias

Advertencias académicas
- Clases regulares (45 minutos cada una): 8 faltas = 1 advertencia, 10 faltas = 2 advertencias, 12 faltas = 3 advertencias (1–7 faltas: sin aviso).
- Clases Sparta (primeras 4 semanas): asistencia menor al 90% = 1 advertencia (ESL 2 faltas, otros cursos 4 faltas). Firmar la asistencia por otro = 1 advertencia para ambos estudiantes.
- No hacer el examen de práctica semanal = 1 advertencia cada vez. Responder al azar en un examen de práctica cuenta como abandonarlo = 1 advertencia.
- Las advertencias académicas cuentan hasta 3.

Advertencias de convivencia
- 1 advertencia: visitar la habitación de otro estudiante (mismo sexo), salir o dormir fuera sin permiso o sin la charla de seguridad, datos falsos en un plan de dormir fuera / viaje, volver después del toque de queda, no seguir las instrucciones de un guardia, verse fuera con un profesor o personal filipino sin aprobación, usar o llevarse utensilios de cocina sin permiso, usar hornillos eléctricos o calefactores, traer aparatos de cocina al dormitorio o a un aula.
- 2 advertencias: fumar fuera de las zonas de fumadores (incl. cigarrillos electrónicos y shisha), ruido fuerte, conducta abusiva o violenta hacia estudiantes o profesores, daños a la propiedad de la escuela (más una multa), salir durante una suspensión, botellas de alcohol o colillas / ceniza en una habitación (todos los de la habitación), no reportar un error de la tarjeta e-money, llenar el formulario de dormir fuera de otra persona o escribir datos falsos.
- 3 advertencias: comportamiento inapropiado o íntimo entre parejas, entrar alcohol, escaparse contra las reglas, intentar sobornar a un guardia.
- Expulsión sin reembolso (en 48 horas): 5 advertencias, beber / apostar / robar en el campus, cruzar la línea roja o entrar en una habitación del sexo opuesto o al piso familiar (ambos estudiantes), uso ilegal de una tarjeta e-money, violencia, amenazas o gritos a managers y personal, daños graves o difamación, conducta impropia o reuniones privadas con el personal, acoso sexual, decir a otros cuánto pagas de matrícula.

Qué pasa
1.ª y 2.ª advertencia: advertencia por escrito + sin cambio de clase durante 2 semanas. 3.ª: + se suspende la matrícula gratis / apoyo para el examen oficial. 4.ª: + se informa a tus padres / agencia. 5.ª: expulsión.

Reinicio: una advertencia se borra 12 semanas después de recibirla. Si cambias o extiendes a un curso de puntaje de 12 semanas (garantía o examen oficial gratis), tus advertencias se borran en su primera semana.$faq$ where id = 70;

update public.campus_bot_faq set answer = $faq$Sparta classes are mandatory in your first 4 weeks. Attendance under 90% = 1 warning (ESL 2 absences, other courses 4 absences). Attending for someone else = 1 warning for both students.$faq$, answer_ko = $faq$스파르타 수업은 첫 4주 동안 의무입니다. 출석률 90% 미만이면 경고 1회입니다(ESL 결석 2회, 그 외 코스 결석 4회). 다른 학생 대신 출석하면 양쪽 모두 경고 1회입니다.$faq$, answer_ja = $faq$スパルタクラスは最初の4週間必須です。出席率90%未満 = 警告1回（ESLは欠席2回、その他のコースは欠席4回）。他の学生の代わりに出席すると両方に警告1回です。$faq$, answer_zh = $faq$斯巴達課在前4週是必修。出席率低於90% = 警告1次（ESL缺席2次，其他課程缺席4次）。代替別人出席 = 雙方各警告1次。$faq$, answer_cn = $faq$斯巴达课在前4周是必修。出勤率低于90% = 警告1次（ESL缺勤2次，其他课程缺勤4次）。替别人出勤 = 双方各警告1次。$faq$, answer_vi = $faq$Lớp Sparta là bắt buộc trong 4 tuần đầu. Chuyên cần dưới 90% = 1 cảnh cáo (ESL vắng 2 lần, các khóa khác vắng 4 lần). Điểm danh hộ = cả hai học viên đều bị 1 cảnh cáo.$faq$, answer_ru = $faq$Занятия Sparta обязательны в первые 4 недели. Посещаемость ниже 90% = 1 предупреждение (ESL — 2 пропуска, другие курсы — 4 пропуска). Отметка за другого студента = по 1 предупреждению обоим.$faq$, answer_es = $faq$Las clases Sparta son obligatorias en tus primeras 4 semanas. Asistencia menor al 90% = 1 advertencia (ESL 2 faltas, otros cursos 4 faltas). Firmar la asistencia por otro = 1 advertencia para ambos estudiantes.$faq$ where id = 72;

update public.campus_bot_faq set answer = $faq$Yes. A warning is reset 12 weeks after it was issued. One warning may be taken off every 12 weeks, from either the life (admin) or the academic record, not both. If you change or extend into a 12-week score course (guarantee or free official test), your warnings are reset in its first week.$faq$, answer_ko = $faq$네. 경고는 발행일로부터 12주 후 리셋됩니다. 12주마다 생활(어드민) 또는 학사 경고 중 한 곳에서 1회씩 차감됩니다(둘 다는 아님). 12주 이상 시험 점수반(보장반·시험비 지원반)으로 변경·연장하면 시작 주에 경고가 리셋됩니다.$faq$, answer_ja = $faq$はい。警告は発行から12週間後にリセットされます。12週間ごとに、生活（アドミン）か学業のどちらか一方から警告が1回消えます（両方ではありません）。12週間のスコアコース（保証コースまたは公式試験無料コース）に変更・延長すると、その最初の週に警告がリセットされます。$faq$, answer_zh = $faq$可以。警告在發出12週後重置。每12週可從生活（行政）或學業紀錄其中一邊扣除1次警告（不是兩邊都扣）。如果變更或延長到12週的分數課程（保證班或官方考試免費班），警告會在該課程第一週重置。$faq$, answer_cn = $faq$可以。警告在发出12周后重置。每12周可从生活（行政）或学业记录其中一边扣除1次警告（不是两边都扣）。如果变更或延长到12周的分数课程（保证班或官方考试免费班），警告会在该课程第一周重置。$faq$, answer_vi = $faq$Có. Cảnh cáo được xóa sau 12 tuần kể từ ngày nhận. Cứ mỗi 12 tuần có thể xóa một cảnh cáo, từ hồ sơ đời sống (hành chính) hoặc học tập, không phải cả hai. Nếu bạn đổi sang hoặc gia hạn khóa điểm số 12 tuần (cam kết điểm hoặc thi chính thức miễn phí), cảnh cáo sẽ được xóa trong tuần đầu của khóa đó.$faq$, answer_ru = $faq$Да. Предупреждение снимается через 12 недель после выдачи. Каждые 12 недель можно снять одно предупреждение — либо бытовое (административное), либо учебное, но не оба. Если вы переходите или продлеваетесь на 12-недельный курс с баллом (гарантия или бесплатный официальный экзамен), предупреждения сбрасываются в его первую неделю.$faq$, answer_es = $faq$Sí. Una advertencia se borra 12 semanas después de recibirla. Cada 12 semanas se puede quitar una advertencia, del registro de convivencia (administrativo) o del académico, no de ambos. Si cambias o extiendes a un curso de puntaje de 12 semanas (garantía o examen oficial gratis), tus advertencias se borran en su primera semana.$faq$ where id = 73;

update public.campus_bot_faq set answer = $faq$1st and 2nd: written warning + no teacher / class change for 2 weeks. 3rd: + free tuition and official test support stop. 4th: + your parents / agency are told. 5th: expulsion with no refund (within 48 hours). When the office gives you a warning, check it and sign it; if you disagree, talk to the manager in charge.$faq$, answer_ko = $faq$1·2회: 서면 경고 + 2주간 강사·수업 변경 금지. 3회: + 무료 수업료·공인시험 응시료 지원 중단. 4회: + 부모님·유학원 통보. 5회: 퇴교(환불 불가, 48시간 이내). 메인 오피스에서 경고장을 받으면 내용을 확인하고 서명해야 하며, 이의가 있으면 담당 매니저에게 문의하세요.$faq$, answer_ja = $faq$1回目・2回目：書面警告 + 2週間講師・クラス変更不可。3回目：+ 授業料無料・公式試験のサポート停止。4回目：+ 保護者・エージェントに通知。5回目：返金なしの退学（48時間以内）。オフィスで警告を受けたら内容を確認して署名してください。納得できない場合は担当マネージャーに相談してください。$faq$, answer_zh = $faq$第1、2次：書面警告 + 2週內不能換老師・換課。第3次：+ 停止免費學費和官方考試補助。第4次：+ 通知家長・代辦。第5次：退學且不退費（48小時內）。辦公室給你警告時，請確認內容並簽名；如有異議，請找負責的經理。$faq$, answer_cn = $faq$第1、2次：书面警告 + 2周内不能换老师・换课。第3次：+ 停止免费学费和官方考试补助。第4次：+ 通知家长・中介。第5次：开除且不退款（48小时内）。办公室给你警告时，请确认内容并签名；如有异议，请找负责的经理。$faq$, answer_vi = $faq$Lần 1 và 2: cảnh cáo bằng văn bản + không được đổi giáo viên / lớp trong 2 tuần. Lần 3: + dừng học phí miễn phí và hỗ trợ thi chính thức. Lần 4: + thông báo cho phụ huynh / công ty du học. Lần 5: đuổi học không hoàn tiền (trong vòng 48 giờ). Khi văn phòng đưa cảnh cáo, hãy kiểm tra và ký tên; nếu không đồng ý, hãy trao đổi với quản lý phụ trách.$faq$, answer_ru = $faq$1-е и 2-е: письменное предупреждение + запрет смены преподавателя / класса на 2 недели. 3-е: + прекращаются бесплатное обучение и поддержка официального экзамена. 4-е: + сообщают вашим родителям / агентству. 5-е: отчисление без возврата денег (в течение 48 часов). Когда офис выдаёт предупреждение, проверьте его и подпишите; если не согласны, поговорите с ответственным менеджером.$faq$, answer_es = $faq$1.ª y 2.ª: advertencia por escrito + sin cambio de profesor / clase durante 2 semanas. 3.ª: + se suspenden la matrícula gratis y el apoyo para el examen oficial. 4.ª: + se informa a tus padres / agencia. 5.ª: expulsión sin reembolso (en 48 horas). Cuando la oficina te dé una advertencia, revísala y fírmala; si no estás de acuerdo, habla con el manager a cargo.$faq$ where id = 74;

update public.campus_bot_faq set answer = $faq$Visiting another student's room (same sex), going out or staying out without permission or without the safety education, false information on a stay-out / travel plan, coming back after curfew, not following a guard's instructions, meeting a teacher or Filipino staff outside without approval, using or taking kitchen utensils without permission, using electric burners or heaters, bringing cooking appliances into the dorm or a classroom.$faq$, answer_ko = $faq$동성이라도 다른 학생 방 방문, 무단 외출·외박 또는 안전교육 없이 외박, 외출·외박·여행 일정 허위 기재, 통금 미준수, 가드 지시 불이행, 승인 없이 강사·필리핀 직원과 외부에서 만남, 주방용품 무단 사용·반출, 전기 가열기구 사용, 조리기구 기숙사·강의실 반입.$faq$, answer_ja = $faq$他の学生の部屋への訪問（同性でも）、無断外出・外泊または安全教育なしの外泊、外泊・旅行計画の虚偽記載、門限後の帰寮、ガードの指示に従わない、許可なく講師やフィリピン人スタッフと外で会う、キッチン用品の無断使用・持ち出し、電気コンロやヒーターの使用、調理器具の寮・教室への持ち込み。$faq$, answer_zh = $faq$去其他學生房間（即使同性）、未經許可外出或外宿、未上安全教育就外宿、外宿・旅行計畫填寫不實、門禁後才回來、不聽從警衛指示、未經核准在校外與老師或菲律賓員工見面、擅自使用或拿走廚房用品、使用電爐或暖氣、把烹飪器具帶進宿舍或教室。$faq$, answer_cn = $faq$去其他学生房间（即使同性）、未经许可外出或外宿、未上安全教育就外宿、外宿・旅行计划填写不实、门禁后才回来、不听从保安指示、未经批准在校外与老师或菲律宾员工见面、擅自使用或拿走厨房用品、使用电炉或取暖器、把烹饪器具带进宿舍或教室。$faq$, answer_vi = $faq$Vào phòng học viên khác (cùng giới), ra ngoài hoặc ngủ ngoài khi chưa xin phép hoặc chưa học giáo dục an toàn, khai sai thông tin trong kế hoạch ngủ ngoài / du lịch, về trễ sau giờ giới nghiêm, không làm theo hướng dẫn của bảo vệ, gặp giáo viên hoặc nhân viên người Philippines bên ngoài khi chưa được phép, dùng hoặc lấy dụng cụ nhà bếp khi chưa được phép, dùng bếp điện hoặc máy sưởi, mang thiết bị nấu ăn vào ký túc xá hoặc phòng học.$faq$, answer_ru = $faq$Посещение комнаты другого студента (того же пола), выход или ночёвка вне кампуса без разрешения или без инструктажа по безопасности, ложные данные в плане ночёвки / поездки, возвращение после комендантского часа, невыполнение указаний охранника, встреча с преподавателем или филиппинским сотрудником вне школы без разрешения, использование или вынос кухонной посуды без разрешения, использование электроплиток или обогревателей, принос кухонных приборов в общежитие или класс.$faq$, answer_es = $faq$Visitar la habitación de otro estudiante (mismo sexo), salir o dormir fuera sin permiso o sin la charla de seguridad, datos falsos en un plan de dormir fuera / viaje, volver después del toque de queda, no seguir las instrucciones de un guardia, verse fuera con un profesor o personal filipino sin aprobación, usar o llevarse utensilios de cocina sin permiso, usar hornillos eléctricos o calefactores, traer aparatos de cocina al dormitorio o a un aula.$faq$ where id = 78;

update public.campus_bot_faq set answer = $faq$Smoking outside the smoking areas (incl. e-cigarettes and shisha), loud noise, abusive or violent behavior toward students or teachers, damage to school property (plus a fine), going out during a suspension, alcohol bottles or cigarette butts / ash found in a room (everyone in the room), not reporting an e-money card error, filling in someone else's stay-out form or writing false facts.$faq$, answer_ko = $faq$지정 장소 외 흡연(전자담배·물담배 포함), 과도한 소음, 학생·강사에게 폭언·폭력, 학교 재산 파손(벌금 부과), 외출금지 기간 중 외출, 방에서 술병·담배꽁초·담뱃재 발견(해당 호실 전원), 이머니 카드 오류 미보고, 외출·외박 신청서 대리 작성·허위 기재.$faq$, answer_ja = $faq$喫煙所以外での喫煙（電子タバコ・シーシャ含む）、大きな騒音、学生や講師への暴言・暴力、学校の備品の破損（罰金あり）、外出禁止期間中の外出、部屋で酒瓶・吸い殻・灰が見つかる（部屋の全員）、Eマネーカードのエラーを報告しない、他人の外泊申請書の代筆や虚偽記載。$faq$, answer_zh = $faq$在吸菸區以外吸菸（含電子菸和水煙）、大聲喧嘩、對學生或老師辱罵或施暴、損壞學校財物（另加罰款）、禁足期間外出、房間內發現酒瓶或菸蒂・菸灰（該房間全員）、電子錢包卡出錯未回報、代填他人外宿申請表或填寫不實。$faq$, answer_cn = $faq$在吸烟区以外吸烟（含电子烟和水烟）、大声喧哗、对学生或老师辱骂或施暴、损坏学校财物（另加罚款）、禁足期间外出、房间内发现酒瓶或烟头・烟灰（该房间全员）、电子钱包卡出错未报告、代填他人外宿申请表或填写不实。$faq$, answer_vi = $faq$Hút thuốc ngoài khu vực cho phép (kể cả thuốc lá điện tử và shisha), gây ồn lớn, có lời nói hoặc hành vi bạo lực với học viên hoặc giáo viên, làm hỏng tài sản của trường (kèm tiền phạt), ra ngoài trong thời gian bị đình chỉ, phát hiện chai rượu hoặc đầu lọc / tàn thuốc trong phòng (tất cả người trong phòng), không báo lỗi thẻ ví điện tử, điền đơn ngủ ngoài cho người khác hoặc khai sai sự thật.$faq$, answer_ru = $faq$Курение вне мест для курения (включая электронные сигареты и кальян), сильный шум, грубость или насилие по отношению к студентам или преподавателям, порча школьного имущества (плюс штраф), выход во время отстранения, бутылки из-под алкоголя или окурки / пепел в комнате (все жильцы комнаты), несообщение об ошибке карты e-money, заполнение формы ночёвки за другого или ложные сведения.$faq$, answer_es = $faq$Fumar fuera de las zonas de fumadores (incl. cigarrillos electrónicos y shisha), ruido fuerte, conducta abusiva o violenta hacia estudiantes o profesores, daños a la propiedad de la escuela (más una multa), salir durante una suspensión, botellas de alcohol o colillas / ceniza en una habitación (todos los de la habitación), no reportar un error de la tarjeta e-money, llenar el formulario de dormir fuera de otra persona o escribir datos falsos.$faq$ where id = 79;

update public.campus_bot_faq set answer = $faq$Inappropriate or intimate behavior between couples, bringing alcohol in, sneaking out against the rules, trying to bribe a guard.$faq$, answer_ko = $faq$커플 간 부적절하거나 지나치게 친밀한 행동, 캠퍼스 내 주류 반입, 부정한 방법으로 외출·외박 시도, 가드 매수 시도.$faq$, answer_ja = $faq$カップル間の不適切・過度に親密な行為、酒類の持ち込み、規則に反して抜け出す、ガードへの買収行為。$faq$, answer_zh = $faq$情侶間不當或過度親密的行為、帶酒進來、違規偷溜出去、試圖賄賂警衛。$faq$, answer_cn = $faq$情侣间不当或过度亲密的行为、带酒进来、违规偷溜出去、试图贿赂保安。$faq$, answer_vi = $faq$Hành vi không phù hợp hoặc thân mật giữa các cặp đôi, mang rượu vào trường, lén ra ngoài trái quy định, tìm cách hối lộ bảo vệ.$faq$, answer_ru = $faq$Неподобающее или интимное поведение пар, принос алкоголя, тайный выход в нарушение правил, попытка подкупить охранника.$faq$, answer_es = $faq$Comportamiento inapropiado o íntimo entre parejas, entrar alcohol, escaparse contra las reglas, intentar sobornar a un guardia.$faq$ where id = 80;

update public.campus_bot_faq set answer = $faq$Expulsion with no refund (within 48 hours): 5 warnings; drinking (incl. the 1st-floor outdoor tables and stairs), gambling or theft on campus; crossing the red line or entering a room of the opposite sex or the family floor (both students); illegal use of an e-money card; violence, threats or shouting at managers and staff; serious damage to school property or defamation; improper conduct or private meetings with staff; sexual harassment or sexual jokes; telling others your tuition fee. Serious crimes (theft, robbery, violence, sexual violence) can mean immediate expulsion whatever your warning count. Expelled students can't re-enroll for 3 months.$faq$, answer_ko = $faq$퇴교(환불 불가, 48시간 이내): 경고 5회, 캠퍼스 내 음주(1층 야외 테이블·계단 포함)·도박·절도, 이성·가족 기숙사 경계선 침범 또는 객실 출입(양쪽 모두), 이머니 카드 불법 사용, 매니저·직원에 대한 폭력·도발·고성·위협, 심각한 시설 손괴·명예훼손, 직원에 대한 부적절한 행위·사적 만남, 성희롱·성적 농담, 본인 수업료 정보 공개. 절도·강도·폭력·성폭력 등 중대한 불법 행위는 경고 횟수와 관계없이 즉시 퇴교될 수 있습니다. 퇴교 후 3개월간 재입학할 수 없습니다.$faq$, answer_ja = $faq$返金なしの退学（48時間以内）：警告5回；キャンパス内での飲酒（1階の屋外テーブルや階段を含む）、賭博、窃盗；レッドラインを越える・異性の部屋や家族フロアに入る（双方）；Eマネーカードの不正使用；マネージャーやスタッフへの暴力・脅迫・怒鳴る行為；学校の備品の深刻な破損や名誉毀損；スタッフとの不適切な行為や私的な面会；セクハラや性的な冗談；自分の授業料を他人に教える。重大な犯罪（窃盗、強盗、暴力、性暴力）は警告の回数に関係なく即時退学になることがあります。退学した学生は3か月間再入学できません。$faq$, answer_zh = $faq$退學且不退費（48小時內）：警告5次；在校內飲酒（含1樓戶外桌和樓梯）、賭博或偷竊；越過紅線或進入異性房間或家庭樓層（雙方）；非法使用電子錢包卡；對經理和員工施暴、威脅或大吼；嚴重損壞學校財物或毀謗；與員工有不當行為或私下見面；性騷擾或開性玩笑；把自己的學費告訴別人。重大犯罪（偷竊、搶劫、暴力、性暴力）不論警告次數都可能立即退學。退學的學生3個月內不能重新入學。$faq$, answer_cn = $faq$开除且不退款（48小时内）：警告5次；在校内饮酒（含1楼户外桌和楼梯）、赌博或偷窃；越过红线或进入异性房间或家庭楼层（双方）；非法使用电子钱包卡；对经理和员工施暴、威胁或大吼；严重损坏学校财物或诽谤；与员工有不当行为或私下见面；性骚扰或开性玩笑；把自己的学费告诉别人。重大犯罪（偷窃、抢劫、暴力、性暴力）不论警告次数都可能立即开除。被开除的学生3个月内不能重新入学。$faq$, answer_vi = $faq$Đuổi học không hoàn tiền (trong vòng 48 giờ): 5 cảnh cáo; uống rượu (kể cả bàn ngoài trời và cầu thang tầng 1), cờ bạc hoặc trộm cắp trong campus; vượt vạch đỏ hoặc vào phòng người khác giới hay tầng gia đình (cả hai học viên); sử dụng thẻ ví điện tử trái phép; bạo lực, đe dọa hoặc quát tháo quản lý và nhân viên; gây thiệt hại nghiêm trọng cho tài sản trường hoặc phỉ báng; hành vi không đúng mực hoặc gặp riêng nhân viên; quấy rối tình dục hoặc đùa cợt tình dục; tiết lộ học phí của mình cho người khác. Tội phạm nghiêm trọng (trộm cắp, cướp, bạo lực, bạo lực tình dục) có thể bị đuổi học ngay bất kể số cảnh cáo. Học viên bị đuổi học không thể đăng ký lại trong 3 tháng.$faq$, answer_ru = $faq$Отчисление без возврата денег (в течение 48 часов): 5 предупреждений; алкоголь (включая уличные столики и лестницу на 1-м этаже), азартные игры или кража в кампусе; пересечение красной линии или вход в комнату противоположного пола или на семейный этаж (оба студента); незаконное использование карты e-money; насилие, угрозы или крик на менеджеров и сотрудников; серьёзная порча школьного имущества или клевета; неподобающее поведение или личные встречи с сотрудниками; сексуальные домогательства или сексуальные шутки; разглашение стоимости своего обучения. За тяжкие преступления (кража, грабёж, насилие, сексуальное насилие) возможно немедленное отчисление независимо от числа предупреждений. Отчисленные студенты не могут снова записаться в течение 3 месяцев.$faq$, answer_es = $faq$Expulsión sin reembolso (en 48 horas): 5 advertencias; beber (incl. las mesas exteriores y escaleras del 1.er piso), apostar o robar en el campus; cruzar la línea roja o entrar en una habitación del sexo opuesto o al piso familiar (ambos estudiantes); uso ilegal de una tarjeta e-money; violencia, amenazas o gritos a managers y personal; daños graves a la propiedad de la escuela o difamación; conducta impropia o reuniones privadas con el personal; acoso sexual o bromas sexuales; decir a otros cuánto pagas de matrícula. Los delitos graves (robo, asalto, violencia, violencia sexual) pueden causar expulsión inmediata sin importar tus advertencias. Los estudiantes expulsados no pueden volver a inscribirse durante 3 meses.$faq$ where id = 81;

update public.campus_bot_faq set answer = $faq$Electricity & water: ₱2,400 every 4 weeks, paid with your local fees. If you use more, the excess is charged (electricity ₱20 per kWh, water ₱10 per day). You get a receipt before you leave the dorm, and you can ask for a detailed electricity bill.$faq$, answer_ko = $faq$전기·수도: 4주마다 2,400페소를 현지 납부비와 함께 냅니다. 초과 사용분은 추가로 냅니다(전기 1kWh당 20페소, 수도 1일 10페소). 퇴실 전에 영수증을 드리며, 요청하면 상세 전기요금 내역을 볼 수 있습니다.$faq$, answer_ja = $faq$電気・水道：4週間ごとに₱2,400を現地費用と一緒に支払います。超過した分は追加で請求されます（電気 1kWhあたり₱20、水道 1日₱10）。退寮前に領収書をお渡しします。電気料金の明細もリクエストできます。$faq$, answer_zh = $faq$水電費：每4週₱2,400，和當地費用一起繳。超出部分另外收費（電費每kWh ₱20，水費每天₱10）。退宿前會給你收據，也可以要求電費明細。$faq$, answer_cn = $faq$水电费：每4周₱2,400，和当地费用一起交。超出部分另外收费（电费每kWh ₱20，水费每天₱10）。退宿前会给你收据，也可以要求电费明细。$faq$, answer_vi = $faq$Điện & nước: ₱2,400 mỗi 4 tuần, đóng cùng phí địa phương. Nếu dùng nhiều hơn, phần vượt sẽ bị tính thêm (điện ₱20 mỗi kWh, nước ₱10 mỗi ngày). Bạn sẽ nhận hóa đơn trước khi rời ký túc xá, và có thể yêu cầu hóa đơn điện chi tiết.$faq$, answer_ru = $faq$Электричество и вода: ₱2,400 за каждые 4 недели, оплачиваются вместе с местными сборами. При превышении доплачивается разница (электричество ₱20 за кВт·ч, вода ₱10 в день). Перед выездом из общежития вы получите квитанцию и можете запросить подробный счёт за электричество.$faq$, answer_es = $faq$Luz y agua: ₱2,400 cada 4 semanas, se pagan con las tarifas locales. Si usas más, se cobra el exceso (luz ₱20 por kWh, agua ₱10 por día). Recibes un recibo antes de dejar el dormitorio y puedes pedir la factura detallada de la luz.$faq$ where id = 85;

update public.campus_bot_faq set answer = $faq$Visa & immigration (fees follow the Bureau of Immigration and can change)
- Visa extension: SMEAG staff extend your visa for you to avoid penalties. At the first extension you pay for all extensions in advance, in pesos only (fees included). Visa fees are not refunded if you go home early. Travelling to another country? Ask the visa staff first (your visa must be extended first). If you already have a 59-day visa, ask for your total.
- Passport: immigration returns it 5 working days after all steps are done; getting it within 5 days costs ₱300 extra, paid in one lump sum for all extensions.
- ARP: if you stay more than 59 days you must register in the Alien Registration Program (fingerprints, SSRN). Without it your extension can be delayed.
- ACR I-card: issued at your 2nd visa extension, ₱4,500 (pesos only). Immigration checks it when you leave the country.
- ECC: needed if you stayed more than 6 months. Four 2×2 photos and ₱1,000; you must go to immigration yourself (fingerprints).
- Annual fee: foreigners who entered between January and October pay ₱310 between January and March of the next year.
- SSP: valid for your registered period only (max 6 months). A new school needs a new SSP.
You may also handle immigration yourself, but then you are responsible for it.$faq$, answer_ko = $faq$비자·이민국 (비용은 이민국 발표에 따라 바뀔 수 있음)
- 비자 연장: 벌금이 생기지 않도록 SMEAG 직원이 대신 연장합니다. 최초 연장 시 전체 연장 비용을 필리핀 페소로 일시불 선납합니다(수수료 포함). 일찍 귀국해도 비자 비용은 환불되지 않습니다. 다른 나라로 여행할 예정이면 비자 담당 직원에게 먼저 문의하세요(사전 연장 필요). 이미 59일 비자가 있다면 전체 비용을 개별 문의하세요.
- 여권: 이민국이 모든 절차 완료 후 영업일 5일 뒤 반환합니다. 5일 이내 수령은 300페소 추가이며, 전체 연장 횟수만큼 일시불로 냅니다.
- ARP: 59일을 넘게 체류하면 외국인 등록제도(지문 등록, SSRN 발급)를 완료해야 합니다. 안 하면 비자 연장이 늦어질 수 있습니다.
- ACR I-Card: 두 번째 비자 연장 때 발급, 4,500페소(페소만). 출국 시 이민국에서 확인합니다.
- ECC: 6개월 넘게 체류한 경우 필요. 2×2 사진 4매, 1,000페소, 지문 등록을 위해 본인이 직접 이민국 방문.
- 연간 등록비: 1~10월에 입국한 외국인은 다음 해 1~3월에 310페소를 냅니다.
- SSP: 등록한 연수 기간에만 유효(최대 6개월). 다른 학교로 옮기면 새로 발급받아야 합니다.
이민국 업무를 직접 할 수도 있지만, 그때는 모든 책임이 본인에게 있습니다.$faq$, answer_ja = $faq$ビザ・移民局（費用は移民局の発表に従い、変わることがあります）
- ビザ延長：罰金を避けるため、SMEAGスタッフが代わりにビザを延長します。最初の延長時に、すべての延長費用をペソのみで前払いします（手数料込み）。早く帰国してもビザ費用は返金されません。他の国へ旅行する予定ですか？先にビザ担当スタッフに相談してください（先にビザ延長が必要です）。すでに59日ビザを持っている場合は、合計金額を問い合わせてください。
- パスポート：移民局がすべての手続き完了後、5営業日で返却します。5日以内に受け取るには₱300の追加料金がかかり、すべての延長分を一括で支払います。
- ARP：59日を超えて滞在する場合は外国人登録プログラム（指紋登録、SSRN）に登録が必要です。登録しないと延長が遅れることがあります。
- ACR I-card：2回目のビザ延長時に発行、₱4,500（ペソのみ）。出国時に移民局で確認されます。
- ECC：6か月を超えて滞在した場合に必要です。2×2の写真4枚と₱1,000。本人が移民局に行く必要があります（指紋登録）。
- 年会費：1月〜10月に入国した外国人は、翌年1月〜3月に₱310を支払います。
- SSP：登録した期間のみ有効（最大6か月）。新しい学校では新しいSSPが必要です。
移民局の手続きを自分で行うこともできますが、その場合はすべて自己責任です。$faq$, answer_zh = $faq$簽證・移民局（費用依移民局公告，可能會變動）
- 簽證延期：為了避免罰款，由SMEAG員工代為辦理簽證延期。第一次延期時，要用披索一次預付所有延期費用（含手續費）。提早回國，簽證費用也不退。要去其他國家旅行嗎？請先問簽證負責人員（必須先延期簽證）。如果你已經有59天簽證，請詢問總金額。
- 護照：移民局在所有手續完成後5個工作天歸還；5天內領取要多付₱300，按所有延期次數一次付清。
- ARP：停留超過59天必須登記外國人登記計畫（按指紋、SSRN）。沒登記的話，延期可能會延誤。
- ACR I-card：第2次簽證延期時核發，₱4,500（只收披索）。出境時移民局會檢查。
- ECC：停留超過6個月需要辦理。2×2照片4張和₱1,000；本人必須親自去移民局（按指紋）。
- 年費：1月〜10月入境的外國人，要在隔年1月〜3月繳₱310。
- SSP：只在登記期間內有效（最長6個月）。換新學校需要新的SSP。
你也可以自己辦理移民局手續，但責任要自己承擔。$faq$, answer_cn = $faq$签证・移民局（费用依移民局公告，可能会变动）
- 签证延期：为了避免罚款，由SMEAG员工代为办理签证延期。第一次延期时，要用比索一次预付所有延期费用（含手续费）。提早回国，签证费用也不退。要去其他国家旅行吗？请先问签证负责人员（必须先延期签证）。如果你已经有59天签证，请询问总金额。
- 护照：移民局在所有手续完成后5个工作日归还；5天内领取要多付₱300，按所有延期次数一次付清。
- ARP：停留超过59天必须登记外国人登记计划（录指纹、SSRN）。没登记的话，延期可能会延误。
- ACR I-card：第2次签证延期时签发，₱4,500（只收比索）。出境时移民局会检查。
- ECC：停留超过6个月需要办理。2×2照片4张和₱1,000；本人必须亲自去移民局（录指纹）。
- 年费：1月〜10月入境的外国人，要在第二年1月〜3月交₱310。
- SSP：只在登记期间内有效（最长6个月）。换新学校需要新的SSP。
你也可以自己办理移民局手续，但责任要自己承担。$faq$, answer_vi = $faq$Visa & xuất nhập cảnh (phí theo Cục Di trú và có thể thay đổi)
- Gia hạn visa: nhân viên SMEAG gia hạn visa giúp bạn để tránh bị phạt. Ở lần gia hạn đầu tiên, bạn trả trước toàn bộ các lần gia hạn, chỉ bằng peso (đã gồm phí). Phí visa không được hoàn nếu bạn về nước sớm. Đi du lịch nước khác? Hãy hỏi nhân viên visa trước (visa phải được gia hạn trước). Nếu bạn đã có visa 59 ngày, hãy hỏi tổng số tiền.
- Hộ chiếu: Cục Di trú trả lại sau 5 ngày làm việc khi hoàn tất các bước; nhận trong vòng 5 ngày tốn thêm ₱300, trả một lần cho tất cả các lần gia hạn.
- ARP: nếu ở hơn 59 ngày, bạn phải đăng ký Alien Registration Program (lấy vân tay, SSRN). Nếu không, việc gia hạn có thể bị chậm.
- ACR I-card: cấp ở lần gia hạn visa thứ 2, ₱4,500 (chỉ peso). Cục Di trú kiểm tra thẻ khi bạn xuất cảnh.
- ECC: cần nếu bạn ở hơn 6 tháng. Bốn ảnh 2×2 và ₱1,000; bạn phải tự đến Cục Di trú (lấy vân tay).
- Phí hằng năm: người nước ngoài nhập cảnh từ tháng 1 đến tháng 10 phải trả ₱310 trong khoảng tháng 1 đến tháng 3 năm sau.
- SSP: chỉ có hiệu lực trong thời gian đã đăng ký (tối đa 6 tháng). Học trường mới cần SSP mới.
Bạn cũng có thể tự làm thủ tục di trú, nhưng khi đó bạn tự chịu trách nhiệm.$faq$, answer_ru = $faq$Виза и иммиграция (сборы устанавливает Бюро иммиграции, они могут меняться)
- Продление визы: сотрудники SMEAG продлевают визу за вас, чтобы избежать штрафов. При первом продлении вы заранее оплачиваете все продления, только в песо (сборы включены). Визовые сборы не возвращаются при досрочном отъезде. Едете в другую страну? Сначала спросите визового сотрудника (виза должна быть продлена заранее). Если у вас уже есть 59-дневная виза, уточните общую сумму.
- Паспорт: иммиграция возвращает его через 5 рабочих дней после всех процедур; получение быстрее 5 дней стоит ₱300 дополнительно, оплачивается одной суммой за все продления.
- ARP: если вы остаётесь больше 59 дней, нужно зарегистрироваться в Alien Registration Program (отпечатки пальцев, SSRN). Без этого продление может задержаться.
- ACR I-card: выдаётся при 2-м продлении визы, ₱4,500 (только песо). Иммиграция проверяет её при выезде из страны.
- ECC: нужен, если вы пробыли больше 6 месяцев. Четыре фото 2×2 и ₱1,000; в иммиграцию нужно прийти лично (отпечатки пальцев).
- Ежегодный сбор: иностранцы, въехавшие с января по октябрь, платят ₱310 с января по март следующего года.
- SSP: действует только на зарегистрированный период (макс. 6 месяцев). Для новой школы нужен новый SSP.
Можно оформлять иммиграцию самостоятельно, но тогда ответственность на вас.$faq$, answer_es = $faq$Visa e inmigración (las tarifas las fija el Bureau of Immigration y pueden cambiar)
- Extensión de visa: el personal de SMEAG extiende tu visa para evitar multas. En la primera extensión pagas por adelantado todas las extensiones, solo en pesos (tarifas incluidas). Las tarifas de visa no se reembolsan si te vas antes. ¿Vas a viajar a otro país? Pregunta antes al personal de visas (tu visa debe estar extendida primero). Si ya tienes visa de 59 días, pregunta tu total.
- Pasaporte: inmigración lo devuelve 5 días hábiles después de completar todos los pasos; tenerlo en menos de 5 días cuesta ₱300 extra, pagados de una vez por todas las extensiones.
- ARP: si te quedas más de 59 días debes registrarte en el Alien Registration Program (huellas, SSRN). Sin esto tu extensión puede retrasarse.
- ACR I-card: se emite en tu 2.ª extensión de visa, ₱4,500 (solo pesos). Inmigración la revisa cuando sales del país.
- ECC: necesario si estuviste más de 6 meses. Cuatro fotos 2×2 y ₱1,000; debes ir tú mismo a inmigración (huellas).
- Tarifa anual: los extranjeros que entraron entre enero y octubre pagan ₱310 entre enero y marzo del año siguiente.
- SSP: válido solo para tu periodo registrado (máx. 6 meses). Una escuela nueva necesita un SSP nuevo.
También puedes hacer los trámites de inmigración tú mismo, pero entonces eres responsable.$faq$ where id = 86;

update public.campus_bot_faq set answer = $faq$Tell the office and apply at least 2 weeks before your graduation, and pay at least 1 week before the extended classes start. If it isn't paid 1 week before, the extension is cancelled automatically.$faq$, answer_ko = $faq$수료 2주 전까지 오피스에 알리고 연장 신청을 하세요. 비용은 연장 수업 시작 1주 전까지 내야 하며, 그때까지 내지 않으면 연장 신청이 자동 취소됩니다.$faq$, answer_ja = $faq$卒業の2週間前までにオフィスに伝えて申請し、延長授業が始まる1週間前までに支払ってください。1週間前までに支払いがない場合、延長は自動的にキャンセルされます。$faq$, answer_zh = $faq$請在結業前2週通知辦公室並申請，並在延長課程開始前1週付款。如果1週前沒付款，延長會自動取消。$faq$, answer_cn = $faq$请在结业前2周通知办公室并申请，并在延长课程开始前1周付款。如果1周前没付款，延长会自动取消。$faq$, answer_vi = $faq$Báo cho văn phòng và đăng ký ít nhất 2 tuần trước ngày tốt nghiệp, và thanh toán ít nhất 1 tuần trước khi lớp gia hạn bắt đầu. Nếu chưa thanh toán trước 1 tuần, việc gia hạn sẽ tự động bị hủy.$faq$, answer_ru = $faq$Сообщите в офис и подайте заявку не позднее чем за 2 недели до выпуска, а оплатите не позднее чем за 1 неделю до начала продлённых занятий. Если оплата не поступила за 1 неделю, продление автоматически отменяется.$faq$, answer_es = $faq$Avisa a la oficina y solicítalo al menos 2 semanas antes de tu graduación, y paga al menos 1 semana antes de que empiecen las clases extendidas. Si no está pagado 1 semana antes, la extensión se cancela automáticamente.$faq$ where id = 88;

update public.campus_bot_faq set answer = $faq$Yes, if more than 4 weeks of your course remain. 2 weeks are taken off your remaining period. You must come back within 6 months; if you cancel instead, the refund rules apply.$faq$, answer_ko = $faq$잔여 연수 기간이 4주를 넘으면 가능합니다. 홀딩하면 잔여 기간에서 2주를 차감합니다. 6개월 안에 재입교해야 하며, 취소하면 환불 규정을 적용합니다.$faq$, answer_ja = $faq$コースが4週間以上残っていれば可能です。残りの期間から2週間が差し引かれます。6か月以内に戻ってくる必要があり、キャンセルする場合は返金規定が適用されます。$faq$, answer_zh = $faq$如果課程剩下超過4週就可以。剩餘期間會扣掉2週。必須在6個月內回來；如果改為取消，則適用退費規定。$faq$, answer_cn = $faq$如果课程剩下超过4周就可以。剩余期间会扣掉2周。必须在6个月内回来；如果改为取消，则适用退款规定。$faq$, answer_vi = $faq$Có, nếu khóa học còn hơn 4 tuần. 2 tuần sẽ bị trừ vào thời gian còn lại. Bạn phải quay lại trong vòng 6 tháng; nếu hủy thì áp dụng quy định hoàn tiền.$faq$, answer_ru = $faq$Да, если до конца курса осталось больше 4 недель. Из оставшегося срока вычитаются 2 недели. Вернуться нужно в течение 6 месяцев; если вместо этого вы отменяете обучение, действуют правила возврата.$faq$, answer_es = $faq$Sí, si quedan más de 4 semanas de tu curso. Se descuentan 2 semanas de tu periodo restante. Debes volver en 6 meses; si en cambio cancelas, se aplican las reglas de reembolso.$faq$ where id = 89;

update public.campus_bot_faq set answer = $faq$Refund rules
- After 50% of the course period has passed: no tuition refund (visa and I-card fees are refunded 100% if not yet filed with immigration).
- Refunds are in 4-week units: 60% of the refundable amount (e.g. 10 weeks left → 8 weeks refundable).
- Paid within 30 days through your agency or to your own bank account (registration fee and SSP are not refunded).
- If you must cancel because of your own serious illness or a death or critical illness in your family: 50% of the remaining weeks, whenever you tell us (doctor's certificate needed).
- Course / room type change: 60% of the difference per week (₱500 change fee).
- Expelled: no refund.$faq$, answer_ko = $faq$환불 규정
- 전체 연수 기간의 50%가 지나면 수업료 환불 불가 (비자·I-Card는 이민국 접수 전이면 100% 환불).
- 4주 단위로 환불 대상 금액의 60% 환불 (예: 잔여 10주 → 환불 대상 8주).
- 30일 이내에 유학원 또는 본인 계좌로 송금 (등록비·SSP 비용 제외).
- 본인의 중증 질환, 직계가족 사망·위독 등으로 취소하면 통보 시점과 관계없이 잔여 주수 비용의 50% 환불 (진단서 필요).
- 코스·객실 유형 변경: 차액의 60%를 1주 단위로 환불 (변경 수수료 500페소).
- 퇴교: 환불 불가.$faq$, answer_ja = $faq$返金規定
- コース期間の50%が過ぎた後：授業料の返金なし（ビザ・I-card費用は、移民局に未申請なら100%返金）。
- 返金は4週間単位：返金対象額の60%（例：残り10週間 → 返金対象8週間）。
- 30日以内にエージェント経由または本人の銀行口座に支払い（登録費とSSPは返金なし）。
- 本人の重い病気、家族の死亡や危篤でキャンセルする場合：連絡の時期に関係なく残りの週の50%（診断書が必要）。
- コース・部屋タイプの変更：差額の60%を週単位で（変更手数料₱500）。
- 退学：返金なし。$faq$, answer_zh = $faq$退費規定
- 課程期間過了50%之後：學費不退（簽證和I-card費用若尚未送交移民局，100%退還）。
- 以4週為單位退費：可退金額的60%（例：剩10週 → 可退8週）。
- 30天內透過代辦或匯到本人銀行帳戶（報名費和SSP不退）。
- 因本人重病、家人過世或病危而必須取消：不論何時通知，退剩餘週數的50%（需診斷書）。
- 變更課程・房型：差額的60%按週計算（變更手續費₱500）。
- 退學：不退費。$faq$, answer_cn = $faq$退款规定
- 课程期间过了50%之后：学费不退（签证和I-card费用若尚未提交移民局，100%退还）。
- 以4周为单位退款：可退金额的60%（例：剩10周 → 可退8周）。
- 30天内通过中介或汇到本人银行账户（报名费和SSP不退）。
- 因本人重病、家人去世或病危而必须取消：不论何时通知，退剩余周数的50%（需诊断书）。
- 变更课程・房型：差额的60%按周计算（变更手续费₱500）。
- 开除：不退款。$faq$, answer_vi = $faq$Quy định hoàn tiền
- Sau khi đã qua 50% thời gian khóa học: không hoàn học phí (phí visa và I-card được hoàn 100% nếu chưa nộp cho Cục Di trú).
- Hoàn tiền tính theo đơn vị 4 tuần: 60% số tiền được hoàn (ví dụ còn 10 tuần → hoàn 8 tuần).
- Chi trả trong vòng 30 ngày qua công ty du học hoặc vào tài khoản ngân hàng của bạn (phí đăng ký và SSP không được hoàn).
- Nếu phải hủy vì bản thân bị bệnh nặng hoặc gia đình có người mất hay bệnh nguy kịch: hoàn 50% số tuần còn lại, bất kể khi nào bạn báo (cần giấy chứng nhận của bác sĩ).
- Đổi khóa học / loại phòng: 60% phần chênh lệch mỗi tuần (phí đổi ₱500).
- Bị đuổi học: không hoàn tiền.$faq$, answer_ru = $faq$Правила возврата
- После прохождения 50% срока курса: обучение не возвращается (визовые сборы и I-card возвращаются на 100%, если ещё не поданы в иммиграцию).
- Возврат считается блоками по 4 недели: 60% от суммы к возврату (например, осталось 10 недель → к возврату 8 недель).
- Выплата в течение 30 дней через агентство или на ваш банковский счёт (регистрационный сбор и SSP не возвращаются).
- Если вы вынуждены отменить обучение из-за своей тяжёлой болезни или смерти / тяжёлой болезни члена семьи: 50% оставшихся недель, когда бы вы ни сообщили (нужна справка от врача).
- Смена курса / типа комнаты: 60% разницы за неделю (сбор за смену ₱500).
- Отчисление: без возврата.$faq$, answer_es = $faq$Reglas de reembolso
- Después del 50% del periodo del curso: no hay reembolso de matrícula (las tarifas de visa e I-card se reembolsan al 100% si aún no se presentaron a inmigración).
- Los reembolsos van en bloques de 4 semanas: 60% del monto reembolsable (p. ej. quedan 10 semanas → 8 semanas reembolsables).
- Se paga en 30 días a través de tu agencia o a tu propia cuenta bancaria (la inscripción y el SSP no se reembolsan).
- Si debes cancelar por una enfermedad grave tuya o por la muerte o enfermedad crítica de un familiar: 50% de las semanas restantes, cuando sea que nos avises (se necesita certificado médico).
- Cambio de curso / tipo de habitación: 60% de la diferencia por semana (₱500 por el cambio).
- Expulsado: sin reembolso.$faq$ where id = 90;

update public.campus_bot_faq set answer = $faq$First days at SMEAG
Arrival day: airport pick-up → campus → welcome kit (room key, schedule, temporary ID) → rest.
Day 1 (Monday): 7:45 breakfast; 8:30–12:00 level test (bring your passport, a pen, the Student Information sheet and a 5×5 cm photo); 12:00–12:15 meet your SA teacher at the theater; 12:15 lunch; 13:00–15:00 orientation; from 15:30 Ayala Mall tour (money exchange, photos, SIM card), then free time. Students under 17 come back with the manager; adults must be back by 11:00 PM.
Day 2 (Tuesday): 8:00 get your level test result and timetable from your SA teacher (theater); classes start 8:40; pay the local fees (visa, SSP etc.) in full at Main Office Table 2 between 8:40 AM and 5:00 PM.$faq$, answer_ko = $faq$입교 첫날 일정
도착일: 공항 픽업 → 교육센터 도착 → 웰컴키트(방 열쇠, 신입생 일정표, 임시 ID) 수령 → 휴식.
1일차(월): 07:45 아침, 08:30~12:00 레벨테스트(여권, 필기구, Student Information, 5×5cm 사진), 12:00~12:15 극장에서 SA 선생님과 만남, 12:15 점심, 13:00~15:00 오리엔테이션, 15:30~ 아얄라몰 투어(환전, 사진 촬영, 유심 구매) 후 자유시간. 만 17세 미만은 매니저와 함께 복귀, 성인은 23:00까지 개별 복귀.
2일차(화): 08:00 극장에서 SA 선생님에게 레벨테스트 결과·시간표 수령, 08:40 수업 시작, 08:40~17:00 메인 오피스 2번 테이블에서 현지납부비(VISA, SSP 등) 일시불 완납.$faq$, answer_ja = $faq$SMEAGでの最初の数日
到着日：空港ピックアップ → キャンパス → ウェルカムキット（部屋の鍵、スケジュール、仮ID）→ 休憩。
1日目（月曜日）：7:45 朝食；8:30〜12:00 レベルテスト（パスポート、ペン、Student Information用紙、5×5 cmの写真を持参）；12:00〜12:15 劇場でSA講師と顔合わせ；12:15 昼食；13:00〜15:00 オリエンテーション；15:30から アヤラモールツアー（両替、写真撮影、SIMカード）、その後自由時間。17歳未満の学生はマネージャーと一緒に戻ります。成人は午後11:00までに戻ってください。
2日目（火曜日）：8:00 劇場でSA講師からレベルテストの結果と時間割を受け取る；8:40 授業開始；午前8:40〜午後5:00にメインオフィス2番テーブルで現地費用（ビザ、SSPなど）を全額支払う。$faq$, answer_zh = $faq$在SMEAG的頭幾天
抵達日：機場接機 → 校園 → 迎新包（房間鑰匙、行程表、臨時ID）→ 休息。
第1天（週一）：7:45 早餐；8:30〜12:00 分級測驗（請帶護照、筆、Student Information表和5×5 cm照片）；12:00〜12:15 在劇場和SA老師見面；12:15 午餐；13:00〜15:00 新生說明會；15:30起 Ayala Mall導覽（換錢、拍照、SIM卡），之後自由活動。未滿17歲的學生和經理一起回來；成人必須在晚上11:00前回來。
第2天（週二）：8:00 在劇場向SA老師領取分級測驗結果和課表；8:40 開始上課；上午8:40〜下午5:00 在主辦公室2號桌一次繳清當地費用（簽證、SSP等）。$faq$, answer_cn = $faq$在SMEAG的头几天
抵达日：机场接机 → 校园 → 迎新包（房间钥匙、日程表、临时ID）→ 休息。
第1天（周一）：7:45 早餐；8:30〜12:00 分级测试（请带护照、笔、Student Information表和5×5 cm照片）；12:00〜12:15 在剧场和SA老师见面；12:15 午餐；13:00〜15:00 新生说明会；15:30起 Ayala Mall参观（换钱、拍照、SIM卡），之后自由活动。未满17岁的学生和经理一起回来；成人必须在晚上11:00前回来。
第2天（周二）：8:00 在剧场向SA老师领取分级测试结果和课表；8:40 开始上课；上午8:40〜下午5:00 在主办公室2号桌一次交清当地费用（签证、SSP等）。$faq$, answer_vi = $faq$Những ngày đầu tại SMEAG
Ngày đến: đón sân bay → campus → bộ đồ chào mừng (chìa khóa phòng, lịch học, thẻ tạm thời) → nghỉ ngơi.
Ngày 1 (thứ Hai): 7:45 ăn sáng; 8:30–12:00 kiểm tra trình độ (mang hộ chiếu, bút, phiếu Student Information và ảnh 5×5 cm); 12:00–12:15 gặp giáo viên SA tại hội trường (theater); 12:15 ăn trưa; 13:00–15:00 định hướng; từ 15:30 tham quan Ayala Mall (đổi tiền, chụp ảnh, mua SIM), sau đó tự do. Học viên dưới 17 tuổi về cùng quản lý; người lớn phải về trước 11:00 PM.
Ngày 2 (thứ Ba): 8:00 nhận kết quả kiểm tra trình độ và thời khóa biểu từ giáo viên SA (hội trường); lớp học bắt đầu 8:40; đóng đầy đủ phí địa phương (visa, SSP v.v.) tại Main Office Table 2 từ 8:40 AM đến 5:00 PM.$faq$, answer_ru = $faq$Первые дни в SMEAG
День приезда: встреча в аэропорту → кампус → приветственный набор (ключ от комнаты, расписание, временный ID) → отдых.
День 1 (понедельник): 7:45 завтрак; 8:30–12:00 тест на уровень (возьмите паспорт, ручку, анкету Student Information и фото 5×5 см); 12:00–12:15 встреча с SA-преподавателем в зале (theater); 12:15 обед; 13:00–15:00 ориентация; с 15:30 поездка в Ayala Mall (обмен денег, фото, SIM-карта), затем свободное время. Студенты младше 17 лет возвращаются с менеджером; взрослые должны вернуться до 11:00 PM.
День 2 (вторник): 8:00 результаты теста и расписание от SA-преподавателя (зал); занятия начинаются в 8:40; полностью оплатите местные сборы (виза, SSP и т. д.) у Main Office Table 2 с 8:40 AM до 5:00 PM.$faq$, answer_es = $faq$Primeros días en SMEAG
Día de llegada: recogida en el aeropuerto → campus → kit de bienvenida (llave de la habitación, horario, ID temporal) → descanso.
Día 1 (lunes): 7:45 desayuno; 8:30–12:00 examen de nivel (trae tu pasaporte, un bolígrafo, la hoja Student Information y una foto de 5×5 cm); 12:00–12:15 conoce a tu profesor SA en el teatro; 12:15 almuerzo; 13:00–15:00 orientación; desde 15:30 visita a Ayala Mall (cambio de dinero, fotos, tarjeta SIM), luego tiempo libre. Los menores de 17 regresan con el manager; los adultos deben volver antes de las 11:00 PM.
Día 2 (martes): 8:00 recibe tu resultado del examen de nivel y tu horario de tu profesor SA (teatro); las clases empiezan a las 8:40; paga todas las tarifas locales (visa, SSP, etc.) en Main Office Table 2 entre 8:40 AM y 5:00 PM.$faq$ where id = 91;

update public.campus_bot_faq set answer = $faq$Checkout procedure
- By Tuesday of your last week: the departure notice is posted.
- 3 days before you leave: room inspection with staff.
- Thursday 2:00 PM – Friday 5:00 PM: go to the main office, pay the electricity & water bill, return your e-money card, and get your passport and deposit back.
- When you leave, return your student ID, ID case and room key to security. Lost e-money card ₱200, lost room key ₱300.
- Go to the airport on your own, or book the E-MAX drop-off (₱800) under Departure.
- After checkout you can't enter the campus without a manager's permission.$faq$, answer_ko = $faq$퇴실 절차
- 마지막 주 화요일까지: 퇴실 안내서 게시.
- 퇴실 3일 전: 직원과 함께 기숙사 점검.
- 목요일 14:00 ~ 금요일 17:00: 메인 오피스에서 전기·수도요금 납부, 이머니 카드 반납 후 여권과 보증금 수령.
- 떠날 때 학생 ID, ID 케이스, 방 열쇠를 보안 직원에게 반납. 이머니 카드 분실 200페소, 방 열쇠 분실 300페소.
- 공항은 개별 이동하거나 [퇴실] > [E-MAX 서비스](800페소)로 신청하세요.
- 퇴실 후에는 매니저 허가 없이 캠퍼스에 들어올 수 없습니다.$faq$, answer_ja = $faq$退寮の手続き
- 最終週の火曜日まで：退寮のお知らせが掲示されます。
- 出発の3日前：スタッフと一緒に部屋の点検。
- 木曜日 午後2:00 〜 金曜日 午後5:00：メインオフィスで電気・水道代を支払い、Eマネーカードを返却し、パスポートとデポジットを受け取ります。
- 出発時に学生ID、IDケース、部屋の鍵を警備員に返却してください。Eマネーカード紛失 ₱200、部屋の鍵紛失 ₱300。
- 空港へは各自で行くか、[退寮]でE-MAX送迎（₱800）を予約してください。
- 退寮後はマネージャーの許可なくキャンパスに入れません。$faq$, answer_zh = $faq$退宿流程
- 最後一週的週二前：公告退宿通知。
- 離開前3天：和員工一起檢查房間。
- 週四 下午2:00 〜 週五 下午5:00：到主辦公室繳水電費、歸還電子錢包卡，並領回護照和押金。
- 離開時，把學生證、證件套和房間鑰匙還給保全。電子錢包卡遺失 ₱200，房間鑰匙遺失 ₱300。
- 自行前往機場，或在[退宿]預約E-MAX送機（₱800）。
- 退宿後，沒有經理許可不能進入校園。$faq$, answer_cn = $faq$退宿流程
- 最后一周的周二前：公布退宿通知。
- 离开前3天：和员工一起检查房间。
- 周四 下午2:00 〜 周五 下午5:00：到主办公室交水电费、归还电子钱包卡，并领回护照和押金。
- 离开时，把学生证、证件套和房间钥匙还给保安。电子钱包卡丢失 ₱200，房间钥匙丢失 ₱300。
- 自行前往机场，或在[退宿]预约E-MAX送机（₱800）。
- 退宿后，没有经理许可不能进入校园。$faq$, answer_vi = $faq$Thủ tục trả phòng
- Trước thứ Ba của tuần cuối: thông báo rời trường được đăng.
- 3 ngày trước khi đi: kiểm tra phòng cùng nhân viên.
- Thứ Năm 2:00 PM – thứ Sáu 5:00 PM: đến văn phòng chính, thanh toán tiền điện & nước, trả thẻ ví điện tử, nhận lại hộ chiếu và tiền đặt cọc.
- Khi rời đi, trả thẻ học viên, bao thẻ và chìa khóa phòng cho bảo vệ. Mất thẻ ví điện tử ₱200, mất chìa khóa phòng ₱300.
- Tự đi ra sân bay, hoặc đặt dịch vụ đưa ra sân bay E-MAX (₱800) trong mục [Rời trường].
- Sau khi trả phòng, bạn không thể vào campus nếu không có sự cho phép của quản lý.$faq$, answer_ru = $faq$Порядок выезда
- До вторника последней недели: публикуется уведомление об отъезде.
- За 3 дня до отъезда: проверка комнаты с сотрудником.
- Четверг 2:00 PM – пятница 5:00 PM: придите в главный офис, оплатите электричество и воду, верните карту e-money, получите паспорт и депозит.
- При отъезде верните охране студенческий ID, чехол для ID и ключ от комнаты. Потеря карты e-money ₱200, потеря ключа ₱300.
- Добирайтесь в аэропорт сами или закажите трансфер E-MAX (₱800) в разделе [Отъезд].
- После выезда вход в кампус только с разрешения менеджера.$faq$, answer_es = $faq$Proceso de salida
- Hasta el martes de tu última semana: se publica el aviso de salida.
- 3 días antes de irte: revisión de la habitación con el personal.
- Jueves 2:00 PM – viernes 5:00 PM: ve a la oficina principal, paga la luz y el agua, devuelve tu tarjeta e-money y recupera tu pasaporte y depósito.
- Al irte, devuelve tu ID de estudiante, la funda del ID y la llave de la habitación a seguridad. Tarjeta e-money perdida ₱200, llave perdida ₱300.
- Ve al aeropuerto por tu cuenta o reserva el traslado E-MAX (₱800) en [Salida].
- Después de la salida no puedes entrar al campus sin permiso de un manager.$faq$ where id = 92;

update public.campus_bot_faq set answer = $faq$Hospitals
- Cebu Doctors' University Hospital: Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO: North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center (UCMed): A1 Ouano Ave, Mandaue · (032) 517-0888 · Korean nurse in Medical Arts Building room 304 (closed Wednesdays) · KakaoTalk ucmedkorean · at the ER say you are Dr. Debbie Go's patient
- Starwhite Dental (Korean dentist): Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
If a manager goes with you, you pay the whole taxi fare.

Capital: 911 team 0969-447-4225 / 0995-621-0224 · guard house 0961-042-9875 · admin office (032) 232-7343
Encanto: 911 team 0977-441-7426$faq$, answer_ko = $faq$병원
- Cebu Doctors' University Hospital: Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO: North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center(UCMed): A1 Ouano Ave, Mandaue · (032) 517-0888 · Medical Arts Building 304호 한국인 간호사 상주(매주 수요일 휴진) · 카카오톡 ucmedkorean · 응급실에서 'Dr. Debbie Go 환자'라고 하면 담당 의사와 연결
- Starwhite Dental(한국인 치과의사): Cebu City · (032) 420-0870 / 0915-915-5597 · 카카오톡 74dental
매니저가 동행하면 택시비는 학생 본인이 전액 부담합니다.

캐피탈: 911 팀 0969-447-4225 / 0995-621-0224 · 가드하우스 0961-042-9875 · 행정실 (032) 232-7343
엔칸토: 911 팀 0977-441-7426$faq$, answer_ja = $faq$病院
- Cebu Doctors' University Hospital：Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO：North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center（UCMed）：A1 Ouano Ave, Mandaue · (032) 517-0888 · Medical Arts Building 304号室に韓国人看護師（水曜休診）· KakaoTalk ucmedkorean · 救急外来では「Dr. Debbie Goの患者」と伝えてください
- Starwhite Dental（韓国人歯科医）：Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
マネージャーが付き添う場合、タクシー代は全額自己負担です。

キャピタル：911チーム 0969-447-4225 / 0995-621-0224 · ガードハウス 0961-042-9875 · 事務室 (032) 232-7343
エンカント：911チーム 0977-441-7426$faq$, answer_zh = $faq$醫院
- Cebu Doctors' University Hospital：Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO：North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center（UCMed）：A1 Ouano Ave, Mandaue · (032) 517-0888 · Medical Arts Building 304室有韓籍護理師（週三休診）· KakaoTalk ucmedkorean · 在急診室請說你是Dr. Debbie Go的病人
- Starwhite Dental（韓籍牙醫）：Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
如果經理陪同，計程車費全部由你自己負擔。

Capital：911團隊 0969-447-4225 / 0995-621-0224 · 警衛室 0961-042-9875 · 行政辦公室 (032) 232-7343
Encanto：911團隊 0977-441-7426$faq$, answer_cn = $faq$医院
- Cebu Doctors' University Hospital：Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO：North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center（UCMed）：A1 Ouano Ave, Mandaue · (032) 517-0888 · Medical Arts Building 304室有韩籍护士（周三休诊）· KakaoTalk ucmedkorean · 在急诊室请说你是Dr. Debbie Go的病人
- Starwhite Dental（韩籍牙医）：Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
如果经理陪同，出租车费全部由你自己承担。

Capital：911团队 0969-447-4225 / 0995-621-0224 · 保安室 0961-042-9875 · 行政办公室 (032) 232-7343
Encanto：911团队 0977-441-7426$faq$, answer_vi = $faq$Bệnh viện
- Cebu Doctors' University Hospital: Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO: North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center (UCMed): A1 Ouano Ave, Mandaue · (032) 517-0888 · y tá người Hàn tại Medical Arts Building phòng 304 (nghỉ thứ Tư) · KakaoTalk ucmedkorean · tại phòng cấp cứu, hãy nói bạn là bệnh nhân của Dr. Debbie Go
- Starwhite Dental (nha sĩ người Hàn): Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
Nếu quản lý đi cùng, bạn trả toàn bộ tiền taxi.

Capital: đội 911 0969-447-4225 / 0995-621-0224 · phòng bảo vệ 0961-042-9875 · văn phòng hành chính (032) 232-7343
Encanto: đội 911 0977-441-7426$faq$, answer_ru = $faq$Больницы
- Cebu Doctors' University Hospital: Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO: North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center (UCMed): A1 Ouano Ave, Mandaue · (032) 517-0888 · корейская медсестра в Medical Arts Building, кабинет 304 (по средам выходной) · KakaoTalk ucmedkorean · в приёмном покое скажите, что вы пациент Dr. Debbie Go
- Starwhite Dental (корейский стоматолог): Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
Если с вами едет менеджер, вы оплачиваете всё такси.

Capital: команда 911 0969-447-4225 / 0995-621-0224 · пост охраны 0961-042-9875 · административный офис (032) 232-7343
Encanto: команда 911 0977-441-7426$faq$, answer_es = $faq$Hospitales
- Cebu Doctors' University Hospital: Osmeña Blvd, Cebu City · (032) 253-7511
- The Hospital at MAAYO: North Park, UN Avenue cor. Plaridel St, Mandaue · (032) 888-2662
- University of Cebu Medical Center (UCMed): A1 Ouano Ave, Mandaue · (032) 517-0888 · enfermera coreana en Medical Arts Building sala 304 (cerrado los miércoles) · KakaoTalk ucmedkorean · en urgencias di que eres paciente de Dr. Debbie Go
- Starwhite Dental (dentista coreano): Cebu City · (032) 420-0870 / 0915-915-5597 · KakaoTalk 74dental
Si un manager te acompaña, pagas todo el taxi.

Capital: equipo 911 0969-447-4225 / 0995-621-0224 · caseta de guardia 0961-042-9875 · oficina administrativa (032) 232-7343
Encanto: equipo 911 0977-441-7426$faq$ where id = 93;

update public.campus_bot_faq set answer = $faq$University of Cebu Medical Center (UCMed) has a Korean nurse in Medical Arts Building room 304 (closed Wednesdays): (032) 517-0888 / KakaoTalk ucmedkorean. At the ER, say you are Dr. Debbie Go's patient to be connected to the doctor.$faq$, answer_ko = $faq$University of Cebu Medical Center(UCMed) Medical Arts Building 304호에 한국인 간호사가 상주합니다(매주 수요일 휴진). (032) 517-0888 / 카카오톡 ucmedkorean. 응급실에서 'Dr. Debbie Go 환자'라고 하면 담당 의사와 연결됩니다.$faq$, answer_ja = $faq$University of Cebu Medical Center（UCMed）のMedical Arts Building 304号室に韓国人看護師がいます（水曜休診）：(032) 517-0888 / KakaoTalk ucmedkorean。救急外来では「Dr. Debbie Goの患者」と伝えると担当医につないでもらえます。$faq$, answer_zh = $faq$University of Cebu Medical Center（UCMed）的Medical Arts Building 304室有韓籍護理師（週三休診）：(032) 517-0888 / KakaoTalk ucmedkorean。在急診室說你是Dr. Debbie Go的病人，就會幫你聯絡醫生。$faq$, answer_cn = $faq$University of Cebu Medical Center（UCMed）的Medical Arts Building 304室有韩籍护士（周三休诊）：(032) 517-0888 / KakaoTalk ucmedkorean。在急诊室说你是Dr. Debbie Go的病人，就会帮你联系医生。$faq$, answer_vi = $faq$University of Cebu Medical Center (UCMed) có y tá người Hàn tại Medical Arts Building phòng 304 (nghỉ thứ Tư): (032) 517-0888 / KakaoTalk ucmedkorean. Tại phòng cấp cứu, hãy nói bạn là bệnh nhân của Dr. Debbie Go để được kết nối với bác sĩ.$faq$, answer_ru = $faq$В University of Cebu Medical Center (UCMed) есть корейская медсестра в Medical Arts Building, кабинет 304 (по средам выходной): (032) 517-0888 / KakaoTalk ucmedkorean. В приёмном покое скажите, что вы пациент Dr. Debbie Go, и вас направят к врачу.$faq$, answer_es = $faq$University of Cebu Medical Center (UCMed) tiene una enfermera coreana en Medical Arts Building sala 304 (cerrado los miércoles): (032) 517-0888 / KakaoTalk ucmedkorean. En urgencias, di que eres paciente de Dr. Debbie Go para que te conecten con la doctora.$faq$ where id = 94;

update public.campus_bot_faq set answer = $faq$SMEAG 911 team (managers on duty + security, 24/7). Capital: 0969-447-4225 / 0995-621-0224, guard house 0961-042-9875. Encanto: 0977-441-7426. For an accident or a medical problem outside, contact a SMEAG manager right away.$faq$, answer_ko = $faq$SMEAG 911 팀(당직 매니저 + 보안 직원, 24시간 연중무휴). 캐피탈: 0969-447-4225 / 0995-621-0224, 가드하우스 0961-042-9875. 엔칸토: 0977-441-7426. 외부에서 사고나 의료 문제가 생기면 바로 SMEAG 매니저에게 연락하세요.$faq$, answer_ja = $faq$SMEAG 911チーム（当直マネージャー + 警備、24時間年中無休）。キャピタル：0969-447-4225 / 0995-621-0224、ガードハウス 0961-042-9875。エンカント：0977-441-7426。外で事故や医療の問題があったら、すぐにSMEAGのマネージャーに連絡してください。$faq$, answer_zh = $faq$SMEAG 911團隊（值班經理 + 保全，24小時全年無休）。Capital：0969-447-4225 / 0995-621-0224，警衛室 0961-042-9875。Encanto：0977-441-7426。在校外發生意外或醫療問題，請馬上聯絡SMEAG經理。$faq$, answer_cn = $faq$SMEAG 911团队（值班经理 + 保安，24小时全年无休）。Capital：0969-447-4225 / 0995-621-0224，保安室 0961-042-9875。Encanto：0977-441-7426。在校外发生意外或医疗问题，请马上联系SMEAG经理。$faq$, answer_vi = $faq$Đội 911 SMEAG (quản lý trực + bảo vệ, 24/7). Capital: 0969-447-4225 / 0995-621-0224, phòng bảo vệ 0961-042-9875. Encanto: 0977-441-7426. Nếu gặp tai nạn hoặc vấn đề sức khỏe bên ngoài, hãy liên hệ ngay với quản lý SMEAG.$faq$, answer_ru = $faq$Команда 911 SMEAG (дежурные менеджеры + охрана, 24/7). Capital: 0969-447-4225 / 0995-621-0224, пост охраны 0961-042-9875. Encanto: 0977-441-7426. При несчастном случае или проблеме со здоровьем вне кампуса сразу свяжитесь с менеджером SMEAG.$faq$, answer_es = $faq$Equipo 911 de SMEAG (managers de turno + seguridad, 24/7). Capital: 0969-447-4225 / 0995-621-0224, caseta de guardia 0961-042-9875. Encanto: 0977-441-7426. Ante un accidente o un problema médico fuera, contacta de inmediato a un manager de SMEAG.$faq$ where id = 96;