// Passport -> My Balance, with NO network: fake smeadmin + in-memory PostgREST (any other URL fails).
// Covers: PASSPORT SYNC links current students by name + start date, the student opens the page with the
// passport, wrong passports are counted per IP, SET PASSPORT by hand, nothing stores the full number.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";
process.env.PASSPORT_HMAC_SECRET = "test-secret-0123456789abcdef";
process.env.SMEADMIN_LOGIN_ID = "bot";
process.env.SMEADMIN_PASSWORD = "pw";
process.env.SMEADMIN_BASE_URL = "http://sme.test/gnuboard4";

const later = new Date(Date.now() + 30 * 86400e3).toISOString().slice(0, 10);
const past = "2020-01-31";

const sme = {
  students: {
    "KIM MINJI": [{ no: 501, start: "2026-10-01" }, { no: 502, start: "2026-11-02" }],
    "SATO YUKI": [{ no: 601, start: "2026-11-09" }],
    "NO PASSPORT": [{ no: 701, start: "2026-11-09" }],
  },
  passport: { 501: "M11111111", 502: "m 1234-5678", 601: "TK7654321", 701: "" },
  requests: [],
};

function smeHtml(url) {
  const u = new URL(url);
  const p = u.pathname.replace("/gnuboard4/", "");
  sme.requests.push(`${p}${u.search}`);
  if (p === "adm/student_list.php") {
    const name = u.searchParams.get("stx");
    const list = sme.students[name] || [];
    return `<table>${list.map((s) => `<tr><td><input type="checkbox" name="checked_id[]" value="${s.no}"></td><td>a</td><td>KOR</td>
      <td>${name}</td><td>${name}</td><td>2000-01-02</td><td>26</td><td>F</td><td>2026-10-01</td>
      <td>${s.start}</td><td>${s.start}</td><td>-</td><td>${later}</td><td>4w</td><td>ok</td><td>ESL</td></tr>`).join("")}</table>`;
  }
  if (p === "adm/student_modify.php") {
    const no = u.searchParams.get("modify_no");
    return `<input name="s_jumin" value='2000-01-02'><input name="s_addr" value='${sme.passport[no]}'><input name="e_name" value='X'>
      <script>alert("Passport Number Field Error!")</script>`;
  }
  if (p === "bbs/login_check.php") return "<script>location.replace('/gnuboard4/adm/index.php');</script>";
  if (p === "bbs/logout.php") return "bye";
  throw new Error(`fake smeadmin: unexpected ${p}`);
}

const tables = {
  student_identity: [],
  person: [
    { id: 10, uid: null, studentid: "S10", name: "KIM MINJI", campus: "Capital", totalmoney: 638, s_date: "2026-11-02", e_date: later },
    { id: 11, uid: null, studentid: "S11", name: "SATO YUKI", campus: "Encanto", totalmoney: 100, s_date: "2026-11-09", e_date: later },
    { id: 12, uid: null, studentid: "S12", name: "NOT ON SMEADMIN", campus: "Capital", totalmoney: 5, s_date: "2026-11-09", e_date: later },
    { id: 13, uid: null, studentid: "S13", name: "NO PASSPORT", campus: "Capital", totalmoney: 5, s_date: "2026-11-09", e_date: later },
    { id: 14, uid: null, studentid: "S14", name: "GRADUATED", campus: "Capital", totalmoney: 0, s_date: "2019-12-01", e_date: past },
  ],
};
let idSeq = 1;

function filterOf(params) {
  const f = [];
  for (const [k, v] of params) {
    if (["select", "order", "limit"].includes(k)) continue;
    const m = /^(eq|in|gte|gt)\.(.*)$/.exec(v);
    if (!m) throw new Error(`fake rest: filter ${k}=${v}`);
    f.push([k, m[1], m[1] === "in" ? m[2].replace(/^\(|\)$/g, "").split(",") : m[2]]);
  }
  return (row) => f.every(([k, op, val]) => {
    const c = row[k];
    if (op === "eq") return String(c).toLowerCase() === String(val).toLowerCase();
    if (op === "in") return val.includes(String(c));
    if (op === "gt") return Number(c) > Number(val);
    return String(c) >= String(val);
  });
}

