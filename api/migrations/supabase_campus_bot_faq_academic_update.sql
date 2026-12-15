-- Academic FAQ answer updates (safe to re-run: sets the full answer text)

update public.campus_bot_faq set
  answer    = $$1 class = 45 minutes.$$,
  answer_ko = $$1 class = 45분입니다.$$,
  answer_ja = $$1コマ = 45分です。$$,
  answer_zh = $$1堂課 = 45分鐘。$$,
  answer_cn = $$1节课 = 45分钟。$$,
  answer_vi = $$1 tiết học = 45 phút.$$,
  answer_ru = $$1 урок = 45 минут.$$,
  answer_es = $$1 clase = 45 minutos.$$
where question = 'How long is one class?';

update public.campus_bot_faq set
  answer    = $$Every Friday 6:00–7:00 PM (speeches and activity). If Friday is a public holiday, it is held the day before.$$,
  answer_ko = $$매주 금요일 18:00~19:00(스피치 및 액티비티)입니다. 금요일이 공휴일이면 그 전날에 진행합니다.$$,
  answer_ja = $$毎週金曜日18:00~19:00(スピーチとアクティビティ)です。金曜日が祝日の場合は前日に行います。$$,
  answer_zh = $$每週五18:00~19:00(演講與活動)。週五如遇國定假日，則提前一天舉行。$$,
  answer_cn = $$每周五18:00~19:00(演讲和活动)。周五如遇公共假日，则提前一天举行。$$,
  answer_vi = $$Thứ Sáu hằng tuần 18:00–19:00 (phát biểu và hoạt động). Nếu thứ Sáu là ngày lễ, lễ sẽ được tổ chức vào ngày hôm trước.$$,
  answer_ru = $$Каждую пятницу 18:00–19:00 (речи и мероприятия). Если пятница — праздник, церемония проходит накануне.$$,
  answer_es = $$Todos los viernes de 6:00 a 7:00 PM (discursos y actividad). Si el viernes es festivo, se hace el día anterior.$$
where question = 'When is the graduation ceremony?';

update public.campus_bot_faq set
  answer    = $$Talk to your SA teacher and fill in the change form on Thursday, 9:00 AM–6:00 PM. It is free. You can change once every 2 weeks, up to 2 classes. Priority depends on your warnings and attendance.$$,
  answer_ko = $$매주 목요일 09:00~18:00에 SA 선생님과 면담 후 변경신청서를 작성하세요. 비용은 없습니다. 2주에 1회, 최대 2개 수업까지 바꿀 수 있고, 우선순위는 경고 및 출석률에 따라 정해집니다.$$,
  answer_ja = $$毎週木曜日9:00~18:00にSA先生と面談し、変更申請書を書いてください。無料です。2週間に1回、最大2コマまで変更できます。優先順位は警告と出席率によって決まります。$$,
  answer_zh = $$每週四09:00~18:00與SA老師面談後填寫變更申請表。免費。每2週可變更1次，最多2堂課。優先順序依警告及出席率決定。$$,
  answer_cn = $$每周四09:00~18:00与SA老师面谈后填写变更申请表。免费。每2周可变更1次，最多2节课。优先顺序根据警告和出勤率决定。$$,
  answer_vi = $$Gặp giáo viên SA và điền đơn thay đổi vào thứ Năm, 9:00–18:00. Miễn phí. Mỗi 2 tuần được đổi 1 lần, tối đa 2 lớp. Thứ tự ưu tiên dựa trên số cảnh cáo và tỷ lệ chuyên cần.$$,
  answer_ru = $$Поговорите с учителем SA и заполните форму изменения в четверг, 9:00–18:00. Бесплатно. Менять можно раз в 2 недели, не более 2 уроков. Приоритет зависит от предупреждений и посещаемости.$$,
  answer_es = $$Habla con tu profesor SA y rellena el formulario de cambio el jueves de 9:00 AM a 6:00 PM. Es gratis. Puedes cambiar una vez cada 2 semanas, hasta 2 clases. La prioridad depende de tus advertencias y tu asistencia.$$
where question = 'How do I change my teacher or class time?';

