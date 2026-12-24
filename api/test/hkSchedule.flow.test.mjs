// Campus Office › Housekeeping schedule (paper-sheet week view). NO network: in-memory PostgREST.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const calls = [];
globalThis.fetch = async (url) => {
  const u = new URL(String(url));
  calls.push(u);
  if (u.pathname === "/rest/v1/campus_requests") {
    assert.equal(u.searchParams.get("payload->>campus"), "eq.capital");
    return new Response(JSON.stringify([
      { id: 1, status: "approved", name: "CHEN YI", studentid: "A1", payload: { campus: "capital", room: "405", date: "2026-12-28", slot: "08:40~09:10" } },
      { id: 2, status: "submitted", name: "REI", studentid: "B2", payload: { campus: "capital", room: "418", date: "2026-12-28", slot: "09:40~10:10" } },
      { id: 3, status: "approved", name: "OTHER WEEK", studentid: "C3", payload: { campus: "capital", room: "301", date: "2027-01-05", slot: "09:40~10:10" } },
    ]));
  }
  if (u.pathname === "/rest/v1/campus_hk_closed") {
    return new Response(JSON.stringify([
      { dorm: null, day: "2026-12-30", time_from: null, time_until: null, note: "HOLIDAY" },
      { dorm: "encanto", day: "2026-12-29", time_from: null, time_until: null, note: "ENCANTO ONLY" },
    ]));
  }
  throw new Error(`unexpected call: ${url}`);
};

const { staffHkSchedule } = await import("../src/campus.mjs");

test("one dorm's week: bookings by date and slot, closed days with their note", async () => {
  const d = await staffHkSchedule(["CAPITAL"], { week: "2026-12-30", dorm: "encanto" });
  assert.equal(d.dorm, "capital", "Capital staff can't open the Encanto sheet");
  assert.deepEqual(d.dorms, ["capital", "baydream"]);
  assert.deepEqual(d.days, ["2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31", "2027-01-01"], "any day of the week opens its Monday");
  assert.deepEqual(d.bookings.map((b) => [b.room, b.name, b.status]), [["405", "CHEN YI", "approved"], ["418", "REI", "submitted"]]);
  assert.equal(d.closed.filter((c) => c.date === "2026-12-30").length, d.slots.length, "whole day closed");
  assert.ok(d.closed.every((c) => c.date !== "2026-12-29"), "another dorm's closed time is not shown");
  assert.equal(d.closed[0].note, "HOLIDAY");
});

test("admin sees every dorm", async () => {
  const d = await staffHkSchedule(null, { week: "2026-12-28" });
  assert.deepEqual(d.dorms, ["capital", "encanto", "baydream"]);
});
