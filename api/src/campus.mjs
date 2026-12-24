// SMEAG Campus app API: student login, wallet, requests, notices, scores, and the staff side of them.
// Tables and RPCs: migrations/supabase_campus_app.sql. Supabase only.
//
// Students sign in with their student ID + a 4-6 digit PIN. The first time, they set the PIN after proving
// who they are with their card (Android: tap it; otherwise type the UID) or a one-time code from the office.
// Student tokens are signed with a key derived from TOKEN_SECRET that staff tokens never use, so a student
// token can never pass access.mjs verifyRequest and a staff token can never pass verifyStudent.
//
// Request types and their form fields are defined once below (REQUEST_TYPES). The app draws its forms from
// GET /api/campus/config, and the same definitions validate every submission here. Fees always come from
// campus_catalog on the server, never from the client.
import crypto from "node:crypto";
import "./env.mjs";
import { normalizeUid } from "./db.mjs";
import { httpError } from "./repository.mjs";
import { holderRowsFilter, q, rest } from "./supabaseRepository.mjs";
import { APP_LANGS, withExtraLanguages } from "./campusI18n.mjs";
import { personIdFromQrToken } from "./purchases.mjs";

const enc = encodeURIComponent;
const PH_MS = 8 * 3600e3;
const TOKEN_TTL_MS = 30 * 24 * 3600e3;
const VIEW_TOKEN_TTL_MS = 7 * 24 * 3600e3; // personal QR session (view-only); scanning the QR again renews it
const MAX_FAILED = 5;
const LOCK_MS = 15 * 60e3;
const ACTIVATION_TTL_MS = 3 * 24 * 3600e3;
// Shared first-time code for every student (instead of asking the office). Works only while the account has no PIN.
const SHARED_ACTIVATION_CODE = "000000";

// ---------- small helpers ----------

export const phToday = () => new Date(Date.now() + PH_MS).toISOString().slice(0, 10);
const addDays = (day, n) => new Date(Date.parse(`${day}T00:00:00Z`) + n * 86400e3).toISOString().slice(0, 10);
const round2 = (n) => Math.round(Number(n) * 100) / 100;
const num = (v) => (v === null || v === undefined || v === "" ? null : Number(v));
const clean = (v, max = 500) => String(v ?? "").replace(/[\u0000-\u0008\u000b\u000c\u000e-\u001f]/g, "").trim().slice(0, max);
const campusKey = (c) => {
  const u = String(c || "").trim().toUpperCase();
  return u === "TALRAC" ? "TARLAC" : u;
};

function phDateTime(value) {
  if (!value) return null;
  return new Date(new Date(value).getTime() + PH_MS).toISOString().slice(0, 16).replace("T", " ");
}

function isDay(s) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(s || ""))) return false;
  const t = Date.parse(`${s}T00:00:00Z`);
  return !Number.isNaN(t) && new Date(t).toISOString().slice(0, 10) === s;
}

// ---------- student session token ----------

const baseSecret = process.env.TOKEN_SECRET || crypto.randomBytes(32).toString("hex");
const studentKey = crypto.createHmac("sha256", baseSecret).update("smeag-campus-student-v1").digest();
const signStudent = (data) => crypto.createHmac("sha256", studentKey).update(data).digest("base64url");

function issueStudentToken(personId, tokenVersion) {
  const data = Buffer.from(JSON.stringify({ t: "student", pid: personId, tv: tokenVersion, exp: Date.now() + TOKEN_TTL_MS })).toString("base64url");
  return `${data}.${signStudent(data)}`;
}

// View-only session from the student's personal QR code: balance + wallet history, nothing else.
function issueViewToken(personId) {
  const data = Buffer.from(JSON.stringify({ t: "student-view", pid: personId, exp: Date.now() + VIEW_TOKEN_TTL_MS })).toString("base64url");
  return `${data}.${signStudent(data)}`;
}

function readStudentToken(req, kinds = ["student"]) {
  const header = String(req.headers.authorization || "");
  const [data, sig] = (header.startsWith("Bearer ") ? header.slice(7) : "").split(".");
  if (!data || !sig) throw httpError(401, "Please sign in.");
  const expected = signStudent(data);
  if (sig.length !== expected.length || !crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) {
    throw httpError(401, "Your session is not valid. Please sign in again.");
  }
  const payload = JSON.parse(Buffer.from(data, "base64url").toString("utf8"));
  if (!kinds.includes(payload.t) || !(payload.exp > Date.now())) throw httpError(401, "Your session expired. Please sign in again.");
  return payload;
}

// Loads the signed-in student's account + person row. Throws 401 when the PIN changed since the token was issued.
export async function verifyStudent(req) {
  const tok = readStudentToken(req);
  const [account] = await rest(`campus_accounts?select=*&person_id=eq.${tok.pid}&limit=1`);
  if (!account || !account.pin_hash || account.token_version !== tok.tv) throw httpError(401, "Please sign in again.");
  const person = await personById(tok.pid);
  if (!person) throw httpError(401, "Your student record was not found. Please ask the office.");
  return { account, person };
}

// Balance / wallet routes: a full (PIN) session or a view-only QR session. A view-only session never passes
// verifyStudent, so requests, card freeze, PIN, scores, notices and the bot still need the PIN.
export async function verifyStudentView(req) {
  const tok = readStudentToken(req, ["student", "student-view"]);
  if (tok.t === "student") return { ...(await verifyStudent(req)), viewOnly: false };
  const person = await personById(tok.pid);
  if (!person) throw httpError(401, "Your student record was not found. Please ask the office.");
  const [account] = await rest(`campus_accounts?select=*&person_id=eq.${person.id}&limit=1`);
  return { account: account || { person_id: person.id, card_frozen: false, frozen_at: null, lang: null }, person, viewOnly: true };
}

// ---------- PIN hashing (scrypt) ----------

function hashPin(pin) {
  const salt = crypto.randomBytes(16);
  const hash = crypto.scryptSync(String(pin), salt, 32);
  return `scrypt$${salt.toString("base64url")}$${hash.toString("base64url")}`;
}

function checkPin(pin, stored) {
  const [kind, salt, hash] = String(stored || "").split("$");
  if (kind !== "scrypt" || !salt || !hash) return false;
  const want = Buffer.from(hash, "base64url");
  const got = crypto.scryptSync(String(pin), Buffer.from(salt, "base64url"), want.length);
  return crypto.timingSafeEqual(want, got);
}

const sha256 = (s) => crypto.createHash("sha256").update(String(s)).digest("hex");

function validPin(pin) {
  const p = String(pin ?? "");
  if (!/^\d{4,6}$/.test(p)) throw httpError(400, "The PIN must be 4 to 6 digits.");
  if (/^(\d)\1+$/.test(p) || "0123456789".includes(p) || "9876543210".includes(p)) {
    throw httpError(400, "Choose a PIN that is harder to guess (not 1111 or 1234).");
  }
  return p;
}

// ---------- person lookup ----------

const PERSON_COLS = "id,uid,studentid,name,age,gender,campus,s_date,e_date,totalmoney,photo";

async function personById(id) {
  const [row] = await rest(`person?select=${PERSON_COLS}&id=eq.${Number(id)}&limit=1`);
  return row || null;
}

// The current record for a student ID: not a released card (G prefix), latest course end first.
async function peopleByStudentId(studentId) {
  const sid = clean(studentId, 40);
  if (!sid) throw httpError(400, "Enter your student ID.");
  const rows = await rest(`person?select=${PERSON_COLS}&studentid=eq.${enc(sid)}&order=e_date.desc,id.desc&limit=10`);
  return rows.sort((a, b) => Number(isReleased(a)) - Number(isReleased(b)));
}
const isReleased = (p) => /^g/i.test(String(p.uid || ""));

async function accountsFor(personIds) {
  if (!personIds.length) return [];
  return rest(`campus_accounts?select=*&person_id=in.(${personIds.map(Number).join(",")})`);
}

async function patchAccount(personId, fields) {
  const [row] = await rest(`campus_accounts?person_id=eq.${Number(personId)}`, {
    method: "PATCH", body: fields, headers: { Prefer: "return=representation" },
  });
  return row;
}

async function upsertAccount(row) {
  const [saved] = await rest("campus_accounts?on_conflict=person_id", {
    method: "POST", body: row, headers: { Prefer: "resolution=merge-duplicates,return=representation" },
  });
  return saved;
}

async function guardLock(account) {
  if (account?.locked_until && Date.parse(account.locked_until) > Date.now()) {
    const mins = Math.ceil((Date.parse(account.locked_until) - Date.now()) / 60e3);
    throw httpError(429, `Too many wrong tries. Try again in ${mins} minute${mins === 1 ? "" : "s"}.`);
  }
}

async function recordFailure(account) {
  if (!account) return;
  const failed = (account.failed_count || 0) + 1;
  await patchAccount(account.person_id, failed >= MAX_FAILED
    ? { failed_count: 0, locked_until: new Date(Date.now() + LOCK_MS).toISOString() }
    : { failed_count: failed });
}

function sessionResult(person, account) {
  return { token: issueStudentToken(person.id, account.token_version), lang: account.lang };
}

// ---------- activation and login ----------

// First sign-in (or after the office reset the PIN): student ID + (card UID or office code) + new PIN.
export async function activate({ studentId, uid, code, pin }) {
  const newPin = validPin(pin);
  const people = await peopleByStudentId(studentId);
  const accounts = await accountsFor(people.map((p) => p.id));
  for (const a of accounts) await guardLock(a);

  let person = null;
  const cardUid = normalizeUid(uid);
  if (cardUid) {
    person = people.find((p) => normalizeUid(p.uid) === cardUid) || null;
    if (person && isReleased(person)) throw httpError(403, "This card was released. Use your current card or ask the office.");
  } else if (clean(code)) {
    const typed = clean(code).replace(/\s/g, "");
    if (typed === SHARED_ACTIVATION_CODE) {
      // Same code for every student, so it only sets a FIRST PIN (or one the office cleared with a reset):
      // it can never replace a PIN the student already has.
      const current = people.find((p) => !isReleased(p)) || null;
      const acc = current && accounts.find((a) => a.person_id === current.id);
      if (current && acc?.pin_hash) throw httpError(409, "This student ID already has a PIN. Sign in with it, or ask the office to reset it.");
      person = current;
    } else {
      const hash = sha256(typed);
      const hit = accounts.find((a) => a.activation_hash && a.activation_hash === hash && Date.parse(a.activation_expires) > Date.now());
      person = hit ? people.find((p) => p.id === hit.person_id) || null : null;
    }
  } else {
    throw httpError(400, "Tap your card or enter the code from the office.");
  }

  if (!person) {
    // Count the miss against the student's current account (if any) so the code cannot be guessed.
    await recordFailure(accounts.find((a) => a.person_id === people[0]?.id) || accounts[0]);
    throw httpError(401, "The student ID and card (or code) do not match. Check them or ask the office.");
  }

  const existing = accounts.find((a) => a.person_id === person.id);
  const account = await upsertAccount({
    person_id: person.id,
    pin_hash: hashPin(newPin),
    activation_hash: null,
    activation_expires: null,
    failed_count: 0,
    locked_until: null,
    token_version: (existing?.token_version || 0) + 1,
    last_login_at: new Date().toISOString(),
  });
  return sessionResult(person, account);
}

export async function login({ studentId, pin }) {
  const people = await peopleByStudentId(studentId);
  const accounts = await accountsFor(people.map((p) => p.id));
  const withPin = accounts.filter((a) => a.pin_hash);
  if (!withPin.length) throw httpError(404, "This student ID has no app account yet. Choose \"First time here\" to set a PIN.");
  for (const a of withPin) await guardLock(a);

  const account = withPin.find((a) => checkPin(String(pin ?? ""), a.pin_hash));
  if (!account) {
    await recordFailure(withPin[0]);
    throw httpError(401, "Wrong student ID or PIN.");
  }

  // Re-issued card: the office made a new person row. Move the account to the current record.
  let person = people.find((p) => p.id === account.person_id);
  const current = people.find((p) => !isReleased(p));
  let saved = account;
  if (current && person && current.id !== person.id && !accounts.some((a) => a.person_id === current.id)) {
    await rest(`campus_accounts?person_id=eq.${account.person_id}`, { method: "DELETE" });
    saved = await upsertAccount({ ...account, person_id: current.id, failed_count: 0, locked_until: null, last_login_at: new Date().toISOString() });
    person = current;
  } else {
    saved = await patchAccount(account.person_id, { failed_count: 0, locked_until: null, last_login_at: new Date().toISOString() });
  }
  return sessionResult(person, saved);
}

// Personal QR code (Office › ID CARD › QR PDF) -> signed in as that student, view-only (balance + history).
// The QR follows the person row; when the office has since re-issued the card (old row released, G prefix),
// the session moves to the student's current record. If this browser already has a full PIN session for the
// same student, that session is kept rather than downgraded.
export async function qrLogin({ token } = {}, current = null) {
  const id = personIdFromQrToken(token);
  let person = await personById(id);
  if (!person) throw httpError(404, "This student is no longer registered. Please ask the office.");
  if (isReleased(person) && clean(person.studentid)) {
    const now = (await peopleByStudentId(person.studentid)).find((p) => !isReleased(p));
    if (now) person = now;
  }
  if (current && current.person.id === person.id) return { token: current.token, lang: current.account.lang, viewOnly: false };
  const [account] = await rest(`campus_accounts?select=lang&person_id=eq.${person.id}&limit=1`);
  return { token: issueViewToken(person.id), lang: account?.lang || null, viewOnly: true };
}

// "Forgot your student ID?" on the sign-in screen: full name + first day of the course -> student ID.
// The ID alone does not sign anyone in (a PIN, card or office code is still needed). To stop someone listing
// IDs by name, both the name and the course start date must match, and each address may try a few times only.
const FIND_LIMIT = 8;
const FIND_WINDOW_MS = 15 * 60e3;
const findTries = new Map(); // ip -> [timestamps]; per server instance, which is enough to slow guessing down
const nameWords = (s) => String(s || "").toLowerCase().normalize("NFKC").split(/[^\p{L}\p{N}]+/u).filter(Boolean).sort().join(" ");

export async function findStudentId({ name, startDate }, ip = "") {
  const now = Date.now();
  const tries = (findTries.get(ip) || []).filter((t) => now - t < FIND_WINDOW_MS);
  if (tries.length >= FIND_LIMIT) throw httpError(429, "Too many tries. Wait 15 minutes or ask the SMEAG office.");
  tries.push(now); findTries.set(ip, tries);
  if (findTries.size > 5000) findTries.clear();

  const wanted = nameWords(clean(name, 120));
  const day = clean(startDate, 10);
  if (!wanted || wanted.replace(/ /g, "").length < 2) throw httpError(400, "Enter your full name.");
  if (!/^\d{4}-\d{2}-\d{2}$/.test(day)) throw httpError(400, "Enter the first day of your course.");

  const rows = await rest(`person?select=studentid,name,campus,uid,e_date&s_date=eq.${day}&studentid=not.is.null&limit=500`);
  const hits = rows.filter((p) => !isReleased(p) && p.studentid && nameWords(p.name) === wanted);
  if (!hits.length) throw httpError(404, "No student matches that name and start date. Check them, or ask the SMEAG office.");
  return { students: hits.slice(0, 3).map((p) => ({ studentId: p.studentid, campus: p.campus || "" })) };
}

