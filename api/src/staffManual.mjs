// Staff work manual + 911 emergency guide for the office program (MANUAL and 911 tabs), and the material the
// staff help bot (staffBot.mjs) answers from. One source: edit the text here, both the screens and the bot follow.
//
// Phone numbers: only the national numbers are filled in. Every campus number is `null` until the office
// fills it in here; the 911 tab shows "not set — ask your manager" for those, and the bot never invents one.

export const EMERGENCY_CONTACTS = [
  { group: "National (Philippines)", name: "Emergency hotline — police, fire, ambulance", phone: "911", note: "Free from any mobile or landline, 24 hours." },
  { group: "National (Philippines)", name: "Philippine Red Cross", phone: "143", note: "Ambulance / blood / disaster help." },
  { group: "SMEAG", name: "Campus security guard (front gate)", phone: null, note: "Fill in per campus." },
  { group: "SMEAG", name: "Campus manager on duty", phone: null, note: "Fill in per campus." },
  { group: "SMEAG", name: "Head Office (Admin)", phone: null, note: "Fill in." },
  { group: "SMEAG", name: "Nearest hospital — ENCANTO", phone: null, note: "Fill in name + number." },
  { group: "SMEAG", name: "Nearest hospital — CAPITAL", phone: null, note: "Fill in name + number." },
  { group: "SMEAG", name: "Nearest hospital — TARLAC", phone: null, note: "Fill in name + number." },
];

