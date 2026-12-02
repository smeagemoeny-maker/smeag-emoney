// /student/ lookup by student ID (no PIN). NO network: in-memory PostgREST.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const later = new Date(Date.now() + 30 * 86400e3).toISOString().slice(0, 10);
const person = [
  { id: 30, uid: null, studentid: "AB12CD34E", name: "KIM MINJI", campus: "Capital", totalmoney: 638, s_date: "2026-11-02", e_date: later },
  { id: 31, uid: "G04OLD", studentid: "S77", name: "SATO YUKI", campus: "Encanto", totalmoney: 0, s_date: "2026-11-09", e_date: "2026-11-20" },
  { id: 32, uid: null, studentid: "S77", name: "SATO YUKI", campus: "Encanto", totalmoney: 150, s_date: "2026-11-09", e_date: later },
];
globalThis.fetch = async (url) => {
  const u = new URL(String(url));
  if (u.origin !== "http://supabase.test" || u.pathname !== "/rest/v1/person") throw new Error(`unexpected call: ${url}`);
  const want = /^ilike\.(.*)$/.exec(u.searchParams.get("studentid") || "")?.[1];
  assert.ok(want, "looks up by studentid (case-insensitive)");
  return new Response(JSON.stringify(person.filter((p) => p.studentid.toLowerCase() === want.toLowerCase())));
};

const { studentPurchasesById } = await import("../src/purchases.mjs");

test("student ID opens balance (any case / spacing)", async () => {
  const d = await studentPurchasesById({ studentId: " ab12 cd34e " }, "1.1.1.1");
  assert.equal(d.person.name, "KIM MINJI");
  assert.equal(d.person.balance, 638);
  assert.deepEqual(d.receipts, []);
});

test("re-issued card: the current record, not the released one", async () => {
  const d = await studentPurchasesById({ studentId: "S77" }, "1.1.1.1");
  assert.equal(d.person.balance, 150);
});

test("bad input is refused; unknown IDs are limited per IP", async () => {
  await assert.rejects(studentPurchasesById({ studentId: "" }, "2.2.2.2"), /Enter your student ID/);
  await assert.rejects(studentPurchasesById({ studentId: "a*b" }, "2.2.2.2"), /Enter your student ID/);
  for (let i = 0; i < 10; i++) await assert.rejects(studentPurchasesById({ studentId: `NOPE${i}` }, "2.2.2.2"), /not registered/);
  await assert.rejects(studentPurchasesById({ studentId: "S77" }, "2.2.2.2"), /Too many tries/);
  assert.equal((await studentPurchasesById({ studentId: "S77" }, "3.3.3.3")).person.balance, 150);
});
