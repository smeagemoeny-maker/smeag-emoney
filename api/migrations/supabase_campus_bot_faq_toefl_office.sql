-- TOEFL registration FAQ: register at Office 15 (safe to re-run)
update public.campus_bot_faq set
  answer    = $$At Office 15, at least 2 weeks before the test date. You need your ETS TOEFL website account. If SMEAG registers for you, there is no refund.$$,
  answer_ko = $$시험일 2주 전까지 오피스 15번에서 등록합니다. ETS TOEFL 웹사이트 계정이 필요합니다. SMEAG 대행으로 접수하면 환불되지 않습니다.$$,
  answer_ja = $$試験日の2週間前までにオフィス15番で登録します。ETS TOEFLサイトのアカウントが必要です。SMEAGが代行した場合は返金できません。$$,
  answer_zh = $$考試日2週前在15號辦公室登記，需要ETS TOEFL網站帳號。由SMEAG代辦報名不退費。$$,
  answer_cn = $$考试日2周前在15号办公室登记，需要ETS TOEFL网站账号。由SMEAG代办报名不退费。$$,
  answer_vi = $$Tại Văn phòng số 15, ít nhất 2 tuần trước ngày thi. Cần tài khoản trên trang ETS TOEFL. Nếu SMEAG đăng ký giúp thì không hoàn tiền.$$,
  answer_ru = $$В офисе № 15, не позднее чем за 2 недели до экзамена. Нужен аккаунт на сайте ETS TOEFL. Если регистрирует SMEAG, деньги не возвращаются.$$,
  answer_es = $$En la Oficina 15, al menos 2 semanas antes. Necesitas tu cuenta del sitio ETS TOEFL. Si SMEAG te inscribe, no hay reembolso.$$
where question = 'How do I register for the official TOEFL test?';
