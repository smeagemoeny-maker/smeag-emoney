-- SMEAG bot FAQ (백문백답) for SMEAG Encanto students only (campus = 'Encanto').
-- Source: Family Support Program Orientation File in Encanto (ver.03.13.2026).
-- Encanto students see these plus the every-campus 'app' questions; Capital students don't see these.
-- Local fees are copied from the Capital question (same amounts), with Main Office Table 1.
-- Safe to run more than once.

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$What are the curfew hours?$faq$,
  $faq$통금 시간이 언제예요?$faq$,
  $faq$門限は何時ですか?$faq$,
  $faq$門禁時間是幾點?$faq$,
  $faq$门禁时间是几点?$faq$,
  $faq$Giờ giới nghiêm là mấy giờ?$faq$,
  $faq$Когда комендантский час?$faq$,
  $faq$¿Cuál es el horario del toque de queda?$faq$,
  $faq$Curfew is every day from 11:00 PM to 5:00 AM. During curfew you cannot enter or leave the dorm. The clock at the front desk counts. Outside curfew you can go out freely. If your flight home is late at night or early morning, you may leave during curfew.$faq$,
  $faq$통금은 매일 오후 11시부터 오전 5시까지예요. 이 시간에는 기숙사 출입이 안 돼요. 기준은 입구 프론트 데스크 시계예요. 통금 시간이 아니면 자유롭게 외출할 수 있어요. 귀국 항공편이 심야나 새벽이면 통금 시간에도 나갈 수 있어요.$faq$,
  $faq$門限は毎日午後11時から午前5時までです。この時間は寮の出入りができません。基準は入口フロントデスクの時計です。門限外は自由に外出できます。帰国便が深夜・早朝の場合は門限中でも出発できます。$faq$,
  $faq$門禁時間為每天晚上11點到早上5點,這段時間不能進出宿舍,以入口櫃檯的時鐘為準。門禁以外的時間可以自由外出。回國航班在深夜或清晨時,門禁時間也可以出門。$faq$,
  $faq$门禁时间为每天晚上11点到早上5点,这段时间不能进出宿舍,以入口前台的时钟为准。门禁以外的时间可以自由外出。回国航班在深夜或清晨时,门禁时间也可以出门。$faq$,
  $faq$Giờ giới nghiêm là mỗi ngày từ 11 giờ tối đến 5 giờ sáng. Trong thời gian này không được ra vào ký túc xá. Tính theo đồng hồ ở quầy lễ tân. Ngoài giờ giới nghiêm bạn có thể ra ngoài tự do. Nếu chuyến bay về nước vào ban đêm hoặc sáng sớm, bạn được ra ngoài trong giờ giới nghiêm.$faq$,
  $faq$Комендантский час — ежедневно с 23:00 до 5:00. В это время нельзя входить в общежитие и выходить из него. Время считается по часам на ресепшене. В остальное время можно свободно выходить. Если ваш рейс домой поздно ночью или рано утром, выйти во время комендантского часа можно.$faq$,
  $faq$El toque de queda es todos los días de 11:00 PM a 5:00 AM. Durante ese tiempo no puedes entrar ni salir del dormitorio. Cuenta el reloj de la recepción. Fuera de ese horario puedes salir libremente. Si tu vuelo de regreso es de madrugada, puedes salir durante el toque de queda.$faq$,
  $faq$curfew time night go out 통금 통금시간 외출 門限 门禁 門禁 giới nghiêm комендантский час toque de queda$faq$,
  true,
  3110
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are the curfew hours?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$What are the cafeteria hours?$faq$,
  $faq$식당 운영 시간이 어떻게 돼요?$faq$,
  $faq$食堂の営業時間は?$faq$,
  $faq$餐廳營業時間是?$faq$,
  $faq$餐厅营业时间是?$faq$,
  $faq$Nhà ăn mở cửa giờ nào?$faq$,
  $faq$Часы работы столовой?$faq$,
  $faq$¿Cuál es el horario del comedor?$faq$,
  $faq$Monday to Saturday: breakfast 7:45–9:00 AM, lunch 11:45 AM–1:00 PM, dinner 5:45–7:00 PM.
Sunday: brunch 10:30 AM–1:00 PM, dinner 5:45–7:00 PM.
Food and dishes may not be taken out of the cafeteria. Please return your dishes after eating.$faq$,
  $faq$월~토요일: 아침 07:45~09:00, 점심 11:45~13:00, 저녁 17:45~19:00
일요일: 브런치 10:30~13:00, 저녁 17:45~19:00
음식과 식기는 식당 밖으로 가지고 나갈 수 없어요. 식사 후 식기는 꼭 반납해 주세요.$faq$,
  $faq$月〜土曜日:朝食 7:45〜9:00、昼食 11:45〜13:00、夕食 17:45〜19:00
日曜日:ブランチ 10:30〜13:00、夕食 17:45〜19:00
料理や食器は食堂の外に持ち出せません。食後は食器を必ず返却してください。$faq$,
  $faq$週一至週六:早餐 7:45–9:00、午餐 11:45–13:00、晚餐 17:45–19:00
週日:早午餐 10:30–13:00、晚餐 17:45–19:00
食物和餐具不能帶出餐廳。用餐後請務必歸還餐具。$faq$,
  $faq$周一至周六:早餐 7:45–9:00、午餐 11:45–13:00、晚餐 17:45–19:00
周日:早午餐 10:30–13:00、晚餐 17:45–19:00
食物和餐具不能带出餐厅。用餐后请务必归还餐具。$faq$,
  $faq$Thứ Hai đến thứ Bảy: sáng 7:45–9:00, trưa 11:45–13:00, tối 17:45–19:00.
Chủ nhật: bữa sáng muộn 10:30–13:00, tối 17:45–19:00.
Không được mang đồ ăn và bát đĩa ra khỏi nhà ăn. Ăn xong hãy trả lại bát đĩa.$faq$,
  $faq$Понедельник–суббота: завтрак 7:45–9:00, обед 11:45–13:00, ужин 17:45–19:00.
Воскресенье: бранч 10:30–13:00, ужин 17:45–19:00.
Еду и посуду нельзя выносить из столовой. После еды верните посуду.$faq$,
  $faq$Lunes a sábado: desayuno 7:45–9:00, almuerzo 11:45–13:00, cena 17:45–19:00.
Domingo: brunch 10:30–13:00, cena 17:45–19:00.
No se puede sacar comida ni platos del comedor. Devuelve los platos después de comer.$faq$,
  $faq$cafeteria canteen meal breakfast lunch dinner brunch hours 식당 밥 아침 점심 저녁 브런치 식사시간 食堂 ご飯 餐廳 餐厅 吃饭 nhà ăn bữa ăn столовая еда comedor comida$faq$,
  true,
  3120
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are the cafeteria hours?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$Can I take food to my room?$faq$,
  $faq$음식을 방으로 가져가도 돼요?$faq$,
  $faq$食べ物を部屋に持って行けますか?$faq$,
  $faq$可以把食物帶回房間嗎?$faq$,
  $faq$可以把食物带回房间吗?$faq$,
  $faq$Tôi có thể mang đồ ăn về phòng không?$faq$,
  $faq$Можно взять еду в комнату?$faq$,
  $faq$¿Puedo llevar comida a mi habitación?$faq$,
  $faq$No. Cafeteria food may not be taken to rooms (smell, bugs, spills and lost dishes).
If you have a high fever or are too sick to come down, see the nurse first and fill in the food request form. Cafeteria staff will bring the meal to your room. Ask at least 1 hour before mealtime; plain rice porridge is available. Do not take food yourself or give orders to cafeteria staff directly.$faq$,
  $faq$안 돼요. 식당 음식은 방으로 가져갈 수 없어요(냄새, 벌레, 음식물 흘림, 식기 분실 때문이에요).
고열이 있거나 식당에 내려올 수 없을 만큼 아프면 먼저 간호사 진찰을 받고 음식 요청 폼을 작성하세요. 식당 직원이 방으로 가져다드려요. 식사 시간 1시간 전까지 요청해야 하고, 흰죽도 요청할 수 있어요. 직접 가져가거나 식당 직원에게 직접 지시하면 안 돼요.$faq$,
  $faq$できません。食堂の料理は部屋に持ち込めません(におい、虫、食べこぼし、食器の紛失のため)。
高熱があるなど食堂に来られないほど具合が悪い場合は、まず看護師の診察を受けて食事リクエスト用紙を書いてください。食堂スタッフが部屋まで届けます。食事時間の1時間前までに依頼してください。白粥も頼めます。自分で持ち出したり、食堂スタッフに直接指示したりしないでください。$faq$,
  $faq$不行。餐廳的食物不能帶回房間(因為氣味、蟲子、灑落和餐具遺失)。
如果發高燒或病到無法下樓,請先讓護士看診,再填寫送餐申請表,餐廳人員會送到房間。請在用餐時間1小時前申請,也可以要白粥。不可自行帶走或直接指示餐廳人員。$faq$,
  $faq$不行。餐厅的食物不能带回房间(因为气味、虫子、洒落和餐具丢失)。
如果发高烧或病到无法下楼,请先让护士看诊,再填写送餐申请表,餐厅人员会送到房间。请在用餐时间1小时前申请,也可以要白粥。不可自行带走或直接指示餐厅人员。$faq$,
  $faq$Không. Đồ ăn của nhà ăn không được mang về phòng (mùi, côn trùng, rơi vãi và mất bát đĩa).
Nếu bạn sốt cao hoặc ốm không xuống được, hãy gặp y tá trước rồi điền phiếu yêu cầu suất ăn. Nhân viên nhà ăn sẽ mang lên phòng. Yêu cầu trước giờ ăn ít nhất 1 tiếng; có thể xin cháo trắng. Không tự mang đi hoặc trực tiếp sai bảo nhân viên nhà ăn.$faq$,
  $faq$Нет. Еду из столовой нельзя уносить в комнаты (запах, насекомые, пролитая еда, потерянная посуда).
Если у вас высокая температура или вы слишком больны, чтобы спуститься, сначала покажитесь медсестре и заполните форму заказа еды. Сотрудники столовой принесут еду в комнату. Заказывайте минимум за 1 час до приёма пищи; можно попросить рисовую кашу. Не берите еду сами и не давайте указаний сотрудникам столовой напрямую.$faq$,
  $faq$No. La comida del comedor no se puede llevar a las habitaciones (olores, insectos, derrames y platos perdidos).
Si tienes fiebre alta o estás demasiado enfermo para bajar, primero ve a la enfermera y rellena el formulario de pedido de comida. El personal del comedor te la llevará a la habitación. Pídelo al menos 1 hora antes de la comida; puedes pedir arroz blanco (congee). No te lleves comida tú mismo ni des órdenes directas al personal.$faq$,
  $faq$food room take out sick meal delivery porridge 음식 방 반입 가져가기 아플때 죽 식사 배달 部屋 持ち込み お粥 房間 房间 帶 带 粥 mang đồ ăn về phòng cháo еда в комнату каша comida habitación enfermo$faq$,
  true,
  3130
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can I take food to my room?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$Can I keep my own food in the fridge?$faq$,
  $faq$개인 음식을 냉장고에 보관할 수 있어요?$faq$,
  $faq$自分の食べ物を冷蔵庫に入れられますか?$faq$,
  $faq$可以把自己的食物放冰箱嗎?$faq$,
  $faq$可以把自己的食物放冰箱吗?$faq$,
  $faq$Tôi có thể để đồ ăn riêng trong tủ lạnh không?$faq$,
  $faq$Можно хранить свою еду в холодильнике?$faq$,
  $faq$¿Puedo guardar mi comida en la nevera?$faq$,
  $faq$Yes, in the fridge of the cafeteria self-cooking zone. Put it in a zipper bag (the cafe gives up to 3 per room) and write your room number and name on it. Food not in a zipper bag or against the rules is thrown away after a while. Alcohol cannot be stored and is confiscated right away.$faq$,
  $faq$네, 식당 셀프쿠킹존 냉장고에 보관할 수 있어요. 지퍼백(카페에서 방마다 최대 3장 지급)에 넣고 방번호와 이름을 적어 주세요. 지퍼백에 넣지 않았거나 규정에 맞지 않는 음식은 일정 기간 후 폐기돼요. 술은 보관할 수 없고 바로 압수돼요.$faq$,
  $faq$はい、食堂のセルフクッキングゾーンの冷蔵庫に保管できます。ジッパーバッグ(カフェで1部屋最大3枚配布)に入れ、部屋番号と名前を書いてください。ジッパーバッグに入っていない食品や規則に合わない食品は、一定期間後に廃棄されます。お酒は保管できず、すぐに没収されます。$faq$,
  $faq$可以,放在餐廳自助烹飪區的冰箱。請裝進夾鏈袋(咖啡廳每間房最多發3個),寫上房號和姓名。沒裝夾鏈袋或不符規定的食物,一段時間後會被丟棄。酒類不能存放,會立即沒收。$faq$,
  $faq$可以,放在餐厅自助烹饪区的冰箱。请装进密封袋(咖啡厅每间房最多发3个),写上房号和姓名。没装密封袋或不符合规定的食物,一段时间后会被丢弃。酒类不能存放,会立即没收。$faq$,
  $faq$Được, trong tủ lạnh khu tự nấu ăn của nhà ăn. Cho vào túi zip (quán cà phê phát tối đa 3 túi mỗi phòng) và ghi số phòng, tên. Đồ ăn không để trong túi zip hoặc trái quy định sẽ bị bỏ sau một thời gian. Rượu bia không được cất giữ và sẽ bị tịch thu ngay.$faq$,
  $faq$Да, в холодильнике зоны самостоятельного приготовления в столовой. Положите еду в пакет с застёжкой (кафе выдаёт до 3 штук на комнату) и напишите номер комнаты и имя. Еда без такого пакета или с нарушением правил через некоторое время выбрасывается. Алкоголь хранить нельзя — его сразу изымают.$faq$,
  $faq$Sí, en la nevera de la zona de autococina del comedor. Ponla en una bolsa con cierre (la cafetería da hasta 3 por habitación) y escribe tu número de habitación y nombre. La comida sin bolsa o que no cumpla las normas se tira después de un tiempo. El alcohol no se puede guardar y se confisca de inmediato.$faq$,
  $faq$fridge refrigerator store food zipper bag self cooking 냉장고 보관 지퍼백 셀프쿠킹 冷蔵庫 ジッパー 冰箱 夾鏈袋 密封袋 tủ lạnh túi zip холодильник пакет nevera bolsa$faq$,
  true,
  3140
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can I keep my own food in the fridge?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$What are the library, cafe and Resto Bar hours?$faq$,
  $faq$도서관, 카페, 레스토바는 몇 시까지 해요?$faq$,
  $faq$図書館、カフェ、レストバーの営業時間は?$faq$,
  $faq$圖書館、咖啡廳、Resto Bar 營業時間是?$faq$,
  $faq$图书馆、咖啡厅、Resto Bar 营业时间是?$faq$,
  $faq$Thư viện, quán cà phê và Resto Bar mở cửa giờ nào?$faq$,
  $faq$Часы работы библиотеки, кафе и Resto Bar?$faq$,
  $faq$¿Qué horario tienen la biblioteca, la cafetería y el Resto Bar?$faq$,
  $faq$Library: every day 7:00 AM–10:00 PM. Free to use for study or board games; put books back after reading.
Cafe: every day 8:00 AM–8:00 PM. Drinks, ice cream and snacks; e-money card only; 10% off with your own tumbler. Classes are next to the cafe, so please make calls outside and keep quiet.
Resto Bar: every day 12:00 PM–11:00 PM (last order 10 PM). Food and drinks; no outside food; 10% off with the e-money card (not for the weekend buffet). Changes to hours are posted on the board.$faq$,
  $faq$도서관: 매일 07:00~22:00. 개인 공부, 보드게임 등 자유롭게 이용하고, 책은 읽은 뒤 제자리에 두세요.
카페: 매일 08:00~20:00. 음료, 아이스크림, 스낵 판매. 이머니 카드로만 결제되고, 개인 텀블러를 쓰면 10% 할인돼요. 카페 바로 앞 교실에서 수업 중이니 통화는 밖에서, 대화는 조용히 해 주세요.
레스토바: 매일 12:00~23:00(라스트 오더 22:00). 주류와 음식 판매, 외부 음식 반입 금지. 이머니 카드로 결제하면 10% 할인(주말 뷔페 제외). 운영 시간이 바뀌면 게시판에 공지해요.$faq$,
  $faq$図書館:毎日 7:00〜22:00。自習やボードゲームに自由に使えます。本は読んだら元の場所へ。
カフェ:毎日 8:00〜20:00。ドリンク、アイス、スナック販売。支払いはEマネーカードのみ。マイタンブラー利用で10%割引。カフェの前の教室で授業中なので、通話は外で、会話は静かにお願いします。
レストバー:毎日 12:00〜23:00(ラストオーダー 22:00)。お酒と料理を販売、外部の食べ物持ち込み禁止。Eマネーカード払いで10%割引(週末ビュッフェは対象外)。営業時間の変更は掲示板でお知らせします。$faq$,
  $faq$圖書館:每天 7:00–22:00。可自由自習或玩桌遊,書看完請放回原位。
咖啡廳:每天 8:00–20:00。販售飲料、冰淇淋、零食,只能用 E-money 卡付款,自備杯子打9折。咖啡廳前面的教室在上課,請到外面講電話並保持安靜。
Resto Bar:每天 12:00–23:00(最後點餐 22:00)。販售酒類和餐點,禁止外食。用 E-money 卡付款打9折(週末自助餐除外)。營業時間變更會公告在佈告欄。$faq$,
  $faq$图书馆:每天 7:00–22:00。可自由自习或玩桌游,书看完请放回原位。
咖啡厅:每天 8:00–20:00。销售饮料、冰淇淋、零食,只能用 E-money 卡付款,自带杯子打9折。咖啡厅前面的教室在上课,请到外面打电话并保持安静。
Resto Bar:每天 12:00–23:00(最后点餐 22:00)。销售酒类和餐点,禁止外带食物进入。用 E-money 卡付款打9折(周末自助餐除外)。营业时间变更会在公告栏通知。$faq$,
  $faq$Thư viện: mỗi ngày 7:00–22:00. Tự do học hoặc chơi board game; đọc xong để sách lại chỗ cũ.
Quán cà phê: mỗi ngày 8:00–20:00. Bán đồ uống, kem, đồ ăn vặt; chỉ thanh toán bằng thẻ e-money; giảm 10% khi dùng bình riêng. Lớp học ở ngay cạnh quán, hãy gọi điện bên ngoài và giữ yên lặng.
Resto Bar: mỗi ngày 12:00–23:00 (gọi món cuối 22:00). Bán đồ ăn và đồ uống có cồn; không mang đồ ăn ngoài vào; giảm 10% khi trả bằng thẻ e-money (trừ buffet cuối tuần). Thay đổi giờ sẽ thông báo trên bảng tin.$faq$,
  $faq$Библиотека: ежедневно 7:00–22:00. Можно заниматься или играть в настольные игры; книги возвращайте на место.
Кафе: ежедневно 8:00–20:00. Напитки, мороженое, снеки; оплата только картой e-money; скидка 10% со своим термостаканом. Рядом с кафе идут занятия, поэтому разговаривайте по телефону на улице и соблюдайте тишину.
Resto Bar: ежедневно 12:00–23:00 (последний заказ в 22:00). Еда и алкоголь; своя еда запрещена; скидка 10% при оплате картой e-money (кроме буфета по выходным). Об изменении часов сообщают на доске объявлений.$faq$,
  $faq$Biblioteca: todos los días 7:00–22:00. Libre para estudiar o jugar juegos de mesa; devuelve los libros a su sitio.
Cafetería: todos los días 8:00–20:00. Bebidas, helados y snacks; solo tarjeta e-money; 10% de descuento con tu propio termo. Hay clases junto a la cafetería: haz las llamadas fuera y habla en voz baja.
Resto Bar: todos los días 12:00–23:00 (último pedido 22:00). Comida y bebidas; no se permite comida de fuera; 10% de descuento con la tarjeta e-money (no en el bufé del fin de semana). Los cambios de horario se publican en el tablón.$faq$,
  $faq$library cafe coffee restobar resto bar bar beer hours tumbler 도서관 카페 레스토바 술 텀블러 운영시간 図書館 カフェ バー 圖書館 图书馆 咖啡廳 咖啡厅 thư viện quán cà phê библиотека кафе бар biblioteca cafetería$faq$,
  true,
  3150
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are the library, cafe and Resto Bar hours?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$What are the pool, gym and screen golf rules?$faq$,
  $faq$수영장, 헬스장, 스크린골프 이용 시간과 규칙은?$faq$,
  $faq$プール、ジム、スクリーンゴルフの時間とルールは?$faq$,
  $faq$游泳池、健身房、室內高爾夫的時間和規定是?$faq$,
  $faq$游泳池、健身房、室内高尔夫的时间和规定是?$faq$,
  $faq$Giờ và quy định của hồ bơi, phòng gym, golf màn hình?$faq$,
  $faq$Часы и правила бассейна, спортзала и симулятора гольфа?$faq$,
  $faq$¿Horario y normas de la piscina, el gimnasio y el golf virtual?$faq$,
  $faq$Swimming pool: every day 9:00 AM–10:00 PM. Never swim after drinking; no diving (divers are banned from the pool); wear a swimsuit; children must wear a life vest because some areas are deep; dry off with a towel before entering the building. Do not lean on the pool glass wall. A lifeguard is on duty, but parents must watch their children.
Gym: every day 6:00 AM–10:00 PM. No children 13 or under; never after drinking; use gym-only shoes. An instructor is there Monday–Saturday 1:00–10:00 PM to help with machines (no personal training).
Screen golf: every day 8:00 AM–10:00 PM, ₱600 per hour (1–6 people). Children only with a guardian. Book and pay with the e-money card at Office Table 2.$faq$,
  $faq$수영장: 매일 09:00~22:00. 음주 후 절대 이용 금지, 다이빙 금지(다이빙하면 수영장 출입 금지), 수영복 필수, 깊은 구역이 있으니 아이들은 구명조끼 필수, 수영 후 타월로 물기를 닦고 건물로 들어오세요. 수영장 유리벽에 기대지 마세요. 라이프가드가 있지만 부모님도 자녀를 꼭 지켜봐 주세요.
헬스장: 매일 06:00~22:00. 13세 이하 이용 금지, 음주 후 이용 금지, 헬스장 전용 운동화 사용. 월~토 13:00~22:00에 인스트럭터가 있어 기구 사용법을 도와줘요(개인 PT 없음).
스크린골프: 매일 08:00~22:00, 1시간 600페소(1~6명). 자녀는 반드시 보호자와 함께. 오피스 2번 테이블에서 이머니 카드로 예약·결제해요.$faq$,
  $faq$プール:毎日 9:00〜22:00。飲酒後は絶対に利用禁止、飛び込み禁止(飛び込むとプール出入り禁止)、水着着用、深い所があるので子どもはライフジャケット必須、泳いだ後はタオルで水気を拭いてから建物へ。プールのガラス壁に寄りかからないでください。ライフガードがいますが、保護者もお子さんから目を離さないでください。
ジム:毎日 6:00〜22:00。13歳以下は利用禁止、飲酒後は禁止、ジム専用シューズを使用。月〜土 13:00〜22:00 はインストラクターがいて器具の使い方を手伝います(パーソナルトレーニングなし)。
スクリーンゴルフ:毎日 8:00〜22:00、1時間600ペソ(1〜6人)。子どもは必ず保護者同伴。オフィス2番テーブルでEマネーカードで予約・支払い。$faq$,
  $faq$游泳池:每天 9:00–22:00。酒後絕對禁止使用;禁止跳水(跳水者禁止進入泳池);須穿泳衣;部分區域較深,兒童必須穿救生衣;游完請用毛巾擦乾再進建築物。請勿倚靠泳池玻璃牆。雖有救生員,家長也務必看好孩子。
健身房:每天 6:00–22:00。13歲以下禁止使用;酒後禁止;須穿健身房專用鞋。週一至週六 13:00–22:00 有教練協助器材使用(無個人教練課)。
室內高爾夫:每天 8:00–22:00,每小時600披索(1–6人)。兒童須有監護人陪同。請到辦公室2號桌用 E-money 卡預約付款。$faq$,
  $faq$游泳池:每天 9:00–22:00。酒后绝对禁止使用;禁止跳水(跳水者禁止进入泳池);须穿泳衣;部分区域较深,儿童必须穿救生衣;游完请用毛巾擦干再进楼。请勿倚靠泳池玻璃墙。虽有救生员,家长也务必看好孩子。
健身房:每天 6:00–22:00。13岁以下禁止使用;酒后禁止;须穿健身房专用鞋。周一至周六 13:00–22:00 有教练协助器材使用(无私教课)。
室内高尔夫:每天 8:00–22:00,每小时600比索(1–6人)。儿童须有监护人陪同。请到办公室2号桌用 E-money 卡预约付款。$faq$,
  $faq$Hồ bơi: mỗi ngày 9:00–22:00. Tuyệt đối không bơi sau khi uống rượu; cấm lặn đầu (ai lặn sẽ bị cấm vào hồ); phải mặc đồ bơi; có khu sâu nên trẻ em phải mặc áo phao; bơi xong lau khô bằng khăn rồi mới vào tòa nhà. Không dựa vào vách kính hồ bơi. Có cứu hộ nhưng phụ huynh vẫn phải trông con.
