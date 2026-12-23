-- SMEAG bot FAQ (백문백답): remove 7 questions whose answer is already inside another question,
-- and add 6 new app questions (student ID, PIN, payment history, cancel, language, E-MAX) in 8 languages.
-- Safe to run more than once.
--
-- Removed (answer already covered by):
--   When and where do I pay the local fees?            -> How much are the local fees?
--   What is the deposit and when do I get it back?     -> How much are the local fees? + What do I need to do on checkout?
--   When do I get my level test result and timetable?  -> What is the schedule for my first days?
--   Is there a hospital with Korean-speaking staff?    -> Hospitals: hospital information and phone numbers
--   Where is a dentist?                                -> Hospitals: hospital information and phone numbers
--   Can I go to a room of the opposite sex?            -> Can I visit another student's room? / What gets me expelled?
--   Can I go on a trip for 2 nights or more?           -> How do I apply for a weekday stay-out?

delete from public.campus_bot_faq where question in (
  'When and where do I pay the local fees?',
  'What is the deposit and when do I get it back?',
  'When do I get my level test result and timetable?',
  'Is there a hospital with Korean-speaking staff?',
  'Where is a dentist?',
  'Can I go to a room of the opposite sex?',
  'Can I go on a trip for 2 nights or more?'
);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select null, 'app',
  $faq$I forgot my student ID.$faq$,
  $faq$학번을 모르겠어요.$faq$,
  $faq$学籍番号が分かりません。$faq$,
  $faq$我忘了學號。$faq$,
  $faq$我忘了学号。$faq$,
  $faq$Tôi quên mã học viên.$faq$,
  $faq$Я забыл свой студенческий номер.$faq$,
  $faq$Olvidé mi número de estudiante.$faq$,
  $faq$On the sign-in screen, tap "Forgot your student ID?". Enter your English name exactly as in your passport (e.g. KIM MINJI) and your course start date (the Monday you started classes at SMEAG). If it still can't be found, ask the office.$faq$,
  $faq$로그인 화면에서 '학번을 모르세요?'를 누르세요. 여권과 같은 영문 이름(예: KIM MINJI)과 과정 시작일(SMEAG에서 수업을 시작한 월요일)을 입력하면 학번을 찾을 수 있습니다. 그래도 안 나오면 오피스에 문의하세요.$faq$,
  $faq$ログイン画面で「学籍番号が分からない?」を押してください。パスポートと同じ英文名(例:KIM MINJI)とコース開始日(SMEAGで授業を始めた月曜日)を入力すると学籍番号が分かります。それでも見つからなければオフィスに聞いてください。$faq$,
  $faq$在登入畫面點「忘記學號?」。輸入與護照相同的英文姓名(例:KIM MINJI)和課程開始日(在SMEAG開始上課的星期一)即可查到學號。還是查不到請洽辦公室。$faq$,
  $faq$在登录界面点「忘记学号?」。输入与护照相同的英文姓名(例:KIM MINJI)和课程开始日(在SMEAG开始上课的星期一)即可查到学号。还是查不到请咨询办公室。$faq$,
  $faq$Ở màn hình đăng nhập, nhấn "Quên mã học viên?". Nhập tên tiếng Anh đúng như hộ chiếu (vd. KIM MINJI) và ngày bắt đầu khóa học (thứ Hai bạn bắt đầu học ở SMEAG). Nếu vẫn không tìm được, hãy hỏi văn phòng.$faq$,
  $faq$На экране входа нажмите «Забыли студенческий номер?». Введите имя латиницей точно как в паспорте (например, KIM MINJI) и дату начала курса (понедельник, когда вы начали занятия в SMEAG). Если номер не находится, обратитесь в офис.$faq$,
  $faq$En la pantalla de inicio de sesión, pulsa «¿Olvidaste tu número de estudiante?». Escribe tu nombre en inglés igual que en el pasaporte (p. ej. KIM MINJI) y la fecha de inicio del curso (el lunes en que empezaste las clases en SMEAG). Si aun así no aparece, pregunta en la oficina.$faq$,
  $faq$forgot student id number find 학번 찾기 모름 분실 学籍番号 忘れ 學號 学号 忘記 忘记 quên mã học viên забыл номер olvidé número estudiante$faq$,
  true, 1710
