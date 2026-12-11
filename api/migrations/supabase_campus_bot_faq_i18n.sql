-- SMEAG bot FAQ: an answer per app language.
-- When the bot answers from the FAQ (no AI answer), it sends answer_<lang> for the language the student asked in,
-- or the English `answer` when that translation is empty. Edit them in /campus-admin/ > SMEAG Bot FAQ.
-- Safe to run more than once. The updates below fill translations for the starter FAQ (matched by question).

alter table public.campus_bot_faq
  add column if not exists answer_ko text,
  add column if not exists answer_ja text,
  add column if not exists answer_zh text,   -- Traditional Chinese
  add column if not exists answer_cn text,   -- Simplified Chinese
  add column if not exists answer_vi text,
  add column if not exists answer_ru text,
  add column if not exists answer_es text;

update public.campus_bot_faq set
  answer_ko = $$충전은 SMEAG 오피스에서 현금으로 합니다. 학생카드를 가져오시면 새 잔액이 앱에 바로 표시됩니다.$$,
  answer_ja = $$チャージはSMEAGオフィスで現金で行います。学生カードを持ってきてください。新しい残高はすぐにアプリに表示されます。$$,
  answer_zh = $$儲值請帶現金到SMEAG辦公室辦理。請攜帶學生卡，新的餘額會立即顯示在App中。$$,
  answer_cn = $$充值请带现金到SMEAG办公室办理。请携带学生卡，新的余额会立即显示在App中。$$,
  answer_vi = $$Nạp tiền bằng tiền mặt tại văn phòng SMEAG. Hãy mang theo thẻ học viên; số dư mới sẽ hiện ngay trong ứng dụng.$$,
  answer_ru = $$Пополнение — наличными в офисе SMEAG. Возьмите с собой студенческую карту; новый баланс сразу появится в приложении.$$,
  answer_es = $$Las recargas se hacen en efectivo en la oficina de SMEAG. Trae tu tarjeta de estudiante; el nuevo saldo aparece en la app al instante.$$
where question = 'How do I top up my e-money?';

update public.campus_bot_faq set
  answer_ko = $$캠퍼스 카페, 캠퍼스 마트, 부산마트에서 카드를 태그해 결제할 수 있습니다. 이 앱의 요금(액티비티, 픽업, 차량 렌트, 코스 변경)도 같은 잔액에서 결제됩니다.$$,
  answer_ja = $$キャンパスカフェ、キャンパスマート、Pusan Martでカードをタッチして支払えます。このアプリの料金(アクティビティ、送迎、レンタカー、コース変更)も同じ残高から支払われます。$$,
  answer_zh = $$在校園咖啡廳、校園超市和Pusan Mart刷卡即可付款。本App的費用(活動、接送、租車、課程變更)也從同一餘額扣款。$$,
  answer_cn = $$在校园咖啡厅、校园超市和Pusan Mart刷卡即可付款。本App的费用(活动、接送、租车、课程变更)也从同一余额扣款。$$,
  answer_vi = $$Bạn chạm thẻ để thanh toán tại quán cà phê trong trường, cửa hàng trong trường và Pusan Mart. Các khoản phí trong ứng dụng (hoạt động, đưa đón, thuê xe, đổi khóa học) cũng được trừ từ cùng số dư.$$,
  answer_ru = $$Картой можно платить в кафе и магазине кампуса, а также в Pusan Mart. Сборы в приложении (мероприятия, трансфер, аренда машины, смена курса) списываются с того же баланса.$$,
  answer_es = $$Pasa tu tarjeta en la cafetería del campus, la tienda del campus y Pusan Mart. Las tarifas de esta app (actividades, traslados, alquiler de coche, cambios de curso) también se pagan con el mismo saldo.$$
where question = 'Where can I pay with my student card?';

