-- SMEAG bot FAQ: Google Review event rules updated (December 2026).
-- Photos: 3+ -> 5+ (3 required: 6F Study Lounge, 1F MPR, a photo with a teacher OR traveling during the study period;
-- choose 2 more: 6F IELTS/TOEFL sign, cafe, 2F school event, classroom, gym, table tennis, dining hall).
-- Electricity reward: 30% off the excess -> 30% off the total electricity bill (no refund if less is used).
-- Characters unchanged: 1,000+ (Chinese / Taiwanese students 500+).
-- Run after supabase_campus_bot_faq_review.sql. Safe to run more than once.

update public.campus_bot_faq set
  answer = $$Yes. Write a Google review and get a reward (choose one): 1 night FREE stay, or 30% OFF your total electricity bill (no refund if you use less).
1. Upload 5 or more photos:
 - 3 required: 6F Study Lounge, 1F MPR, and a photo with a teacher OR of you traveling during your study period
 - Choose 2 more: 6F IELTS or TOEFL sign, cafe, school event on the 2nd floor, classroom, gym, playing table tennis, dining hall
2. Write 1,000+ characters (your native language is OK).
3. After posting, get it checked by your country manager or at Window 2 or 3.
How: search "SMEAG 1st Campus CAPITAL" in Google Maps > Reviews tab > 5 stars, add photos and text > Post.
Share your honest experience: classes, teachers, dorm, meals, environment, your progress. The free night may not be available if there are no rooms.
Guide: https://smeag-guide.vercel.app$$,
  answer_ko = $$네. 구글 리뷰를 작성하면 혜택(둘 중 하나 선택)을 드립니다: 1박 숙박 무료 또는 전기세 총 비용 30% 차감(적게 사용해도 환불되지 않음).
1. 사진 5장 이상 첨부
 - 필수 3장: 6층 스터디 라운지, 1층 MPR, 선생님과 함께 찍은 사진 또는 연수 기간 중 여행 사진
 - 선택 2장: 6층 IELTS·TOEFL 사인, 카페, 2층 학교 행사, 강의실, 헬스장, 탁구, 식당
2. 1,000자 이상 작성 (자국어로 작성 가능)
3. 작성 후 각국 매니저 또는 2번·3번 창구에서 확인받기
작성 방법: 구글 지도에서 "SMEAG 1st Campus CAPITAL" 검색 → 리뷰 탭 → 별 5개, 사진과 글 작성 → 게시
수업·선생님·기숙사·식사·주변 환경·실력 향상 경험 등을 솔직하게 써 주세요. 방이 없으면 1박 무료 혜택은 불가할 수 있습니다.
안내: https://smeag-guide.vercel.app$$,
  answer_ja = $$はい。Googleレビューを書くと特典(どちらか1つ)があります:1泊無料、または電気代総額30%割引(使用量が少なくても返金はありません)。
1. 写真5枚以上を添付
 - 必須3枚:6階自習ラウンジ、1階MPR、先生との写真 または 留学期間中の旅行写真
 - 選択2枚:6階IELTS・TOEFLのサイン、カフェ、2階の学校イベント、教室、ジム、卓球、食堂
2. 1,000文字以上で作成(日本語でOK)
3. 投稿後、各国マネージャーまたは2番・3番窓口で確認を受ける
書き方:Googleマップで「SMEAG 1st Campus CAPITAL」を検索 → クチコミタブ → 星5つ、写真と文章 → 投稿
授業・先生・寮・食事・環境・上達した経験などを正直に書いてください。空室がない場合、1泊無料は利用できないことがあります。
案内:https://smeag-guide.vercel.app$$,
  answer_zh = $$有。撰寫Google評論即可獲得獎勵(二擇一):免費住宿1晚，或電費總額折抵30%(用量較少也不退款)。
1. 上傳5張以上照片
 - 必選3張:6樓自習室、1樓MPR、與老師的合照或遊學期間的旅遊照片
 - 另選2張:6樓IELTS或TOEFL標誌、咖啡廳、2樓學校活動、教室、健身房、桌球、餐廳
2. 撰寫500字以上(可使用母語)
3. 發布後，請向各國經理或2號・3號窗口確認
撰寫方法:在Google地圖搜尋「SMEAG 1st Campus CAPITAL」→ 評論分頁 → 5顆星，加入照片和文字 → 發布
請真實分享您的經驗:課程、老師、宿舍、餐點、環境、學習進步等。如無空房，免費住宿可能無法提供。
說明:https://smeag-guide.vercel.app$$,
  answer_cn = $$有。在小红书或抖音发布好评即可获得优惠(只能二选一):免费延期住宿一天，或水电费总额享七折优惠(用量较少也不退款)。
