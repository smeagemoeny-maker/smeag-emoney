-- SMEAG bot FAQ from the Korean Red Diary 2025 (rules, schedules, fees), chosen and corrected by the office.
-- "Warning system", "Academic guide" and "Hospitals" are topic answers that the bot's suggestion chips ask for.
-- Also fixes the e-money card replacement fee in the existing lost-card answer (P300 -> P200).
-- Needs supabase_campus_bot_faq_i18n.sql first (answer_<lang> columns). Safe to run more than once.

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Warning system: how do warnings work?',
  $$Warning system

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
  'warning warnings system penalty absence absent late expel expelled expulsion reset punishment 경고 제도 경고제도 벌점 결석 퇴교 리셋 차감 징계 警告 警告制度 欠席 退学 処分 警告制度 缺席 退學 退学 cảnh cáo chế độ vắng mặt đuổi học предупреждение предупреждений система пропуск отчисление advertencia advertencias sistema ausencia expulsión',
  150,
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

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Academic guide: class schedule, sparta, mock tests and changes',
  $$Academic guide

Daily schedule (Capital): 10 classes of 45 minutes, 8:40 AM–6:05 PM (1st 8:40, 2nd 9:30, 3rd 10:25, 4th 11:15, 5th 13:00, 6th 13:50, 7th 14:45, 8th 15:35, 9th 16:30, 10th 17:20).
Morning Sparta 6:40–8:00 (Mon–Fri, vocabulary & grammar): mandatory for IELTS, TOEIC and TOEFL students. Evening Sparta 7:00–8:35 PM (Mon–Wed).
Late: more than 5 minutes late counts as absent, and you can't join the class.

Weekly mock test: every Thursday 7:00 PM sharp (guard house clock); no entry after it starts. If your first class is on a Wednesday or Thursday, the first week's test is optional. Graduation speech & activity: Friday 6:00–7:00 PM.

Class change (teacher or time): once every 2 weeks, up to 2 classes. Talk to your SA teacher and fill in the form on Thursday, 9:00 AM–6:00 PM. Free. Not possible for 2 weeks after a warning.
Course / level change: apply Monday–Wednesday. ₱500 (several changes at once = ₱500 once). Level changes inside ESL are free. You must meet the entry level of the course. Module change is only for IELTS.

Extra 1:1 class: daytime 5 times a week ₱5,000, night 3 times a week ₱3,000. Only when a teacher is free; no class on holidays; no refund if cancelled.
Certificate: given if you attend at least 80%.
Official IELTS / TOEFL test: register at the main office at least 2 weeks before the test date (IELTS: passport copy + form; TOEFL: your ETS account). No refund after registering.
Holiday make-up group classes are posted on the academic board.$$,
  'academic guide class classes schedule timetable sparta morning evening mock test late class change teacher change course change level change extra class certificate ielts toefl exam register 아카데믹 안내 학사 수업 시간표 스파르타 모닝 이브닝 모의시험 지각 수업변경 선생님변경 코스변경 레벨변경 추가수업 수료증 공인시험 접수 アカデミック 案内 授業 時間割 スパルタ 模擬試験 遅刻 授業変更 コース変更 修了証 學術 学术 指南 課程 课程 課表 课表 斯巴達 斯巴达 模擬考 模拟考 遲到 迟到 換課 换课 結業證書 结业证书 học tập hướng dẫn lớp học thời khóa biểu thi thử đổi lớp учебная информация занятия расписание пробный тест смена guía académica clases horario examen de práctica cambio',
  160,
  $$아카데믹 안내

수업 시간표(캐피탈): 45분 수업 10교시, 08:40~18:05 (1교시 08:40, 2교시 09:30, 3교시 10:25, 4교시 11:15, 5교시 13:00, 6교시 13:50, 7교시 14:45, 8교시 15:35, 9교시 16:30, 10교시 17:20)
모닝 스파르타 06:40~08:00 (월~금, 단어·문법): IELTS·TOEIC·TOEFL 학생은 필수 참석. 이브닝 스파르타 19:00~20:35 (월~수)
지각: 수업 시작 후 5분이 지나면 결석 처리되고 수업에 들어갈 수 없습니다.

주간 모의시험: 매주 목요일 19:00 정각(가드하우스 시계 기준), 시작 후 입실 불가. 수·목요일에 첫 수업을 시작한 학생은 첫 주 시험 선택 참여. 수료식(스피치·액티비티): 금요일 18:00~19:00

수업 변경(선생님·시간): 2주에 1회, 최대 2개 수업. 매주 목요일 09:00~18:00에 SA 선생님과 면담 후 변경신청서 작성. 비용 없음. 경고를 받으면 2주간 변경 불가
코스·레벨 변경: 월~수요일 신청, 500페소(여러 항목을 동시에 바꿔도 1회만 부과). ESL 안에서 레벨 변경은 무료. 코스별 입교 조건을 충족해야 하며, 모듈 변경은 IELTS만 가능

1:1 추가 수업: 주간 주 5회 5,000페소, 야간 주 3회 3,000페소. 가능한 강사가 있을 때만 진행, 공휴일 수업 없음, 취소 시 환불 불가
수료증: 출석률 80% 이상일 때 발급
IELTS·TOEFL 공인시험 접수: 시험일 2주 전까지 메인 오피스에서 등록(IELTS: 여권 사본 + 신청서, TOEFL: ETS 계정). 접수 후 환불 불가
공휴일 대체 수업(그룹 수업)은 아카데믹 게시판에 공지됩니다.$$,
  $$アカデミック案内

時間割(キャピタル):45分授業×10コマ、08:40〜18:05(1限08:40、2限09:30、3限10:25、4限11:15、5限13:00、6限13:50、7限14:45、8限15:35、9限16:30、10限17:20)
モーニングスパルタ 06:40〜08:00(月〜金、単語・文法):IELTS・TOEIC・TOEFLの学生は必須。イブニングスパルタ 19:00〜20:35(月〜水)
遅刻:授業開始から5分を過ぎると欠席扱いになり、授業に入れません。

週間模擬試験:毎週木曜19:00ちょうど(ガードハウスの時計基準)、開始後は入室不可。水・木曜に初回授業を始めた学生は初週の試験は任意。修了式(スピーチ・アクティビティ):金曜18:00〜19:00

授業変更(先生・時間):2週間に1回、最大2コマ。毎週木曜09:00〜18:00にSA先生と面談し変更申請書を記入。費用なし。警告を受けると2週間変更不可
コース・レベル変更:月〜水曜に申請、500ペソ(複数同時でも1回分)。ESL内のレベル変更は無料。コースの入学条件を満たす必要があり、モジュール変更はIELTSのみ

1:1追加授業:日中 週5回 5,000ペソ、夜間 週3回 3,000ペソ。講師が空いている場合のみ、祝日は授業なし、キャンセル時の返金不可
修了証:出席率80%以上で発行
IELTS・TOEFL公式試験の申し込み:試験日の2週間前までにメインオフィスで登録(IELTS:パスポートのコピー+申込書、TOEFL:ETSアカウント)。申し込み後の返金不可
祝日の振替授業(グループ授業)はアカデミック掲示板でお知らせします。$$,
  $$學術指南

課表(Capital):每堂45分鐘共10堂，08:40~18:05(第1堂08:40、第2堂09:30、第3堂10:25、第4堂11:15、第5堂13:00、第6堂13:50、第7堂14:45、第8堂15:35、第9堂16:30、第10堂17:20)
早晨斯巴達 06:40~08:00(週一~週五，單字與文法):IELTS、TOEIC、TOEFL 學生必須參加。晚間斯巴達 19:00~20:35(週一~週三)
遲到:上課後超過5分鐘算缺席，且不能進教室。

每週模擬考:每週四19:00準時開始(以警衛室時鐘為準)，開始後不得入場。週三或週四才開始上課的學生，第一週可自由參加。結業式(演講與活動):週五18:00~19:00

