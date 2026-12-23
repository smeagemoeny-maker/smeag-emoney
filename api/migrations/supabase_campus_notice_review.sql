-- Notice for Capital campus: how to write a Google review and get the reward (same rules as the bot FAQ
-- "Is there a Google review event?", December 2026), and how to send the link in the app (Home > review card).
-- Safe to run more than once: the notice is matched by its English title and its text is refreshed.

insert into public.campus_notices (campus, title_en, title_ko, body_en, body_ko, pinned, published_at)
select 'Capital', 'HOW TO WRITE A REVIEW (REWARD)', '리뷰 작성 방법 (혜택 안내)', '', '', false, now()
where not exists (select 1 from public.campus_notices where title_en = 'HOW TO WRITE A REVIEW (REWARD)');

update public.campus_notices set
  campus = 'Capital',
  title_ko = '리뷰 작성 방법 (혜택 안내)',
  body_en = $$Write a Google review of SMEAG and get a reward (choose one):
- 1 night FREE stay (only if a room is free)
- 30% OFF your total electricity bill (no refund if you use less)

[How to write]
1. Open Google Maps and search "SMEAG 1st Campus CAPITAL".
2. Reviews tab > choose 5 stars.
3. Upload 5 or more photos:
 - 3 required: 6F Study Lounge, 1F MPR, and a photo with a teacher OR of you traveling during your study period
 - Choose 2 more: 6F IELTS or TOEFL sign, cafe, school event on the 2nd floor, classroom, gym, playing table tennis, dining hall
4. Write 1,000+ characters (Chinese / Taiwanese students: 500+). Your native language is OK.
5. Post it.

Share your honest experience: classes, teachers, dorm, meals, environment and your progress.

[Get your reward]
In the app, tap "Write a review, get a reward" on Home > "Send your review link", and send the link (a screenshot helps).
The office checks it and gives your reward. You can also have it checked by your country manager or at Window 2 or 3.
One reward per student.$$,
  body_ko = $$구글에 SMEAG 리뷰를 작성하면 혜택을 드립니다 (둘 중 하나 선택):
- 1박 숙박 무료 (빈 방이 있을 때만 가능)
- 전기세 총 비용 30% 차감 (적게 사용해도 환불되지 않음)

[작성 방법]
1. 구글 지도에서 "SMEAG 1st Campus CAPITAL" 검색
2. 리뷰 탭 → 별 5개 선택
3. 사진 5장 이상 첨부
 - 필수 3장: 6층 스터디 라운지, 1층 MPR, 선생님과 함께 찍은 사진 또는 연수 기간 중 여행 사진
 - 선택 2장: 6층 IELTS·TOEFL 사인, 카페, 2층 학교 행사, 강의실, 헬스장, 탁구, 식당
4. 1,000자 이상 작성 (중국·대만 학생은 500자 이상), 자국어로 작성 가능
5. 게시

수업·선생님·기숙사·식사·주변 환경·실력 향상 경험 등을 솔직하게 써 주세요.

[혜택 받기]
앱 홈 화면의 '리뷰 쓰고 혜택 받기' → '리뷰 링크 올리기'에서 리뷰 링크를 보내 주세요 (캡처 화면도 함께 올리면 좋아요).
오피스에서 확인 후 혜택을 드립니다. 각국 매니저나 2번·3번 창구에서 확인받을 수도 있습니다.
혜택은 학생 1명당 1회입니다.$$
where title_en = 'HOW TO WRITE A REVIEW (REWARD)';