Phòng gym: mỗi ngày 6:00–22:00. Trẻ 13 tuổi trở xuống không được dùng; không dùng sau khi uống rượu; dùng giày riêng cho gym. Thứ Hai–thứ Bảy 13:00–22:00 có huấn luyện viên hướng dẫn dùng máy (không có PT cá nhân).
Golf màn hình: mỗi ngày 8:00–22:00, ₱600 mỗi giờ (1–6 người). Trẻ em phải đi cùng người giám hộ. Đặt và trả bằng thẻ e-money tại bàn số 2 văn phòng.$faq$,
  $faq$Бассейн: ежедневно 9:00–22:00. Нельзя плавать после алкоголя; прыгать в воду запрещено (нарушителям запрещают вход); обязателен купальник; есть глубокие места, поэтому детям нужен спасательный жилет; после плавания вытирайтесь полотенцем, прежде чем входить в здание. Не опирайтесь на стеклянную стенку бассейна. Спасатель дежурит, но родители должны следить за детьми.
Спортзал: ежедневно 6:00–22:00. Детям 13 лет и младше нельзя; нельзя после алкоголя; только сменная спортивная обувь. С понедельника по субботу 13:00–22:00 инструктор помогает с тренажёрами (персональных тренировок нет).
Симулятор гольфа: ежедневно 8:00–22:00, ₱600 в час (1–6 человек). Дети только с взрослым. Бронирование и оплата картой e-money у стола 2 в офисе.$faq$,
  $faq$Piscina: todos los días 9:00–22:00. Nunca nades después de beber; prohibido tirarse de cabeza (quien lo haga no podrá entrar); usa traje de baño; hay zonas profundas, así que los niños deben llevar chaleco salvavidas; sécate con toalla antes de entrar al edificio. No te apoyes en la pared de cristal. Hay socorrista, pero los padres deben vigilar a sus hijos.
Gimnasio: todos los días 6:00–22:00. Prohibido a menores de 13 años o menos; nunca después de beber; usa calzado solo para el gimnasio. De lunes a sábado de 13:00 a 22:00 hay un instructor que ayuda con las máquinas (sin entrenamiento personal).
Golf virtual: todos los días 8:00–22:00, ₱600 por hora (1–6 personas). Niños solo con un adulto. Reserva y paga con la tarjeta e-money en la Mesa 2 de la oficina.$faq$,
  $faq$pool swimming gym fitness screen golf hours rules 수영장 수영 헬스장 헬스 스크린골프 골프 プール ジム ゴルフ 游泳池 健身房 高爾夫 高尔夫 hồ bơi phòng gym golf бассейн спортзал гольф piscina gimnasio golf$faq$,
  true,
  3160
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are the pool, gym and screen golf rules?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$How does laundry work?$faq$,
  $faq$빨래는 어떻게 해요?$faq$,
  $faq$洗濯はどうすればいいですか?$faq$,
  $faq$洗衣服怎麼辦?$faq$,
  $faq$洗衣服怎么办?$faq$,
  $faq$Giặt đồ như thế nào?$faq$,
  $faq$Как устроена стирка?$faq$,
  $faq$¿Cómo funciona la lavandería?$faq$,
  $faq$Free laundry service: weekdays 8:00–10:00 AM, drop off at the LAUNDRY AREA next to the cafeteria. Write your room number, name and the number of each item. It takes about 2–3 days (3–4 days when it rains) and is delivered to your door. There is no compensation for damage, so wash expensive clothes yourself or use a paid laundry shop.
Self laundry room (free): use it any time, weekdays and weekends. Put your room number on the machine while it runs and take your laundry out soon after it finishes. Dry clothes in the drying area; dry underwear and expensive clothes on the rack in your room (no compensation for loss in the drying area). Bring your own detergent.$faq$,
  $faq$무료 세탁 서비스: 평일 08:00~10:00에 식당 옆 LAUNDRY AREA에 맡기세요. 방번호, 이름, 품목별 개수를 자세히 적어 주세요. 약 2~3일(비 오면 3~4일) 걸리고, 완료되면 방문 앞으로 배송돼요. 손상돼도 보상이 없으니 비싼 옷은 직접 빨거나 유료 세탁소를 이용하세요.
셀프 빨래방(무료): 평일·주말 언제든 쓸 수 있어요. 사용 중에는 세탁기에 방번호를 붙이고, 끝나면 다음 사람을 위해 바로 꺼내 주세요. 빨래는 자연건조구역에서 말리고, 속옷이나 비싼 옷은 방 건조대를 쓰세요(자연건조구역 분실 시 보상 없음). 세제는 개인이 사서 써요.$faq$,
  $faq$無料洗濯サービス:平日 8:00〜10:00 に食堂横の LAUNDRY AREA に預けてください。部屋番号、名前、品目ごとの数を詳しく書いてください。約2〜3日(雨の日は3〜4日)かかり、終わると部屋の前に届きます。破損しても補償はないので、高価な服は自分で洗うか有料のクリーニング店を使ってください。
セルフランドリー(無料):平日・週末いつでも使えます。使用中は洗濯機に部屋番号を貼り、終わったら次の人のためにすぐ取り出してください。洗濯物は自然乾燥エリアで干し、下着や高価な服は部屋の物干しを使ってください(自然乾燥エリアでの紛失は補償なし)。洗剤は各自で購入してください。$faq$,
  $faq$免費洗衣服務:平日 8:00–10:00 送到餐廳旁的 LAUNDRY AREA。請詳細寫上房號、姓名和各項衣物件數。大約2–3天(下雨3–4天)完成,會送到房門口。損壞不賠償,貴重衣物請自己洗或送付費洗衣店。
自助洗衣房(免費):平日和週末隨時可用。使用時在洗衣機貼上房號,洗好請馬上取出。衣物可在自然晾乾區晾乾,內衣和貴重衣物請用房間的晾衣架(晾乾區遺失不賠償)。洗衣精請自備。$faq$,
  $faq$免费洗衣服务:工作日 8:00–10:00 送到餐厅旁的 LAUNDRY AREA。请详细写上房号、姓名和各类衣物件数。大约2–3天(下雨3–4天)完成,会送到房门口。损坏不赔偿,贵重衣物请自己洗或送付费洗衣店。
自助洗衣房(免费):工作日和周末随时可用。使用时在洗衣机上贴房号,洗好请马上取出。衣物可在自然晾干区晾干,内衣和贵重衣物请用房间的晾衣架(晾干区丢失不赔偿)。洗衣液请自备。$faq$,
  $faq$Dịch vụ giặt miễn phí: ngày thường 8:00–10:00, gửi tại LAUNDRY AREA cạnh nhà ăn. Ghi rõ số phòng, tên và số lượng từng món. Mất khoảng 2–3 ngày (trời mưa 3–4 ngày), giặt xong sẽ giao đến cửa phòng. Hư hỏng không được bồi thường, nên đồ đắt tiền hãy tự giặt hoặc mang tiệm giặt trả phí.
Phòng giặt tự phục vụ (miễn phí): dùng bất cứ lúc nào, cả ngày thường và cuối tuần. Khi đang giặt, dán số phòng lên máy và lấy đồ ra ngay khi xong. Phơi ở khu phơi tự nhiên; đồ lót và đồ đắt tiền phơi trên giá trong phòng (mất ở khu phơi không bồi thường). Tự mua bột giặt.$faq$,
  $faq$Бесплатная стирка: по будням 8:00–10:00, сдавайте вещи в LAUNDRY AREA рядом со столовой. Подробно укажите номер комнаты, имя и количество каждой вещи. Стирка занимает 2–3 дня (в дождь 3–4) и доставляется к двери. За повреждения компенсации нет, поэтому дорогие вещи стирайте сами или в платной прачечной.
Прачечная самообслуживания (бесплатно): в любое время, в будни и выходные. Во время стирки прикрепите к машине номер комнаты и сразу заберите бельё после окончания. Сушите в зоне сушки; нижнее бельё и дорогие вещи — на сушилке в комнате (за пропажу в зоне сушки компенсации нет). Порошок покупайте сами.$faq$,
  $faq$Servicio de lavandería gratis: días laborables de 8:00 a 10:00, déjala en la LAUNDRY AREA junto al comedor. Escribe tu número de habitación, nombre y la cantidad de cada prenda. Tarda unos 2–3 días (3–4 si llueve) y se entrega en tu puerta. No hay compensación por daños, así que lava tú la ropa cara o usa una lavandería de pago.
Lavandería de autoservicio (gratis): úsala cuando quieras, entre semana y fines de semana. Pon tu número de habitación en la lavadora mientras la usas y saca la ropa en cuanto termine. Seca en la zona de secado; la ropa interior y la ropa cara, en el tendedero de tu habitación (sin compensación por pérdidas en la zona de secado). Trae tu propio detergente.$faq$,
  $faq$laundry washing machine clothes dry detergent 빨래 세탁 세탁기 빨래방 건조 세제 洗濯 ランドリー 洗衣 洗衣服 giặt đồ máy giặt стирка прачечная lavandería lavar ropa$faq$,
  true,
  3170
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How does laundry work?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$I left my key card in the room / I lost my key card.$faq$,
  $faq$키카드를 방에 두고 나왔어요 / 키카드를 잃어버렸어요.$faq$,
  $faq$カードキーを部屋に置いてきました/なくしました。$faq$,
  $faq$房卡留在房間裡了/房卡弄丟了。$faq$,
  $faq$房卡落在房间里了/房卡丢了。$faq$,
  $faq$Tôi để quên / làm mất thẻ khóa phòng.$faq$,
  $faq$Я оставил ключ-карту в комнате / потерял ключ-карту.$faq$,
  $faq$Dejé la tarjeta llave en la habitación / la perdí.$faq$,
  $faq$If you left it in your room, ask the Front Desk staff. If you lost it, a new key card costs ₱1,000. Return your key card to the Front Desk when you leave.$faq$,
  $faq$방 안에 두고 나왔으면 프론트 데스크 직원에게 문의하세요. 분실하면 재발급 비용은 1,000페소예요. 퇴실할 때 키카드는 프론트 데스크에 반납해요.$faq$,
  $faq$部屋に置いてきた場合はフロントデスクのスタッフに聞いてください。紛失した場合、再発行は1,000ペソです。退寮時にカードキーはフロントデスクに返却します。$faq$,
  $faq$留在房間裡請找櫃檯人員。遺失的話,補發費用為1,000披索。退宿時請把房卡還給櫃檯。$faq$,
  $faq$落在房间里请找前台工作人员。丢失的话,补办费用为1,000比索。退宿时请把房卡还给前台。$faq$,
  $faq$Nếu để quên trong phòng, hãy hỏi nhân viên lễ tân. Nếu làm mất, phí làm lại là ₱1,000. Khi rời trường, trả thẻ khóa cho quầy lễ tân.$faq$,
  $faq$Если карта осталась в комнате, обратитесь на ресепшен. Если потеряли — новая карта стоит ₱1,000. При выезде сдайте ключ-карту на ресепшен.$faq$,
  $faq$Si la dejaste en la habitación, pregunta en la recepción. Si la perdiste, una nueva cuesta ₱1,000. Devuelve la tarjeta llave en recepción cuando te vayas.$faq$,
  $faq$key card room key lost locked out reissue front desk 키카드 카드키 열쇠 분실 재발급 방키 フロント カードキー 鍵 紛失 房卡 鑰匙 钥匙 thẻ khóa chìa khóa ключ-карта ключ tarjeta llave$faq$,
  true,
  3180
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$I left my key card in the room / I lost my key card.$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$How do I ask for a repair?$faq$,
  $faq$수리 요청은 어떻게 해요?$faq$,
  $faq$修理を頼むには?$faq$,
  $faq$要怎麼申請維修?$faq$,
  $faq$要怎么申请维修?$faq$,
  $faq$Tôi yêu cầu sửa chữa thế nào?$faq$,
  $faq$Как заказать ремонт?$faq$,
  $faq$¿Cómo pido una reparación?$faq$,
  $faq$Repairs are taken only at the Front Desk. Fill in the request there with the time you want the visit; maintenance staff check it often and fix it quickly. Asking a manager by word of mouth can actually slow it down. If you are out, a guard or manager goes in with the repair staff.
If you find ants or bugs in your room, tell the Front Desk right away. Clean up after eating snacks or fruit in your room (wet wipes or alcohol are best).$faq$,
  $faq$수리 요청은 프론트 데스크에서만 받아요. 원하는 방문 시간과 함께 작성하면 담당 직원이 수시로 확인하고 바로 조치해요. 각국 매니저에게 말로 요청하면 오히려 늦어질 수 있어요. 학생이 없을 때는 가드나 매니저가 동행해서 수리해요.
방에서 개미나 벌레를 발견하면 바로 프론트 데스크에 알려 주세요. 방에서 과자나 과일을 먹은 뒤에는 꼭 치워 주세요(물티슈나 알코올 소독이 좋아요).$faq$,
  $faq$修理の依頼はフロントデスクでのみ受け付けます。希望の訪問時間と一緒に書けば、担当スタッフが随時確認してすぐ対応します。各国マネージャーに口頭で頼むと、かえって遅くなることがあります。不在時はガードかマネージャーが同行して修理します。
部屋でアリや虫を見つけたら、すぐフロントデスクに伝えてください。部屋でお菓子や果物を食べた後は必ず掃除してください(ウェットティッシュやアルコール消毒がおすすめ)。$faq$,
  $faq$維修只在櫃檯受理。填寫申請並寫上希望的到訪時間,負責人員會隨時確認並馬上處理。口頭向各國經理申請反而可能更慢。學生不在時,警衛或經理會陪同維修。
房間裡發現螞蟻或蟲子請馬上告訴櫃檯。在房間吃零食或水果後請務必清理(用濕紙巾或酒精消毒最好)。$faq$,
  $faq$维修只在前台受理。填写申请并写上希望的上门时间,负责人员会随时确认并马上处理。口头向各国经理申请反而可能更慢。学生不在时,保安或经理会陪同维修。
房间里发现蚂蚁或虫子请马上告诉前台。在房间吃零食或水果后请务必清理(用湿巾或酒精消毒最好)。$faq$,
  $faq$Yêu cầu sửa chữa chỉ nhận tại quầy lễ tân. Điền phiếu kèm giờ bạn muốn thợ đến; nhân viên kiểm tra thường xuyên và xử lý ngay. Nói miệng với quản lý có thể còn chậm hơn. Khi bạn vắng, bảo vệ hoặc quản lý sẽ đi cùng thợ.
Nếu thấy kiến hoặc côn trùng trong phòng, báo ngay cho lễ tân. Ăn bánh kẹo hay trái cây trong phòng xong hãy dọn sạch (tốt nhất bằng khăn ướt hoặc cồn).$faq$,
  $faq$Заявки на ремонт принимаются только на ресепшене. Укажите удобное время визита; сотрудники часто проверяют заявки и быстро всё чинят. Устная просьба менеджеру может, наоборот, замедлить ремонт. Если вас нет, мастера сопровождает охранник или менеджер.
Если в комнате появились муравьи или насекомые, сразу сообщите на ресепшен. Убирайте за собой после снеков или фруктов в комнате (лучше влажными салфетками или спиртом).$faq$,
  $faq$Las reparaciones solo se piden en la recepción. Rellena la solicitud con la hora que prefieras; el personal la revisa a menudo y lo arregla enseguida. Pedirlo de palabra a un mánager puede retrasarlo. Si no estás, un guardia o mánager acompaña al técnico.
Si ves hormigas o insectos en tu habitación, avisa enseguida en recepción. Limpia después de comer snacks o fruta en la habitación (mejor con toallitas húmedas o alcohol).$faq$,
  $faq$repair broken fix aircon light shower bugs ants insects 수리 고장 에어컨 샤워 전등 개미 벌레 해충 修理 故障 虫 アリ 維修 维修 螞蟻 蚂蚁 sửa chữa hỏng kiến côn trùng ремонт сломалось муравьи насекомые reparación roto hormigas$faq$,
  true,
  3190
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How do I ask for a repair?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$Can I change my room?$faq$,
  $faq$방을 바꿀 수 있어요?$faq$,
  $faq$部屋を変えられますか?$faq$,
  $faq$可以換房間嗎?$faq$,
  $faq$可以换房间吗?$faq$,
  $faq$Tôi có thể đổi phòng không?$faq$,
  $faq$Можно сменить комнату?$faq$,
  $faq$¿Puedo cambiar de habitación?$faq$,
  $faq$Yes. If you move to another room on campus by your own choice, the fee is ₱500. Apply by Wednesday each week; you move on Saturday. For the family program the fee is ₱1,000 (the whole group moves together).$faq$,
  $faq$네. 본인 희망으로 캠퍼스 안에서 방을 옮기면 500페소를 내요. 매주 수요일까지 신청하면 토요일에 이동해요. 가족 프로그램은 1,000페소예요(단체 이동).$faq$,
  $faq$はい。自分の希望でキャンパス内の部屋を移る場合は500ペソです。毎週水曜日までに申し込むと土曜日に移動します。家族プログラムは1,000ペソです(グループで移動)。$faq$,
  $faq$可以。自己要求在校內換房要付500披索。每週三前申請,週六搬。家庭課程為1,000披索(全家一起搬)。$faq$,
  $faq$可以。自己要求在校内换房要付500比索。每周三前申请,周六搬。家庭课程为1,000比索(全家一起搬)。$faq$,
  $faq$Được. Nếu tự muốn chuyển sang phòng khác trong trường, phí là ₱500. Đăng ký trước thứ Tư hằng tuần, chuyển vào thứ Bảy. Chương trình gia đình phí ₱1,000 (cả nhóm chuyển cùng).$faq$,
  $faq$Да. Переезд в другую комнату кампуса по вашему желанию стоит ₱500. Подайте заявку до среды, переезд в субботу. Для семейной программы — ₱1,000 (переезжает вся группа).$faq$,
  $faq$Sí. Si te cambias de habitación dentro del campus por decisión propia, cuesta ₱500. Solicítalo antes del miércoles; te mudas el sábado. En el programa familiar cuesta ₱1,000 (se muda todo el grupo).$faq$,
  $faq$change room move room transfer roommate 방 이동 방 변경 방 바꾸기 룸메이트 部屋 変更 移動 換房 换房 đổi phòng chuyển phòng сменить комнату переезд cambiar habitación$faq$,
  true,
  3200
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can I change my room?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$What is the Wi-Fi password?$faq$,
  $faq$와이파이 비밀번호가 뭐예요?$faq$,
  $faq$Wi-Fiのパスワードは?$faq$,
  $faq$Wi-Fi 密碼是什麼?$faq$,
  $faq$Wi-Fi 密码是什么?$faq$,
  $faq$Mật khẩu Wi-Fi là gì?$faq$,
  $faq$Какой пароль от Wi-Fi?$faq$,
  $faq$¿Cuál es la contraseña del Wi-Fi?$faq$,
  $faq$Wi-Fi is free. Networks: Encanto_SMEAG or Encanto_OfficeA (depending on the floor). Password: Encanto1234
SMEAG Encanto uses Starlink satellite internet, so the speed can change with the weather and the number of users.$faq$,
  $faq$와이파이는 무료예요. 네트워크: Encanto_SMEAG 또는 Encanto_OfficeA(층에 따라 달라요). 비밀번호: Encanto1234
엔칸토는 스타링크(Starlink) 위성 인터넷을 써서 날씨와 동시 접속자 수에 따라 속도가 달라질 수 있어요.$faq$,
  $faq$Wi-Fiは無料です。ネットワーク:Encanto_SMEAG または Encanto_OfficeA(階によって異なります)。パスワード:Encanto1234
エンカントはスターリンク(Starlink)衛星インターネットを使っているので、天気や同時接続数で速度が変わることがあります。$faq$,
  $faq$Wi-Fi 免費。網路:Encanto_SMEAG 或 Encanto_OfficeA(依樓層不同)。密碼:Encanto1234
Encanto 使用 Starlink 衛星網路,速度可能因天氣和同時連線人數而不同。$faq$,
  $faq$Wi-Fi 免费。网络:Encanto_SMEAG 或 Encanto_OfficeA(因楼层而异)。密码:Encanto1234
Encanto 使用 Starlink 卫星网络,速度可能因天气和同时在线人数而不同。$faq$,
  $faq$Wi-Fi miễn phí. Mạng: Encanto_SMEAG hoặc Encanto_OfficeA (tùy tầng). Mật khẩu: Encanto1234
Encanto dùng internet vệ tinh Starlink nên tốc độ có thể thay đổi theo thời tiết và số người dùng.$faq$,
  $faq$Wi-Fi бесплатный. Сети: Encanto_SMEAG или Encanto_OfficeA (зависит от этажа). Пароль: Encanto1234
В Encanto спутниковый интернет Starlink, поэтому скорость зависит от погоды и числа пользователей.$faq$,
  $faq$El Wi-Fi es gratis. Redes: Encanto_SMEAG o Encanto_OfficeA (según la planta). Contraseña: Encanto1234
Encanto usa internet por satélite Starlink, así que la velocidad puede variar con el tiempo y el número de usuarios.$faq$,
  $faq$wifi wi-fi password internet starlink network 와이파이 비밀번호 인터넷 비번 パスワード ネット 密碼 密码 網路 网络 mật khẩu mạng пароль интернет contraseña internet$faq$,
  true,
  3210
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What is the Wi-Fi password?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$How do I take a taxi or Grab?$faq$,
  $faq$택시나 그랩은 어떻게 타요?$faq$,
  $faq$タクシーやGrabの乗り方は?$faq$,
  $faq$怎麼搭計程車或 Grab?$faq$,
  $faq$怎么打车或叫 Grab?$faq$,
  $faq$Đi taxi hoặc Grab thế nào?$faq$,
  $faq$Как ездить на такси или Grab?$faq$,
  $faq$¿Cómo tomo un taxi o un Grab?$faq$,
  $faq$Fares: SM Seaside about ₱400–700; Encanto to the airport about ₱200–400 (first ride charge ₱50, by distance and time).
There is also a SMEAG Capital campus, so tell the driver "Encanto" clearly. If the driver doesn't know it, say "Maribago near J Park, Encanto Restobar".
Tips: carry small change; fares can be 2–3× in traffic; check the meter is on; if you are overcharged, come back to Encanto first and ask the guard; check your wallet, bag and phone when you get out. Grab is safer and avoids double charging (Grab Taxi is fine too).
School cars have their own schedule and can't be used for personal errands or mart trips.$faq$,
  $faq$요금: SM Seaside 약 400~700페소, 엔칸토~공항 약 200~400페소(기본요금 50페소, 거리·시간제).
SMEAG 캐피탈 지점도 있으니 기사에게 "Encanto"라고 정확히 말하세요. 기사가 모르면 "Maribago near J Park, Encanto Restobar"(마리바고 니얼 제이파크, 엔칸토 레스토바)라고 하세요.
주의: 잔돈을 준비하세요. 교통 체증 때 2~3배 요금이 나올 수 있어요. 미터기를 켰는지 확인하고, 요금을 과하게 청구하면 일단 엔칸토로 와서 가드에게 문의하세요. 내릴 때 지갑, 가방, 핸드폰을 꼭 확인하세요. 그랩을 쓰면 이중 청구를 막고 더 안전해요(그랩 택시도 괜찮아요).
학원 차량은 별도 일정이 있어서 개인 용무나 마트 방문에는 쓸 수 없어요.$faq$,
  $faq$料金:SM Seaside 約400〜700ペソ、エンカント〜空港 約200〜400ペソ(初乗り50ペソ、距離・時間制)。
SMEAGキャピタル校もあるので、運転手に「Encanto」とはっきり伝えてください。分からない場合は「Maribago near J Park, Encanto Restobar」と言ってください。
注意:小銭を用意してください。渋滞時は2〜3倍になることがあります。メーターが動いているか確認し、過大請求されたらまずエンカントに戻ってガードに相談してください。降りる時は財布・かばん・携帯を必ず確認。Grabなら二重請求を防げてより安全です(Grabタクシーも可)。
学校の車は別の予定があるため、個人の用事やマート行きには使えません。$faq$,
  $faq$車資:SM Seaside 約400–700披索;Encanto 到機場約200–400披索(起跳50披索,按距離和時間計費)。
SMEAG 還有 Capital 校區,請清楚告訴司機「Encanto」。司機不知道的話,就說「Maribago near J Park, Encanto Restobar」。
注意:請準備零錢;塞車時車資可能2–3倍;確認有跳表;被多收費時先回 Encanto 再問警衛;下車時務必確認錢包、包包和手機。用 Grab 可避免重複收費也更安全(Grab Taxi 也可以)。
學校車輛另有行程,不能用於私人事務或去超市。$faq$,
  $faq$车费:SM Seaside 约400–700比索;Encanto 到机场约200–400比索(起步价50比索,按距离和时间计费)。
SMEAG 还有 Capital 校区,请清楚告诉司机「Encanto」。司机不知道的话,就说「Maribago near J Park, Encanto Restobar」。
注意:请准备零钱;堵车时车费可能2–3倍;确认有打表;被多收费时先回 Encanto 再问保安;下车时务必确认钱包、包和手机。用 Grab 可避免重复扣费也更安全(Grab Taxi 也可以)。
学校车辆另有安排,不能用于私人事务或去超市。$faq$,
  $faq$Giá: SM Seaside khoảng ₱400–700; Encanto ra sân bay khoảng ₱200–400 (mở cửa ₱50, tính theo quãng đường và thời gian).