export async function changePin({ account }, { oldPin, newPin }) {
  if (!checkPin(String(oldPin ?? ""), account.pin_hash)) {
    await recordFailure(account);
    throw httpError(401, "Your current PIN is wrong.");
  }
  const pin = validPin(newPin);
  const saved = await patchAccount(account.person_id, { pin_hash: hashPin(pin), token_version: account.token_version + 1, failed_count: 0 });
  return { token: issueStudentToken(account.person_id, saved.token_version) };
}

export async function setLang({ account }, { lang }) {
  if (!APP_LANGS.includes(lang)) throw httpError(400, `lang must be one of ${APP_LANGS.join(", ")}.`);
  // ja/zh/vi/ru need the wider lang check from supabase_campus_app.sql; until it is run, the phone keeps the choice.
  try { await patchAccount(account.person_id, { lang }); } catch (error) {
    if (lang === "en" || lang === "ko") throw error;
  }
  return { lang };
}

// ---------- profile, balance ----------

async function pendingFees(personId) {
  const rows = await rest(`campus_requests?select=fee&person_id=eq.${personId}&status=in.(submitted,reviewing)&charge_bank_id=is.null&fee=gt.0`);
  return round2(rows.reduce((s, r) => s + Number(r.fee), 0));
}

export async function me({ account, person, viewOnly = false }) {
  const held = await pendingFees(person.id);
  const balance = round2(person.totalmoney || 0);
  const today = phToday();
  return {
    person: {
      id: person.id,
      name: person.name,
      studentId: person.studentid,
      campus: person.campus,
      startDate: person.s_date,
      endDate: person.e_date,
      daysLeft: person.e_date ? Math.round((Date.parse(person.e_date) - Date.parse(today)) / 86400e3) : null,
      photo: person.photo || null,
    },
    wallet: { balance, held, available: round2(balance - held), cardFrozen: !!account.card_frozen, frozenAt: account.frozen_at || null },
    lang: account.lang,
    viewOnly,
  };
}

// ---------- wallet history (bank = last ~month, beforebank = older; ids share one sequence) ----------

const BANK_COLS = "id,category,subcategory,transaction_type,payment,totalmoney,quantity,remark,transaction_source,transaction_date";

function walletRow(r) {
  const inc = String(r.transaction_type).toLowerCase() === "increase";
  return {
    id: r.id,
    date: phDateTime(r.transaction_date),
    kind: inc ? "in" : "out",
    title: clean(r.subcategory || r.category, 120) || (inc ? "Top-up" : "Payment"),
    place: clean(r.category, 60),
    amount: round2((inc ? 1 : -1) * Number(r.payment || 0)),
    balanceAfter: num(r.totalmoney),
    quantity: r.quantity,
    source: r.transaction_source,
  };
}

// The wallet shows the card's whole history at once (QR and PIN sessions alike). "before" paging is kept
// only for a card with more rows than LIMIT.
const WALLET_ALL = 5000;

export async function wallet({ person }, { kind, before }) {
  const uid = normalizeUid(person.uid);
  // Only this student's rows: the card may have been used by earlier students.
  const holder = holderRowsFilter(person.studentid);
  const filters = [`uid=eq.${enc(uid)}`, ...(holder ? [holder] : [])];
  if (kind === "in") filters.push("transaction_type=eq.increase");
  if (kind === "out") filters.push("transaction_type=eq.decrease");
  if (before && /^\d+$/.test(String(before))) filters.push(`id=lt.${before}`);
  const where = filters.join("&");
  const LIMIT = WALLET_ALL;
  const [recent, older] = await Promise.all([
    rest(`bank?select=${BANK_COLS}&${where}&order=id.desc&limit=${LIMIT}`),
    rest(`beforebank?select=${BANK_COLS}&${where}&order=id.desc&limit=${LIMIT}`),
  ]);
  const seen = new Set();
  const rows = [...recent, ...older]
    .filter((r) => !seen.has(r.id) && seen.add(r.id))
    // Newest date first: some old beforebank ids are not in time order.
    .sort((a, b) => (Date.parse(b.transaction_date) - Date.parse(a.transaction_date)) || b.id - a.id)
    .slice(0, LIMIT);

  // 30-day totals (bank holds about a month).
  let summary = null;
  if (!before) {
    const from = new Date(Date.parse(`${addDays(phToday(), -29)}T00:00:00+08:00`)).toISOString();
    const month = await rest(`bank?select=transaction_type,payment&uid=eq.${enc(uid)}${holder ? `&${holder}` : ""}&transaction_date=gte.${enc(from)}&limit=5000`);
    summary = month.reduce((s, r) => {
      if (String(r.transaction_type).toLowerCase() === "increase") s.topUps = round2(s.topUps + Number(r.payment || 0));
      else s.spent = round2(s.spent + Number(r.payment || 0));
      return s;
    }, { days: 30, topUps: 0, spent: 0 });
  }
  return { rows: rows.map(walletRow), next: rows.length === LIMIT ? rows[rows.length - 1].id : null, summary };
}

export async function setFrozen({ account }, { frozen }) {
  const value = frozen === true;
  const saved = await patchAccount(account.person_id, { card_frozen: value, frozen_at: value ? new Date().toISOString() : null });
  return { cardFrozen: saved.card_frozen, frozenAt: saved.frozen_at };
}

// Store terminals (PWA POS) call this before charging a card. A frozen card cannot pay.
// If the lookup itself fails (e.g. the campus migration has not been run yet) the sale goes ahead:
// a broken freeze check must never stop every store from selling.
export async function assertCardUsable(uid) {
  const u = normalizeUid(uid);
  if (!u) return;
  let frozen = [];
  try {
    const people = await rest(`person?select=id&uid=eq.${enc(u)}&limit=5`);
    if (!people.length) return;
    frozen = await rest(`campus_accounts?select=person_id&card_frozen=is.true&person_id=in.(${people.map((p) => p.id).join(",")})&limit=1`);
  } catch (error) {
    console.warn("Card freeze check skipped:", error.message);
    return;
  }
  if (frozen.length) throw httpError(423, "This card is frozen by the student (lost card). It cannot pay. Ask the student to unfreeze it in the SMEAG app or visit the office.");
}

// ---------- notices ----------

function noticeFilter(campus) {
  const now = q(new Date().toISOString());
  const parts = [`or(expires_at.is.null,expires_at.gt.${now})`, `published_at.lte.${now}`];
  if (campus) parts.unshift(`or(campus.is.null,campus.ilike.${q(campus)})`);
  return `and=${enc(`(${parts.join(",")})`)}`;
}

export async function notices({ person }) {
  const rows = await rest(`campus_notices?select=id,campus,title_en,title_ko,body_en,body_ko,image_url,pinned,published_at&${noticeFilter(person.campus)}&order=pinned.desc,published_at.desc&limit=30`);
  return { notices: rows.map((n) => ({ ...n, published: phDateTime(n.published_at) })) };
}

// ---------- catalog ----------

async function catalogItems(kind, campus) {
  const filters = ["active=is.true"];
  if (kind) filters.push(`kind=eq.${enc(kind)}`);
  if (campus) filters.push(`or=(campus.is.null,campus.ilike.${enc(q(campus))})`);
  return rest(`campus_catalog?select=*&${filters.join("&")}&order=kind.asc,sort.asc,starts_at.asc.nullslast,id.asc&limit=200`);
}

export async function catalog({ person }, { kind }) {
  const rows = await catalogItems(kind, person.campus);
  const now = Date.now();
  return { items: rows.filter((r) => !r.starts_at || Date.parse(r.starts_at) > now).map(catalogView) };
}

const catalogView = (r) => ({
  id: r.id, kind: r.kind, title_en: r.title_en, title_ko: r.title_ko, detail_en: r.detail_en, detail_ko: r.detail_ko,
  fee: num(r.fee), feeUnit: r.fee_unit, startsAt: phDateTime(r.starts_at), capacity: r.capacity,
});

// ---------- request types (the one engine) ----------

const opt = (value, en, ko) => ({ value, en, ko });
const f = (name, kind, en, ko, extra = {}) => ({ name, kind, en, ko, required: true, ...extra });
const optional = { required: false };

// A label in every app language.
const tx = (en, ko, ja, zh, vi, ru, cn, es) => ({ en, ko, ja, zh, vi, ru, cn, es });
const peso = (n) => `₱${n.toLocaleString("en-US")}`;
// E-MAX service prices. Sending = airport drop-off, priced per person by party size (one way or round trip);
// car service = car with driver, priced per car by hours or as a south-Cebu day package.
const EMAX_SENDING_PER_PERSON = { 1: 800, 2: 600, 3: 500, 4: 400, 5: 400, 6: 400 };         // one way
const EMAX_SENDING_ROUND_PER_PERSON = { 1: 1200, 2: 1000, 3: 800, 4: 550, 5: 550, 6: 550 }; // round trip
const EMAX_CAR_MAX = 6;
// [hours, price]: the poster prices 1, 1.5 and 2 hours, then whole hours to 12, and 24 hours.
const EMAX_CAR_RATES = [[1, 390], [1.5, 580], [2, 770], [3, 1200], [4, 1600], [5, 2000], [6, 2400], [7, 2800], [8, 3200], [9, 3600], [10, 4000], [11, 4400], [12, 4800], [24, 6000]];
// South-Cebu packages, round trip only (one way is not offered).
const EMAX_SOUTH = [
  { value: "south1", price: 4800, hours: 10, label: ["Moalboal or Oslob (10 h)", "모알보알 또는 오슬롭 (10시간 기준)", "モアルボアル または オスロブ (10時間)", "墨寶 或 歐斯陸 (10小時)", "Moalboal hoặc Oslob (10 giờ)", "Моалбоал или Ослоб (10 ч)", "墨宝 或 奥斯陆 (10小时)", "Moalboal u Oslob (10 h)"] },
  { value: "south2", price: 5800, hours: 17, label: ["Moalboal + Oslob (17 h)", "모알보알 + 오슬롭 (17시간 기준)", "モアルボアル + オスロブ (17時間)", "墨寶 + 歐斯陸 (17小時)", "Moalboal + Oslob (17 giờ)", "Моалбоал + Ослоб (17 ч)", "墨宝 + 奥斯陆 (17小时)", "Moalboal + Oslob (17 h)"] },
  { value: "south2d", price: 8000, hours: 30, label: ["South 2 days 1 night (30 h)", "남부 1박 2일 (30시간 기준)", "南部 1泊2日 (30時間)", "南部 兩天一夜 (30小時)", "Miền Nam 2 ngày 1 đêm (30 giờ)", "Юг, 2 дня 1 ночь (30 ч)", "南部 两天一夜 (30小时)", "Sur 2 días 1 noche (30 h)"] },
];
// Club Filipino day package (per car).
const EMAX_CLUB = { value: "club", price: 2800, hours: 7, label: ["Club Filipino (7 h)", "클럽 필리피노 (7시간 기준)", "クラブ・フィリピーノ (7時間)", "Club Filipino (7小時)", "Club Filipino (7 giờ)", "Club Filipino (7 ч)", "Club Filipino (7小时)", "Club Filipino (7 h)"] };
const EMAX_PACKAGES = [EMAX_CLUB, ...EMAX_SOUTH];
const southOpt = ({ value, price, label }) => ({ value, ...tx(...label.map((l) => `${l} · ${peso(price)}`)) });
const EMAX_CAR_HOURS = Object.fromEntries([...EMAX_CAR_RATES.map(([h, p]) => [String(h), p]), ...EMAX_PACKAGES.map((o) => [o.value, o.price])]);
const hourOpt = ([h, price]) => {
  const whole = Math.floor(h), half = h % 1 !== 0, p = ` · ${peso(price)}`;
  return {
    value: String(h),
    ...tx(`${h} hour${h > 1 ? "s" : ""}${p}`, `${half ? `${whole}시간 30분` : `${h}시간`}${p}`, `${half ? `${whole}時間30分` : `${h}時間`}${p}`, `${h}小時${p}`,
      `${h} giờ${p}`, `${h} ч${p}`, `${h}小时${p}`, `${h} h${p}`),
  };
};
const CCLEX_NOTE = tx(
  "CCLEX (3rd bridge) toll: ₱107 per way (the amount may vary), paid directly by the passenger.",
  "CCLEX(3번째 다리) 이용 시 통행료 편도 ₱107(금액 상이할 수 있음)은 탑승자가 직접 지불합니다.",
  "CCLEX(第3の橋)を通る場合、通行料 片道₱107(金額は変わる場合があります)は乗客が直接お支払いください。",
  "行經CCLEX(第三座橋)時，單程過路費₱107(金額可能有所不同)由乘客直接支付。",
  "Đi qua CCLEX (cầu thứ 3): phí cầu đường ₱107 mỗi chiều (số tiền có thể thay đổi), hành khách tự trả trực tiếp.",
  "Проезд по CCLEX (3-й мост): сбор ₱107 в одну сторону (сумма может отличаться), оплачивает пассажир напрямую.",
  "经过CCLEX(第三座桥)时，单程过路费₱107(金额可能有所不同)由乘客直接支付。",
  "Peaje del CCLEX (3.er puente): ₱107 por trayecto (el importe puede variar), lo paga directamente el pasajero.",
);
const SOUTH_NOTE = tx(
  "South Cebu (Moalboal / Oslob): one way is not offered.",
  "남부(모알보알·오슬롭)는 1way(편도)가 제공되지 않습니다.",
  "南部(モアルボアル・オスロブ)は片道(1way)のご利用はできません。",
  "南部(墨寶・歐斯陸)不提供單程(1way)。",
  "Miền Nam (Moalboal / Oslob): không có dịch vụ một chiều.",
  "Юг Себу (Моалбоал / Ослоб): поездка в одну сторону не предоставляется.",
  "南部(墨宝・奥斯陆)不提供单程(1way)。",
  "Sur de Cebú (Moalboal / Oslob): no se ofrece solo ida.",
);
// Headings of the hours list (the client shows them as option groups).
const CITY_GROUP = tx("Cebu City & Mactan (by the hour)", "세부시티 & 막탄 (시간 단위)", "セブシティ & マクタン (時間単位)", "宿霧市 & 麥克坦 (按小時)",
  "Thành phố Cebu & Mactan (theo giờ)", "Себу-Сити и Мактан (почасово)", "宿务市 & 麦克坦 (按小时)", "Ciudad de Cebú y Mactan (por horas)");
