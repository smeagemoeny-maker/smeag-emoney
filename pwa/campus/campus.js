/* SMEAG Campus student app (plain script, no build step).
   API: /api/campus/* (api/src/campus.mjs). Request forms are drawn from GET /api/campus/config,
   so a new request type on the server shows up here without changing this file. */
(function () {
  'use strict';

  var IS_LOCAL = /^(localhost|127\.0\.0\.1)$/.test(location.hostname) || location.protocol === 'file:';
  var API = (function () {
    try { var o = localStorage.getItem('campusApiOrigin'); if (o) return o; } catch (e) { /* ignore */ }
    return IS_LOCAL ? 'http://localhost:8787' : location.origin;
  })();
  var TOKEN_KEY = 'smeagCampusToken';
  var LANG_KEY = 'smeagCampusLang';
  var LANGS = [['en', 'English'], ['ko', '한국어'], ['ja', '日本語'], ['vi', 'Tiếng Việt'], ['zh', '繁體中文 (台灣)'], ['cn', '简体中文'], ['es', 'Español'], ['ru', 'Русский']];
  var HTML_LANG = { zh: 'zh-Hant', cn: 'zh-Hans' };
  function pickLang(l) { return LANGS.some(function (x) { return x[0] === l; }) ? l : 'en'; }

  var app = document.getElementById('app');

  // ---------- storage ----------
  function lsGet(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function lsSet(k, v) { try { if (v == null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch (e) { /* ignore */ } }

  // ---------- state ----------
  var S = {
    token: lsGet(TOKEN_KEY),
    lang: pickLang(lsGet(LANG_KEY) || 'en'), // English by default; the student can switch
    config: null, me: null, notices: null, requests: null, scores: null, catalog: {},
    wallet: { kind: 'all', rows: [], next: null, summary: null, loaded: false },
    chat: [], chatBusy: false, signinMode: 'login', reqGroup: 'life'
  };

  // ---------- text ----------
  var T = {
    en: {
      appName: 'SMEAG Campus', signIn: 'Sign in', firstTime: 'First time here', studentId: 'Student ID', pin: 'PIN',
      pinHint: '4 to 6 digits', newPin: 'New PIN', confirmPin: 'Type the PIN again', signInBtn: 'Sign in', setPinBtn: 'Set my PIN',
      proveIt: 'Prove it is you', tapCard: 'Tap your student card on the back of this phone', tapStart: 'Start card reading',
      tapReading: 'Hold your card on the back of the phone…', tapDone: 'Card read', noNfc: 'This phone cannot read cards from the web (iPhone). Use the code from the office.',
      officeCode: 'Code from the office', officeCodeHint: 'If you cannot tap your card, enter 000000.',
      useCard: 'Use my card', useCode: 'Use an office code', pinMismatch: 'The two PINs are different.',
      home: 'Home', wallet: 'Wallet', requests: 'Requests', scores: 'Scores', bot: 'SMEAG Bot', botShort: 'Bot', notices: 'Notices', settings: 'Settings',
      hello: 'Hi', txHistory: 'View payment history', balance: 'E-money balance', available: 'Available', held: 'Held for requests', cardActive: 'Card active', cardFrozenMsg: 'Your card is frozen. It cannot pay at stores.',
      daysLeft: function (n) { return n >= 0 ? n + ' days left' : 'Course ended'; }, courseEnds: 'Course ends',
      quick: 'Quick requests', latestNotices: 'Notices', seeAll: 'See all', myOpen: 'Waiting for the office', none: 'Nothing here yet.',
      last30: 'Last 30 days', topUps: 'Top-ups', spent: 'Spent', all: 'All', in: 'Top-ups', out: 'Spending', loadMore: 'Load more',
      freeze: 'Freeze card', unfreeze: 'Unfreeze card', freezeAsk: 'Freeze your card? Nobody can pay with it until you unfreeze it.', freezeYes: 'Yes, freeze it',
      cancel: 'Cancel', frozenToast: 'Card frozen', unfrozenToast: 'Card unfrozen', topUpWhere: 'Top up with cash at the SMEAG office.',
      newRequest: 'New request', myRequests: 'My requests', send: 'Send request', sending: 'Sending…', sent: 'Request sent',
      fee: 'Fee', free: 'Free', total: 'Charged on approval', notEnough: 'Not enough e-money for this request.',
      chooseOption: 'Choose one', pickFile: 'Choose a photo or PDF', uploading: 'Uploading…', fileTooBig: 'The file is too large (max 3 MB).', removeFile: 'Remove', option: 'Option', noOptions: 'No options are open right now. Ask the office.', cancelReq: 'Cancel request', holdPill: 'HOLD', holdMsg: function (u, d, f) { return 'Your checkout deadline is ' + u + '. To stay until ' + d + ', there is an extra charge of ' + f + '.'; }, holdAccept: function (f) { return 'Pay ' + f + ' and stay'; }, holdOriginalBtn: 'Check out by the deadline', holdAcceptedMsg: function (f) { return 'You agreed to pay the extra amount. ' + f + ' will be taken from your e-money when the office approves.'; }, holdOriginalMsg: function (u) { return 'You will check out by the deadline (' + u + '). No extra charge.'; }, cancelled: 'Request cancelled',
      hkGrid: 'Next week (room numbers)', hkGridHint: 'Tap an empty time to choose it.', hkMine: 'Mine', reviewCta: 'Write a review, get a reward', reviewSend: 'Send your review link', closedNow: 'Not available now', needsFirst: 'Needs an approved', staffSays: 'Office note', paidTag: 'Paid', cashPay: 'Pay in cash at Office 7', cashTag: 'Cash', chargedNote: 'Charged from e-money', feeWaived: 'No charge (waived)',
      noScores: 'No mock test scores yet. They appear here after the academic office uploads them.', overall: 'Overall',
      listening: 'Listening', reading: 'Reading', writing: 'Writing', speaking: 'Speaking',
      botHello: 'Hi! I am SMEAG Bot. Ask me about e-money, requests, pickups, scores or school rules.',
      botPlaceholder: 'Ask a question…', botSend: 'Send', botFaq: 'From the SMEAG FAQ', botAi: 'Answered by SMEAG Bot (AI). Check important details with the office.',
      faqCats: { life: 'Campus life', academic: 'Academic', warning: 'Warnings', fees: 'Fees & visa', health: 'Hospitals', app: 'App & e-money' },
      faqBrowse: 'Questions by topic', faqBack: 'All topics',
      language: 'Language', changePin: 'Change PIN', oldPin: 'Current PIN', save: 'Save', saved: 'Saved', signOut: 'Sign out',
      offline: 'Cannot reach the server. Check your internet connection.', retry: 'Try again', perDay: '/ day', perWeek: '/ week',
      starts: 'Starts', capacity: 'Seats', groups: { life: 'Campus life', departure: 'Departure', academic: 'Academics' },
      departureHint: 'Do these in order: graduation check, checkout time, then e-money settlement.',
      entranceHint: 'Book your airport pickup before you fly. Your driver, a live map and the meeting place show up here.', driverLbl: 'Driver', liveMap: 'Live map & meeting place', driverSoon: 'The office will add your driver here.', meetLbl: 'Meeting place',
      signInAgain: 'Please sign in again.', lostCardHint: 'Lost your card? Freeze it right away.', optional: ' (optional)',
      forgotId: 'Forgot your student ID?', findIdTitle: 'Find my student ID', fullName: 'Full name',
      fullNameHint: 'As on your passport, e.g. KIM MINJI', startDate: 'First day of your course', startDateHint: 'The Monday your classes started at SMEAG.',
      findBtn: 'Find my student ID', foundId: 'Your student ID', useThisId: 'Use this ID', backToSignIn: 'Back to sign in',
      qrMode: 'Signed in with your personal QR code', qrHint: 'This shows your balance and history only. Sign in with your student ID and PIN to send requests, see scores or freeze your card.',
      qrSignin: 'Sign in with PIN', qrClose: 'Close', qrLoading: 'Opening your account…', qrHelp: 'How it works',
      inAppNfc: 'This page is open inside an app (Messenger, KakaoTalk…). Card reading only works in Chrome.', openChrome: 'Open in Chrome', nfcDenied: 'NFC permission was blocked. Open this page in Chrome, allow NFC, and make sure NFC is on in your phone settings. Or use the office code.', nfcOff: 'Turn on NFC in your phone settings, then try again.'
    },
    ko: {
      appName: 'SMEAG 캠퍼스', signIn: '로그인', firstTime: '처음 사용', studentId: '학번', pin: 'PIN',
      pinHint: '숫자 4~6자리', newPin: '새 PIN', confirmPin: 'PIN 다시 입력', signInBtn: '로그인', setPinBtn: 'PIN 설정',
      proveIt: '본인 확인', tapCard: '학생카드를 휴대폰 뒷면에 대주세요', tapStart: '카드 읽기 시작',
      tapReading: '카드를 휴대폰 뒷면에 대고 있어주세요…', tapDone: '카드 확인됨', noNfc: '이 휴대폰(아이폰)은 웹에서 카드를 읽을 수 없어요. 오피스 코드를 사용하세요.',
      officeCode: '오피스 코드', officeCodeHint: '카드를 찍을 수 없으면 000000 을 입력하세요.',
      useCard: '카드로 확인', useCode: '오피스 코드로 확인', pinMismatch: '두 PIN이 다릅니다.',
      home: '홈', wallet: '지갑', requests: '신청', scores: '점수', bot: 'SMEAG 봇', botShort: '봇', notices: '공지사항', settings: '설정',
      hello: '안녕하세요', txHistory: '결제내역 보기', balance: '이머니 잔액', available: '사용 가능', held: '신청 대기 금액', cardActive: '카드 사용중', cardFrozenMsg: '카드가 정지되어 매장에서 결제할 수 없습니다.',
      daysLeft: function (n) { return n >= 0 ? n + '일 남음' : '과정 종료'; }, courseEnds: '과정 종료일',
      quick: '바로 신청', latestNotices: '공지사항', seeAll: '전체 보기', myOpen: '오피스 처리 대기', none: '아직 없습니다.',
      last30: '최근 30일', topUps: '충전', spent: '사용', all: '전체', in: '충전', out: '사용', loadMore: '더 보기',
      qrMode: '개인 QR 코드로 로그인됨', qrHint: '잔액과 사용내역만 볼 수 있어요. 신청·점수·카드 정지는 학번과 PIN으로 로그인하세요.',
      qrSignin: 'PIN으로 로그인', qrClose: '닫기', qrLoading: '계정을 여는 중…', qrHelp: '사용법',
      freeze: '카드 정지', unfreeze: '정지 해제', freezeAsk: '카드를 정지할까요? 해제할 때까지 누구도 결제할 수 없습니다.', freezeYes: '네, 정지합니다',
      cancel: '취소', frozenToast: '카드를 정지했습니다', unfrozenToast: '정지를 해제했습니다', topUpWhere: '충전은 SMEAG 오피스에서 현금으로 합니다.',
      newRequest: '새 신청', myRequests: '내 신청 내역', send: '신청하기', sending: '보내는 중…', sent: '신청했습니다',
      fee: '금액', free: '무료', total: '승인 시 차감', notEnough: '이머니 잔액이 부족합니다.',
      chooseOption: '선택하세요', pickFile: '사진 또는 PDF 선택', uploading: '올리는 중…', fileTooBig: '파일이 너무 큽니다 (최대 3MB).', removeFile: '삭제', option: '선택 항목', noOptions: '지금 신청할 수 있는 항목이 없습니다. 오피스에 문의하세요.', cancelReq: '신청 취소', holdPill: 'HOLD', holdMsg: function (u, d, f) { return '퇴실 기한은 ' + u + '까지예요. 신청한 날짜(' + d + ')까지 머물려면 추가 금액 ' + f + '이 있어요.'; }, holdAccept: function (f) { return f + ' 내고 머물기'; }, holdOriginalBtn: '기한까지 퇴실하기', holdAcceptedMsg: function (f) { return '추가 금액에 동의했어요. 오피스가 승인하면 이머니에서 ' + f + '이 빠져요.'; }, holdOriginalMsg: function (u) { return '기한(' + u + ')까지 퇴실하기로 했어요. 추가 금액은 없어요.'; }, cancelled: '신청을 취소했습니다',
      hkGrid: '다음 주 예약 현황 (방 번호)', hkGridHint: '빈 칸을 누르면 그 날짜와 시간이 선택됩니다.', hkMine: '내 예약', reviewCta: '리뷰 쓰고 혜택 받기', reviewSend: '리뷰 링크 올리기', closedNow: '현재 신청불가', needsFirst: '먼저 승인 필요:', staffSays: '오피스 메모', paidTag: '결제됨', cashPay: '7번 오피스에 현금 납부', cashTag: '현금', chargedNote: '이머니에서 차감됨', feeWaived: '추가비용 면제',
      noScores: '아직 모의고사 점수가 없습니다. 학업 오피스가 올리면 여기에 표시됩니다.', overall: '종합',
      listening: '리스닝', reading: '리딩', writing: '라이팅', speaking: '스피킹',
      botHello: '안녕하세요! SMEAG 봇입니다. 이머니, 신청, 픽업, 점수, 학교 규정에 대해 물어보세요.',
      botPlaceholder: '질문을 입력하세요…', botSend: '보내기', botFaq: 'SMEAG FAQ 답변', botAi: 'SMEAG 봇(AI)의 답변입니다. 중요한 내용은 오피스에 확인하세요.',
      faqCats: { life: '생활', academic: '아카데믹', warning: '경고 제도', fees: '비용·비자', health: '병원', app: '앱·이머니' },
      faqBrowse: '유형별 질문', faqBack: '유형 목록',
      language: '언어', changePin: 'PIN 변경', oldPin: '현재 PIN', save: '저장', saved: '저장했습니다', signOut: '로그아웃',
      offline: '서버에 연결할 수 없습니다. 인터넷 연결을 확인하세요.', retry: '다시 시도', perDay: '/ 일', perWeek: '/ 주',
      starts: '일시', capacity: '정원', groups: { life: '생활', departure: '퇴실', academic: '학업' },
      departureHint: '순서대로 진행하세요: 졸업 확인 → 퇴실 시간 → 이머니 정산.',
      entranceHint: '출국 전에 공항 픽업을 신청하세요. 배정된 기사, 실시간 지도, 미팅 장소가 여기에 표시됩니다.', driverLbl: '기사', liveMap: '실시간 지도 · 미팅 장소', driverSoon: '오피스가 기사를 배정하면 여기에 표시됩니다.', meetLbl: '미팅 장소',
      signInAgain: '다시 로그인해 주세요.', lostCardHint: '카드를 잃어버렸다면 바로 정지하세요.', optional: ' (선택)',
      forgotId: '학번을 모르세요?', findIdTitle: '학번 찾기', fullName: '이름 (영문)',
      fullNameHint: '여권과 같은 영문 이름, 예: KIM MINJI', startDate: '과정 시작일', startDateHint: 'SMEAG에서 수업을 시작한 월요일 날짜',
      findBtn: '학번 찾기', foundId: '내 학번', useThisId: '이 학번으로 로그인', backToSignIn: '로그인으로 돌아가기',
      inAppNfc: '앱(메신저, 카카오톡 등) 안에서 열려 있어요. 카드 읽기는 크롬에서만 됩니다.', openChrome: '크롬에서 열기', nfcDenied: 'NFC 권한이 막혔습니다. 크롬에서 이 페이지를 열고 NFC를 허용하세요. 휴대폰 설정에서 NFC가 켜져 있는지도 확인하세요. 또는 오피스 코드를 사용하세요.', nfcOff: '휴대폰 설정에서 NFC를 켠 뒤 다시 시도하세요.'
    },
    ja: {
      appName: 'SMEAG キャンパス', signIn: 'ログイン', firstTime: '初めて使う', studentId: '学籍番号', pin: 'PIN',
      pinHint: '数字4〜6桁', newPin: '新しいPIN', confirmPin: 'PINをもう一度入力', signInBtn: 'ログイン', setPinBtn: 'PINを設定',
      proveIt: '本人確認', tapCard: '学生カードをスマホの背面にかざしてください', tapStart: 'カード読み取り開始',
      tapReading: 'カードをスマホの背面に当てたままにしてください…', tapDone: 'カード確認済み', noNfc: 'このスマホ(iPhone)はウェブでカードを読み取れません。オフィスのコードを使ってください。',
      officeCode: 'オフィスのコード', officeCodeHint: 'カードをかざせない場合は、000000 を入力してください。',
      useCard: 'カードで確認', useCode: 'オフィスのコードで確認', pinMismatch: '2つのPINが違います。',
      home: 'ホーム', wallet: 'ウォレット', requests: '申請', scores: 'スコア', bot: 'SMEAG Bot', botShort: 'Bot', notices: 'お知らせ', settings: '設定',
      hello: 'こんにちは', txHistory: '利用履歴を見る', balance: 'Eマネー残高', available: '利用可能', held: '申請で保留中', cardActive: 'カード利用中', cardFrozenMsg: 'カードは停止中です。店舗で支払いできません。',
      daysLeft: function (n) { return n >= 0 ? '残り' + n + '日' : 'コース終了'; }, courseEnds: 'コース終了日',
      quick: 'すぐに申請', latestNotices: 'お知らせ', seeAll: 'すべて見る', myOpen: 'オフィスの処理待ち', none: 'まだありません。',
      last30: '過去30日', topUps: 'チャージ', spent: '利用', all: 'すべて', in: 'チャージ', out: '利用', loadMore: 'もっと見る',
      freeze: 'カードを停止', unfreeze: '停止を解除', freezeAsk: 'カードを停止しますか?解除するまで誰も支払いできません。', freezeYes: 'はい、停止します',
      cancel: 'キャンセル', frozenToast: 'カードを停止しました', unfrozenToast: '停止を解除しました', topUpWhere: 'チャージはSMEAGオフィスで現金で行います。',
      newRequest: '新しい申請', myRequests: '自分の申請', send: '申請する', sending: '送信中…', sent: '申請しました',
      fee: '料金', free: '無料', total: '承認時に引き落とし', notEnough: 'この申請にはEマネーが足りません。',
      chooseOption: '選んでください', pickFile: '写真またはPDFを選択', uploading: 'アップロード中…', fileTooBig: 'ファイルが大きすぎます(最大3MB)。', removeFile: '削除', option: '選択項目', noOptions: '今申請できる項目はありません。オフィスに聞いてください。', cancelReq: '申請を取り消す', holdPill: 'HOLD', holdMsg: function (u, d, f) { return '退寮期限は ' + u + ' です。申請した日(' + d + ')まで滞在するには追加料金 ' + f + ' がかかります。'; }, holdAccept: function (f) { return f + ' を払って滞在'; }, holdOriginalBtn: '期限までに退寮する', holdAcceptedMsg: function (f) { return '追加料金に同意しました。オフィスが承認するとEマネーから ' + f + ' が引き落とされます。'; }, holdOriginalMsg: function (u) { return '期限(' + u + ')までに退寮します。追加料金はありません。'; }, cancelled: '申請を取り消しました',
      hkGrid: '来週の予約状況(部屋番号)', hkGridHint: '空いている時間を押すと、その日時が選ばれます。', hkMine: '自分', reviewCta: 'レビューを書いて特典をもらう', reviewSend: 'レビューのリンクを送る', closedNow: '現在受付停止中', needsFirst: '先に承認が必要:', staffSays: 'オフィスのメモ', paidTag: '支払い済み', cashPay: '7番オフィスで現金払い', cashTag: '現金', chargedNote: 'Eマネーから引き落とし', feeWaived: '料金免除',
      noScores: 'まだ模試のスコアはありません。学業オフィスがアップロードするとここに表示されます。', overall: '総合',
      listening: 'リスニング', reading: 'リーディング', writing: 'ライティング', speaking: 'スピーキング',
      botHello: 'こんにちは!SMEAG Botです。Eマネー、申請、送迎、スコア、学校のルールについて聞いてください。',
      botPlaceholder: '質問を入力…', botSend: '送信', botFaq: 'SMEAG FAQより', botAi: 'SMEAG Bot(AI)の回答です。大切なことはオフィスに確認してください。',
      faqCats: { life: '生活', academic: 'アカデミック', warning: '警告制度', fees: '費用・ビザ', health: '病院', app: 'アプリ・Eマネー' },
      faqBrowse: 'カテゴリー別の質問', faqBack: 'カテゴリー一覧',
      language: '言語', changePin: 'PINを変更', oldPin: '現在のPIN', save: '保存', saved: '保存しました', signOut: 'ログアウト',
      offline: 'サーバーに接続できません。インターネット接続を確認してください。', retry: '再試行', perDay: '/ 日', perWeek: '/ 週',
      starts: '日時', capacity: '定員', groups: { life: 'キャンパス生活', departure: '退寮', academic: '学業' },
      departureHint: '順番に進めてください:卒業確認 → 退寮時間 → Eマネー精算。',
      entranceHint: '出発前に空港お出迎えを申請してください。担当ドライバー、リアルタイム地図、待ち合わせ場所がここに表示されます。', driverLbl: 'ドライバー', liveMap: 'リアルタイム地図・待ち合わせ場所', driverSoon: 'オフィスがドライバーを決めるとここに表示されます。', meetLbl: '待ち合わせ場所',
      signInAgain: 'もう一度ログインしてください。', lostCardHint: 'カードをなくしたら、すぐに停止してください。', optional: '(任意)',
      forgotId: '学籍番号が分からない?', findIdTitle: '学籍番号を探す', fullName: '氏名(ローマ字)',
      fullNameHint: 'パスポートと同じ表記、例: TANAKA YUKI', startDate: 'コース開始日', startDateHint: 'SMEAGで授業が始まった月曜日の日付',
      findBtn: '学籍番号を探す', foundId: 'あなたの学籍番号', useThisId: 'この番号でログイン', backToSignIn: 'ログインに戻る',
      inAppNfc: 'アプリ(Messenger、KakaoTalkなど)の中で開いています。カードの読み取りはChromeでのみ使えます。', openChrome: 'Chromeで開く', nfcDenied: 'NFCの許可がブロックされました。Chromeでこのページを開いてNFCを許可し、スマホの設定でNFCがオンか確認してください。またはオフィスのコードを使ってください。', nfcOff: 'スマホの設定でNFCをオンにしてから、もう一度試してください。'
    },
    zh: {
      appName: 'SMEAG 校園', signIn: '登入', firstTime: '第一次使用', studentId: '學號', pin: 'PIN',
      pinHint: '4到6位數字', newPin: '新PIN', confirmPin: '再輸入一次PIN', signInBtn: '登入', setPinBtn: '設定PIN',
      proveIt: '身分確認', tapCard: '請把學生卡靠近手機背面', tapStart: '開始讀卡',
      tapReading: '請把卡片貼在手機背面…', tapDone: '已讀取卡片', noNfc: '這支手機(iPhone)無法在網頁上讀卡，請使用辦公室提供的代碼。',
      officeCode: '辦公室代碼', officeCodeHint: '無法刷卡時，請輸入 000000。',
      useCard: '用卡片確認', useCode: '用辦公室代碼確認', pinMismatch: '兩次輸入的PIN不一樣。',
      home: '首頁', wallet: '錢包', requests: '申請', scores: '成績', bot: 'SMEAG Bot', botShort: 'Bot', notices: '公告', settings: '設定',
      hello: '你好', txHistory: '查看交易紀錄', balance: '電子錢包餘額', available: '可用', held: '申請保留中', cardActive: '卡片使用中', cardFrozenMsg: '你的卡已停用，無法在商店付款。',
      daysLeft: function (n) { return n >= 0 ? '剩' + n + '天' : '課程已結束'; }, courseEnds: '課程結束日',
      quick: '快速申請', latestNotices: '公告', seeAll: '查看全部', myOpen: '等待辦公室處理', none: '目前沒有資料。',
      last30: '最近30天', topUps: '儲值', spent: '消費', all: '全部', in: '儲值', out: '消費', loadMore: '載入更多',
      freeze: '停用卡片', unfreeze: '解除停用', freezeAsk: '要停用卡片嗎?解除前任何人都無法用它付款。', freezeYes: '是，停用',
      cancel: '取消', frozenToast: '已停用卡片', unfrozenToast: '已解除停用', topUpWhere: '請到SMEAG辦公室用現金儲值。',
      newRequest: '新申請', myRequests: '我的申請', send: '送出申請', sending: '送出中…', sent: '已送出申請',
      fee: '費用', free: '免費', total: '核准時扣款', notEnough: '電子錢包餘額不足。',
      chooseOption: '請選擇', pickFile: '選擇照片或PDF', uploading: '上傳中…', fileTooBig: '檔案太大(最大3MB)。', removeFile: '刪除', option: '選項', noOptions: '目前沒有可申請的項目，請洽辦公室。', cancelReq: '取消申請', holdPill: 'HOLD', holdMsg: function (u, d, f) { return '退宿期限是 ' + u + '。若要住到申請的日期(' + d + '),需追加 ' + f + '。'; }, holdAccept: function (f) { return '支付 ' + f + ' 並續住'; }, holdOriginalBtn: '在期限前退宿', holdAcceptedMsg: function (f) { return '你已同意追加金額。辦公室核准後會從 E-money 扣除 ' + f + '。'; }, holdOriginalMsg: function (u) { return '你將在期限(' + u + ')前退宿,不需追加金額。'; }, cancelled: '已取消申請',
      hkGrid: '下週預約狀況(房號)', hkGridHint: '點空白時段即可選擇該日期與時間。', hkMine: '我的', reviewCta: '寫評論領優惠', reviewSend: '上傳評論連結', closedNow: '目前暫停申請', needsFirst: '需要先核准:', staffSays: '辦公室備註', paidTag: '已付款', cashPay: '到7號辦公室現金繳費', cashTag: '現金', chargedNote: '已從電子錢包扣款', feeWaived: '費用已免除',
      noScores: '目前還沒有模擬考成績，學術辦公室上傳後會顯示在這裡。', overall: '總分',
      listening: '聽力', reading: '閱讀', writing: '寫作', speaking: '口說',
      botHello: '你好!我是SMEAG Bot。可以問我電子錢包、申請、接送、成績或校規的問題。',
      botPlaceholder: '輸入問題…', botSend: '送出', botFaq: '來自SMEAG FAQ', botAi: 'SMEAG Bot(AI)的回答。重要事項請向辦公室確認。',
      faqCats: { life: '生活', academic: '學術', warning: '警告制度', fees: '費用・簽證', health: '醫院', app: 'App・電子錢包' },
      faqBrowse: '依類別看問題', faqBack: '類別列表',
      language: '語言', changePin: '變更PIN', oldPin: '目前的PIN', save: '儲存', saved: '已儲存', signOut: '登出',
      offline: '無法連線到伺服器，請檢查網路。', retry: '重試', perDay: '/ 天', perWeek: '/ 週',
      starts: '時間', capacity: '名額', groups: { life: '校園生活', departure: '退宿', academic: '學業' },
      departureHint: '請依序進行:畢業確認 → 退宿時間 → 電子錢包結算。',
      entranceHint: '出發前請先申請接機。指派的司機、即時地圖和會合地點會顯示在這裡。', driverLbl: '司機', liveMap: '即時地圖・會合地點', driverSoon: '辦公室指派司機後會顯示在這裡。', meetLbl: '會合地點',
      signInAgain: '請重新登入。', lostCardHint: '卡片遺失請立即停用。', optional: '(選填)',
      forgotId: '忘記學號?', findIdTitle: '查詢學號', fullName: '姓名(英文)',
      fullNameHint: '與護照相同，例如 CHEN YIHAN', startDate: '課程開始日', startDateHint: '在SMEAG開始上課的星期一',
      findBtn: '查詢學號', foundId: '你的學號', useThisId: '用這個學號登入', backToSignIn: '返回登入',
      inAppNfc: '目前是在App(Messenger、KakaoTalk等)裡開啟，讀卡只能在Chrome使用。', openChrome: '用Chrome開啟', nfcDenied: 'NFC權限被封鎖。請用Chrome開啟此頁並允許NFC，並確認手機設定已開啟NFC。或改用辦公室代碼。', nfcOff: '請在手機設定開啟NFC後再試一次。'
    },
    vi: {
      appName: 'SMEAG Campus', signIn: 'Đăng nhập', firstTime: 'Lần đầu sử dụng', studentId: 'Mã học viên', pin: 'PIN',
      pinHint: '4 đến 6 chữ số', newPin: 'PIN mới', confirmPin: 'Nhập lại PIN', signInBtn: 'Đăng nhập', setPinBtn: 'Đặt PIN',
      proveIt: 'Xác minh danh tính', tapCard: 'Chạm thẻ học viên vào mặt sau điện thoại', tapStart: 'Bắt đầu đọc thẻ',
      tapReading: 'Giữ thẻ ở mặt sau điện thoại…', tapDone: 'Đã đọc thẻ', noNfc: 'Điện thoại này (iPhone) không đọc được thẻ trên web. Hãy dùng mã từ văn phòng.',
      officeCode: 'Mã từ văn phòng', officeCodeHint: 'Nếu không chạm thẻ được, hãy nhập 000000.',
      useCard: 'Dùng thẻ của tôi', useCode: 'Dùng mã văn phòng', pinMismatch: 'Hai mã PIN không giống nhau.',
      home: 'Trang chủ', wallet: 'Ví', requests: 'Yêu cầu', scores: 'Điểm', bot: 'SMEAG Bot', botShort: 'Bot', notices: 'Thông báo', settings: 'Cài đặt',
      hello: 'Xin chào', txHistory: 'Xem lịch sử giao dịch', balance: 'Số dư ví điện tử', available: 'Khả dụng', held: 'Đang giữ cho yêu cầu', cardActive: 'Thẻ đang hoạt động', cardFrozenMsg: 'Thẻ của bạn đang bị khóa, không thể thanh toán ở cửa hàng.',
      daysLeft: function (n) { return n >= 0 ? 'Còn ' + n + ' ngày' : 'Khóa học đã kết thúc'; }, courseEnds: 'Ngày kết thúc khóa',
      quick: 'Yêu cầu nhanh', latestNotices: 'Thông báo', seeAll: 'Xem tất cả', myOpen: 'Đang chờ văn phòng', none: 'Chưa có gì.',
      last30: '30 ngày qua', topUps: 'Nạp tiền', spent: 'Chi tiêu', all: 'Tất cả', in: 'Nạp tiền', out: 'Chi tiêu', loadMore: 'Xem thêm',
      freeze: 'Khóa thẻ', unfreeze: 'Mở khóa thẻ', freezeAsk: 'Khóa thẻ? Không ai thanh toán được bằng thẻ cho đến khi bạn mở khóa.', freezeYes: 'Có, khóa thẻ',
      cancel: 'Hủy', frozenToast: 'Đã khóa thẻ', unfrozenToast: 'Đã mở khóa thẻ', topUpWhere: 'Nạp tiền mặt tại văn phòng SMEAG.',
      newRequest: 'Yêu cầu mới', myRequests: 'Yêu cầu của tôi', send: 'Gửi yêu cầu', sending: 'Đang gửi…', sent: 'Đã gửi yêu cầu',
      fee: 'Phí', free: 'Miễn phí', total: 'Trừ khi được duyệt', notEnough: 'Không đủ tiền trong ví cho yêu cầu này.',
      chooseOption: 'Chọn một mục', pickFile: 'Chọn ảnh hoặc PDF', uploading: 'Đang tải lên…', fileTooBig: 'Tệp quá lớn (tối đa 3MB).', removeFile: 'Xóa', option: 'Mục chọn', noOptions: 'Hiện chưa có mục nào. Hãy hỏi văn phòng.', cancelReq: 'Hủy yêu cầu', holdPill: 'HOLD', holdMsg: function (u, d, f) { return 'Hạn trả phòng của bạn là ' + u + '. Để ở đến ' + d + ', cần trả thêm ' + f + '.'; }, holdAccept: function (f) { return 'Trả ' + f + ' và ở lại'; }, holdOriginalBtn: 'Trả phòng đúng hạn', holdAcceptedMsg: function (f) { return 'Bạn đã đồng ý trả thêm. ' + f + ' sẽ bị trừ từ e-money khi văn phòng duyệt.'; }, holdOriginalMsg: function (u) { return 'Bạn sẽ trả phòng đúng hạn (' + u + '). Không mất thêm tiền.'; }, cancelled: 'Đã hủy yêu cầu',
      hkGrid: 'Lịch đặt tuần sau (số phòng)', hkGridHint: 'Nhấn vào ô trống để chọn ngày giờ đó.', hkMine: 'Của tôi', reviewCta: 'Viết đánh giá, nhận ưu đãi', reviewSend: 'Gửi link đánh giá', closedNow: 'Tạm ngưng đăng ký', needsFirst: 'Cần được duyệt trước:', staffSays: 'Ghi chú của văn phòng', paidTag: 'Đã thanh toán', cashPay: 'Nộp tiền mặt tại Văn phòng số 7', cashTag: 'Tiền mặt', chargedNote: 'Đã trừ từ ví điện tử', feeWaived: 'Đã miễn phí',
      noScores: 'Chưa có điểm thi thử. Điểm sẽ hiện ở đây sau khi phòng học vụ tải lên.', overall: 'Tổng',
      listening: 'Nghe', reading: 'Đọc', writing: 'Viết', speaking: 'Nói',
      botHello: 'Xin chào! Mình là SMEAG Bot. Hãy hỏi mình về ví điện tử, yêu cầu, đưa đón, điểm số hoặc nội quy.',
      botPlaceholder: 'Nhập câu hỏi…', botSend: 'Gửi', botFaq: 'Từ FAQ của SMEAG', botAi: 'Câu trả lời của SMEAG Bot (AI). Hãy xác nhận điều quan trọng với văn phòng.',
      faqCats: { life: 'Sinh hoạt', academic: 'Học tập', warning: 'Cảnh cáo', fees: 'Phí & visa', health: 'Bệnh viện', app: 'App & e-money' },
      faqBrowse: 'Câu hỏi theo chủ đề', faqBack: 'Tất cả chủ đề',
      language: 'Ngôn ngữ', changePin: 'Đổi PIN', oldPin: 'PIN hiện tại', save: 'Lưu', saved: 'Đã lưu', signOut: 'Đăng xuất',
      offline: 'Không kết nối được máy chủ. Hãy kiểm tra Internet.', retry: 'Thử lại', perDay: '/ ngày', perWeek: '/ tuần',
      starts: 'Thời gian', capacity: 'Số chỗ', groups: { life: 'Đời sống', departure: 'Rời trường', academic: 'Học tập' },
      departureHint: 'Làm theo thứ tự: xác nhận tốt nghiệp → giờ trả phòng → quyết toán ví điện tử.',
      entranceHint: 'Hãy đặt đón sân bay trước khi bay. Tài xế, bản đồ trực tiếp và điểm hẹn sẽ hiện ở đây.', driverLbl: 'Tài xế', liveMap: 'Bản đồ trực tiếp & điểm hẹn', driverSoon: 'Văn phòng sẽ thêm tài xế của bạn ở đây.', meetLbl: 'Điểm hẹn',
      signInAgain: 'Vui lòng đăng nhập lại.', lostCardHint: 'Mất thẻ? Hãy khóa ngay.', optional: ' (không bắt buộc)',
      forgotId: 'Quên mã học viên?', findIdTitle: 'Tìm mã học viên', fullName: 'Họ tên (không dấu)',
      fullNameHint: 'Giống hộ chiếu, ví dụ: NGUYEN VAN AN', startDate: 'Ngày bắt đầu khóa học', startDateHint: 'Ngày thứ Hai bạn bắt đầu học ở SMEAG',
      findBtn: 'Tìm mã học viên', foundId: 'Mã học viên của bạn', useThisId: 'Đăng nhập bằng mã này', backToSignIn: 'Quay lại đăng nhập',
      inAppNfc: 'Trang đang mở trong một ứng dụng (Messenger, KakaoTalk…). Chỉ đọc thẻ được trên Chrome.', openChrome: 'Mở bằng Chrome', nfcDenied: 'Quyền NFC bị chặn. Hãy mở trang này bằng Chrome, cho phép NFC và bật NFC trong cài đặt điện thoại. Hoặc dùng mã văn phòng.', nfcOff: 'Hãy bật NFC trong cài đặt điện thoại rồi thử lại.'
    },
    ru: {
      appName: 'SMEAG Campus', signIn: 'Вход', firstTime: 'Впервые здесь', studentId: 'Студенческий номер', pin: 'PIN',
      pinHint: 'от 4 до 6 цифр', newPin: 'Новый PIN', confirmPin: 'Повторите PIN', signInBtn: 'Войти', setPinBtn: 'Задать PIN',
      proveIt: 'Подтверждение личности', tapCard: 'Приложите студенческую карту к задней стороне телефона', tapStart: 'Начать чтение карты',
      tapReading: 'Держите карту у задней стороны телефона…', tapDone: 'Карта прочитана', noNfc: 'Этот телефон (iPhone) не читает карты из браузера. Используйте код из офиса.',
      officeCode: 'Код из офиса', officeCodeHint: 'Если не получается приложить карту, введите 000000.',
      useCard: 'Использовать карту', useCode: 'Использовать код из офиса', pinMismatch: 'PIN-коды не совпадают.',
      home: 'Главная', wallet: 'Кошелёк', requests: 'Заявки', scores: 'Баллы', bot: 'SMEAG Bot', botShort: 'Бот', notices: 'Объявления', settings: 'Настройки',
      hello: 'Привет', txHistory: 'История платежей', balance: 'Баланс e-money', available: 'Доступно', held: 'Зарезервировано под заявки', cardActive: 'Карта активна', cardFrozenMsg: 'Карта заблокирована и не может платить в магазинах.',
      daysLeft: function (n) { return n >= 0 ? 'осталось дней: ' + n : 'Курс окончен'; }, courseEnds: 'Конец курса',
      quick: 'Быстрые заявки', latestNotices: 'Объявления', seeAll: 'Все', myOpen: 'Ждут офиса', none: 'Пока ничего нет.',
      last30: 'За 30 дней', topUps: 'Пополнения', spent: 'Расходы', all: 'Все', in: 'Пополнения', out: 'Расходы', loadMore: 'Показать ещё',
      freeze: 'Заблокировать карту', unfreeze: 'Разблокировать карту', freezeAsk: 'Заблокировать карту? Никто не сможет ею платить, пока вы её не разблокируете.', freezeYes: 'Да, заблокировать',
      cancel: 'Отмена', frozenToast: 'Карта заблокирована', unfrozenToast: 'Карта разблокирована', topUpWhere: 'Пополнение — наличными в офисе SMEAG.',
      newRequest: 'Новая заявка', myRequests: 'Мои заявки', send: 'Отправить заявку', sending: 'Отправка…', sent: 'Заявка отправлена',
      fee: 'Стоимость', free: 'Бесплатно', total: 'Списывается при одобрении', notEnough: 'Недостаточно e-money для этой заявки.',
      chooseOption: 'Выберите', pickFile: 'Выберите фото или PDF', uploading: 'Загрузка…', fileTooBig: 'Файл слишком большой (макс. 3 МБ).', removeFile: 'Удалить', option: 'Вариант', noOptions: 'Сейчас нет доступных вариантов. Спросите в офисе.', cancelReq: 'Отменить заявку', holdPill: 'HOLD', holdMsg: function (u, d, f) { return 'Ваш срок выезда — ' + u + '. Чтобы остаться до ' + d + ', нужна доплата ' + f + '.'; }, holdAccept: function (f) { return 'Доплатить ' + f + ' и остаться'; }, holdOriginalBtn: 'Выехать в срок', holdAcceptedMsg: function (f) { return 'Вы согласились на доплату. ' + f + ' спишут с e-money, когда офис одобрит.'; }, holdOriginalMsg: function (u) { return 'Вы выедете в срок (' + u + '). Доплаты нет.'; }, cancelled: 'Заявка отменена',
      hkGrid: 'Брони на следующую неделю (номера комнат)', hkGridHint: 'Нажмите на свободное время, чтобы выбрать его.', hkMine: 'Моя', reviewCta: 'Напишите отзыв и получите бонус', reviewSend: 'Отправить ссылку на отзыв', closedNow: 'Сейчас недоступно', needsFirst: 'Сначала нужно одобрение:', staffSays: 'Заметка офиса', paidTag: 'Оплачено', cashPay: 'Оплата наличными в офисе № 7', cashTag: 'Наличные', chargedNote: 'Списано с e-money', feeWaived: 'Плата отменена',
      noScores: 'Баллов пробных тестов пока нет. Они появятся здесь после загрузки учебным офисом.', overall: 'Итог',
      listening: 'Аудирование', reading: 'Чтение', writing: 'Письмо', speaking: 'Говорение',
      botHello: 'Привет! Я SMEAG Bot. Спрашивайте о e-money, заявках, трансферах, баллах и правилах школы.',
      botPlaceholder: 'Задайте вопрос…', botSend: 'Отправить', botFaq: 'Из FAQ SMEAG', botAi: 'Ответ SMEAG Bot (ИИ). Важное уточняйте в офисе.',
      faqCats: { life: 'Быт', academic: 'Учёба', warning: 'Предупреждения', fees: 'Сборы и виза', health: 'Больницы', app: 'Приложение и e-money' },
      faqBrowse: 'Вопросы по темам', faqBack: 'Все темы',
      language: 'Язык', changePin: 'Сменить PIN', oldPin: 'Текущий PIN', save: 'Сохранить', saved: 'Сохранено', signOut: 'Выйти',
      offline: 'Нет связи с сервером. Проверьте интернет.', retry: 'Повторить', perDay: '/ день', perWeek: '/ неделя',
      starts: 'Начало', capacity: 'Мест', groups: { life: 'Жизнь в кампусе', departure: 'Отъезд', academic: 'Учёба' },
      departureHint: 'По порядку: подтверждение выпуска → время выезда → расчёт по e-money.',
      entranceHint: 'Закажите встречу в аэропорту до вылета. Водитель, карта в реальном времени и место встречи появятся здесь.', driverLbl: 'Водитель', liveMap: 'Карта и место встречи', driverSoon: 'Офис добавит сюда вашего водителя.', meetLbl: 'Место встречи',
      signInAgain: 'Пожалуйста, войдите снова.', lostCardHint: 'Потеряли карту? Сразу заблокируйте её.', optional: ' (необязательно)',
      forgotId: 'Забыли студенческий номер?', findIdTitle: 'Найти мой номер', fullName: 'Имя и фамилия (латиницей)',
      fullNameHint: 'Как в паспорте, например IVANOV IVAN', startDate: 'Первый день курса', startDateHint: 'Понедельник, когда начались занятия в SMEAG',
      findBtn: 'Найти номер', foundId: 'Ваш студенческий номер', useThisId: 'Войти с этим номером', backToSignIn: 'Назад ко входу',
      inAppNfc: 'Страница открыта внутри приложения (Messenger, KakaoTalk…). Чтение карты работает только в Chrome.', openChrome: 'Открыть в Chrome', nfcDenied: 'Доступ к NFC заблокирован. Откройте страницу в Chrome, разрешите NFC и включите NFC в настройках телефона. Или используйте код из офиса.', nfcOff: 'Включите NFC в настройках телефона и попробуйте снова.'
    },
    cn: {
      appName: 'SMEAG 校园', signIn: '登录', firstTime: '首次使用', studentId: '学号', pin: 'PIN',
      pinHint: '4到6位数字', newPin: '新PIN', confirmPin: '再输入一次PIN', signInBtn: '登录', setPinBtn: '设置PIN',
      proveIt: '身份确认', tapCard: '请把学生卡贴近手机背面', tapStart: '开始读卡',
      tapReading: '请把卡片贴在手机背面…', tapDone: '已读取卡片', noNfc: '这部手机(iPhone)无法在网页上读卡，请使用办公室提供的代码。',
      officeCode: '办公室代码', officeCodeHint: '无法刷卡时，请输入 000000。',
      useCard: '用卡片确认', useCode: '用办公室代码确认', pinMismatch: '两次输入的PIN不一致。',
      home: '首页', wallet: '钱包', requests: '申请', scores: '成绩', bot: 'SMEAG Bot', botShort: 'Bot', notices: '公告', settings: '设置',
      hello: '你好', txHistory: '查看交易记录', balance: '电子钱包余额', available: '可用', held: '申请冻结中', cardActive: '卡片使用中', cardFrozenMsg: '你的卡已停用，无法在商店付款。',
      daysLeft: function (n) { return n >= 0 ? '剩' + n + '天' : '课程已结束'; }, courseEnds: '课程结束日',
      quick: '快速申请', latestNotices: '公告', seeAll: '查看全部', myOpen: '等待办公室处理', none: '暂无内容。',
      last30: '最近30天', topUps: '充值', spent: '消费', all: '全部', in: '充值', out: '消费', loadMore: '加载更多',
      freeze: '停用卡片', unfreeze: '解除停用', freezeAsk: '要停用卡片吗?解除前任何人都无法用它付款。', freezeYes: '是，停用',
      cancel: '取消', frozenToast: '已停用卡片', unfrozenToast: '已解除停用', topUpWhere: '请到SMEAG办公室用现金充值。',
      newRequest: '新申请', myRequests: '我的申请', send: '提交申请', sending: '提交中…', sent: '已提交申请',
      fee: '费用', free: '免费', total: '批准时扣款', notEnough: '电子钱包余额不足。',
      chooseOption: '请选择', pickFile: '选择照片或PDF', uploading: '上传中…', fileTooBig: '文件太大(最大3MB)。', removeFile: '删除', option: '选项', noOptions: '目前没有可申请的项目，请咨询办公室。', cancelReq: '取消申请', holdPill: 'HOLD', holdMsg: function (u, d, f) { return '退宿期限是 ' + u + '。若要住到申请的日期(' + d + '),需追加 ' + f + '。'; }, holdAccept: function (f) { return '支付 ' + f + ' 并续住'; }, holdOriginalBtn: '在期限前退宿', holdAcceptedMsg: function (f) { return '你已同意追加金额。办公室批准后会从 E-money 扣除 ' + f + '。'; }, holdOriginalMsg: function (u) { return '你将在期限(' + u + ')前退宿,不需追加金额。'; }, cancelled: '已取消申请',
      hkGrid: '下周预约情况(房号)', hkGridHint: '点空白时段即可选择该日期和时间。', hkMine: '我的', reviewCta: '写评论领优惠', reviewSend: '上传评论链接', closedNow: '目前暂停申请', needsFirst: '需要先批准:', staffSays: '办公室备注', paidTag: '已付款', cashPay: '到7号办公室现金缴费', cashTag: '现金', chargedNote: '已从电子钱包扣款', feeWaived: '费用已免除',
      noScores: '还没有模拟考成绩，学术办公室上传后会显示在这里。', overall: '总分',
      listening: '听力', reading: '阅读', writing: '写作', speaking: '口语',
      botHello: '你好!我是SMEAG Bot。可以问我电子钱包、申请、接送、成绩或校规的问题。',
      botPlaceholder: '输入问题…', botSend: '发送', botFaq: '来自SMEAG FAQ', botAi: 'SMEAG Bot(AI)的回答。重要事项请向办公室确认。',
      faqCats: { life: '生活', academic: '学术', warning: '警告制度', fees: '费用・签证', health: '医院', app: 'App・电子钱包' },
      faqBrowse: '按类别看问题', faqBack: '类别列表',
      language: '语言', changePin: '修改PIN', oldPin: '当前PIN', save: '保存', saved: '已保存', signOut: '退出登录',
      offline: '无法连接服务器，请检查网络。', retry: '重试', perDay: '/ 天', perWeek: '/ 周',
      starts: '时间', capacity: '名额', groups: { life: '校园生活', departure: '退宿', academic: '学业' },
      departureHint: '请按顺序进行:毕业确认 → 退宿时间 → 电子钱包结算。',
      entranceHint: '出发前请先申请接机。指派的司机、实时地图和会合地点会显示在这里。', driverLbl: '司机', liveMap: '实时地图・会合地点', driverSoon: '办公室指派司机后会显示在这里。', meetLbl: '会合地点',
      signInAgain: '请重新登录。', lostCardHint: '卡片丢失请立即停用。', optional: '(选填)',
      forgotId: '忘记学号?', findIdTitle: '查询学号', fullName: '姓名(拼音/英文)',
      fullNameHint: '与护照相同，例如 WANG XIAOMING', startDate: '课程开始日', startDateHint: '在SMEAG开始上课的星期一',
      findBtn: '查询学号', foundId: '你的学号', useThisId: '用这个学号登录', backToSignIn: '返回登录',
      inAppNfc: '当前是在App(Messenger、KakaoTalk等)里打开，读卡只能在Chrome中使用。', openChrome: '用Chrome打开', nfcDenied: 'NFC权限被阻止。请用Chrome打开此页并允许NFC，并确认手机设置中已开启NFC。或改用办公室代码。', nfcOff: '请在手机设置中开启NFC后再试一次。'
    },
    es: {
      appName: 'SMEAG Campus', signIn: 'Iniciar sesión', firstTime: 'Primera vez', studentId: 'Número de estudiante', pin: 'PIN',
      pinHint: 'De 4 a 6 dígitos', newPin: 'PIN nuevo', confirmPin: 'Repite el PIN', signInBtn: 'Entrar', setPinBtn: 'Crear mi PIN',
      proveIt: 'Confirma que eres tú', tapCard: 'Acerca tu tarjeta de estudiante a la parte trasera del teléfono', tapStart: 'Leer tarjeta',
      tapReading: 'Mantén la tarjeta en la parte trasera del teléfono…', tapDone: 'Tarjeta leída', noNfc: 'Este teléfono (iPhone) no puede leer tarjetas desde la web. Usa el código de la oficina.',
      officeCode: 'Código de la oficina', officeCodeHint: 'Si no puedes usar tu tarjeta, escribe 000000.',
      useCard: 'Usar mi tarjeta', useCode: 'Usar un código de la oficina', pinMismatch: 'Los dos PIN no coinciden.',
      home: 'Inicio', wallet: 'Monedero', requests: 'Solicitudes', scores: 'Notas', bot: 'SMEAG Bot', botShort: 'Bot', notices: 'Avisos', settings: 'Ajustes',
      hello: 'Hola', txHistory: 'Ver historial de pagos', balance: 'Saldo de e-money', available: 'Disponible', held: 'Reservado para solicitudes', cardActive: 'Tarjeta activa', cardFrozenMsg: 'Tu tarjeta está bloqueada. No puede pagar en las tiendas.',
      daysLeft: function (n) { return n >= 0 ? 'Quedan ' + n + ' días' : 'Curso terminado'; }, courseEnds: 'Fin del curso',
      quick: 'Solicitudes rápidas', latestNotices: 'Avisos', seeAll: 'Ver todo', myOpen: 'Esperando a la oficina', none: 'Todavía no hay nada.',
      last30: 'Últimos 30 días', topUps: 'Recargas', spent: 'Gastos', all: 'Todo', in: 'Recargas', out: 'Gastos', loadMore: 'Ver más',
      freeze: 'Bloquear tarjeta', unfreeze: 'Desbloquear tarjeta', freezeAsk: '¿Bloquear tu tarjeta? Nadie podrá pagar con ella hasta que la desbloquees.', freezeYes: 'Sí, bloquearla',
      cancel: 'Cancelar', frozenToast: 'Tarjeta bloqueada', unfrozenToast: 'Tarjeta desbloqueada', topUpWhere: 'Recarga con efectivo en la oficina de SMEAG.',
      newRequest: 'Nueva solicitud', myRequests: 'Mis solicitudes', send: 'Enviar solicitud', sending: 'Enviando…', sent: 'Solicitud enviada',
      fee: 'Precio', free: 'Gratis', total: 'Se cobra al aprobarse', notEnough: 'No tienes suficiente e-money para esta solicitud.',
      chooseOption: 'Elige una', pickFile: 'Elige una foto o un PDF', uploading: 'Subiendo…', fileTooBig: 'El archivo es demasiado grande (máx. 3 MB).', removeFile: 'Quitar', option: 'Opción', noOptions: 'Ahora no hay opciones disponibles. Pregunta en la oficina.', cancelReq: 'Cancelar solicitud', holdPill: 'HOLD', holdMsg: function (u, d, f) { return 'Tu fecha límite de salida es ' + u + '. Para quedarte hasta ' + d + ' hay un cargo extra de ' + f + '.'; }, holdAccept: function (f) { return 'Pagar ' + f + ' y quedarme'; }, holdOriginalBtn: 'Salir en la fecha límite', holdAcceptedMsg: function (f) { return 'Aceptaste el cargo extra. Se descontarán ' + f + ' de tu e-money cuando la oficina lo apruebe.'; }, holdOriginalMsg: function (u) { return 'Saldrás en la fecha límite (' + u + '). Sin cargo extra.'; }, cancelled: 'Solicitud cancelada',
      hkGrid: 'Reservas de la próxima semana (n.º de habitación)', hkGridHint: 'Toca un horario libre para elegirlo.', hkMine: 'Mía', reviewCta: 'Escribe una reseña y recibe un beneficio', reviewSend: 'Enviar enlace de la reseña', closedNow: 'No disponible ahora', needsFirst: 'Primero necesitas aprobación de:', staffSays: 'Nota de la oficina', paidTag: 'Pagado', cashPay: 'Paga en efectivo en la Oficina 7', cashTag: 'Efectivo', chargedNote: 'Cobrado del e-money', feeWaived: 'Sin cargo (exento)',
      noScores: 'Todavía no hay notas de exámenes de práctica. Aparecerán aquí cuando la oficina académica las suba.', overall: 'Total',
      listening: 'Comprensión auditiva', reading: 'Lectura', writing: 'Escritura', speaking: 'Expresión oral',
      botHello: '¡Hola! Soy SMEAG Bot. Pregúntame sobre e-money, solicitudes, traslados, notas o normas de la escuela.',
      botPlaceholder: 'Escribe una pregunta…', botSend: 'Enviar', botFaq: 'De las FAQ de SMEAG', botAi: 'Respuesta de SMEAG Bot (IA). Confirma lo importante con la oficina.',
      faqCats: { life: 'Vida en el campus', academic: 'Académico', warning: 'Advertencias', fees: 'Tasas y visado', health: 'Hospitales', app: 'App y e-money' },
      faqBrowse: 'Preguntas por tema', faqBack: 'Todos los temas',
      language: 'Idioma', changePin: 'Cambiar PIN', oldPin: 'PIN actual', save: 'Guardar', saved: 'Guardado', signOut: 'Cerrar sesión',
      offline: 'No se puede conectar con el servidor. Revisa tu conexión a internet.', retry: 'Reintentar', perDay: '/ día', perWeek: '/ semana',
      starts: 'Inicio', capacity: 'Plazas', groups: { life: 'Vida en el campus', departure: 'Salida', academic: 'Estudios' },
      departureHint: 'Sigue este orden: confirmación de graduación → hora de salida → liquidación de e-money.',
      entranceHint: 'Reserva tu recogida en el aeropuerto antes de volar. Tu conductor, el mapa en vivo y el punto de encuentro aparecerán aquí.', driverLbl: 'Conductor', liveMap: 'Mapa en vivo y punto de encuentro', driverSoon: 'La oficina añadirá aquí a tu conductor.', meetLbl: 'Punto de encuentro',
      signInAgain: 'Vuelve a iniciar sesión.', lostCardHint: '¿Perdiste tu tarjeta? Bloquéala ahora mismo.', optional: ' (opcional)',
      forgotId: '¿Olvidaste tu número de estudiante?', findIdTitle: 'Buscar mi número', fullName: 'Nombre completo',
      fullNameHint: 'Como en tu pasaporte, p. ej. GARCIA LOPEZ ANA', startDate: 'Primer día de tu curso', startDateHint: 'El lunes en que empezaron tus clases en SMEAG.',
      findBtn: 'Buscar mi número', foundId: 'Tu número de estudiante', useThisId: 'Entrar con este número', backToSignIn: 'Volver a iniciar sesión',
      inAppNfc: 'Esta página está abierta dentro de una app (Messenger, KakaoTalk…). La lectura de tarjetas solo funciona en Chrome.', openChrome: 'Abrir en Chrome', nfcDenied: 'El permiso de NFC está bloqueado. Abre esta página en Chrome, permite NFC y activa NFC en los ajustes del teléfono. O usa el código de la oficina.', nfcOff: 'Activa NFC en los ajustes del teléfono y vuelve a intentarlo.'
    }

  };
  function t(k) { var v = (T[S.lang] || T.en)[k]; return v === undefined ? T.en[k] : v; }
  function L(obj, base) { // pick en/ko text from {en,ko} or {title_en,title_ko}
    if (!obj) return '';
    if (base) return obj[base + '_' + S.lang] || obj[base + '_en'] || '';
    return obj[S.lang] || obj.en || '';
  }

  // ---------- helpers ----------
  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
  function money(n) { return Number(n || 0).toLocaleString('en-PH', { minimumFractionDigits: 2, maximumFractionDigits: 2 }); }
  function peso(n) { return '₱' + money(n); }
  function newKey() { var a = new Uint8Array(12); (window.crypto || {}).getRandomValues ? crypto.getRandomValues(a) : a.forEach(function (_, i) { a[i] = Math.random() * 256; }); return 'k' + Array.prototype.map.call(a, function (b) { return ('0' + b.toString(16)).slice(-2); }).join(''); }
  function todayPH() { return new Date(Date.now() + 8 * 3600e3).toISOString().slice(0, 10); }
  function typeDef(key) { return S.config && S.config.types.filter(function (x) { return x.key === key; })[0]; }
  function statusLabel(s) { return S.config ? L(S.config.statuses[s]) : s; }
  var toastTimer;
  function toast(msg) {
    var el = document.querySelector('.toast');
    if (!el) { el = document.createElement('div'); el.className = 'toast'; el.setAttribute('role', 'status'); document.body.appendChild(el); }
    el.textContent = msg; el.hidden = false;
    clearTimeout(toastTimer); toastTimer = setTimeout(function () { el.hidden = true; }, 2600);
  }

  function api(method, path, body) {
    var headers = { Accept: 'application/json' };
    if (body !== undefined) headers['Content-Type'] = 'application/json';
    if (S.token) headers.Authorization = 'Bearer ' + S.token;
    return fetch(API + path, { method: method, headers: headers, body: body === undefined ? undefined : JSON.stringify(body) })
      .then(function (res) {
        return res.json().catch(function () { return {}; }).then(function (d) {
          if (res.status === 401 && path !== '/api/campus/login' && path !== '/api/campus/activate' && path !== '/api/campus/qr-login') { signOut(true); }
          if (!res.ok) { var e = new Error(d.error || ('Error ' + res.status)); e.status = res.status; throw e; }
          return d;
        });
      }, function () { throw new Error(t('offline')); });
  }

  // ---------- icons ----------
  var IC = {
    home: '<path d="M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
    wallet: '<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M3 10h18M16 14h2"/>',
    requests: '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 8h6M9 12h6M9 16h3"/>',
    scores: '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>',
    star: '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/>',
    bot: '<rect x="4" y="7" width="16" height="12" rx="3"/><path d="M12 3v4M9 12h.01M15 12h.01M9 16h6"/>',
    bell: '<path d="M6 16V11a6 6 0 1 1 12 0v5l2 2H4z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
    gear: '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/>',
    back: '<path d="M15 18l-6-6 6-6"/>',
    cleaning: '<path d="M14 3l-4 9M7 12h10l2 9H5z"/>', pickup: '<path d="M3 13l2-6h14l2 6v5h-3v-2H6v2H3z"/><circle cx="7" cy="14" r="1"/><circle cx="17" cy="14" r="1"/>',
    clinic: '<path d="M4 19V6a2 2 0 0 1 2-2h12v15H6a2 2 0 0 0-2 2z"/><path d="M12 8v6M9 11h6"/>', overnight: '<path d="M20 15A8 8 0 1 1 9 4a6 6 0 0 0 11 11z"/>',
    activity: '<path d="M3 20l6-12 4 7 3-4 5 9z"/>', room: '<path d="M4 21V4h16v17M4 21h16M14 12h.01"/>'
  };
  function icon(name) { return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (IC[name] || '') + '</svg>'; }

  // ---------- routing ----------
  var VIEWS = ['home', 'wallet', 'requests', 'scores', 'bot', 'notices', 'settings'];
  function view() { var h = location.hash.replace('#', '').split('/')[0]; return VIEWS.indexOf(h) >= 0 ? h : 'home'; }
  window.addEventListener('hashchange', function () {
    if (qrToken()) return boot(); // another personal QR link opened in this tab
    if (S.token) { render(); refreshNotices(); }
  });
  // Personal QR session (Office › ID CARD › QR PDF -> /campus/#q=<id>.<sig>): balance + history only.
  function viewOnly() { return !!(S.me && S.me.viewOnly); }
  function qrToken() { return (/[#&]q=([0-9]+\.[A-Za-z0-9_-]{22})/.exec(location.hash) || [])[1] || ''; }

  // ---------- sign in ----------
  var nfcReader = null, nfcUid = '';
  // Messenger, Facebook, Instagram, KakaoTalk, LINE, NAVER and other in-app browsers (Android WebView "; wv)") block Web NFC.
  var UA = navigator.userAgent || '';
  var IN_APP = /FBAN|FBAV|FB_IAB|Messenger|Instagram|KAKAOTALK|Line\/|NAVER|; wv\)/i.test(UA);
  var ANDROID = /Android/i.test(UA);
  function chromeIntent() { // opens the same page in Chrome on Android
    return 'intent://' + location.host + location.pathname + location.search + location.hash + '#Intent;scheme=https;package=com.android.chrome;end';
  }
  function nfcError(e) {
    var name = (e && e.name) || '';
    if (name === 'NotAllowedError' || /permission/i.test(String(e && e.message))) return IN_APP ? t('inAppNfc') : t('nfcDenied');
    if (name === 'NotReadableError' || name === 'NotSupportedError') return t('nfcOff');
    return (e && e.message) || String(e);
  }
  function renderSignin(errMsg) {
    var m = S.signinMode;
    if (m === 'findid') return renderFindId(errMsg);
    var nfcOk = 'NDEFReader' in window && window.isSecureContext;
    app.innerHTML =
      '<div class="signin">' +
        '<div class="row" style="justify-content:flex-end;margin-bottom:8px">' + langToggle() + '</div>' +
        '<div class="brand"><div class="logo">S</div><div><b>' + esc(t('appName')) + '</b><span class="muted small">E-money · Requests · Scores · SMEAG Bot</span></div></div>' +
        '<div class="tabs2" role="group"><button type="button" data-mode="login" aria-pressed="' + (m === 'login') + '">' + esc(t('signIn')) + '</button>' +
        '<button type="button" data-mode="activate" aria-pressed="' + (m !== 'login') + '">' + esc(t('firstTime')) + '</button></div>' +
        '<form id="signinForm" class="stack" autocomplete="on" novalidate>' +
          field('sid', t('studentId'), '<input class="input" id="sid" name="username" autocomplete="username" autocapitalize="characters" spellcheck="false" required value="' + esc(lsGet('smeagCampusSid') || '') + '">') +
          (m === 'login'
            ? field('pin', t('pin'), '<input class="input code" id="pin" type="password" inputmode="numeric" pattern="[0-9]*" maxlength="6" autocomplete="current-password" required>')
            : '<div class="field"><label>' + esc(t('proveIt')) + '</label>' +
                (m === 'activate'
                  ? (IN_APP && ANDROID
                      ? '<div class="tapzone"><span class="small">' + esc(t('inAppNfc')) + '</span><a class="btn small" href="' + esc(chromeIntent()) + '">' + esc(t('openChrome')) + '</a></div>'
                      : '<div class="tapzone' + (nfcUid ? ' done' : '') + '" id="tapzone">' +
                      (nfcOk
                        ? '<span>' + esc(nfcUid ? t('tapDone') + ' ✓' : t('tapCard')) + '</span>' + (nfcUid ? '' : '<button type="button" class="btn small" id="tapStart">' + esc(t('tapStart')) + '</button>')
                        : '<span class="small muted">' + esc(t('noNfc')) + '</span>') +
                    '</div>') + '<button type="button" class="linkbtn" data-mode="code">' + esc(t('useCode')) + '</button>'
                  : '<input class="input code" id="code" inputmode="numeric" pattern="[0-9]*" maxlength="6" autocomplete="one-time-code" placeholder="000000">' +
                    '<span class="hint">' + esc(t('officeCodeHint')) + '</span>' +
                    (nfcOk ? '<button type="button" class="linkbtn" data-mode="activate" style="justify-self:start">' + esc(t('useCard')) + '</button>' : '')) +
              '</div>' +
              field('pin', t('newPin'), '<input class="input code" id="pin" type="password" inputmode="numeric" pattern="[0-9]*" maxlength="6" autocomplete="new-password" required>', t('pinHint')) +
              field('pin2', t('confirmPin'), '<input class="input code" id="pin2" type="password" inputmode="numeric" pattern="[0-9]*" maxlength="6" autocomplete="new-password" required>')) +
          '<div class="err" id="err" role="alert">' + esc(errMsg || '') + '</div>' +
          '<button class="btn block" type="submit" id="signinBtn">' + esc(m === 'login' ? t('signInBtn') : t('setPinBtn')) + '</button>' +
          '<button type="button" class="linkbtn" data-mode="findid" style="justify-self:center">' + esc(t('forgotId')) + '</button>' +
        '</form>' +
      '</div>';
    if (m === 'activate' && !nfcOk && !(IN_APP && ANDROID)) { S.signinMode = 'code'; return renderSignin(errMsg); }
  }
  // "Forgot your student ID?": full name + course start date -> student ID (POST /api/campus/find-id).
  var found = null;
  function renderFindId(errMsg) {
    app.innerHTML =
      '<div class="signin">' +
        '<div class="row" style="justify-content:flex-end;margin-bottom:8px">' + langToggle() + '</div>' +
        '<div class="brand"><div class="logo">S</div><div><b>' + esc(t('findIdTitle')) + '</b><span class="muted small">' + esc(t('appName')) + '</span></div></div>' +
        '<form id="findForm" class="stack" novalidate>' +
          field('fname', t('fullName'), '<input class="input" id="fname" autocomplete="name" autocapitalize="characters" spellcheck="false" maxlength="120" required>', t('fullNameHint')) +
          field('fstart', t('startDate'), '<input class="input" id="fstart" type="date" required>', t('startDateHint')) +
          '<div class="err" id="err" role="alert">' + esc(errMsg || '') + '</div>' +
          (found ? found.map(function (f) {
            return '<div class="card row found"><div class="grow"><span class="small muted">' + esc(t('foundId')) + (f.campus ? ' · ' + esc(f.campus) : '') + '</span>' +
              '<b class="mono" style="display:block;font-size:22px">' + esc(f.studentId) + '</b></div>' +
              '<button type="button" class="btn small" data-useid="' + esc(f.studentId) + '">' + esc(t('useThisId')) + '</button></div>';
          }).join('') : '') +
          '<button class="btn block" type="submit" id="findBtn">' + esc(t('findBtn')) + '</button>' +
          '<button type="button" class="linkbtn" data-mode="login" style="justify-self:center">' + esc(t('backToSignIn')) + '</button>' +
        '</form>' +
      '</div>';
  }
  function submitFindId() {
    var name = (document.getElementById('fname').value || '').trim();
    var start = document.getElementById('fstart').value;
    if (!name) return setErr(t('fullName') + '?');
    if (!start) return setErr(t('startDate') + '?');
    var btn = document.getElementById('findBtn'); btn.disabled = true; setErr('');
    api('POST', '/api/campus/find-id', { name: name, startDate: start }).then(function (d) {
      found = d.students || []; renderFindId();
      document.getElementById('fname').value = name; document.getElementById('fstart').value = start;
    }).catch(function (e) { btn.disabled = false; found = null; setErr(e.message); });
  }

  function field(id, label, control, hint) {
    return '<div class="field"><label for="' + id + '">' + esc(label) + '</label>' + control + (hint ? '<span class="hint">' + esc(hint) + '</span>' : '') + '</div>';
  }
  function startNfc() {
    var zone = document.getElementById('tapzone');
    try {
      nfcReader = new window.NDEFReader();
      zone.className = 'tapzone live';
      zone.innerHTML = '<span>' + esc(t('tapReading')) + '</span>';
      nfcReader.scan().then(function () {
        nfcReader.onreading = function (ev) {
          nfcUid = String(ev.serialNumber || '').replace(/[:\s-]/g, '').toLowerCase();
          if (!nfcUid) return;
          var z = document.getElementById('tapzone');
          if (z) { z.className = 'tapzone done'; z.innerHTML = '<span>' + esc(t('tapDone')) + ' ✓</span>'; }
          if (navigator.vibrate) navigator.vibrate(60);
        };
      }).catch(function (e) { setErr(nfcError(e)); zone.className = 'tapzone'; zone.innerHTML = '<button type="button" class="btn small" id="tapStart">' + esc(t('tapStart')) + '</button>'; });
    } catch (e) { setErr(nfcError(e)); }
  }
  function setErr(msg) { var el = document.getElementById('err'); if (el) el.textContent = msg || ''; }

  function submitSignin() {
    var sid = (document.getElementById('sid').value || '').trim();
    var pin = document.getElementById('pin').value;
    if (!sid) return setErr(t('studentId') + '?');
    var btn = document.getElementById('signinBtn');
    var req;
    if (S.signinMode === 'login') {
      req = api('POST', '/api/campus/login', { studentId: sid, pin: pin });
    } else {
      if (pin !== document.getElementById('pin2').value) return setErr(t('pinMismatch'));
      var body = { studentId: sid, pin: pin };
      if (S.signinMode === 'code') body.code = (document.getElementById('code').value || '').trim();
      else body.uid = nfcUid;
      req = api('POST', '/api/campus/activate', body);
    }
    btn.disabled = true; setErr('');
    req.then(function (d) {
      lsSet('smeagCampusSid', sid);
      S.token = d.token; lsSet(TOKEN_KEY, d.token);
      if (d.lang && !lsGet(LANG_KEY)) { S.lang = pickLang(d.lang); lsSet(LANG_KEY, S.lang); }
      if (nfcReader) nfcReader.onreading = null;
      nfcUid = '';
      location.hash = '#home';
      boot();
    }).catch(function (e) { btn.disabled = false; setErr(e.message); });
  }

  function resetSession() {
    S.token = null; lsSet(TOKEN_KEY, null);
    S.me = S.notices = S.requests = S.scores = null; S.catalog = {}; S.chat = []; S.faq = S.faqCat = null;
    S.wallet = { kind: 'all', rows: [], next: null, summary: null, loaded: false };
  }
  function signOut(expired) {
    resetSession();
    S.signinMode = 'login';
    renderSignin(expired === true ? t('signInAgain') : '');
  }

  // ---------- chrome ----------
  function langToggle() {
    return '<label class="lang"><span class="sr">Language</span><select data-langsel aria-label="Language">' +
      LANGS.map(function (x) { return '<option value="' + x[0] + '"' + (S.lang === x[0] ? ' selected' : '') + '>🌐 ' + x[1] + '</option>'; }).join('') + '</select></label>';
  }
  function nav(v) {
    var open = (S.requests || []).filter(function (r) { return r.status === 'submitted' || r.status === 'reviewing'; }).length;
    var items = [['home', 'home', t('home')], ['wallet', 'wallet', t('wallet')], ['requests', 'requests', t('requests')], ['scores', 'scores', t('scores')], ['bot', 'bot', t('botShort')]];
    return '<nav class="nav" aria-label="Main"><div class="in">' + items.map(function (it) {
      var cur = v === it[0] || (it[0] === 'home' && (v === 'notices' || v === 'settings'));
      return '<a href="#' + it[0] + '"' + (cur ? ' aria-current="page"' : '') + '><span class="dot">' + icon(it[1]) + (it[0] === 'requests' && open ? '<b>' + open + '</b>' : '') + '</span>' + esc(it[2]) + '</a>';
    }).join('') + '</div></nav>';
  }
  function frame(v, title, body, opts) {
    opts = opts || {};
    app.innerHTML =
      '<div class="shell"><header class="top">' +
        (opts.back ? '<a class="iconbtn" href="' + (opts.backTo || '#home') + '" aria-label="Back">' + icon('back') + '</a>' : '') +
        '<h1>' + esc(title) + '</h1>' + langToggle() +
        (v === 'home' ? '<a class="iconbtn" href="#settings" aria-label="' + esc(t('settings')) + '">' + icon('gear') + '</a>' : '') +
      '</header><main id="main" class="stack">' + body + '</main></div>' + (viewOnly() ? '' : nav(v)) + (opts.after || '');
  }

  // ---------- views ----------
  function render() {
    if (!S.token) return renderSignin();
    if (!S.me || !S.config) return;
    var v = viewOnly() ? 'wallet' : view();
    ({ home: viewHome, wallet: viewWallet, requests: viewRequests, scores: viewScores, bot: viewBot, notices: viewNotices, settings: viewSettings })[v]();
    if (v !== 'bot') window.scrollTo(0, 0);
  }

  function balanceCard(onHome) {
    var w = S.me.wallet, p = S.me.person;
    return '<section class="card balance"><div class="lbl">' + esc(t('balance')) + '</div>' +
      '<div class="amt">' + esc(peso(w.balance)) + '</div>' +
      '<div class="sub"><span>' + esc(t('available')) + ' <b class="num">' + esc(peso(w.available)) + '</b></span>' +
      (w.held > 0 ? '<span>' + esc(t('held')) + ' <b class="num">' + esc(peso(w.held)) + '</b></span>' : '') +
      (w.cardFrozen ? '' : '<span class="cardstate"><i></i>' + esc(t('cardActive')) + '</span>') + '</div>' +
      (w.cardFrozen ? '<div class="frozen">' + esc(t('cardFrozenMsg')) + '</div>' : '') +
      '<div class="sub"><span>' + esc(t('courseEnds')) + ' ' + esc(p.endDate || '-') + (p.daysLeft != null ? ' · ' + esc(t('daysLeft')(p.daysLeft)) : '') + '</span></div>' +
      (onHome ? '<a class="balhist" href="#wallet">' + esc(t('txHistory')) + ' ›</a>' : '') +
    '</section>';
  }

  // Request types closed for now: shown grey, tapping does nothing.
  var CLOSED_TYPES = { clinic: true };

  function viewHome() {
    var p = S.me.person;
    var quickTypes = [['cleaning', 'cleaning'], ['pickup', 'pickup'], ['clinic', 'clinic'], ['overnight', 'overnight']];
    var open = (S.requests || []).filter(function (r) { return ['submitted', 'reviewing'].indexOf(r.status) >= 0; }).slice(0, 3);
    var ns = (S.notices || []).slice(0, 3);
    frame('home', t('hello') + ', ' + (p.name || '').split(' ')[0],
      balanceCard(true) +
      '<section><div class="sectionlabel">' + esc(t('quick')) + '</div><div class="quick" style="margin-top:8px">' +
        quickTypes.map(function (q) { var d = typeDef(q[0]); if (!d) return ''; if (CLOSED_TYPES[q[0]]) return '<button type="button" class="closed" disabled aria-disabled="true">' + icon(q[1]) + esc(L(d)) + '<small>' + esc(t('closedNow')) + '</small></button>'; return '<button type="button" data-new="' + q[0] + '">' + icon(q[1]) + esc(L(d)) + '</button>'; }).join('') +
      '</div></section>' +
      reviewCard() +
      (open.length ? '<section class="card"><h2>' + esc(t('myOpen')) + '<a href="#requests">' + esc(t('seeAll')) + '</a></h2><div class="list">' + open.map(reqLine).join('') + '</div></section>' : '') +
      '<section class="card"><h2>' + esc(t('latestNotices')) + '<a href="#notices">' + esc(t('seeAll')) + '</a></h2>' +
        (ns.length ? '<div class="list">' + ns.map(noticeLine).join('') + '</div>' : '<div class="empty">' + esc(t('none')) + '</div>') + '</section>' +
      '<a class="card row botlink" href="#bot">' + icon('bot') + '<div class="grow"><b>' + esc(t('bot')) + '</b><div class="small muted">' + esc(t('botHello')) + '</div></div></a>');
  }

  // Home: review reward (Requests > Departure > Review reward). Once sent, the card shows its status instead.
  function reviewCard() {
    var d = typeDef('review'); if (!d) return '';
    var r = (S.requests || []).filter(function (x) { return x.type === 'review' && ['submitted', 'reviewing', 'approved', 'done'].indexOf(x.status) >= 0; })[0];
    var sub = d.intro && d.intro[0] ? L(d.intro[0]) : '';
    if (r) return '<a class="card row botlink reviewcard" href="#requests">' + icon('star') + '<div class="grow"><b>' + esc(t('reviewCta')) + '</b><div class="small muted">' + esc(L(d)) + ' · ' + esc(r.created) + '</div></div><span class="pill ' + esc(r.status) + '">' + esc(statusLabel(r.status)) + '</span></a>';
    return '<button type="button" class="card row botlink reviewcard" data-new="review">' + icon('star') + '<div class="grow"><b>' + esc(t('reviewCta')) + '</b><div class="small muted">' + esc(sub) + '</div><div class="reviewgo">' + esc(t('reviewSend')) + ' ›</div></div></button>';
  }

  function reqLine(r) {
    var d = typeDef(r.type);
    return '<div class="li"><span class="t">' + esc(L(d) || r.type) + (r.payload && r.payload.item ? ' · ' + esc(L(r.payload.item, 'title')) : '') + '</span>' +
      '<span class="v"><span class="pill ' + esc(r.status) + '">' + esc(statusLabel(r.status)) + '</span></span>' +
      '<span class="s">' + esc(r.created) + (r.fee ? ' · ' + esc(peso(r.fee)) : '') + '</span></div>';
  }
  function noticeLine(n) {
    return '<a class="li noticelink" href="#notices/' + esc(n.id) + '"><span class="t">' + (n.pinned ? '📌 ' : '') + esc(L(n, 'title')) + '</span><span class="v muted">›</span><span class="s">' + esc(n.published) + '</span></a>';
  }

  // ----- wallet -----
  function viewWallet() {
    var w = S.wallet, me = S.me.wallet;
    var sum = w.summary;
    var p = S.me.person;
    frame('wallet', viewOnly() ? p.name || t('wallet') : t('wallet'),
      (viewOnly() ? '<section class="card"><div class="small muted">' + esc([p.studentId, p.campus].filter(Boolean).join(' · ')) + '</div>' +
        '<div class="row" style="margin-top:6px"><div class="grow"><b>' + esc(t('qrMode')) + '</b><div class="small muted">' + esc(t('qrHint')) + '</div></div></div>' +
        '<div class="row" style="margin-top:10px;gap:8px"><button type="button" class="btn small" id="qrSignin">' + esc(t('qrSignin')) + '</button>' +
        '<button type="button" class="btn ghost small" id="signOutBtn">' + esc(t('qrClose')) + '</button>' +
        '<a class="small" style="margin-left:auto;color:inherit" href="../qr-help/">' + esc(t('qrHelp')) + '</a></div></section>' : '') +
      balanceCard() +
      (sum ? '<div class="stats"><div class="stat"><span>' + esc(t('last30')) + ' · ' + esc(t('topUps')) + '</span><b class="pos">+' + esc(peso(sum.topUps)) + '</b></div>' +
        '<div class="stat"><span>' + esc(t('last30')) + ' · ' + esc(t('spent')) + '</span><b>−' + esc(peso(sum.spent)) + '</b></div></div>' : '') +
      '<div class="chips" id="kinds">' + ['all', 'in', 'out'].map(function (k) { return '<button type="button" class="chip" data-kind="' + k + '" aria-pressed="' + (w.kind === k) + '">' + esc(t(k)) + '</button>'; }).join('') + '</div>' +
      '<section class="card"><div class="list" id="txlist">' + (w.loaded ? txRows(w.rows) : '<div class="empty">…</div>') + '</div>' +
        (w.next ? '<div class="row" style="justify-content:center;margin-top:8px"><button type="button" class="btn ghost small" id="more">' + esc(t('loadMore')) + '</button></div>' : '') + '</section>' +
      '<p class="small muted" style="margin:0 2px">' + esc(t('topUpWhere')) + '</p>' +
      (viewOnly() ? '' : '<section class="card" id="freezeBox">' + freezeBox(me.cardFrozen, false) + '</section>'));
    if (!w.loaded) loadWallet(false);
  }
  function txRows(rows) {
    if (!rows.length) return '<div class="empty">' + esc(t('none')) + '</div>';
    return rows.map(function (r) {
      return '<div class="li"><span class="t">' + esc(r.title) + '</span><span class="v ' + (r.amount > 0 ? 'pos' : 'neg') + '">' + (r.amount > 0 ? '+' : '−') + esc(peso(Math.abs(r.amount))) +
        (r.balanceAfter != null ? '<small>' + esc(peso(r.balanceAfter)) + '</small>' : '') + '</span><span class="s">' + esc([r.date, r.place].filter(Boolean).join(' · ')) + '</span></div>';
    }).join('');
  }
  function freezeBox(frozen, asking) {
    if (asking) return '<div class="confirm"><b>' + esc(t('freezeAsk')) + '</b><div class="row"><button type="button" class="btn danger small" id="freezeYes">' + esc(t('freezeYes')) + '</button><button type="button" class="btn ghost small" id="freezeNo">' + esc(t('cancel')) + '</button></div></div>';
    return '<div class="row"><div class="grow"><b>' + esc(frozen ? t('unfreeze') : t('freeze')) + '</b><div class="small muted">' + esc(frozen ? t('cardFrozenMsg') : t('lostCardHint')) + '</div></div>' +
      '<button type="button" class="btn ' + (frozen ? '' : 'danger ') + 'small" id="' + (frozen ? 'unfreezeBtn' : 'freezeBtn') + '">' + esc(frozen ? t('unfreeze') : t('freeze')) + '</button></div>';
  }
  function loadWallet(more) {
    var w = S.wallet;
    var q = '?kind=' + w.kind + (more && w.next ? '&before=' + w.next : '');
    api('GET', '/api/campus/wallet' + q).then(function (d) {
      w.rows = more ? w.rows.concat(d.rows) : d.rows;
      w.next = d.next; if (d.summary) w.summary = d.summary; w.loaded = true;
      if (view() === 'wallet') viewWallet();
    }).catch(function (e) { toast(e.message); });
  }
  function setFrozen(v) {
    api('POST', '/api/campus/card', { frozen: v }).then(function (d) {
      S.me.wallet.cardFrozen = d.cardFrozen; toast(v ? t('frozenToast') : t('unfrozenToast')); viewWallet();
    }).catch(function (e) { toast(e.message); });
  }

  // ----- requests -----
  function viewRequests() {
    var groups = S.config.groups;
    var g = S.reqGroup;
    var types = S.config.types.filter(function (x) { return x.group === g; });
    var mine = S.requests || [];
    frame('requests', t('requests'),
      '<div class="chips" id="groups">' + groups.map(function (x) { return '<button type="button" class="chip" data-group="' + x.key + '" aria-pressed="' + (x.key === g) + '">' + esc(L(x)) + '</button>'; }).join('') + '</div>' +
      (g === 'departure' || g === 'entrance' ? '<p class="small muted" style="margin:0 2px">' + esc(t(g + 'Hint')) + '</p>' : '') +
      '<div class="tiles">' + types.map(function (d) {
        if (CLOSED_TYPES[d.key]) return '<button type="button" class="tile closed" disabled aria-disabled="true"><b>' + esc(L(d)) + '</b><small>' + esc(t('closedNow')) + '</small></button>';
        var locked = d.needs && !mine.some(function (r) { return r.type === d.needs && (r.status === 'approved' || r.status === 'done'); });
        var hasOnce = d.once && mine.some(function (r) { return r.type === d.key && ['submitted', 'reviewing', 'approved', 'done'].indexOf(r.status) >= 0; });
        var sub = locked ? t('needsFirst') + ' ' + L(typeDef(d.needs)) : hasOnce ? statusLabel(mine.filter(function (r) { return r.type === d.key; })[0].status) : d.pricing && d.pricing.flat ? peso(d.pricing.flat) : (d.catalog || d.pricing ? '₱' : t('free'));
        return '<button type="button" class="tile' + (locked ? ' locked' : '') + '" data-new="' + d.key + '"><b>' + esc(L(d)) + '</b><small>' + esc(sub) + '</small></button>';
      }).join('') + '</div>' +
      '<div class="sectionlabel">' + esc(t('myRequests')) + '</div>' +
      (mine.length ? mine.map(reqCard).join('') : '<div class="card empty">' + esc(t('none')) + '</div>'));
  }

  function fieldLabel(d, name) {
    var f = (d.fields || []).filter(function (x) { return x.name === name; })[0];
    return f ? L(f) : name;
  }
  function fieldValue(d, name, v) {
    var f = (d.fields || []).filter(function (x) { return x.name === name; })[0];
    if (f && f.options) { var o = f.options.filter(function (x) { return x.value === v; })[0]; if (o) return L(o); }
    return v;
  }
  function reqCard(r) {
    var d = typeDef(r.type) || { en: r.type, fields: [] };
    var p = r.payload || {};
    // Show answers in the form's own order (the database does not keep key order).
    var order = (d.fields || []).map(function (f) { return f.name; });
    // Only the form's own fields (skips office bookkeeping like feeWaived, and fields an older form had).
    var keys = Object.keys(p).filter(function (k) { return order.length ? order.indexOf(k) >= 0 : k !== 'item' && k.indexOf('feeWaived') !== 0; }).sort(function (a, b) { return order.indexOf(a) - order.indexOf(b); });
    var rows = keys.map(function (k) { return '<dt>' + esc(fieldLabel(d, k)) + '</dt><dd>' + esc(fieldValue(d, k, p[k])) + '</dd>'; });
    if (p.item) rows.unshift('<dt>' + esc(t('option')) + '</dt><dd>' + esc(L(p.item, 'title')) + '</dd>');
    // Review reward: what the office gave when approving.
    var rw = p.reward && d.rewards && d.rewards.filter(function (o) { return o.value === p.reward; })[0];
    if (rw) rows.push('<dt>' + esc(L(d.rewardLabel)) + '</dt><dd><b>' + esc(L(rw)) + '</b></dd>');
    var canCancel = r.status === 'submitted' || r.status === 'reviewing';
    var holdWaiting = r.status === 'reviewing' && p.hold && !p.hold.choice;
    return '<article class="card reqcard"><div class="head"><b>' + esc(L(d)) + '</b><span class="pill ' + esc(r.status) + '">' + esc(statusLabel(r.status)) + '</span></div>' +
      '<div class="small muted">#' + r.id + ' · ' + esc(r.created) + (r.fee ? ' · <span class="fee">' + esc(peso(r.fee)) + '</span>' + (r.charged ? ' ' + esc(t('paidTag')) : '') : p.cashFee ? ' · <span class="fee">' + esc(peso(p.cashFee)) + '</span> ' + esc(t('cashTag')) + ' · ' + esc(t('cashPay')) : p.feeWaived ? ' · ' + esc(t('feeWaived')) : '') + '</div>' +
      '<dl>' + rows.join('') + '</dl>' +
      (r.staffNote ? '<div class="note ' + (r.status === 'rejected' ? 'bad' : 'ok') + '"><b>' + esc(t('staffSays')) + ':</b> ' + esc(r.staffNote) + '</div>' : '') +
      holdBlock(r, p) +
      rideBlock(d, r) +
      (canCancel ? '<div class="row" style="justify-content:flex-end;margin-top:10px"><button type="button" class="btn ghost small" data-cancel="' + r.id + '">' + esc(t('cancelReq')) + '</button></div>' : '') +
    '</article>';
  }

  // Checkout HOLD: the office says the date is past the checkout deadline and asks for an extra amount.
  function holdBlock(r, p) {
    var h = p.hold;
    if (!h || r.status === 'cancelled' || r.status === 'rejected') return '';
    var until = h.until + (h.untilTime ? ' ' + h.untilTime : '');
    if (h.choice === 'accept') return r.charged ? '' : '<div class="note ok">' + esc(t('holdAcceptedMsg')(peso(h.fee))) + '</div>';
    if (h.choice === 'original') return '<div class="note ok">' + esc(t('holdOriginalMsg')(until)) + '</div>';
    if (r.status !== 'reviewing') return '';
    return '<div class="note hold">' + esc(t('holdMsg')(until, (p.date || '') + (p.time ? ' ' + p.time : ''), peso(h.fee))) + '</div>' +
      '<div class="row holdact"><button type="button" class="btn small" data-holdans="accept" data-id="' + r.id + '">' + esc(t('holdAccept')(peso(h.fee))) + '</button>' +
      '<button type="button" class="btn ghost small" data-holdans="original" data-id="' + r.id + '">' + esc(t('holdOriginalBtn')) + '</button></div>';
  }

  // Airport pickup / drop-off: assigned driver + live map (ridemap.js).
  function rideBlock(d, r) {
    if (!d.ride || ['rejected', 'cancelled'].indexOf(r.status) >= 0) return '';
    if (!r.ride) return r.status === 'done' ? '' : '<div class="small muted" style="margin-top:8px">' + esc(t('driverSoon')) + '</div>';
    var x = r.ride;
    return '<div class="ridecard"><div class="who"><b>' + esc(t('driverLbl')) + ':</b> ' + esc(x.driverName) + (x.vehicle ? ' · ' + esc(x.vehicle) : '') +
      (x.meetLabel ? '<br><span class="muted">📍 ' + esc(t('meetLbl')) + ': ' + esc(x.meetLabel) + '</span>' : '') + '</div>' +
      '<a class="btn ghost small" href="tel:' + esc(String(x.driverPhone || '').replace(/[^\d+]/g, '')) + '">📞 ' + esc(x.driverPhone) + '</a>' +
      (r.status === 'done' ? '' : '<button type="button" class="btn small" data-ride="' + r.id + '">🗺 ' + esc(t('liveMap')) + '</button>') + '</div>';
  }
  var rideView = null;
  function openRide(id) {
    if (!window.RideMap) return;
    closeRide();
    var wrap = document.createElement('div');
    wrap.className = 'ridewrap'; wrap.id = 'ridewrap';
    document.body.appendChild(wrap); document.body.style.overflow = 'hidden';
    rideView = window.RideMap.mount(wrap, {
      side: 'student', lang: S.lang, shareKey: 'r' + id,
      call: function (body) { return api('POST', '/api/campus/requests/' + id + '/ride', body); },
      onClose: function () { closeRide(); loadRequests().then(function () { if (view() === 'requests') render(); }).catch(function () { /* ignore */ }); }
    });
  }
  function closeRide() {
    if (rideView) { rideView.destroy(); rideView = null; }
    var w = document.getElementById('ridewrap'); if (w) w.remove();
    document.body.style.overflow = '';
  }

  // form sheet
  var sheet = null; // {type, key, item}
  function openForm(typeKey) {
    var d = typeDef(typeKey);
    if (!d) return;
    sheet = { type: typeKey, key: newKey(), itemId: null };
    if (d.catalog && !S.catalog[d.catalog]) {
      api('GET', '/api/campus/catalog?kind=' + d.catalog).then(function (res) { S.catalog[d.catalog] = res.items; drawSheet(); }).catch(function (e) { toast(e.message); });
    }
    if (d.slots === 'housekeeping') {
      // Next week's days, open/closed and the slots other students already took (fresh every time the form opens).
      api('GET', '/api/campus/housekeeping').then(function (res) { if (sheet && sheet.type === typeKey) { sheet.hk = res; drawSheet(); } }).catch(function (e) { toast(e.message); });
    }
    drawSheet();
  }
  function closeForm() { sheet = null; var w = document.querySelector('.sheetwrap'); if (w) w.remove(); document.body.style.overflow = ''; }
  // Fixed-price request types (E-MAX service): the server sends the price table in the type's `pricing`.
  function pricedFee(d, values) {
    var pr = d && d.pricing; if (!pr) return null;
    if (pr.flat != null) return pr.flat;
    if (values.service === 'sending') {
      var n = Number(values.passengers) || 0;
      return ((values.trip === 'round' ? pr.sendingRoundPerPerson : pr.sendingPerPerson)[n] || 0) * n;
    }
    if (values.service === 'car') return pr.carHours[values.hours] || 0;
    return 0;
  }
  // Car service: pickup date + time + hours booked -> drop-off "YYYY-MM-DD HH:MM" (same maths as the server).
  function dropTime(d, values) {
    var h = d && d.pricing && d.pricing.carSpan && d.pricing.carSpan[values.hours];
    if (!h || !values.date || !values.time) return '';
    var at = new Date(Date.parse(values.date + 'T' + values.time + ':00Z') + h * 3600e3);
    if (isNaN(at.getTime())) return '';
    var s = at.toISOString().slice(0, 16).replace('T', ' ');
    return s.slice(0, 10) === values.date ? s.slice(11) : s; // same day: just the time
  }
  // The student's own campus as one of the field's options ("CAPITAL" -> "capital"), or nothing.
  // "2026-12-14" -> "12. 14. (월)" in the app language.
  function dayLabel(day) {
    return new Date(day + 'T00:00:00Z').toLocaleDateString(HTML_LANG[S.lang] || S.lang, { timeZone: 'UTC', month: 'numeric', day: 'numeric', weekday: 'short' });
  }
  function campusOption(f, campus) {
    var v = String(campus || '').toLowerCase();
    return f.options.some(function (o) { return o.value === v; }) ? v : '';
  }
  function shown(f, values) {
    return !f.showWhen || Object.keys(f.showWhen).every(function (k) { return values[k] === f.showWhen[k]; });
  }
  function fieldMax(f, values) {
    var m = f.max || 1000;
    if (f.maxWhen) Object.keys(f.maxWhen).forEach(function (k) { var v = f.maxWhen[k][values[k]]; if (v != null) m = v; });
    return m;
  }
  function itemFee(item, values) {
    var pf = sheet && pricedFee(typeDef(sheet.type), values); if (pf != null) return pf;
    if (!item) return 0;
    var fee = Number(item.fee || 0);
    if (item.feeUnit === 'day' && values.startDate && values.endDate) {
      var days = Math.round((Date.parse(values.endDate) - Date.parse(values.startDate)) / 864e5) + 1;
      return days > 0 ? fee * days : fee;
    }
    if (item.feeUnit === 'week') return fee * (Number(values.weeks) || 1);
    return fee;
  }
  function currentValues() {
    var out = {};
    document.querySelectorAll('#reqForm [data-f]').forEach(function (el) { out[el.getAttribute('data-f')] = el.value; });
    return out;
  }
  function drawSheet(errMsg) {
    var d = typeDef(sheet.type);
    var old = document.querySelector('.sheetwrap');
    var keep = old ? currentValues() : null;
    var items = d.catalog ? S.catalog[d.catalog] : null;
    var item = items && items.filter(function (x) { return x.id === sheet.itemId; })[0];
    var p = S.me.person;
    var html = '<div class="sheetwrap" id="sheetwrap"><form class="sheet" id="reqForm" novalidate role="dialog" aria-modal="true" aria-label="' + esc(L(d)) + '">' +
      '<div class="bar"><h3>' + esc(L(d)) + '</h3><button type="button" class="iconbtn" id="closeSheet" aria-label="' + esc(t('cancel')) + '">✕</button></div>';
    if (d.catalog) {
      html += '<div class="field"><label>' + esc(t('chooseOption')) + '</label>' +
        (!items ? '<div class="muted small">…</div>' : !items.length ? '<div class="note">' + esc(t('noOptions')) + '</div>' :
          '<div class="opts">' + items.map(function (it) {
            var unit = it.feeUnit === 'day' ? ' ' + t('perDay') : it.feeUnit === 'week' ? ' ' + t('perWeek') : '';
            var det = [L(it, 'detail'), it.startsAt ? t('starts') + ' ' + it.startsAt : '', it.capacity ? t('capacity') + ' ' + it.capacity : ''].filter(Boolean).join(' · ');
            return '<label class="opt' + (it.id === sheet.itemId ? ' on' : '') + '"><input type="radio" name="item" value="' + it.id + '"' + (it.id === sheet.itemId ? ' checked' : '') + '>' +
              '<b>' + esc(L(it, 'title')) + '</b><span class="fee">' + (it.fee ? esc(peso(it.fee)) + esc(unit) : esc(t('free'))) + '</span>' + (det ? '<span class="d">' + esc(det) + '</span>' : '') + '</label>';
          }).join('') + '</div>') + '</div>';
    }
    if (d.intro) html += '<div class="note"><ul class="rules">' + d.intro.map(function (n) { return '<li>' + esc(L(n)) + '</li>'; }).join('') + '</ul></div>';
    if (d.slots && sheet.hk && !sheet.hk.open && d.closedNote) html += '<div class="note bad">' + esc(L(d.closedNote)) + '</div>';
    // Once a week: a live booking of this student for next week blocks the form before they even pick a time.
    var myBooking = d.slots && sheet.hk && (S.requests || []).filter(function (r) {
      return r.type === sheet.type && ['submitted', 'reviewing', 'approved', 'done'].indexOf(r.status) >= 0 && r.payload && sheet.hk.days.indexOf(r.payload.date) >= 0;
    })[0];
    if (myBooking && d.alreadyNote) {
      var bp = myBooking.payload;
      html += '<div class="note bad">' + esc(L(d.alreadyNote)) + ' <b>' + esc(dayLabel(bp.date) + ' ' + bp.slot) + '</b></div>';
    }
    var vals = keep || {}, pairOpen = false;
    (d.fields || []).forEach(function (f) {
      if (f.onlyWhenUnit && (!item || item.feeUnit !== f.onlyWhenUnit)) return;
      if (!shown(f, vals)) return;
      var id = 'f_' + f.name;
      var val = keep && keep[f.name] != null ? keep[f.name] : f.prefill === 'endDate' ? (p.endDate && p.endDate >= todayPH() ? p.endDate : '') : f.prefill === 'campus' ? campusOption(f, p.campus) : f.prefillValue != null ? String(f.prefillValue) : '';
      if (f.kind === 'number' && val !== '' && Number(val) > fieldMax(f, vals)) val = String(fieldMax(f, vals));
      var req = f.required ? ' required' : '';
      var lbl = L(f) + (f.required ? '' : t('optional'));
      var ctl;
      if (f.kind === 'select' && f.cards) {
        ctl = '<input type="hidden" id="' + id + '" data-f="' + f.name + '" value="' + esc(val) + '"><div class="opts">' + f.options.map(function (o) {
          return '<label class="opt' + (o.value === val ? ' on' : '') + '" data-pick="' + esc(f.name) + '" data-val="' + esc(o.value) + '"><input type="radio" name="pick_' + esc(f.name) + '"' + (o.value === val ? ' checked' : '') + '>' +
            '<b>' + esc(L(o)) + '</b><span></span>' + (o.detail ? '<span class="d">' + esc(L(o.detail)) + '</span>' : '') + '</label>';
        }).join('') + '</div>';
        // Extra-charge notes of the chosen option (parking, waiting, CCLEX toll).
        var picked = f.options.filter(function (o) { return o.value === val; })[0];
        if (picked && picked.note) ctl += picked.note.map(function (n) { return '<div class="note">' + esc(L(n)) + '</div>'; }).join('');
      } else if (f.kind === 'select' && !f.takenBy) {
        ctl = '<select class="input" id="' + id + '" data-f="' + f.name + '"' + req + '><option value="">' + esc(t('chooseOption')) + '</option>' +
          f.options.map(function (o, i) {
            // Options with a group heading are wrapped in <optgroup>, one per run of the same heading.
            var prev = f.options[i - 1], next = f.options[i + 1], g = o.group ? L(o.group) : '';
            var open = g && (!prev || !prev.group || L(prev.group) !== g) ? '<optgroup label="' + esc(g) + '">' : '';
            var close = g && (!next || !next.group || L(next.group) !== g) ? '</optgroup>' : '';
            return open + '<option value="' + esc(o.value) + '"' + (o.value === val ? ' selected' : '') + '>' + esc(L(o)) + '</option>' + close;
          }).join('') + '</select>';
      } else if (f.kind === 'time' && f.step) {
        // A list of slots every f.step minutes (the browser's own time picker ignores the step).
        var slots = [], pad2 = function (n) { return (n < 10 ? '0' : '') + n; };
        for (var mins = 0; mins < 1440; mins += f.step) slots.push(pad2(Math.floor(mins / 60)) + ':' + pad2(mins % 60));
        // from / until: office hours (e.g. refunds 08:30-16:30).
        slots = slots.filter(function (s) { return (!f.from || s >= f.from) && (!f.until || s <= f.until); });
        ctl = '<select class="input" id="' + id + '" data-f="' + f.name + '"' + req + '><option value="">' + esc(t('chooseOption')) + '</option>' +
          slots.map(function (s) { return '<option value="' + s + '"' + (s === val ? ' selected' : '') + '>' + s + '</option>'; }).join('') + '</select>';
      } else if (f.kind === 'date' && f.days && f.ahead) {
        // Only some weekdays (clinic Mon-Sat, refund Mon-Fri): a list of the next f.ahead days that qualify.
        var okDays = [], start = todayPH();
        for (var k = 0; k <= f.ahead; k++) {
          var dd = new Date(Date.parse(start + 'T00:00:00Z') + k * 864e5);
          if (f.days.indexOf(dd.getUTCDay()) >= 0) okDays.push(dd.toISOString().slice(0, 10));
        }
        if (okDays.indexOf(val) < 0) val = '';
        ctl = '<select class="input" id="' + id + '" data-f="' + f.name + '"' + req + '><option value="">' + esc(t('chooseOption')) + '</option>' +
          okDays.map(function (day) { return '<option value="' + day + '"' + (day === val ? ' selected' : '') + '>' + esc(dayLabel(day)) + '</option>'; }).join('') + '</select>';
      } else if (f.kind === 'weekday') {
        // Next week's Mon-Fri from /api/campus/housekeeping, shown as e.g. "12. 14. (월)".
        var days = (sheet.hk && sheet.hk.open && sheet.hk.days) || [];
        if (days.indexOf(val) < 0) val = '';
        ctl = '<select class="input" id="' + id + '" data-f="' + f.name + '"' + req + '><option value="">' + esc(days.length ? t('chooseOption') : '…') + '</option>' +
          days.map(function (day) {
            var label = dayLabel(day);
            return '<option value="' + day + '"' + (day === val ? ' selected' : '') + '>' + esc(label) + '</option>';
          }).join('') + '</select>';
      } else if (f.kind === 'select' && f.takenBy) {
        // Slots someone else already booked (same keys as the server: "wing|date|slot") are shown but cannot be picked.
        var ready = f.takenBy.every(function (k) { return vals[k]; });
        var takenSet = {}; ((sheet.hk && sheet.hk.taken) || []).forEach(function (k) { takenSet[k] = true; });
        // The student's own live bookings count as taken too, even if the list above is a moment old.
        (S.requests || []).forEach(function (r) {
          if (r.type === sheet.type && r.payload && ['submitted', 'reviewing', 'approved', 'done'].indexOf(r.status) >= 0) {
            takenSet[f.takenBy.map(function (k) { return r.payload[k]; }).concat(r.payload[f.name]).join('|')] = true;
          }
        });
        // Times the office closed (holidays), same keys; shown as "closed" instead of "booked".
        var closedSet = {}; ((sheet.hk && sheet.hk.closed) || []).forEach(function (k) { closedSet[k] = true; });
        var slotKey = function (o) { return f.takenBy.map(function (k) { return vals[k]; }).concat(o.value).join('|'); };
        var isClosed = function (o) { return ready && closedSet[slotKey(o)]; };
        var isTaken = function (o) { return ready && (takenSet[slotKey(o)] || closedSet[slotKey(o)]); };
        if (!ready || f.options.some(function (o) { return o.value === val && isTaken(o); })) val = '';
        ctl = '<select class="input" id="' + id + '" data-f="' + f.name + '"' + req + (ready ? '' : ' disabled') + '><option value="">' + esc(t('chooseOption')) + '</option>' +
          f.options.map(function (o) {
            var off = isTaken(o);
            return '<option value="' + esc(o.value) + '"' + (o.value === val ? ' selected' : '') + (off ? ' disabled' : '') + '>' + esc(L(o)) + (off ? ' — ' + esc(L(isClosed(o) && f.closedLabel ? f.closedLabel : f.takenLabel)) : '') + '</option>';
          }).join('') + '</select>';
      } else if (f.kind === 'file') {
        // Upload happens as soon as a file is picked (POST /api/campus/upload); the form only sends its path.
        var fname = val && sheet.files && sheet.files[f.name];
        ctl = '<input type="hidden" id="' + id + '" data-f="' + f.name + '" value="' + esc(val) + '"><div class="filepick">' +
          (val ? '<span class="fname">📎 ' + esc(fname || t('pickFile')) + '</span><button type="button" class="btn ghost small" data-unfile="' + esc(f.name) + '">' + esc(t('removeFile')) + '</button>'
            : '<label class="btn ghost small">' + esc(sheet.uploading === f.name ? t('uploading') : t('pickFile')) +
              '<input type="file" accept="image/*,application/pdf" data-upload="' + esc(f.name) + '" hidden></label>') + '</div>';
      } else if (f.kind === 'endtime') {
        // Read-only and without data-f, so it is never sent; refreshFee keeps it current.
        ctl = '<input class="input" id="' + id + '" data-endtime readonly tabindex="-1" value="' + esc(dropTime(d, vals) || '—') + '">';
      } else if (f.kind === 'textarea') {
        ctl = '<textarea class="input" id="' + id + '" data-f="' + f.name + '" maxlength="' + (f.max || 1000) + '"' + req + '>' + esc(val) + '</textarea>';
      } else {
        var type = f.kind === 'tel' ? 'tel' : f.kind === 'url' ? 'url' : f.kind === 'number' ? 'number' : f.kind === 'date' ? 'date' : f.kind === 'time' ? 'time' : 'text';
        var extra = f.kind === 'date' && f.min === 'today' ? ' min="' + todayPH() + '"' : f.kind === 'number' ? ' min="' + (f.min || 0) + '" max="' + fieldMax(f, vals) + '" inputmode="numeric"' : f.max ? ' maxlength="' + f.max + '"' : '';
        ctl = '<input class="input" type="' + type + '" id="' + id + '" data-f="' + f.name + '" value="' + esc(val) + '"' + extra + req + '>';
      }
      // pair: this field and the next shown one share a row.
      var one = field(id, lbl, ctl);
      if (d.slots === 'housekeeping' && f.takenBy) one += hkGrid(f, vals, myBooking);
      if (pairOpen) { html += one + '</div>'; pairOpen = false; }
      else if (f.pair) { html += '<div class="pair">' + one; pairOpen = true; }
      else html += one;
    });
    if (pairOpen) html += '</div>';
    var fee = itemFee(item, keep || {});
    var avail = S.me.wallet.available;
    // Cash-only types (activities): show the price and where to pay; no e-money balance check.
    html += '<div class="summary"><div><div class="small muted">' + esc(d.cash ? t('cashPay') : fee ? t('total') : t('fee')) + '</div><b id="feeTotal">' + esc(fee ? peso(fee) : t('free')) + '</b></div>' +
      (d.cash ? '' : '<div class="small muted" style="text-align:right">' + esc(t('available')) + '<br><b class="num">' + esc(peso(avail)) + '</b></div>') + '</div>' +
      '<div class="err" id="formErr" role="alert">' + esc(errMsg || (!d.cash && fee > avail ? t('notEnough') : '')) + '</div>' +
      '<button class="btn block" type="submit" id="sendBtn"' + (myBooking ? ' disabled' : '') + '>' + esc(t('send')) + '</button></form></div>';
    if (old) old.outerHTML = html; else document.body.insertAdjacentHTML('beforeend', html);
    document.body.style.overflow = 'hidden';
  }
  // Housekeeping: next week's table for the chosen campus, like the paper sheet but with room numbers only.
  // Empty times can be tapped to pick that day and time; booked times show the room, closed times "closed".
  function hkGrid(f, vals, myBooking) {
    var hk = sheet.hk; if (!hk || !hk.open || !vals.campus) return '';
    var rooms = hk.rooms || {}, closed = {}; (hk.closed || []).forEach(function (k) { closed[k] = true; });
    var mine = myBooking && myBooking.payload ? myBooking.payload.campus + '|' + myBooking.payload.date + '|' + myBooking.payload.slot : '';
    var head = '<tr><th></th>' + hk.days.map(function (day) { return '<th>' + esc(dayLabel(day)) + '</th>'; }).join('') + '</tr>';
    var body = f.options.map(function (o) {
      return '<tr><th>' + esc(o.value) + '</th>' + hk.days.map(function (day) {
        var k = vals.campus + '|' + day + '|' + o.value;
        if (k === mine) return '<td class="mine">' + esc(myBooking.payload.room || '') + '<small>' + esc(t('hkMine')) + '</small></td>';
        if (closed[k]) return '<td class="off">' + esc(L(f.closedLabel)) + '</td>';
        if (rooms[k] != null) return '<td class="taken">' + esc(rooms[k] || L(f.takenLabel)) + '</td>';
        var on = vals.date === day && vals[f.name] === o.value;
        return myBooking ? '<td></td>' : '<td class="free' + (on ? ' on' : '') + '"><button type="button" data-hkpick="' + esc(day + '|' + o.value) + '" aria-label="' + esc(dayLabel(day) + ' ' + o.value) + '">' + (on ? '✓' : '') + '</button></td>';
      }).join('') + '</tr>';
    }).join('');
    return '<div class="field hkgridwrap"><label>' + esc(t('hkGrid')) + '</label>' + (myBooking ? '' : '<div class="small muted">' + esc(t('hkGridHint')) + '</div>') +
      '<div class="hkgridscroll"><table class="hkgrid">' + head + body + '</table></div></div>';
  }
  function refreshFee() {
    var d = sheet && typeDef(sheet.type); if (!d) return;
    var items = d.catalog ? S.catalog[d.catalog] : null;
    var item = items && items.filter(function (x) { return x.id === sheet.itemId; })[0];
    var cur = currentValues();
    var fee = itemFee(item, cur);
    var et = document.querySelector('#reqForm [data-endtime]'); if (et) et.value = dropTime(d, cur) || '—';
    var el = document.getElementById('feeTotal'); if (el) el.textContent = fee ? peso(fee) : t('free');
    var err = document.getElementById('formErr'); if (err) err.textContent = !d.cash && fee > S.me.wallet.available ? t('notEnough') : '';
  }
  function sendForm() {
    var d = typeDef(sheet.type);
    var values = currentValues();
    if (d.catalog && !sheet.itemId) { document.getElementById('formErr').textContent = t('chooseOption'); return; }
    var btn = document.getElementById('sendBtn'); btn.disabled = true; btn.textContent = t('sending');
    api('POST', '/api/campus/requests', { type: sheet.type, catalogId: sheet.itemId, payload: values, clientKey: sheet.key }).then(function () {
      closeForm(); toast(t('sent'));
      return Promise.all([loadRequests(), loadMe()]);
    }).then(function () { S.reqGroup = d.group; if (view() !== 'requests') location.hash = '#requests'; else render(); })
      .catch(function (e) { btn.disabled = false; btn.textContent = t('send'); var el = document.getElementById('formErr'); if (el) el.textContent = e.message; });
  }

  // ----- scores -----
  function viewScores() {
    if (!S.scores) { api('GET', '/api/campus/scores').then(function (d) { S.scores = d.scores; if (view() === 'scores') viewScores(); }).catch(function (e) { toast(e.message); }); }
    var list = S.scores || [];
    frame('scores', t('scores'), !S.scores ? '<div class="card empty">…</div>' : !list.length ? '<div class="card empty">' + esc(t('noScores')) + '</div>' :
      list.map(function (s) {
        var parts = ['listening', 'reading', 'writing', 'speaking'].filter(function (k) { return s[k] != null; });
        var top = Math.max.apply(null, parts.map(function (k) { return s[k]; }).concat([0]));
        var max = { IELTS: 9, TOEFL: 30, TOEIC: 495 }[s.test] || (top <= 9 ? 9 : top <= 10 ? 10 : top <= 100 ? 100 : top);
        return '<article class="card score"><div class="row"><div class="grow"><b>' + esc(s.test) + '</b><div class="small muted">' + esc(s.test_date) + '</div></div>' +
          '<div style="text-align:right"><div class="tiny muted">' + esc(t('overall')) + '</div><div class="big">' + esc(s.overall != null ? s.overall : '-') + '</div></div></div>' +
          (parts.length ? '<div class="bars">' + parts.map(function (k) {
            return '<div class="b"><span>' + esc(t(k)) + '</span><span class="track"><i style="width:' + Math.max(3, Math.min(100, s[k] / max * 100)) + '%"></i></span><span>' + esc(s[k]) + '</span></div>';
          }).join('') + '</div>' : '') +
          (s.comment ? '<div class="note">' + esc(s.comment) + '</div>' : '') + '</article>';
      }).join(''));
  }

  // ----- notices -----
  function viewNotices() {
    var ns = S.notices || [];
    var id = (location.hash.split('/')[1] || '');
    var n = id ? ns.filter(function (x) { return String(x.id) === id; })[0] : null;
    if (n) {
      frame('notices', t('notices'), '<article class="card"><h2 style="margin-bottom:4px">' + (n.pinned ? '📌 ' : '') + esc(L(n, 'title')) + '</h2><div class="tiny muted">' + esc(n.published) + '</div>' +
        (n.image_url ? '<a class="noticeimg" href="' + esc(n.image_url) + '" target="_blank" rel="noopener"><img src="' + esc(n.image_url) + '" alt="' + esc(L(n, 'title')) + '" loading="lazy"></a>' : '') +
        '<p style="white-space:pre-wrap;margin:10px 0 0">' + esc(L(n, 'body')) + '</p></article>', { back: true, backTo: '#notices' });
      return;
    }
    frame('notices', t('notices'), ns.length ? '<section class="card"><div class="list">' + ns.map(noticeLine).join('') + '</div></section>' :
      '<div class="card empty">' + esc(t('none')) + '</div>', { back: true });
  }

  // ----- bot -----
  function viewBot() {
    if (!S.chat.length) S.chat.push({ role: 'assistant', text: t('botHello'), source: 'hello' });
    frame('bot', t('bot'),
      '<div class="chat" id="chat">' + S.chat.map(msgHtml).join('') + (S.chatBusy ? '<div class="msg bot typing">…</div>' : '') + '</div>' +
      faqHtml() + '<div class="chatpad"></div>',
      { after: '<div class="composer"><form id="botForm"><input class="input" id="botInput" maxlength="800" autocomplete="off" placeholder="' + esc(t('botPlaceholder')) + '" aria-label="' + esc(t('botPlaceholder')) + '"><button class="btn" type="submit"' + (S.chatBusy ? ' disabled' : '') + '>' + esc(t('botSend')) + '</button></form></div>' });
    window.scrollTo(0, document.body.scrollHeight);
    loadFaq();
  }
  // FAQ browse list under the chat: category buttons → that category's questions → the answer appears in the chat.
  function loadFaq() {
    if (S.faq && S.faq.lang === S.lang) return;
    S.faq = { lang: S.lang, categories: [], items: [] };
    api('GET', '/api/campus/bot/faq?lang=' + encodeURIComponent(S.lang)).then(function (d) {
      S.faq = { lang: S.lang, categories: d.categories || [], items: d.items || [] };
      if (view() === 'bot' && !S.chatBusy) viewBot();
    }).catch(function () { S.faq = null; });
  }
  function faqHtml() {
    var f = S.faq; if (!f || !f.categories.length) return '';
    var names = t('faqCats') || {};
    if (!S.faqCat) return '<div class="faqbox"><div class="tiny muted">' + esc(t('faqBrowse')) + '</div><div class="suggest">' + f.categories.map(function (c) {
      return '<button type="button" class="chip" data-faqcat="' + esc(c) + '">' + esc(names[c] || c) + '</button>';
    }).join('') + '</div></div>';
    return '<div class="faqbox"><div class="suggest"><button type="button" class="chip" data-faqcat="">← ' + esc(t('faqBack')) + '</button><span class="chip" aria-pressed="true">' + esc(names[S.faqCat] || S.faqCat) + '</span></div>' +
      '<div class="faqlist">' + f.items.filter(function (i) { return i.category === S.faqCat; }).map(function (i) {
        return '<button type="button" class="faqq" data-faqid="' + i.id + '">' + esc(i.question) + '</button>';
      }).join('') + '</div></div>';
  }
  function faqAnswer(id) {
    var it = (S.faq && S.faq.items || []).filter(function (i) { return String(i.id) === String(id); })[0];
    if (!it || S.chatBusy) return;
    S.chat.push({ role: 'user', text: it.question }, { role: 'assistant', text: it.answer, source: 'faq' });
    S.faqCat = null; viewBot();
    var msgs = document.querySelectorAll('#chat .msg.bot'); var last = msgs[msgs.length - 1];
    if (last) last.scrollIntoView({ block: 'start' });
  }
  function msgHtml(m) {
    if (m.role === 'user') return '<div class="msg user">' + esc(m.text) + '</div>';
    var note = m.source === 'claude' ? t('botAi') : m.source === 'faq' ? t('botFaq') : '';
    return '<div class="msg bot">' + esc(m.text) + (note ? '<small>' + esc(note) + '</small>' : '') + '</div>';
  }
  function ask(text) {
    text = String(text || '').trim();
    if (!text || S.chatBusy) return;
    var history = S.chat.filter(function (m) { return m.source !== 'hello' && m.source !== 'error'; }).map(function (m) { return { role: m.role, text: m.text }; });
    S.chat.push({ role: 'user', text: text }); S.chatBusy = true; viewBot();
    api('POST', '/api/campus/bot', { message: text, history: history, lang: S.lang }).then(function (d) {
      S.chat.push({ role: 'assistant', text: d.answer, source: d.source });
    }).catch(function (e) {
      S.chat.push({ role: 'assistant', text: e.message, source: 'error' });
    }).then(function () { S.chatBusy = false; if (view() === 'bot') { viewBot(); var i = document.getElementById('botInput'); if (i) i.focus(); } });
  }

  // ----- settings -----
  function viewSettings() {
    var p = S.me.person;
    frame('settings', t('settings'),
      '<section class="card"><h2>' + esc(p.name) + '</h2><div class="small muted">' + esc([p.studentId, p.campus, p.startDate + ' – ' + p.endDate].join(' · ')) + '</div></section>' +
      '<section class="card"><h2>' + esc(t('language')) + '</h2>' + langToggle() + '</section>' +
      '<section class="card"><h2>' + esc(t('changePin')) + '</h2><form id="pinForm" class="stack" novalidate>' +
        field('oldPin', t('oldPin'), '<input class="input code" id="oldPin" type="password" inputmode="numeric" maxlength="6" autocomplete="current-password">') +
        field('newPin1', t('newPin'), '<input class="input code" id="newPin1" type="password" inputmode="numeric" maxlength="6" autocomplete="new-password">', t('pinHint')) +
        field('newPin2', t('confirmPin'), '<input class="input code" id="newPin2" type="password" inputmode="numeric" maxlength="6" autocomplete="new-password">') +
        '<div class="err" id="pinErr" role="alert"></div><button class="btn" type="submit">' + esc(t('save')) + '</button></form></section>' +
      '<button type="button" class="btn ghost block" id="signOutBtn"><svg class="btn-ico" viewBox="0 0 24 24" aria-hidden="true"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="M16 17l5-5-5-5"/><path d="M21 12H9"/></svg>' + esc(t('signOut')) + '</button>', { back: true });
  }

  // ---------- data loading ----------
  function loadMe() { return api('GET', '/api/campus/me').then(function (d) { S.me = d; }); }
  function loadRequests() { return api('GET', '/api/campus/requests').then(function (d) { S.requests = d.requests; }); }
  // Opening Home or Notices fetches the notices again (new ones show without restarting the app).
  function refreshNotices() {
    var v = view();
    if (viewOnly() || !S.me || (v !== 'home' && v !== 'notices')) return;
    var before = JSON.stringify(S.notices || []);
    loadNotices().then(function () { if (JSON.stringify(S.notices) !== before && view() === v && !sheet) render(); }).catch(function () { /* ignore */ });
  }
  function loadNotices() { return api('GET', '/api/campus/notices').then(function (d) { S.notices = d.notices; }); }

  function boot() {
    var qr = qrToken();
    if (qr) {
      // Take the token out of the address bar / history right away.
      try { history.replaceState(null, '', location.pathname + location.search + '#wallet'); } catch (e) { location.hash = '#wallet'; }
      app.innerHTML = '<div class="boot">' + esc(t('qrLoading')) + '</div>';
      api('POST', '/api/campus/qr-login', { token: qr }).then(function (d) {
        resetSession();
        S.token = d.token; lsSet(TOKEN_KEY, d.token);
        if (d.lang && !lsGet(LANG_KEY)) S.lang = pickLang(d.lang);
        boot();
      }).catch(function (e) {
        app.innerHTML = '<div class="signin"><div class="card stack"><b>' + esc(e.message) + '</b><button class="btn" id="toSignin">' + esc(t('signIn')) + '</button></div></div>';
      });
      return;
    }
    if (!S.token) return renderSignin();
    app.innerHTML = '<div class="boot">' + esc(t('appName')) + '…</div>';
    var cfg = S.config ? Promise.resolve() : api('GET', '/api/campus/config').then(function (c) { S.config = c; });
    loadMe().then(function () {
      // View-only (QR) sessions may only read the balance and wallet; other calls would be refused.
      return Promise.all([cfg, viewOnly() ? null : loadRequests(), viewOnly() ? null : loadNotices()]);
    }).then(function () {
      if (S.me.lang && !lsGet(LANG_KEY)) { S.lang = S.me.lang; }
      render();
    }).catch(function (e) {
      if (!S.token) return;
      app.innerHTML = '<div class="signin"><div class="card stack"><b>' + esc(e.message) + '</b><button class="btn" id="retry">' + esc(t('retry')) + '</button></div></div>';
    });
  }

  // ---------- events (delegated) ----------
  document.addEventListener('change', function (e) {
    if (!e.target.matches('[data-langsel]')) return;
    S.lang = pickLang(e.target.value); lsSet(LANG_KEY, S.lang); document.documentElement.lang = HTML_LANG[S.lang] || S.lang;
    if (S.token) { if (!viewOnly()) api('POST', '/api/campus/lang', { lang: S.lang }).catch(function () { /* ignore */ }); if (sheet) drawSheet(); render(); }
    else renderSignin();
  });
  document.addEventListener('click', function (e) {
    var el = e.target.closest('button, label.opt');
    if (!el) return;
    if (el.id === 'retry') return boot();
    if (el.hasAttribute('data-mode')) { S.signinMode = el.getAttribute('data-mode'); if (S.signinMode !== 'findid') found = null; return renderSignin(); }
    if (el.hasAttribute('data-useid')) { lsSet('smeagCampusSid', el.getAttribute('data-useid')); found = null; S.signinMode = 'login'; return renderSignin(); }
    if (el.id === 'tapStart') return startNfc();
    if (el.hasAttribute('data-new')) {
      var d = typeDef(el.getAttribute('data-new'));
      if (CLOSED_TYPES[el.getAttribute('data-new')]) return;
      if (d && d.needs && !(S.requests || []).some(function (r) { return r.type === d.needs && (r.status === 'approved' || r.status === 'done'); })) {
        return toast(t('needsFirst') + ' ' + L(typeDef(d.needs)));
      }
      return openForm(el.getAttribute('data-new'));
    }
    if (el.id === 'closeSheet') return closeForm();
    if (el.hasAttribute('data-hkpick')) {
      var pick = el.getAttribute('data-hkpick').split('|');
      var dEl = document.getElementById('f_date'); if (dEl) dEl.value = pick[0];
      drawSheet();
      var sEl = document.getElementById('f_slot'); if (sEl) { sEl.value = pick[1]; drawSheet(); }
      return;
    }
    if (el.matches('label.opt[data-pick]')) {
      e.preventDefault();
      var hid = document.getElementById('f_' + el.getAttribute('data-pick'));
      if (hid) { hid.value = el.getAttribute('data-val'); drawSheet(); }
      return;
    }
    if (el.matches('label.opt')) {
      var input = el.querySelector('input'); if (!input) return;
      sheet.itemId = Number(input.value); drawSheet(); return;
    }
    if (el.hasAttribute('data-ride')) return openRide(Number(el.getAttribute('data-ride')));
    if (el.hasAttribute('data-group')) { S.reqGroup = el.getAttribute('data-group'); return viewRequests(); }
    if (el.hasAttribute('data-holdans')) {
      el.disabled = true;
      api('POST', '/api/campus/requests/' + el.getAttribute('data-id') + '/hold', { choice: el.getAttribute('data-holdans') }).then(function () {
        return loadRequests();
      }).then(render).catch(function (err) { el.disabled = false; toast(err.message); });
      return;
    }
    if (el.hasAttribute('data-cancel')) {
      el.disabled = true;
      api('POST', '/api/campus/requests/' + el.getAttribute('data-cancel') + '/cancel', {}).then(function () {
        toast(t('cancelled')); return Promise.all([loadRequests(), loadMe()]);
      }).then(render).catch(function (err) { el.disabled = false; toast(err.message); });
      return;
    }
    if (el.hasAttribute('data-kind')) { S.wallet.kind = el.getAttribute('data-kind'); S.wallet.loaded = false; S.wallet.rows = []; S.wallet.next = null; return viewWallet(); }
    if (el.id === 'more') { el.disabled = true; return loadWallet(true); }
    if (el.id === 'freezeBtn') { document.getElementById('freezeBox').innerHTML = freezeBox(false, true); return; }
    if (el.id === 'freezeNo') { document.getElementById('freezeBox').innerHTML = freezeBox(false, false); return; }
    if (el.id === 'freezeYes') return setFrozen(true);
    if (el.id === 'unfreezeBtn') return setFrozen(false);
    if (el.hasAttribute('data-faqcat')) { S.faqCat = el.getAttribute('data-faqcat') || null; viewBot(); var box = document.querySelector('.faqbox'); if (box) box.scrollIntoView({ block: 'start' }); return; }
    if (el.hasAttribute('data-faqid')) return faqAnswer(el.getAttribute('data-faqid'));
    if (el.id === 'signOutBtn') return signOut();
    if (el.id === 'toSignin') return signOut();
    if (el.id === 'qrSignin') { var sid = S.me && S.me.person.studentId; if (sid) lsSet('smeagCampusSid', sid); location.hash = '#home'; return signOut(); }
  });
  document.addEventListener('click', function (e) { if (e.target.id === 'sheetwrap') closeForm(); });
  document.addEventListener('click', function (e) {
    var b = e.target.closest('[data-unfile]'); if (!b || !sheet) return;
    var h = document.querySelector('#reqForm [data-f="' + b.getAttribute('data-unfile') + '"]'); if (h) h.value = '';
    drawSheet();
  });
  document.addEventListener('change', function (e) {
    var inp = e.target.closest('input[data-upload]'); if (!inp || !sheet || !inp.files[0]) return;
    var name = inp.getAttribute('data-upload'), file = inp.files[0], key = sheet.key;
    sheet.uploading = name; drawSheet();
    fileToDataUrl(file).then(function (dataUrl) {
      if (dataUrl.length > 4.2e6) throw new Error(t('fileTooBig'));
      return api('POST', '/api/campus/upload', { dataUrl: dataUrl });
    }).then(function (res) {
      if (!sheet || sheet.key !== key) return;
      var h = document.querySelector('#reqForm [data-f="' + name + '"]'); if (h) h.value = res.file;
      sheet.files = sheet.files || {}; sheet.files[name] = file.name;
    }).catch(function (err) { toast(err.message); }).then(function () {
      if (sheet && sheet.key === key) { sheet.uploading = null; drawSheet(); }
    });
  });
  // Photos are shrunk to at most 1600 px (JPEG) before upload; PDFs go as they are.
  function fileToDataUrl(file) {
    return new Promise(function (resolve, reject) {
      var r = new FileReader();
      r.onerror = function () { reject(new Error(t('fileTooBig'))); };
      r.onload = function () {
        if (!/^image\//.test(file.type)) return resolve(r.result);
        var img = new Image();
        img.onerror = function () { resolve(r.result); };
        img.onload = function () {
          var k = Math.min(1, 1600 / Math.max(img.width, img.height)), c = document.createElement('canvas');
          c.width = Math.round(img.width * k); c.height = Math.round(img.height * k);
          c.getContext('2d').drawImage(img, 0, 0, c.width, c.height);
          resolve(c.toDataURL('image/jpeg', 0.85));
        };
        img.src = r.result;
      };
      r.readAsDataURL(file);
    });
  }
  document.addEventListener('input', function (e) {
    if (!sheet || !e.target.closest('#reqForm')) return;
    var name = e.target.getAttribute('data-f'), d = typeDef(sheet.type);
    var drives = name && (d.fields || []).some(function (f) { return (f.showWhen && name in f.showWhen) || (f.takenBy && f.takenBy.indexOf(name) >= 0); });
    if (drives && e.target.tagName === 'SELECT') drawSheet(); else refreshFee();
  });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && sheet) closeForm(); });
  document.addEventListener('submit', function (e) {
    e.preventDefault();
    var id = e.target.id;
    if (id === 'signinForm') return submitSignin();
    if (id === 'findForm') return submitFindId();
    if (id === 'reqForm') return sendForm();
    if (id === 'botForm') { var i = document.getElementById('botInput'); var v = i.value; i.value = ''; return ask(v); }
    if (id === 'pinForm') {
      var n1 = document.getElementById('newPin1').value, n2 = document.getElementById('newPin2').value, err = document.getElementById('pinErr');
      if (n1 !== n2) { err.textContent = t('pinMismatch'); return; }
      api('POST', '/api/campus/pin', { oldPin: document.getElementById('oldPin').value, newPin: n1 }).then(function (d) {
        S.token = d.token; lsSet(TOKEN_KEY, d.token); toast(t('saved')); viewSettings();
      }).catch(function (x) { err.textContent = x.message; });
    }
  });

  // Refresh balance and requests when the student comes back to the app.
  document.addEventListener('visibilitychange', function () {
    if (document.visibilityState === 'visible' && S.token && S.me && !sheet && !rideView) {
      if (viewOnly()) { S.wallet.loaded = false; loadMe().then(render).catch(function () { /* ignore */ }); return; }
      Promise.all([loadMe(), loadRequests(), loadNotices()]).then(function () { if (view() !== 'bot') render(); }).catch(function () { /* ignore */ });
    }
  });

  if ('serviceWorker' in navigator && !IS_LOCAL) navigator.serviceWorker.register('../sw.js').catch(function () { /* ignore */ });
  document.documentElement.lang = HTML_LANG[S.lang] || S.lang;
  boot();
})();
