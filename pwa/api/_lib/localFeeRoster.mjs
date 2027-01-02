// Office CALC popup: the local fee list uploaded from Excel (지상비 계산.xlsx) and its link to the tagged card.
//
//   importRows()  dryRun = what would change (new / changed / same), otherwise save. Payments are never touched.
//   forCard()     the row linked to the tagged student, or the rows that look like the same name
//   search()      rows by name or room (when the names differ too much)
//   link()/unlink()  staff confirm once which row belongs to the student
//
// Table: api/migrations/supabase_local_fee_roster.sql.
import { normalizeUid } from "./db.mjs";
import { httpError } from "./repository.mjs";
import { rest } from "./supabaseRepository.mjs";
import { ALL_CAFE_CAMPUSES } from "./access.mjs";

const enc = encodeURIComponent;
const COLS = "id,campus,kind,name_key,name,name_ko,room,nationality,course,start_date,end_date,weeks,stay_days,ssp,dorm,pickup,visa_ext,books,excel_total,note,person_id,linked_by,linked_at";
// Compared on re-upload, with the label shown to staff.
const FIELDS = { name: "name", name_ko: "Korean name", room: "room", nationality: "nationality", course: "course", start_date: "start", end_date: "end",
  weeks: "weeks", stay_days: "days", ssp: "SSP", dorm: "dorm", pickup: "pickup", visa_ext: "visa", books: "books", excel_total: "total", note: "note" };
const DAY = 86400000;

async function db(path, opts) {
  try {
    return await rest(path, opts);
  } catch (e) {
    if (/local_fee_roster/.test(String(e.message)) && /does not exist|Could not find|schema cache/i.test(String(e.message))) {
      throw httpError(501, "Run api/migrations/supabase_local_fee_roster.sql in the Supabase SQL Editor first.");
    }
    throw e;
  }
}

const allowedCampuses = (access) => access?.cafeCampuses || [];
const campusAllowed = (access, campus) => allowedCampuses(access).some((c) => c.toUpperCase() === String(campus || "").toUpperCase());

function toId(v, label) {
  const n = Number(v);
  if (!Number.isInteger(n) || n <= 0) throw httpError(400, `Invalid ${label}.`);
  return n;
}

function text(v, max) {
  const s = String(v ?? "").trim();
  return s ? s.slice(0, max) : null;
}

function words(name) {
  return String(name || "").normalize("NFKD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
    .replace(/[(（][^)）]*[)）]?/g, " ").split(/[^a-z0-9\u3131-\u318e\uac00-\ud7a3\u1100-\u11ff]+/).filter(Boolean).map((w) => w.normalize("NFC"));
}
// "HONG, GILDONG" and "Gildong Hong(family)" are the same key.
export const nameKey = (name) => words(name).sort().join(" ");

// 3 = same words, 2 = same letters written with other spaces, 1 = one word in common, 0 = different
export function nameScore(a, b) {
  const x = words(a), y = words(b);
  if (!x.length || !y.length) return 0;
  if ([...x].sort().join(" ") === [...y].sort().join(" ")) return 3;
  const letters = (w) => [...w.join("")].sort().join("");
  if (letters(x) === letters(y)) return 2;
  return x.some((w) => w.length > 1 && y.includes(w)) ? 1 : 0;
}

function day(v, label) {
  const s = String(v ?? "");
  const t = /^\d{4}-\d{2}-\d{2}$/.test(s) ? Date.parse(`${s}T00:00:00Z`) : NaN;
  if (Number.isNaN(t) || new Date(t).toISOString().slice(0, 10) !== s) throw new Error(`${label} must be YYYY-MM-DD`);
  return s;
}

function whole(v, min, max, label) {
  const n = Number(v);
  if (v === "" || v == null || !Number.isInteger(n) || n < min || n > max) throw new Error(`${label} must be ${min}-${max}`);
  return n;
}

function flag(v, label) {
  if (typeof v !== "boolean") throw new Error(`${label} must be Y or N`);
  return v;
}