where not exists (select 1 from public.campus_bot_faq where question = 'I forgot my student ID.');

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select null, 'app',
  $faq$I forgot my PIN. How do I change it?$faq$,
  $faq$PIN을 잊어버렸어요. 어떻게 바꿔요?$faq$,
  $faq$PINを忘れました。どう変更しますか?$faq$,
  $faq$我忘了PIN，怎麼更改?$faq$,
  $faq$我忘了PIN，怎么修改?$faq$,
  $faq$Tôi quên PIN. Đổi PIN thế nào?$faq$,
  $faq$Я забыл PIN. Как его сменить?$faq$,
  $faq$Olvidé mi PIN. ¿Cómo lo cambio?$faq$,
  $faq$To change your PIN: Settings > Change PIN (enter your current PIN, then the new one). If you forgot it: ask the office to reset your PIN, then tap "First time here", enter your student ID and the code 000000, and set a new PIN.$faq$,
  $faq$PIN 변경: 설정 > PIN 변경에서 현재 PIN과 새 PIN을 입력하세요. PIN을 잊어버렸다면: 오피스에 PIN 초기화를 요청한 뒤, '처음 사용'을 누르고 학번과 코드 000000을 입력해서 새 PIN을 정하세요.$faq$,
  $faq$PINの変更:設定 > PINを変更 で現在のPINと新しいPINを入力してください。忘れた場合:オフィスにPINのリセットを頼み、「初めて使う」を押して学籍番号とコード 000000 を入力し、新しいPINを設定してください。$faq$,
  $faq$變更PIN:設定 > 變更PIN，輸入目前的PIN和新PIN。忘記PIN:請辦公室重設PIN後，點「第一次使用」，輸入學號和代碼 000000，再設定新PIN。$faq$,
  $faq$修改PIN:设置 > 修改PIN，输入当前PIN和新PIN。忘记PIN:请办公室重置PIN后，点「首次使用」，输入学号和代码 000000，再设置新PIN。$faq$,
  $faq$Đổi PIN: Cài đặt > Đổi PIN (nhập PIN hiện tại rồi PIN mới). Nếu quên PIN: nhờ văn phòng đặt lại PIN, sau đó nhấn "Lần đầu sử dụng", nhập mã học viên và mã 000000 rồi đặt PIN mới.$faq$,
  $faq$Сменить PIN: Настройки > Сменить PIN (введите текущий PIN, затем новый). Если забыли: попросите офис сбросить PIN, затем нажмите «Впервые здесь», введите студенческий номер и код 000000 и задайте новый PIN.$faq$,
  $faq$Para cambiar el PIN: Ajustes > Cambiar PIN (escribe el PIN actual y luego el nuevo). Si lo olvidaste: pide en la oficina que restablezcan tu PIN, luego pulsa «Primera vez», escribe tu número de estudiante y el código 000000, y crea un PIN nuevo.$faq$,
  $faq$pin forgot reset change password 비밀번호 PIN 분실 초기화 변경 暗証番号 リセット 変更 重設 重置 更改 修改 quên PIN đặt lại сбросить сменить PIN olvidé restablecer cambiar$faq$,
  true, 1720
