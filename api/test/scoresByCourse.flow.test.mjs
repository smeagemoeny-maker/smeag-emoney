// Campus Office › Scores › By course. NO network: in-memory PostgREST.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const calls = [];
globalThis.fetch = async (url) => {
  const u = new URL(String(url));
  calls.push(u);
  if (u.pathname === "/rest/v1/person") {
    assert.match(u.searchParams.get("s_date"), /^lte\./);
    assert.match(u.searchParams.get("e_date"), /^gte\./);
    return new Response(JSON.stringify([
      { id: 1, uid: null, studentid: "A1", name: "KIM MINJI", campus: "Capital", s_date: "2026-11-02", e_date: "2027-01-29" },
      { id: 2, uid: null, studentid: "B2", name: "LEE JUN", campus: "Capital", s_date: "2026-11-02", e_date: "2027-01-29" },
      { id: 3, uid: "G0001", studentid: "C3", name: "OLD CARD", campus: "Capital", s_date: "2026-11-02", e_date: "2027-01-29" },
      { id: 4, uid: null, studentid: "D4", name: "PARK SO", campus: "Capital", s_date: "2026-11-02", e_date: "2027-01-29" },
    ]));
  }
  if (u.pathname === "/rest/v1/person_import") {
    return new Response(JSON.stringify([
      { person_id: 1, course: "IELTS 6.0", imported_at: "2026-11-01T00:00:00Z" },
      { person_id: 2, course: "ESL", imported_at: "2026-11-01T00:00:00Z" },
      { person_id: 1, course: "ESL", imported_at: "2026-10-01T00:00:00Z" }, // older import: ignored
    ]));
  }
  if (u.pathname === "/rest/v1/campus_scores") {
    return new Response(JSON.stringify([
      { studentid: "A1", test: "IELTS", test_date: "2026-12-17", listening: "6.5", reading: "7", writing: "6", speaking: "6.5", overall: "6.5" },
      { studentid: "A1", test: "IELTS", test_date: "2026-12-10", listening: "6", reading: "6", writing: "6", speaking: "6", overall: "6" },
    ]));
  }
  throw new Error(`unexpected call: ${url}`);
};

const { staffScoresByCourse } = await import("../src/campus.mjs");

test("current students grouped by course, latest mock test each, no-course group last", async () => {
  const d = await staffScoresByCourse(["CAPITAL"]);
  assert.equal(d.students, 3, "released card (G uid) is left out");
  assert.deepEqual(d.groups.map((g) => g.course), ["ESL", "IELTS 6.0", null]);
  const ielts = d.groups[1].students[0];
  assert.equal(ielts.name, "KIM MINJI");
  assert.deepEqual(ielts.latest, { test: "IELTS", date: "2026-12-17", listening: 6.5, reading: 7, writing: 6, speaking: 6.5, overall: 6.5 });
  assert.equal(d.groups[0].students[0].latest, null);
  assert.equal(d.groups[2].students[0].name, "PARK SO");
  assert.ok(calls.find((u) => u.pathname === "/rest/v1/person").searchParams.get("campus").startsWith("in."), "limited to the staff campus");
});
