-- Pinned notice for every campus: stay-out / travel rules (safety education, weekday permission)
-- and the safety cautions from the "Safety Education for Weekend and Holiday" form.
-- Safe to run more than once: the notice is matched by its English title and its text is refreshed.

insert into public.campus_notices (campus, title_en, title_ko, body_en, body_ko, pinned, published_at)
select 'Capital', 'APPLICATION FORM IN&OUT / STAY OUT / TRAVEL (FOR SCHOOL)', '외출 / 외박 / 여행 신청 안내 (학교 제출용)', '', '', true, now()
where not exists (select 1 from public.campus_notices where title_en = 'APPLICATION FORM IN&OUT / STAY OUT / TRAVEL (FOR SCHOOL)');

update public.campus_notices set pinned = true,
  body_en = $$Offline safety education: every Friday 12:40 PM
Online safety education: Friday, after the offline safety education, until 6:00 PM only

If you plan to travel or go out on weekdays, you need to ask permission from your manager at the main office, 9:00 AM - 6:00 PM only.

[Cautions when you meet a resident]
1. Avoid arguments with residents.
2. Avoid talking with strangers.
3. Don't use insulting words or rude body language.
4. Don't wear lots of jewelry.
5. Don't give money to street children; you can become a victim of pickpocketing.
6. Avoid people suggesting prostitutes on the streets late at night.
7. Don't give your cellphone number or text messages to strangers for English conversation.

[Cautions when you use transportation]
1. Avoid riding a jeepney, multi-cab or tricycle.
2. Lock the doors when you ride a taxi.
3. Report to the LTO (Land Transportation Office) if a taxi driver charges an unacceptable fare.
4. Don't bring too much money; prepare small bills and coins.
5. Double-check your seat when you leave the vehicle.
6. Avoid arguments with taxi drivers.
7. Be careful with your bag and wallet on a jeepney.

[Cautions inside a club]
1. Don't drink too much.
2. Don't get separated from your companions.
3. Be careful with women working in KTVs or clubs, or anyone who tries to approach you secretly.
4. Don't get involved in any argument or fight.
5. If you get into an argument with a resident, leave as soon as possible.
6. If the problem is serious, contact the SMEAG manager and then report to the police immediately.
7. Be extra careful with people who offer you drinks or cigarettes (they might contain drugs).
8. Avoid revealing clothes that may lead to sexual harassment.
9. Strictly avoid drinking privately with people you meet in the club.
10. Avoid sexual relationships with people you meet in clubs (AIDS and other sexually transmitted diseases).
11. Don't give your cellphone number to strangers you meet in the club.

[Others]
1. Avoid carrying a large amount of money.
2. Avoid dangerous places (Mango Square, Colon, KTV clubs and casinos). SMEAG can't help you with incidents in these places.
3. Be careful with food; it spoils easily.
4. Don't try to settle incidents with money by yourself.
5. If you are arrested, don't explain or sign any document until a lawyer arrives.

[In case of emergency]
1. Find anyone nearby for help.
2. Calm down and call 116 (Emergency Hotline).
3. Call the SMEAG office or your manager directly.

[Manager contact in case of emergency]
- Mr. Fumi (Japan): 0995-621-0224
- Ms. Choi (Korea): 0961-742-5248
- Ms. Doris (China): 0908-650-7927
- Mr. Sidney (Taiwan): 0919-978-5471
- Ms. Anna (Russia): 0945-329-6580$$,
  body_ko = $$오프라인 안전교육: 매주 금요일 오후 12:40
온라인 안전교육: 금요일 오프라인 안전교육 이후 ~ 오후 6시까지만

평일에 여행·외출할 계획이 있으면 메인 오피스에서 담당 매니저에게 허가를 받아야 합니다 (오전 9시 ~ 오후 6시만 가능).

[현지인을 만날 때 주의사항]
1. 현지인과 말다툼을 피하세요.
2. 낯선 사람과 대화하지 마세요.
3. 모욕적인 말이나 무례한 몸짓을 하지 마세요.
4. 장신구를 많이 착용하지 마세요.
5. 길거리 아이들에게 돈을 주지 마세요. 소매치기를 당할 수 있습니다.
6. 늦은 밤 길거리에서 성매매를 권하는 사람을 피하세요.
7. 영어 대화를 목적으로 낯선 사람에게 개인 휴대폰 번호를 주거나 문자를 보내지 마세요.

[교통수단 이용 시 주의사항]
1. 지프니, 멀티캡, 트라이시클은 타지 마세요.
2. 택시를 타면 문을 잠그세요.
3. 택시 기사가 부당한 요금을 요구하면 LTO(육상교통국)에 신고하세요.
4. 돈을 많이 가지고 다니지 말고 소액권과 동전을 준비하세요.
5. 내릴 때 자리에 두고 내린 물건이 없는지 다시 확인하세요.
6. 택시 기사와 말다툼을 피하세요.
7. 지프니에서는 가방과 지갑을 조심하세요.

[클럽 안에서 주의사항]
1. 과음하지 마세요.
2. 일행과 떨어지지 마세요.
3. KTV나 클럽에서 일하는 여성, 몰래 접근하는 사람을 조심하세요.
4. 말다툼이나 싸움에 휘말리지 마세요.
5. 현지인과 말다툼이 생기면 가능한 한 빨리 자리를 떠나세요.
6. 문제가 심각하면 SMEAG 매니저에게 연락한 뒤 즉시 경찰에 신고하세요.
7. 술이나 담배를 권하는 사람을 특히 조심하세요 (마약이 들어 있을 수 있습니다).
8. 성희롱을 유발할 수 있는 노출이 심한 옷은 피하세요.
9. 클럽에서 만난 사람과 따로 술을 마시는 것은 절대 피하세요.
10. 클럽에서 만난 사람과 성관계를 피하세요 (에이즈 등 성병 감염 위험).
11. 클럽에서 만난 낯선 사람에게 개인 휴대폰 번호를 주지 마세요.

[기타]
1. 큰돈을 가지고 다니지 마세요.
2. 위험한 장소(망고 스퀘어, 콜론, KTV 클럽, 카지노)에 가지 마세요. 이곳에서 생긴 사고는 SMEAG가 도와드릴 수 없습니다.
3. 음식이 쉽게 상하니 조심하세요.
4. 사고가 생겼을 때 개인적으로 돈으로 해결하려 하지 마세요.
5. 체포되었을 경우, 변호사가 올 때까지 어떤 설명도 하지 말고 어떤 서류에도 서명하지 마세요.

[응급 상황 시]
1. 주변 사람에게 도움을 요청하세요.
2. 침착하게 116(긴급 핫라인)에 전화하세요.
3. SMEAG 오피스나 매니저에게 바로 전화하세요.

[응급 시 매니저 연락처]
- Mr. Fumi (일본): 0995-621-0224
- Ms. Choi (한국): 0961-742-5248
- Ms. Doris (중국): 0908-650-7927
- Mr. Sidney (대만): 0919-978-5471
- Ms. Anna (러시아): 0945-329-6580$$
where title_en = 'APPLICATION FORM IN&OUT / STAY OUT / TRAVEL (FOR SCHOOL)';
