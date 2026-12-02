// Student "My Balance & Purchases" by passport number (/balance -> /student/#passport).
//
//   byPassport()   public: passport -> HMAC hash -> student_identity.person_id -> purchases.personPurchases().
//                  The passport is the only key, so tries are limited per IP (in memory, per server instance).
//   syncBatch()    Office › ID CARD › PASSPORT SYNC: for current students without a passport link, find the
//                  student on smeadmin (name + course start date), read the passport (field s_addr) and link it.
//                  A small batch per call; the screen calls again with `after` until done.
//   setPassport()  Office › ID CARD › SET PASSPORT: staff type the passport of one student.
//
// Same table and key as the SME REFUND tab (smeadminRefund.mjs): student_identity, PASSPORT_HMAC_SECRET.
// The full passport number is never stored or logged (activity log drops "passport" fields), only the hash + last 4.
import { httpError } from "./repository.mjs";
import { rest } from "./supabaseRepository.mjs";
import { PERSON_COLS, personPurchases } from "./purchases.mjs";
import { createSmeadminClient, normalizePassport, passportHash, sameName } from "./smeadmin.mjs";

const TRY_WINDOW_MS = 15 * 60 * 1000;
const TRY_LIMIT = 10;
const BATCH = 15;
const CONCURRENCY = 4;
const tries = new Map();

function secret() {
  return process.env.PASSPORT_HMAC_SECRET;
}

function hashOf(passport) {
  const norm = normalizePassport(passport);
  if (!norm) throw httpError(400, "Enter your passport number (6-12 letters or digits).");
  try {
    return { norm, hash: passportHash(norm, secret()) };
  } catch (e) {
    throw httpError(501, "Passport lookup is not set up yet (PASSPORT_HMAC_SECRET). Please ask the office.");
  }
}

async function identity(path, opts) {
  try {
    return await rest(path, opts);
  } catch (e) {
    if (/student_identity/.test(String(e.message))) throw httpError(501, "Run api/migrations/supabase_smeadmin_refund.sql first.");
    throw e;
  }
}

function phToday() {
  return new Date(Date.now() + 8 * 3600e3).toISOString().slice(0, 10);
}

// ---------- student ----------

export async function byPassport({ passport, from, to }, ip = "") {
  const now = Date.now();
  const list = (tries.get(ip) || []).filter((t) => now - t < TRY_WINDOW_MS);
  if (list.length >= TRY_LIMIT) throw httpError(429, "Too many tries. Wait 15 minutes or ask the SMEAG office.");
  const { hash } = hashOf(passport);
  const [ident] = await identity(`student_identity?select=person_id&passport_hash=eq.${hash}&limit=1`);
  const [person] = ident?.person_id ? await rest(`person?select=${PERSON_COLS}&id=eq.${Number(ident.person_id)}&limit=1`) : [];
  if (!person) {
    list.push(now); tries.set(ip, list);
    if (tries.size > 5000) tries.clear();
    throw httpError(404, "This passport number is not registered yet. Check it, or ask the SMEAG office.");
  }
  return personPurchases(person, from, to);
}

// ---------- office ----------

// Link a passport hash to a person. One passport = one row: a later registration (higher person id) takes it over,
// staff (force) always do; an automatic match never moves it to an older person row.
async function link(person, norm, { nameEn, birthDate, by, force }) {
  const hash = passportHash(norm, secret());
  const [cur] = await identity(`student_identity?select=id,person_id&passport_hash=eq.${hash}&limit=1`);
  if (cur && cur.person_id === person.id) return "same";
  if (cur && cur.person_id && !force && Number(cur.person_id) > person.id) return "kept";
  const row = { passport_hash: hash, passport_last4: norm.slice(-4), person_id: person.id, linked_by: by, linked_at: new Date().toISOString(),
    updated_at: new Date().toISOString() };
  if (nameEn) row.name_en = nameEn;
  if (birthDate) row.birth_date = birthDate;
  if (cur) await identity(`student_identity?id=eq.${cur.id}`, { method: "PATCH", body: row, headers: { prefer: "return=minimal" } });
  else await identity("student_identity", { method: "POST", body: row, headers: { prefer: "return=minimal" } });
  return cur?.person_id ? "moved" : "linked";
}