const CLUB_GROUP = tx("Club Filipino", "클럽 필리피노", "クラブ・フィリピーノ", "Club Filipino", "Club Filipino", "Club Filipino", "Club Filipino", "Club Filipino");
const SOUTH_GROUP = tx("South Cebu tours (Moalboal · Oslob)", "남부 투어 (모알보알 · 오슬롭)", "南部ツアー (モアルボアル · オスロブ)", "南部之旅 (墨寶 · 歐斯陸)",
  "Tour miền Nam (Moalboal · Oslob)", "Туры по югу (Моалбоал · Ослоб)", "南部之旅 (墨宝 · 奥斯陆)", "Tours por el sur (Moalboal · Oslob)");
const SENDING_NOTE = tx(
  "No parking fee for one-way sending. Round trip: a parking / airport waiting fee may be added depending on the waiting time.",
  "편도 샌딩은 주차비가 없습니다. 왕복은 공항 대기 시간에 따라 주차비·대기비가 추가될 수 있습니다.",
  "片道の送りは駐車料金なし。往復は空港での待ち時間により駐車料金・待機料金が加算される場合があります。",
  "單程送機不收停車費。來回則依機場等候時間，可能加收停車費或等候費。",
  "Đưa một chiều không tính phí đỗ xe. Khứ hồi có thể tính thêm phí đỗ xe / phí chờ tùy thời gian chờ ở sân bay.",
  "Для поездки в одну сторону плата за парковку не взимается. Туда и обратно: может добавиться плата за парковку / ожидание в аэропорту.",
  "单程送机不收停车费。往返则根据机场等候时间，可能加收停车费或等候费。",
  "Sin cargo de aparcamiento para el traslado de ida. Ida y vuelta: puede añadirse aparcamiento / espera en el aeropuerto según el tiempo de espera.",
);
// How long each car-service choice keeps the car, in hours (for the drop-off time).
const EMAX_CAR_SPAN = Object.fromEntries([...EMAX_CAR_RATES.map(([h]) => [String(h), h]), ...EMAX_PACKAGES.map((o) => [o.value, o.hours])]);
// Pickup date + time plus the hours booked -> "YYYY-MM-DD HH:MM" (Philippine wall clock, no time zone maths needed).
function emaxDropTime(date, time, hours) {
  const at = new Date(Date.parse(`${date}T${time}:00Z`) + hours * 3600e3);
  return Number.isNaN(at.getTime()) ? "" : at.toISOString().slice(0, 16).replace("T", " ");
}
function emaxFee(payload) {
  const n = payload.passengers;
  if (payload.service === "sending") return ((payload.trip === "round" ? EMAX_SENDING_ROUND_PER_PERSON : EMAX_SENDING_PER_PERSON)[n] || 0) * n;
  if (payload.service === "car") return EMAX_CAR_HOURS[payload.hours] || 0;
  return 0;
}

// Housekeeping (dormitory room cleaning), like the paper sheet at the dorm office: one 30-minute slot a week.
// Students book next week's cleaning (Mon-Fri) until this week's Friday 17:00 (PH time). Each slot can be
// taken once per campus (the student picks the campus, then types the room).
const HK_SLOTS = ["08:40~09:10", "09:10~09:40", "09:40~10:10", "10:25~10:55", "10:55~11:25", "11:25~12:00", "13:00~13:30",
  "13:30~14:00", "14:00~14:30", "14:45~15:15", "15:15~15:45", "15:45~16:15", "16:25~16:55", "16:55~17:25"];
const HK_LIVE = ["submitted", "reviewing", "approved", "done"];
// Next week's Mon-Fri, and whether booking it is still open (until this Friday 17:00 PH).
export function hkWeek(nowMs = Date.now()) {
  const today = new Date(nowMs + PH_MS).toISOString().slice(0, 10);
  const monday = addDays(today, -((new Date(`${today}T00:00:00Z`).getUTCDay() + 6) % 7));
  const friday = addDays(monday, 4);
  const nextMonday = addDays(monday, 7);
  return {
    days: [0, 1, 2, 3, 4].map((i) => addDays(nextMonday, i)),
    open: nowMs < Date.parse(`${friday}T17:00:00Z`) - PH_MS,
    deadline: `${friday} 17:00`,
    reopens: nextMonday,
  };
}
const HK_RULES = [
  tx("Book next week's cleaning by Friday 5 PM. Housekeeping is only once a week.",
    "다음 주 청소는 이번 주 금요일 오후 5시까지 신청하세요. 하우스키핑은 주 1회만 가능합니다.",
    "翌週の清掃は今週金曜日の午後5時までに申し込んでください。ハウスキーピングは週1回のみです。",
    "下週的打掃請在本週五下午5點前申請。房務清潔每週僅限一次。",
    "Đăng ký dọn phòng tuần sau trước 17:00 thứ Sáu. Mỗi tuần chỉ được dọn một lần.",
    "Запишитесь на уборку следующей недели до 17:00 пятницы. Уборка — только раз в неделю.",
    "下周的打扫请在本周五下午5点前申请。客房清洁每周仅限一次。",
    "Reserva la limpieza de la próxima semana antes del viernes a las 17:00. Solo una vez por semana."),
  tx("Housekeepers wait 5 minutes only. If no one is in the room, your booking is cancelled.",
    "하우스키퍼는 5분만 기다립니다. 방에 아무도 없으면 예약이 취소됩니다.",
    "ハウスキーパーは5分しか待ちません。部屋に誰もいない場合、予約はキャンセルされます。",
    "房務人員只會等候5分鐘。房內無人時，預約將被取消。",
    "Nhân viên chỉ chờ 5 phút. Nếu không có ai trong phòng, lịch sẽ bị hủy.",
    "Горничная ждёт только 5 минут. Если в комнате никого нет, запись отменяется.",
    "客房人员只会等候5分钟。房内无人时，预约将被取消。",
    "El personal espera solo 5 minutos. Si no hay nadie en la habitación, se cancela la reserva."),
  tx("You must stay in your room during housekeeping. If you go out during the cleaning time, it will be stopped.",
    "청소 중에는 반드시 방에 있어야 합니다. 청소 시간에 외출하면 청소가 중단됩니다.",
    "清掃中は必ず部屋にいてください。清掃時間中に外出すると清掃は中止されます。",
    "打掃期間必須待在房內。若在打掃時間外出，打掃將會中止。",
    "Bạn phải ở trong phòng khi dọn. Nếu ra ngoài trong lúc dọn, việc dọn sẽ dừng lại.",
    "Во время уборки вы должны быть в комнате. Если вы уйдёте, уборка будет прекращена.",
    "打扫期间必须待在房内。若在打扫时间外出，打扫将会中止。",
    "Debes quedarte en la habitación durante la limpieza. Si sales, se detendrá."),
];
const HK_CLOSED = tx(
  "Sign-up for next week closed on Friday at 5 PM. It opens again on Monday for the week after.",
  "다음 주 신청은 금요일 오후 5시에 마감되었습니다. 월요일부터 그다음 주 신청이 열립니다.",
  "来週分の受付は金曜日午後5時で締め切りました。月曜日から再来週分の受付が始まります。",
  "下週的申請已於週五下午5點截止。週一起開放再下一週的申請。",
  "Đăng ký cho tuần sau đã đóng lúc 17:00 thứ Sáu. Thứ Hai sẽ mở đăng ký cho tuần kế tiếp.",
  "Запись на следующую неделю закрыта в пятницу в 17:00. С понедельника откроется запись на неделю после.",
  "下周的申请已于周五下午5点截止。周一起开放再下一周的申请。",
  "La reserva para la próxima semana cerró el viernes a las 17:00. El lunes se abre la de la semana siguiente.",
);
const HK_ALREADY = tx(
  "You already booked housekeeping for next week (once a week):",
  "다음 주 하우스키핑을 이미 신청했습니다 (주 1회):",
  "来週のハウスキーピングはすでに申し込み済みです(週1回):",
  "您已申請下週的房務清潔(每週一次):",
  "Bạn đã đăng ký dọn phòng tuần sau (mỗi tuần một lần):",
  "Вы уже записались на уборку на следующей неделе (раз в неделю):",
  "您已申请下周的客房清洁(每周一次):",
  "Ya reservaste la limpieza de la próxima semana (una vez por semana):",
);
const HK_CLOSED_SLOT = tx("closed", "불가", "受付不可", "不開放", "đóng", "недоступно", "不开放", "cerrado");
const HK_TAKEN = tx("booked", "예약됨", "予約済み", "已預約", "đã đặt", "занято", "已预约", "reservado");

// Activities: cash only. Nothing is taken from e-money; the student pays at Office 7.
const ACTIVITY_CASH_NOTE = tx(
  "Activities are paid in cash only (no e-money). Please pay the fee in cash at Office 7.",
  "액티비티는 현금 결제만 가능합니다 (이머니 차감 없음). 7번 오피스에 현금으로 납부해 주세요.",
  "アクティビティは現金払いのみです(Eマネー不可)。7番オフィスで現金でお支払いください。",
  "活動僅限現金付款(不從電子錢包扣款)。請到7號辦公室以現金繳費。",
  "Hoạt động chỉ thanh toán bằng tiền mặt (không trừ ví điện tử). Vui lòng nộp tiền mặt tại Văn phòng số 7.",
  "Активности оплачиваются только наличными (не с e-money). Оплатите наличными в офисе № 7.",
  "活动仅限现金付款(不从电子钱包扣款)。请到7号办公室以现金缴费。",
  "Las actividades se pagan solo en efectivo (no con e-money). Paga en efectivo en la Oficina 7.",
);
// Room change: a flat ₱500, charged on approval (staff can approve without charging it).
const ROOM_CHANGE_FEE = 500;
const ROOM_CHANGE_NOTE = tx(
  "A room change costs ₱500. It is taken from your e-money when the office approves it.",
  "방 이동은 ₱500 추가 비용이 있습니다. 오피스 승인 시 이머니에서 차감됩니다.",
  "部屋の移動は₱500かかります。オフィスが承認したときにEマネーから引き落とされます。",
  "換房需額外支付₱500，辦公室核准時從電子錢包扣款。",
  "Đổi phòng tốn ₱500, trừ từ ví điện tử khi văn phòng duyệt.",
  "Переезд в другую комнату стоит ₱500. Сумма списывается с e-money после одобрения офисом.",
  "换房需额外支付₱500，办公室批准时从电子钱包扣款。",
  "El cambio de habitación cuesta ₱500. Se cobra de tu e-money cuando la oficina lo aprueba.",
);
// Clinic: the nurse is on campus most of the day, the doctor comes around lunch at a different time each day,
// so students pick only the day (Mon-Sat) and the SMEAG nurse approves it.
const CLINIC_NOTE = tx(
  "Choose the day only (Monday to Saturday). The doctor's visiting time changes every day, so the SMEAG nurse will confirm your request.",
  "날짜만 선택하세요 (월~토). 의사 방문 시간이 매일 달라서 SMEAG 간호사가 확인 후 승인합니다.",
  "日付のみ選んでください(月〜土)。医師の来訪時間は毎日変わるため、SMEAGの看護師が確認して承認します。",
  "只需選擇日期(週一至週六)。醫生每天到訪時間不同，將由SMEAG護理師確認後核准。",
  "Chỉ chọn ngày (thứ Hai đến thứ Bảy). Giờ bác sĩ đến thay đổi mỗi ngày nên y tá SMEAG sẽ xác nhận yêu cầu.",
  "Выберите только день (с понедельника по субботу). Врач приходит каждый день в разное время, поэтому заявку подтвердит медсестра SMEAG.",
  "只需选择日期(周一至周六)。医生每天到访时间不同，将由SMEAG护士确认后批准。",
  "Elige solo el día (de lunes a sábado). La hora de visita del médico cambia cada día, así que la enfermera de SMEAG confirmará tu solicitud.",
);
// E-money settlement (type key "refund"): the remaining balance is paid out at the office on working days only,
// Mon-Fri 8:30 AM to before 5 PM.
const REFUND_NOTE = tx(
  "E-money settlement is done at the office on weekdays only (Monday to Friday, 8:30 AM - 5 PM). Not on weekends.",
  "이머니 정산은 평일(월~금) 오전 8시 30분 ~ 오후 5시 전에만 오피스에서 가능합니다. 주말은 불가합니다.",
  "Eマネーの精算は平日(月〜金)午前8時30分〜午後5時前のみオフィスで行えます。週末は不可です。",
  "電子錢包結算僅限平日(週一至週五)上午8:30至下午5點前於辦公室辦理，週末不受理。",
  "Quyết toán ví điện tử chỉ vào ngày thường (thứ Hai - thứ Sáu, 8:30 - trước 17:00) tại văn phòng. Không làm cuối tuần.",
  "Расчёт по e-money проводится в офисе только в будни (пн-пт, с 8:30 до 17:00). В выходные нельзя.",
  "电子钱包结算仅限工作日(周一至周五)上午8:30至下午5点前在办公室办理，周末不办理。",
  "La liquidación del e-money se hace en la oficina solo entre semana (lunes a viernes, 8:30 a 17:00). No los fines de semana.",
);

// Review reward: the student writes a review and sends its link; staff check it and approve with one reward.
const REVIEW_NOTE = tx(
  "Write a review of SMEAG and send its link here. After the office checks it, you get one reward: 30% off your electricity bill or one free night.",
  "SMEAG 리뷰를 작성하고 링크를 올려주세요. 오피스에서 확인 후 전기세 30% 차감 또는 1박 무료 중 하나를 드립니다.",
  "SMEAGのレビューを書いて、そのリンクを送ってください。オフィスが確認後、電気代30%割引または1泊無料のどちらかを差し上げます。",
  "請撰寫SMEAG評論並上傳連結。辦公室確認後，將提供電費折抵30%或免費住宿1晚其中一項。",
  "Hãy viết đánh giá về SMEAG và gửi đường link tại đây. Sau khi văn phòng kiểm tra, bạn nhận một ưu đãi: giảm 30% tiền điện hoặc miễn phí 1 đêm.",
  "Напишите отзыв о SMEAG и пришлите ссылку. После проверки офисом вы получите один бонус: скидку 30% на электричество или одну бесплатную ночь.",
  "请撰写SMEAG评论并上传链接。办公室确认后，将提供电费减免30%或免费住宿1晚其中一项。",
  "Escribe una reseña de SMEAG y envía el enlace aquí. Tras revisarla, la oficina te dará un beneficio: 30% de descuento en la luz o una noche gratis.",
);
const REVIEW_REWARDS = [
  { value: "electricity30", ...tx("30% off electricity bill", "전기세 30% 차감", "電気代30%割引", "電費折抵30%", "Giảm 30% tiền điện", "Скидка 30% на электричество", "电费减免30%", "30% de descuento en la luz") },
  { value: "freeNight", ...tx("One free night", "1박 무료", "1泊無料", "免費住宿1晚", "Miễn phí 1 đêm", "Одна бесплатная ночь", "免费住宿1晚", "Una noche gratis") },
];
const REVIEW_REWARD_LABEL = tx("Reward", "혜택", "特典", "優惠", "Ưu đãi", "Бонус", "优惠", "Beneficio");