換課(老師或時間):每2週1次，最多2堂。每週四09:00~18:00與SA老師面談後填寫申請表。免費。受到警告後2週內不可換課
課程/級別變更:週一~週三申請，500披索(同時變更多項只收1次)。ESL內的級別變更免費。須符合課程入學條件，模組變更僅限IELTS

1:1加課:白天每週5次5,000披索，晚上每週3次3,000披索。有空堂老師才可上，假日不上課，取消不退費
結業證書:出席率80%以上才發給
IELTS/TOEFL 官方考試報名:考試日2週前在主辦公室登記(IELTS:護照影本+申請表，TOEFL:ETS帳號)。報名後不退費
假日補課(團體課)會公告在學術公告欄。$$,
  $$学术指南

课表(Capital):每节45分钟共10节，08:40~18:05(第1节08:40、第2节09:30、第3节10:25、第4节11:15、第5节13:00、第6节13:50、第7节14:45、第8节15:35、第9节16:30、第10节17:20)
早晨斯巴达 06:40~08:00(周一~周五，单词和语法):IELTS、TOEIC、TOEFL 学生必须参加。晚间斯巴达 19:00~20:35(周一~周三)
迟到:上课后超过5分钟算缺勤，并且不能进教室。

每周模拟考:每周四19:00准时开始(以警卫室时钟为准)，开始后不得入场。周三或周四才开始上课的学生，第一周可自由参加。结业式(演讲和活动):周五18:00~19:00

换课(老师或时间):每2周1次，最多2节。每周四09:00~18:00与SA老师面谈后填写申请表。免费。受到警告后2周内不能换课
课程/级别变更:周一~周三申请，500比索(同时变更多项只收1次)。ESL内的级别变更免费。须符合课程入学条件，模块变更仅限IELTS

1:1加课:白天每周5次5,000比索，晚上每周3次3,000比索。有空闲老师才可上，假日不上课，取消不退费
结业证书:出勤率80%以上才发放
IELTS/TOEFL 官方考试报名:考试日2周前在主办公室登记(IELTS:护照复印件+申请表，TOEFL:ETS账号)。报名后不退费
假日补课(小组课)会公告在学术公告栏。$$,
  $$Hướng dẫn học tập

Thời khóa biểu (Capital): 10 tiết, mỗi tiết 45 phút, 8:40–18:05 (tiết 1 8:40, tiết 2 9:30, tiết 3 10:25, tiết 4 11:15, tiết 5 13:00, tiết 6 13:50, tiết 7 14:45, tiết 8 15:35, tiết 9 16:30, tiết 10 17:20).
Sparta sáng 6:40–8:00 (thứ Hai–thứ Sáu, từ vựng & ngữ pháp): bắt buộc với học viên IELTS, TOEIC, TOEFL. Sparta tối 19:00–20:35 (thứ Hai–thứ Tư).
Đi trễ: trễ quá 5 phút tính là vắng và không được vào lớp.

Thi thử hằng tuần: thứ Năm 19:00 đúng giờ (theo đồng hồ phòng bảo vệ), bắt đầu rồi không được vào. Ai bắt đầu học vào thứ Tư hoặc thứ Năm thì tuần đầu không bắt buộc. Lễ tốt nghiệp (phát biểu & hoạt động): thứ Sáu 18:00–19:00.

Đổi lớp (giáo viên hoặc giờ): 2 tuần 1 lần, tối đa 2 lớp. Gặp giáo viên SA và điền đơn vào thứ Năm 9:00–18:00. Miễn phí. Bị cảnh cáo thì không được đổi trong 2 tuần.
Đổi khóa / trình độ: đăng ký thứ Hai–thứ Tư, ₱500 (đổi nhiều mục cùng lúc chỉ tính 1 lần). Đổi trình độ trong ESL miễn phí. Phải đạt điều kiện đầu vào của khóa; đổi module chỉ áp dụng cho IELTS.

Lớp 1:1 thêm: ban ngày 5 buổi/tuần ₱5,000, buổi tối 3 buổi/tuần ₱3,000. Chỉ khi có giáo viên trống; ngày lễ không học; hủy không hoàn tiền.
Chứng chỉ hoàn thành: cấp khi đi học từ 80% trở lên.
Đăng ký thi IELTS / TOEFL chính thức: đăng ký tại văn phòng chính ít nhất 2 tuần trước ngày thi (IELTS: bản sao hộ chiếu + đơn; TOEFL: tài khoản ETS). Đã đăng ký thì không hoàn tiền.
Lớp học bù (lớp nhóm) vào ngày lễ được thông báo trên bảng tin học tập.$$,
  $$Учебная информация

Расписание (Capital): 10 занятий по 45 минут, 8:40–18:05 (1-е 8:40, 2-е 9:30, 3-е 10:25, 4-е 11:15, 5-е 13:00, 6-е 13:50, 7-е 14:45, 8-е 15:35, 9-е 16:30, 10-е 17:20).
Утренняя Sparta 6:40–8:00 (пн–пт, лексика и грамматика): обязательна для студентов IELTS, TOEIC и TOEFL. Вечерняя Sparta 19:00–20:35 (пн–ср).
Опоздание: больше 5 минут — считается пропуском, на занятие не пускают.

Еженедельный пробный тест: каждый четверг ровно в 19:00 (по часам охраны), после начала вход закрыт. Если ваше первое занятие было в среду или четверг, тест первой недели — по желанию. Выпускная речь и активность: пятница 18:00–19:00.

Смена занятия (преподавателя или времени): раз в 2 недели, до 2 занятий. Поговорите с SA-преподавателем и заполните форму в четверг 9:00–18:00. Бесплатно. После предупреждения 2 недели менять нельзя.
Смена курса / уровня: подача пн–ср, ₱500 (несколько изменений сразу — ₱500 один раз). Смена уровня внутри ESL бесплатна. Нужно соответствовать входному уровню курса; смена модуля — только в IELTS.

Дополнительные занятия 1:1: днём 5 раз в неделю ₱5,000, вечером 3 раза в неделю ₱3,000. Только при свободном преподавателе; в праздники занятий нет; при отмене деньги не возвращаются.
Сертификат: выдаётся при посещаемости не ниже 80%.
Официальный IELTS / TOEFL: регистрация в главном офисе не позднее чем за 2 недели до экзамена (IELTS: копия паспорта + форма; TOEFL: аккаунт ETS). После регистрации деньги не возвращаются.
Праздничные замены (групповые занятия) объявляются на учебной доске.$$,
  $$Guía académica

Horario (Capital): 10 clases de 45 minutos, 8:40–18:05 (1.ª 8:40, 2.ª 9:30, 3.ª 10:25, 4.ª 11:15, 5.ª 13:00, 6.ª 13:50, 7.ª 14:45, 8.ª 15:35, 9.ª 16:30, 10.ª 17:20).
Sparta de mañana 6:40–8:00 (lun–vie, vocabulario y gramática): obligatoria para estudiantes de IELTS, TOEIC y TOEFL. Sparta de noche 19:00–20:35 (lun–mié).
Retraso: más de 5 minutos tarde cuenta como falta y no puedes entrar a la clase.

Examen de práctica semanal: cada jueves a las 19:00 en punto (reloj de la caseta de guardia); no se entra una vez empezado. Si tu primera clase fue miércoles o jueves, el examen de la primera semana es opcional. Discurso y actividad de graduación: viernes 18:00–19:00.

Cambio de clase (profesor u horario): una vez cada 2 semanas, hasta 2 clases. Habla con tu profesor SA y rellena el formulario el jueves de 9:00 a 18:00. Gratis. No es posible durante 2 semanas después de una advertencia.
Cambio de curso / nivel: solicítalo de lunes a miércoles. ₱500 (varios cambios a la vez = ₱500 una sola vez). Los cambios de nivel dentro de ESL son gratis. Debes cumplir el nivel de entrada del curso; el cambio de módulo solo existe en IELTS.