where not exists (select 1 from public.campus_bot_faq where question = 'I forgot my PIN. How do I change it?');

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select null, 'app',
  $faq$Where can I see my e-money payment history?$faq$,
  $faq$이머니 결제내역은 어디서 봐요?$faq$,
  $faq$Eマネーの利用履歴はどこで見られますか?$faq$,
  $faq$E-money交易紀錄在哪裡看?$faq$,
  $faq$E-money交易记录在哪里看?$faq$,
  $faq$Xem lịch sử giao dịch e-money ở đâu?$faq$,
  $faq$Где посмотреть историю платежей e-money?$faq$,
  $faq$¿Dónde veo mi historial de pagos de e-money?$faq$,
  $faq$Tap "View payment history" on the balance card on Home, or open the Wallet tab. You can show everything, top-ups only or payments only, with a summary of the last 30 days. Tap "Load more" to see older entries.$faq$,
  $faq$홈 화면 이머니 잔액 카드의 '결제내역 보기'를 누르거나 '지갑' 탭을 여세요. 전체·충전·사용별로 볼 수 있고 최근 30일 합계도 나옵니다. 이전 내역은 '더 보기'를 누르세요.$faq$,
  $faq$ホームの残高カードの「利用履歴を見る」を押すか、「ウォレット」タブを開いてください。全体・チャージ・利用ごとに見られ、直近30日の合計も表示されます。古い履歴は「もっと見る」を押してください。$faq$,
  $faq$點首頁餘額卡上的「查看交易紀錄」，或打開「錢包」分頁。可依全部、儲值、消費查看，也有最近30天的合計。較早的紀錄請點「載入更多」。$faq$,
  $faq$点首页余额卡上的「查看交易记录」，或打开「钱包」页。可按全部、充值、消费查看，也有最近30天的合计。较早的记录请点「加载更多」。$faq$,
  $faq$Nhấn "Xem lịch sử giao dịch" trên thẻ số dư ở trang chủ, hoặc mở tab "Ví". Có thể xem tất cả, chỉ nạp tiền hoặc chỉ chi tiêu, kèm tổng 30 ngày gần nhất. Nhấn "Xem thêm" để xem giao dịch cũ hơn.$faq$,
  $faq$Нажмите «История платежей» на карточке баланса на главной или откройте вкладку «Кошелёк». Можно смотреть всё, только пополнения или только платежи, есть итог за последние 30 дней. Для более старых записей нажмите «Показать ещё».$faq$,
  $faq$Pulsa «Ver historial de pagos» en la tarjeta de saldo de Inicio, o abre la pestaña «Monedero». Puedes ver todo, solo recargas o solo pagos, con un resumen de los últimos 30 días. Pulsa «Ver más» para ver movimientos anteriores.$faq$,
  $faq$payment history transactions balance wallet spent top-up record 결제내역 사용내역 거래내역 잔액 지갑 利用履歴 残高 ウォレット 交易紀錄 交易记录 錢包 钱包 lịch sử giao dịch ví история платежей кошелёк historial pagos monedero$faq$,
  true, 1730
