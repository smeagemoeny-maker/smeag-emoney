-- SMEAG bot FAQ: Google Review event (from the SMEAG Student Guide, https://smeag-guide.vercel.app).
-- As in the guide, Simplified Chinese (answer_cn) describes the Xiaohongshu / Douyin version (500+ characters,
-- checked by the Chinese manager), and Traditional Chinese (answer_zh) asks for 500+ characters.
-- Needs supabase_campus_bot_faq_i18n.sql first (answer_<lang> columns). Safe to run more than once.

insert into public.campus_bot_faq (question, answer, keywords, sort,
  answer_ko, answer_ja, answer_zh, answer_cn, answer_vi, answer_ru, answer_es)
select
  'Is there a Google review event?',
  $$Yes. Write a Google review and get a reward (choose one): 1 night FREE stay, or 30% OFF the excess electricity charge.
1. Upload 3 or more photos: selfies at the school (with teachers or classmates), study lounge photos, trip photos from your study period.
2. Write 1,000+ characters (your native language is OK).
3. After posting, get it checked by your country manager or at Window 2 or 3.
How: search "SMEAG 1st Campus CAPITAL" in Google Maps > Reviews tab > 5 stars, add photos and text > Post.
Share your honest experience: classes, teachers, dorm, meals, environment, your progress. The free night may not be available if there are no rooms.
Guide: https://smeag-guide.vercel.app$$,
  'google review event reward free night stay electricity discount photo maps 구글 리뷰 이벤트 후기 혜택 무료 숙박 1박 전기세 할인 사진 グーグル レビュー 口コミ 评论 評論 好评 小红书 抖音 đánh giá отзыв reseña',
  90,
  $$네. 구글 리뷰를 작성하면 혜택(둘 중 하나 선택)을 드립니다: 1박 숙박 무료 또는 전기세 초과금 30% 차감.
1. 사진 3장 이상 첨부: 어학원 내 셀카(선생님 또는 친구들과), 스터디 라운지 사진, 연수 기간 중 여행 사진
2. 1,000자 이상 작성 (자국어로 작성 가능)
3. 작성 후 각국 매니저 또는 2번·3번 창구에서 확인받기
작성 방법: 구글 지도에서 "SMEAG 1st Campus CAPITAL" 검색 → 리뷰 탭 → 별 5개, 사진과 글 작성 → 게시
수업·선생님·기숙사·식사·주변 환경·실력 향상 경험 등을 솔직하게 써 주세요. 방이 없으면 1박 무료 혜택은 불가할 수 있습니다.
안내: https://smeag-guide.vercel.app$$,
  $$はい。Googleレビューを書くと特典(どちらか1つ)があります:1泊無料、または電気代超過分30%割引。
1. 写真3枚以上を添付:校内での自撮り(先生またはクラスメイトと)、自習室の写真、留学期間中の旅行写真
2. 1,000文字以上で作成(日本語でOK)
3. 投稿後、各国マネージャーまたは2番・3番窓口で確認を受ける
書き方:Googleマップで「SMEAG 1st Campus CAPITAL」を検索 → クチコミタブ → 星5つ、写真と文章 → 投稿
授業・先生・寮・食事・環境・上達した経験などを正直に書いてください。空室がない場合、1泊無料は利用できないことがあります。
案内:https://smeag-guide.vercel.app$$,
  $$有。撰寫Google評論即可獲得獎勵(二擇一):免費住宿1晚，或超額電費折抵30%。
1. 上傳3張以上照片:在學校內的自拍(與老師或同學合照)、自習室照片、遊學期間的旅遊照片
2. 撰寫500字以上(可使用母語)
3. 發布後，請向各國經理或2號・3號窗口確認
撰寫方法:在Google地圖搜尋「SMEAG 1st Campus CAPITAL」→ 評論分頁 → 5顆星，加入照片和文字 → 發布
請真實分享您的經驗:課程、老師、宿舍、餐點、環境、學習進步等。如無空房，免費住宿可能無法提供。
說明:https://smeag-guide.vercel.app$$,
  $$有。在小红书或抖音发布好评即可获得优惠(只能二选一):免费延期住宿一天，或超额水电费享七折优惠。
1. 上传3张以上照片:在学校内的自拍(与老师或同学合影)、自习室照片、学习期间的旅行照片
2. 发布的文字内容不少于500字
3. 发布后请先交由中文经理核实。核实通过后，前往2号窗口换领免费延期一天住宿，或前往3号窗口换领超额水电费七折优惠。
请真实分享您的经历:课程、老师、宿舍、餐食、环境、学习进步等。如无空房，免费延期住宿可能无法提供。
说明:https://smeag-guide.vercel.app$$,
  $$Có. Viết đánh giá Google để nhận ưu đãi (chọn 1): miễn phí 1 đêm, hoặc giảm 30% tiền điện vượt mức.
1. Đăng 3 ảnh trở lên: ảnh selfie trong trường (với giáo viên hoặc bạn học), ảnh phòng tự học, ảnh du lịch trong thời gian học
2. Viết 1.000 ký tự trở lên (viết bằng tiếng Việt OK)
3. Sau khi đăng, xác nhận với quản lý quốc gia của bạn hoặc tại quầy số 2 hoặc 3
Cách viết: tìm "SMEAG 1st Campus CAPITAL" trên Google Maps → tab Bài đánh giá → 5 sao, thêm ảnh và nội dung → Đăng
Hãy chia sẻ trung thực trải nghiệm của bạn: lớp học, giáo viên, ký túc xá, bữa ăn, môi trường, sự tiến bộ. Nếu không còn phòng trống, ưu đãi miễn phí 1 đêm có thể không áp dụng được.
Hướng dẫn: https://smeag-guide.vercel.app$$,
  $$Да. Напишите отзыв в Google и получите бонус (на выбор): 1 ночь бесплатно или скидку 30% на перерасход электроэнергии.
1. Загрузите 3 или более фото: селфи в школе (с преподавателями или одноклассниками), фото учебного зала, фото из поездок во время обучения
2. Напишите 1 000+ символов (можно на русском языке)
3. После публикации покажите отзыв менеджеру вашей страны или в окне 2 или 3
Как написать: найдите «SMEAG 1st Campus CAPITAL» в Google Картах → вкладка «Отзывы» → 5 звёзд, фото и текст → Опубликовать
Честно расскажите о своём опыте: занятия, преподаватели, общежитие, питание, окружение, ваш прогресс. При отсутствии свободных комнат бесплатная ночь может быть недоступна.
Гид: https://smeag-guide.vercel.app$$,
  $$Sí. Escribe una reseña en Google y recibe un premio (elige uno): 1 noche GRATIS o un 30% de descuento en el exceso de consumo eléctrico.
1. Sube 3 fotos o más: selfies en la escuela (con profesores o compañeros), fotos de la sala de estudio y fotos de viajes durante tu estancia
2. Escribe 1.000 caracteres o más (puedes escribir en tu idioma)
3. Después de publicarla, haz que la revise el encargado de tu país o la Ventanilla 2 o 3
Cómo: busca "SMEAG 1st Campus CAPITAL" en Google Maps → pestaña Reseñas → 5 estrellas, añade fotos y texto → Publicar
Cuenta tu experiencia con sinceridad: clases, profesores, residencia, comidas, entorno y tu progreso. La noche gratis puede no estar disponible si no hay habitaciones libres.
Guía: https://smeag-guide.vercel.app$$
where not exists (select 1 from public.campus_bot_faq where question = 'Is there a Google review event?');
