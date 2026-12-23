// Personal QR code -> Campus app, view-only session. NO network: in-memory PostgREST (any other URL fails).
// Covers: forged QR refused, QR signs the student in (balance + wallet only), the view token never passes the
// full student check, a re-issued card moves the session to the current record, and a full PIN session for
// the same student is kept instead of downgraded.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";
process.env.STUDENT_QR_SECRET = "qr-secret";
process.env.TOKEN_SECRET = "token-secret";
process.env.DB_BACKEND = "supabase";

const later = new Date(Date.now() + 30 * 86400e3).toISOString().slice(0, 10);
const tables = {
  person: [
    { id: 20, uid: "04AABBCCDD", studentid: "S20", name: "KIM MINJI", campus: "Capital", totalmoney: 638, s_date: "2026-11-02", e_date: later },
    { id: 21, uid: "G04OLDCARD", studentid: "S21", name: "SATO YUKI", campus: "Encanto", totalmoney: 0, s_date: "2026-11-09", e_date: "2026-11-20" },
    { id: 22, uid: "04NEWCARD1", studentid: "S21", name: "SATO YUKI", campus: "Encanto", totalmoney: 150, s_date: "2026-11-09", e_date: later },
  ],
  campus_accounts: [],
  campus_requests: [],
  bank: [
    { id: 5, uid: "04AABBCCDD", studentid: "S20", category: "Capital Cafe", subcategory: "Latte", transaction_type: "decrease", payment: 120, totalmoney: 638, transaction_date: new Date().toISOString() },
    { id: 3, uid: "04AABBCCDD", studentid: "S19", category: "Capital Cafe", subcategory: "Earlier holder", transaction_type: "decrease", payment: 999, totalmoney: 0, transaction_date: new Date().toISOString() },
    { id: 4, uid: "04AABBCCDD", studentid: "S20", category: "Office", subcategory: "Top-up", transaction_type: "increase", payment: 500, totalmoney: 758, transaction_date: new Date().toISOString() },
  ],
  beforebank: [],
};

function filterOf(params) {
  const f = [];
  for (const [k, v] of params) {
    if (["select", "order", "limit", "on_conflict"].includes(k)) continue;
    const m = /^(eq|in|gte|gt|lt|is)\.(.*)$/.exec(v);
    if (!m) throw new Error(`fake rest: filter ${k}=${v}`);
    f.push([k, m[1], m[1] === "in" ? m[2].replace(/^\(|\)$/g, "").split(",").map((x) => x.replace(/^"|"$/g, "")) : m[2]]);
  }
  return (row) => f.every(([k, op, val]) => {
    const c = row[k];
    if (op === "eq") return String(c).toLowerCase() === String(val).toLowerCase();
    if (op === "in") return val.includes(String(c));
    if (op === "gt") return Number(c) > Number(val);
    if (op === "lt") return Number(c) < Number(val);
    if (op === "is") return c == null;
    return String(c) >= String(val);
  });
}

globalThis.fetch = async (url, init = {}) => {
  const s = String(url);
  if (!s.startsWith("http://supabase.test/rest/v1/")) throw new Error(`unexpected network call: ${s}`);
  const u = new URL(s);
  const rows = tables[u.pathname.replace("/rest/v1/", "")];
  if (!rows) throw new Error(`fake rest: ${u.pathname}`);
  const match = filterOf(u.searchParams);
  const method = init.method || "GET";
  const body = init.body ? JSON.parse(init.body) : undefined;
  let out = [];
  if (method === "GET") {
    out = rows.filter(match).map((r) => ({ ...r }));
    const limit = Number(u.searchParams.get("limit"));
    if (limit) out = out.slice(0, limit);
  } else if (method === "PATCH") {
    out = rows.filter(match);
    out.forEach((r) => Object.assign(r, body));
  } else if (method === "POST") {
    const key = u.searchParams.get("on_conflict");
    const hit = key && rows.find((r) => r[key] === body[key]);
    if (hit) Object.assign(hit, body); else rows.push({ ...body });
    out = [hit || body];
  } else if (method === "DELETE") {
    for (let i = rows.length - 1; i >= 0; i--) if (match(rows[i])) rows.splice(i, 1);
  } else throw new Error(`fake rest: ${method}`);
  return new Response(JSON.stringify(out));
};

const { studentQrLinks } = await import("../src/purchases.mjs");
const campus = await import("../src/campus.mjs");
const qrOf = (id) => studentQrLinks([id]).links[0].token;
const req = (token) => ({ headers: { authorization: `Bearer ${token}` } });

test("a forged or edited QR is refused", async () => {
  await assert.rejects(campus.qrLogin({ token: qrOf(20).replace(/^20\./, "21.") }), /not valid/);
  await assert.rejects(campus.qrLogin({}), /not valid/);
});

test("the QR signs the student in view-only: balance and wallet", async () => {
  const r = await campus.qrLogin({ token: qrOf(20) });
  assert.equal(r.viewOnly, true);
  const student = await campus.verifyStudentView(req(r.token));
  assert.equal(student.viewOnly, true);
  const me = await campus.me(student);
  assert.equal(me.person.studentId, "S20");
  assert.equal(me.wallet.balance, 638);
  assert.equal(me.viewOnly, true);
  const w = await campus.wallet(student, { kind: "all" });
  assert.deepEqual(w.rows.map((x) => x.amount), [-120, 500]);
  assert.deepEqual(w.summary, { days: 30, topUps: 500, spent: 120 });
});

test("the view-only token cannot be used for requests, PIN, card freeze or the bot", async () => {
  const { token } = await campus.qrLogin({ token: qrOf(20) });
  await assert.rejects(campus.verifyStudent(req(token)), (e) => e.status === 401);
});

test("an old QR (card since re-issued) opens the student's current record", async () => {
  const r = await campus.qrLogin({ token: qrOf(21) });
  const student = await campus.verifyStudentView(req(r.token));
  assert.equal(student.person.id, 22);
  assert.equal((await campus.me(student)).wallet.balance, 150);
});

test("a full PIN session for the same student is kept; another student's QR replaces it", async () => {
  const full = await campus.activate({ studentId: "S20", uid: "04AABBCCDD", pin: "4826" });
  const current = { ...(await campus.verifyStudent(req(full.token))), token: full.token };
  const same = await campus.qrLogin({ token: qrOf(20) }, current);
  assert.deepEqual([same.token, same.viewOnly], [full.token, false]);
  const other = await campus.qrLogin({ token: qrOf(22) }, current);
  assert.equal(other.viewOnly, true);
  assert.notEqual(other.token, full.token);
  // a full session still reads the wallet through the view route
  assert.equal((await campus.verifyStudentView(req(full.token))).viewOnly, false);
});

test("shared code 000000 sets a first PIN on the current record, but never replaces an existing PIN", async () => {
  const first = await campus.activate({ studentId: "S21", code: "000000", pin: "1357" });
  assert.equal((await campus.verifyStudent(req(first.token))).person.id, 22);
  await assert.rejects(campus.activate({ studentId: "S21", code: "000000", pin: "2468" }), (e) => e.status === 409);
  await assert.rejects(campus.activate({ studentId: "S20", code: "000000", pin: "2468" }), (e) => e.status === 409);
});