// Stay-out form: weekday outings need the manager's permission in person (shown above the form).
const STAYOUT_WEEKDAY_NOTE = tx(
  "If you plan to travel or go out on weekdays, ask your manager for permission at the main office (9:00 AM - 6:00 PM only).",
  "평일에 여행·외출할 계획이면 메인 오피스에서 담당 매니저에게 허가를 받아야 합니다 (09:00~18:00만 가능).",
  "平日に旅行・外出する予定がある場合は、メインオフィスで担当マネージャーの許可を受けてください(09:00〜18:00のみ)。",
  "平日若要旅行或外出，請到主辦公室向負責經理申請許可(僅限09:00~18:00)。",
  "Nếu định đi du lịch hoặc ra ngoài vào ngày thường, hãy xin phép quản lý tại văn phòng chính (chỉ 9:00 - 18:00).",
  "Если вы планируете поездку или выход в будни, получите разрешение у своего менеджера в главном офисе (только с 9:00 до 18:00).",
  "平日如要旅行或外出，请到主办公室向负责经理申请许可(仅限09:00~18:00)。",
  "Si piensas viajar o salir entre semana, pide permiso a tu encargado en la oficina principal (solo de 9:00 a 18:00).",
);

export const REQUEST_TYPES = {
  activity: {
    group: "life", en: "Activity sign-up", ko: "액티비티 신청", catalog: "activity",
    cash: true, intro: [ACTIVITY_CASH_NOTE], // paid in cash at Office 7: never charged from e-money
    fields: [f("note", "textarea", "Anything we should know?", "전달할 내용", optional)],
  },
  room_change: {
    group: "life", en: "Room change", ko: "방 이동 신청",
    pricing: { flat: ROOM_CHANGE_FEE }, intro: [ROOM_CHANGE_NOTE],
    fields: [
      f("currentRoom", "text", "Current room", "현재 방 번호", { max: 20 }),
      f("roomType", "select", "Room type you want", "원하는 방 타입", {
        options: [opt("single", "Single", "1인실"), opt("double", "Double", "2인실"), opt("triple", "Triple", "3인실"), opt("quad", "Quad", "4인실")],
      }),
      f("moveDate", "date", "Move date", "이동 희망일", { min: "today" }),
      f("reason", "textarea", "Reason", "사유", { max: 500 }),
    ],
  },
  cleaning: {
    // Key stays "cleaning" so older room-cleaning requests keep their type.
    group: "life", ...tx("Housekeeping", "하우스키핑 신청", "ハウスキーピング申込", "房務清潔申請", "Đăng ký dọn phòng", "Уборка комнаты", "客房清洁申请", "Limpieza de habitación"),
    slots: "housekeeping", intro: HK_RULES, closedNote: HK_CLOSED, alreadyNote: HK_ALREADY,
    fields: [
      f("campus", "select", "Campus", "캠퍼스", {
        ...tx("Campus", "캠퍼스", "キャンパス", "校區", "Cơ sở", "Кампус", "校区", "Campus"), prefill: "campus",
        options: [opt("capital", "SMEAG CAPITAL", "SMEAG CAPITAL"), opt("encanto", "ENCANTO", "ENCANTO"), opt("baydream", "BAYDREAM", "BAYDREAM")],
      }),
      f("room", "text", "Room", "방 번호", { max: 10 }),
      f("date", "weekday", "Date", "날짜"),
      f("slot", "select", "Time", "시간대", {
        takenBy: ["campus", "date"], takenLabel: HK_TAKEN, closedLabel: HK_CLOSED_SLOT,
        options: HK_SLOTS.map((s) => ({ value: s, ...tx(s, s, s, s, s, s, s, s) })),
      }),
      f("note", "textarea", "Note for the cleaner", "요청 사항", optional),
    ],
  },
  clinic: {
    // days: allowed weekdays (0 = Sunday); ahead: the app lists that many days from today to pick from.
    group: "life", ...tx("Clinic", "클리닉 신청", "クリニック申込", "診所申請", "Đăng ký phòng khám", "Запись в клинику", "诊所申请", "Solicitud de clínica"),
    intro: [CLINIC_NOTE],
    fields: [
      f("date", "date", "Date", "날짜", { min: "today", days: [1, 2, 3, 4, 5, 6], ahead: 14 }),
      f("symptoms", "textarea", "Symptoms / reason", "증상 / 사유", {
        max: 500, ...tx("Symptoms / reason", "증상 / 사유", "症状 / 理由", "症狀 / 原因", "Triệu chứng / lý do", "Симптомы / причина", "症状 / 原因", "Síntomas / motivo"),
      }),
    ],
  },
  overnight: {
    // pair: this field and the next one share a row in the app.
    group: "life", ...tx("Stay-out permission", "외박 신청서", "外泊申請", "外宿申請", "Xin ngủ ngoài", "Ночёвка вне кампуса", "外宿申请", "Permiso para dormir fuera"),
    intro: [STAYOUT_WEEKDAY_NOTE],
    fields: [
      f("campus", "select", "Campus", "캠퍼스", {
        ...tx("Campus", "캠퍼스", "キャンパス", "校區", "Cơ sở", "Кампус", "校区", "Campus"), prefill: "campus", pair: true,
        options: [opt("capital", "SMEAG CAPITAL", "SMEAG CAPITAL"), opt("encanto", "ENCANTO", "ENCANTO"), opt("baydream", "BAYDREAM", "BAYDREAM")],
      }),
      f("room", "text", "Room number", "방 번호", { max: 10, ...tx("Room number", "방 번호", "部屋番号", "房號", "Số phòng", "Номер комнаты", "房号", "Número de habitación") }),
      f("passportName", "text", "Name (as on passport)", "여권 영문 이름", {
        max: 80, pair: true, ...tx("Name (as on passport)", "여권 영문 이름", "パスポートの氏名", "護照英文姓名", "Họ tên (theo hộ chiếu)", "Имя (как в паспорте)", "护照英文姓名", "Nombre (como en el pasaporte)"),
      }),
      f("nationality", "text", "Nationality", "국적", { max: 40, ...tx("Nationality", "국적", "国籍", "國籍", "Quốc tịch", "Гражданство", "国籍", "Nacionalidad") }),
      f("contactType", "select", "Contact while away", "외박 중 연락처", {
        ...tx("Contact while away", "외박 중 연락처", "外泊中の連絡先", "外宿期間聯絡方式", "Liên lạc khi vắng mặt", "Связь на время отсутствия", "外宿期间联系方式", "Contacto mientras estás fuera"), pair: true,
        options: [
          { value: "phone", ...tx("Phone number", "전화번호", "電話番号", "電話號碼", "Số điện thoại", "Номер телефона", "电话号码", "Número de teléfono") },
          opt("kakao", "KakaoTalk ID", "카카오톡 ID"), opt("wechat", "WeChat ID", "위챗 ID"), opt("whatsapp", "WhatsApp", "왓츠앱"), opt("line", "LINE ID", "라인 ID"),
          { value: "other", ...tx("Other", "기타", "その他", "其他", "Khác", "Другое", "其他", "Otro") },
        ],
      }),
      f("contact", "text", "Number / ID", "번호 / ID", { max: 60, ...tx("Number / ID", "번호 / ID", "番号 / ID", "號碼 / ID", "Số / ID", "Номер / ID", "号码 / ID", "Número / ID") }),
      f("stayNight", "select", "When are you staying out?", "외박하는 날", {
        ...tx("When are you staying out?", "외박하는 날", "外泊する日", "外宿日期", "Bạn ngủ ngoài khi nào?", "Когда вы ночуете вне кампуса?", "外宿日期", "¿Cuándo duermes fuera?"),
        options: [
          { value: "friday", ...tx("Friday night", "금요일 밤", "金曜日の夜", "週五晚上", "Tối thứ Sáu", "Пятница (ночь)", "周五晚上", "Viernes por la noche") },
          { value: "saturday", ...tx("Saturday night", "토요일 밤", "土曜日の夜", "週六晚上", "Tối thứ Bảy", "Суббота (ночь)", "周六晚上", "Sábado por la noche") },
          { value: "sunday", ...tx("Sunday night", "일요일 밤", "日曜日の夜", "週日晚上", "Tối Chủ nhật", "Воскресенье (ночь)", "周日晚上", "Domingo por la noche") },
          { value: "other", ...tx("Other", "기타", "その他", "其他", "Khác", "Другое", "其他", "Otro") },
        ],
      }),
      f("stayNightOther", "text", "Other (which night?)", "기타 (외박하는 날)", {
        max: 80, showWhen: { stayNight: "other" }, ...tx("Other (which night?)", "기타 (외박하는 날)", "その他(外泊する日)", "其他(外宿日期)", "Khác (đêm nào?)", "Другое (какая ночь?)", "其他(外宿日期)", "Otro (¿qué noche?)"),
      }),
      f("leaveDate", "date", "Leave date", "외박 시작일", { min: "today", pair: true }),
      f("leaveTime", "time", "Leave time", "시작 시간", { step: 30, ...tx("Leave time", "시작 시간", "出発時間", "出發時間", "Giờ đi", "Время ухода", "出发时间", "Hora de salida") }),
      f("returnDate", "date", "Return date", "복귀일", { min: "today", pair: true }),
      f("returnTime", "time", "Return time", "복귀 시간", { step: 30, ...tx("Return time", "복귀 시간", "帰寮時間", "返回時間", "Giờ về", "Время возвращения", "返回时间", "Hora de regreso") }),
      f("travelTo", "select", "Travel destination", "여행지", {
        ...tx("Travel destination", "여행지", "旅行先", "旅遊地點", "Điểm đến", "Куда едете", "旅游地点", "Destino"),
        options: [
          opt("cebu_city", "Cebu City", "세부 시티"), opt("mactan", "Mactan", "막탄"),
          { value: "south_tour", ...tx("South tour", "남부 투어", "南部ツアー", "南部之旅", "Tour miền Nam", "Южный тур", "南部之旅", "Tour del sur") },
          { value: "north_tour", ...tx("North tour", "북부 투어", "北部ツアー", "北部之旅", "Tour miền Bắc", "Северный тур", "北部之旅", "Tour del norte") },
          opt("bohol", "Bohol", "보홀"), opt("camotes", "Camotes", "카모테스"),
          { value: "other", ...tx("Other", "기타", "その他", "其他", "Khác", "Другое", "其他", "Otro") },
        ],
      }),
      f("travelToOther", "text", "Other destination", "기타 여행지", {
        max: 120, showWhen: { travelTo: "other" }, ...tx("Other destination", "기타 여행지", "その他の旅行先", "其他地點", "Điểm đến khác", "Другое место", "其他地点", "Otro destino"),
      }),
      f("stayPlace", "text", "Where you stay (hotel / Airbnb address)", "숙박 장소 (호텔 / 에어비앤비 주소)", {
        max: 200, ...tx("Where you stay (hotel / Airbnb address)", "숙박 장소 (호텔 / 에어비앤비 주소)", "宿泊先(ホテル / Airbnbの住所)", "住宿地點(飯店 / Airbnb地址)", "Nơi ở (địa chỉ khách sạn / Airbnb)", "Где остановитесь (адрес отеля / Airbnb)", "住宿地点(酒店 / Airbnb地址)", "Alojamiento (dirección del hotel / Airbnb)"),
      }),
      f("earlyGo", "select", "Early go permission", "조기 외출 허가", {
        ...tx("Early go permission", "조기 외출 허가", "早退許可", "提早外出許可", "Xin phép đi sớm", "Разрешение уйти раньше", "提早外出许可", "Permiso para salir antes"),
        options: [
          { value: "no", ...tx("I don't need it", "필요 없음", "必要ありません", "不需要", "Tôi không cần", "Не нужно", "不需要", "No lo necesito") },
          { value: "yes", ...tx("I need it, so I will contact the student manager", "필요함 (학생 매니저에게 연락하겠습니다)", "必要です(学生マネージャーに連絡します)", "需要(我會聯絡學生經理)", "Tôi cần, tôi sẽ liên hệ quản lý học viên", "Нужно, я свяжусь с менеджером студентов", "需要(我会联系学生经理)", "Sí, contactaré con el encargado de estudiantes") },
        ],
      }),
      f("companion", "text", "Going with (names)", "동행자", { ...optional, max: 120 }),
      f("attachment", "file", "Attach a file", "파일 첨부", { ...optional, ...tx("Attach a file", "파일 첨부", "ファイル添付", "附加檔案", "Đính kèm tệp", "Прикрепить файл", "附加文件", "Adjuntar archivo") }),
      f("note", "textarea", "Note", "메모", optional),
    ],
  },
  arrival: {
    group: "entrance", en: "Airport pickup", ko: "공항 픽업", catalog: "pickup", ride: true,
    fields: [
      f("date", "date", "Arrival date", "도착 날짜", { min: "today" }),
      f("time", "time", "Landing time", "도착 시간"),
      f("flight", "text", "Flight number", "항공편", { max: 20 }),
      f("passengers", "number", "Passengers", "인원", { min: 1, max: 10, prefillValue: 1 }),
      f("luggage", "number", "Bags", "짐 개수", { min: 0, max: 20, prefillValue: 1 }),
      f("phone", "tel", "Your phone (WhatsApp / Viber)", "내 연락처 (WhatsApp / Viber)", { ...optional, max: 30 }),
      f("note", "textarea", "Note", "메모", optional),
    ],
  },
  graduation: {
    group: "departure", en: "Graduation check", ko: "졸업 확인", once: true,
    fields: [
      f("endDate", "date", "Last class day", "마지막 수업일", { prefill: "endDate" }),
      f("note", "textarea", "Certificate name or other notes", "수료증 이름 등 메모", optional),
    ],
  },
  checkout: {
    // hold: the office can HOLD it when the date is past the student's checkout deadline (staffHold / answerHold).
    group: "departure", en: "Checkout time", ko: "퇴실 시간 신청", once: true, needs: "graduation", hold: true,
    fields: [
      f("date", "date", "Checkout date", "퇴실 날짜", { min: "today", prefill: "endDate" }),
      f("time", "time", "Checkout time", "퇴실 시간"),
      f("flight", "text", "Flight number", "항공편", { ...optional, max: 20 }),
      f("note", "textarea", "Note", "메모", optional),
    ],
  },
  // E-MAX service (was "Airport pickup"; the key stays "pickup" so older requests keep their type).
  // showWhen: the field is only asked (and only validated) when another field has that value.
  pickup: {
    group: "departure", en: "E-MAX service", ko: "E-MAX 서비스", ride: true,
    pricing: { sendingPerPerson: EMAX_SENDING_PER_PERSON, sendingRoundPerPerson: EMAX_SENDING_ROUND_PER_PERSON, carHours: EMAX_CAR_HOURS, carSpan: EMAX_CAR_SPAN },
    fields: [
      f("service", "select", "Service", "서비스", {
        cards: true,
        options: [
          { ...opt("sending", "SENDING", "SENDING"), note: [SENDING_NOTE, CCLEX_NOTE],
            detail: tx("To the airport · one way or round trip · max 6 persons", "공항 샌딩 · 편도/왕복 · 최대 6명", "空港への送り · 片道/往復 · 最大6名", "送機 · 單程/來回 · 最多6人",
              "Ra sân bay · một chiều/khứ hồi · tối đa 6 người", "В аэропорт · в одну сторону / туда и обратно · до 6 человек", "送机 · 单程/往返 · 最多6人", "Al aeropuerto · ida o ida y vuelta · máx. 6 personas") },
          { ...opt("car", "CAR SERVICE", "CAR SERVICE"), note: [SOUTH_NOTE, CCLEX_NOTE],
            detail: tx("Car with driver · Cebu City & Mactan by the hour, Club Filipino, or a south-Cebu tour · max 6 persons", "기사 포함 차량 · 세부시티&막탄 시간 단위, 클럽 필리피노 또는 남부 투어 · 최대 6명", "ドライバー付き車両・時間単位 · 最大6名", "含司機的包車，按小時計 · 最多6人",
              "Xe có tài xế, theo giờ · tối đa 6 người", "Машина с водителем, почасово · до 6 человек", "含司机的包车，按小时计 · 最多6人", "Coche con conductor, por horas · máx. 6 personas") },
        ],
      }),
      f("trip", "select", "Trip", "편도/왕복", {
        showWhen: { service: "sending" }, prefillValue: "oneway",
        options: [
          { value: "oneway", ...tx("One way", "편도", "片道", "單程", "Một chiều", "В одну сторону", "单程", "Solo ida") },
          { value: "round", ...tx("Round trip", "왕복", "往復", "來回", "Khứ hồi", "Туда и обратно", "往返", "Ida y vuelta") },
        ],
      }),
      f("hours", "select", "Hours", "이용 시간", { showWhen: { service: "car" }, options: [
        ...EMAX_CAR_RATES.map((r) => ({ ...hourOpt(r), group: CITY_GROUP })),
        { ...southOpt(EMAX_CLUB), group: CLUB_GROUP },
        ...EMAX_SOUTH.map((o) => ({ ...southOpt(o), group: SOUTH_GROUP })),
      ] }),
      f("date", "date", "Pickup date", "픽업 날짜", { min: "today" }),
      f("time", "time", "Pickup time", "픽업 시간", { step: 30 }),
      // Worked out from pickup date + time + hours; shown to the student and saved for staff.
      f("dropTime", "endtime", "Drop-off time", "드랍 시간", { showWhen: { service: "car" } }),
      f("place", "select", "Pickup place", "픽업 장소", {
        options: [opt("capital", "SMEAG CAPITAL", "SMEAG CAPITAL"), opt("encanto", "ENCANTO", "ENCANTO"), opt("baydream", "BAYDREAM", "BAYDREAM")],
      }),
      f("flight", "text", "Flight number", "항공편", { max: 20, showWhen: { service: "sending" } }),
      f("dropoff", "select", "Drop-off place", "드랍 장소", {
        showWhen: { service: "car" },
        options: [opt("capital", "SMEAG CAPITAL", "SMEAG CAPITAL"), opt("encanto", "ENCANTO", "ENCANTO"), opt("baydream", "BAYDREAM", "BAYDREAM"),
          { value: "other", ...tx("Other", "기타", "その他", "其他", "Khác", "Другое", "其他", "Otro") }],
      }),
      f("dropoffOther", "text", "Other drop-off place", "기타 드랍 장소", { max: 120, showWhen: { service: "car", dropoff: "other" } }),
      f("passengers", "number", "Passengers", "인원", { min: 1, max: EMAX_CAR_MAX, prefillValue: 1 }),
      f("luggage", "number", "Bags", "짐 개수", { min: 0, max: 20, prefillValue: 1 }),
      f("phone", "tel", "Your phone (WhatsApp / Viber)", "내 연락처 (WhatsApp / Viber)", { ...optional, max: 30 }),
      f("companionNames", "textarea", "Companion names", "동행인 이름", { ...optional, max: 300 }),
      f("note", "textarea", "Note", "메모", optional),
    ],
  },
  refund: {
    // Key stays "refund" so older requests keep their type.
    group: "departure", ...tx("E-money settlement", "이머니 정산", "Eマネー精算", "電子錢包結算", "Quyết toán ví điện tử", "Расчёт по e-money", "电子钱包结算", "Liquidación de e-money"),
    once: true, intro: [REFUND_NOTE],
    fields: [
      f("date", "date", "Settlement date", "정산 희망일", { ...tx("Settlement date", "정산 희망일", "精算希望日", "結算日期", "Ngày quyết toán", "Дата расчёта", "结算日期", "Fecha de liquidación"), min: "today", prefill: "endDate", days: [1, 2, 3, 4, 5], ahead: 60, pair: true }),
      f("time", "time", "Time", "시간", { step: 30, from: "08:30", until: "16:30", ...tx("Time", "시간", "時間", "時間", "Giờ", "Время", "时间", "Hora") }),
      f("note", "textarea", "Note", "메모", optional),
    ],
  },
  review: {
    // rewards: staff pick one when approving (staffDecide); it is saved as payload.reward.
    group: "departure", ...tx("Review reward", "리뷰 확인", "レビュー特典", "評論優惠", "Ưu đãi đánh giá", "Бонус за отзыв", "评论优惠", "Beneficio por reseña"),
    once: true, intro: [REVIEW_NOTE], rewards: REVIEW_REWARDS, rewardLabel: REVIEW_REWARD_LABEL,
    fields: [
      f("platform", "select", "Where did you post it?", "작성한 곳", {
        ...tx("Where did you post it?", "작성한 곳", "投稿先", "發布平台", "Bạn đăng ở đâu?", "Где вы опубликовали?", "发布平台", "¿Dónde la publicaste?"),
        options: [opt("google", "Google", "구글"),
          { value: "xiaohongshu", ...tx("Xiaohongshu (RED)", "샤오홍슈", "小紅書", "小紅書", "Xiaohongshu", "Сяохуншу", "小红书", "Xiaohongshu") },
          { value: "douyin", ...tx("Douyin", "도우인", "抖音", "抖音", "Douyin", "Douyin", "抖音", "Douyin") }],
      }),
      f("link", "url", "Review link", "리뷰 링크", { max: 500, ...tx("Review link", "리뷰 링크", "レビューのリンク", "評論連結", "Link đánh giá", "Ссылка на отзыв", "评论链接", "Enlace de la reseña") }),
      f("screenshot", "file", "Screenshot", "캡처 화면", { ...optional, ...tx("Screenshot", "캡처 화면", "スクリーンショット", "截圖", "Ảnh chụp màn hình", "Скриншот", "截图", "Captura de pantalla") }),
      f("note", "textarea", "Note", "메모", optional),
    ],
  },
  course_change: {
    group: "academic", en: "Course change & payment", ko: "교육과정 변경·결제", catalog: "course",
    fields: [
      f("startDate", "date", "Start date", "변경 시작일", { min: "today" }),
      f("weeks", "number", "Weeks", "기간(주)", { min: 1, max: 24, prefillValue: 1, onlyWhenUnit: "week" }),
      f("reason", "textarea", "Reason", "사유", { max: 500 }),
    ],
  },
};