update public.campus_bot_faq set
  answer_ko = $$앱의 [지갑]에서 [카드 정지]를 눌러 다른 사람이 쓰지 못하게 한 뒤, 오피스에서 새 카드를 받으세요. 재발급 비용은 ₱200이며, 잔액은 새 카드로 옮겨집니다.$$,
  answer_ja = $$[ウォレット]で[カードを停止]を押して誰も使えないようにしてから、オフィスで新しいカードを受け取ってください。再発行費用は₱200です。残高は新しいカードに移ります。$$,
  answer_zh = $$請在[錢包]點選[停用卡片]，避免他人使用，然後到辦公室領取新卡。補發費用為₱200，餘額會轉到新卡。$$,
  answer_cn = $$请在[钱包]点击[停用卡片]，避免他人使用，然后到办公室领取新卡。补办费用为₱200，余额会转到新卡。$$,
  answer_vi = $$Mở [Ví] và nhấn [Khóa thẻ] để không ai dùng được, sau đó đến văn phòng nhận thẻ mới. Phí làm lại thẻ là ₱200. Số dư sẽ được chuyển sang thẻ mới.$$,
  answer_ru = $$Откройте [Кошелёк] и нажмите [Заблокировать карту], чтобы никто не смог ею пользоваться, затем получите новую карту в офисе. Перевыпуск карты стоит ₱200. Баланс переносится на новую карту.$$,
  answer_es = $$Abre [Monedero] y toca [Bloquear tarjeta] para que nadie pueda usarla; luego ve a la oficina por una tarjeta nueva. La reposición cuesta ₱200. Tu saldo pasa a la tarjeta nueva.$$
where question = 'I lost my card. What should I do?';

update public.campus_bot_faq set
  answer_ko = $$퇴실일 전에 [퇴실] 메뉴에서 [잔액 환불 신청]을 보내 주세요. 환불은 오피스의 테이블 2번 또는 3번에서 처리하며, 남은 잔액을 현금으로 돌려드리고 카드를 반납 처리합니다.$$,
  answer_ja = $$退寮日の前に[退寮]から[残高の返金]を申請してください。返金はオフィスのテーブル2番または3番で行い、残高を現金でお返しし、カードを返却処理します。$$,
  answer_zh = $$請在退宿日前，於[退宿]送出[餘額退款]申請。退款在辦公室2號或3號桌辦理，會以現金退還剩餘餘額並註銷卡片。$$,
  answer_cn = $$请在退宿日前，在[退宿]提交[余额退款]申请。退款在办公室2号或3号桌办理，会以现金退还剩余余额并注销卡片。$$,
  answer_vi = $$Trước ngày trả phòng, hãy gửi yêu cầu [Hoàn số dư] trong mục [Rời trường]. Việc hoàn tiền được xử lý tại Bàn 2 hoặc Bàn 3 ở văn phòng: số dư còn lại được trả bằng tiền mặt và thẻ được thu hồi.$$,
  answer_ru = $$До дня выезда отправьте заявку [Возврат баланса] в разделе [Отъезд]. Возврат оформляется за столом 2 или 3 в офисе: остаток выдают наличными, а карту закрывают.$$,
  answer_es = $$Antes de tu día de salida, envía una solicitud de [Reembolso del saldo] en [Salida]. El reembolso se tramita en la Mesa 2 o la Mesa 3 de la oficina, que te paga el saldo restante en efectivo y da de baja tu tarjeta.$$
where question = 'How do I get my remaining e-money back when I leave?';