globalThis.fetch = async (url, init = {}) => {
  const s = String(url);
  if (s.startsWith("http://sme.test/")) return new Response(smeHtml(s), { headers: { "set-cookie": "PHPSESSID=x" } });
  if (!s.startsWith("http://supabase.test/rest/v1/")) throw new Error(`unexpected network call: ${s}`);
  const u = new URL(s);
  const rows = tables[u.pathname.replace("/rest/v1/", "")];
  if (!rows) throw new Error(`fake rest: ${u.pathname}`);
  const match = filterOf(u.searchParams);
  const method = init.method || "GET";
  const body = init.body ? JSON.parse(init.body) : undefined;
  let out = null;
  if (method === "GET") {
    out = rows.filter(match).map((r) => ({ ...r }));
    const limit = Number(u.searchParams.get("limit"));
    if (u.searchParams.get("order") === "id.asc") out.sort((a, b) => a.id - b.id);
    if (limit) out = out.slice(0, limit);
  } else if (method === "PATCH") rows.filter(match).forEach((r) => Object.assign(r, body));
  else if (method === "POST") rows.push({ id: idSeq++, ...body });
  else throw new Error(`fake rest: ${method}`);
  return new Response(out === null ? "" : JSON.stringify(out));
};

const pp = await import("../src/studentPassport.mjs");
const personOf = (hashRow) => hashRow?.person_id;

test("PASSPORT SYNC links current students by name + start date, skips graduates", async () => {
  const r = await pp.syncBatch({}, "kenneth");
  assert.equal(r.done, true);
  assert.equal(r.linked, 2);
  assert.deepEqual(r.noMatch, ["NOT ON SMEADMIN"]);
  assert.deepEqual(r.noPassport, ["NO PASSPORT"]);
  assert.equal(r.errors.length, 0);
  assert.ok(sme.requests.includes("adm/student_modify.php?mode=modify&modify_no=502"), "registration with the same start date");
  assert.ok(!sme.requests.some((q) => /GRADUATED/.test(q)), "ended courses are not looked up");
  assert.equal(tables.student_identity.length, 2);
  assert.ok(!JSON.stringify(tables).includes("12345678"), "full passport must not be stored");
  assert.equal(tables.student_identity.find((i) => i.person_id === 10).passport_last4, "5678");
  // a second run has nothing left to link
  const again = await pp.syncBatch({}, "kenneth");
  assert.equal(again.linked, 0);
});

test("student opens My Balance with the passport (any spacing / case)", async () => {
  const d = await pp.byPassport({ passport: "m1234 5678" }, "1.1.1.1");
  assert.equal(d.person.name, "KIM MINJI");
  assert.equal(d.person.balance, 638);
  assert.deepEqual(d.receipts, []);
});

test("unknown passports are refused and limited per IP", async () => {
  await assert.rejects(pp.byPassport({ passport: "ab" }, "2.2.2.2"), /6-12/);
  for (let i = 0; i < 10; i++) await assert.rejects(pp.byPassport({ passport: `ZZ00000${i}` }, "2.2.2.2"), /not registered/);
  await assert.rejects(pp.byPassport({ passport: "TK7654321" }, "2.2.2.2"), /Too many tries/);
  // another IP is not blocked, and a correct passport works there
  const d = await pp.byPassport({ passport: "TK7654321" }, "3.3.3.3");
  assert.equal(d.person.name, "SATO YUKI");
});

test("SET PASSPORT by hand links (or moves) a passport to the chosen student", async () => {
  const r = await pp.setPassport(12, { passport: "P0000123" }, "kenneth");
  assert.equal(r.result, "linked");
  assert.equal((await pp.byPassport({ passport: "P0000123" }, "4.4.4.4")).person.name, "NOT ON SMEADMIN");
  const moved = await pp.setPassport(13, { passport: "P0000123" }, "kenneth");
  assert.equal(moved.result, "moved");
  assert.equal(personOf(tables.student_identity.find((i) => i.passport_last4 === "0123")), 13);
  await assert.rejects(pp.setPassport(999, { passport: "P0000123" }, "kenneth"), /not found/);
});