export function config() {
  return withExtraLanguages({
    groups: [
      { key: "life", en: "Campus life", ko: "생활" },
      { key: "entrance", en: "Entrance", ko: "입국" },
      { key: "departure", en: "Departure", ko: "퇴실" },
      { key: "academic", en: "Academics", ko: "학업" },
    ],
    types: Object.entries(REQUEST_TYPES).map(([key, t]) => ({ key, ...t })),
    statuses: {
      submitted: { en: "Sent", ko: "접수" }, reviewing: { en: "Reviewing", ko: "검토중" }, approved: { en: "Approved", ko: "승인" },
      rejected: { en: "Rejected", ko: "반려" }, cancelled: { en: "Cancelled", ko: "취소" }, done: { en: "Done", ko: "완료" },
    },
  });
}

function validatePayload(type, input, ctx) {
  const def = REQUEST_TYPES[type];
  const out = {};
  const today = phToday();
  for (const field of def.fields) {
    if (field.onlyWhenUnit && ctx.item?.fee_unit !== field.onlyWhenUnit) continue;
    if (field.showWhen && Object.entries(field.showWhen).some(([k, want]) => out[k] !== want)) continue;
    if (field.kind === "endtime") continue; // filled in below, never taken from the student
    const raw = input?.[field.name];
    const empty = raw === undefined || raw === null || String(raw).trim() === "";
    if (empty) {
      if (field.required) throw httpError(400, `${field.en} is required.`);
      continue;
    }
    let v;
    switch (field.kind) {
      case "date":
        v = String(raw);
        if (!isDay(v)) throw httpError(400, `${field.en} must be a real date.`);
        if (field.min === "today" && v < today) throw httpError(400, `${field.en} cannot be in the past.`);
        if (v > addDays(today, field.ahead || 400)) throw httpError(400, `${field.en} is too far ahead.`);
        if (field.days && !field.days.includes(new Date(`${v}T00:00:00Z`).getUTCDay())) {
          throw httpError(400, `${field.en}: choose ${field.days.length === 5 ? "a weekday (Monday to Friday)" : "Monday to Saturday"}.`);
        }
        break;
      case "time":
        v = String(raw);
        if (!/^([01]\d|2[0-3]):[0-5]\d$/.test(v)) throw httpError(400, `${field.en} must be a time like 14:30.`);
        if (field.step && Number(v.slice(3)) % field.step) throw httpError(400, `${field.en} must be on the ${field.step}-minute mark.`);
        if ((field.from && v < field.from) || (field.until && v > field.until)) throw httpError(400, `${field.en} must be from ${field.from} to ${field.until}.`);
        break;
      case "number":
        v = Number(raw);
        if (!Number.isInteger(v) || v < (field.min ?? 0) || v > (field.max ?? 1000)) {
          throw httpError(400, `${field.en} must be a whole number from ${field.min ?? 0} to ${field.max ?? 1000}.`);
        }
        break;
      case "select":
        v = String(raw);
        if (!field.options.some((o) => o.value === v)) throw httpError(400, `Choose a valid ${field.en.toLowerCase()}.`);
        break;
      case "file":
        // A file this student uploaded first (POST /api/campus/upload); the payload keeps its storage path.
        v = String(raw);
        if (!ctx.person || !new RegExp(`^${ctx.person.id}/[A-Za-z0-9_-]+\\.(jpg|png|webp|pdf)$`).test(v)) throw httpError(400, "Attach the file again.");
        break;
      case "weekday": {
        // One of next week's Mon-Fri (see hkWeek).
        v = String(raw);
        if (!(ctx.week || hkWeek()).days.includes(v)) throw httpError(400, `${field.en} must be a day of next week (Monday to Friday).`);
        break;
      }
      case "url":
        v = clean(raw, field.max || 500);
        if (!/^https?:\/\/[^\s/]+\.[^\s]+$/i.test(v)) throw httpError(400, `${field.en} must be a web link (https://...).`);
        break;
      case "tel":
        v = clean(raw, field.max || 30);
        if (!/^[+\d][\d\s()-]{5,}$/.test(v)) throw httpError(400, `${field.en} does not look like a phone number.`);
        break;
      default:
        v = clean(raw, field.max || (field.kind === "textarea" ? 1000 : 200));
    }
    out[field.name] = v;
  }
  // Cross-field rules.
  if (type === "pickup" && out.service === "car") out.dropTime = emaxDropTime(out.date, out.time, EMAX_CAR_SPAN[out.hours]);
  if (type === "overnight" && `${out.returnDate} ${out.returnTime || ""}` <= `${out.leaveDate} ${out.leaveTime || ""}`) {
    throw httpError(400, "The return must be after the leave date and time.");
  }
  if (type === "overnight" && out.contactType === "phone" && !/^[+\d][\d\s()-]{5,}$/.test(out.contact)) throw httpError(400, "The phone number does not look right.");
  return out;
}

function feeFor(type, item, payload) {
  if (type === "pickup") return emaxFee(payload);
  const flat = REQUEST_TYPES[type]?.pricing?.flat;
  if (flat != null) return flat;
  if (!item) return 0;
  const fee = Number(item.fee || 0);
  if (item.fee_unit === "week" && payload.weeks) return round2(fee * payload.weeks);
  return round2(fee);
}

async function myRequests(personId, limit = 100) {
  return rest(`campus_requests?select=*&person_id=eq.${personId}&order=created_at.desc&limit=${limit}`);
}

export async function submitRequest({ person }, { type, catalogId, payload, clientKey }) {
  const def = REQUEST_TYPES[type];
  if (!def) throw httpError(400, "Unknown request type.");
  const key = clean(clientKey, 80);
  if (!/^[A-Za-z0-9_-]{8,80}$/.test(key)) throw httpError(400, "clientKey is missing.");

  let item = null;
  if (def.catalog) {
    if (!/^\d+$/.test(String(catalogId ?? ""))) throw httpError(400, "Choose an option first.");
    [item] = await rest(`campus_catalog?select=*&id=eq.${catalogId}&kind=eq.${def.catalog}&active=is.true&limit=1`);
    if (!item || (item.campus && campusKey(item.campus) !== campusKey(person.campus))) throw httpError(404, "That option is not available.");
    if (item.starts_at && Date.parse(item.starts_at) <= Date.now()) throw httpError(409, "This activity has already started.");
  }
  const week = type === "cleaning" ? hkWeek() : null;
  if (week && !week.open) throw httpError(409, "Housekeeping sign-up for next week closed on Friday at 5 PM. It opens again on Monday.");
  const data = validatePayload(type, payload, { item, week, person });

  const mine = await myRequests(person.id);
  const live = (t) => mine.filter((r) => r.type === t && ["submitted", "reviewing", "approved", "done"].includes(r.status));
  if (def.once && live(type).length && !mine.some((r) => r.client_key === key)) {
    throw httpError(409, `You already have a ${def.en.toLowerCase()} request. Cancel it first to send a new one.`);
  }
  if (def.needs && !mine.some((r) => r.type === def.needs && ["approved", "done"].includes(r.status))) {
    throw httpError(409, `First the office has to approve your ${REQUEST_TYPES[def.needs].en.toLowerCase()} request.`);
  }
  if (type === "activity") {
    if (mine.some((r) => r.catalog_id === item.id && ["submitted", "reviewing", "approved", "done"].includes(r.status) && r.client_key !== key)) {
      throw httpError(409, "You already signed up for this activity.");
    }
    if (item.capacity) {
      const taken = await rest(`campus_requests?select=id&catalog_id=eq.${item.id}&status=in.(submitted,reviewing,approved,done)&limit=${item.capacity + 1}`);
      if (taken.length >= item.capacity) throw httpError(409, "This activity is full.");
    }
  }
  if (type === "cleaning") {
    if (live("cleaning").some((r) => week.days.includes(r.payload?.date) && r.client_key !== key)) {
      throw httpError(409, "You already booked housekeeping for next week. It is once a week.");
    }
    if ((await hkClosed(week.days)).has(hkKey(data))) throw httpError(409, HK_SLOT_CLOSED);
    if ((await hkTaken(week.days)).has(hkKey(data))) throw httpError(409, HK_SLOT_TAKEN);
  }
  if (type === "overnight") {
    const access = await rest(`student_access?select=perm_prohibited&student_uid=eq.${enc(String(person.uid || "").toUpperCase())}&limit=1`);
    if (access[0] && Number(access[0].perm_prohibited) === 1) {
      throw httpError(403, "Overnight leave is not allowed on your account right now. Please talk to the dormitory office.");
    }
  }
  if (item) {
    data.item = { id: item.id, title_en: item.title_en, title_ko: item.title_ko, fee: num(item.fee), feeUnit: item.fee_unit, startsAt: phDateTime(item.starts_at) };
  }

  let fee = feeFor(type, item, data);
  if (def.cash) { if (fee > 0) data.cashFee = fee; fee = 0; } // cash at the office: no e-money hold or charge
  const row = await rest("rpc/campus_submit_request", {
    method: "POST",
    body: { p_person_id: person.id, p_type: type, p_catalog_id: item?.id ?? null, p_payload: data, p_fee: fee, p_client_key: key },
  }).catch((e) => {
    // Two students sending the same slot at once: the unique index campus_requests_hk_slot lets only one in.
    if (type === "cleaning" && /duplicate key|campus_requests_hk_slot/.test(e.message)) throw httpError(409, HK_SLOT_TAKEN);
    throw e;
  });
  return { request: requestView(row) };
}

