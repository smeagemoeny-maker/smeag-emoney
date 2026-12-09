-- SMEAG bot FAQ: check-in / check-out policy (from the SMEAG Student Guide, https://smeag-guide.vercel.app).
-- Needs supabase_campus_bot_faq_i18n.sql first (answer_<lang> columns). Safe to run more than once.

insert into public.campus_bot_faq (question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select
  'What are the check-in and check-out rules?',
  $$Students check in and check out on weekends. Your arrival date is the Cebu airport arrival date on the e-ticket you sent for your pick-up letter.
- Arrive Saturday: check in from 2:00 PM Saturday; check out Friday after classes, by 11:00 PM.
- Arrive Sunday: check in on arrival; check out by 1:00 PM Saturday.
- Arrive early Monday: check in on arrival; check out by 1:00 PM Sunday.
Capital external hotel dormitory: check in from 2:00 PM Sunday, check out by 12:00 PM Saturday.
Encanto campus: check in from 2:00 PM Sunday, check out by 1:00 PM Saturday.
Extra night: around Monday of your last week, ask the manager at Office 2 (tell them you graduate that week). If a room is free it costs PHP 1,500 per person per night. Your room may change (random 2-4 person room).
Full guide: https://smeag-guide.vercel.app$$,
  'check in checkin check out checkout arrival arrive leave departure time weekend saturday sunday monday dormitory dorm hotel extra night stay extend 입실 퇴실 입퇴실 체크인 체크아웃 도착 시간 기숙사 추가숙박 연장 규정 入住 退房 退宿 入寮 退寮 チェックイン チェックアウト 延泊 延住 加住 заселение выселение заселения выселения время nhận phòng trả phòng',
  80,
  $$학생은 주말에 입·퇴실합니다. 도착일은 픽업레터 발급을 위해 보내주신 항공권에 적힌 세부공항 도착일 기준입니다.
- 토요일 도착: 토요일 오후 2시부터 입실 / 금요일 수업 종료 후 23시 전 퇴실
- 일요일 도착: 도착 시 입실 / 토요일 낮 1시 전 퇴실
- 월요일 새벽 도착: 도착 시 입실 / 일요일 낮 1시 전 퇴실
캐피탈 외부호텔 기숙사: 일요일 오후 2시 입실 / 토요일 낮 12시 전 퇴실
엔칸토 캠퍼스: 일요일 오후 2시 입실 / 토요일 낮 1시 전 퇴실
추가 숙박: 수업 마지막 주 월요일쯤 2번 오피스 매니저에게 그 주 졸업생임을 알리고 자리가 있는지 확인하세요. 자리가 있으면 1명당 1박 1,500페소입니다. 방이 변경될 수 있습니다(2~4인실 랜덤 배정).
자세한 안내: https://smeag-guide.vercel.app$$,
  $$学生は週末に入寮・退寮します。到着日は、ピックアップレター発行のためにお送りいただいた航空券に記載されたセブ空港到着日が基準です。
- 土曜日到着:土曜日 午後2時から入寮 / 金曜日 授業終了後23時までに退寮
- 日曜日到着:到着時に入寮 / 土曜日 午後1時までに退寮
- 月曜日早朝到着:到着時に入寮 / 日曜日 午後1時までに退寮
キャピタル外部ホテル寮:日曜日 午後2時 入寮 / 土曜日 正午12時までに退寮
エンカントキャンパス:日曜日 午後2時 入寮 / 土曜日 午後1時までに退寮
延泊:授業最終週の月曜日頃にオフィス2番のマネージャーに、その週の卒業生であることを伝えて空きを確認してください。空きがあれば1人1泊1,500ペソです。部屋が変更になる場合があります(2〜4人部屋にランダム割り当て)。
詳しい案内:https://smeag-guide.vercel.app$$,
  $$學生於週末入住、退房。抵達日期以您為申請接機信所提供之機票上記載的宿霧機場抵達日期為準。
- 週六抵達:週六下午2點起入住 / 週五下課後晚上11點前退房
- 週日抵達:抵達即可入住 / 週六下午1點前退房
- 週一凌晨抵達:抵達即可入住 / 週日下午1點前退房
Capital 外部飯店宿舍:週日下午2點入住 / 週六中午12點前退房
Encanto 校區:週日下午2點入住 / 週六下午1點前退房
加住:請於課程最後一週的週一左右至2號辦公室找經理，告知您是本週畢業生並確認是否有空房。如有空房，每人每晚1,500披索。房間可能會變更(隨機分配2–4人房)。
詳細說明:https://smeag-guide.vercel.app$$,
  $$学生在周末入住、退房。到达日期以您为办理接机信所提供的机票上注明的宿务机场到达日期为准。
- 周六到达:周六下午2点起入住 / 周五下课后晚上11点前退房
- 周日到达:到达即可入住 / 周六下午1点前退房
- 周一凌晨到达:到达即可入住 / 周日下午1点前退房
Capital 外部酒店宿舍:周日下午2点入住 / 周六中午12点前退房
Encanto 校区:周日下午2点入住 / 周六下午1点前退房
延住:请在课程最后一周的周一左右前往2号办公室找经理，告知您是本周毕业生并确认是否有空房。如有空房，每人每晚1,500比索。房间可能会变更(随机分配2–4人间)。
详细说明:https://smeag-guide.vercel.app$$,
  $$Học viên nhận và trả phòng vào cuối tuần. Ngày đến được tính theo ngày đến sân bay Cebu ghi trên vé máy bay bạn đã gửi để làm thư đón (pick-up letter).
- Đến thứ Bảy: nhận phòng từ 14:00 thứ Bảy / trả phòng thứ Sáu sau giờ học, trước 23:00
- Đến Chủ Nhật: nhận phòng khi đến / trả phòng trước 13:00 thứ Bảy
- Đến sáng sớm thứ Hai: nhận phòng khi đến / trả phòng trước 13:00 Chủ Nhật
Ký túc xá khách sạn bên ngoài Capital: nhận phòng từ 14:00 Chủ Nhật / trả phòng trước 12:00 thứ Bảy
Encanto Campus: nhận phòng từ 14:00 Chủ Nhật / trả phòng trước 13:00 thứ Bảy
Ở thêm: khoảng thứ Hai của tuần học cuối, hãy gặp quản lý tại văn phòng số 2, báo bạn tốt nghiệp tuần đó và hỏi còn chỗ không. Nếu còn chỗ, phí là 1.500 peso/người/đêm. Phòng có thể thay đổi (xếp ngẫu nhiên phòng 2–4 người).
Hướng dẫn đầy đủ: https://smeag-guide.vercel.app$$,
  $$Студенты заселяются и выселяются в выходные. Датой прибытия считается дата прилёта в аэропорт Себу, указанная в авиабилете, который вы отправили для письма о встрече (pick-up letter).
- Прилёт в субботу: заселение с 14:00 в субботу / выселение в пятницу после занятий, до 23:00
- Прилёт в воскресенье: заселение по прибытии / выселение до 13:00 в субботу
- Прилёт рано утром в понедельник: заселение по прибытии / выселение до 13:00 в воскресенье
Внешнее общежитие-отель Capital: заселение с 14:00 в воскресенье / выселение до 12:00 в субботу
Кампус Encanto: заселение с 14:00 в воскресенье / выселение до 13:00 в субботу
Дополнительная ночь: примерно в понедельник последней недели обратитесь к менеджеру в офисе №2, сообщите, что заканчиваете обучение на этой неделе, и уточните, есть ли место. При наличии мест — 1 500 песо с человека за ночь. Комната может измениться (случайное распределение в 2–4-местную комнату).
Полный гид: https://smeag-guide.vercel.app$$,
  $$Los estudiantes hacen el check-in y el check-out en fin de semana. Tu fecha de llegada es la de llegada al aeropuerto de Cebú que figura en el billete que enviaste para tu carta de recogida (pick-up letter).
- Llegada el sábado: check-in desde las 14:00 del sábado / check-out el viernes después de clases, antes de las 23:00
- Llegada el domingo: check-in al llegar / check-out antes de las 13:00 del sábado
- Llegada el lunes de madrugada: check-in al llegar / check-out antes de las 13:00 del domingo
Residencia en hotel externo de Capital: check-in desde las 14:00 del domingo / check-out antes de las 12:00 del sábado
Campus Encanto: check-in desde las 14:00 del domingo / check-out antes de las 13:00 del sábado
Noche extra: hacia el lunes de tu última semana, habla con el encargado de la Oficina 2, dile que te gradúas esa semana y pregunta si hay sitio. Si hay habitación, cuesta 1.500 pesos por persona y noche. Tu habitación puede cambiar (asignación aleatoria a una habitación de 2 a 4 personas).
Guía completa: https://smeag-guide.vercel.app$$
where not exists (select 1 from public.campus_bot_faq where question = 'What are the check-in and check-out rules?');

-- Keywords in every language (also updates the row if the insert above already ran before they were added).
update public.campus_bot_faq
set keywords = 'check in checkin check out checkout arrival arrive leave departure time weekend saturday sunday monday dormitory dorm hotel extra night stay extend 입실 퇴실 입퇴실 체크인 체크아웃 도착 시간 기숙사 추가숙박 연장 규정 入住 退房 退宿 入寮 退寮 チェックイン チェックアウト 延泊 延住 加住 заселение выселение заселения выселения время nhận phòng trả phòng'
where question = 'What are the check-in and check-out rules?';