update public.campus_bot_faq set
  answer_ko = $$신청을 보낼 때는 요금이 빠지지 않습니다. 직원이 승인할 때만 이머니에서 차감되고, 거절되거나 직접 취소하면 청구되지 않습니다.$$,
  answer_ja = $$申請を送った時点では何も引き落とされません。料金はスタッフが承認したときにだけe-moneyから引かれます。却下された場合やキャンセルした場合は請求されません。$$,
  answer_zh = $$送出申請時不會扣款。只有在職員核准時才會從e-money扣除費用；若被拒絕或你取消申請，則不收費。$$,
  answer_cn = $$提交申请时不会扣款。只有在职员批准时才会从e-money扣除费用；如果被拒绝或你取消申请，则不收费。$$,
  answer_vi = $$Gửi yêu cầu thì chưa bị trừ tiền. Phí chỉ được trừ vào e-money khi nhân viên duyệt. Nếu bị từ chối hoặc bạn hủy thì không mất phí.$$,
  answer_ru = $$При отправке заявки ничего не списывается. Плата снимается с e-money только когда сотрудник её одобрит. Если заявку отклонят или вы её отмените, ничего не спишется.$$,
  answer_es = $$Al enviar una solicitud no se cobra nada. La tarifa se descuenta de tu e-money solo cuando el personal la aprueba. Si se rechaza o la cancelas, no se cobra nada.$$
where question = 'When is my request charged?';

update public.campus_bot_faq set
  answer_ko = $$[퇴실] → [픽업 요청]에서 노선, 날짜, 시간, 항공편 번호를 선택하세요. 기사 일정이 맞도록 퇴실 시간이 확정된 뒤에 예약해 주세요.$$,
  answer_ja = $$[退寮] → [空港送迎]で、ルート・日付・時間・便名を選んでください。ドライバーの時間が合うよう、退寮時間が確定してから予約してください。$$,
  answer_zh = $$請到[退宿] → [機場接送]，選擇路線、日期、時間和航班號碼。請在退宿時間確定後再預約，方便司機配合。$$,
  answer_cn = $$请到[退宿] → [机场接送]，选择路线、日期、时间和航班号。请在退宿时间确定后再预约，方便司机配合。$$,
  answer_vi = $$Vào [Rời trường] → [Đưa đón sân bay], chọn tuyến, ngày, giờ và số hiệu chuyến bay. Hãy đặt sau khi giờ trả phòng đã được xác nhận để tài xế sắp xếp phù hợp.$$,
  answer_ru = $$Откройте [Отъезд] → [Трансфер в аэропорт] и выберите маршрут, дату, время и номер рейса. Бронируйте после того, как время выезда подтверждено, чтобы водитель приехал вовремя.$$,
  answer_es = $$Ve a [Salida] → [Traslado al aeropuerto] y elige la ruta, la fecha, la hora y el número de vuelo. Reserva cuando tu hora de salida esté confirmada para que el conductor coincida.$$
where question = 'How do I book an airport pickup?';

update public.campus_bot_faq set
  answer_ko = $$[점수] 탭에서 확인하세요. TOEFL·IELTS 모의고사 결과는 학업 오피스가 올린 뒤 표시되며, 보통 시험 후 2일 이내에 올라옵니다.$$,
  answer_ja = $$[スコア]を開いてください。TOEFL・IELTSの模試結果は学業オフィスがアップロードした後に表示され、通常は試験から2日以内です。$$,
  answer_zh = $$請打開[成績]。TOEFL和IELTS模擬考結果會在學術辦公室上傳後顯示，通常在考試後兩天內。$$,
  answer_cn = $$请打开[成绩]。TOEFL和IELTS模拟考结果会在学术办公室上传后显示，通常在考试后两天内。$$,
  answer_vi = $$Mở mục [Điểm]. Kết quả thi thử TOEFL và IELTS sẽ hiện sau khi phòng học vụ tải lên, thường trong vòng hai ngày sau kỳ thi.$$,
  answer_ru = $$Откройте [Баллы]. Результаты пробных TOEFL и IELTS появляются после загрузки учебным офисом, обычно в течение двух дней после теста.$$,
  answer_es = $$Abre [Notas]. Los resultados de los exámenes de práctica TOEFL e IELTS aparecen cuando la oficina académica los sube, normalmente dentro de los dos días posteriores al examen.$$
where question = 'Where are my mock test scores?';

notify pgrst, 'reload schema';