const HK_SLOT_TAKEN = "Someone already booked that time. Please choose another time.";
const hkKey = (p) => `${p.campus}|${p.date}|${p.slot}`;
// Slots already booked on these days, as "campus|date|slot" keys (never who booked them).
async function hkTaken(days) {
  return new Set((await hkBooked(days)).map(hkKey));
}
async function hkBooked(days) {
  const rows = await rest(`campus_requests?select=payload&type=eq.cleaning&status=in.(${HK_LIVE.join(",")})&payload->>date=in.(${days.join(",")})&limit=5000`);
  return rows.map((r) => r.payload || {}).filter((p) => p.campus && p.slot);
}

const HK_SLOT_CLOSED = "Housekeeping is not available at that time (holiday). Please choose another time.";
const HK_DORMS = ["capital", "encanto", "baydream"];
// Times the office closed (campus_hk_closed), as "dorm|date|slot" keys. A slot is closed when it overlaps
// the closed time; a row without times closes the whole day, a row without a dorm closes every dorm.
export function hkClosedKeys(rows) {
  const keys = new Set();
  for (const r of rows) {
    for (const dorm of r.dorm ? [r.dorm] : HK_DORMS) {
      for (const slot of HK_SLOTS) {
        const [start, end] = slot.split("~");
        if (!r.time_from || (start < r.time_until && end > r.time_from)) keys.add(`${dorm}|${r.day}|${slot}`);
      }
    }
  }
  return keys;
}
// Campus Office › Housekeeping schedule: one dorm's week (Mon-Fri) like the paper sheet at the dorm office:
// each slot shows the room and the student's name; closed times show the office's note (e.g. HOLIDAY).
// Staff of a campus see their own dorm(s); BAYDREAM counts as Capital. Admin sees every dorm.
export async function staffHkSchedule(campuses, { week, dorm } = {}) {
  const allowed = campuses ? HK_DORMS.filter((d) => campuses.includes(d === "baydream" ? "CAPITAL" : campusKey(d))) : HK_DORMS;
  if (!allowed.length) throw httpError(403, "This account has no dorm for housekeeping.");
  const pickDorm = allowed.includes(dorm) ? dorm : allowed[0];
  let monday = hkWeek().days[0];
  if (isDay(week)) monday = addDays(week, -((new Date(`${week}T00:00:00Z`).getUTCDay() + 6) % 7));
  const days = [0, 1, 2, 3, 4].map((i) => addDays(monday, i));
  const rows = await rest(`campus_requests?select=id,status,name,studentid,payload&type=eq.cleaning&status=in.(${HK_LIVE.join(",")})&payload->>date=in.(${days.join(",")})&payload->>campus=eq.${pickDorm}&order=created_at.asc&limit=1000`);
  const bookings = rows.map((r) => ({ id: r.id, date: r.payload?.date, slot: r.payload?.slot, room: clean(r.payload?.room, 10), name: r.name, studentId: r.studentid, status: r.status }))
    .filter((b) => days.includes(b.date) && HK_SLOTS.includes(b.slot));
  let closedRows = [];
  try {
    closedRows = await rest(`campus_hk_closed?select=dorm,day,time_from,time_until,note&day=in.(${days.join(",")})&limit=1000`);
  } catch (err) {
    console.warn("campus_hk_closed lookup failed:", err.message);
  }
  const closed = [];
  for (const r of closedRows.filter((x) => !x.dorm || x.dorm === pickDorm)) {
    for (const key of hkClosedKeys([{ ...r, dorm: pickDorm }])) {
      const [, date, slot] = key.split("|");
      if (!closed.some((c) => c.date === date && c.slot === slot)) closed.push({ date, slot, note: clean(r.note, 60) });
    }
  }
  return { dorm: pickDorm, dorms: allowed, days, slots: HK_SLOTS, bookings, closed };
}

async function hkClosed(days) {
  // Until the campus_hk_closed migration is run, behave as if nothing is closed (housekeeping keeps working).
  try {
    return hkClosedKeys(await rest(`campus_hk_closed?select=dorm,day,time_from,time_until&day=in.(${days.join(",")})&limit=1000`));
  } catch (err) {
    console.warn("campus_hk_closed lookup failed:", err.message);
    return new Set();
  }
}

// GET /api/campus/housekeeping: next week's days, whether booking is open, the slots already taken
// and the slots the office closed. rooms: the room number of each taken slot (for the week table in the
// app); never the student's name.
export async function housekeeping() {
  const week = hkWeek();
  const [booked, closed] = await Promise.all([hkBooked(week.days), hkClosed(week.days)]);
  const rooms = {};
  for (const p of booked) rooms[hkKey(p)] = clean(p.room, 10);
  return { ...week, taken: Object.keys(rooms), rooms, closed: [...closed] };
}

// ---------- file attachments (private Supabase Storage bucket; staff open them through signed links) ----------

const FILE_BUCKET = "campus-files";
const FILE_TYPES = { "image/jpeg": "jpg", "image/png": "png", "image/webp": "webp", "application/pdf": "pdf" };
const storageBase = () => `${String(process.env.SUPABASE_URL || "").replace(/\/+$/, "")}/storage/v1`;
function storage(path, { method = "GET", body, headers = {} } = {}) {
  const key = process.env.SUPABASE_SERVICE_KEY;
  return fetch(`${storageBase()}/${path}`, { method, headers: { apikey: key, authorization: `Bearer ${key}`, ...headers }, body });
}
let fileBucketReady = false;
async function ensureFileBucket() {
  if (fileBucketReady) return;
  if ((await storage(`bucket/${FILE_BUCKET}`)).status !== 200) {
    const res = await storage("bucket", {
      method: "POST", headers: { "content-type": "application/json" },
      body: JSON.stringify({ id: FILE_BUCKET, name: FILE_BUCKET, public: false, file_size_limit: 4 * 1024 * 1024 }),
    });
    const text = await res.text();
    if (!res.ok && !/already exists/i.test(text)) throw httpError(500, `Cannot create the file storage: ${text}`);
  }
  fileBucketReady = true;
}

// POST /api/campus/upload { dataUrl } -> { file: "<personId>/<name>.<ext>" } (image or PDF, max 3 MB)
export async function uploadFile({ person }, { dataUrl }) {
  const m = /^data:([a-z]+\/[a-z+.-]+);base64,([A-Za-z0-9+/=]+)$/.exec(String(dataUrl || ""));
  const ext = m && FILE_TYPES[m[1]];
  if (!ext) throw httpError(400, "Attach a photo (JPG, PNG, WebP) or a PDF.");
  const bytes = Buffer.from(m[2], "base64");
  if (bytes.length > 3 * 1024 * 1024) throw httpError(400, "The file is too large (max 3 MB).");
  const file = `${person.id}/${new Date(Date.now() + PH_MS).toISOString().replace(/\D/g, "").slice(0, 14)}_${crypto.randomBytes(4).toString("hex")}.${ext}`;
  await ensureFileBucket();
  const res = await storage(`object/${FILE_BUCKET}/${file}`, { method: "POST", headers: { "content-type": m[1] }, body: bytes });
  if (!res.ok) throw httpError(500, `Upload failed: ${await res.text()}`);
  return { file };
}

// Staff: a 10-minute link to a request's attachment (only for requests of their own campus).
export async function staffFileLink(campuses, requestId, field, types = null) {
  const [r] = await rest(`campus_requests?select=campus,type,payload&id=eq.${Number(requestId)}&limit=1`);
  if (!r) throw httpError(404, "Request not found.");
  assertStaffCampus(campuses, r.campus);
  assertStaffType(types, r.type);
  const file = r.payload?.[field];
  if (!file || !/^\d+\/[A-Za-z0-9_-]+\.(jpg|png|webp|pdf)$/.test(file)) throw httpError(404, "This request has no file.");
  const res = await storage(`object/sign/${FILE_BUCKET}/${file}`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ expiresIn: 600 }) });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.signedURL) throw httpError(500, "Cannot open the file.");
  return { url: `${storageBase()}${data.signedURL}` };
}

function requestView(r) {
  return {
    id: r.id, type: r.type, status: r.status, fee: num(r.fee), charged: r.charge_bank_id != null,
    payload: r.payload, staffNote: r.staff_note, created: phDateTime(r.created_at), updated: phDateTime(r.updated_at),
    handled: phDateTime(r.handled_at),
  };
}

export async function listRequests({ person }) {
  const rows = await myRequests(person.id, 200);
  const rides = await ridesFor(rows);
  return { requests: rows.map((r) => withRide(requestView(r), rides.get(r.id), false)) };
}

export async function cancelRequest({ person }, id) {
  const row = await rest("rpc/campus_cancel_request", { method: "POST", body: { p_id: Number(id), p_person_id: person.id } });
  if (isRideType(row.type)) await clearRidePositions(row.id);
  return { request: requestView(row) };
}

// Checkout HOLD, student side: "accept" = stay until the date asked for and pay the extra amount (taken from
// e-money when the office approves); "original" = check out by the deadline instead, with no extra amount.
export async function answerHold({ person }, id, body) {
  const choice = body?.choice;
  if (!["accept", "original"].includes(choice)) throw httpError(400, "Choose an answer.");
  const [r] = await rest(`campus_requests?select=*&id=eq.${Number(id)}&person_id=eq.${person.id}&limit=1`);
  if (!r) throw httpError(404, "Request not found.");
  const hold = r.payload?.hold;
  if (r.status !== "reviewing" || !hold || hold.choice || r.charge_bank_id != null) throw httpError(409, "This request can no longer be changed.");
  const payload = { ...r.payload, hold: { ...hold, choice, choiceAt: new Date().toISOString() } };
  const patch = { payload, updated_at: new Date().toISOString() };
  if (choice === "original") {
    payload.date = hold.until;
    if (hold.untilTime) payload.time = hold.untilTime;
    patch.fee = 0;
  }
  const rows = await rest(`campus_requests?id=eq.${Number(id)}&person_id=eq.${person.id}&status=eq.reviewing&charge_bank_id=is.null`, {
    method: "PATCH", body: patch, headers: { Prefer: "return=representation" },
  });
  if (!rows.length) throw httpError(409, "This request changed just now. Refresh and try again.");
  return { request: requestView(rows[0]) };
}

// ---------- airport rides (pickup / drop-off): driver + live map ----------
// Office assigns a driver (name, phone) to a pickup or drop-off request. The student (in the app) and the driver
// (through a private link, no login) then see each other's position on one map and either side can pin the
// meeting place. Positions are shared only while the request is approved, and cleared when it is closed.
// Table: migrations/supabase_campus_rides.sql.

const RIDE_POS_TTL_MS = 3 * 3600e3; // a position older than this is not shown

const isRideType = (type) => !!REQUEST_TYPES[type]?.ride;

async function ridesFor(rows) {
  const ids = rows.filter((r) => isRideType(r.type)).map((r) => r.id);
  if (!ids.length) return new Map();
  try {
    const rides = await rest(`campus_rides?select=*&request_id=in.(${ids.join(",")})`);
    return new Map(rides.map((x) => [Number(x.request_id), x]));
  } catch (error) {
    console.warn("campus_rides lookup skipped:", error.message); // migration not run yet
    return new Map();
  }
}

function withRide(view, ride, forStaff) {
  if (!ride) return view;
  const out = { ...view, ride: { driverName: ride.driver_name, driverPhone: ride.driver_phone, vehicle: ride.vehicle, meetLabel: ride.meet_label, hasMeet: ride.meet_lat != null } };
  if (forStaff) out.ride.driverPath = driverPath(ride);
  return out;
}

const driverPath = (ride) => `/campus/ride.html#d=${ride.request_id}.${ride.driver_key}`;

function posView(lat, lng, acc, at) {
  if (lat == null || lng == null || !at) return null;
  const age = Date.now() - Date.parse(at);
  if (!(age < RIDE_POS_TTL_MS)) return null;
  return { lat: Number(lat), lng: Number(lng), acc: acc == null ? null : Number(acc), at: phDateTime(at), agoSec: Math.max(0, Math.round(age / 1000)) };
}

function rideState(req, ride) {
  const live = req.status === "approved";
  const p = req.payload || {};
  return {
    requestId: req.id, type: req.type, status: req.status, live,
    title: { en: REQUEST_TYPES[req.type].en, ko: REQUEST_TYPES[req.type].ko },
    trip: { date: p.date, time: p.time, flight: p.flight, passengers: p.passengers, luggage: p.luggage, note: p.note, route: p.item?.title_en || null },
    student: { name: req.name, phone: p.phone || null },
    driver: { name: ride.driver_name, phone: ride.driver_phone, vehicle: ride.vehicle },
    positions: live ? {
      student: posView(ride.student_lat, ride.student_lng, ride.student_acc, ride.student_at),
      driver: posView(ride.driver_lat, ride.driver_lng, ride.driver_acc, ride.driver_at),
    } : { student: null, driver: null },
    meet: ride.meet_lat == null ? null : { lat: Number(ride.meet_lat), lng: Number(ride.meet_lng), label: ride.meet_label, by: ride.meet_by, at: phDateTime(ride.meet_at) },
  };
}

function readPos(pos) {
  const lat = Number(pos?.lat), lng = Number(pos?.lng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) throw httpError(400, "That location is not valid.");
  const acc = Number(pos?.acc);
  return { lat: Math.round(lat * 1e6) / 1e6, lng: Math.round(lng * 1e6) / 1e6, acc: Number.isFinite(acc) && acc >= 0 ? Math.min(Math.round(acc), 100000) : null };
}