function cleanRow(r, campus) {
  const name = text(r?.name, 120);
  if (!name || !nameKey(name)) throw new Error("name is empty");
  const start = day(r.startDate, "start date"), end = day(r.endDate, "end date");
  if (end < start) throw new Error("end date is before the start date");
  const total = r.excelTotal == null || r.excelTotal === "" ? null : Number(r.excelTotal);
  if (total !== null && (!Number.isFinite(total) || total < 0 || total > 1000000)) throw new Error("total is not a number");
  return {
    campus, kind: r.extend === true ? "EXTEND" : "NEW", name_key: nameKey(name), name, name_ko: text(r.nameKo, 120), room: text(r.room, 20),
    nationality: text(r.nationality, 20), course: text(r.course, 120), start_date: start, end_date: end, weeks: whole(r.weeks, 1, 52, "weeks"),
    stay_days: r.stayDays == null || r.stayDays === "" ? null : whole(r.stayDays, 0, 400, "days"),
    ssp: flag(r.ssp, "SSP"), dorm: flag(r.dorm, "dorm"), pickup: flag(r.pickup, "pickup"), visa_ext: flag(r.visa, "visa"),
    books: whole(r.books ?? 0, 0, 50, "books"), excel_total: total, note: text(r.note, 300),
  };
}

const same = (a, b) => (a == null || b == null ? a == b : typeof a === "number" || typeof b === "number" ? Number(a) === Number(b) : a === b);
const near = (a, b) => Math.abs(Date.parse(a) - Date.parse(b)) <= 45 * DAY;

export async function importRows(body = {}, staffLoginId, access) {
  const campus = ALL_CAFE_CAMPUSES.find((c) => c.toUpperCase() === String(body.campus || "").toUpperCase());
  if (!campus) throw httpError(400, "Choose the campus.");
  if (!campusAllowed(access, campus)) throw httpError(403, `This account cannot handle ${campus} students.`);
  if (!Array.isArray(body.rows) || !body.rows.length) throw httpError(400, "No students in this file.");
  if (body.rows.length > 1000) throw httpError(400, "Too many rows (max 1000).");
  const errors = [], rows = [], seen = new Set();
  body.rows.forEach((r, i) => {
    const label = `NO ${text(r?.no, 20) || i + 1} ${text(r?.name, 60) || ""}`.trim();
    try {
      const row = cleanRow(r, campus);
      const key = [row.kind, row.name_key, row.start_date].join("|");
      if (seen.has(key)) throw new Error("the same student is in the file twice");
      seen.add(key);
      rows.push(row);
    } catch (e) { errors.push(`${label}: ${e.message}`); }
  });
  // All or nothing: a file with a bad row is corrected first, so nobody is silently left out.
  if (errors.length && !body.dryRun) throw httpError(400, `Correct the file first. ${errors.slice(0, 5).join(" / ")}`);

  const dates = rows.map((r) => Date.parse(r.start_date));
  const iso = (t) => new Date(t).toISOString().slice(0, 10);
  const old = rows.length ? await db(`local_fee_roster?select=${COLS}&campus=eq.${enc(campus)}&start_date=gte.${iso(Math.min(...dates) - 45 * DAY)}&start_date=lte.${iso(Math.max(...dates) + 45 * DAY)}&order=id.asc&limit=5000`) : [];
  const used = new Set();
  const pick = (r, test) => old.find((o) => !used.has(o.id) && o.kind === r.kind && o.name_key === r.name_key && test(o));
  // exact stays first, so a moved date never takes the row of another stay of the same student
  const hits = rows.map((r) => { const o = pick(r, (x) => x.start_date === r.start_date); if (o) used.add(o.id); return o; });
  rows.forEach((r, i) => { if (!hits[i]) { const o = pick(r, (x) => near(x.start_date, r.start_date)); if (o) { used.add(o.id); hits[i] = o; } } });

  const fresh = [], changed = [];
  let unchanged = 0;
  rows.forEach((r, i) => {
    const o = hits[i];
    if (!o) return fresh.push(r);
    const diff = Object.keys(FIELDS).filter((k) => !same(o[k], r[k]));
    if (diff.length) changed.push({ id: o.id, row: r, diff: diff.map((k) => `${FIELDS[k]}: ${o[k] ?? "-"} → ${r[k] ?? "-"}`) });
    else unchanged++;
  });
  const result = { campus, total: rows.length, unchanged, errors,
    added: fresh.map((r) => ({ name: r.name, startDate: r.start_date, weeks: r.weeks, extend: r.kind === "EXTEND" })),
    changed: changed.map((c) => ({ name: c.row.name, diff: c.diff })) };
  if (body.dryRun) return { ...result, saved: false };

  const stamp = { file_name: text(body.fileName, 200), updated_by: staffLoginId, updated_at: new Date().toISOString() };
  for (let i = 0; i < changed.length; i += 10) {
    await Promise.all(changed.slice(i, i + 10).map((c) => db(`local_fee_roster?id=eq.${c.id}`, { method: "PATCH", body: { ...c.row, ...stamp } })));
  }
  if (fresh.length) {
    await db("local_fee_roster?on_conflict=campus,kind,name_key,start_date", {
      method: "POST", headers: { prefer: "resolution=merge-duplicates,return=minimal" },
      body: fresh.map((r) => ({ ...r, ...stamp, created_by: staffLoginId })),
    });
  }
  return { ...result, saved: true };
}