SMEAG còn có cơ sở Capital, nên hãy nói rõ "Encanto" với tài xế. Nếu tài xế không biết, nói "Maribago near J Park, Encanto Restobar".
Lưu ý: chuẩn bị tiền lẻ; kẹt xe có thể gấp 2–3 lần; kiểm tra đồng hồ tính tiền đã bật; nếu bị tính quá cao, cứ về Encanto rồi hỏi bảo vệ; xuống xe nhớ kiểm tra ví, túi, điện thoại. Grab an toàn hơn và tránh bị tính tiền hai lần (Grab Taxi cũng được).
Xe của trường có lịch riêng, không dùng cho việc cá nhân hay đi siêu thị.$faq$,
  $faq$Цены: SM Seaside около ₱400–700; Encanto — аэропорт около ₱200–400 (посадка ₱50, оплата по расстоянию и времени).
У SMEAG есть ещё кампус Capital, поэтому чётко скажите водителю «Encanto». Если он не знает, скажите «Maribago near J Park, Encanto Restobar».
Советы: держите мелочь; в пробках цена может вырасти в 2–3 раза; проверьте, что счётчик включён; если с вас просят слишком много, сначала вернитесь в Encanto и обратитесь к охраннику; выходя, проверьте кошелёк, сумку и телефон. Grab безопаснее и исключает двойную оплату (Grab Taxi тоже подходит).
Школьные машины работают по своему графику и не используются для личных поездок или в магазин.$faq$,
  $faq$Tarifas: SM Seaside unos ₱400–700; de Encanto al aeropuerto unos ₱200–400 (bajada de bandera ₱50, por distancia y tiempo).
SMEAG también tiene el campus Capital, así que di claramente «Encanto» al conductor. Si no lo conoce, di «Maribago near J Park, Encanto Restobar».
Consejos: lleva cambio; con tráfico puede costar 2–3 veces más; comprueba que el taxímetro esté encendido; si te cobran de más, vuelve primero a Encanto y pregunta al guardia; al bajar, revisa cartera, bolso y móvil. Grab es más seguro y evita cobros dobles (Grab Taxi también sirve).
Los vehículos de la escuela tienen su propio horario y no se usan para recados personales ni para ir al súper.$faq$,
  $faq$taxi grab ride car fare airport sm seaside address driver 택시 그랩 요금 공항 주소 기사 タクシー 料金 住所 計程車 出租车 打车 車資 车费 taxi giá xe такси цена адрес taxi tarifa dirección$faq$,
  true,
  3220
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How do I take a taxi or Grab?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$What should I be careful about when I go out?$faq$,
  $faq$외출할 때 주의할 점은?$faq$,
  $faq$外出時の注意点は?$faq$,
  $faq$外出時要注意什麼?$faq$,
  $faq$外出时要注意什么?$faq$,
  $faq$Ra ngoài cần chú ý gì?$faq$,
  $faq$О чём помнить, выходя в город?$faq$,
  $faq$¿Qué debo tener en cuenta al salir?$faq$,
  $faq$- Try not to go out alone; don't carry more cash, cards or valuables than you need; keep your phone in your bag (snatching).
- Foreigners are easy targets: avoid flashy clothes and accessories. Guns are legal in the Philippines, so avoid arguments with locals.
- Mactan is a tourist area: watch out for touts. Don't give money to begging children, and never follow children who took your money (adults may be waiting).
- Stay away from nightlife areas (Mango Street, Colon Street etc.). Help from the school may be difficult for incidents at bars, KTV, clubs or casinos.
- Don't eat food or drinks from strangers (cases of sleeping pills and robbery, gambling scams). If anyone mentions drugs, leave at once.
- Island hopping, parasailing, banana boats and other activities are at your own risk; SMEAG is not responsible. Check the company's insurance and reviews.
- Bring an umbrella and sunscreen.$faq$,
  $faq$- 가급적 혼자 다니지 말고, 필요 이상의 현금·카드·귀중품은 들고 다니지 마세요. 핸드폰은 가방에 넣으세요(날치기 주의).
- 외국인은 강도의 표적이 되기 쉬우니 화려한 옷이나 액세서리는 삼가세요. 필리핀은 총기 합법 국가라 현지인과 마찰을 피하세요.
- 막탄은 관광지라 호객꾼을 조심하세요. 동냥하는 아이들에게 돈을 주지 말고, 아이들이 돈을 훔쳐 가도 절대 따라가지 마세요(어른이 기다리고 있을 수 있어요).
- 유흥 밀집 지역(망고 스트리트, 콜론 스트리트 등)은 피하세요. 술집, KTV, 클럽, 카지노에서 생긴 사고는 학원의 도움을 받기 어려울 수 있어요.
- 모르는 사람이 준 음식·음료는 먹지 마세요(수면제 강도, 도박 사기 사례). 마약 얘기가 나오면 바로 자리를 떠나세요.
- 호핑, 패러세일링, 바나나보트 등 외부 액티비티 사고는 본인 책임이고 SMEAG는 책임지지 않아요. 업체의 보험 가입 여부와 후기를 확인하세요.
- 햇볕이 강하니 우산과 선크림을 챙기세요.$faq$,
  $faq$- なるべく一人で出歩かず、必要以上の現金・カード・貴重品は持ち歩かないでください。携帯はかばんの中へ(ひったくり注意)。
- 外国人は強盗に狙われやすいので、派手な服やアクセサリーは控えてください。フィリピンは銃が合法なので、現地の人とのトラブルは避けてください。
- マクタンは観光地なので客引きに注意。物乞いの子どもにお金をあげず、お金を盗られても絶対に追いかけないでください(大人が待っていることがあります)。
- 歓楽街(マンゴーストリート、コロンストリートなど)には近づかないでください。バー、KTV、クラブ、カジノでの事故は学校の支援が難しい場合があります。
- 知らない人からの食べ物・飲み物は口にしないでください(睡眠薬強盗、賭博詐欺の例あり)。薬物の話が出たらすぐその場を離れてください。
- アイランドホッピング、パラセーリング、バナナボートなどの事故は自己責任で、SMEAGは責任を負いません。業者の保険加入と口コミを確認してください。
- 日差しが強いので傘と日焼け止めを。$faq$,
  $faq$- 盡量不要單獨外出;不要攜帶超過所需的現金、卡片和貴重物品;手機放包包裡(小心搶劫)。
- 外國人容易成為搶劫目標,避免華麗服裝和飾品。菲律賓持槍合法,請避免與當地人起衝突。
- 麥克坦是觀光區,小心拉客。不要給乞討的孩子錢,孩子偷了錢也絕對不要追(可能有大人在等)。
- 遠離夜生活區(Mango Street、Colon Street 等)。在酒吧、KTV、夜店、賭場發生的事故,學校可能難以協助。
- 不要吃陌生人給的食物或飲料(有下安眠藥搶劫、賭博詐騙的案例)。有人提到毒品請立刻離開。
- 跳島、拖曳傘、香蕉船等活動風險自負,SMEAG 不負責。請確認業者是否有保險和評價。
- 請帶雨傘和防曬乳。$faq$,
  $faq$- 尽量不要单独外出;不要携带超过所需的现金、卡和贵重物品;手机放包里(小心抢夺)。
- 外国人容易成为抢劫目标,避免华丽服装和饰品。菲律宾持枪合法,请避免与当地人起冲突。
- 麦克坦是旅游区,小心拉客。不要给乞讨的孩子钱,孩子偷了钱也绝对不要追(可能有大人在等)。
- 远离夜生活区(Mango Street、Colon Street 等)。在酒吧、KTV、夜店、赌场发生的事故,学校可能难以协助。
- 不要吃陌生人给的食物或饮料(有下安眠药抢劫、赌博诈骗的案例)。有人提到毒品请立刻离开。
- 跳岛、滑翔伞、香蕉船等活动风险自负,SMEAG 不负责。请确认商家是否有保险和评价。
- 请带雨伞和防晒霜。$faq$,
  $faq$- Hạn chế đi một mình; không mang nhiều tiền mặt, thẻ, đồ quý hơn mức cần; để điện thoại trong túi (cẩn thận giật đồ).
- Người nước ngoài dễ bị nhắm đến: tránh quần áo, phụ kiện lòe loẹt. Ở Philippines súng là hợp pháp, hãy tránh va chạm với người địa phương.
- Mactan là khu du lịch: cẩn thận cò mồi. Đừng cho tiền trẻ ăn xin, và đừng bao giờ đuổi theo trẻ lấy tiền của bạn (có thể người lớn đang chờ).
- Tránh khu ăn chơi (Mango Street, Colon Street...). Sự cố ở quán bar, KTV, club, casino trường khó hỗ trợ.
- Không ăn uống đồ người lạ đưa (đã có vụ bỏ thuốc ngủ để cướp, lừa đảo cờ bạc). Ai nhắc đến ma túy thì rời đi ngay.
- Tham gia đi đảo, dù lượn, phao chuối... là tự chịu rủi ro; SMEAG không chịu trách nhiệm. Hãy kiểm tra bảo hiểm và đánh giá của công ty.
- Mang ô và kem chống nắng.$faq$,
  $faq$- Старайтесь не ходить в одиночку; не носите с собой лишних денег, карт и ценностей; держите телефон в сумке (вырывают из рук).
- Иностранцы — лёгкая цель: избегайте яркой одежды и украшений. На Филиппинах оружие легально, не вступайте в конфликты с местными.
- Мактан — туристический район: осторожно с зазывалами. Не давайте денег попрошайкам-детям и никогда не бегите за детьми, укравшими деньги (там могут ждать взрослые).
- Избегайте ночных районов (Mango Street, Colon Street и др.). При инцидентах в барах, KTV, клубах и казино школе может быть трудно помочь.
- Не ешьте и не пейте то, что дают незнакомцы (бывали случаи снотворного и ограбления, мошенничества с азартными играми). Если заговорили о наркотиках — сразу уходите.
- Айленд-хоппинг, парасейлинг, банан и другие активности — на ваш риск; SMEAG не несёт ответственности. Проверьте страховку и отзывы компании.
- Берите зонт и солнцезащитный крем.$faq$,
  $faq$- Intenta no salir solo; no lleves más dinero, tarjetas ni objetos de valor de los necesarios; guarda el móvil en el bolso (tirones).
- Los extranjeros son blanco fácil: evita ropa y accesorios llamativos. En Filipinas las armas son legales; evita discusiones con locales.
- Mactan es zona turística: cuidado con los captadores. No des dinero a niños que piden y nunca persigas a niños que te roben (puede haber adultos esperando).
- Evita las zonas de ocio nocturno (Mango Street, Colon Street, etc.). La escuela puede tener difícil ayudar en incidentes en bares, KTV, discotecas o casinos.
- No tomes comida ni bebida de desconocidos (ha habido robos con somníferos y estafas de apuestas). Si alguien menciona drogas, vete de inmediato.
- El island hopping, parasailing, banana boat y otras actividades son bajo tu responsabilidad; SMEAG no responde. Revisa el seguro y las opiniones de la empresa.
- Lleva paraguas y protector solar.$faq$,
  $faq$safety outside go out danger robbery activity island hopping nightlife 외출 안전 주의 강도 소매치기 호핑 액티비티 유흥 外出 安全 注意 強盗 外出 安全 搶劫 抢劫 an toàn ra ngoài безопасность выход seguridad salir$faq$,
  true,
  3230
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What should I be careful about when I go out?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$Can I order from a Korean mart?$faq$,
  $faq$한국 마트 배달이 돼요?$faq$,
  $faq$韓国マートの配達はありますか?$faq$,
  $faq$可以叫韓國超市外送嗎?$faq$,
  $faq$可以叫韩国超市外卖吗?$faq$,
  $faq$Có thể đặt hàng từ siêu thị Hàn Quốc không?$faq$,
  $faq$Можно заказать доставку из корейского магазина?$faq$,
  $faq$¿Puedo pedir a un supermercado coreano?$faq$,
  $faq$Yes. KakaoTalk ID: YESMART2, 9:00 AM–10:00 PM, delivery for orders of ₱1,000 or more. SMEAG Encanto is not connected to this store, so contact them yourself. School cars are not used for mart trips; use a taxi or Grab for personal errands.$faq$,
  $faq$네. 카톡 ID: YESMART2, 오전 9시~오후 10시, 1,000페소 이상 배달 가능해요. SMEAG 엔칸토와 연결된 업체가 아니니 직접 연락하세요. 학원 차량으로 마트 방문은 안 되고, 개인 용무는 택시나 그랩을 이용하세요.$faq$,
  $faq$はい。カカオトークID:YESMART2、午前9時〜午後10時、1,000ペソ以上で配達可能です。SMEAGエンカントと提携している店ではないので、直接連絡してください。学校の車でのマート行きはできません。個人の用事はタクシーかGrabを使ってください。$faq$,
  $faq$可以。KakaoTalk ID:YESMART2,早上9點到晚上10點,滿1,000披索可外送。該店與 SMEAG Encanto 無合作關係,請自行聯絡。學校車輛不載去超市,私人事務請搭計程車或 Grab。$faq$,
  $faq$可以。KakaoTalk ID:YESMART2,早上9点到晚上10点,满1,000比索可配送。该店与 SMEAG Encanto 无合作关系,请自行联系。学校车辆不送去超市,私人事务请打车或叫 Grab。$faq$,
  $faq$Có. KakaoTalk ID: YESMART2, 9:00–22:00, giao hàng cho đơn từ ₱1,000. Cửa hàng này không liên kết với SMEAG Encanto, hãy tự liên hệ. Xe trường không chở đi siêu thị; việc cá nhân hãy dùng taxi hoặc Grab.$faq$,
  $faq$Да. KakaoTalk ID: YESMART2, 9:00–22:00, доставка при заказе от ₱1,000. Магазин не связан с SMEAG Encanto, связывайтесь сами. Школьные машины в магазин не ездят; для личных дел берите такси или Grab.$faq$,
  $faq$Sí. KakaoTalk ID: YESMART2, de 9:00 a 22:00, entrega con pedidos de ₱1,000 o más. Esta tienda no está vinculada a SMEAG Encanto, contáctala tú. Los vehículos de la escuela no van al súper; para recados usa taxi o Grab.$faq$,
  $faq$korean mart delivery grocery shopping kakao yesmart 한국마트 마트 배달 장보기 카톡 韓国 マート 配達 韓國超市 韩国超市 外送 外卖 siêu thị Hàn Quốc giao hàng корейский магазин доставка supermercado coreano entrega$faq$,
  true,
  3240
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can I order from a Korean mart?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'life',
  $faq$Can family or friends visit and stay?$faq$,
  $faq$가족이나 지인이 방문해서 묵을 수 있어요?$faq$,
  $faq$家族や知人が訪問して泊まれますか?$faq$,
  $faq$家人或朋友可以來住嗎?$faq$,
  $faq$家人或朋友可以来住吗?$faq$,
  $faq$Gia đình hoặc bạn bè có thể đến ở không?$faq$,
  $faq$Могут ли родственники или друзья приехать и остаться?$faq$,
  $faq$¿Pueden visitarme y quedarse familiares o amigos?$faq$,
  $faq$Yes, with permission: ₱2,000 per person per night (hotel system — a 2 AM check-in counts from the night before). Outsiders may not enter or stay without permission in advance; visitors are photographed at the front desk and CCTV records 24 hours.$faq$,
  $faq$네, 사전 허가를 받으면 1인 1박 2,000페소예요(호텔 시스템이라 새벽 2시 체크인이면 전날부터 1박으로 계산돼요). 사전 허가 없이 외부인 출입과 체류는 안 돼요. 출입 시 프론트에서 사진을 찍고, CCTV가 24시간 녹화 중이에요.$faq$,
  $faq$はい、事前許可があれば1人1泊2,000ペソです(ホテル方式のため、午前2時のチェックインは前日から1泊と数えます)。事前許可なしの外部者の出入り・滞在はできません。出入り時はフロントで写真を撮り、CCTVで24時間録画しています。$faq$,
  $faq$可以,事先取得許可後每人每晚2,000披索(採飯店制,凌晨2點入住會從前一晚算起)。未經事先許可,外人不得進出或停留。進出時會在櫃檯拍照,CCTV 24小時錄影。$faq$,
  $faq$可以,事先取得许可后每人每晚2,000比索(按酒店制,凌晨2点入住会从前一晚算起)。未经事先许可,外人不得进出或停留。进出时会在前台拍照,CCTV 24小时录像。$faq$,
  $faq$Được, nếu xin phép trước: ₱2,000 mỗi người mỗi đêm (theo kiểu khách sạn — nhận phòng lúc 2 giờ sáng tính từ đêm hôm trước). Người ngoài không được vào hoặc ở lại nếu chưa xin phép; khách sẽ được chụp ảnh ở lễ tân và CCTV ghi hình 24 giờ.$faq$,
  $faq$Да, с разрешением: ₱2,000 с человека за ночь (по гостиничной системе: заезд в 2 часа ночи считается с предыдущей ночи). Посторонним без предварительного разрешения входить и оставаться нельзя; посетителей фотографируют на ресепшене, CCTV ведёт запись 24 часа.$faq$,
  $faq$Sí, con permiso previo: ₱2,000 por persona y noche (sistema hotelero: una llegada a las 2 AM cuenta desde la noche anterior). Las personas de fuera no pueden entrar ni quedarse sin permiso previo; en recepción se les toma una foto y las cámaras graban las 24 horas.$faq$,
  $faq$visitor guest family friend stay overnight 방문 가족 지인 외부인 숙박 손님 訪問 家族 友人 宿泊 訪客 访客 家人 朋友 khách gia đình bạn bè ở lại гости родственники друзья visita familia amigos quedarse$faq$,
  true,
  3250
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can family or friends visit and stay?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$What is the schedule for my first days?$faq$,
  $faq$입교 첫날 일정은 어떻게 돼요?$faq$,
  $faq$最初の数日のスケジュールは?$faq$,
  $faq$剛入學幾天的行程是?$faq$,
  $faq$刚入学几天的安排是?$faq$,
  $faq$Lịch những ngày đầu thế nào?$faq$,
  $faq$Какое расписание в первые дни?$faq$,
  $faq$¿Cuál es el horario de los primeros días?$faq$,
  $faq$Day 1: 9:00–11:00 placement (level) test; 10:30–12:00 orientation (guardians only); 11:45–1:00 lunch (meet in the 1st floor lobby); 1:00–4:30 photos in the Encanto lobby (for SSP), then SM Seaside Mall (optional) to exchange money for the local fees and shop. Bring your passport if you exchange money at SM Seaside (private money changers in front of J Park need no ID; count your cash again). Be back at the meeting point (Mountain Wing) by 4:55 PM; after 5:00 PM you must take a taxi or Grab back yourself.
Day 2: 7:45–8:20 breakfast; 8:20 meet at the cafe in front of the office — your SA teacher shows your classroom and gives your test result and timetable; 8:40 classes start. SA teachers also teach, so please be on time at 8:20.
Pay all local fees in full by day 2.$faq$,
  $faq$1일차: 09:00~11:00 레벨테스트, 10:30~12:00 오리엔테이션(보호자만 참가), 11:45~13:00 점심(1층 로비 집합 후 이동), 13:00~16:30 엔칸토 로비에서 사진 촬영(SSP용) 후 SM Seaside 몰(선택) — 환전(현지 납부비), 쇼핑, 장보기. SM Seaside에서 환전하려면 여권 원본이 필요해요(J Park 앞 사설 환전소는 신분증 불필요, 현금은 다시 확인하세요). 16:55까지 집결지(Mountain Wing)로 오세요. 17:00가 넘으면 각자 택시(그랩)로 돌아와야 해요.
2일차: 07:45~08:20 아침 식사, 08:20 오피스 앞 카페에 모이면 SA 선생님이 강의실을 확인해 주고 시험 결과와 시간표를 나눠 줘요. 08:40 수업 시작. SA 선생님도 수업이 있으니 08:20까지 꼭 와 주세요.
현지 납부비는 2일차까지 일시불로 완납해야 해요.$faq$,
  $faq$1日目:9:00〜11:00 レベルテスト、10:30〜12:00 オリエンテーション(保護者のみ)、11:45〜13:00 昼食(1階ロビー集合)、13:00〜16:30 エンカントロビーで写真撮影(SSP用)の後、SM Seasideモール(任意)で両替(現地費用)・買い物。SM Seasideで両替するにはパスポート原本が必要です(J Park前の私設両替所は身分証不要、現金は再確認を)。16:55までに集合場所(Mountain Wing)へ。17:00を過ぎたら各自タクシー(Grab)で戻ってください。
2日目:7:45〜8:20 朝食、8:20 オフィス前のカフェに集合 — SA先生が教室を案内し、テスト結果と時間割を渡します。8:40 授業開始。SA先生も授業があるので8:20に必ず来てください。
現地費用は2日目までに一括で全額支払ってください。$faq$,
  $faq$第1天:9:00–11:00 分級考試;10:30–12:00 說明會(僅監護人參加);11:45–13:00 午餐(在1樓大廳集合);13:00–16:30 在 Encanto 大廳拍照(SSP 用),之後可去 SM Seaside 購物中心(自由參加)換錢(當地費用)、購物。在 SM Seaside 換錢需要護照正本(J Park 前的民間換匯所不需證件,請再次確認現金)。16:55 前回到集合地點(Mountain Wing);超過17:00 請自行搭計程車(Grab)回校。
第2天:7:45–8:20 早餐;8:20 到辦公室前的咖啡廳集合,SA 老師會帶你確認教室並發考試結果和課表;8:40 開始上課。SA 老師也有課,請務必8:20準時到。
當地費用須在第2天前一次繳清。$faq$,
  $faq$第1天:9:00–11:00 分级考试;10:30–12:00 说明会(仅监护人参加);11:45–13:00 午餐(在1楼大厅集合);13:00–16:30 在 Encanto 大厅拍照(SSP 用),之后可去 SM Seaside 商场(自由参加)换钱(当地费用)、购物。在 SM Seaside 换钱需要护照原件(J Park 前的私人换汇点不需证件,请再次确认现金)。16:55 前回到集合地点(Mountain Wing);超过17:00 请自行打车(Grab)回校。
第2天:7:45–8:20 早餐;8:20 到办公室前的咖啡厅集合,SA 老师会带你确认教室并发考试结果和课表;8:40 开始上课。SA 老师也有课,请务必8:20准时到。
当地费用须在第2天前一次性缴清。$faq$,
  $faq$Ngày 1: 9:00–11:00 kiểm tra đầu vào; 10:30–12:00 định hướng (chỉ người giám hộ); 11:45–13:00 ăn trưa (tập trung ở sảnh tầng 1); 13:00–16:30 chụp ảnh ở sảnh Encanto (cho SSP), sau đó đi SM Seaside (tùy chọn) đổi tiền nộp phí địa phương và mua sắm. Đổi tiền ở SM Seaside cần hộ chiếu gốc (quầy đổi tiền trước J Park không cần giấy tờ, nhớ đếm lại tiền). Về điểm tập trung (Mountain Wing) trước 16:55; sau 17:00 phải tự đi taxi/Grab về.
Ngày 2: 7:45–8:20 ăn sáng; 8:20 tập trung ở quán cà phê trước văn phòng — giáo viên SA chỉ phòng học, phát kết quả kiểm tra và thời khóa biểu; 8:40 bắt đầu học. Giáo viên SA cũng có lớp, nên hãy có mặt đúng 8:20.
Nộp đủ phí địa phương trước hết ngày 2.$faq$,
  $faq$День 1: 9:00–11:00 тест на уровень; 10:30–12:00 ориентация (только для опекунов); 11:45–13:00 обед (сбор в лобби 1-го этажа); 13:00–16:30 фото в лобби Encanto (для SSP), затем по желанию SM Seaside — обмен денег на местные сборы и покупки. Для обмена в SM Seaside нужен оригинал паспорта (в частных обменниках у J Park документ не нужен, пересчитывайте деньги). Вернитесь к месту сбора (Mountain Wing) к 16:55; после 17:00 добирайтесь сами на такси или Grab.
День 2: 7:45–8:20 завтрак; в 8:20 сбор в кафе перед офисом — SA-учитель покажет класс и выдаст результаты теста и расписание; в 8:40 начало занятий. SA-учителя тоже ведут уроки, поэтому приходите ровно к 8:20.
Все местные сборы нужно оплатить полностью до конца 2-го дня.$faq$,
  $faq$Día 1: 9:00–11:00 prueba de nivel; 10:30–12:00 orientación (solo tutores); 11:45–13:00 almuerzo (reunión en el vestíbulo de la planta 1); 13:00–16:30 fotos en el vestíbulo de Encanto (para el SSP) y luego SM Seaside (opcional) para cambiar dinero para las tasas locales y comprar. Para cambiar en SM Seaside necesitas el pasaporte original (las casas de cambio frente a J Park no piden documento; vuelve a contar el dinero). Vuelve al punto de encuentro (Mountain Wing) antes de las 16:55; después de las 17:00 debes volver en taxi o Grab por tu cuenta.