// for nationalitySync.mjs (ID CARD › NAT SYNC links passports in the same smeadmin pass)
export { link as linkPassport };
export function passportReady() {
  return !!secret() && String(secret()).length >= 16;
}

export async function setPassport(personId, { passport }, staffLoginId) {
  const id = Number(personId);
  const [person] = await rest(`person?select=id,name&id=eq.${id}&limit=1`);
  if (!person) throw httpError(404, "Student not found.");
  const { norm } = hashOf(passport);
  const result = await link(person, norm, { by: staffLoginId, force: true });
  return { ok: true, result, passportLast4: norm.slice(-4) };
}

async function pool(items, size, fn) {
  const out = new Array(items.length);
  let next = 0;
  async function worker() {
    while (next < items.length) {
      const i = next++;
      try { out[i] = { ok: true, value: await fn(items[i]) }; } catch (error) { out[i] = { ok: false, error }; }
    }
  }
  await Promise.all(Array.from({ length: Math.min(size, items.length) }, worker));
  return out;
}

// Current students (course not ended) with no passport link yet, by id, after `after`.
export async function syncBatch({ after } = {}, staffLoginId) {
  if (!secret() || String(secret()).length < 16) throw httpError(501, "Set PASSPORT_HMAC_SECRET (16+ characters) in Vercel first.");
  const start = Number(after) || 0;
  const today = phToday();
  const people = await rest(`person?select=id,name,s_date,e_date&id=gt.${start}&e_date=gte.${today}&order=id.asc&limit=${BATCH * 4}`);
  const linked = people.length
    ? new Set((await identity(`student_identity?select=person_id&person_id=in.(${people.map((p) => p.id).join(",")})`)).map((r) => r.person_id))
    : new Set();
  const todo = people.filter((p) => !linked.has(p.id)).slice(0, BATCH);
  const last = todo.length === BATCH ? todo[todo.length - 1].id : people.length ? people[people.length - 1].id : start;
  const done = todo.length < BATCH && people.length < BATCH * 4;
  const report = { checked: todo.length, alreadyLinked: people.filter((p) => linked.has(p.id) && p.id <= last).length, linked: 0, noMatch: [], noPassport: [], errors: [] };
  if (!todo.length) return { ...report, next: last, done };

  const client = createSmeadminClient({
    baseUrl: process.env.SMEADMIN_BASE_URL || "http://www.smeadmin.com/gnuboard4",
    loginId: process.env.SMEADMIN_LOGIN_ID, password: process.env.SMEADMIN_PASSWORD,
  });
  try {
    await client.login();
    const results = await pool(todo, CONCURRENCY, async (p) => {
      const found = (await client.searchStudents(p.name)).filter((s) => sameName(s.name, p.name) || sameName(s.englishName, p.name));
      // The same student has one smeadmin registration per course: take the one that starts on the same day.
      const exact = found.filter((s) => p.s_date && s.startDate === p.s_date);
      const pick = exact.length === 1 ? exact[0] : found.length === 1 ? found[0] : null;
      if (!pick) return { p, status: "noMatch" };
      const d = await client.studentDetail(pick.studentNo);
      const norm = normalizePassport(d.passport);
      if (!norm) return { p, status: "noPassport" };
      const birth = /^\d{4}-\d{2}-\d{2}$/.test(d.birthDate) ? d.birthDate : null;
      await link(p, norm, { nameEn: d.englishName || pick.englishName || p.name, birthDate: birth, by: `sync:${staffLoginId}` });
      return { p, status: "linked" };
    });
    results.forEach((r, i) => {
      if (!r.ok) { report.errors.push(`${todo[i].name}: ${r.error.message}`); return; }
      if (r.value.status === "linked") report.linked++;
      else report[r.value.status].push(r.value.p.name);
    });
  } finally {
    await client.logout();
  }
  return { ...report, next: last, done };
}