Clase 1:1 extra: de día 5 veces por semana ₱5,000, de noche 3 veces por semana ₱3,000. Solo si hay un profesor libre; no hay clase en festivos; sin reembolso si se cancela.
Certificado: se entrega si asistes al menos al 80%.
Examen oficial IELTS / TOEFL: inscríbete en la oficina principal al menos 2 semanas antes del examen (IELTS: copia del pasaporte + formulario; TOEFL: tu cuenta de ETS). Sin reembolso después de inscribirte.
Las clases de recuperación en festivos (en grupo) se publican en el tablón académico.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Academic guide: class schedule, sparta, mock tests and changes');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Hospitals: hospital information and phone numbers',
  $$Hospitals
- Cebu Doctors' University Hospital: (032) 253-7511
- The Hospital at MAAYO: (032) 888-2662
- University of Cebu Medical Center (UCMed, Korean nurse): (032) 517-0888 / KakaoTalk ucmedkorean
- Starwhite Dental (Korean dentist): (032) 420-0870 / 0915-915-5597 / KakaoTalk 74dental

Emergency (911 team): Capital 0995-621-0224, Encanto 0977-441-7426$$,
  'hospital hospitals clinic doctor dentist dental sick emergency 911 phone number 병원 병원정보 정보 의사 치과 아파요 응급 전화번호 病院 病院情報 歯科 救急 醫院 医院 資訊 信息 牙科 急診 急诊 bệnh viện thông tin nha khoa cấp cứu больница больницы стоматолог скорая hospital hospitales dentista urgencias',
  170,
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

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'What time is curfew?',
  $$Be back on campus by 11:00 PM every day, weekdays and weekends (no entry 11:00 PM–5:00 AM). The time is by the guard house clock. Coming back late is a warning, and you may not be let in.$$,
  'curfew time back return late night 11pm guard 통금 통행금지 복귀 시간 귀가 늦게 門限 帰寮 門禁 宵禁 回校 giờ giới nghiêm về trễ комендантский час вернуться toque de queda regreso',
  200,
  $$주중·주말 관계없이 매일 밤 11시(23:00)까지 복귀해야 합니다(23:00~05:00 출입 불가). 시간은 가드하우스 시계 기준입니다. 늦게 복귀하면 경고가 부여되고 출입이 제한될 수 있습니다.$$,
  $$平日・週末に関係なく、毎日23:00までにキャンパスへ戻ってください(23:00〜05:00は出入り不可)。時間はガードハウスの時計が基準です。遅れて戻ると警告が出され、入れない場合があります。$$,
  $$不論平日或週末，每天晚上11點(23:00)前必須回到校區(23:00~05:00禁止出入)。時間以警衛室的時鐘為準。晚歸會被警告，並可能無法進入。$$,
  $$不论平日或周末，每天晚上11点(23:00)前必须回到校区(23:00~05:00禁止出入)。时间以警卫室的时钟为准。晚归会被警告，并可能无法进入。$$,
  $$Mỗi ngày (kể cả cuối tuần) phải về trường trước 23:00 (không ra vào từ 23:00 đến 05:00). Giờ tính theo đồng hồ ở phòng bảo vệ. Về trễ sẽ bị cảnh cáo và có thể không được vào.$$,
  $$Возвращайтесь в кампус до 23:00 каждый день, в будни и выходные (вход закрыт с 23:00 до 05:00). Время — по часам на посту охраны. Опоздание — предупреждение, и вас могут не пустить.$$,
  $$Vuelve al campus antes de las 23:00 todos los días, entre semana y fines de semana (no se puede entrar de 23:00 a 05:00). La hora es la del reloj de la caseta de guardia. Volver tarde supone una advertencia y es posible que no te dejen entrar.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What time is curfew?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Can friends or graduates visit me on campus?',
  $$Visitors (graduates, outside guests, students of another campus) can come on Friday 7:00–8:00 PM, and on Saturday, Sunday and holidays. Ask the main office for permission before the visit. Visits are only in the 1st-floor cafe (no dorms or classrooms).$$,
  'visitor visit guest friend graduate outside other campus 방문 외부인 수료생 손님 친구 면회 訪問 来客 友達 訪客 朋友 访客 khách thăm посетитель гость visita visitante',
  210,
  $$외부인 방문(수료생, 외부인, 타 캠퍼스 학생)은 금요일 19:00~20:00, 토·일·공휴일에 가능합니다. 방문 전 메인 오피스에 사전 허가를 신청하세요. 방문은 1층 카페에서만 가능합니다(기숙사·강의실 출입 금지).$$,
  $$外部の方(修了生、外部の方、他キャンパスの学生)の訪問は、金曜19:00〜20:00と土・日・祝日に可能です。訪問前にメインオフィスで事前許可を申請してください。訪問は1階カフェのみです(寮・教室への立ち入り禁止)。$$,
  $$訪客(結業生、校外人士、其他校區學生)可於週五19:00~20:00及週六、週日、假日來訪。來訪前請先向主辦公室申請許可。只能在1樓咖啡廳會面(禁止進入宿舍與教室)。$$,
  $$访客(结业生、校外人士、其他校区学生)可于周五19:00~20:00及周六、周日、假日来访。来访前请先向主办公室申请许可。只能在1楼咖啡厅会面(禁止进入宿舍和教室)。$$,
  $$Khách (học viên đã tốt nghiệp, người ngoài, học viên cơ sở khác) có thể đến vào thứ Sáu 19:00–20:00, thứ Bảy, Chủ nhật và ngày lễ. Hãy xin phép văn phòng chính trước khi đến. Chỉ được gặp ở quán cà phê tầng 1 (không vào ký túc xá, lớp học).$$,
  $$Посетители (выпускники, гости, студенты другого кампуса) могут приходить в пятницу с 19:00 до 20:00, а также в субботу, воскресенье и праздники. Заранее получите разрешение в главном офисе. Встречи — только в кафе на 1-м этаже (в общежитие и классы нельзя).$$,
  $$Las visitas (graduados, personas de fuera, estudiantes de otro campus) pueden venir el viernes de 19:00 a 20:00 y los sábados, domingos y festivos. Pide permiso en la oficina principal antes de la visita. Solo se permiten en la cafetería del 1.er piso (no en residencias ni aulas).$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can friends or graduates visit me on campus?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How do I apply for a stay-out or trip?',
  $$You must apply before every stay-out or trip (no one can apply for you).
- Weekend / holiday stay-out: apply in the app (Stay-out permission) or at Office Table 7 before 5:00 PM on Friday (or the day before the holiday).
- Weekday stay-out: Office Table 7, 9:00 AM–6:00 PM. One form = one night.
- 2 nights or more: talk to the senior manager first and get approval.
Staying out without permission is a warning.$$,
  'stay out overnight sleep outside trip travel weekend permission table 7 외박 여행 외박신청 주말 허가 7번 테이블 外泊 旅行 外宿 旅游 ngủ ngoài du lịch ночёвка поездка dormir fuera viaje',
  220,
  $$외박·여행 전에는 반드시 신청해야 합니다(대리 작성 불가).
- 주말·공휴일 외박: 금요일(공휴일 전날) 17:00 전까지 앱의 [외박 신청서] 또는 오피스 7번 테이블에서 신청
- 평일 외박: 오피스 7번 테이블, 09:00~18:00 (신청서 1장 = 1박)
- 2박 이상: 선임매니저와 상담 후 승인 필요
신청 없이 외박하면 경고가 부여됩니다.$$,
  $$外泊・旅行の前には必ず申請してください(代理申請不可)。
- 週末・祝日の外泊:金曜(祝日の前日)17:00までにアプリの[外泊申請]またはオフィス7番テーブルで申請
- 平日の外泊:オフィス7番テーブル、09:00〜18:00(申請書1枚=1泊)
- 2泊以上:シニアマネージャーと相談し承認が必要
申請なしの外泊は警告になります。$$,
  $$外宿或旅行前一定要申請(不可代填)。