Día 2: 7:45–8:20 desayuno; 8:20 reunión en la cafetería frente a la oficina — tu profesor SA te muestra el aula y te da el resultado y el horario; 8:40 empiezan las clases. Los profesores SA también dan clase, así que llega puntual a las 8:20.
Paga todas las tasas locales antes de terminar el día 2.$faq$,
  $faq$first day schedule orientation level test placement timetable day 1 day 2 첫날 일정 오리엔테이션 레벨테스트 시간표 입교 初日 スケジュール オリエンテーション 第一天 行程 安排 分級 分级 ngày đầu lịch первый день расписание primer día horario$faq$,
  true,
  3210
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What is the schedule for my first days?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$How long is a class?$faq$,
  $faq$수업 시간은 몇 분이에요?$faq$,
  $faq$授業は何分ですか?$faq$,
  $faq$一堂課多久?$faq$,
  $faq$一节课多长时间?$faq$,
  $faq$Một tiết học bao lâu?$faq$,
  $faq$Сколько длится урок?$faq$,
  $faq$¿Cuánto dura una clase?$faq$,
  $faq$Classes are Monday to Friday. Each class is 45 minutes followed by a 5-minute break (a 90-minute section is followed by a 10-minute break). There are no classes on Philippine holidays. No eating in classrooms (water and drinks are OK). Class and teacher assignment is decided by the school based on your level test and teacher schedules.$faq$,
  $faq$수업은 월~금 주 5일이에요. 수업 45분 후 5분 휴식이에요(90분 섹션 후에는 10분 휴식). 필리핀 공휴일에는 수업이 없어요. 교실에서는 음식을 먹을 수 없어요(물, 음료수는 가능). 수업과 강사 배정은 레벨테스트와 선생님 스케줄에 맞춰 학원이 정해요.$faq$,
  $faq$授業は月〜金の週5日です。1コマ45分の後に5分休憩(90分のセクションの後は10分休憩)。フィリピンの祝日は授業がありません。教室での飲食は禁止(水・飲み物は可)。授業と講師の割り当てはレベルテストと講師のスケジュールに合わせて学校が決めます。$faq$,
  $faq$每週一至週五上課。每堂課45分鐘,下課休息5分鐘(90分鐘一節後休息10分鐘)。菲律賓國定假日不上課。教室內禁止吃東西(水和飲料可以)。課程和老師由學校依分級考試和老師時間安排。$faq$,
  $faq$每周一至周五上课。每节课45分钟,课后休息5分钟(90分钟一节后休息10分钟)。菲律宾法定假日不上课。教室内禁止吃东西(水和饮料可以)。课程和老师由学校根据分级考试和老师时间安排。$faq$,
  $faq$Học từ thứ Hai đến thứ Sáu. Mỗi tiết 45 phút, nghỉ 5 phút (sau mỗi buổi 90 phút nghỉ 10 phút). Ngày lễ Philippines không có lớp. Không ăn trong lớp (nước và đồ uống được phép). Lớp và giáo viên do trường xếp theo bài kiểm tra trình độ và lịch giáo viên.$faq$,
  $faq$Занятия с понедельника по пятницу. Урок длится 45 минут, затем 5 минут перерыв (после 90-минутного блока — 10 минут). В филиппинские праздники занятий нет. Есть в классах нельзя (вода и напитки можно). Уроки и учителей назначает школа по результатам теста и расписанию учителей.$faq$,
  $faq$Las clases son de lunes a viernes. Cada clase dura 45 minutos con 5 minutos de descanso (tras una sección de 90 minutos, 10 minutos). No hay clases en festivos filipinos. No se come en las aulas (agua y bebidas sí). La escuela asigna las clases y profesores según tu prueba de nivel y el horario de los profesores.$faq$,
  $faq$class length minutes break 45 holiday 수업시간 몇분 쉬는시간 휴식 공휴일 授業時間 休憩 祝日 上課時間 上课时间 休息 假日 tiết học giờ nghỉ ngày lễ урок перерыв праздник clase duración descanso festivo$faq$,
  true,
  3220
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How long is a class?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$What happens if I am late or absent?$faq$,
  $faq$지각하거나 결석하면 어떻게 돼요?$faq$,
  $faq$遅刻・欠席するとどうなりますか?$faq$,
  $faq$遲到或缺課會怎樣?$faq$,
  $faq$迟到或缺课会怎样?$faq$,
  $faq$Đi muộn hoặc vắng mặt thì sao?$faq$,
  $faq$Что будет, если я опоздаю или пропущу урок?$faq$,
  $faq$¿Qué pasa si llego tarde o falto?$faq$,
  $faq$If you are more than 5 minutes late, you are marked absent and cannot join that class. For 1:1 classes, if you are absent without notice for 5 days or more in a row, you lose your right to that teacher.$faq$,
  $faq$수업 시작 후 5분을 넘겨 지각하면 결석 처리되고 그 수업에 들어갈 수 없어요. 1:1 수업은 5일 이상 연속으로 무단결석하면 그 선생님에 대한 권리가 없어져요.$faq$,
  $faq$授業開始から5分を超えて遅刻すると欠席扱いになり、その授業には参加できません。1:1授業で5日以上連続して無断欠席すると、その先生の授業を受ける権利がなくなります。$faq$,
  $faq$上課後遲到超過5分鐘算缺課,不能進教室。1:1課程連續無故缺課5天以上,會失去該老師的上課權利。$faq$,
  $faq$上课后迟到超过5分钟算缺课,不能进教室。1:1课程连续无故缺课5天以上,会失去该老师的上课权利。$faq$,
  $faq$Đi muộn quá 5 phút sẽ bị tính vắng và không được vào lớp đó. Với lớp 1:1, nếu vắng không phép từ 5 ngày liên tiếp trở lên, bạn mất quyền học với giáo viên đó.$faq$,
  $faq$При опоздании более чем на 5 минут вам ставят пропуск и на урок не пускают. Если пропустить индивидуальные (1:1) уроки без предупреждения 5 дней подряд или больше, вы теряете право на этого учителя.$faq$,
  $faq$Si llegas más de 5 minutos tarde, se marca falta y no puedes entrar a esa clase. En clases 1:1, si faltas sin avisar 5 días seguidos o más, pierdes el derecho a ese profesor.$faq$,
  $faq$late absent attendance tardy 5 minutes 지각 결석 출석 무단결석 遅刻 欠席 出席 遲到 迟到 缺課 缺课 đi muộn vắng mặt опоздание пропуск llegar tarde falta$faq$,
  true,
  3230
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What happens if I am late or absent?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$How do I change my class or teacher?$faq$,
  $faq$수업이나 선생님을 바꾸고 싶어요.$faq$,
  $faq$授業や先生を変えたいです。$faq$,
  $faq$想換課或換老師。$faq$,
  $faq$想换课或换老师。$faq$,
  $faq$Tôi muốn đổi lớp hoặc giáo viên.$faq$,
  $faq$Как сменить урок или учителя?$faq$,
  $faq$¿Cómo cambio de clase o de profesor?$faq$,
  $faq$- You can change classes 1 week after you get your timetable (no same-day changes for personal reasons).
- To change teachers, check the teacher list on the board before Thursday 12 PM and choose 3 teachers. Talk with your SA teacher, fill in the change form and submit it on Thursday 9:00 AM–6:00 PM.
- If students choose the same teacher, priority goes by attendance for that week.
- There is no extra charge, but the class type cannot change (e.g. 1:4/1:8 group → 1:1 is not possible; you can drop a group class and add a paid 1:1).
- Check your new timetable on the board on Friday afternoon. If you lose out on priority, another available teacher is assigned.$faq$,
  $faq$- 시간표를 받고 1주 후부터 수업 변경이 가능해요(개인 사유로 당일 변경은 안 돼요).
- 선생님을 바꾸려면 목요일 낮 12시 전에 게시판의 선생님 리스트를 보고 3명을 고르세요. SA 선생님과 면담 후 변경 신청서를 써서 목요일 09:00~18:00에 제출하면 돼요.
- 같은 선생님을 고른 학생이 있으면 1주간 출석률이 높은 학생이 우선이에요.
- 추가 비용은 없지만 수업 구성은 바꿀 수 없어요(예: 1:4/1:8 그룹 → 1:1 불가. 그룹 수업을 포기하고 1:1을 추가 신청하는 건 가능하며 추가 수업료가 있어요).
- 바뀐 시간표는 금요일 오후 게시판에서 확인하세요. 우선순위에서 밀리면 다른 가능한 선생님으로 배정돼요.$faq$,
  $faq$- 時間割を受け取って1週間後から授業変更ができます(個人的な理由での当日変更は不可)。
- 先生を変えるには、木曜日の正午までに掲示板の先生リストを見て3人選んでください。SA先生と面談後、変更申請書を書いて木曜日 9:00〜18:00 に提出します。
- 同じ先生を選んだ学生がいる場合は、1週間の出席率で優先順位が決まります。
- 追加費用はありませんが、授業構成は変えられません(例:1:4/1:8グループ → 1:1 は不可。グループ授業をやめて有料の1:1を追加するのは可)。
- 新しい時間割は金曜日の午後に掲示板で確認してください。優先順位で外れた場合は、他の空いている先生が割り当てられます。$faq$,
  $faq$- 拿到課表1週後才能換課(不能因個人原因當天更換)。
- 想換老師,請在週四中午12點前看佈告欄的老師名單並選3位,和 SA 老師面談後填寫變更申請表,於週四 9:00–18:00 提交。
- 若多位學生選同一位老師,以該週出席率決定優先順序。
- 不需額外費用,但不能改變課程類型(例:1:4/1:8 團體課 → 1:1 不行;可放棄團體課另外付費加選1:1)。
- 週五下午在佈告欄確認新課表。若順位落後,會改配其他可排的老師。$faq$,
  $faq$- 拿到课表1周后才能换课(不能因个人原因当天更换)。
- 想换老师,请在周四中午12点前看公告栏的老师名单并选3位,和 SA 老师面谈后填写变更申请表,于周四 9:00–18:00 提交。
- 若多位学生选同一位老师,以该周出勤率决定优先顺序。
- 不需额外费用,但不能改变课程类型(例:1:4/1:8 小组课 → 1:1 不行;可放弃小组课另外付费加选1:1)。
- 周五下午在公告栏确认新课表。若排序靠后,会改配其他可排的老师。$faq$,
  $faq$- Có thể đổi lớp sau 1 tuần kể từ khi nhận thời khóa biểu (không đổi trong ngày vì lý do cá nhân).
- Muốn đổi giáo viên, xem danh sách giáo viên trên bảng tin trước 12 giờ trưa thứ Năm và chọn 3 người. Gặp giáo viên SA, điền đơn đổi và nộp vào thứ Năm 9:00–18:00.
- Nếu nhiều học viên chọn cùng giáo viên, ưu tiên theo tỷ lệ chuyên cần trong tuần đó.
- Không mất phí, nhưng không đổi được loại lớp (vd. nhóm 1:4/1:8 → 1:1 không được; có thể bỏ lớp nhóm và đăng ký thêm 1:1 có phí).
- Xem thời khóa biểu mới trên bảng tin chiều thứ Sáu. Nếu không được ưu tiên, bạn sẽ được xếp giáo viên khác còn trống.$faq$,
  $faq$- Менять уроки можно через неделю после получения расписания (в тот же день по личным причинам нельзя).
- Чтобы сменить учителя, до четверга 12:00 посмотрите список учителей на доске и выберите 3. Поговорите с SA-учителем, заполните форму и сдайте её в четверг 9:00–18:00.
- Если несколько студентов выбрали одного учителя, приоритет — по посещаемости за неделю.
- Доплаты нет, но тип урока менять нельзя (например, группа 1:4/1:8 → 1:1 нельзя; можно отказаться от группы и добавить платный 1:1).
- Новое расписание смотрите на доске в пятницу после обеда. Если вам не хватило приоритета, назначат другого свободного учителя.$faq$,
  $faq$- Puedes cambiar de clase 1 semana después de recibir el horario (no hay cambios el mismo día por motivos personales).
- Para cambiar de profesor, mira la lista en el tablón antes del jueves a las 12:00 y elige 3. Habla con tu profesor SA, rellena el formulario y entrégalo el jueves de 9:00 a 18:00.
- Si varios eligen al mismo profesor, tiene prioridad quien tenga mejor asistencia esa semana.
- No hay coste extra, pero no se puede cambiar el tipo de clase (p. ej. grupo 1:4/1:8 → 1:1 no; puedes dejar el grupo y añadir una 1:1 de pago).
- Mira tu nuevo horario en el tablón el viernes por la tarde. Si no tienes prioridad, se te asigna otro profesor disponible.$faq$,
  $faq$change class teacher timetable schedule switch thursday 수업 변경 선생님 변경 시간표 바꾸기 목요일 授業変更 先生変更 時間割 換課 换课 換老師 换老师 課表 课表 đổi lớp đổi giáo viên сменить учителя расписание cambiar profesor clase horario$faq$,
  true,
  3240
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How do I change my class or teacher?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$Can I add extra 1:1 classes?$faq$,
  $faq$1:1 수업을 추가로 들을 수 있어요?$faq$,
  $faq$1:1授業を追加できますか?$faq$,
  $faq$可以加選1:1課嗎?$faq$,
  $faq$可以加选1:1课吗?$faq$,
  $faq$Tôi có thể học thêm lớp 1:1 không?$faq$,
  $faq$Можно добавить индивидуальные уроки?$faq$,
  $faq$¿Puedo añadir clases 1:1 extra?$faq$,
  $faq$Yes, if a teacher is available at the time you want. Day class: 5 times a week ₱5,000. Night class: 3 times a week ₱3,000, 7:00–8:35 PM, no night class on Thursday (level test) or Friday (graduation). Charged by the week; no refund if you change your mind.$faq$,
  $faq$네, 원하는 시간에 선생님 배정이 가능하면 신청할 수 있어요. 주간 수업: 주 5회 5,000페소. 야간 수업: 주 3회 3,000페소, 19:00~20:35, 목요일(레벨테스트)과 금요일(졸업식)은 야간 수업이 없어요. 1주 단위로 계산하고, 마음이 바뀌어도 환불은 안 돼요.$faq$,
  $faq$はい、希望の時間に先生の割り当てが可能なら申し込めます。日中クラス:週5回 5,000ペソ。夜間クラス:週3回 3,000ペソ、19:00〜20:35、木曜(レベルテスト)と金曜(卒業式)は夜間クラスなし。1週間単位で計算し、気が変わっても返金はできません。$faq$,
  $faq$可以,想要的時段有老師可排就能申請。白天課:每週5次5,000披索。夜間課:每週3次3,000披索,19:00–20:35,週四(分級考試)和週五(結業式)沒有夜間課。以週計算,改變主意不退費。$faq$,
  $faq$可以,想要的时段有老师可排就能申请。白天课:每周5次5,000比索。夜间课:每周3次3,000比索,19:00–20:35,周四(分级考试)和周五(结业典礼)没有夜间课。按周计算,改变主意不退费。$faq$,
  $faq$Được, nếu có giáo viên trống vào giờ bạn muốn. Lớp ban ngày: 5 buổi/tuần ₱5,000. Lớp buổi tối: 3 buổi/tuần ₱3,000, 19:00–20:35, không có lớp tối thứ Năm (kiểm tra trình độ) và thứ Sáu (lễ tốt nghiệp). Tính theo tuần; đổi ý không được hoàn tiền.$faq$,
  $faq$Да, если в нужное время есть свободный учитель. Дневные: 5 раз в неделю ₱5,000. Вечерние: 3 раза в неделю ₱3,000, 19:00–20:35; в четверг (тест) и пятницу (выпускной) вечерних уроков нет. Оплата понедельно; если передумаете, деньги не возвращаются.$faq$,
  $faq$Sí, si hay un profesor disponible a la hora que quieres. Clase de día: 5 veces por semana ₱5,000. Clase de noche: 3 veces por semana ₱3,000, 19:00–20:35; no hay clase nocturna el jueves (prueba de nivel) ni el viernes (graduación). Se cobra por semana; no hay reembolso si cambias de idea.$faq$,
  $faq$extra class additional 1:1 night class price 추가수업 1:1 추가 야간수업 나이트클래스 비용 追加授業 夜間 加課 加课 夜間課 夜间课 học thêm lớp tối дополнительный урок вечерний clase extra nocturna$faq$,
  true,
  3250
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can I add extra 1:1 classes?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$What if my teacher is absent?$faq$,
  $faq$선생님이 결석하면 어떻게 돼요?$faq$,
  $faq$先生が休んだらどうなりますか?$faq$,
  $faq$老師缺課怎麼辦?$faq$,
  $faq$老师缺课怎么办?$faq$,
  $faq$Nếu giáo viên vắng thì sao?$faq$,
  $faq$Что если учитель не пришёл?$faq$,
  $faq$¿Y si mi profesor falta?$faq$,
  $faq$A sub-teacher is assigned; absent teachers are posted on the board. If no teacher comes 5 minutes after the class starts, ask a Team Leader. When your teacher is on regular leave, a sub-teacher takes the class or you can change teachers right away. If a newly assigned teacher is absent 2 days or more, the teacher is changed immediately.$faq$,
  $faq$담당 선생님이 결석하면 Sub-teacher가 배정되고, 결석한 선생님은 게시판에 붙어요. 수업 시작 5분 후에도 선생님이 안 오면 팀 리더에게 문의하세요. 선생님의 정기 휴가 때는 Sub-teacher가 진행하거나 바로 선생님을 바꿀 수 있어요. 처음 배정받은 선생님이 이틀 이상 결석하면 즉시 교체해요.$faq$,
  $faq$担当の先生が休むとサブティーチャーが割り当てられ、欠席の先生は掲示板に貼り出されます。授業開始5分後も先生が来なければチームリーダーに聞いてください。先生の定期休暇の時はサブティーチャーが担当するか、すぐに先生を変更できます。最初に割り当てられた先生が2日以上休んだら、すぐに交代します。$faq$,
  $faq$老師缺課會安排代課老師,缺課老師名單會貼在佈告欄。上課5分鐘後老師還沒來,請找 Team Leader。老師定期休假時,由代課老師上課或可馬上換老師。剛分配的老師缺課2天以上會立即更換。$faq$,
  $faq$老师缺课会安排代课老师,缺课老师名单会贴在公告栏。上课5分钟后老师还没来,请找 Team Leader。老师定期休假时,由代课老师上课或可马上换老师。刚分配的老师缺课2天以上会立即更换。$faq$,
  $faq$Sẽ có giáo viên dạy thay; giáo viên vắng được dán trên bảng tin. Nếu 5 phút sau giờ học giáo viên chưa đến, hãy hỏi Team Leader. Khi giáo viên nghỉ phép định kỳ, giáo viên thay sẽ dạy hoặc bạn có thể đổi giáo viên ngay. Nếu giáo viên mới được xếp vắng từ 2 ngày trở lên, sẽ đổi ngay.$faq$,
  $faq$Назначается замещающий учитель; отсутствующие учителя вывешиваются на доске. Если через 5 минут после начала учителя нет, обратитесь к Team Leader. Если учитель в плановом отпуске, урок ведёт замена или можно сразу сменить учителя. Если только что назначенный учитель пропустил 2 дня и больше, его сразу меняют.$faq$,
  $faq$Se asigna un profesor sustituto; los profesores ausentes se publican en el tablón. Si nadie llega 5 minutos después de empezar, pregunta a un Team Leader. Si tu profesor está de vacaciones, da la clase un sustituto o puedes cambiar de profesor enseguida. Si un profesor recién asignado falta 2 días o más, se cambia de inmediato.$faq$,
  $faq$teacher absent sub teacher substitute no teacher team leader 선생님 결석 대체 서브티처 팀리더 先生 休み 代わり 老師缺課 老师缺课 代課 代课 giáo viên vắng dạy thay учитель отсутствует замена profesor ausente sustituto$faq$,
  true,
  3260
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What if my teacher is absent?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$When is the mock test?$faq$,
  $faq$모의시험은 언제 봐요?$faq$,
  $faq$模擬試験はいつですか?$faq$,
  $faq$模擬考什麼時候?$faq$,
  $faq$模拟考什么时候?$faq$,
  $faq$Thi thử khi nào?$faq$,
  $faq$Когда пробный тест?$faq$,
  $faq$¿Cuándo es el examen de prueba?$faq$,
  $faq$Every Thursday at 7:00 PM (the date can change with the campus schedule). Check the test room before it starts; you cannot enter after it starts. Results (level-up) and score sheets come out on Friday, and your test is reviewed in your Monday 1:1 class.
Based on 4 weeks, weeks 2 and 4 are required (weeks 1 and 3 are optional but recommended). Regular students who miss a required test get a warning. If you can't take it (e.g. you are sick), tell a manager at the office.$faq$,
  $faq$매주 목요일 오후 7시에 봐요(캠퍼스 일정에 따라 바뀔 수 있어요). 시작 전에 시험 장소를 꼭 확인하세요. 시작 후에는 입장할 수 없어요. 결과(레벨업) 확인과 결과지 배포는 금요일이고, 월요일 1:1 수업 때 시험 리뷰를 해요.
4주 기준으로 2주차와 4주차는 필수예요(1·3주차는 선택이지만 가능하면 참여하세요). Regular 학생이 필수 시험을 안 보면 경고를 받아요. 아파서 못 보면 오피스에 와서 매니저에게 알려 주세요.$faq$,
  $faq$毎週木曜日の午後7時です(キャンパスの日程で変わることがあります)。開始前に試験会場を必ず確認してください。開始後は入室できません。結果(レベルアップ)と結果用紙は金曜日、月曜日の1:1授業で試験の復習をします。
4週間のうち2週目と4週目は必須です(1・3週目は任意ですがなるべく参加を)。レギュラー学生が必須の試験を受けないと警告になります。体調不良などで受けられない場合はオフィスでマネージャーに伝えてください。$faq$,
  $faq$每週四晚上7點(可能依校區行程調整)。考前請確認考場,開考後不能入場。成績(升級)和成績單週五公布,週一1:1課會檢討考試。
以4週為準,第2週和第4週必考(第1、3週可選,但盡量參加)。Regular 學生缺考必考場次會被警告。生病等無法應考請到辦公室告知經理。$faq$,
  $faq$每周四晚上7点(可能根据校区安排调整)。考前请确认考场,开考后不能入场。成绩(升级)和成绩单周五公布,周一1:1课会讲评考试。
以4周为准,第2周和第4周必考(第1、3周可选,但尽量参加)。Regular 学生缺考必考场次会被警告。生病等无法参加请到办公室告知经理。$faq$,
  $faq$Mỗi thứ Năm lúc 19:00 (có thể thay đổi theo lịch trường). Kiểm tra phòng thi trước; đã bắt đầu thì không được vào. Kết quả (lên trình độ) và phiếu điểm có vào thứ Sáu, bài thi được chữa trong lớp 1:1 thứ Hai.
Tính theo 4 tuần, tuần 2 và tuần 4 là bắt buộc (tuần 1, 3 tùy chọn nhưng nên tham gia). Học viên Regular bỏ bài bắt buộc sẽ bị cảnh cáo. Nếu không thể thi (vd. ốm), hãy báo quản lý ở văn phòng.$faq$,
  $faq$Каждый четверг в 19:00 (дата может меняться по графику кампуса). Заранее проверьте аудиторию; после начала вход запрещён. Результаты (повышение уровня) и бланки — в пятницу, разбор теста — на индивидуальном уроке в понедельник.
Из 4 недель обязательны 2-я и 4-я (1-я и 3-я по желанию, но лучше участвовать). Студенты Regular, пропустившие обязательный тест, получают предупреждение. Если не можете прийти (например, болеете), сообщите менеджеру в офисе.$faq$,
  $faq$Cada jueves a las 19:00 (la fecha puede cambiar según el calendario del campus). Comprueba el aula antes; no se puede entrar una vez empezado. Los resultados (subida de nivel) y las hojas salen el viernes, y el examen se repasa en tu clase 1:1 del lunes.