1. 上传5张以上照片
 - 必选3张:6楼自习室、1楼MPR、与老师的合影或学习期间的旅行照片
 - 另选2张:6楼IELTS或TOEFL标识、咖啡厅、2楼学校活动、教室、健身房、乒乓球、餐厅
2. 发布的文字内容不少于500字
3. 发布后请先交由中文经理核实。核实通过后，前往2号窗口换领免费延期一天住宿，或前往3号窗口换领水电费总额七折优惠。
请真实分享您的经历:课程、老师、宿舍、餐食、环境、学习进步等。如无空房，免费延期住宿可能无法提供。
说明:https://smeag-guide.vercel.app$$,
  answer_vi = $$Có. Viết đánh giá Google để nhận ưu đãi (chọn 1): miễn phí 1 đêm, hoặc giảm 30% trên tổng tiền điện (dùng ít hơn cũng không được hoàn tiền).
1. Đăng 5 ảnh trở lên
 - Bắt buộc 3 ảnh: phòng tự học tầng 6, MPR tầng 1, ảnh với giáo viên HOẶC ảnh du lịch trong thời gian học
 - Chọn thêm 2 ảnh: biển IELTS hoặc TOEFL tầng 6, quán cà phê, sự kiện của trường ở tầng 2, lớp học, phòng gym, chơi bóng bàn, nhà ăn
2. Viết 1.000 ký tự trở lên (viết bằng tiếng Việt OK)
3. Sau khi đăng, xác nhận với quản lý quốc gia của bạn hoặc tại quầy số 2 hoặc 3
Cách viết: tìm "SMEAG 1st Campus CAPITAL" trên Google Maps → tab Bài đánh giá → 5 sao, thêm ảnh và nội dung → Đăng
Hãy chia sẻ trung thực trải nghiệm của bạn: lớp học, giáo viên, ký túc xá, bữa ăn, môi trường, sự tiến bộ. Nếu không còn phòng trống, ưu đãi miễn phí 1 đêm có thể không áp dụng được.
Hướng dẫn: https://smeag-guide.vercel.app$$,
  answer_ru = $$Да. Напишите отзыв в Google и получите бонус (на выбор): 1 ночь бесплатно или скидку 30% от общей суммы за электроэнергию (при меньшем расходе деньги не возвращаются).
1. Загрузите 5 или более фото
 - Обязательно 3: учебный зал на 6-м этаже, MPR на 1-м этаже, фото с преподавателем ИЛИ из поездки во время обучения
 - Ещё 2 на выбор: табличка IELTS или TOEFL на 6-м этаже, кафе, школьное мероприятие на 2-м этаже, класс, спортзал, настольный теннис, столовая
2. Напишите 1 000+ символов (можно на русском языке)
3. После публикации покажите отзыв менеджеру вашей страны или в окне 2 или 3
Как написать: найдите «SMEAG 1st Campus CAPITAL» в Google Картах → вкладка «Отзывы» → 5 звёзд, фото и текст → Опубликовать
Честно расскажите о своём опыте: занятия, преподаватели, общежитие, питание, окружение, ваш прогресс. При отсутствии свободных комнат бесплатная ночь может быть недоступна.
Гид: https://smeag-guide.vercel.app$$,
  answer_es = $$Sí. Escribe una reseña en Google y recibe un premio (elige uno): 1 noche GRATIS o un 30% de descuento sobre el total de tu factura de luz (si consumes menos, no se devuelve la diferencia).
1. Sube 5 fotos o más
 - 3 obligatorias: sala de estudio del 6.º piso, MPR del 1.er piso, y una foto con un profesor O de un viaje durante tu estancia
 - Elige 2 más: cartel de IELTS o TOEFL del 6.º piso, cafetería, evento de la escuela en el 2.º piso, aula, gimnasio, jugando al tenis de mesa, comedor
2. Escribe 1.000 caracteres o más (puedes escribir en tu idioma)
3. Después de publicarla, haz que la revise el encargado de tu país o la Ventanilla 2 o 3
Cómo: busca "SMEAG 1st Campus CAPITAL" en Google Maps → pestaña Reseñas → 5 estrellas, añade fotos y texto → Publicar
Cuenta tu experiencia con sinceridad: clases, profesores, residencia, comidas, entorno y tu progreso. La noche gratis puede no estar disponible si no hay habitaciones libres.
Guía: https://smeag-guide.vercel.app$$
where question = 'Is there a Google review event?';
