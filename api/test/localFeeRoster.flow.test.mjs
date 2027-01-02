// CALC local fee list (Excel) with NO network: global fetch is an in-memory PostgREST, any other URL fails.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const tables = {
  person: [
    { id: 5, uid: "04aa11", name: "OLD HOLDER", campus: "Capital", s_date: "2026-01-01" },
    { id: 7, uid: "04aa11", name: "Gildong Hong", campus: "Capital", s_date: "2027-01-04" },
    { id: 8, uid: "04bb22", name: "KIM OTHER", campus: "Capital", s_date: "2027-01-04" },
  ],
  local_fee_roster: [],
};
let seq = 0, calls = [];

const ops = { eq: (c, v) => String(c) === v, gte: (c, v) => String(c) >= v, lte: (c, v) => String(c) <= v, is: (c) => c == null };
function matcher(params) {
  const f = [];
  for (const [k, v] of params) {
    if (["select", "order", "limit", "on_conflict"].includes(k)) continue;
    const m = /^(eq|gte|lte|is)\.(.*)$/.exec(v);
    if (!m) throw new Error(`fake rest: filter ${k}=${v}`);
    f.push((row) => ops[m[1]](row[k], m[2]));
  }
  return (row) => f.every((fn) => fn(row));
}
globalThis.fetch = async (url, init = {}) => {
  const u = new URL(String(url));
  if (u.host !== "supabase.test") throw new Error(`unexpected network call: ${url}`);
  const path = u.pathname.replace("/rest/v1/", ""), rows = tables[path], method = init.method || "GET";
  const body = init.body ? JSON.parse(init.body) : null, hit = rows.filter(matcher(u.searchParams));
  calls.push(`${method} ${path}`);
  let out = null;
  if (method === "GET") out = structuredClone(hit).sort((a, b) => (u.searchParams.get("order")?.startsWith("id.desc") ? b.id - a.id : a.id - b.id));
  else if (method === "PATCH") { hit.forEach((r) => Object.assign(r, body)); out = structuredClone(hit); }
  else for (const r of body) rows.push({ id: ++seq, person_id: null, ...r });
  return new Response(out ? JSON.stringify(out) : "", { status: 200 });
};

const ro = await import("../src/localFeeRoster.mjs");
const capital = { cafeCampuses: ["Capital"] }, encanto = { cafeCampuses: ["Encanto"] };
const future = (n) => new Date(Date.now() + n * 86400000).toISOString().slice(0, 10);
const row = (o) => ({ no: "1", extend: false, name: "HONG, GILDONG", nameKo: "홍길동", room: "531", course: "ESL", startDate: future(0), endDate: future(54), weeks: 8,
  stayDays: 54, ssp: true, dorm: true, pickup: true, visa: true, books: 0, excelTotal: 26300, note: "", ...o });
const file = (rows, o) => ({ campus: "Capital", fileName: "t.xlsx", rows, ...o });

test("names: word order, commas, (family) and spacing", () => {
  assert.equal(ro.nameScore("HONG, GILDONG", "Gildong Hong(family)"), 3);
  assert.equal(ro.nameScore("CHULSUPARK", "PARK CHULSU"), 2);
  assert.equal(ro.nameScore("KIM AAA(가나다)", "KIM BBB(family)"), 1);
  assert.equal(ro.nameScore("LEE A", "PARK A"), 0);
  assert.equal(ro.nameScore("홍길순(family)", "홍길순"), 3);
});

test("import: dry run writes nothing, save adds, same file again changes nothing", async () => {
  const rows = [row(), row({ no: "2", name: "KIM AAA(GND)", weeks: 4, pickup: false })];
  const dry = await ro.importRows(file(rows, { dryRun: true }), "fumi", capital);
  assert.equal(dry.added.length, 2);
  assert.equal(dry.saved, false);
  assert.equal(tables.local_fee_roster.length, 0);
  assert.equal((await ro.importRows(file(rows), "fumi", capital)).saved, true);
  assert.equal(tables.local_fee_roster.length, 2);
  const again = await ro.importRows(file(rows), "fumi", capital);
  assert.deepEqual([again.added.length, again.changed.length, again.unchanged], [0, 0, 2]);
});

test("link: the current card holder, once; a second card is refused; re-upload keeps the link", async () => {
  const c = await ro.forCard("04AA11", capital);
  assert.equal(c.linked, null);
  assert.equal(c.person.startDate, "2027-01-04");
  assert.deepEqual(c.candidates.map((x) => x.name), ["HONG, GILDONG"]);
  await ro.link(c.candidates[0].id, { uid: "04AA11" }, "fumi", capital);
  assert.equal(tables.local_fee_roster[0].person_id, 7);
  assert.equal((await ro.forCard("04AA11", capital)).linked.weeks, 8);
  await assert.rejects(() => ro.link(c.candidates[0].id, { uid: "04BB22" }, "fumi", capital), /already linked/);

  const moved = await ro.importRows(file([row({ startDate: future(2), weeks: 12, excelTotal: 36200 })]), "aoi", capital);
  assert.equal(moved.changed.length, 1);
  assert.match(moved.changed[0].diff.join(), /weeks: 8 → 12/);
  const after = await ro.forCard("04AA11", capital);
  assert.equal(after.linked.weeks, 12);
  assert.equal(tables.local_fee_roster.length, 2);
});

test("extension row is another stay; linking it releases the first one; unlink", async () => {
  await ro.importRows(file([row({ extend: true, ssp: false, pickup: false, visa: false, weeks: 4 })]), "aoi", capital);
  const ext = tables.local_fee_roster.find((r) => r.kind === "EXTEND");
  await ro.link(ext.id, { uid: "04AA11" }, "aoi", capital);
  assert.equal(tables.local_fee_roster.filter((r) => r.person_id === 7).length, 1);
  assert.equal((await ro.forCard("04AA11", capital)).linked.extend, true);
  await ro.unlink(ext.id, "aoi", capital);
  assert.equal((await ro.forCard("04AA11", capital)).linked, null);
});

test("bad rows stop the save; campus scope", async () => {
  const bad = [row({ name: "NEW ONE" }), row({ no: "9", name: "BAD ONE", ssp: undefined }), row({ no: "10", name: "BAD DAY", endDate: "2027-02-30" })];
  const dry = await ro.importRows(file(bad, { dryRun: true }), "k", capital);
  assert.equal(dry.errors.length, 2);
  const n = tables.local_fee_roster.length;
  await assert.rejects(() => ro.importRows(file(bad), "k", capital), /Correct the file first/);
  await assert.rejects(() => ro.importRows(file([row(), row()]), "k", capital), /twice/);
  assert.equal(tables.local_fee_roster.length, n);
  await assert.rejects(() => ro.importRows(file([row()]), "k", encanto), /cannot handle Capital/);
  assert.equal((await ro.search("홍길동", encanto)).rows.length, 0);
  assert.ok((await ro.search("531", capital)).rows.length > 0);
  await assert.rejects(() => ro.link(tables.local_fee_roster[0].id, { uid: "04AA11" }, "k", encanto), /cannot handle/);
});

test("no payment table is ever written", () => {
  assert.ok(!calls.some((c) => /^(POST|PATCH|DELETE) (?!local_fee_roster)/.test(c)), calls.join());
});