where not exists (select 1 from public.campus_bot_faq where question = 'Where can I see my e-money payment history?');

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select null, 'app',
  $faq$Can I cancel a request I sent?$faq$,
  $faq$보낸 신청을 취소할 수 있어요?$faq$,
  $faq$送った申請を取り消せますか?$faq$,
  $faq$已送出的申請可以取消嗎?$faq$,
  $faq$已提交的申请可以取消吗?$faq$,
  $faq$Có thể hủy yêu cầu đã gửi không?$faq$,
  $faq$Можно отменить отправленную заявку?$faq$,
  $faq$¿Puedo cancelar una solicitud que envié?$faq$,
  $faq$Yes, while the office hasn't handled it yet. Open Requests > My requests and tap "Cancel request" on it. A cancelled request is not charged. Once it has been approved, ask the office.$faq$,
  $faq$네, 오피스가 아직 처리하기 전이면 가능합니다. '신청' 탭 > '내 신청 내역'에서 해당 신청의 '신청 취소'를 누르세요. 취소한 신청은 결제되지 않습니다. 이미 승인된 신청은 오피스에 문의하세요.$faq$,
  $faq$はい、オフィスがまだ処理していなければ取り消せます。「申請」タブ > 「自分の申請」で「申請を取り消す」を押してください。取り消した申請は課金されません。承認済みの申請はオフィスに聞いてください。$faq$,
  $faq$可以，只要辦公室還沒處理。到「申請」分頁 > 「我的申請」，點該申請的「取消申請」。取消的申請不會扣款。已核准的申請請洽辦公室。$faq$,
  $faq$可以，只要办公室还没处理。到「申请」页 > 「我的申请」，点该申请的「取消申请」。取消的申请不会扣款。已批准的申请请咨询办公室。$faq$,
  $faq$Được, khi văn phòng chưa xử lý. Vào tab "Yêu cầu" > "Yêu cầu của tôi" và nhấn "Hủy yêu cầu". Yêu cầu đã hủy không bị tính phí. Nếu đã được duyệt, hãy hỏi văn phòng.$faq$,
  $faq$Да, пока офис её не обработал. Откройте «Заявки» > «Мои заявки» и нажмите «Отменить заявку». За отменённую заявку деньги не списываются. Если заявка уже одобрена, обратитесь в офис.$faq$,
  $faq$Sí, mientras la oficina no la haya gestionado. Abre «Solicitudes» > «Mis solicitudes» y pulsa «Cancelar solicitud». Una solicitud cancelada no se cobra. Si ya está aprobada, pregunta en la oficina.$faq$,
  $faq$cancel request withdraw undo 신청 취소 철회 申請 取り消し キャンセル 取消申請 取消申请 hủy yêu cầu отменить заявку cancelar solicitud$faq$,
  true, 1740
where not exists (select 1 from public.campus_bot_faq where question = 'Can I cancel a request I sent?');

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select null, 'app',
  $faq$How do I change the app language?$faq$,
  $faq$앱 언어는 어떻게 바꿔요?$faq$,
  $faq$アプリの言語はどう変えますか?$faq$,
  $faq$App語言怎麼更改?$faq$,
  $faq$App语言怎么更改?$faq$,
  $faq$Đổi ngôn ngữ app thế nào?$faq$,
  $faq$Как сменить язык приложения?$faq$,
  $faq$¿Cómo cambio el idioma de la app?$faq$,
  $faq$Use the language menu at the top right of Home, or in Settings. The app is in English, Korean, Japanese, Traditional Chinese, Simplified Chinese, Vietnamese, Russian and Spanish. The SMEAG bot answers in the language you ask in.$faq$,
  $faq$홈 화면 오른쪽 위의 언어 메뉴나 설정에서 바꿀 수 있습니다. 영어, 한국어, 일본어, 중국어(번체·간체), 베트남어, 러시아어, 스페인어를 지원합니다. SMEAG 봇은 질문한 언어로 답합니다.$faq$,
  $faq$ホーム右上の言語メニュー、または設定で変更できます。英語、韓国語、日本語、中国語(繁体字・簡体字)、ベトナム語、ロシア語、スペイン語に対応しています。SMEAG Botは質問した言語で答えます。$faq$,
  $faq$在首頁右上角的語言選單或設定中更改。支援英文、韓文、日文、中文(繁體、簡體)、越南文、俄文、西班牙文。SMEAG Bot會用你提問的語言回答。$faq$,
  $faq$在首页右上角的语言菜单或设置中更改。支持英文、韩文、日文、中文(繁体、简体)、越南文、俄文、西班牙文。SMEAG Bot会用你提问的语言回答。$faq$,
  $faq$Dùng menu ngôn ngữ ở góc trên bên phải trang chủ hoặc trong Cài đặt. App có tiếng Anh, Hàn, Nhật, Trung (phồn thể, giản thể), Việt, Nga và Tây Ban Nha. SMEAG Bot trả lời bằng ngôn ngữ bạn hỏi.$faq$,
  $faq$Через меню языка в правом верхнем углу главной или в Настройках. Приложение доступно на английском, корейском, японском, китайском (традиционном и упрощённом), вьетнамском, русском и испанском. Бот SMEAG отвечает на языке вопроса.$faq$,
  $faq$Con el menú de idioma arriba a la derecha en Inicio, o en Ajustes. La app está en inglés, coreano, japonés, chino (tradicional y simplificado), vietnamita, ruso y español. El bot de SMEAG responde en el idioma en que preguntes.$faq$,
  $faq$language change english korean app setting 언어 변경 한국어 영어 설정 言語 変更 設定 語言 语言 更改 設定 设置 ngôn ngữ язык сменить idioma cambiar$faq$,
  true, 1750