De cada 4 semanas, la 2.ª y la 4.ª son obligatorias (la 1.ª y la 3.ª son opcionales, pero conviene ir). Los estudiantes Regular que falten a una obligatoria reciben una advertencia. Si no puedes hacerlo (p. ej. enfermo), avisa a un mánager en la oficina.$faq$,
  $faq$mock test exam weekly test thursday level up result 모의시험 모의고사 시험 목요일 레벨업 결과 模擬試験 テスト 模擬考 模拟考 考試 考试 thi thử kiểm tra пробный тест экзамен examen de prueba$faq$,
  true,
  3270
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$When is the mock test?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$Are there classes on holidays?$faq$,
  $faq$공휴일에도 수업이 있어요?$faq$,
  $faq$祝日も授業がありますか?$faq$,
  $faq$國定假日有上課嗎?$faq$,
  $faq$法定假日有课吗?$faq$,
  $faq$Ngày lễ có học không?$faq$,
  $faq$Есть ли занятия в праздники?$faq$,
  $faq$¿Hay clases en festivos?$faq$,
  $faq$There are no regular classes on Philippine holidays. Instead, free B.E.S.T classes may open in the morning and afternoon (3 hours each). Joining is optional and open to everyone.$faq$,
  $faq$필리핀 공휴일에는 정규 수업이 없어요. 대신 무료 B.E.S.T 클래스가 오전·오후(3시간씩) 열릴 수 있어요. 참가는 자유이고 누구나 들을 수 있어요.$faq$,
  $faq$フィリピンの祝日は通常授業がありません。代わりに無料のB.E.S.Tクラスが午前・午後(各3時間)に開かれることがあります。参加は自由で、誰でも受けられます。$faq$,
  $faq$菲律賓國定假日沒有正規課程,但可能會開免費的 B.E.S.T 課,上午和下午各3小時,自由參加,所有人都可上。$faq$,
  $faq$菲律宾法定假日没有正规课程,但可能会开免费的 B.E.S.T 课,上午和下午各3小时,自由参加,所有人都可以上。$faq$,
  $faq$Ngày lễ Philippines không có lớp chính khóa. Thay vào đó có thể mở lớp B.E.S.T miễn phí buổi sáng và chiều (mỗi buổi 3 tiếng). Tham gia tùy ý, ai cũng được.$faq$,
  $faq$В филиппинские праздники обычных занятий нет. Вместо них могут открыться бесплатные классы B.E.S.T утром и днём (по 3 часа). Участие по желанию, для всех.$faq$,
  $faq$En los festivos filipinos no hay clases normales. En su lugar pueden abrirse clases B.E.S.T gratuitas por la mañana y por la tarde (3 horas cada una). Son opcionales y abiertas a todos.$faq$,
  $faq$holiday class best class special class public holiday 공휴일 휴일 수업 베스트클래스 스페셜클래스 祝日 授業 假日 上課 上课 ngày lễ lớp học праздник занятия festivo clases$faq$,
  true,
  3280
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Are there classes on holidays?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$What are the BEST programs (BINGO, RED DIARY, I CAN TALK)?$faq$,
  $faq$BEST 프로그램(빙고, 레드 다이어리, I CAN TALK)이 뭐예요?$faq$,
  $faq$BESTプログラム(ビンゴ、レッドダイアリー、I CAN TALK)とは?$faq$,
  $faq$BEST 課程(BINGO、RED DIARY、I CAN TALK)是什麼?$faq$,
  $faq$BEST 项目(BINGO、RED DIARY、I CAN TALK)是什么?$faq$,
  $faq$Chương trình BEST (BINGO, RED DIARY, I CAN TALK) là gì?$faq$,
  $faq$Что такое программы BEST (BINGO, RED DIARY, I CAN TALK)?$faq$,
  $faq$¿Qué son los programas BEST (BINGO, RED DIARY, I CAN TALK)?$faq$,
  $faq$BEST in Encanto (Boosting English Skills Together):
- Student care: your teachers, Team Leader and SA teacher share your test results and class feedback, and adjust your classes (feedback to parents on request).
- BEST BINGO (Starters–PET levels): write a short essay on each of the 25 topics; RFS level completes 25 missions. Reviewed in 1:1 R/W class; a gift for every 5 lines completed.
- RED DIARY (adult students): write a diary every weekday for 20 days, reviewed in 1:1 class; a gift when you finish 20.
- ENCANTO I CAN TALK (optional, all levels): English interviews with teachers during break times only (5–20 topics by level); finish to get a certificate and an ice cream coupon.$faq$,
  $faq$BEST in Encanto(Boosting English Skills Together):
- 학생 집중 관리: 수업 선생님, 팀 리더, SA 선생님이 시험 결과와 수업 피드백을 공유하고 수업을 조정해요(부모님 요청 시 피드백 제공).
- BEST BINGO(Starters~PET 레벨): 빙고 25칸 토픽마다 영작문을 써요. RFS 레벨은 25칸 미션을 완료해요. 1:1 R/W 수업 때 리뷰하고, 5줄 완성할 때마다 기념품을 줘요.
- RED DIARY(성인 학생): 평일 매일 영작문, 총 20일. 1:1 수업 때 리뷰하고 20개 완성 시 기념품 증정.
- ENCANTO I CAN TALK(옵션, 전 레벨): 쉬는 시간에만 선생님과 영어 인터뷰(레벨별 토픽 5~20개). 완성하면 수료증과 아이스크림 쿠폰을 줘요.$faq$,
  $faq$BEST in Encanto(Boosting English Skills Together):
- 学生集中管理:授業の先生、チームリーダー、SA先生がテスト結果と授業のフィードバックを共有し、授業を調整します(保護者の希望でフィードバック提供)。
- BEST BINGO(Starters〜PETレベル):ビンゴ25マスのトピックごとに英作文を書きます。RFSレベルは25マスのミッションを完了。1:1 R/Wの授業で復習し、5列完成ごとに記念品。
- RED DIARY(大人の学生):平日毎日英作文、計20日。1:1授業で復習し、20個完成で記念品。
- ENCANTO I CAN TALK(オプション、全レベル):休み時間だけ先生と英語インタビュー(レベル別トピック5〜20個)。完成すると修了証とアイスクーポン。$faq$,
  $faq$BEST in Encanto(Boosting English Skills Together):
- 學生集中管理:任課老師、Team Leader 和 SA 老師共享考試結果和上課回饋,並調整課程(家長要求時提供回饋)。
- BEST BINGO(Starters–PET 程度):就賓果25格的主題各寫一篇英文作文;RFS 程度完成25格任務。在1:1 R/W 課檢討,每完成5條線送紀念品。
- RED DIARY(成人學生):平日每天寫英文日記,共20天,在1:1課檢討,完成20篇送紀念品。
- ENCANTO I CAN TALK(選擇,全程度):只在下課時間和老師進行英文面試(依程度5–20個主題),完成可獲證書和冰淇淋券。$faq$,
  $faq$BEST in Encanto(Boosting English Skills Together):
- 学生集中管理:任课老师、Team Leader 和 SA 老师共享考试结果和上课反馈,并调整课程(家长要求时提供反馈)。
- BEST BINGO(Starters–PET 级别):就宾果25格的主题各写一篇英文作文;RFS 级别完成25格任务。在1:1 R/W 课讲评,每完成5条线送纪念品。
- RED DIARY(成人学生):工作日每天写英文日记,共20天,在1:1课讲评,完成20篇送纪念品。
- ENCANTO I CAN TALK(可选,全级别):只在课间和老师进行英文面试(按级别5–20个主题),完成可获证书和冰淇淋券。$faq$,
  $faq$BEST in Encanto (Boosting English Skills Together):
- Quản lý học viên: giáo viên, Team Leader và giáo viên SA chia sẻ kết quả kiểm tra, nhận xét lớp học và điều chỉnh lớp (gửi phản hồi cho phụ huynh khi yêu cầu).
- BEST BINGO (trình độ Starters–PET): viết bài luận ngắn cho mỗi chủ đề trong 25 ô; trình độ RFS hoàn thành 25 nhiệm vụ. Chữa trong lớp 1:1 R/W; tặng quà mỗi khi hoàn thành 5 hàng.
- RED DIARY (học viên người lớn): viết nhật ký mỗi ngày thường, 20 ngày, chữa trong lớp 1:1; hoàn thành 20 bài được tặng quà.
- ENCANTO I CAN TALK (tùy chọn, mọi trình độ): phỏng vấn tiếng Anh với giáo viên chỉ vào giờ nghỉ (5–20 chủ đề tùy trình độ); hoàn thành nhận chứng nhận và phiếu kem.$faq$,
  $faq$BEST in Encanto (Boosting English Skills Together):
- Сопровождение: учителя, Team Leader и SA-учитель обмениваются результатами тестов и отзывами и корректируют уроки (по просьбе родителей — обратная связь).
- BEST BINGO (уровни Starters–PET): короткое сочинение на каждую из 25 тем; уровень RFS выполняет 25 заданий. Разбор на уроке 1:1 R/W; подарок за каждые 5 заполненных линий.
- RED DIARY (взрослые студенты): дневник каждый будний день, 20 дней, разбор на уроке 1:1; подарок за 20 записей.
- ENCANTO I CAN TALK (по желанию, все уровни): интервью на английском с учителями только на переменах (5–20 тем по уровню); за выполнение — сертификат и купон на мороженое.$faq$,
  $faq$BEST in Encanto (Boosting English Skills Together):
- Seguimiento: tus profesores, el Team Leader y el profesor SA comparten tus resultados y comentarios y ajustan tus clases (informe a los padres si lo piden).
- BEST BINGO (niveles Starters–PET): escribe un texto sobre cada uno de los 25 temas; el nivel RFS completa 25 misiones. Se revisa en la clase 1:1 R/W; regalo por cada 5 líneas completadas.
- RED DIARY (estudiantes adultos): escribe un diario cada día laborable durante 20 días, revisado en la clase 1:1; regalo al completar 20.
- ENCANTO I CAN TALK (opcional, todos los niveles): entrevistas en inglés con profesores solo en los descansos (5–20 temas según nivel); al terminar, certificado y cupón de helado.$faq$,
  $faq$best program bingo red diary i can talk writing diary interview certificate 베스트 빙고 레드다이어리 아이캔톡 영작문 일기 인터뷰 ビンゴ 日記 賓果 宾果 日記 日记 nhật ký phỏng vấn дневник интервью diario entrevista$faq$,
  true,
  3290
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are the BEST programs (BINGO, RED DIARY, I CAN TALK)?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'academic',
  $faq$Where do I go for family program counselling?$faq$,
  $faq$가족 연수 상담은 어디서 해요?$faq$,
  $faq$家族プログラムの相談はどこでしますか?$faq$,
  $faq$家庭課程要去哪裡諮詢?$faq$,
  $faq$家庭课程去哪里咨询?$faq$,
  $faq$Tư vấn chương trình gia đình ở đâu?$faq$,
  $faq$Где консультация по семейной программе?$faq$,
  $faq$¿Dónde consulto sobre el programa familiar?$faq$,
  $faq$Office Desk 4. The family program is done together with parents: check your children's classes often (too hard? too easy? boring?) and ask for counselling in the same week if there is a problem — raising it a week or more later delays help.
Parents are fully responsible for their children. SMEAG Encanto is not an after-school class or daycare, and the school has no duty to look after children while parents drink or go out.$faq$,
  $faq$오피스 4번 데스크예요. 가족 연수는 부모님과 함께하는 프로그램이니 자녀 수업을 수시로 확인해 주세요(너무 어렵거나 쉽거나 지루한 수업은 없는지). 문제가 있으면 그 주에 바로 상담 신청을 해 주세요. 다음 주 이후에 말하면 도와드리는 게 늦어질 수 있어요.
자녀 관리는 전적으로 부모님 책임이에요. SMEAG 엔칸토는 방과후 교실이나 어린이집이 아니고, 부모님이 음주나 외출하실 때 학원이 아이를 돌볼 의무는 없어요.$faq$,
  $faq$オフィスの4番デスクです。家族プログラムは保護者と一緒に行うプログラムなので、お子さんの授業をこまめに確認してください(難しすぎる・簡単すぎる・退屈な授業はないか)。問題があればその週のうちに相談を申し込んでください。翌週以降だと対応が遅れることがあります。
お子さんの管理は保護者の全責任です。SMEAGエンカントは学童保育や保育園ではなく、保護者の飲酒や外出中にお子さんを見る義務はありません。$faq$,
  $faq$辦公室4號桌。家庭課程是和家長一起進行的,請經常確認孩子的課程(太難?太簡單?無聊?),有問題請在當週申請諮詢,下週以後才提出會延誤協助。
孩子由家長全權負責。SMEAG Encanto 不是安親班或托兒所,家長喝酒或外出時,學校沒有照顧孩子的義務。$faq$,
  $faq$办公室4号桌。家庭课程是和家长一起进行的,请经常确认孩子的课程(太难?太简单?无聊?),有问题请在当周申请咨询,下周以后才提出会延误协助。
孩子由家长全权负责。SMEAG Encanto 不是托管班或幼儿园,家长喝酒或外出时,学校没有照看孩子的义务。$faq$,
  $faq$Bàn số 4 văn phòng. Chương trình gia đình học cùng phụ huynh: hãy thường xuyên kiểm tra lớp của con (quá khó? quá dễ? nhàm chán?) và xin tư vấn ngay trong tuần nếu có vấn đề — để sang tuần sau sẽ chậm được hỗ trợ.
Phụ huynh chịu hoàn toàn trách nhiệm về con. SMEAG Encanto không phải lớp bán trú hay nhà trẻ, trường không có nghĩa vụ trông trẻ khi phụ huynh uống rượu hoặc ra ngoài.$faq$,
  $faq$Стол 4 в офисе. Семейная программа проходит вместе с родителями: регулярно проверяйте уроки детей (не слишком ли сложно, легко, скучно?) и при проблеме просите консультацию на той же неделе — если сказать позже, помощь задержится.
Родители полностью отвечают за детей. SMEAG Encanto — не продлёнка и не детский сад; школа не обязана присматривать за детьми, когда родители пьют или уходят.$faq$,
  $faq$Mesa 4 de la oficina. El programa familiar se hace junto con los padres: revisa a menudo las clases de tus hijos (¿muy difíciles? ¿muy fáciles? ¿aburridas?) y pide asesoría esa misma semana si hay un problema; si lo dices una semana después, la ayuda se retrasa.
Los padres son totalmente responsables de sus hijos. SMEAG Encanto no es una guardería ni actividad extraescolar, y la escuela no tiene obligación de cuidar a los niños mientras los padres beben o salen.$faq$,
  $faq$family program camp counselling consultation parents children kids desk 4 가족연수 패밀리 상담 부모님 자녀 아이 4번 데스크 家族 相談 子ども 家庭 諮詢 咨询 孩子 gia đình tư vấn con семейная программа консультация дети familia asesoría niños$faq$,
  true,
  3300
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Where do I go for family program counselling?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$What are SSP and the SSP I-card?$faq$,
  $faq$SSP와 SSP I-card가 뭐예요?$faq$,
  $faq$SSPとSSP I-cardとは?$faq$,
  $faq$SSP 和 SSP I-card 是什麼?$faq$,
  $faq$SSP 和 SSP I-card 是什么?$faq$,
  $faq$SSP và SSP I-card là gì?$faq$,
  $faq$Что такое SSP и SSP I-card?$faq$,
  $faq$¿Qué son el SSP y la SSP I-card?$faq$,
  $faq$SSP (Special Study Permit): it used to be valid for 6 months, but now it is valid only for your study period (law change). Your study period must be written exactly on the SSP form, so tell us early if you are thinking of extending.