- 週末/假日外宿:週五(假日前一天)17:00前在App的[外宿申請]或辦公室7號桌申請
- 平日外宿:辦公室7號桌，09:00~18:00(一張申請書=一晚)
- 兩晚以上:須先與資深經理面談並取得核准
未申請就外宿會被警告。$$,
  $$外宿或旅行前一定要申请(不可代填)。
- 周末/假日外宿:周五(假日前一天)17:00前在App的[外宿申请]或办公室7号桌申请
- 平日外宿:办公室7号桌，09:00~18:00(一张申请书=一晚)
- 两晚以上:须先与资深经理面谈并获得批准
未申请就外宿会被警告。$$,
  $$Phải đăng ký trước mỗi lần ngủ ngoài hoặc du lịch (không ai được đăng ký thay).
- Cuối tuần / ngày lễ: đăng ký trong ứng dụng (Xin ngủ ngoài) hoặc tại bàn số 7 văn phòng trước 17:00 thứ Sáu (hoặc ngày trước ngày lễ).
- Ngày thường: bàn số 7 văn phòng, 9:00–18:00. Một đơn = một đêm.
- Từ 2 đêm trở lên: gặp quản lý cấp cao và được duyệt trước.
Ngủ ngoài không xin phép sẽ bị cảnh cáo.$$,
  $$Перед каждой ночёвкой вне кампуса или поездкой нужно подать заявку (за вас её подать нельзя).
- Выходные / праздники: в приложении (Ночёвка вне кампуса) или у стола 7 в офисе до 17:00 пятницы (или дня перед праздником).
- Будни: стол 7 в офисе, 9:00–18:00. Одна заявка = одна ночь.
- 2 ночи и больше: сначала поговорите со старшим менеджером и получите одобрение.
Ночёвка без разрешения — предупреждение.$$,
  $$Debes solicitarlo antes de cada noche fuera o viaje (nadie puede hacerlo por ti).
- Fin de semana / festivo: en la app (Permiso para dormir fuera) o en la Mesa 7 de la oficina antes de las 17:00 del viernes (o del día anterior al festivo).
- Entre semana: Mesa 7 de la oficina, 9:00–18:00. Un formulario = una noche.
- 2 noches o más: habla antes con el gerente principal y obtén su aprobación.
Dormir fuera sin permiso supone una advertencia.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I apply for a stay-out or trip?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'What are the cafeteria (meal) hours?',
  $$Cafeteria hours (Monday–Saturday): breakfast 7:45–9:00, lunch 11:45–13:00, dinner 17:45–19:00. Sunday: brunch 10:30–13:00.$$,
  'meal food cafeteria breakfast lunch dinner brunch time hours 식당 식사 밥 조식 중식 석식 아침 점심 저녁 브런치 食堂 食事 朝食 昼食 夕食 餐廳 用餐 早餐 午餐 晚餐 餐厅 bữa ăn nhà ăn столовая еда comedor comida',
  230,
  $$식당 시간(월~토): 조식 07:45~09:00 / 중식 11:45~13:00 / 석식 17:45~19:00. 일요일은 브런치 10:30~13:00입니다.$$,
  $$食堂の時間(月〜土):朝食 07:45〜09:00 / 昼食 11:45〜13:00 / 夕食 17:45〜19:00。日曜日はブランチ 10:30〜13:00です。$$,
  $$餐廳時間(週一~週六):早餐 07:45~09:00 / 午餐 11:45~13:00 / 晚餐 17:45~19:00。週日為早午餐 10:30~13:00。$$,
  $$餐厅时间(周一~周六):早餐 07:45~09:00 / 午餐 11:45~13:00 / 晚餐 17:45~19:00。周日为早午餐 10:30~13:00。$$,
  $$Giờ nhà ăn (thứ Hai–thứ Bảy): sáng 7:45–9:00, trưa 11:45–13:00, tối 17:45–19:00. Chủ nhật: bữa brunch 10:30–13:00.$$,
  $$Столовая (пн–сб): завтрак 7:45–9:00, обед 11:45–13:00, ужин 17:45–19:00. Воскресенье: бранч 10:30–13:00.$$,
  $$Horario del comedor (lunes a sábado): desayuno 7:45–9:00, almuerzo 11:45–13:00, cena 17:45–19:00. Domingo: brunch 10:30–13:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What are the cafeteria (meal) hours?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'What are the gym hours?',
  $$Gym hours, every day: Capital 5:00 AM–12:00 midnight, Encanto 6:00 AM–10:00 PM.$$,
  'gym fitness workout exercise hours 헬스장 헬스 운동 짐 ジム 運動 健身房 健身 phòng gym тренажёрный зал спортзал gimnasio',
  240,
  $$헬스장 이용 시간(매일): 캐피탈 05:00~24:00, 엔칸토 06:00~22:00$$,
  $$ジムの利用時間(毎日):キャピタル 05:00〜24:00、エンカント 06:00〜22:00$$,
  $$健身房開放時間(每天):Capital 05:00~24:00，Encanto 06:00~22:00$$,
  $$健身房开放时间(每天):Capital 05:00~24:00，Encanto 06:00~22:00$$,
  $$Giờ phòng gym (mỗi ngày): Capital 5:00–24:00, Encanto 6:00–22:00.$$,
  $$Тренажёрный зал, ежедневно: Capital 5:00–24:00, Encanto 6:00–22:00.$$,
  $$Horario del gimnasio, todos los días: Capital 5:00–24:00, Encanto 6:00–22:00.$$