update public.campus_bot_faq set
  answer    = $$After your classes are assigned, choose the books with your 1:1 teacher and buy them at the academic office (you can pay with e-money). You can't buy books for a course you are not registered in. Books cannot be refunded after purchase.$$,
  answer_ko = $$수업 배정 후 1:1 선생님과 상의해서 교재를 정하고 아카데믹 오피스에서 구매합니다(이머니 결제 가능). 등록하지 않은 코스의 교재는 구매할 수 없습니다. 구매한 교재는 환불되지 않습니다.$$,
  answer_ja = $$授業が決まったら1:1の先生と相談して教材を選び、アカデミックオフィスで購入します(E-money払い可)。登録していないコースの教材は購入できません。購入後の返金はできません。$$,
  answer_zh = $$課程分配後與1:1老師討論選定教材，在學術辦公室購買(可用E-money付款)。無法購買未報名課程的教材。教材購買後不可退款。$$,
  answer_cn = $$课程分配后与1:1老师商量选定教材，在学术办公室购买(可用E-money付款)。不能购买未报名课程的教材。教材购买后不可退款。$$,
  answer_vi = $$Sau khi được xếp lớp, chọn sách cùng giáo viên 1:1 và mua tại phòng học vụ (có thể trả bằng e-money). Không thể mua sách của khóa bạn chưa đăng ký. Sách đã mua không được hoàn tiền.$$,
  answer_ru = $$После распределения по урокам выберите учебники с учителем 1:1 и купите их в учебном офисе (можно оплатить e-money). Нельзя купить учебники курса, на который вы не записаны. Купленные учебники не возвращаются.$$,
  answer_es = $$Después de asignarte las clases, elige los libros con tu profesor 1:1 y cómpralos en la oficina académica (puedes pagar con e-money). No puedes comprar libros de un curso en el que no estás inscrito. Los libros no se reembolsan después de la compra.$$
where question = 'How do I get my textbooks?';

update public.campus_bot_faq set
  answer    = $$At Office 15, at least 2 weeks before the test date. Bring a copy of your passport and fill in the form. No refund after the deadline, and late registration is not possible.$$,
  answer_ko = $$시험일 2주 전까지 오피스 15번에서 등록합니다. 여권 사본을 가져와 신청서를 작성하세요. 마감 후에는 환불과 등록이 모두 불가합니다.$$,
  answer_ja = $$試験日の2週間前までにオフィス15番で登録します。パスポートのコピーを持参し、申込書を書いてください。締切後は返金も登録もできません。$$,
  answer_zh = $$請於考試日2週前在15號辦公室報名。攜帶護照影本並填寫申請表。截止後無法退款也無法報名。$$,
  answer_cn = $$请在考试日2周前到15号办公室报名。携带护照复印件并填写申请表。截止后不能退款也不能报名。$$,
  answer_vi = $$Đăng ký tại Văn phòng số 15, chậm nhất 2 tuần trước ngày thi. Mang bản sao hộ chiếu và điền đơn. Sau hạn chót không được hoàn tiền và không thể đăng ký.$$,
  answer_ru = $$В офисе № 15, не позднее чем за 2 недели до даты экзамена. Возьмите копию паспорта и заполните форму. После срока возврат и регистрация невозможны.$$,
  answer_es = $$En la Oficina 15, al menos 2 semanas antes de la fecha del examen. Trae una copia de tu pasaporte y rellena el formulario. Después del plazo no hay reembolso ni inscripción.$$
where question = 'How do I register for the official IELTS test?';

update public.campus_bot_faq set
  answer    = $$Open Scores. TOEFL and IELTS mock test results appear there after the academic office uploads them, usually within two days of the test. The mock test is reviewed in class every Monday.$$,
  answer_ko = $$[점수] 탭에서 확인하세요. TOEFL·IELTS 모의고사 결과는 학업 오피스가 올린 뒤 표시되며, 보통 시험 후 2일 이내에 올라옵니다. 모의시험 리뷰는 매주 월요일 수업 때 진행합니다.$$,
  answer_ja = $$[スコア]を開いてください。TOEFL・IELTSの模試結果は学業オフィスがアップロードした後に表示され、通常は試験から2日以内です。模試の復習は毎週月曜日の授業で行います。$$,
  answer_zh = $$請打開[成績]。TOEFL和IELTS模擬考結果會在學術辦公室上傳後顯示，通常在考試後兩天內。模擬考檢討於每週一課堂上進行。$$,
  answer_cn = $$请打开[成绩]。TOEFL和IELTS模拟考结果会在学术办公室上传后显示，通常在考试后两天内。模拟考讲评在每周一课堂上进行。$$,
  answer_vi = $$Mở mục [Điểm]. Kết quả thi thử TOEFL và IELTS sẽ hiện sau khi phòng học vụ tải lên, thường trong vòng hai ngày sau kỳ thi. Bài thi thử được chữa trong giờ học vào thứ Hai hằng tuần.$$,
  answer_ru = $$Откройте [Баллы]. Результаты пробных TOEFL и IELTS появляются после загрузки учебным офисом, обычно в течение двух дней после теста. Разбор пробного теста проходит на уроках каждый понедельник.$$,
  answer_es = $$Abre [Notas]. Los resultados de los exámenes de práctica TOEFL e IELTS aparecen cuando la oficina académica los sube, normalmente dentro de los dos días posteriores al examen. El examen de práctica se repasa en clase todos los lunes.$$
where question = 'Where are my mock test scores?';