SSP I-card: valid for 1 year from the application date. A card from SMEAG or another language school can be used if it is still valid (with another school's card you may have to pay again if immigration rules change). If you think your SSP I-card is still valid, you must tell us to get the benefit.$faq$,
  $faq$SSP(Special Study Permit): 예전에는 6개월 유효였지만, 지금은 법령 변경으로 공부하는 기간까지만 유효해요. SSP 신청서에 연수 기간을 정확히 써야 하니 연장을 고려 중이면 미리 알려 주세요.
SSP I-card: 신청한 날부터 1년 유효해요. SMEAG뿐 아니라 다른 어학원 카드도 기간 내라면 쓸 수 있어요(다른 어학원 카드는 이민국 규정이 바뀌면 다시 내야 할 수 있어요). SSP I-card가 유효하다고 알고 계시면 반드시 알려 주셔야 혜택을 받을 수 있어요.$faq$,
  $faq$SSP(Special Study Permit):以前は6か月有効でしたが、現在は法改正により勉強する期間のみ有効です。SSP申請書に研修期間を正確に書く必要があるので、延長を考えている場合は早めに教えてください。
SSP I-card:申請日から1年有効です。SMEAGだけでなく他の語学学校のカードも期間内なら使えます(他校のカードは入国管理局の規定が変わると再度支払いが必要な場合があります)。SSP I-cardが有効だと思う場合は、必ず申し出てください。そうしないと適用されません。$faq$,
  $faq$SSP(Special Study Permit):以前有效期6個月,現在因法規變更只在就讀期間有效。SSP 申請表必須準確填寫就讀期間,若考慮延長請提前告知。
SSP I-card:自申請日起有效1年。SMEAG 或其他語言學校的卡在有效期內都能用(他校的卡若移民局規定變更可能需重新繳費)。若你認為 SSP I-card 仍有效,務必告知才能適用。$faq$,
  $faq$SSP(Special Study Permit):以前有效期6个月,现在因法规变更只在就读期间有效。SSP 申请表必须准确填写就读期间,若考虑延长请提前告知。
SSP I-card:自申请日起有效1年。SMEAG 或其他语言学校的卡在有效期内都能用(他校的卡若移民局规定变更可能需重新缴费)。若你认为 SSP I-card 仍有效,务必告知才能适用。$faq$,
  $faq$SSP (Special Study Permit): trước đây có hiệu lực 6 tháng, nay chỉ có hiệu lực trong thời gian học (luật thay đổi). Thời gian học phải ghi chính xác trên đơn SSP, nên nếu định gia hạn hãy báo sớm.
SSP I-card: hiệu lực 1 năm kể từ ngày nộp. Thẻ của SMEAG hoặc trường khác còn hạn đều dùng được (thẻ trường khác có thể phải nộp lại nếu quy định di trú thay đổi). Nếu bạn nghĩ SSP I-card còn hiệu lực, phải báo cho chúng tôi mới được áp dụng.$faq$,
  $faq$SSP (Special Study Permit): раньше действовал 6 месяцев, теперь — только на период учёбы (изменение закона). Период учёбы нужно точно указать в форме SSP, поэтому заранее скажите, если думаете о продлении.
SSP I-card: действует 1 год с даты подачи. Можно использовать карту SMEAG или другой языковой школы, если она ещё действует (с картой другой школы при изменении правил иммиграции, возможно, придётся платить снова). Если считаете, что ваша SSP I-card действует, обязательно сообщите — иначе льгота не применится.$faq$,
  $faq$SSP (Special Study Permit): antes valía 6 meses, pero ahora solo vale durante tu periodo de estudio (cambio de ley). El periodo debe escribirse exactamente en el formulario SSP, así que avisa pronto si piensas ampliar.
SSP I-card: válida 1 año desde la fecha de solicitud. Sirve una tarjeta de SMEAG o de otra escuela de idiomas si sigue vigente (con la de otra escuela quizá tengas que pagar otra vez si cambian las normas de inmigración). Si crees que tu SSP I-card sigue vigente, debes decirlo para que se aplique.$faq$,
  $faq$ssp special study permit i-card icard valid immigration 비자 SSP 아이카드 유효기간 이민국 特別就学許可 有効期限 學習許可 学习许可 有效期 giấy phép học tập thẻ разрешение на учёбу permiso de estudio$faq$,
  true,
  3310
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are SSP and the SSP I-card?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$How do I fill in the SSP form?$faq$,
  $faq$SSP 신청서는 어떻게 써요?$faq$,
  $faq$SSP申請書の書き方は?$faq$,
  $faq$SSP 申請表怎麼填?$faq$,
  $faq$SSP 申请表怎么填?$faq$,
  $faq$Điền đơn SSP thế nào?$faq$,
  $faq$Как заполнить форму SSP?$faq$,
  $faq$¿Cómo relleno el formulario SSP?$faq$,
  $faq$1. Write your name exactly as in your passport (e.g. KIM, DANIEL — surname, given name). Leave the blank below empty.
2. Write your name as in your passport again and sign over it with the same signature as in your passport.
3. Leave the DATE empty (we fill it in on the day).
Use a black pen only (no pencil, red or blue pen). Fill in the agreement too, and submit everything at window 3 by the next morning.$faq$,
  $faq$1. 여권과 똑같은 이름을 쓰세요(예: KIM, DANIEL — 성, 이름). 밑의 빈칸은 쓰지 마세요.
2. 여권과 같은 이름을 쓰고 그 위에 여권과 같은 사인을 하세요.
3. DATE란은 비워 두세요(신청 당일 저희가 써요).
반드시 검정색 볼펜으로 쓰세요(연필, 빨간색, 파란색 볼펜 불가). 약정서까지 모두 작성한 뒤 다음 날 오전까지 3번 창구에 제출하면 돼요.$faq$,
  $faq$1. パスポートと同じ名前を書いてください(例:KIM, DANIEL — 姓、名)。下の空欄は書かないでください。
2. パスポートと同じ名前を書き、その上にパスポートと同じサインをしてください。
3. DATE欄は空けておいてください(申請当日にこちらで記入します)。
必ず黒のボールペンで書いてください(鉛筆、赤・青のボールペンは不可)。誓約書まですべて書いたら、翌日の午前中までに3番窓口に提出してください。$faq$,
  $faq$1. 填寫和護照完全相同的姓名(例:KIM, DANIEL — 姓, 名),下方空格不要填。
2. 再寫一次與護照相同的姓名,並在上面簽與護照相同的簽名。
3. DATE 欄留空(申請當天由我們填寫)。
一定要用黑色原子筆(不可用鉛筆、紅色或藍色筆)。連同切結書全部填好後,隔天上午前交到3號窗口。$faq$,
  $faq$1. 填写和护照完全相同的姓名(例:KIM, DANIEL — 姓, 名),下方空格不要填。
2. 再写一次与护照相同的姓名,并在上面签与护照相同的签名。
3. DATE 栏留空(申请当天由我们填写)。
一定要用黑色圆珠笔(不可用铅笔、红色或蓝色笔)。连同承诺书全部填好后,第二天上午前交到3号窗口。$faq$,
  $faq$1. Viết tên đúng như hộ chiếu (vd. KIM, DANIEL — họ, tên). Để trống ô bên dưới.
2. Viết lại tên như hộ chiếu và ký lên đó giống chữ ký trong hộ chiếu.
3. Để trống mục DATE (chúng tôi điền vào ngày nộp).
Chỉ dùng bút bi đen (không dùng bút chì, bút đỏ hoặc xanh). Điền cả bản cam kết, rồi nộp tất cả ở quầy số 3 trước sáng hôm sau.$faq$,
  $faq$1. Напишите имя точно как в паспорте (например, KIM, DANIEL — фамилия, имя). Поле ниже оставьте пустым.
2. Ещё раз напишите имя как в паспорте и распишитесь поверх так же, как в паспорте.
3. Поле DATE не заполняйте (заполним в день подачи).
Пишите только чёрной ручкой (не карандашом, не красной и не синей ручкой). Заполните и соглашение, затем сдайте всё в окно 3 до утра следующего дня.$faq$,
  $faq$1. Escribe tu nombre exactamente como en el pasaporte (p. ej. KIM, DANIEL — apellido, nombre). Deja vacío el espacio de abajo.
2. Escribe otra vez tu nombre como en el pasaporte y firma encima igual que en el pasaporte.
3. Deja vacía la casilla DATE (la rellenamos el día de la solicitud).
Usa solo bolígrafo negro (no lápiz ni bolígrafo rojo o azul). Rellena también el compromiso y entrégalo todo en la ventanilla 3 antes de la mañana siguiente.$faq$,
  $faq$ssp form application fill write signature black pen 신청서 작성법 SSP 서명 사인 검정 볼펜 申請書 書き方 サイン 申請表 申请表 簽名 签名 đơn chữ ký форма подпись formulario firma$faq$,
  true,
  3320
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How do I fill in the SSP form?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$How are electricity and water charged?$faq$,
  $faq$전기·수도 요금은 어떻게 내요?$faq$,
  $faq$電気・水道代はどう払いますか?$faq$,
  $faq$水電費怎麼收?$faq$,
  $faq$水电费怎么收?$faq$,
  $faq$Điện nước tính thế nào?$faq$,
  $faq$Как оплачиваются электричество и вода?$faq$,
  $faq$¿Cómo se cobran la luz y el agua?$faq$,
  $faq$Electricity ₱20 per kWh used; water ₱10 per day. If you use more than what you paid before graduation, the extra is charged. You can check your usage and amount every morning at the office. When you check out you get a final bill based on your checkout date; pay it before the due date on the bill, or a penalty of ₱10 per day is added. Electricity is expensive in the Philippines (private power companies), so please save electricity.$faq$,
  $faq$전기 사용량 1kWh당 20페소, 수도 하루 10페소예요. 졸업 전에 낸 전기세보다 더 쓰면 추가 금액을 내요. 사용량과 금액은 매일 아침 오피스에서 확인할 수 있어요. 퇴실할 때 퇴실일 기준으로 정산 고지서를 드리니 적힌 만기일 전에 내세요. 안 내면 하루 10페소 페널티가 붙어요. 필리핀은 전기가 민영화돼 요금이 비싸니 전기를 아껴 써 주세요.$faq$,
  $faq$電気は使用量1kWhあたり20ペソ、水道は1日10ペソです。卒業前に払った電気代より多く使うと追加料金がかかります。使用量と金額は毎朝オフィスで確認できます。退寮時に退寮日基準の精算書をお渡しするので、記載の期限までに支払ってください。未払いの場合は1日10ペソのペナルティがかかります。フィリピンは電気が民営化されていて高いので、節電にご協力ください。$faq$,
  $faq$電費每度(kWh)20披索,水費每天10披索。用電超過畢業前已繳的金額要另外付費。每天早上可到辦公室查詢用量和金額。退宿時會依退宿日開立結算單,請在單上期限前繳清,否則每天加收10披索罰款。菲律賓電力民營化,電費很貴,請節約用電。$faq$,
  $faq$电费每度(kWh)20比索,水费每天10比索。用电超过毕业前已缴的金额要另外付费。每天早上可到办公室查询用量和金额。退宿时会按退宿日开具结算单,请在单上期限前缴清,否则每天加收10比索罚款。菲律宾电力私营化,电费很贵,请节约用电。$faq$,
  $faq$Điện ₱20 mỗi kWh; nước ₱10 mỗi ngày. Nếu dùng vượt số tiền đã nộp trước khi tốt nghiệp, phần vượt sẽ bị thu thêm. Có thể kiểm tra mức dùng và số tiền mỗi sáng ở văn phòng. Khi trả phòng, bạn nhận hóa đơn quyết toán theo ngày trả phòng; hãy nộp trước hạn ghi trên hóa đơn, nếu không sẽ bị phạt ₱10 mỗi ngày. Điện ở Philippines đắt (tư nhân hóa), hãy tiết kiệm điện.$faq$,
  $faq$Электричество ₱20 за кВт·ч; вода ₱10 в день. Если вы потратили больше, чем оплатили до выпуска, разницу доплачиваете. Расход и сумму можно узнать каждое утро в офисе. При выезде вы получите итоговый счёт по дате выезда; оплатите его до указанного срока, иначе штраф ₱10 в день. Электричество на Филиппинах дорогое (частные компании), экономьте его.$faq$,
  $faq$Luz ₱20 por kWh; agua ₱10 por día. Si usas más de lo que pagaste antes de graduarte, se cobra la diferencia. Puedes consultar tu consumo e importe cada mañana en la oficina. Al dejar el dormitorio recibes la factura final según tu fecha de salida; págala antes del vencimiento o se añade una penalización de ₱10 por día. La luz es cara en Filipinas (compañías privadas), así que ahorra energía.$faq$,
  $faq$electricity water bill utilities kwh charge penalty 전기세 전기요금 수도 공과금 고지서 정산 電気代 水道代 電費 电费 水費 水费 tiền điện tiền nước электричество вода счёт luz agua factura$faq$,
  true,
  3330
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How are electricity and water charged?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$What are the office hours?$faq$,
  $faq$오피스는 몇 시에 열어요?$faq$,
  $faq$オフィスの営業時間は?$faq$,
  $faq$辦公室幾點開?$faq$,
  $faq$办公室几点开门?$faq$,
  $faq$Văn phòng làm việc giờ nào?$faq$,
  $faq$Часы работы офиса?$faq$,
  $faq$¿Cuál es el horario de la oficina?$faq$,
  $faq$Main Office: weekdays 9:00 AM–6:00 PM.
- Table 1: local fees, electricity settlement, e-money top-up, passport requests
- Table 2: extra nights, screen golf booking
- Table 3: passport copies, SSP form
- Table 4: family program counselling
- Table 7: buying books
Come within office hours — only the staff in charge can access the system.
E-money card desk: weekdays 9:00 AM–5:00 PM.$faq$,
  $faq$메인 오피스: 평일 09:00~18:00
- 1번 테이블: 현지 납부, 전기세 정산, 이머니 충전, 여권 요청
- 2번 테이블: 추가 숙박, 스크린골프 예약
- 3번 테이블: 여권 사본, SSP 신청서
- 4번 데스크: 가족 연수 상담
- 7번 테이블: 책 구매
용무가 있으면 꼭 운영 시간 안에 오세요(전산 시스템은 담당 직원만 접근할 수 있어요).
이머니 카드 업무: 평일 09:00~17:00$faq$,
  $faq$メインオフィス:平日 9:00〜18:00
- 1番テーブル:現地費用、電気代精算、Eマネーチャージ、パスポート依頼
- 2番テーブル:追加宿泊、スクリーンゴルフ予約
- 3番テーブル:パスポートのコピー、SSP申請書
- 4番デスク:家族プログラム相談
- 7番テーブル:本の購入
用事がある時は必ず営業時間内に来てください(システムには担当スタッフしかアクセスできません)。
Eマネーカード業務:平日 9:00〜17:00$faq$,
  $faq$主辦公室:平日 9:00–18:00
- 1號桌:當地費用、電費結算、E-money 儲值、借領護照
- 2號桌:加住、室內高爾夫預約
- 3號桌:護照影本、SSP 申請表
- 4號桌:家庭課程諮詢
- 7號桌:購買書籍
有事請務必在營業時間內來(系統只有負責人員能操作)。
E-money 卡業務:平日 9:00–17:00$faq$,
  $faq$主办公室:工作日 9:00–18:00
- 1号桌:当地费用、电费结算、E-money 充值、借领护照
- 2号桌:加住、室内高尔夫预约
- 3号桌:护照复印件、SSP 申请表
- 4号桌:家庭课程咨询
- 7号桌:购买书籍
有事请务必在办公时间内来(系统只有负责人员能操作)。
E-money 卡业务:工作日 9:00–17:00$faq$,
  $faq$Văn phòng chính: ngày thường 9:00–18:00.
- Bàn 1: phí địa phương, quyết toán tiền điện, nạp e-money, xin lấy hộ chiếu
- Bàn 2: ở thêm đêm, đặt golf màn hình
- Bàn 3: bản sao hộ chiếu, đơn SSP
- Bàn 4: tư vấn chương trình gia đình
- Bàn 7: mua sách
Hãy đến trong giờ làm việc — chỉ nhân viên phụ trách mới truy cập được hệ thống.
Quầy thẻ e-money: ngày thường 9:00–17:00.$faq$,
  $faq$Главный офис: по будням 9:00–18:00.
- Стол 1: местные сборы, расчёт за электричество, пополнение e-money, выдача паспорта
- Стол 2: дополнительные ночи, бронь гольф-симулятора
- Стол 3: копии паспорта, форма SSP
- Стол 4: консультации по семейной программе
- Стол 7: покупка книг
Приходите в часы работы — доступ к системе есть только у ответственного сотрудника.
Карты e-money: по будням 9:00–17:00.$faq$,
  $faq$Oficina principal: días laborables 9:00–18:00.
- Mesa 1: tasas locales, liquidación de luz, recarga e-money, solicitud de pasaporte
- Mesa 2: noches extra, reserva de golf virtual
- Mesa 3: copias del pasaporte, formulario SSP
- Mesa 4: asesoría del programa familiar
- Mesa 7: compra de libros
Ven dentro del horario: solo el personal encargado puede acceder al sistema.
Tarjeta e-money: días laborables 9:00–17:00.$faq$,
  $faq$office hours open table desk main office 오피스 사무실 운영시간 몇시 테이블 창구 オフィス 営業時間 テーブル 辦公室 办公室 時間 时间 văn phòng giờ làm việc офис часы работы oficina horario mesa$faq$,
  true,
  3340
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What are the office hours?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$Who keeps my passport?$faq$,
  $faq$여권은 누가 보관해요?$faq$,
  $faq$パスポートは誰が保管しますか?$faq$,
  $faq$護照由誰保管?$faq$,
  $faq$护照由谁保管?$faq$,
  $faq$Ai giữ hộ chiếu của tôi?$faq$,
  $faq$Кто хранит мой паспорт?$faq$,
  $faq$¿Quién guarda mi pasaporte?$faq$,
  $faq$The school keeps all passports (Mon–Thu 9:00 AM–6:00 PM) to prevent loss and for visa extensions. It is returned with your deposit at graduation or 2–3 days before you leave. You may keep it yourself, but you are responsible if it is lost or not submitted for a visa extension, and there is no separate notice about visa extension timing.
If you need your passport for a stay-out, outing or money exchange, ask at Table 1 by Thursday (on Fridays it may not be in the office because of visa extensions and SSP). Passport copies: Table 3.$faq$,
  $faq$분실 방지와 비자 연장을 위해 학원에서 일괄 보관해요(월~목 09:00~18:00). 졸업할 때나 출국 2~3일 전에 보증금과 함께 돌려드려요. 개인 보관도 되지만 분실하거나 비자 연장 때 사무실에 내지 않으면 본인 책임이고, 비자 연장 시기는 따로 알려 드리지 않아요.
외박·외출·환전으로 여권이 필요하면 목요일까지 1번 테이블에서 요청하세요(금요일은 비자 연장과 SSP 신청 때문에 여권이 사무실에 없을 수 있어요). 여권 사본은 3번 테이블에서 신청해요.$faq$,
  $faq$紛失防止とビザ延長のため学校で一括保管します(月〜木 9:00〜18:00)。卒業時か出国2〜3日前に保証金と一緒に返却します。個人で保管もできますが、紛失したりビザ延長時に提出しなかったりした場合は自己責任で、ビザ延長の時期は別途お知らせしません。
外泊・外出・両替でパスポートが必要なら木曜日までに1番テーブルで依頼してください(金曜日はビザ延長やSSP申請でオフィスにないことがあります)。パスポートのコピーは3番テーブルです。$faq$,
  $faq$為防止遺失和辦理簽證延長,由學校統一保管(週一至週四 9:00–18:00)。畢業時或出境前2–3天連同押金一起歸還。也可自行保管,但遺失或簽證延長時沒交到辦公室需自負責任,簽證延長時間不另行通知。
外宿、外出或換錢需要護照,請在週四前到1號桌申請(週五可能因簽證延長和 SSP 申請護照不在辦公室)。護照影本請到3號桌申請。$faq$,
  $faq$为防止丢失和办理签证延期,由学校统一保管(周一至周四 9:00–18:00)。毕业时或出境前2–3天连同押金一起归还。也可自行保管,但丢失或签证延期时没交到办公室需自负责任,签证延期时间不另行通知。
外宿、外出或换钱需要护照,请在周四前到1号桌申请(周五可能因签证延期和 SSP 申请护照不在办公室)。护照复印件请到3号桌申请。$faq$,
  $faq$Trường giữ tất cả hộ chiếu (thứ Hai–thứ Năm 9:00–18:00) để tránh mất và để gia hạn visa. Hộ chiếu được trả cùng tiền cọc khi tốt nghiệp hoặc 2–3 ngày trước khi về. Bạn có thể tự giữ, nhưng tự chịu trách nhiệm nếu mất hoặc không nộp khi gia hạn visa, và trường không báo riêng thời điểm gia hạn.
Nếu cần hộ chiếu để ngủ ngoài, ra ngoài hoặc đổi tiền, hãy xin ở Bàn 1 trước thứ Năm (thứ Sáu hộ chiếu có thể không ở văn phòng do gia hạn visa và SSP). Bản sao hộ chiếu: Bàn 3.$faq$,
  $faq$Школа хранит все паспорта (пн–чт 9:00–18:00), чтобы они не потерялись, и для продления визы. Паспорт возвращают вместе с депозитом при выпуске или за 2–3 дня до отъезда. Можно хранить самому, но за потерю или непредоставление для продления визы отвечаете вы; отдельного уведомления о сроках продления не будет.
Если паспорт нужен для ночёвки вне кампуса, выхода или обмена денег, попросите у стола 1 до четверга (в пятницу его может не быть в офисе из-за продления виз и SSP). Копии паспорта — стол 3.$faq$,
  $faq$La escuela guarda todos los pasaportes (lun–jue 9:00–18:00) para evitar pérdidas y para la ampliación del visado. Se devuelve con el depósito al graduarte o 2–3 días antes de irte. Puedes guardarlo tú, pero eres responsable si se pierde o no lo entregas para la ampliación, y no se avisa por separado de cuándo toca ampliar.
Si lo necesitas para dormir fuera, salir o cambiar dinero, pídelo en la Mesa 1 antes del jueves (el viernes puede no estar en la oficina por las ampliaciones y el SSP). Copias del pasaporte: Mesa 3.$faq$,
  $faq$passport keep store return copy visa extension 여권 보관 반환 사본 비자연장 パスポート 保管 コピー 護照 护照 保管 影本 复印 hộ chiếu bản sao паспорт хранение копия pasaporte copia$faq$,
  true,
  3350
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Who keeps my passport?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$How does the e-money card work?$faq$,
  $faq$이머니 카드는 어떻게 써요?$faq$,
  $faq$Eマネーカードの使い方は?$faq$,
  $faq$E-money 卡怎麼用?$faq$,
  $faq$E-money 卡怎么用?$faq$,
  $faq$Thẻ e-money dùng thế nào?$faq$,
  $faq$Как работает карта e-money?$faq$,
  $faq$¿Cómo funciona la tarjeta e-money?$faq$,
  $faq$Cash cannot be used on campus — use the e-money card at the Encanto Restobar, Cafe, local fees and more.
- Desk hours: weekdays 9:00 AM–5:00 PM (top-up at Office Table 1)
- Top-up in pesos only; top-up and withdrawal have no fee
- Cash withdrawal: Tuesday to Friday during office hours
- Lost card: ₱200 is deducted for a new card and your balance moves to the new card
- At checkout your remaining balance is returned.$faq$,
  $faq$교내에서는 현금을 쓸 수 없어요. 엔칸토 레스토바, 카페, 현지 납부비 등에서 이머니 카드를 써요.
- 운영 시간: 평일 09:00~17:00(충전은 오피스 1번 테이블)
- 충전은 페소만 가능, 입출금 수수료 무료
- 현금 인출: 화요일~금요일 오피스 시간
- 분실 시 재발급 비용 200페소를 차감하고, 잔액은 새 카드로 옮겨 드려요.
- 퇴실할 때 남은 잔액은 돌려드려요.$faq$,
  $faq$校内では現金が使えません。エンカントのレストバー、カフェ、現地費用などでEマネーカードを使います。
- 受付時間:平日 9:00〜17:00(チャージはオフィス1番テーブル)
- チャージはペソのみ、入出金手数料は無料
- 現金の引き出し:火曜〜金曜のオフィス時間
- 紛失時は再発行費200ペソを差し引き、残高は新しいカードに移します。
- 退寮時に残高は返金されます。$faq$,
  $faq$校內不能使用現金,在 Encanto Restobar、咖啡廳、當地費用等都用 E-money 卡。
- 服務時間:平日 9:00–17:00(在辦公室1號桌儲值)
- 只能儲值披索,存提款免手續費
- 提領現金:週二到週五的辦公時間
- 遺失補發扣200披索,餘額轉到新卡
- 退宿時退還剩餘金額。$faq$,
  $faq$校内不能使用现金,在 Encanto Restobar、咖啡厅、当地费用等都用 E-money 卡。
- 服务时间:工作日 9:00–17:00(在办公室1号桌充值)
- 只能充值比索,充值和提现免手续费
- 提取现金:周二到周五的办公时间
- 丢失补办扣200比索,余额转到新卡
- 退宿时退还剩余金额。$faq$,
  $faq$Trong trường không dùng tiền mặt — dùng thẻ e-money ở Encanto Restobar, quán cà phê, phí địa phương...
- Giờ làm việc: ngày thường 9:00–17:00 (nạp tiền ở Bàn 1 văn phòng)
- Chỉ nạp bằng peso; nạp và rút không mất phí
- Rút tiền mặt: thứ Ba đến thứ Sáu trong giờ làm việc
- Mất thẻ: trừ ₱200 để làm thẻ mới, số dư chuyển sang thẻ mới
- Khi trả phòng, số dư còn lại được hoàn trả.$faq$,
  $faq$Наличные в кампусе не принимаются — платите картой e-money в Encanto Restobar, кафе, за местные сборы и т. д.
- Часы работы: по будням 9:00–17:00 (пополнение у стола 1 в офисе)
- Пополнение только в песо; пополнение и снятие без комиссии
- Снятие наличных: со вторника по пятницу в часы работы офиса
- Потеря карты: за новую удерживается ₱200, баланс переносится на новую карту
- При выезде остаток возвращается.$faq$,
  $faq$En el campus no se usa efectivo: usa la tarjeta e-money en el Encanto Restobar, la cafetería, las tasas locales, etc.
- Horario: días laborables 9:00–17:00 (recarga en la Mesa 1 de la oficina)
- Recarga solo en pesos; recargar y retirar no tiene comisión
- Retiro de efectivo: de martes a viernes en horario de oficina
- Tarjeta perdida: se descuentan ₱200 por la nueva y el saldo pasa a la nueva tarjeta
- Al dejar el dormitorio se devuelve el saldo restante.$faq$,
  $faq$e-money emoney card top up charge withdraw cash lost balance 이머니 이머니카드 충전 인출 현금 분실 잔액 Eマネー チャージ 引き出し 電子錢包 电子钱包 儲值 充值 提款 nạp tiền rút tiền thẻ e-money пополнение снятие e-money recarga retirar$faq$,
  true,
  3360
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How does the e-money card work?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$Can the office keep my cash or dollars?$faq$,
  $faq$현금이나 달러를 맡길 수 있어요?$faq$,
  $faq$現金やドルを預けられますか?$faq$,
  $faq$可以寄放現金或美金嗎?$faq$,
  $faq$可以寄存现金或美元吗?$faq$,
  $faq$Văn phòng có giữ tiền mặt hoặc đô la không?$faq$,
  $faq$Может ли офис хранить мои наличные или доллары?$faq$,
  $faq$¿La oficina puede guardar mi efectivo o dólares?$faq$,
  $faq$Yes. Apply at the office on weekdays 9:00 AM–6:00 PM and a manager keeps it personally. No deposits or withdrawals on weekends or holidays. The school is not responsible for the loss of anything you did not ask us to keep.$faq$,
  $faq$네. 평일 09:00~18:00에 오피스에 신청하면 매니저가 직접 보관해요. 주말과 공휴일에는 입출금이 안 돼요. 맡기지 않은 물품의 분실은 학원이 책임지지 않아요.$faq$,
  $faq$はい。平日 9:00〜18:00 にオフィスで申し込むと、マネージャーが直接保管します。週末・祝日は出し入れできません。預けていない物の紛失について学校は責任を負いません。$faq$,
  $faq$可以。平日 9:00–18:00 到辦公室申請,由經理親自保管。週末和國定假日不能存取。沒有寄放的物品遺失,學校不負責。$faq$,
  $faq$可以。工作日 9:00–18:00 到办公室申请,由经理亲自保管。周末和法定假日不能存取。没有寄存的物品丢失,学校不负责。$faq$,
  $faq$Có. Đăng ký ở văn phòng vào ngày thường 9:00–18:00, quản lý sẽ trực tiếp giữ. Cuối tuần và ngày lễ không gửi/rút được. Trường không chịu trách nhiệm với đồ bạn không gửi.$faq$,
  $faq$Да. Обратитесь в офис по будням 9:00–18:00 — менеджер сам будет хранить деньги. В выходные и праздники внести или забрать нельзя. За пропажу того, что вы не сдали на хранение, школа не отвечает.$faq$,
  $faq$Sí. Solicítalo en la oficina los días laborables de 9:00 a 18:00 y un mánager lo guarda personalmente. No se puede depositar ni retirar en fines de semana ni festivos. La escuela no se hace responsable de lo que no nos hayas dado a guardar.$faq$,
  $faq$cash dollar money keep safe deposit store valuables 현금 달러 보관 맡기기 귀중품 現金 ドル 預ける 現金 现金 美金 美元 寄放 寄存 tiền mặt đô la gửi наличные доллары хранение efectivo dólares guardar$faq$,
  true,
  3370
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Can the office keep my cash or dollars?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$What is the refund policy?$faq$,
  $faq$환불 규정이 어떻게 돼요?$faq$,
  $faq$返金規定は?$faq$,
  $faq$退費規定是什麼?$faq$,
  $faq$退费规定是什么?$faq$,
  $faq$Chính sách hoàn tiền thế nào?$faq$,
  $faq$Какие правила возврата денег?$faq$,
  $faq$¿Cuál es la política de reembolso?$faq$,
  $faq$- Enrolment of 4 weeks or less: no refund.
- After 50% of the whole course has passed: no refund.
- Otherwise refunds are in 4-week units from the course start: 60% of the remaining fee. (e.g. 12 weeks, asking in week 4 → weeks 5–12 refundable at 60%; asking in week 5 → only weeks 9–12.)
- Course or room-type change: fill in the Admin Office form (bank account and name needed); 60% of the weekly difference is paid.
- Refunds are processed within 30–60 days through your agency (paid locally if the agency and student agree; registration and SSP fees excluded).
- If you must cancel because of your own illness or the death of an immediate family member, 50% of the remaining tuition is refunded regardless of timing (doctor's certificate required).
- Tuition and dorm fees cannot be refunded separately — only the whole course.$faq$,
  $faq$- 4주 이하 등록: 환불 불가
- 코스 개강 후 전체 기간의 50%가 지나면 환불 불가
- 그 외에는 개강 기준 4주 단위로 환불 신청 가능: 잔여 비용의 60% 환불(예: 12주 등록, 4주차 신청 → 5~12주 60% 환불 / 5주차 신청 → 9~12주만 환불)
- 코스 변경·기숙사 인실 변경: Admin Office 양식 작성(계좌번호, 이름 필요), 1주 단위 차액의 60% 지급
- 환불은 30~60일 안에 수속처를 통해 처리돼요(수속처와 학생이 동의하면 현지 지급 가능, 등록비와 SSP 발급비 제외)
- 본인 질병이나 직계 가족 사망으로 취소가 불가피하면 통보 시점과 관계없이 잔여 수업료의 50% 환불(의사 진단서 필수)
- 수업비와 기숙사비를 따로 환불할 수 없고, 원칙상 전체 코스 환불만 가능해요.$faq$,
  $faq$- 4週間以下の登録:返金不可
- コース開始後、全期間の50%を過ぎると返金不可
- それ以外は開始日基準で4週間単位で返金申請可能:残りの費用の60%を返金(例:12週登録、4週目に申請 → 5〜12週を60%返金/5週目に申請 → 9〜12週のみ)
- コース変更・部屋タイプ変更:Admin Officeの用紙に記入(口座番号と名前が必要)、1週間単位の差額の60%を支払い
- 返金は30〜60日以内にエージェントを通して処理(エージェントと学生が同意すれば現地支払い可、登録費とSSP発給費は除く)
- 本人の病気や直系家族の死亡でやむを得ず取り消す場合は、通知時期に関係なく残りの授業料の50%を返金(医師の診断書必須)
- 授業料と寮費を別々に返金することはできず、原則としてコース全体の返金のみです。$faq$,
  $faq$- 報名4週以下:不退費
- 開課後超過全期50%:不退費
- 其他情況以開課日起每4週為單位申請退費:退剩餘費用的60%(例:報名12週,第4週申請 → 第5–12週退60%;第5週申請 → 只退第9–12週)
- 換課程或換房型:填寫 Admin Office 表格(需帳號和姓名),每週差額退60%
- 退費在30–60天內透過代辦處理(代辦和學生同意可在當地支付,註冊費和 SSP 費用除外)
- 因本人疾病或直系親屬死亡不得不取消時,不論通知時間,退剩餘學費的50%(須附醫師診斷書)
- 學費和宿舍費不能分開退,原則上只能整個課程退費。$faq$,
  $faq$- 报名4周以下:不退费
- 开课后超过全期50%:不退费
- 其他情况以开课日起每4周为单位申请退费:退剩余费用的60%(例:报名12周,第4周申请 → 第5–12周退60%;第5周申请 → 只退第9–12周)
- 换课程或换房型:填写 Admin Office 表格(需账号和姓名),每周差额退60%
- 退费在30–60天内通过中介处理(中介和学生同意可在当地支付,注册费和 SSP 费用除外)
- 因本人疾病或直系亲属死亡不得不取消时,不论通知时间,退剩余学费的50%(须附医生诊断书)
- 学费和宿舍费不能分开退,原则上只能整个课程退费。$faq$,
  $faq$- Đăng ký từ 4 tuần trở xuống: không hoàn tiền.
- Đã qua 50% toàn khóa: không hoàn tiền.
- Ngoài ra, hoàn tiền theo đơn vị 4 tuần tính từ ngày khai giảng: 60% số tiền còn lại. (vd. 12 tuần, xin ở tuần 4 → tuần 5–12 hoàn 60%; xin ở tuần 5 → chỉ tuần 9–12.)
- Đổi khóa hoặc loại phòng: điền mẫu ở Admin Office (cần số tài khoản và tên); trả 60% phần chênh lệch theo tuần.
- Hoàn tiền trong 30–60 ngày qua công ty du học (có thể trả tại chỗ nếu công ty và học viên đồng ý; trừ phí đăng ký và phí SSP).
- Nếu buộc phải hủy do bản thân bị bệnh hoặc người thân trực hệ qua đời, hoàn 50% học phí còn lại bất kể thời điểm (cần giấy chẩn đoán của bác sĩ).
- Không hoàn riêng học phí hay tiền ký túc xá — chỉ hoàn cả khóa.$faq$,
  $faq$- Запись на 4 недели и меньше: без возврата.
- Если прошло более 50% курса: без возврата.
- В остальных случаях возврат блоками по 4 недели от начала курса: 60% оставшейся суммы. (Например, 12 недель, заявка на 4-й неделе → недели 5–12 возвращаются на 60%; на 5-й неделе → только недели 9–12.)
- Смена курса или типа комнаты: заполните форму в Admin Office (нужны номер счёта и имя); выплачивается 60% недельной разницы.
- Возврат — в течение 30–60 дней через агентство (по согласию агентства и студента можно на месте; регистрационный сбор и SSP не возвращаются).
- При отмене из-за вашей болезни или смерти близкого родственника возвращается 50% оставшейся платы за обучение независимо от срока (нужна справка врача).
- Обучение и общежитие отдельно не возвращаются — только весь курс.$faq$,
  $faq$- Matrícula de 4 semanas o menos: sin reembolso.
- Pasado el 50% del curso: sin reembolso.
- En otros casos, reembolso por bloques de 4 semanas desde el inicio: 60% del importe restante. (p. ej. 12 semanas, pedido en la semana 4 → semanas 5–12 al 60%; en la semana 5 → solo semanas 9–12.)
- Cambio de curso o de tipo de habitación: rellena el formulario de Admin Office (cuenta bancaria y nombre); se paga el 60% de la diferencia semanal.
- Los reembolsos se tramitan en 30–60 días a través de tu agencia (pago local si la agencia y el estudiante lo acuerdan; sin matrícula ni tasa SSP).
- Si debes cancelar por enfermedad propia o fallecimiento de un familiar directo, se devuelve el 50% de la matrícula restante sin importar cuándo (certificado médico obligatorio).
- Las clases y el dormitorio no se reembolsan por separado, solo el curso completo.$faq$,
  $faq$refund cancel money back policy 환불 취소 환불규정 返金 キャンセル 退費 退费 取消 hoàn tiền hủy возврат отмена reembolso cancelar$faq$,
  true,
  3380
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What is the refund policy?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$How do I extend or hold my course?$faq$,
  $faq$연장이나 홀딩은 어떻게 해요?$faq$,
  $faq$延長や休学(ホールド)はどうすればいいですか?$faq$,
  $faq$怎麼延長或暫停課程?$faq$,
  $faq$怎么延长或暂停课程?$faq$,
  $faq$Gia hạn hoặc bảo lưu khóa học thế nào?$faq$,
  $faq$Как продлить или заморозить курс?$faq$,
  $faq$¿Cómo amplío o congelo mi curso?$faq$,
  $faq$Extension: apply 2 weeks before your course ends; pay the local fees first. If payment is not made 1 week before the end, the extension is cancelled automatically. Tuition and dorm fees are paid through your agency.
Holding: for students with 4 weeks or more left. The remaining period minus 2 weeks is kept. You must come back within 6 months; if you cancel, the refund policy applies.$faq$,
  $faq$연장: 수업 종료 2주 전에 신청하고, 현지 납부비를 먼저 입금하는 게 원칙이에요. 종료 1주 전까지 입금이 안 되면 자동 취소돼요. 수업비와 기숙사비는 유학원을 통해 내요.
홀딩: 학업 기간이 4주 이상 남은 학생 대상이에요. 남은 기간에서 2주를 뺀 나머지를 보장해요. 6개월 안에 다시 입교해야 하고, 취소하면 환불 규정을 따라요.$faq$,
  $faq$延長:授業終了の2週間前に申し込み、現地費用を先に支払うのが原則です。終了1週間前までに入金がなければ自動的に取り消されます。授業料と寮費はエージェントを通して支払います。
ホールド:学習期間が4週間以上残っている学生が対象です。残り期間から2週間を引いた分を保証します。6か月以内に再入学が原則で、取り消す場合は返金規定に従います。$faq$,
  $faq$延長:課程結束前2週申請,原則上先繳當地費用。結束前1週還沒付款會自動取消。學費和宿舍費透過代辦繳納。
暫停(Holding):適用於剩餘4週以上的學生。保留剩餘期間扣掉2週後的部分。原則上須在6個月內回來上課,取消則依退費規定。$faq$,
  $faq$延长:课程结束前2周申请,原则上先缴当地费用。结束前1周还没付款会自动取消。学费和宿舍费通过中介缴纳。
暂停(Holding):适用于剩余4周以上的学生。保留剩余期间扣掉2周后的部分。原则上须在6个月内回来上课,取消则按退费规定。$faq$,
  $faq$Gia hạn: đăng ký 2 tuần trước khi khóa học kết thúc, nộp phí địa phương trước. Nếu chưa thanh toán trước 1 tuần, việc gia hạn tự động bị hủy. Học phí và tiền ký túc xá nộp qua công ty du học.
Bảo lưu: cho học viên còn từ 4 tuần trở lên. Giữ lại thời gian còn lại trừ 2 tuần. Phải quay lại trong 6 tháng; nếu hủy thì áp dụng chính sách hoàn tiền.$faq$,
  $faq$Продление: подайте заявку за 2 недели до окончания курса; сначала оплачиваются местные сборы. Если оплаты нет за неделю до конца, продление автоматически отменяется. Обучение и общежитие оплачиваются через агентство.
Заморозка: для студентов, у которых осталось 4 недели и больше. Сохраняется оставшийся срок минус 2 недели. Вернуться нужно в течение 6 месяцев; при отмене действуют правила возврата.$faq$,
  $faq$Ampliación: solicítala 2 semanas antes de terminar el curso; primero se pagan las tasas locales. Si no se paga 1 semana antes del final, se cancela automáticamente. Las clases y el dormitorio se pagan a través de tu agencia.
Congelación: para estudiantes con 4 semanas o más pendientes. Se conserva el periodo restante menos 2 semanas. Debes volver en 6 meses; si cancelas, se aplica la política de reembolso.$faq$,
  $faq$extend extension hold holding pause course longer stay 연장 홀딩 수업 연장 중단 延長 ホールド 休学 延長 延长 暫停 暂停 gia hạn bảo lưu продление заморозка ampliar congelar$faq$,
  true,
  3390
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$How do I extend or hold my course?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$What do I need to do on checkout and graduation?$faq$,
  $faq$퇴실과 졸업식은 어떻게 해요?$faq$,
  $faq$退寮と卒業式はどうすればいいですか?$faq$,
  $faq$退宿和結業式要做什麼?$faq$,
  $faq$退宿和结业典礼要做什么?$faq$,
  $faq$Trả phòng và lễ tốt nghiệp cần làm gì?$faq$,
  $faq$Что нужно сделать при выезде и на выпускном?$faq$,
  $faq$¿Qué tengo que hacer al salir y en la graduación?$faq$,
  $faq$1. Dorm checkout: Thursday 2:00 PM – Friday 5:00 PM. Your e-money balance is returned, the deposit is settled and your passport is returned.
2. Graduation: from 6:30 PM on Friday of your last week — photos and certificate (attendance 80% or more). The place is announced on the day and can change with the weather.
3. Going home: return your key card to the Front Desk. If your flight is late at night or early morning, you may leave during curfew.
If Friday is a holiday, the schedule moves earlier.
Receipts (SSP etc.) are all destroyed at graduation to protect personal information — ask 1 week before graduation if you need them.$faq$,
  $faq$1. 기숙사 퇴실 수속: 목요일 14시~금요일 17시. 이머니 카드 잔액 반환, 보증금 정산, 여권 반환.
2. 졸업식: 마지막 주 금요일 18:30부터. 사진 촬영과 수료증(출석률 80% 이상) 수여. 장소는 당일 공지되고 날씨에 따라 바뀔 수 있어요.
3. 귀국: 키카드는 프론트 데스크에 반납하세요. 귀국 항공편이 심야나 새벽이면 통금 시간에도 나갈 수 있어요.
금요일이 공휴일이면 일정이 앞당겨져요.
SSP 등 각종 영수증은 개인정보 보호를 위해 졸업 때 모두 폐기해요. 필요하면 졸업 1주 전에 미리 요청하세요.$faq$,
  $faq$1. 退寮手続き:木曜14時〜金曜17時。Eマネー残高の返金、保証金の精算、パスポートの返却。
2. 卒業式:最終週の金曜18:30から。写真撮影と修了証(出席率80%以上)の授与。場所は当日お知らせし、天気によって変わることがあります。
3. 帰国:カードキーはフロントデスクに返却。帰国便が深夜・早朝なら門限中でも出発できます。
金曜日が祝日の場合は日程が前倒しになります。
SSPなどの領収書は個人情報保護のため卒業時にすべて破棄します。必要なら卒業1週間前までに申し出てください。$faq$,
  $faq$1. 退宿手續:週四14點–週五17點。退還 E-money 餘額、結算押金、歸還護照。
2. 結業式:最後一週的週五18:30開始,拍照並頒發結業證書(出席率80%以上)。地點當天公告,可能因天氣變更。
3. 回國:房卡請還給櫃檯。回國航班在深夜或清晨時,門禁時間也可出門。
週五遇國定假日時,行程會提前。
SSP 等各種收據為保護個資會在結業時全部銷毀,需要的話請在結業前1週申請。$faq$,
  $faq$1. 退宿手续:周四14点–周五17点。退还 E-money 余额、结算押金、归还护照。
2. 结业典礼:最后一周的周五18:30开始,拍照并颁发结业证书(出勤率80%以上)。地点当天通知,可能因天气变更。
3. 回国:房卡请还给前台。回国航班在深夜或清晨时,门禁时间也可出门。
周五遇法定假日时,安排会提前。
SSP 等各类收据为保护个人信息会在结业时全部销毁,需要的话请在结业前1周申请。$faq$,
  $faq$1. Trả phòng ký túc xá: thứ Năm 14:00 – thứ Sáu 17:00. Hoàn số dư e-money, quyết toán tiền cọc, trả hộ chiếu.
2. Lễ tốt nghiệp: từ 18:30 thứ Sáu tuần cuối — chụp ảnh và nhận chứng chỉ (chuyên cần từ 80%). Địa điểm thông báo trong ngày và có thể đổi theo thời tiết.
3. Về nước: trả thẻ khóa cho lễ tân. Nếu chuyến bay vào ban đêm hoặc sáng sớm, bạn được ra ngoài trong giờ giới nghiêm.
Nếu thứ Sáu là ngày lễ, lịch sẽ dời sớm hơn.
Các biên lai (SSP...) bị hủy hết khi tốt nghiệp để bảo vệ thông tin cá nhân — nếu cần hãy xin trước 1 tuần.$faq$,
  $faq$1. Выезд из общежития: с четверга 14:00 до пятницы 17:00. Возврат остатка e-money, расчёт депозита, возврат паспорта.
2. Выпускной: в пятницу последней недели с 18:30 — фото и сертификат (посещаемость от 80%). Место объявят в тот же день; оно может измениться из-за погоды.
3. Отъезд: сдайте ключ-карту на ресепшен. Если рейс поздно ночью или рано утром, выходить можно и во время комендантского часа.
Если пятница — праздник, всё переносится на более ранний срок.
Квитанции (SSP и др.) уничтожаются при выпуске ради защиты данных — если они нужны, попросите за неделю до выпуска.$faq$,
  $faq$1. Salida del dormitorio: del jueves 14:00 al viernes 17:00. Se devuelve el saldo e-money, se liquida el depósito y se devuelve el pasaporte.
2. Graduación: desde las 18:30 del viernes de tu última semana — fotos y certificado (asistencia del 80% o más). El lugar se anuncia ese día y puede cambiar por el tiempo.
3. Regreso: devuelve la tarjeta llave en recepción. Si tu vuelo es de madrugada, puedes salir durante el toque de queda.
Si el viernes es festivo, todo se adelanta.
Los recibos (SSP, etc.) se destruyen en la graduación para proteger tus datos; pídelos 1 semana antes si los necesitas.$faq$,
  $faq$checkout check out graduation certificate deposit return leave going home receipt 퇴실 졸업식 졸업 수료증 보증금 반환 귀국 영수증 退寮 卒業式 修了証 領収書 退宿 結業 结业 證書 证书 收據 收据 trả phòng tốt nghiệp chứng chỉ выезд выпускной сертификат salida graduación certificado$faq$,
  true,
  3400
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What do I need to do on checkout and graduation?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'fees',
  $faq$When do I check in and out, and can I stay extra nights?$faq$,
  $faq$체크인·체크아웃은 언제고, 추가 숙박이 돼요?$faq$,
  $faq$チェックイン・アウトはいつですか?追加宿泊はできますか?$faq$,
  $faq$何時入住、退房?可以加住嗎?$faq$,
  $faq$什么时候入住、退房?可以加住吗?$faq$,
  $faq$Khi nào nhận/trả phòng, và có thể ở thêm đêm không?$faq$,
  $faq$Когда заезд и выезд, и можно ли остаться на лишние ночи?$faq$,
  $faq$¿Cuándo entro y salgo, y puedo quedarme noches extra?$faq$,
  $faq$It depends on the day you arrived in Cebu (based on the flight ticket in the system):
- Arrived Saturday → check out by Friday night
- Arrived Sunday → check out by Saturday 1:00 PM
- Arrived Monday → check out by Sunday 1:00 PM
Extra nights because of your flight: ₱1,500 per person per night (Office Table 2). After checkout you can wait in the lounge.$faq$,
  $faq$세부 도착일 기준이에요(시스템에 입력된 비행기 티켓 기준):
- 토요일 도착 → 금요일 밤까지 퇴실
- 일요일 도착 → 토요일 13시까지 퇴실
- 월요일 도착 → 일요일 13시까지 퇴실
비행기 예약 때문에 추가 숙박을 원하면 1인 1박 1,500페소예요(오피스 2번 테이블). 체크아웃 후에는 라운지에서 기다릴 수 있어요.$faq$,
  $faq$セブ到着日によります(システムに入力された航空券基準):
- 土曜到着 → 金曜の夜までに退寮
- 日曜到着 → 土曜13時までに退寮
- 月曜到着 → 日曜13時までに退寮
フライトの都合で追加宿泊したい場合は1人1泊1,500ペソです(オフィス2番テーブル)。チェックアウト後はラウンジで待てます。$faq$,
  $faq$依抵達宿霧的日期而定(以系統中的機票為準):
- 週六抵達 → 週五晚上前退房
- 週日抵達 → 週六13點前退房
- 週一抵達 → 週日13點前退房
因航班需要加住,每人每晚1,500披索(辦公室2號桌)。退房後可在休息室等候。$faq$,
  $faq$按抵达宿务的日期而定(以系统中的机票为准):
- 周六抵达 → 周五晚上前退房
- 周日抵达 → 周六13点前退房
- 周一抵达 → 周日13点前退房
因航班需要加住,每人每晚1,500比索(办公室2号桌)。退房后可在休息室等候。$faq$,
  $faq$Tùy ngày bạn đến Cebu (theo vé máy bay trong hệ thống):
- Đến thứ Bảy → trả phòng trước tối thứ Sáu
- Đến Chủ nhật → trả phòng trước 13:00 thứ Bảy
- Đến thứ Hai → trả phòng trước 13:00 Chủ nhật
Ở thêm vì chuyến bay: ₱1,500 mỗi người mỗi đêm (Bàn 2 văn phòng). Sau khi trả phòng có thể chờ ở phòng chờ.$faq$,
  $faq$Зависит от дня прилёта в Себу (по билету в системе):
- Прилетели в субботу → выезд до вечера пятницы
- В воскресенье → выезд до 13:00 субботы
- В понедельник → выезд до 13:00 воскресенья
Дополнительные ночи из-за рейса: ₱1,500 с человека за ночь (стол 2 в офисе). После выезда можно подождать в лаунже.$faq$,
  $faq$Depende del día en que llegaste a Cebú (según el billete en el sistema):
- Llegaste el sábado → sales antes del viernes por la noche
- El domingo → antes del sábado a las 13:00
- El lunes → antes del domingo a las 13:00
Noches extra por tu vuelo: ₱1,500 por persona y noche (Mesa 2 de la oficina). Después de salir puedes esperar en la sala.$faq$,
  $faq$check in check out date extra night stay longer lounge flight 체크인 체크아웃 퇴실일 추가숙박 연박 라운지 チェックイン チェックアウト 追加宿泊 入住 退房 加住 nhận phòng trả phòng ở thêm заезд выезд доп ночь entrada salida noche extra$faq$,
  true,
  3410
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$When do I check in and out, and can I stay extra nights?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'warning',
  $faq$What gets me expelled?$faq$,
  $faq$어떤 경우에 퇴교돼요?$faq$,
  $faq$どんな場合に退学になりますか?$faq$,
  $faq$什麼情況會被退學?$faq$,
  $faq$什么情况会被退学?$faq$,
  $faq$Trường hợp nào bị đuổi học?$faq$,
  $faq$За что могут отчислить?$faq$,
  $faq$¿Qué me puede hacer expulsar?$faq$,
  $faq$You can be expelled for:
- 5 or more warnings
- Entering a room of the opposite sex (except family)
- Misusing an e-money card
- Disrespectful behaviour toward staff or managers
- Drinking soju, beer or other alcohol from a tumbler in the cafe or cafeteria — immediate expulsion (family program included)
- Leading or inciting students for improper purposes or holding gatherings that harm the school — immediate expulsion without warning, and the school may claim damages
The school may also expel students who keep breaking school rules, are absent without notice, are violent or disturb the study atmosphere and do not change after warnings.$faq$,
  $faq$퇴교 대상:
- 경고 5회 이상 누적
- 이성 학생의 방 입실(가족 제외)
- 이머니 카드 부정 사용
- 직원 및 매니저에 대한 비인격적 태도
- 텀블러에 소주나 맥주 등 술을 담아 카페나 식당에서 마시는 행위 — 즉시 퇴교(가족 연수 포함)
- 불온한 목적으로 학생들을 주도·선동하거나 집회를 열어 학원에 손해를 입히는 행위 — 경고 없이 즉시 퇴교, 손해 배상 청구 가능
그 밖에 학원 규칙을 어기거나 무단결석, 폭력, 불량한 태도 등으로 면학 분위기를 해치고 주의나 경고에도 고쳐지지 않으면 퇴교시킬 수 있어요.$faq$,
  $faq$退学の対象:
- 警告5回以上の累積
- 異性の学生の部屋に入る(家族を除く)
- Eマネーカードの不正使用
- スタッフやマネージャーへの失礼な態度
- タンブラーに焼酎やビールなどのお酒を入れてカフェや食堂で飲む行為 — 即退学(家族プログラムを含む)
- 不穏な目的で学生を主導・扇動したり、集会を開いて学校に損害を与えたりする行為 — 警告なしで即退学、損害賠償請求の可能性あり
そのほか、学校の規則違反、無断欠席、暴力、不良な態度などで学習環境を乱し、注意や警告を受けても改めない場合は退学させることがあります。$faq$,
  $faq$退學對象:
- 累積5次以上警告
- 進入異性學生的房間(家人除外)
- 不當使用 E-money 卡
- 對職員和經理態度無禮
- 用隨行杯裝燒酒、啤酒等酒類在咖啡廳或餐廳喝 — 立即退學(包含家庭課程)
- 出於不當目的帶頭煽動學生或聚眾,對學校造成損害 — 不經警告立即退學,學校可求償
此外,違反校規、無故缺課、暴力、態度惡劣等妨礙學習氣氛,經提醒或警告仍不改正者,學校可令其退學。$faq$,
  $faq$退学对象:
- 累计5次以上警告
- 进入异性学生的房间(家人除外)
- 不当使用 E-money 卡
- 对员工和经理态度无礼
- 用随行杯装烧酒、啤酒等酒类在咖啡厅或餐厅喝 — 立即退学(包括家庭课程)
- 出于不当目的带头煽动学生或聚众,对学校造成损害 — 不经警告立即退学,学校可索赔
此外,违反校规、无故缺课、暴力、态度恶劣等妨碍学习氛围,经提醒或警告仍不改正者,学校可令其退学。$faq$,
  $faq$Có thể bị đuổi học khi:
- Bị từ 5 cảnh cáo trở lên
- Vào phòng của học viên khác giới (trừ gia đình)
- Sử dụng sai thẻ e-money
- Thái độ thiếu tôn trọng với nhân viên hoặc quản lý
- Đựng soju, bia hay rượu trong bình giữ nhiệt để uống ở quán cà phê hoặc nhà ăn — đuổi học ngay (kể cả chương trình gia đình)
- Cầm đầu, kích động học viên hoặc tụ tập gây thiệt hại cho trường — đuổi ngay không cảnh cáo, trường có thể đòi bồi thường
Ngoài ra, trường có thể đuổi học viên liên tục vi phạm nội quy, vắng không phép, bạo lực hoặc làm ảnh hưởng không khí học tập mà không sửa sau khi bị nhắc nhở, cảnh cáo.$faq$,
  $faq$Отчислить могут за:
- 5 и более предупреждений
- Вход в комнату студента противоположного пола (кроме семьи)
- Неправомерное использование карты e-money
- Неуважительное отношение к сотрудникам или менеджерам
- Распитие соджу, пива или другого алкоголя из термостакана в кафе или столовой — немедленное отчисление (включая семейную программу)
- Подстрекательство студентов или сборища во вред школе — немедленное отчисление без предупреждения; школа может потребовать возмещения ущерба
Также школа может отчислить студентов, которые постоянно нарушают правила, прогуливают, проявляют насилие или мешают учёбе и не исправляются после предупреждений.$faq$,
  $faq$Te pueden expulsar por:
- 5 advertencias o más
- Entrar en la habitación de un estudiante del sexo opuesto (salvo familia)
- Uso indebido de la tarjeta e-money
- Faltar al respeto al personal o a los mánagers
- Beber soju, cerveza u otro alcohol en un termo en la cafetería o el comedor — expulsión inmediata (incluido el programa familiar)
- Liderar o incitar a estudiantes con fines indebidos o hacer reuniones que dañen a la escuela — expulsión inmediata sin advertencia; la escuela puede reclamar daños
La escuela también puede expulsar a quien incumpla las normas, falte sin avisar, sea violento o perjudique el ambiente de estudio y no cambie tras los avisos.$faq$,
  $faq$expel expulsion kicked out dismissed rules opposite sex alcohol tumbler 퇴교 퇴학 쫓겨나 이성 방 술 텀블러 경고 5회 退学 異性 お酒 退學 退学 異性 异性 酒 đuổi học khác giới rượu отчисление противоположный пол алкоголь expulsión sexo opuesto alcohol$faq$,
  true,
  3410
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What gets me expelled?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'warning',
  $faq$What is not allowed in the dorm and school?$faq$,
  $faq$기숙사와 학원에서 금지된 행동은?$faq$,
  $faq$寮や学校で禁止されていることは?$faq$,
  $faq$宿舍和學校禁止哪些行為?$faq$,
  $faq$宿舍和学校禁止哪些行为?$faq$,
  $faq$Những gì bị cấm trong ký túc xá và trường?$faq$,
  $faq$Что запрещено в общежитии и школе?$faq$,
  $faq$¿Qué está prohibido en el dormitorio y la escuela?$faq$,
  $faq$- Recording teachers or classes without office permission (respect teachers' rights; it is illegal in Korea too)
- Bringing alcohol into the dorm
- Leaning on the pool glass wall (safety)
- Opening emergency doors on your own (to prevent children falling)
- Playing football on the lawn in front of the cafeteria (high injury risk)
- Running in dorm and classroom corridors (marble floors are slippery, especially in crocs or slippers; the school is not responsible for injuries from carelessness)
- Hanging a laundry line on the room light (it breaks easily; repair costs may be charged and it is checked at checkout)
CCTV records 24 hours in the dorm.$faq$,
  $faq$- 오피스 허락 없이 강사나 강의 녹음(강사의 인권을 존중해 주세요, 한국에서도 불법)
- 기숙사 내 주류 반입
- 수영장 유리벽에 기대기(안전 문제)
- 임의로 비상문 열기(아이들 추락 사고 예방)
- 식당 앞 잔디밭에서 축구(부상 위험이 매우 커요)
- 기숙사·강의실 복도에서 뛰기(대리석 바닥이라 미끄럽고, 크록스나 슬리퍼를 신고 뛰면 위험해요. 부주의로 다치면 학원은 책임지지 않아요)
- 방 전등에 빨래줄 걸기(전등이 약해서 망가져요. 수리비가 청구될 수 있고 체크아웃 때 확인해요)
기숙사 안은 CCTV가 24시간 촬영해요.$faq$,
  $faq$- オフィスの許可なく講師や授業を録音(講師の人権を尊重してください。韓国でも違法です)
- 寮へのお酒の持ち込み
- プールのガラス壁に寄りかかる(安全のため)
- 勝手に非常ドアを開ける(子どもの転落事故防止)
- 食堂前の芝生でのサッカー(けがの危険が非常に大きい)
- 寮・教室の廊下を走る(大理石の床で滑りやすく、クロックスやスリッパで走ると危険。不注意によるけがは学校は責任を負いません)
- 部屋の照明に洗濯ロープをかける(照明が弱く壊れます。修理費を請求されることがあり、チェックアウト時に確認します)
寮内はCCTVで24時間撮影しています。$faq$,
  $faq$- 未經辦公室允許錄下老師或課程(請尊重老師的權利,在韓國也違法)
- 把酒帶進宿舍
- 倚靠泳池玻璃牆(安全問題)
- 擅自打開緊急門(防止兒童墜落)
- 在餐廳前草地踢足球(受傷風險很大)
- 在宿舍和教室走廊奔跑(大理石地板很滑,穿布希鞋或拖鞋跑很危險;因不小心受傷學校不負責)
- 在房間燈具上掛曬衣繩(燈具很脆弱會壞,可能求償修理費,退房時會檢查)
宿舍內 CCTV 24小時錄影。$faq$,
  $faq$- 未经办公室允许录下老师或课程(请尊重老师的权利,在韩国也违法)
- 把酒带进宿舍
- 倚靠泳池玻璃墙(安全问题)
- 擅自打开紧急门(防止儿童坠落)
- 在餐厅前草地踢足球(受伤风险很大)
- 在宿舍和教室走廊奔跑(大理石地面很滑,穿洞洞鞋或拖鞋跑很危险;因不小心受伤学校不负责)
- 在房间灯具上挂晾衣绳(灯具很脆弱会坏,可能收取维修费,退房时会检查)
宿舍内 CCTV 24小时录像。$faq$,
  $faq$- Ghi âm giáo viên hoặc lớp học khi chưa được văn phòng cho phép (tôn trọng quyền của giáo viên; ở Hàn Quốc cũng là phạm pháp)
- Mang rượu bia vào ký túc xá
- Dựa vào vách kính hồ bơi (an toàn)
- Tự ý mở cửa thoát hiểm (phòng tránh trẻ em rơi ngã)
- Đá bóng trên bãi cỏ trước nhà ăn (rất dễ chấn thương)
- Chạy trong hành lang ký túc xá và khu lớp học (sàn đá cẩm thạch trơn, nhất là khi đi dép crocs hay dép lê; trường không chịu trách nhiệm khi bị thương do bất cẩn)
- Treo dây phơi lên đèn trong phòng (đèn yếu, dễ hỏng; có thể bị tính phí sửa và sẽ kiểm tra khi trả phòng)
CCTV ghi hình 24 giờ trong ký túc xá.$faq$,
  $faq$- Записывать учителей или уроки без разрешения офиса (уважайте права учителей; в Корее это тоже незаконно)
- Приносить алкоголь в общежитие
- Опираться на стеклянную стенку бассейна (безопасность)
- Самовольно открывать аварийные двери (чтобы дети не упали)
- Играть в футбол на газоне перед столовой (высокий риск травм)
- Бегать по коридорам общежития и учебного корпуса (мраморный пол скользкий, особенно в кроксах или тапочках; за травмы по неосторожности школа не отвечает)
- Вешать верёвку для белья на светильник (он хрупкий и ломается; могут взять плату за ремонт, это проверяют при выезде)
В общежитии круглосуточно ведётся видеонаблюдение.$faq$,
  $faq$- Grabar a profesores o clases sin permiso de la oficina (respeta los derechos de los profesores; en Corea también es ilegal)
- Meter alcohol en el dormitorio
- Apoyarse en la pared de cristal de la piscina (seguridad)
- Abrir las puertas de emergencia por tu cuenta (para evitar caídas de niños)
- Jugar al fútbol en el césped frente al comedor (alto riesgo de lesiones)
- Correr por los pasillos del dormitorio y de las aulas (el suelo de mármol resbala, sobre todo con crocs o chanclas; la escuela no responde por lesiones por descuido)
- Colgar cuerdas de ropa en la lámpara de la habitación (se rompe fácilmente; se puede cobrar la reparación y se revisa al salir)
Las cámaras graban las 24 horas en el dormitorio.$faq$,
  $faq$prohibited not allowed rules banned recording alcohol running cctv 금지 금지사항 녹음 술 반입 뛰기 비상문 축구 빨래줄 禁止 録音 お酒 禁止 錄音 录音 喝酒 cấm ghi âm rượu запрещено запись алкоголь prohibido grabar alcohol$faq$,
  true,
  3420
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What is not allowed in the dorm and school?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'health',
  $faq$Hospitals: where do I go when I am sick?$faq$,
  $faq$병원: 아프면 어디로 가요?$faq$,
  $faq$病院:具合が悪い時はどこへ行けばいいですか?$faq$,
  $faq$醫院:生病要去哪裡?$faq$,
  $faq$医院:生病去哪里?$faq$,
  $faq$Bệnh viện: ốm thì đi đâu?$faq$,
  $faq$Больницы: куда идти, если заболел?$faq$,
  $faq$Hospitales: ¿adónde voy si estoy enfermo?$faq$,
  $faq$If you have a high fever, tell the nurse or staff right away.
- Doctor visit on campus: every Thursday 1:30–2:30 PM, an ARC Hospital (clinic) doctor sees students (no booking needed; book for a separate time). Diagnosis, blood tests and prescriptions: ₱500, cash. Buy the medicine at a pharmacy yourself or through the clinic doctor.
- UC Med (Cebu Doctors' University clinic) — most used: Mon/Tue/Thu/Fri 11:00 AM–4:00 PM (closed Wed and weekends), about 12 km / 1 hour away. Korean nurse KakaoTalk: ucmedkorean. The Encanto nurse can go with you — fill in the escort service form in advance (once a day; you go by Grab and share the fare with others going that day).
- ARC Hospitals: open 24 hours, opposite J Park, the closest mid-to-large hospital. No Korean nurse; go straight to the emergency room (Grab, 3–10 min).
- Cebu Dae Han Medical & Dental Center (Korean clinic): Mon–Sat 9:00 AM–5:30 PM, Sun 9:00 AM–12:00 PM, opposite McDonald's Maribago. Korean staff KakaoTalk: Klondike1001.
- Kim Doctor's Medical Clinic (Korean clinic): Mon–Sat 9:00 AM–7:00 PM, closed Sunday, in Chance Mall right opposite J Park. Korean staff KakaoTalk: gisung100. Travel insurance claims sometimes don't work here, so check first.
Dae Han and Kim clinics have no escort service — book with their Korean staff on KakaoTalk.$faq$,
  $faq$고열이 있으면 바로 간호사나 스태프에게 알려 주세요.
- 교내 의사 문진: 매주 목요일 13:30~14:30 ARC 병원(클리닉) 의사가 와요(예약 없이 가능, 따로 시간을 잡으려면 예약 필수). 진단, 혈액검사, 처방전 500페소, 현금. 약은 직접 약국에서 사거나 클리닉 의사를 통해 사 올 수 있어요.
- UC Med(세부대학교 의대병원 클리닉) — 가장 많이 이용: 월·화·목·금 11:00~16:00(수요일·주말 휴진), 엔칸토에서 12km(약 1시간). 한국인 간호사 카톡: ucmedkorean. 엔칸토 간호사가 동행해 드려요 — 동행 서비스 신청 폼을 미리 작성하세요(하루 1회, 그랩으로 이동하고 당일 같이 가는 분들과 교통비를 나눠 내요).
- ARC Hospitals: 24시간 운영, J Park 맞은편, 엔칸토에서 가장 가까운 중대형 병원. 한국인 간호사는 없고, 바로 응급실로 가면 돼요(그랩 3~10분).
- 세부 대한 메디컬 덴탈 센터(한인 병원): 월~토 09:00~17:30, 일 09:00~12:00, 맥도날드 마리바고 맞은편. 한국인 담당자 카톡: Klondike1001
- 김병원(한인 병원): 월~토 09:00~19:00, 일요일 휴진, J Park 바로 맞은편 샹스몰. 한국인 담당자 카톡: gisung100. 해외여행자보험 청구가 안 되는 경우가 종종 있으니 확인 후 진료하세요.
대한 메디컬과 김병원은 동행 서비스가 없어요. 카톡으로 한국인 담당자와 상담 후 예약해서 가세요.$faq$,
  $faq$高熱がある場合はすぐ看護師かスタッフに伝えてください。
- 校内の医師問診:毎週木曜 13:30〜14:30 にARC病院(クリニック)の医師が来ます(予約なしで可、別の時間は要予約)。診断、血液検査、処方箋 500ペソ、現金。薬は自分で薬局で買うか、クリニックの医師を通して買えます。
- UC Med(セブ大学医学部病院のクリニック)— 最もよく利用:月・火・木・金 11:00〜16:00(水曜・週末休診)、エンカントから12km(約1時間)。韓国人看護師カカオトーク:ucmedkorean。エンカントの看護師が同行します — 同行サービス申請用紙を事前に記入してください(1日1回、Grabで移動し、同じ日に行く人と交通費を分担)。
- ARC Hospitals:24時間営業、J Park向かい、エンカントから最も近い中・大型病院。韓国人看護師はいないので、直接救急室へ(Grabで3〜10分)。
- セブ・デハン・メディカル・デンタルセンター(韓国系病院):月〜土 9:00〜17:30、日 9:00〜12:00、マクドナルド・マリバゴ向かい。韓国人担当者カカオトーク:Klondike1001
- キム病院(韓国系病院):月〜土 9:00〜19:00、日曜休診、J Park真向かいのChance Mall内。韓国人担当者カカオトーク:gisung100。海外旅行保険の請求ができないことがあるので事前に確認してください。
デハンとキム病院は同行サービスがありません。カカオトークで韓国人担当者に相談して予約してください。$faq$,
  $faq$發高燒請馬上告訴護士或職員。
- 校內醫師問診:每週四 13:30–14:30 ARC 醫院(診所)醫師來校(不用預約,另約時間須預約)。診斷、驗血、處方箋500披索,現金。藥可自行到藥局買或透過診所醫師代買。
- UC Med(宿霧醫科大學附屬診所)— 最常去:週一、二、四、五 11:00–16:00(週三和週末休診),距 Encanto 12公里(約1小時)。韓籍護士 KakaoTalk:ucmedkorean。Encanto 護士可陪同 — 請事先填寫陪同服務申請表(每天1次,搭 Grab 前往,與當天同行者分攤車資)。
- ARC Hospitals:24小時營業,在 J Park 對面,是離 Encanto 最近的中大型醫院。沒有韓籍護士,直接去急診(Grab 3–10分鐘)。
- 宿霧大韓醫療牙科中心(韓人醫院):週一至週六 9:00–17:30,週日 9:00–12:00,在麥當勞 Maribago 對面。韓籍負責人 KakaoTalk:Klondike1001
- 金醫院(韓人醫院):週一至週六 9:00–19:00,週日休診,在 J Park 正對面的 Chance Mall。韓籍負責人 KakaoTalk:gisung100。有時無法申請海外旅遊保險理賠,請先確認。
大韓和金醫院沒有陪同服務,請用 KakaoTalk 和韓籍負責人諮詢預約。$faq$,
  $faq$发高烧请马上告诉护士或工作人员。
- 校内医生问诊:每周四 13:30–14:30 ARC 医院(诊所)医生来校(不用预约,另约时间须预约)。诊断、验血、处方500比索,现金。药可自行到药店买或通过诊所医生代买。
- UC Med(宿务医科大学附属诊所)— 最常去:周一、二、四、五 11:00–16:00(周三和周末休诊),距 Encanto 12公里(约1小时)。韩籍护士 KakaoTalk:ucmedkorean。Encanto 护士可陪同 — 请事先填写陪同服务申请表(每天1次,打 Grab 前往,与当天同行者分摊车费)。
- ARC Hospitals:24小时营业,在 J Park 对面,是离 Encanto 最近的中大型医院。没有韩籍护士,直接去急诊(Grab 3–10分钟)。
- 宿务大韩医疗牙科中心(韩人医院):周一至周六 9:00–17:30,周日 9:00–12:00,在麦当劳 Maribago 对面。韩籍负责人 KakaoTalk:Klondike1001
- 金医院(韩人医院):周一至周六 9:00–19:00,周日休诊,在 J Park 正对面的 Chance Mall。韩籍负责人 KakaoTalk:gisung100。有时无法申请海外旅游保险理赔,请先确认。
大韩和金医院没有陪同服务,请用 KakaoTalk 和韩籍负责人咨询预约。$faq$,
  $faq$Nếu sốt cao, báo ngay cho y tá hoặc nhân viên.
- Bác sĩ khám tại trường: mỗi thứ Năm 13:30–14:30, bác sĩ của ARC Hospital (phòng khám) đến khám (không cần hẹn; muốn giờ khác thì phải hẹn). Chẩn đoán, xét nghiệm máu, kê đơn: ₱500, tiền mặt. Tự mua thuốc ở nhà thuốc hoặc nhờ bác sĩ mua giúp.
- UC Med (phòng khám Đại học Y Cebu) — dùng nhiều nhất: thứ Hai/Ba/Năm/Sáu 11:00–16:00 (nghỉ thứ Tư và cuối tuần), cách khoảng 12 km / 1 tiếng. KakaoTalk y tá người Hàn: ucmedkorean. Y tá Encanto có thể đi cùng — điền trước phiếu đăng ký dịch vụ đi kèm (1 lần/ngày; đi Grab và chia tiền xe với người đi cùng hôm đó).
- ARC Hospitals: mở 24 giờ, đối diện J Park, bệnh viện vừa và lớn gần nhất. Không có y tá người Hàn; đến thẳng phòng cấp cứu (Grab 3–10 phút).
- Cebu Dae Han Medical & Dental Center (phòng khám Hàn): thứ Hai–thứ Bảy 9:00–17:30, Chủ nhật 9:00–12:00, đối diện McDonald's Maribago. KakaoTalk nhân viên người Hàn: Klondike1001.
- Kim Doctor's Medical Clinic (phòng khám Hàn): thứ Hai–thứ Bảy 9:00–19:00, nghỉ Chủ nhật, trong Chance Mall ngay đối diện J Park. KakaoTalk nhân viên người Hàn: gisung100. Đôi khi không yêu cầu được bảo hiểm du lịch, hãy kiểm tra trước.
Dae Han và Kim không có dịch vụ đi kèm — đặt lịch với nhân viên người Hàn qua KakaoTalk.$faq$,
  $faq$При высокой температуре сразу сообщите медсестре или сотрудникам.
- Врач в кампусе: каждый четверг 13:30–14:30 принимает врач ARC Hospital (клиника) (без записи; на другое время — по записи). Диагностика, анализ крови, рецепт: ₱500 наличными. Лекарства покупайте в аптеке сами или через врача.
- UC Med (клиника Cebu Doctors' University) — чаще всего: пн/вт/чт/пт 11:00–16:00 (ср и выходные — выходной), около 12 км / 1 час. KakaoTalk корейской медсестры: ucmedkorean. Медсестра Encanto может поехать с вами — заранее заполните форму сопровождения (1 раз в день; едете на Grab и делите оплату с другими, кто едет в тот день).
- ARC Hospitals: круглосуточно, напротив J Park, ближайшая средне-крупная больница. Корейской медсестры нет; идите сразу в приёмный покой (Grab 3–10 мин).
- Cebu Dae Han Medical & Dental Center (корейская клиника): пн–сб 9:00–17:30, вс 9:00–12:00, напротив McDonald's Maribago. KakaoTalk корейского сотрудника: Klondike1001.
- Kim Doctor's Medical Clinic (корейская клиника): пн–сб 9:00–19:00, вс выходной, в Chance Mall прямо напротив J Park. KakaoTalk корейского сотрудника: gisung100. Страховка путешественника здесь иногда не принимается — уточните заранее.
В Dae Han и Kim сопровождения нет — записывайтесь через корейского сотрудника в KakaoTalk.$faq$,
  $faq$Si tienes fiebre alta, avisa enseguida a la enfermera o al personal.
- Médico en el campus: cada jueves de 13:30 a 14:30 viene un médico del ARC Hospital (clínica) (sin cita; para otra hora, con cita). Diagnóstico, análisis de sangre y receta: ₱500 en efectivo. Compra el medicamento en una farmacia o a través del médico.
- UC Med (clínica de Cebu Doctors' University), la más usada: lun/mar/jue/vie 11:00–16:00 (cerrada miércoles y fines de semana), a unos 12 km / 1 hora. KakaoTalk de la enfermera coreana: ucmedkorean. La enfermera de Encanto puede acompañarte: rellena antes el formulario de acompañamiento (una vez al día; vais en Grab y se comparte el coste con quienes vayan ese día).
- ARC Hospitals: abierto 24 horas, frente a J Park, el hospital mediano-grande más cercano. No hay enfermera coreana; ve directamente a urgencias (Grab 3–10 min).
- Cebu Dae Han Medical & Dental Center (clínica coreana): lun–sáb 9:00–17:30, dom 9:00–12:00, frente al McDonald's de Maribago. KakaoTalk del encargado coreano: Klondike1001.
- Kim Doctor's Medical Clinic (clínica coreana): lun–sáb 9:00–19:00, cerrada el domingo, en Chance Mall justo frente a J Park. KakaoTalk del encargado coreano: gisung100. A veces no acepta reclamaciones del seguro de viaje; compruébalo antes.
Dae Han y Kim no tienen servicio de acompañamiento: pide cita con su encargado coreano por KakaoTalk.$faq$,
  $faq$hospital clinic doctor sick fever nurse emergency medicine korean hospital uc med arc dae han kim 병원 아파요 아플때 의사 간호사 응급실 약 한인병원 동행 문진 病院 医者 看護師 救急 薬 醫院 医院 醫生 医生 護士 护士 急診 急诊 bệnh viện bác sĩ y tá cấp cứu больница врач медсестра скорая hospital médico enfermera urgencias$faq$,
  true,
  3510
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$Hospitals: where do I go when I am sick?$faq$);

insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto',
  'health',
  $faq$What health risks should I watch out for (dengue, rabies)?$faq$,
  $faq$조심해야 할 건강 문제는(뎅기열, 광견병)?$faq$,
  $faq$気をつけるべき健康リスクは(デング熱、狂犬病)?$faq$,
  $faq$要注意哪些健康問題(登革熱、狂犬病)?$faq$,
  $faq$要注意哪些健康问题(登革热、狂犬病)?$faq$,
  $faq$Cần chú ý rủi ro sức khỏe nào (sốt xuất huyết, bệnh dại)?$faq$,
  $faq$Каких рисков для здоровья остерегаться (денге, бешенство)?$faq$,
  $faq$¿Qué riesgos de salud debo vigilar (dengue, rabia)?$faq$,
  $faq$- Basics: wash your hands and brush your teeth after coming back from outside; carry hand sanitiser; avoid street food. Big temperature differences from air conditioning can make you sick — bring a light jacket and don't leave the AC on all night.
- Dengue: spread by mosquitoes. A few days to a week later you get a fever up to 40°C and a red rash on the hands and feet. Most people recover in a few days of treatment. Tell the nurse or staff right away if you have a high fever, and use mosquito repellent when you go out.
- Rabies: from bites or scratches of infected dogs, cats and other animals. Once it develops it is almost always fatal, but a vaccine given before symptoms stops it — go to a hospital for the vaccine right after a bite. Many cases come from puppies and kittens, so don't touch or go near stray dogs or cats.$faq$,
  $faq$- 기본: 외출 후 돌아오면 손과 입 위생을 철저히 하고, 소독액을 가지고 다니세요. 노점 음식은 가급적 피하세요. 에어컨으로 바깥과 온도 차가 크면 냉방병이 생길 수 있으니 얇은 겉옷을 준비하고, 잘 때는 에어컨을 계속 켜 두지 마세요.
- 뎅기열: 바이러스를 가진 모기에 물려서 걸려요. 며칠~1주 뒤 40도 고열과 손발 끝 붉은 발진이 생겨요. 대부분 며칠 치료하면 회복돼요. 고열이 나면 바로 간호사나 스태프에게 알리고, 외출할 때 모기 기피제를 쓰세요.
- 광견병: 바이러스를 가진 개, 고양이 등에게 물리거나 긁혀서 걸려요. 발병하면 치사율이 거의 100%지만, 발병 전에 백신을 맞으면 막을 수 있어요. 물리면 바로 병원에 가서 백신을 맞으세요. 강아지나 새끼 고양이에게 물린 경우가 많으니 들개나 길고양이는 만지지도, 가까이 가지도 마세요.$faq$,
  $faq$- 基本:外出から戻ったら手洗い・歯みがきを徹底し、消毒液を持ち歩いてください。屋台の食べ物はなるべく避けてください。エアコンで外との温度差が大きいと冷房病になることがあるので、薄手の上着を用意し、寝る時はエアコンをつけっぱなしにしないでください。
- デング熱:ウイルスを持つ蚊に刺されて感染します。数日〜1週間後に40度の高熱と手足の先の赤い発疹が出ます。ほとんどは数日の治療で回復します。高熱が出たらすぐ看護師かスタッフに伝え、外出時は虫よけを使ってください。
- 狂犬病:ウイルスを持つ犬や猫などに噛まれたり引っかかれたりして感染します。発症すると致死率はほぼ100%ですが、発症前にワクチンを打てば防げます。噛まれたらすぐ病院でワクチンを打ってください。子犬や子猫に噛まれるケースが多いので、野良犬や野良猫には触らず、近づかないでください。$faq$,
  $faq$- 基本:外出回來後務必洗手、刷牙,隨身攜帶消毒液,盡量避免路邊攤。冷氣讓室內外溫差太大容易得冷氣病,請準備薄外套,睡覺時不要整晚開冷氣。
- 登革熱:被帶病毒的蚊子叮咬感染。數天到1週後會發燒到40度,手腳末端出現紅疹。大多數治療幾天就會康復。發高燒請馬上告訴護士或職員,外出時請用防蚊液。
- 狂犬病:被帶病毒的狗、貓等動物咬傷或抓傷感染。發病後致死率幾乎100%,但發病前接種疫苗可以阻止。被咬後請馬上去醫院打疫苗。很多病例是被小狗小貓咬的,請不要摸也不要靠近流浪狗或流浪貓。$faq$,
  $faq$- 基本:外出回来后务必洗手、刷牙,随身携带消毒液,尽量避免路边摊。空调让室内外温差太大容易得空调病,请准备薄外套,睡觉时不要整晚开空调。
- 登革热:被带病毒的蚊子叮咬感染。几天到1周后会发烧到40度,手脚末端出现红疹。大多数治疗几天就会康复。发高烧请马上告诉护士或工作人员,外出时请用驱蚊液。
- 狂犬病:被带病毒的狗、猫等动物咬伤或抓伤感染。发病后致死率几乎100%,但发病前接种疫苗可以阻止。被咬后请马上去医院打疫苗。很多病例是被小狗小猫咬的,请不要摸也不要靠近流浪狗或流浪猫。$faq$,
  $faq$- Cơ bản: về từ bên ngoài hãy rửa tay, đánh răng kỹ; mang theo nước sát khuẩn; hạn chế đồ ăn đường phố. Chênh lệch nhiệt độ lớn do điều hòa dễ gây ốm — mang áo khoác mỏng và đừng bật điều hòa cả đêm.
- Sốt xuất huyết: lây qua muỗi. Vài ngày đến 1 tuần sau sẽ sốt đến 40°C và nổi ban đỏ ở tay chân. Đa số khỏi sau vài ngày điều trị. Sốt cao hãy báo ngay y tá hoặc nhân viên, ra ngoài nhớ dùng thuốc chống muỗi.
- Bệnh dại: do bị chó, mèo hay động vật mang virus cắn hoặc cào. Khi đã phát bệnh gần như tử vong 100%, nhưng tiêm vắc-xin trước khi phát bệnh sẽ ngăn được — bị cắn hãy đến bệnh viện tiêm ngay. Nhiều ca do chó con, mèo con, nên đừng chạm hay lại gần chó mèo hoang.$faq$,
  $faq$- Основное: вернувшись с улицы, мойте руки и чистите зубы; носите с собой антисептик; избегайте уличной еды. Большая разница температур из-за кондиционера может вызвать простуду — возьмите лёгкую куртку и не оставляйте кондиционер на всю ночь.
- Денге: переносится комарами. Через несколько дней — неделю поднимается температура до 40°C и появляется красная сыпь на руках и ногах. Большинство выздоравливают за несколько дней лечения. При высокой температуре сразу сообщите медсестре или сотрудникам; на улице пользуйтесь репеллентом.
- Бешенство: от укусов или царапин заражённых собак, кошек и других животных. После появления симптомов почти всегда смертельно, но прививка до симптомов останавливает болезнь — после укуса сразу идите в больницу за вакциной. Часто кусают щенки и котята, поэтому не трогайте бездомных собак и кошек и не подходите к ним.$faq$,
  $faq$- Lo básico: al volver de fuera, lávate las manos y los dientes; lleva gel desinfectante; evita la comida callejera. Los cambios bruscos de temperatura por el aire acondicionado pueden enfermarte: lleva una chaqueta ligera y no dejes el aire puesto toda la noche.
- Dengue: lo transmiten los mosquitos. De unos días a una semana después aparece fiebre de hasta 40 °C y sarpullido rojo en manos y pies. La mayoría se recupera en pocos días de tratamiento. Si tienes fiebre alta, avisa enseguida a la enfermera o al personal, y usa repelente al salir.
- Rabia: por mordeduras o arañazos de perros, gatos u otros animales infectados. Una vez aparece es casi siempre mortal, pero la vacuna antes de los síntomas la detiene: tras una mordedura, ve al hospital a vacunarte de inmediato. Muchos casos vienen de cachorros y gatitos, así que no toques ni te acerques a perros o gatos callejeros.$faq$,
  $faq$health dengue rabies mosquito dog cat bite fever aircon hygiene 건강 뎅기열 광견병 모기 개 고양이 물림 냉방병 위생 デング熱 狂犬病 蚊 犬 猫 登革熱 登革热 狂犬病 蚊子 sốt xuất huyết bệnh dại muỗi денге бешенство комар dengue rabia mosquito$faq$,
  true,
  3520
where not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = $faq$What health risks should I watch out for (dengue, rabies)?$faq$);

-- Local fees (copied from the Capital question)
insert into public.campus_bot_faq (campus, category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, answer, answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es, keywords, active, sort)
select 'Encanto', category, question, question_ko, question_ja, question_zh, question_cn, question_vi, question_ru, question_es, replace(replace(replace(replace(replace(replace(replace(replace(answer, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_ko, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_ja, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_zh, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_cn, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_vi, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_ru, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), replace(replace(replace(replace(replace(replace(replace(replace(answer_es, 'Table 2', 'Table 1'), '2번 테이블', '1번 테이블'), '2番テーブル', '1番テーブル'), '2號桌', '1號桌'), '2号桌', '1号桌'), 'bàn số 2', 'bàn số 1'), 'стола 2', 'стола 1'), 'Mesa 2', 'Mesa 1'), keywords, true, 3300
from public.campus_bot_faq
where question = 'How much are the local fees?' and coalesce(campus, '') <> 'Encanto'
  and not exists (select 1 from public.campus_bot_faq where campus = 'Encanto' and question = 'How much are the local fees?')
order by id
limit 1;

-- Check: questions per campus and category
select coalesce(campus, '(every campus)') as campus, category, count(*) as questions
from public.campus_bot_faq where active group by 1, 2 order by 1, 2;