where not exists (select 1 from public.campus_bot_faq where question = 'What are the gym hours?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select 'Capital', 'What is on each floor of the Capital campus?',
  $$Capital campus floors:
1F cafeteria, laundry, coffee shop, Pusan Mart, Busy Bee
2F 1:1 and group classrooms (blocks A & B), main office, theater, Halls 1–3
3F male dorm
4F male/female dorm, family dorm
5F female dorm, family dorm
6F classrooms (blocks C & D), IELTS/TOEIC/TOEFL test center, study lounge, gym, table tennis, billiards$$,
  'floor building where facilities map office theater classroom dorm study lounge 층 층별 시설 위치 어디 강의실 극장 오피스 기숙사 스터디라운지 階 施設 樓層 设施 楼层 tầng этаж piso planta',
  250,
  $$캐피탈 캠퍼스 층별 안내:
1층 식당, 세탁 서비스, 커피숍, 부산마트, Busy Bee
2층 1:1 및 그룹 강의실(블록 A&B), 메인 오피스, 극장, Hall 1/2/3
3층 남학생 기숙사
4층 남학생/여학생 기숙사, 가족 기숙사
5층 여학생 기숙사, 가족 기숙사
6층 강의실(블록 C&D), IELTS/TOEIC/TOEFL 공인시험장, 스터디 라운지, 헬스장, 탁구장, 당구장$$,
  $$キャピタルキャンパスのフロア案内:
1階 食堂、ランドリー、コーヒーショップ、釜山マート、Busy Bee
2階 1:1・グループ教室(ブロックA&B)、メインオフィス、シアター、Hall 1/2/3
3階 男子寮
4階 男子・女子寮、家族寮
5階 女子寮、家族寮
6階 教室(ブロックC&D)、IELTS/TOEIC/TOEFL公式試験会場、自習ラウンジ、ジム、卓球場、ビリヤード$$,
  $$Capital 校區樓層介紹:
1樓 餐廳、洗衣服務、咖啡店、釜山超市、Busy Bee
2樓 1:1及團體教室(A&B區)、主辦公室、劇場、Hall 1/2/3
3樓 男生宿舍
4樓 男/女生宿舍、家庭宿舍
5樓 女生宿舍、家庭宿舍
6樓 教室(C&D區)、IELTS/TOEIC/TOEFL 官方考場、自習室、健身房、桌球室、撞球室$$,
  $$Capital 校区楼层介绍:
1楼 餐厅、洗衣服务、咖啡店、釜山超市、Busy Bee
2楼 1:1及小组教室(A&B区)、主办公室、剧场、Hall 1/2/3
3楼 男生宿舍
4楼 男/女生宿舍、家庭宿舍
5楼 女生宿舍、家庭宿舍
6楼 教室(C&D区)、IELTS/TOEIC/TOEFL 官方考场、自习室、健身房、乒乓球室、台球室$$,
  $$Các tầng của cơ sở Capital:
Tầng 1 nhà ăn, giặt ủi, quán cà phê, Pusan Mart, Busy Bee
Tầng 2 lớp 1:1 và lớp nhóm (khu A & B), văn phòng chính, hội trường, Hall 1–3
Tầng 3 ký túc xá nam
Tầng 4 ký túc xá nam/nữ, ký túc xá gia đình
Tầng 5 ký túc xá nữ, ký túc xá gia đình
Tầng 6 lớp học (khu C & D), phòng thi IELTS/TOEIC/TOEFL, phòng tự học, phòng gym, bóng bàn, bi-a$$,
  $$Этажи кампуса Capital:
1 этаж: столовая, прачечная, кофейня, Pusan Mart, Busy Bee
2 этаж: классы 1:1 и групповые (блоки A и B), главный офис, театр, залы 1–3
3 этаж: мужское общежитие
4 этаж: мужское/женское общежитие, семейное общежитие
5 этаж: женское общежитие, семейное общежитие
6 этаж: классы (блоки C и D), центр официальных экзаменов IELTS/TOEIC/TOEFL, зона самоподготовки, спортзал, настольный теннис, бильярд$$,
  $$Pisos del campus Capital:
1.º comedor, lavandería, cafetería, Pusan Mart, Busy Bee
2.º aulas 1:1 y de grupo (bloques A y B), oficina principal, teatro, Halls 1–3
3.º residencia masculina
4.º residencia masculina/femenina, residencia familiar
5.º residencia femenina, residencia familiar
6.º aulas (bloques C y D), centro de exámenes IELTS/TOEIC/TOEFL, sala de estudio, gimnasio, tenis de mesa, billar$$
where not exists (select 1 from public.campus_bot_faq where question = 'What is on each floor of the Capital campus?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select 'Capital', 'Where can I use Wi-Fi?',
  $$Wi-Fi zones at Capital: the 1st-floor cafe, the whole 2nd floor, and on the 6th floor the self-study room and the gym.$$,
  'wifi wi-fi internet network connection 와이파이 인터넷 ワイファイ インターネット 網路 网络 无线 mạng интернет вайфай internet',
  260,
  $$캐피탈 캠퍼스 와이파이 구역: 1층 카페, 2층 전체, 6층 자습실(Self Study Room)과 헬스장$$,
  $$キャピタルのWi-Fiエリア:1階カフェ、2階全体、6階の自習室とジム$$,
  $$Capital 校區 Wi-Fi 區域:1樓咖啡廳、2樓全區、6樓自習室與健身房$$,
  $$Capital 校区 Wi-Fi 区域:1楼咖啡厅、2楼全区、6楼自习室和健身房$$,
  $$Khu vực có Wi-Fi ở Capital: quán cà phê tầng 1, toàn bộ tầng 2, phòng tự học và phòng gym tầng 6.$$,
  $$Wi-Fi в Capital: кафе на 1-м этаже, весь 2-й этаж, а на 6-м этаже — комната самоподготовки и спортзал.$$,
  $$Zonas Wi-Fi en Capital: la cafetería del 1.er piso, todo el 2.º piso y, en el 6.º piso, la sala de estudio y el gimnasio.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Where can I use Wi-Fi?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How does the laundry service work?',
  $$Laundry: drop off and pick up at the Laundry Service on the 1st floor, every day 9:00 AM–9:00 PM. Don't send expensive clothes, and check your laundry when you pick it up. If something is very dirty, tell the staff first. If the laundry has to close for some reason, it will be announced in advance.$$,
  'laundry wash clothes washing 세탁 빨래 세탁물 런드리 洗濯 ランドリー 洗衣 giặt ủi giặt đồ прачечная стирка lavandería ropa',
  270,
  $$세탁: 1층 Laundry Service에서 맡기고 찾습니다(매일 09:00~21:00). 고가의 옷은 맡기지 말고, 찾을 때 바로 확인하세요. 오염이 심한 세탁물은 직원에게 미리 알려 주세요. 사정으로 문을 닫는 경우에는 사전에 공지합니다.$$,
  $$洗濯:1階のLaundry Serviceで預け・受け取り(毎日09:00〜21:00)。高価な衣類は預けず、受け取り時にその場で確認してください。汚れがひどいものは事前にスタッフへ伝えてください。都合により休業する場合は事前にお知らせします。$$,
  $$洗衣:在1樓 Laundry Service 送洗和領取(每天09:00~21:00)。請勿送洗高價衣物，領取時請當場確認。嚴重髒污的衣物請先告知員工。若因故暫停營業，會事先公告。$$,
  $$洗衣:在1楼 Laundry Service 送洗和领取(每天09:00~21:00)。请勿送洗高价衣物，领取时请当场确认。严重脏污的衣物请先告知员工。若因故暂停营业，会提前公告。$$,
  $$Giặt ủi: gửi và nhận tại Laundry Service tầng 1, mỗi ngày 9:00–21:00. Không gửi đồ đắt tiền và kiểm tra ngay khi nhận. Đồ quá bẩn hãy báo trước cho nhân viên. Nếu phải đóng cửa vì lý do nào đó, sẽ thông báo trước.$$,
  $$Прачечная: сдавайте и забирайте вещи в Laundry Service на 1-м этаже, ежедневно 9:00–21:00. Не сдавайте дорогую одежду и проверяйте вещи сразу при получении. О сильно загрязнённых вещах заранее скажите сотрудникам. Если прачечная по какой-то причине закроется, об этом сообщат заранее.$$,
  $$Lavandería: entrega y recoge tu ropa en el Laundry Service del 1.er piso, todos los días de 9:00 a 21:00. No envíes ropa cara y revísala al recogerla. Si algo está muy sucio, avisa antes al personal. Si la lavandería tiene que cerrar por algún motivo, se avisará con antelación.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How does the laundry service work?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How do I ask for a room repair?',
  $$Room repair: fill in the request form in front of Office 6. Write the time you want the visit (9:00 AM–8:00 PM). With your consent, staff can come in with the repair worker even when you are out.$$,
  'repair fix broken aircon air conditioner light water toilet shower maintenance 수리 고장 에어컨 전등 물 화장실 샤워 시설 修理 故障 エアコン 維修 维修 冷气 空调 sửa chữa hỏng ремонт сломалось кондиционер reparación avería',
  280,
  $$방 시설 수리 요청: 오피스 6번 앞에 있는 요청 폼을 작성하세요. 원하는 방문 시간(09:00~20:00)을 꼭 적어 주세요. 학생이 동의하면 방에 없을 때도 직원이 수리기사와 함께 방문해 수리할 수 있습니다.$$,
  $$部屋の修理依頼:オフィス6番の前にある依頼フォームに記入してください。希望の訪問時間(09:00〜20:00)を必ず書いてください。同意があれば、不在時でもスタッフが修理担当者と一緒に入室して修理できます。$$,
  $$房間維修申請:請填寫辦公室6號前的申請表，並寫上希望的到訪時間(09:00~20:00)。經你同意後，即使你不在房間，員工也可陪同維修人員進房維修。$$,
  $$房间维修申请:请填写办公室6号前的申请表，并写上希望的上门时间(09:00~20:00)。经你同意后，即使你不在房间，员工也可陪同维修人员进房维修。$$,
  $$Sửa chữa phòng: điền phiếu yêu cầu đặt trước văn phòng số 6. Ghi rõ giờ muốn được đến (9:00–20:00). Nếu bạn đồng ý, nhân viên có thể cùng thợ vào sửa cả khi bạn không có trong phòng.$$,
  $$Ремонт в комнате: заполните форму заявки у офиса 6. Укажите удобное время визита (9:00–20:00). С вашего согласия сотрудник может зайти с мастером, даже если вас нет в комнате.$$,
  $$Reparaciones en la habitación: rellena el formulario de solicitud que está delante de la Oficina 6. Indica la hora que prefieres para la visita (9:00–20:00). Con tu consentimiento, el personal puede entrar con el técnico aunque no estés.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I ask for a room repair?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How much does it cost to replace a room key or e-money card?',
  $$Replacement fees: room key ₱300, e-money card ₱200. Ask at the main office. If you left your key inside your room, ask the main office or the guard. If you lose your e-money card, freeze it in the app right away, then get a new card at the office.$$,
  'key room key lost replace reissue card e-money fee cost 열쇠 방키 키 분실 재발급 비용 이머니카드 鍵 紛失 再発行 鑰匙 遺失 补发 钥匙 丢失 chìa khóa mất làm lại ключ потерял замена llave perdida reposición',
  290,
  $$재발급 비용: 방 열쇠 분실 300페소, 이머니 카드 200페소. 메인 오피스에서 신청하세요. 열쇠를 방에 두고 나왔다면 메인 오피스나 가드에게 문의하세요. 이머니 카드를 잃어버렸다면 바로 앱에서 카드를 정지한 뒤 오피스에서 새 카드를 받으세요.$$,
  $$再発行費用:部屋の鍵 300ペソ、E-moneyカード 200ペソ。メインオフィスで申請してください。鍵を部屋に置いたまま出てしまった場合は、メインオフィスかガードに連絡してください。E-moneyカードをなくしたら、すぐアプリでカードを停止し、オフィスで新しいカードを受け取ってください。$$,
  $$補發費用:房間鑰匙 300披索，E-money 卡 200披索。請到主辦公室申請。鑰匙忘在房內時，請聯絡主辦公室或警衛。E-money 卡遺失時，請先在App凍結卡片，再到辦公室領新卡。$$,
  $$补办费用:房间钥匙 300比索，E-money 卡 200比索。请到主办公室申请。钥匙忘在房内时，请联系主办公室或警卫。E-money 卡丢失时，请先在App冻结卡片，再到办公室领新卡。$$,
  $$Phí làm lại: chìa khóa phòng ₱300, thẻ e-money ₱200. Đăng ký tại văn phòng chính. Nếu để quên chìa khóa trong phòng, hãy báo văn phòng chính hoặc bảo vệ. Mất thẻ e-money: khóa thẻ ngay trong ứng dụng rồi đến văn phòng nhận thẻ mới.$$,
  $$Стоимость замены: ключ от комнаты ₱300, карта e-money ₱200. Обращайтесь в главный офис. Если ключ остался в комнате, обратитесь в главный офис или к охране. Если потеряли карту e-money, сразу заблокируйте её в приложении и получите новую в офисе.$$,
  $$Reposición: llave de la habitación ₱300, tarjeta e-money ₱200. Solicítalo en la oficina principal. Si dejaste la llave dentro de la habitación, avisa a la oficina principal o al guardia. Si pierdes la tarjeta e-money, congélala enseguida en la app y recoge una nueva en la oficina.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How much does it cost to replace a room key or e-money card?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How do Saturday activities work?',
  $$There is an activity every Saturday. Sign up and pay by 5:00 PM on Friday. The place changes every week; see the life board and the notices in the elevators. SMEAG is not responsible for accidents during activities or trips outside the campus.$$,
  'activity activities saturday weekend tour outing sign up join 액티비티 토요일 주말 투어 신청 アクティビティ 土曜日 活動 週六 周六 hoạt động thứ bảy активности суббота actividades sábado',
  300,
  $$매주 토요일 액티비티가 진행됩니다. 금요일 오후 5시 전까지 신청과 결제를 해야 합니다. 장소는 매주 바뀌며 생활 게시판과 엘리베이터 공지에서 확인할 수 있습니다. 교육센터 외부 액티비티·여행 중 사고에 대해서는 교육센터가 책임지지 않습니다.$$,
  $$毎週土曜日にアクティビティがあります。金曜17:00までに申し込みと支払いをしてください。場所は毎週変わり、生活掲示板とエレベーターの掲示で確認できます。キャンパス外のアクティビティ・旅行中の事故について、学校は責任を負いません。$$,
  $$每週六有活動。請在週五下午5點前報名並付款。地點每週不同，請查看生活公告欄和電梯內的公告。校外活動或旅行中發生的事故，學校不負責任。$$,
  $$每周六有活动。请在周五下午5点前报名并付款。地点每周不同，请查看生活公告栏和电梯内的公告。校外活动或旅行中发生的事故，学校不负责任。$$,
  $$Mỗi thứ Bảy có hoạt động. Đăng ký và thanh toán trước 17:00 thứ Sáu. Địa điểm thay đổi hằng tuần, xem bảng tin sinh hoạt và thông báo trong thang máy. Trường không chịu trách nhiệm về tai nạn khi tham gia hoạt động hoặc du lịch bên ngoài.$$,
  $$Каждую субботу проходит активность. Запишитесь и оплатите до 17:00 пятницы. Место меняется каждую неделю — смотрите доску объявлений и объявления в лифтах. SMEAG не несёт ответственности за происшествия во время мероприятий и поездок вне кампуса.$$,
  $$Cada sábado hay una actividad. Inscríbete y paga antes de las 17:00 del viernes. El lugar cambia cada semana; consulta el tablón de vida estudiantil y los avisos de los ascensores. SMEAG no se hace responsable de accidentes en actividades o viajes fuera del campus.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do Saturday activities work?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Can I change my room?',
  $$Room change inside your campus: apply by Wednesday each week, in the app (Room change) or with the admin manager. Each change costs ₱500.$$,
  'room change move another room roommate 방 이동 방변경 룸메이트 호실 部屋 変更 移動 換房 换房 đổi phòng смена комнаты cambio de habitación',
  310,
  $$캠퍼스 내 방 이동: 매주 수요일까지 앱의 [방 이동] 또는 행정매니저에게 신청하세요. 이동할 때마다 500페소가 부과됩니다.$$,
  $$キャンパス内の部屋移動:毎週水曜日までにアプリの[部屋移動]または管理マネージャーに申請してください。移動ごとに500ペソかかります。$$,
  $$校區內換房:每週三前透過App的[換房]或向行政經理申請。每次換房收費500披索。$$,
  $$校区内换房:每周三前通过App的[换房]或向行政经理申请。每次换房收费500比索。$$,
  $$Đổi phòng trong cơ sở: đăng ký trước thứ Tư hằng tuần trong ứng dụng (Đổi phòng) hoặc với quản lý hành chính. Mỗi lần đổi mất ₱500.$$,
  $$Смена комнаты в своём кампусе: подайте заявку до среды в приложении (Смена комнаты) или у административного менеджера. Каждая смена стоит ₱500.$$,
  $$Cambio de habitación dentro de tu campus: solicítalo antes del miércoles de cada semana en la app (Cambio de habitación) o con el gerente administrativo. Cada cambio cuesta ₱500.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I change my room?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'What is the schedule for my first days (new students)?',
  $$First days at SMEAG
Arrival day: airport pick-up → campus → welcome kit (room key, schedule, temporary ID) → rest.
Day 1 (Monday): 7:45 breakfast; 8:30–12:00 level test (bring your passport, a pen, the Student Information sheet and a 5×5 cm photo); 12:00 meet your SA teacher at the theater; 13:00–15:00 orientation; from 15:30 Ayala Mall tour (money exchange, photos, SIM card), then free time. Under-18s come back with the manager; adults must be back by 11:00 PM.
Day 2 (Tuesday): 8:00 get your level test result and timetable from your SA teacher (theater); classes start 8:40; pay the local fees in full at Main Office Table 2 by 5:00 PM.$$,
  'new student first day arrival orientation level test schedule ayala tour 신입생 첫날 도착 오리엔테이션 레벨테스트 일정 아얄라 新入生 初日 オリエンテーション レベルテスト 新生 第一天 入學 入学 新生 học viên mới ngày đầu kiểm tra trình độ новый студент первый день ориентация estudiante nuevo primer día orientación',
  320,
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
where not exists (select 1 from public.campus_bot_faq where question = 'What is the schedule for my first days (new students)?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How much are the local fees (SSP, visa, deposit)?',
  $$Local fees 2027 (paid in full on day 2 at Main Office Table 2)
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
Fees can change with immigration rules.$$,
  'local fee fees ssp visa i-card icard deposit utilities airport pickup total cost price how much 현지납부비 현지비용 로컬피 비자 보증금 공과금 합계 비용 얼마 現地費用 ビザ 保証金 當地費用 当地费用 簽證 签证 押金 phí địa phương thị thực tiền cọc местные сборы виза депозит tasas locales visado depósito',
  330,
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
이민국 상황에 따라 변경될 수 있습니다.$$,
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
入国管理局の状況により変わることがあります。$$,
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
費用可能依移民局規定變動。$$,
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
费用可能根据移民局规定变动。$$,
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
Phí có thể thay đổi theo quy định của cục di trú.$$,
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
Суммы могут меняться по правилам иммиграционной службы.$$,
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
Las tasas pueden cambiar según las normas de inmigración.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How much are the local fees (SSP, visa, deposit)?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How are electricity and water charged?',
  $$Electricity & water: ₱2,400 every 4 weeks, paid with your local fees. If you use more, the excess is charged (electricity ₱20 per kWh, water ₱10 per day). If you use less, there is no refund. At checkout you get a final bill; pay it by its due date (₱10 per day penalty if late). You can ask for a detailed breakdown.$$,
  'electricity water bill utility charge power kwh 전기 수도 전기세 수도세 요금 공과금 전기요금 電気 水道 電気代 電費 电费 水費 水费 tiền điện tiền nước электричество вода счёт electricidad agua factura',
  340,
  $$전기·수도: 4주마다 2,400페소를 현지 납부비와 함께 냅니다. 더 많이 쓰면 초과분이 부과되고(전기 1kWh당 20페소, 수도 1일 10페소), 덜 사용해도 환불은 없습니다. 퇴실 시 정산 고지서가 나오며 만기일 전까지 납부해야 합니다(늦으면 1일 10페소 페널티). 요청하면 세부 내역을 확인할 수 있습니다.$$,
  $$電気・水道:4週ごとに2,400ペソを現地費用と一緒に支払います。多く使うと超過分が請求され(電気1kWhあたり20ペソ、水道1日10ペソ)、少なく使っても返金はありません。退寮時に精算書が出るので期限までに支払ってください(遅れると1日10ペソのペナルティ)。希望すれば明細を確認できます。$$,
  $$水電費:每4週2,400披索，與當地費用一起繳。用量超過會加收(電費每度20披索，水費每天10披索)，用得少也不退費。退宿時會發結算單，請在到期日前繳清(逾期每天罰10披索)。可申請查看明細。$$,
  $$水电费:每4周2,400比索，与当地费用一起缴。用量超过会加收(电费每度20比索，水费每天10比索)，用得少也不退费。退宿时会发结算单，请在到期日前缴清(逾期每天罚10比索)。可申请查看明细。$$,
  $$Điện & nước: ₱2,400 mỗi 4 tuần, nộp cùng phí địa phương. Dùng nhiều hơn thì trả thêm phần vượt (điện ₱20/kWh, nước ₱10/ngày). Dùng ít hơn cũng không được hoàn tiền. Khi trả phòng sẽ có hóa đơn quyết toán, hãy trả trước hạn (trễ phạt ₱10/ngày). Có thể yêu cầu xem chi tiết.$$,
  $$Электричество и вода: ₱2,400 каждые 4 недели вместе с местными сборами. Если расход больше, доплачивается превышение (электричество ₱20 за кВт·ч, вода ₱10 в день). Если меньше — деньги не возвращаются. При выезде выдаётся итоговый счёт; оплатите его до срока (штраф ₱10 в день за просрочку). Детализацию можно запросить.$$,
  $$Luz y agua: ₱2,400 cada 4 semanas, junto con las tasas locales. Si consumes más, se cobra el exceso (luz ₱20 por kWh, agua ₱10 por día). Si consumes menos, no hay reembolso. Al salir recibes una factura final; págala antes de su vencimiento (₱10 de recargo por día de retraso). Puedes pedir el desglose.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How are electricity and water charged?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How do visa extension, ACR I-card and ECC work?',
  $$Visa & immigration (fees follow the Bureau of Immigration and can change)
- Visa extension: your visa must be extended every month, and SMEAG does it for you. At the first extension, pay for all extensions up to your return date, in pesos only. Fees already paid to immigration are not refunded if you leave early. Travelling outside the Philippines? Tell the visa staff at least 2 weeks before your extension.
- ACR I-card: issued at your 2nd visa extension, ₱4,500 (pesos only).
- ECC: needed if you stayed 6 months or more; processed 3 weeks before you leave. Bring four 2×2 photos and ₱1,000. You must go to immigration yourself (fingerprints; wear neat clothes).
- Annual fee: foreigners who entered between January and October pay ₱810 between January and March of the next year.
- SSP: valid for your registered period only (max 6 months). A new school needs a new SSP.
You may also handle immigration yourself, but then you are responsible for it.$$,
  'visa extension extend acr i-card icard ecc immigration ssp annual fee 비자 비자연장 연장 아이카드 이민국 연회비 ビザ 延長 入国管理局 簽證 签证 延簽 延签 移民局 gia hạn visa thị thực di trú виза продление иммиграция visado extensión inmigración',
  350,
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

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Who keeps my passport?',
  $$SMEAG keeps your passport (to prevent loss and for visa extensions) and gives it back 2–3 days before you leave, together with your deposit. You may keep it yourself, but you must bring it to the office in time for each visa extension (there is no reminder). If you are leaving the Philippines (even for a trip), tell the admin manager and the visa staff your exact date at least 2 weeks before.$$,
  'passport keep return safe 여권 보관 반환 パスポート 保管 護照 护照 保管 hộ chiếu паспорт pasaporte',
  360,
  $$여권은 분실 방지와 비자 연장을 위해 교육센터에서 일괄 보관하고, 출국 2~3일 전에 보증금과 함께 돌려드립니다. 본인이 보관해도 되지만, 비자 연장 시기에 맞춰 직접 사무실에 제출해야 합니다(별도 통보 없음). 필리핀을 떠날 예정이면(여행 포함) 최소 2주 전에 정확한 출국일과 일정을 행정매니저와 비자 담당 직원에게 알려 주세요.$$,
  $$パスポートは紛失防止とビザ延長のため学校でまとめて保管し、出国2〜3日前に保証金と一緒にお返しします。自分で保管してもかまいませんが、ビザ延長の時期に合わせて自分でオフィスへ提出してください(通知はありません)。フィリピンを出る予定がある場合(旅行を含む)は、少なくとも2週間前に正確な出国日と日程を管理マネージャーとビザ担当者に伝えてください。$$,
  $$為防止遺失並辦理延簽，護照由學校統一保管，出境前2~3天連同押金一起歸還。也可以自己保管，但須配合延簽時間自行交到辦公室(不另行通知)。若要離開菲律賓(包括旅行)，請至少2週前把準確的出境日期與行程告知行政經理和簽證負責人。$$,
  $$为防止丢失并办理延签，护照由学校统一保管，出境前2~3天连同押金一起归还。也可以自己保管，但须配合延签时间自行交到办公室(不另行通知)。如果要离开菲律宾(包括旅行)，请至少2周前把准确的出境日期和行程告知行政经理和签证负责人。$$,
  $$Trường giữ hộ chiếu của bạn (để tránh mất và để gia hạn visa) và trả lại 2–3 ngày trước khi bạn rời đi, cùng với tiền cọc. Bạn có thể tự giữ, nhưng phải tự mang đến văn phòng đúng lúc gia hạn visa (không có nhắc nhở). Nếu rời Philippines (kể cả đi du lịch), hãy báo ngày chính xác cho quản lý hành chính và nhân viên visa ít nhất 2 tuần trước.$$,
  $$SMEAG хранит ваш паспорт (чтобы он не потерялся и для продления визы) и возвращает его за 2–3 дня до отъезда вместе с депозитом. Можно хранить самому, но к каждому продлению визы нужно вовремя принести его в офис (напоминаний нет). Если уезжаете из Филиппин (даже в поездку), сообщите точную дату административному менеджеру и сотруднику по визам минимум за 2 недели.$$,
  $$SMEAG guarda tu pasaporte (para evitar pérdidas y para las extensiones del visado) y te lo devuelve 2–3 días antes de irte, junto con el depósito. Puedes guardarlo tú, pero debes llevarlo a la oficina a tiempo para cada extensión (no hay recordatorio). Si vas a salir de Filipinas (aunque sea de viaje), di tu fecha exacta al gerente administrativo y al encargado de visados al menos 2 semanas antes.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Who keeps my passport?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'How do I extend my course?',
  $$To extend: apply 4 weeks before your course ends and pay 2 weeks before it ends. If it isn't paid 2 weeks before the end, the extension is cancelled automatically.$$,
  'extend extension longer stay more weeks 연장 연장신청 기간 연장 延長 延長申請 延長 延长 续课 gia hạn khóa học продлить продление ampliar extensión',
  370,
  $$연장 신청: 수업 종료 4주 전에 신청하고 종료 2주 전까지 입금해야 합니다. 종료 2주 전까지 입금되지 않으면 자동 취소됩니다.$$,
  $$延長:コース終了の4週間前に申請し、終了2週間前までに入金してください。終了2週間前までに入金がない場合は自動キャンセルになります。$$,
  $$延長:請在課程結束前4週申請，並在結束前2週付款。結束前2週仍未付款，會自動取消。$$,
  $$延长:请在课程结束前4周申请，并在结束前2周付款。结束前2周仍未付款，会自动取消。$$,
  $$Gia hạn: đăng ký 4 tuần trước khi khóa học kết thúc và thanh toán 2 tuần trước khi kết thúc. Nếu chưa thanh toán trước 2 tuần, việc gia hạn sẽ tự động bị hủy.$$,
  $$Продление: подайте заявку за 4 недели до окончания курса и оплатите за 2 недели до окончания. Если оплаты нет за 2 недели до конца, продление автоматически отменяется.$$,
  $$Para ampliar: solicítalo 4 semanas antes de que termine tu curso y paga 2 semanas antes del final. Si no está pagado 2 semanas antes, la ampliación se cancela automáticamente.$$
where not exists (select 1 from public.campus_bot_faq where question = 'How do I extend my course?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'Can I hold (pause) my course?',
  $$Holding (pausing) your course is possible for 4 weeks or more. The remaining period minus 2 weeks is kept for you. You must come back within 6 months; if you cancel instead, the refund rules apply.$$,
  'hold holding pause break stop come back later 홀딩 수업홀딩 중단 휴학 잠시 ホールディング 休止 中断 暫停 暂停 保留 tạm dừng bảo lưu пауза заморозить pausa congelar',
  380,
  $$수업 홀딩은 4주 이상일 때 가능합니다. 잔여 기간에서 2주를 제외한 나머지가 보장됩니다. 6개월 이내에 다시 입교해야 하며, 취소를 원하면 환불 규정에 따라 환불합니다.$$,
  $$授業のホールディング(休止)は4週間以上から可能です。残り期間から2週間を除いた分が保証されます。6か月以内に再入学する必要があり、キャンセルする場合は返金規定に従います。$$,
  $$課程保留(暫停)須4週以上。保留剩餘期間扣除2週後的部分。須在6個月內回校；若要取消，則依退費規定辦理。$$,
  $$课程保留(暂停)须4周以上。保留剩余期间扣除2周后的部分。须在6个月内回校；如要取消，则按退费规定办理。$$,
  $$Bảo lưu (tạm dừng) khóa học: được khi từ 4 tuần trở lên. Thời gian còn lại trừ 2 tuần sẽ được giữ cho bạn. Phải quay lại trong vòng 6 tháng; nếu hủy thì áp dụng quy định hoàn tiền.$$,
  $$Заморозить курс можно на 4 недели и больше. За вами сохраняется оставшийся срок минус 2 недели. Вернуться нужно в течение 6 месяцев; если вместо этого отменяете — действуют правила возврата.$$,
  $$Puedes congelar (pausar) tu curso por 4 semanas o más. Se te guarda el periodo restante menos 2 semanas. Debes volver en 6 meses; si en cambio cancelas, se aplican las normas de reembolso.$$
where not exists (select 1 from public.campus_bot_faq where question = 'Can I hold (pause) my course?');

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'What are the refund rules?',
  $$Refund rules
- After 50% of the course period has passed: no refund (visa and I-card fees are refunded 100% if not yet filed with immigration).
- Refunds are in 4-week units: 60% of the remaining fees.
- Processed within 30 days through your agency (registration fee and SSP are not refunded).
- If you must cancel because of your own illness or a death in your immediate family: 50% of the remaining weeks, whenever you tell us (doctor's certificate needed).
- Course / room type change: 60% of the difference per week (₱500 change fee each time).$$,
  'refund refunds cancel cancellation money back leave early 환불 환불규정 취소 조기귀국 返金 キャンセル 退費 退费 取消 hoàn tiền hủy возврат денег отмена reembolso cancelación',
  390,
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

insert into public.campus_bot_faq (campus, question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select null, 'What do I need to do on checkout (graduation)?',
  $$Checkout procedure
- Thursday of your last week: you get the checkout notice.
- 3 days before you leave: room inspection with staff.
- Thursday 2:00 PM – Friday 5:00 PM (may change with holidays): go to the main office, pay the electricity & water bill, return your e-money card, and get your passport and deposit back.
- When you leave, return your student ID, room key and ID case to security. Lost e-money card ₱200, lost room key ₱300.
- Go to the airport on your own.
- After checkout you are treated as a graduate and can't enter the campus without the senior manager's permission.$$,
  'checkout check out leaving graduation last week deposit return procedure clearance 퇴실 퇴실절차 졸업 마지막주 보증금 반환 정산 退寮 卒業 保証金 退宿 結業 结业 押金 trả phòng tốt nghiệp tiền cọc выезд выпуск депозит salida graduación depósito',
  400,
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
where not exists (select 1 from public.campus_bot_faq where question = 'What do I need to do on checkout (graduation)?');

-- Lost e-money card: the replacement card costs P200 (was written as P300).
update public.campus_bot_faq set
  answer = replace(answer, '300', '200'),
  answer_ko = replace(answer_ko, '300', '200'), answer_ja = replace(answer_ja, '300', '200'),
  answer_zh = replace(answer_zh, '300', '200'), answer_cn = replace(answer_cn, '300', '200'),
  answer_vi = replace(answer_vi, '300', '200'), answer_ru = replace(answer_ru, '300', '200'),
  answer_es = replace(answer_es, '300', '200')
where question = 'I lost my card. What should I do?';