function shape(r) {
  return { id: Number(r.id), campus: r.campus, extend: r.kind === "EXTEND", name: r.name, nameKo: r.name_ko, room: r.room, nationality: r.nationality,
    course: r.course, startDate: r.start_date, endDate: r.end_date, weeks: r.weeks, stayDays: r.stay_days, ssp: r.ssp, dorm: r.dorm, pickup: r.pickup,
    visa: r.visa_ext, books: r.books, excelTotal: r.excel_total == null ? null : Number(r.excel_total), note: r.note, linkedBy: r.linked_by };
}

// Cards are re-issued: the newest person row of the uid is the current holder (same rule as localFeesPaid).
async function holder(uid) {
  const u = normalizeUid(uid);
  if (!u) throw httpError(400, "UID is required.");
  const [p] = await rest(`person?select=id,name,campus,s_date,e_date&uid=eq.${enc(u)}&order=id.desc&limit=1`);
  if (!p) throw httpError(404, "Student not found.");
  return p;
}

async function openRows(access) {
  const since = new Date(Date.now() - 30 * DAY).toISOString().slice(0, 10);
  const rows = await db(`local_fee_roster?select=${COLS}&person_id=is.null&end_date=gte.${since}&order=start_date.asc,id.asc&limit=2000`);
  return rows.filter((r) => campusAllowed(access, r.campus));
}

export async function forCard(uid, access) {
  const p = await holder(uid);
  const person = { startDate: p.s_date || null };
  const [row] = await db(`local_fee_roster?select=${COLS}&person_id=eq.${p.id}&limit=1`);
  if (row) return { person, linked: campusAllowed(access, row.campus) ? shape(row) : null, candidates: [] };
  const scored = (await openRows(access)).map((r) => ({ r, s: Math.max(nameScore(p.name, r.name), nameScore(p.name, r.name_ko)) })).filter((x) => x.s > 0);
  const best = scored.some((x) => x.s >= 2) ? scored.filter((x) => x.s >= 2) : scored;
  return { person, linked: null, candidates: best.slice(0, 8).map((x) => shape(x.r)) };
}

export async function search(q, access) {
  const s = String(q || "").trim().toLowerCase();
  if (!s) return { rows: [] };
  const rows = (await openRows(access)).filter((r) => [r.name, r.name_ko, r.room].some((v) => String(v || "").toLowerCase().includes(s)));
  return { rows: rows.slice(0, 20).map(shape) };
}

async function loadRow(id, access) {
  const [r] = await db(`local_fee_roster?select=${COLS}&id=eq.${toId(id, "list row")}`);
  if (!r) throw httpError(404, "This student is not in the list any more.");
  if (!campusAllowed(access, r.campus)) throw httpError(403, `This account cannot handle ${r.campus} students.`);
  return r;
}

export async function link(id, body = {}, staffLoginId, access) {
  const r = await loadRow(id, access);
  const p = await holder(body.uid);
  if (r.person_id && Number(r.person_id) !== Number(p.id)) throw httpError(409, "This list row is already linked to another card.");
  if (r.person_id) return { linked: shape(r) };
  const now = new Date().toISOString();
  // e.g. the student's NEW row when the EXTEND row takes over
  await db(`local_fee_roster?person_id=eq.${p.id}`, { method: "PATCH", body: { person_id: null, updated_by: staffLoginId, updated_at: now } });
  const saved = await db(`local_fee_roster?select=${COLS}&id=eq.${r.id}&person_id=is.null`, {
    method: "PATCH", headers: { prefer: "return=representation" },
    body: { person_id: p.id, linked_by: staffLoginId, linked_at: now, updated_by: staffLoginId, updated_at: now },
  });
  if (!saved?.length) throw httpError(409, "Another staff member just linked this list row. Open CALC again.");
  return { linked: shape(saved[0]) };
}

export async function unlink(id, staffLoginId, access) {
  const r = await loadRow(id, access);
  await db(`local_fee_roster?id=eq.${r.id}`, { method: "PATCH",
    body: { person_id: null, linked_by: null, linked_at: null, updated_by: staffLoginId, updated_at: new Date().toISOString() } });
  return { unlinked: true };
}