where not exists (select 1 from public.campus_bot_faq where question = 'How do I change the app language?');

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select null, 'app',
  $faq$How do I book the E-MAX service (car rental)?$faq$,
  $faq$E-MAX 서비스(차량 렌트)는 어떻게 신청해요?$faq$,
  $faq$E-MAXサービス(レンタカー)はどう申し込みますか?$faq$,
  $faq$E-MAX服務(租車)怎麼申請?$faq$,
  $faq$E-MAX服务(租车)怎么申请?$faq$,
  $faq$Đặt dịch vụ E-MAX (thuê xe) thế nào?$faq$,
  $faq$Как заказать сервис E-MAX (аренда машины)?$faq$,
  $faq$¿Cómo reservo el servicio E-MAX (alquiler de coche)?$faq$,
  $faq$Tap "E-MAX service" on Home (or Requests > Departure) and fill in the form. Prices are in the "SMEAG E-MAX SERVICE" notice. The fee is taken from your e-money only when the office approves the request.$faq$,
  $faq$홈 화면의 'E-MAX 서비스'(또는 신청 > 퇴실)를 누르고 신청서를 작성하세요. 요금은 공지사항 'SMEAG E-MAX 서비스'에서 확인할 수 있습니다. 요금은 오피스가 승인할 때 이머니에서 차감됩니다.$faq$,
  $faq$ホームの「E-MAX service」(または 申請 > 退寮)を押して申込書を書いてください。料金はお知らせ「SMEAG E-MAX SERVICE」にあります。料金はオフィスが承認したときにEマネーから引き落とされます。$faq$,
  $faq$點首頁的「E-MAX service」(或 申請 > 退宿)並填寫申請表。價格請看公告「SMEAG E-MAX SERVICE」。費用在辦公室核准時從E-money扣款。$faq$,
  $faq$点首页的「E-MAX service」(或 申请 > 退宿)并填写申请表。价格请看公告「SMEAG E-MAX SERVICE」。费用在办公室批准时从E-money扣款。$faq$,
  $faq$Nhấn "E-MAX service" ở trang chủ (hoặc Yêu cầu > Rời trường) và điền mẫu đơn. Giá xem trong thông báo "SMEAG E-MAX SERVICE". Phí chỉ bị trừ từ e-money khi văn phòng duyệt.$faq$,
  $faq$Нажмите «E-MAX service» на главной (или Заявки > Отъезд) и заполните форму. Цены — в объявлении «SMEAG E-MAX SERVICE». Плата списывается с e-money только после одобрения офисом.$faq$,
  $faq$Pulsa «E-MAX service» en Inicio (o Solicitudes > Salida) y rellena el formulario. Los precios están en el aviso «SMEAG E-MAX SERVICE». El importe se descuenta del e-money solo cuando la oficina aprueba la solicitud.$faq$,
  $faq$e-max emax car rental rent a car van driver drop-off tour 이맥스 차량 렌트 렌트카 기사 투어 샌딩 レンタカー 車 租車 租车 包車 包车 thuê xe аренда машины alquiler coche$faq$,
  true, 1760
where not exists (select 1 from public.campus_bot_faq where question = 'How do I book the E-MAX service (car rental)?');