// One call does it all: optional position update and/or meeting pin, then returns the current state.
async function rideUpdate(req, ride, side, { pos, meet }) {
  const patch = {};
  const now = new Date().toISOString();
  if (pos) {
    if (req.status !== "approved") throw httpError(409, "Location sharing starts once the office approves this request.");
    const v = readPos(pos);
    Object.assign(patch, { [`${side}_lat`]: v.lat, [`${side}_lng`]: v.lng, [`${side}_acc`]: v.acc, [`${side}_at`]: now });
  }
  if (meet) {
    if (["rejected", "cancelled", "done"].includes(req.status)) throw httpError(409, "This request is closed.");
    if (meet.clear) Object.assign(patch, { meet_lat: null, meet_lng: null, meet_label: null, meet_by: side, meet_at: now });
    else {
      const v = readPos(meet);
      Object.assign(patch, { meet_lat: v.lat, meet_lng: v.lng, meet_label: clean(meet.label, 120) || null, meet_by: side, meet_at: now });
    }
  }
  if (Object.keys(patch).length) {
    patch.updated_at = now;
    [ride] = await rest(`campus_rides?request_id=eq.${req.id}`, { method: "PATCH", body: patch, headers: { Prefer: "return=representation" } });
  }
  return { ride: rideState(req, ride) };
}

async function rideOf(requestId) {
  const [ride] = await rest(`campus_rides?select=*&request_id=eq.${Number(requestId)}&limit=1`);
  return ride || null;
}

export async function studentRide({ person }, id, body = {}) {
  const [req] = await rest(`campus_requests?select=*&id=eq.${Number(id)}&person_id=eq.${person.id}&limit=1`);
  if (!req || !isRideType(req.type)) throw httpError(404, "Request not found.");
  const ride = await rideOf(req.id);
  if (!ride) throw httpError(409, "The office has not assigned a driver yet.");
  return rideUpdate(req, ride, "student", body);
}

// Driver link token: "<requestId>.<driver_key>". Reassigning the driver makes a new key, so an old link stops working.
export async function driverRide(body = {}) {
  const [rid, key] = String(body.token || "").split(".");
  if (!/^\d+$/.test(rid || "") || !/^[A-Za-z0-9_-]{20,64}$/.test(key || "")) throw httpError(401, "This driver link is not valid.");
  const ride = await rideOf(rid);
  if (!ride || ride.driver_key.length !== key.length || !crypto.timingSafeEqual(Buffer.from(ride.driver_key), Buffer.from(key))) {
    throw httpError(401, "This driver link is not valid any more. Ask the office for the new link.");
  }
  const [req] = await rest(`campus_requests?select=*&id=eq.${ride.request_id}&limit=1`);
  if (!req) throw httpError(404, "Request not found.");
  return rideUpdate(req, ride, "driver", body);
}

export async function staffAssignRide(campuses, id, body, loginId, types = null) {
  const [req] = await rest(`campus_requests?select=*&id=eq.${Number(id)}&limit=1`);
  if (!req) throw httpError(404, "Request not found.");
  assertStaffCampus(campuses, req.campus);
  assertStaffType(types, req.type);
  if (!isRideType(req.type)) throw httpError(400, "Only airport pickup and E-MAX requests get a driver.");
  if (["rejected", "cancelled", "done"].includes(req.status)) throw httpError(409, "This request is closed.");
  const name = clean(body.driverName, 80);
  const phone = clean(body.driverPhone, 30);
  if (!name) throw httpError(400, "Driver name is required.");
  if (!/^[+\d][\d\s()-]{5,}$/.test(phone)) throw httpError(400, "Driver phone does not look like a phone number.");
  const current = await rideOf(req.id);
  const row = {
    request_id: req.id, driver_name: name, driver_phone: phone, vehicle: clean(body.vehicle, 80) || null,
    assigned_by: loginId, updated_at: new Date().toISOString(),
  };
  // A different driver (or "new link") gets a new key; the previous driver's link stops working.
  if (!current || body.newLink === true || current.driver_phone !== phone) {
    row.driver_key = crypto.randomBytes(24).toString("base64url");
    Object.assign(row, { driver_lat: null, driver_lng: null, driver_acc: null, driver_at: null });
  }
  const [saved] = await rest("campus_rides?on_conflict=request_id", {
    method: "POST", body: row, headers: { Prefer: "resolution=merge-duplicates,return=representation" },
  });
  return { ride: { driverName: saved.driver_name, driverPhone: saved.driver_phone, vehicle: saved.vehicle, driverPath: driverPath(saved) } };
}

// Closed request: stop showing anyone's position.
async function clearRidePositions(requestId) {
  try {
    await rest(`campus_rides?request_id=eq.${Number(requestId)}`, {
      method: "PATCH",
      body: { student_lat: null, student_lng: null, student_acc: null, student_at: null, driver_lat: null, driver_lng: null, driver_acc: null, driver_at: null },
    });
  } catch (error) {
    console.warn("campus_rides clear skipped:", error.message);
  }
}

// ---------- scores ----------

export async function scores({ person }) {
  const rows = await rest(`campus_scores?select=id,test,test_date,listening,reading,writing,speaking,overall,comment&studentid=eq.${enc(person.studentid)}&order=test_date.desc&limit=100`);
  return { scores: rows.map((r) => ({ ...r, listening: num(r.listening), reading: num(r.reading), writing: num(r.writing), speaking: num(r.speaking), overall: num(r.overall) })) };
}

// ======================================================================
// Staff side (routes wrap these with office login: access.mjs assertCanUseOffice)
// ======================================================================

// null = every campus; otherwise the campuses this account may handle.
// Admin accounts handle student requests of every campus (the CEO's account is an Admin @ Capital);
// campus Managers only their own campus. Office access itself is checked first (assertCanUseOffice).
export function staffCampuses(session, access) {
  if (access.campusRequests) return access.campusRequests.campuses.map(campusKey);
  if (session.position === "Admin") return null;
  return access.cafeCampuses.map(campusKey);
}

function assertStaffCampus(campuses, campus) {
  if (campuses && !campuses.includes(campusKey(campus))) throw httpError(403, "This request belongs to another campus.");
}

// null = every request type; otherwise the types a role-only account handles (access.mjs CAMPUS_ROLE_ACCOUNTS).
export function staffTypes(access) {
  return access.campusRequests ? access.campusRequests.types : null;
}

function assertStaffType(types, type) {
  if (types && !types.includes(type)) throw httpError(403, "This account cannot handle this kind of request.");
}

function campusInFilter(campuses) {
  if (!campuses) return [];
  const names = campuses.flatMap((c) => (c === "TARLAC" ? ["Tarlac", "Talrac", "TARLAC", "TALRAC"] : [c, c[0] + c.slice(1).toLowerCase()]));
  return [`campus=in.${enc(`(${[...new Set(names)].map((n) => q(n)).join(",")})`)}`];
}

export async function staffListRequests(campuses, { status, type, search, from, to }, types = null) {
  if (types && type && !types.includes(type)) return { requests: [] };
  const filters = [...campusInFilter(campuses)];
  if (types && !type) filters.push(`type=in.(${types.join(",")})`);
  if (status === "open") filters.push("status=in.(submitted,reviewing,approved)");
  else if (status && status !== "all") filters.push(`status=eq.${enc(status)}`);
  if (type && REQUEST_TYPES[type]) filters.push(`type=eq.${type}`);
  if (search) {
    const s = clean(search, 60).replace(/[%*,()]/g, "");
    if (s) filters.push(`or=(name.ilike.*${enc(s)}*,studentid.ilike.*${enc(s)}*)`);
  }
  if (from && isDay(from)) filters.push(`created_at=gte.${enc(`${from}T00:00:00+08:00`)}`);
  if (to && isDay(to)) filters.push(`created_at=lte.${enc(`${to}T23:59:59+08:00`)}`);
  const rows = await rest(`campus_requests?select=*&${filters.join("&")}&order=created_at.desc&limit=500`);
  const rides = await ridesFor(rows);
  return { requests: rows.map((r) => withRide({ ...requestView(r), name: r.name, studentId: r.studentid, campus: r.campus, handledBy: r.handled_by }, rides.get(r.id), true)) };
}

// waive: approve without charging the fee (e.g. the room change was the school's idea). The fee goes to 0
// before the approval, so campus_decide_request charges nothing; the payload keeps what it would have been.
export async function staffDecide(campuses, id, { status, note, waive, reward }, staffLoginId, types = null) {
  if (!["reviewing", "approved", "rejected", "done"].includes(status)) throw httpError(400, "Unknown status.");
  const [current] = await rest(`campus_requests?select=type,campus,status,fee,payload,charge_bank_id&id=eq.${Number(id)}&limit=1`);
  if (!current) throw httpError(404, "Request not found.");
  assertStaffCampus(campuses, current.campus);
  assertStaffType(types, current.type);
  if (status === "approved" && current.payload?.hold && !current.payload.hold.choice) {
    throw httpError(409, "This request is on HOLD. Wait for the student's answer (pay the extra amount or check out by the deadline).");
  }
  // Review reward: approving needs the reward the office gives; it is saved before the status changes.
  const rewards = REQUEST_TYPES[current.type]?.rewards;
  if (rewards && status === "approved") {
    if (!rewards.some((r) => r.value === reward)) throw httpError(400, "Choose the reward first.");
    if (!["submitted", "reviewing"].includes(current.status)) throw httpError(409, "This request can no longer be approved.");
    const done = await rest(`campus_requests?id=eq.${Number(id)}&status=in.(submitted,reviewing)`, {
      method: "PATCH", body: { payload: { ...(current.payload || {}), reward, rewardBy: staffLoginId } }, headers: { Prefer: "return=representation" },
    });
    if (!done.length) throw httpError(409, "This request changed just now. Refresh and try again.");
  }
  if (waive && status === "approved" && Number(current.fee) > 0) {
    if (current.charge_bank_id != null || !["submitted", "reviewing"].includes(current.status)) throw httpError(409, "This request can no longer be approved without charging.");
    const payload = { ...(current.payload || {}), feeWaived: num(current.fee), feeWaivedBy: staffLoginId };
    const done = await rest(`campus_requests?id=eq.${Number(id)}&status=in.(submitted,reviewing)&charge_bank_id=is.null`, {
      method: "PATCH", body: { fee: 0, payload }, headers: { Prefer: "return=representation" },
    });
    if (!done.length) throw httpError(409, "This request changed just now. Refresh and try again.");
  }
  const row = await rest("rpc/campus_decide_request", {
    method: "POST", body: { p_id: Number(id), p_status: status, p_staff: staffLoginId, p_note: clean(note, 500) || null },
  });
  if (["rejected", "done"].includes(row.status) && isRideType(row.type)) await clearRidePositions(row.id);
  return { request: requestView(row) };
}

// Checkout HOLD, office side: the date asked for is past the student's checkout deadline. The office writes the
// deadline (until, untilTime) and the extra amount; the request goes to "reviewing" with that amount as its fee
// and waits for the student's answer (answerHold). Holding again replaces the earlier hold and its answer.
export async function staffHold(campuses, id, body, staffLoginId, types = null) {
  const until = String(body?.until || "");
  if (!isDay(until)) throw httpError(400, "Choose the original checkout date.");
  const untilTime = body?.untilTime ? String(body.untilTime) : null;
  if (untilTime && !/^([01]\d|2[0-3]):[0-5]\d$/.test(untilTime)) throw httpError(400, "The time must look like 13:00.");
  const fee = Math.round(Number(body?.fee) * 100) / 100;
  if (!(fee > 0) || fee > 1000000) throw httpError(400, "Enter the extra amount.");
  const [current] = await rest(`campus_requests?select=type,campus,status,payload,charge_bank_id,staff_note&id=eq.${Number(id)}&limit=1`);
  if (!current) throw httpError(404, "Request not found.");
  assertStaffCampus(campuses, current.campus);
  assertStaffType(types, current.type);
  if (!REQUEST_TYPES[current.type]?.hold) throw httpError(400, "HOLD is only for checkout requests.");
  if (!["submitted", "reviewing"].includes(current.status) || current.charge_bank_id != null) throw httpError(409, "This request can no longer be put on HOLD.");
  const note = clean(body?.note, 500) || null;
  const now = new Date().toISOString();
  const hold = { until, untilTime, fee, note, by: staffLoginId, at: now };
  const rows = await rest(`campus_requests?id=eq.${Number(id)}&status=in.(submitted,reviewing)&charge_bank_id=is.null`, {
    method: "PATCH",
    body: { status: "reviewing", fee, payload: { ...(current.payload || {}), hold }, staff_note: note || current.staff_note, handled_by: staffLoginId, handled_at: now, updated_at: now },
    headers: { Prefer: "return=representation" },
  });
  if (!rows.length) throw httpError(409, "This request changed just now. Refresh and try again.");
  return { request: requestView(rows[0]) };
}

// ----- notices / catalog / bot FAQ: plain CRUD -----

const TABLES = {
  notices: { table: "campus_notices", fields: ["campus", "title_en", "title_ko", "body_en", "body_ko", "image_url", "pinned", "published_at", "expires_at"], required: ["title_en", "body_en"], order: "pinned.desc,published_at.desc" },
  catalog: { table: "campus_catalog", fields: ["kind", "campus", "title_en", "title_ko", "detail_en", "detail_ko", "fee", "fee_unit", "starts_at", "capacity", "active", "sort"], required: ["kind", "title_en"], order: "kind.asc,sort.asc,id.asc" },
  hkclosed: { table: "campus_hk_closed", fields: ["dorm", "day", "time_from", "time_until", "note"], required: ["day"], order: "day.desc,time_from.asc,id.asc" },
  faq: { table: "campus_bot_faq", fields: ["campus", "category", "question", "question_ko", "question_ja", "question_zh", "question_cn", "question_vi", "question_ru", "question_es", "answer", "answer_ko", "answer_ja", "answer_zh", "answer_cn", "answer_vi", "answer_ru", "answer_es", "keywords", "active", "sort"], required: ["question", "answer"], order: "sort.asc,id.asc" },
};

function pick(def, body, creating) {
  const row = {};
  for (const k of def.fields) {
    if (body[k] === undefined) continue;
    const v = body[k];
    row[k] = v === "" ? null : typeof v === "string" ? clean(v, 4000) : v;
    if (k === "sort" && (row[k] == null || !Number.isFinite(Number(row[k])))) row[k] = 0; // empty order box -> 0 (column is NOT NULL)
  }
  if (creating) for (const k of def.required) if (!row[k]) throw httpError(400, `${k} is required.`);
  if (row.fee != null && !(Number(row.fee) >= 0)) throw httpError(400, "fee must be 0 or more.");
  if (row.image_url && !/^(https:\/\/|\/(?!\/))\S+$/.test(row.image_url)) throw httpError(400, "The image link must start with https:// or /.");
  if (def.table === "campus_hk_closed") {
    if (row.day !== undefined && !isDay(row.day)) throw httpError(400, "Choose the date.");
    if (row.dorm && !HK_DORMS.includes(row.dorm)) throw httpError(400, "Choose a valid dorm.");
    for (const k of ["time_from", "time_until"]) if (row[k] && !/^([01]\d|2[0-3]):[0-5]\d$/.test(row[k])) throw httpError(400, "Times must look like 13:00.");
    if (!row.time_from !== !row.time_until) throw httpError(400, "Give both times (from and until), or leave both empty for the whole day.");
    if (row.time_from && row.time_from >= row.time_until) throw httpError(400, "The end time must be after the start time.");
  }
  return row;
}