// group: "emergency" -> 911 tab, "manual" -> MANUAL tab. steps are shown as a numbered list.
export const SECTIONS = [
  // ---------------- 911 ----------------
  {
    id: "em-first", group: "emergency", title: "First 60 seconds (any emergency)",
    keywords: "emergency 911 first what to do 긴급 응급 비상",
    steps: [
      "Stay calm. Make sure YOU are safe before helping anyone.",
      "Life in danger (not breathing, heavy bleeding, fire, violence)? Call 911 right away. Say: SMEAG, the campus name, the full address, what happened, how many people.",
      "Call the campus security guard and the manager on duty (numbers on the 911 tab).",
      "Send one staff member to the gate to guide the ambulance / police / fire truck in.",
      "Do not leave the injured or scared student alone. Keep other students away.",
      "Write down the time of every step (who called whom, when help arrived). This goes in the incident report.",
    ],
  },
  {
    id: "em-medical", group: "emergency", title: "Medical emergency / injury",
    keywords: "sick injury hurt hospital ambulance faint seizure allergy 아파 병원 부상 다침 구급차 응급",
    steps: [
      "Check breathing and consciousness. Not breathing or unconscious -> call 911 immediately.",
      "Do not move a person who may have a head, neck or back injury unless there is danger (fire).",
      "Bleeding: press firmly with a clean cloth. Allergic reaction / seizure: keep the area clear, note the time it started.",
      "Ask the student (or friends) for allergies and medicine; take the student's passport copy and insurance info if going to hospital.",
      "A staff member goes with the student to the hospital. Tell the manager which hospital.",
      "The manager contacts the student's agency / family. Front office staff do not give medical details to other students.",
    ],
  },
  {
    id: "em-fire", group: "emergency", title: "Fire",
    keywords: "fire smoke burn evacuate 화재 불 연기 대피",
    steps: [
      "Shout FIRE and press the fire alarm. Call 911.",
      "Small fire only and you know how: use the extinguisher (Pull pin, Aim at base, Squeeze, Sweep). Otherwise leave.",
      "Evacuate by the stairs, never the elevator. Close doors behind you.",
      "Go to the assembly point. Manager takes the head count with the dormitory list.",
      "Report missing persons to the firefighters. Nobody goes back inside until the fire department says it is safe.",
    ],
  },
  {
    id: "em-quake", group: "emergency", title: "Earthquake",
    keywords: "earthquake quake shaking 지진",
    steps: [
      "DROP, COVER, HOLD ON under a strong table until the shaking stops. Stay away from windows and shelves.",
      "When it stops, evacuate calmly to the open assembly area. Expect aftershocks.",
      "Head count with the dormitory list. Check for injuries (see Medical).",
      "Do not use elevators. Do not re-enter until the building is checked.",
    ],
  },
  {
    id: "em-typhoon", group: "emergency", title: "Typhoon / flood / power outage",
    keywords: "typhoon storm flood signal rain brownout power outage blackout 태풍 홍수 정전",
    steps: [
      "Follow PAGASA typhoon signal news. At signal 2 or higher, the manager decides on class and outing suspension.",
      "Post a notice in the campus app. Stop OUTING / OVERNIGHT approvals during the warning.",
      "Power outage: the POS and office PC need power + internet. Write sales on paper with time, card UID / student name and amount, and enter them when power is back.",
      "Check that every student who is OUT (OUTING tab) is contacted and safe.",
    ],
  },
  {
    id: "em-missing", group: "emergency", title: "Missing student / student not back (LATE)",
    keywords: "missing late not back return outing overnight lost student 실종 미복귀 외출 외박 연락두절 돌아 안돌아 귀가",
    steps: [
      "Open the OUTING tab -> view 'Still out'. Rows marked LATE are past their expected return time.",
      "Call / message the student. Ask friends and roommates when they last saw the student.",
      "No contact 2 hours after the expected return (or at night): tell the manager.",
      "The manager decides on contacting the agency / family and the police (911). Give the police the student's photo (INFORMATION tab) and passport copy.",
      "When the student comes back, tap the card in the OUTING tab (return) and write what happened in the incident report.",
    ],
  },
  {
    id: "em-crime", group: "emergency", title: "Theft, fight, violence or threat",
    keywords: "theft stolen robbery fight violence police harassment threat 도난 절도 싸움 폭력 경찰 협박",
    steps: [
      "Danger to people: call 911 and the security guard. Do not get between people who are fighting.",
      "Separate the people involved, take them to different rooms with a staff member each.",
      "Theft: do not touch the place; ask the guard to check CCTV. The manager decides on a police report.",
      "Lost / stolen e-money card: block it right away (see manual: Lost card).",
    ],
  },
  {
    id: "em-report", group: "emergency", title: "After the emergency: incident report",
    keywords: "incident report after record 사고 보고서 경위서",
    steps: [
      "Same day: write date/time, place, people involved, what happened, what was done and by whom, hospital / police report number.",
      "Give it to the campus manager; the manager sends it to Head Office.",
      "Do not post about the incident on social media or tell other students the details.",
    ],
  },

  // ---------------- work manual ----------------
  {
    id: "m-login", group: "manual", title: "Log in / log out / PC reader",
    keywords: "login logout account reader nfc pc pairing 로그인 로그아웃 카드리더기 리더기",
    steps: [
      "Open the office program and log in with YOUR staff ID. Never use another person's ID: every action is logged under the ID (LOG tab).",
      "Tap a student card on the reader. If the PC has no reader, tap '🖥 PC reader' at the top and pair a phone (Mart app: Sales › 'Use this phone as a PC's card reader').",
      "'Could not read the card' -> tap again, hold the card still for 1 second.",
      "Always press LOGOUT before leaving the PC, so the next person logs in with their own ID.",
    ],
  },
  {
    id: "m-officemenu", group: "manual", title: "OFFICE MENU: charge, deduct, exception (daily work)",
    keywords: "office menu charge recharge load topup deduct fee pay increase decrease exception confirm transaction 충전 차감 결제 예외 거래",
    steps: [
      "Open OFFICE MENU and tap the student's card: name, campus and balance appear.",
      "Choose the category and item (price fills in), set the quantity.",
      "INCREASE = add money (cash recharge). DECREASE = take money (fees, services). EXCEPTION = record only, the balance does not change (you must type the reason).",
      "DECREASE is refused when the balance is not enough: the student must recharge first.",
      "Check the lines and the NET change, then CONFIRM TRANSACTION -> Yes. Count the cash in front of the student for recharges.",
      "Mistake? Do not do a second random transaction. Tell the manager; corrections are made in LIST MENU by an authorized staff.",
    ],
  },
  {
    id: "m-registration", group: "manual", title: "REGISTRATION: new student / card",
    keywords: "registration register new student card issue excel import photo 등록 신규 학생 카드 발급",
    steps: [
      "REGISTRATION tab: fill in the student's name, campus, dates and other fields, tap the new card to fill the UID, add the photo.",
      "Many new students: use the Excel import, then check the imported list.",
      "Print the ID card in the IDCARD tab (SEARCH -> tick -> ADD -> DOWNLOAD PDF).",
    ],
  },
  {
    id: "m-info", group: "manual", title: "INFORMATION / MODIFY INFO: find or fix a student",
    keywords: "information modify edit search student name photo change info 정보 수정 검색 학생 사진",
    steps: [
      "INFORMATION: search by name and see the student's details and photo.",
      "MODIFY INFO: change the student's data or photo, then save. Double-check the name spelling and dates.",
    ],
  },
  {
    id: "m-lostcard", group: "manual", title: "Lost card / card replacement / Default",
    keywords: "lost card stolen block freeze replace new card default release 분실 카드 재발급 정지 default",
    steps: [
      "Student lost the card: ask the student to freeze it right away in the Campus app (Wallet), so nobody can spend the money.",
      "To retire the lost card for good: Default tab -> enter the card UID -> DEFAULT (its UID gets the 'G' prefix).",
      "Register the new card to the same student (MODIFY INFO / REGISTRATION). The balance stays with the student, not the card.",
      "Unfreeze a card the student found again: campus office console -> Students -> unfreeze.",
    ],
  },
  {
    id: "m-outing", group: "manual", title: "OUTING: going out / overnight / coming back",
    keywords: "outing overnight leave go out return late curfew 외출 외박 복귀 귀가",
    steps: [
      "Student leaving: tap the card in the OUTING tab, choose OUTING (same day) or OVERNIGHT (sleep outside) and the expected return.",
      "Student coming back: tap the card again -> it is marked BACK (or BACK LATE).",
      "Check 'Still out' every evening; LATE rows need a call (see 911: Missing student).",
      "Wrong entry: use undo-return or VOID on that row, do not create a duplicate.",
    ],
  },
  {
    id: "m-report", group: "manual", title: "REPORT / PAYMENT INQUIRY / PURCHASES: checking money",
    keywords: "report weekly payment inquiry purchases history receipt sales check balance 보고서 주간 결제 조회 구매내역 매출",
    steps: [
      "REPORT: choose campus and week, SEARCH. Click a day to see its transactions; EXPORT EXCEL / DOWNLOAD PDF for the weekly report.",
      "PAYMENT INQUIRY: a student's payments (office + Pusan Mart).",
      "PURCHASES: cafe / mart receipts with items. Tap a card to search that student.",
      "RECHARGE/CASHOUT: recharge and cash-out totals for a date range (PDF available).",
      "E-MONEY BALANCE: where each peso was charged and where it was spent (all campuses share one e-money pool).",
    ],
  },
  {
    id: "m-refund", group: "manual", title: "Refund / cash-out / SME REFUND",
    keywords: "refund cash out cashout money back passport smeadmin alipay 환불 환급 현금 반환 여권",
    steps: [
      "SME REFUND: SYNC loads refund requests from smeadmin. Match the student by passport (link the card), then PAY to refund in e-money.",
      "After paying here, mark 환급완료 in smeadmin yourself (this program does not change smeadmin).",
      "Cash-out of remaining balance at graduation follows the campus manager's approval.",
    ],
  },
  {
    id: "m-graduate", group: "manual", title: "Graduate: students who finished",
    keywords: "graduate graduation finish leave backup end 졸업 수료 퇴소",
    steps: [
      "Graduate tab: set 'Graduating Before' date, SEARCH, tick the students, BACKUP SELECTED.",
      "Check their remaining balance first (refund / cash-out) before the backup.",
    ],
  },
  {
    id: "m-menu", group: "manual", title: "MENU LIST / LIST MENU: prices and transaction rows",
    keywords: "menu list price item add edit delete bank row correction 메뉴 가격 항목 수정 삭제",
    steps: [
      "MENU LIST: the items and prices used in OFFICE MENU. ADD NEW MENU, or select a row and UPDATE / DELETE. Only change prices on the manager's instruction.",
      "LIST MENU: the transaction rows (bank). Filter, then edit category / type / remark and UPDATE SELECTED. DELETE SELECTED is permanent — manager approval only.",
      "TransData: moves old rows to the archive by date (manager only).",
    ],
  },
  {
    id: "m-campusapp", group: "manual", title: "Campus app requests (pickup, drop-off, cleaning, leave…)",
    keywords: "campus app request approve reject pickup airport drop driver cleaning notice score 캠퍼스앱 신청 승인 픽업 공항 드랍 기사",
    steps: [
      "Campus office console (/campus-admin/) -> Requests: approve or reject each request with a note to the student. Fees are charged only on approval.",
      "Airport pickup / drop-off: after approval, assign the driver (name, phone, vehicle). The driver gets a private link with the live map.",
      "Notices, catalog (activities, routes) and the bot FAQ are edited in the same console.",
    ],
  },
  {
    id: "m-log", group: "manual", title: "LOG: staff activity log",
    keywords: "log activity audit who did history staff id 로그 기록 감사 누가",
    steps: [
      "Every action in the POS / Mart / Cafe / Office screens is logged with staff ID, time, action and result.",
      "LOG tab (Admin only): filter by date, login ID, action; GROUP BY ID / date / hour for totals; DOWNLOAD CSV.",
      "This is why each staff member must use their own ID and log out.",
    ],
  },
];

export function manualFor() {
  return { contacts: EMERGENCY_CONTACTS, sections: SECTIONS };
}

// Plain-text version for the bot prompt.
export function manualText() {
  const contacts = EMERGENCY_CONTACTS.map((c) => `- ${c.group} | ${c.name}: ${c.phone || "NOT SET (ask the manager)"}${c.note ? ` (${c.note})` : ""}`).join("\n");
  const sections = SECTIONS.map((s) => `## [${s.group === "emergency" ? "911" : "MANUAL"}] ${s.title}\n${s.steps.map((x, i) => `${i + 1}. ${x}`).join("\n")}`).join("\n\n");
  return `# Emergency contacts\n${contacts}\n\n${sections}`;
}