// Housekeeping closed times: every office account may see them. Admin accounts, and the
// login IDs an Admin lists in campus_hk_editors, may add, change or delete them.
const isAdmin = (session) => session?.position === "Admin";
const loginKey = (id) => String(id || "").trim().toLowerCase();
async function hkEditorIds() {
  return (await rest("campus_hk_editors?select=login_id&order=login_id.asc")).map((r) => r.login_id);
}
export async function canEditHkClosed(session) {
  if (isAdmin(session)) return true;
  const me = loginKey(session?.loginId);
  return !!me && (await hkEditorIds()).includes(me);
}
async function assertCanEdit(name, session) {
  if (name === "hkclosed" && !(await canEditHkClosed(session))) throw httpError(403, "Only the designated managers can change housekeeping closed times.");
}
export function parseLoginIds(text) {
  return [...new Set(String(text || "").split(/[\s,;]+/).map(loginKey).filter(Boolean))];
}
export async function staffHkEditors(session) {
  if (!isAdmin(session)) throw httpError(403, "Only Admin accounts can see this list.");
  return { ids: await hkEditorIds() };
}
export async function staffSetHkEditors(session, body) {
  if (!isAdmin(session)) throw httpError(403, "Only Admin accounts can choose who edits housekeeping closed times.");
  const ids = parseLoginIds(Array.isArray(body?.ids) ? body.ids.join(",") : body?.ids);
  if (ids.length > 50) throw httpError(400, "Too many IDs.");
  if (ids.some((id) => id.length > 60)) throw httpError(400, "An ID is too long.");
  await rest("campus_hk_editors?login_id=not.is.null", { method: "DELETE" });
  if (ids.length) await rest("campus_hk_editors", { method: "POST", body: ids.map((login_id) => ({ login_id, added_by: session.loginId })) });
  return { ids };
}

export async function staffList(name, campuses, session) {
  const def = TABLES[name];
  const rows = await rest(`${def.table}?select=*&order=${def.order}&limit=500`);
  // Campus managers see items for every campus (null) and their own.
  const out = { rows: campuses ? rows.filter((r) => !r.campus || campuses.includes(campusKey(r.campus))) : rows };
  if (name === "hkclosed") { out.canEdit = await canEditHkClosed(session); out.canManageEditors = isAdmin(session); }
  return out;
}

export async function staffCreate(name, campuses, body, session) {
  const def = TABLES[name];
  const loginId = session?.loginId;
  await assertCanEdit(name, session);
  const row = pick(def, body, true);
  if (campuses && !row.campus) row.campus = campuses[0][0] + campuses[0].slice(1).toLowerCase();
  if (row.campus) assertStaffCampus(campuses, row.campus);
  if (name === "notices" || name === "hkclosed") row.created_by = loginId;
  const [saved] = await rest(def.table, { method: "POST", body: row, headers: { Prefer: "return=representation" } });
  return { row: saved };
}

export async function staffUpdate(name, campuses, id, body, session) {
  const def = TABLES[name];
  await assertCanEdit(name, session);
  const [current] = await rest(`${def.table}?select=campus&id=eq.${Number(id)}&limit=1`);
  if (!current) throw httpError(404, "Not found.");
  if (current.campus || campuses) assertStaffCampus(campuses, current.campus || "");
  const row = pick(def, body, false);
  if (row.campus) assertStaffCampus(campuses, row.campus);
  const [saved] = await rest(`${def.table}?id=eq.${Number(id)}`, { method: "PATCH", body: row, headers: { Prefer: "return=representation" } });
  return { row: saved };
}

export async function staffDelete(name, campuses, id, session) {
  const def = TABLES[name];
  await assertCanEdit(name, session);
  const [current] = await rest(`${def.table}?select=campus&id=eq.${Number(id)}&limit=1`);
  if (!current) throw httpError(404, "Not found.");
  if (current.campus || campuses) assertStaffCampus(campuses, current.campus || "");
  await rest(`${def.table}?id=eq.${Number(id)}`, { method: "DELETE" });
  return { ok: true };
}

// ----- students: account status, one-time activation code, unfreeze -----

export async function staffStudents(campuses, { search }) {
  const s = clean(search, 60).replace(/[%*,()]/g, "");
  if (s.length < 2) throw httpError(400, "Type at least 2 letters of a name or student ID.");
  const filters = [`or=(name.ilike.*${enc(s)}*,studentid.ilike.*${enc(s)}*)`, ...campusInFilter(campuses)];
  const people = await rest(`person?select=${PERSON_COLS}&${filters.join("&")}&order=e_date.desc,id.desc&limit=40`);
  const accounts = await accountsFor(people.map((p) => p.id));
  const byId = new Map(accounts.map((a) => [a.person_id, a]));
  return {
    students: people.map((p) => {
      const a = byId.get(p.id);
      return {
        personId: p.id, name: p.name, studentId: p.studentid, campus: p.campus, endDate: p.e_date, released: isReleased(p),
        balance: num(p.totalmoney),
        account: a ? { hasPin: !!a.pin_hash, frozen: a.card_frozen, lastLogin: phDateTime(a.last_login_at), locked: !!(a.locked_until && Date.parse(a.locked_until) > Date.now()), codePending: !!(a.activation_hash && Date.parse(a.activation_expires) > Date.now()) } : null,
      };
    }),
  };
}

async function staffPerson(campuses, personId) {
  const person = await personById(personId);
  if (!person) throw httpError(404, "Student not found.");
  assertStaffCampus(campuses, person.campus);
  return person;
}

// Resets the student's PIN: the student then signs in once with the shared code 000000 and sets a new PIN.
export async function staffActivationCode(campuses, personId) {
  const person = await staffPerson(campuses, personId);
  if (isReleased(person)) throw httpError(409, "This card was released (graduated). Use the student's current record.");
  const [existing] = await accountsFor([person.id]);
  await upsertAccount({
    person_id: person.id,
    pin_hash: null,
    activation_hash: null,
    activation_expires: null,
    failed_count: 0,
    locked_until: null,
    token_version: (existing?.token_version || 0) + 1,
  });
  return { code: SHARED_ACTIVATION_CODE, expires: null, studentId: person.studentid, name: person.name };
}

// The office types the student's PIN (4-6 digits). Old sessions are signed out.
export async function staffSetPin(campuses, personId, { pin } = {}) {
  const person = await staffPerson(campuses, personId);
  if (isReleased(person)) throw httpError(409, "This card was released (graduated). Use the student's current record.");
  const newPin = validPin(pin);
  const [existing] = await accountsFor([person.id]);
  await upsertAccount({
    person_id: person.id,
    pin_hash: hashPin(newPin),
    activation_hash: null,
    activation_expires: null,
    failed_count: 0,
    locked_until: null,
    token_version: (existing?.token_version || 0) + 1,
  });
  return { ok: true, studentId: person.studentid, name: person.name };
}

export async function staffUnfreeze(campuses, personId) {
  const person = await staffPerson(campuses, personId);
  const [account] = await accountsFor([person.id]);
  if (!account) throw httpError(404, "This student has no app account.");
  await patchAccount(person.id, { card_frozen: false, frozen_at: null, failed_count: 0, locked_until: null });
  return { ok: true };
}

// ----- scores import: rows from a pasted CSV -----

export const SCORE_TESTS = ["ESL", "IELTS", "TOEFL", "TOEIC", "BUSINESS", "SPEAKING MASTER", "ESL JUNIOR FAMILY PROGRAM"];
const MONTHS = { JAN: 1, FEB: 2, MAR: 3, APR: 4, MAY: 5, JUN: 6, JUL: 7, AUG: 8, SEP: 9, SEPT: 9, OCT: 10, NOV: 11, DEC: 12 };
// "2026-12-14" or "DEC-14-2026" (also "Dec 14, 2026", "DEC/14/2026", "DECEMBER-14-2026") -> "2026-12-14"; anything else -> "".
export function scoreDay(v) {
  const s = String(v ?? "").trim();
  if (isDay(s)) return s;
  const m = s.toUpperCase().match(/^([A-Z]{3,9})\.?[\s\-/.,]+(\d{1,2})[\s\-/.,]+(\d{4})$/);
  const mon = m && (MONTHS[m[1]] || MONTHS[m[1].slice(0, 3)]);
  if (!mon) return "";
  const day = `${m[3]}-${String(mon).padStart(2, "0")}-${m[2].padStart(2, "0")}`;
  return isDay(day) ? day : "";
}
function scoreTest(v) {
  const k = String(v ?? "").toUpperCase().replace(/[^A-Z]/g, "");
  return SCORE_TESTS.find((t) => t.replace(/ /g, "") === k) || "";
}

export async function staffImportScores(rows, loginId) {
  if (!Array.isArray(rows) || !rows.length) throw httpError(400, "No rows to import.");
  if (rows.length > 2000) throw httpError(400, "Import at most 2,000 rows at a time.");
  const clean5 = (v) => {
    if (v === undefined || v === null || String(v).trim() === "") return null;
    const n = Number(v);
    if (!Number.isFinite(n) || n < 0 || n > 1000) throw httpError(400, `Score "${v}" is not a number from 0 to 1000.`);
    return Math.round(n * 10) / 10;
  };
  const out = rows.map((r, i) => {
    const test = scoreTest(r.test);
    const sid = clean(r.studentId ?? r.studentid, 40);
    const day = scoreDay(r.date ?? r.test_date);
    if (!sid) throw httpError(400, `Row ${i + 1}: student ID is missing.`);
    if (!test) throw httpError(400, `Row ${i + 1}: test "${r.test || ""}" must be one of ${SCORE_TESTS.join(", ")}.`);
    if (!day) throw httpError(400, `Row ${i + 1}: date "${r.date || ""}" must look like DEC-14-2026 or 2026-12-14.`);
    return {
      studentid: sid, test, test_date: day,
      listening: clean5(r.listening), reading: clean5(r.reading), writing: clean5(r.writing), speaking: clean5(r.speaking), overall: clean5(r.overall),
      comment: clean(r.comment, 500) || null, created_by: loginId,
    };
  });
  const saved = await rest("campus_scores?on_conflict=studentid,test,test_date", {
    method: "POST", body: out, headers: { Prefer: "resolution=merge-duplicates,return=representation" },
  });
  const ids = [...new Set(out.map((r) => q(r.studentid)))].join(",");
  const known = await rest(`person?select=studentid&studentid=in.${enc(`(${ids})`)}`);
  const knownSet = new Set(known.map((p) => String(p.studentid).toUpperCase()));
  const unknown = [...new Set(out.filter((r) => !knownSet.has(r.studentid.toUpperCase())).map((r) => r.studentid))];
  return { saved: saved.length, unknownStudentIds: unknown };
}

export async function staffScores({ studentId }) {
  const sid = clean(studentId, 40);
  const filter = sid ? `&studentid=eq.${enc(sid)}` : "";
  return { scores: await rest(`campus_scores?select=*${filter}&order=test_date.desc,id.desc&limit=300`) };
}

// Scores tab › By course: current students of the staff's campus, grouped by course, each with the latest mock test.
// The course comes from Office REGISTRATION › IMPORT FROM EXCEL (person_import.course, newest import first);
// students added before that import have no course and are grouped under course null.
async function inChunks(ids, size, fn) {
  const out = [];
  for (let i = 0; i < ids.length; i += size) out.push(...(await fn(ids.slice(i, i + size))));
  return out;
}

export async function staffScoresByCourse(campuses) {
  const today = phToday();
  const filters = ["studentid=not.is.null", `s_date=lte.${today}`, `e_date=gte.${today}`, ...campusInFilter(campuses)];
  const people = (await rest(`person?select=id,uid,studentid,name,campus,s_date,e_date&${filters.join("&")}&order=name.asc&limit=3000`))
    .filter((p) => !isReleased(p) && String(p.studentid || "").trim());
  if (!people.length) return { groups: [], students: 0 };

  let imports = [];
  try {
    imports = await inChunks(people.map((p) => p.id), 200, (ids) =>
      rest(`person_import?select=person_id,course,imported_at&person_id=in.(${ids.join(",")})&order=imported_at.desc`));
  } catch (error) {
    if (!/person_import/.test(String(error?.message || ""))) throw error; // table missing: no courses
  }
  const courseOf = new Map();
  for (const r of imports) {
    const c = clean(r.course, 80);
    if (c && !courseOf.has(Number(r.person_id))) courseOf.set(Number(r.person_id), c);
  }

  const sids = [...new Set(people.map((p) => String(p.studentid).trim()))];
  const scoreRows = await inChunks(sids, 150, (list) =>
    rest(`campus_scores?select=studentid,test,test_date,listening,reading,writing,speaking,overall&studentid=in.${enc(`(${list.map((s) => q(s)).join(",")})`)}&order=test_date.desc,id.desc`));
  const latest = new Map();
  for (const r of scoreRows) {
    const k = String(r.studentid).toUpperCase();
    if (!latest.has(k)) latest.set(k, { test: r.test, date: r.test_date, listening: num(r.listening), reading: num(r.reading), writing: num(r.writing), speaking: num(r.speaking), overall: num(r.overall) });
  }

  const groups = new Map();
  for (const p of people) {
    const course = courseOf.get(Number(p.id)) || null;
    if (!groups.has(course)) groups.set(course, []);
    groups.get(course).push({ studentId: p.studentid, name: p.name, campus: p.campus, startDate: p.s_date, endDate: p.e_date, latest: latest.get(String(p.studentid).trim().toUpperCase()) || null });
  }
  const list = [...groups].map(([course, students]) => ({ course, students }));
  list.sort((a, b) => (a.course === null) - (b.course === null) || String(a.course).localeCompare(String(b.course)));
  return { groups: list, students: people.length };
}

// Used by the bot: a short summary of the student's own data.
export async function studentContext({ account, person }) {
  const [mine, sc, nt, held] = await Promise.all([
    myRequests(person.id, 15),
    rest(`campus_scores?select=test,test_date,overall&studentid=eq.${enc(person.studentid)}&order=test_date.desc&limit=3`),
    notices({ person }),
    pendingFees(person.id),
  ]);
  return {
    today: phToday(),
    name: person.name, campus: person.campus, courseEnd: person.e_date,
    balance: round2(person.totalmoney || 0), heldForPendingRequests: held, cardFrozen: account.card_frozen,
    requests: mine.map((r) => ({ id: r.id, type: REQUEST_TYPES[r.type]?.en || r.type, status: r.status, fee: num(r.fee), sent: phDateTime(r.created_at), staffNote: r.staff_note })),
    latestScores: sc,
    notices: nt.notices.slice(0, 8).map((n) => ({ title: n.title_en, body: n.body_en.slice(0, 600), published: n.published })),
  };
}

export const _test = { validatePayload, feeFor };
