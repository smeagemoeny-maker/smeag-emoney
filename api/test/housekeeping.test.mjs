// Housekeeping (request type "cleaning"): next week's Mon-Fri, the Friday 17:00 deadline, campus and slots.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const { _test, hkWeek } = await import("../src/campus.mjs");
const { validatePayload } = _test;
const ph = (s) => Date.parse(`${s}:00+08:00`); // Philippine wall clock -> epoch ms

test("booking is for next week's Monday to Friday", () => {
  const w = hkWeek(ph("2026-12-09T10:00")); // Wednesday
  assert.deepEqual(w.days, ["2026-12-14", "2026-12-15", "2026-12-16", "2026-12-17", "2026-12-18"]);
  assert.equal(w.open, true);
  assert.equal(w.deadline, "2026-12-11 17:00");
});

test("closes Friday 17:00 PH and opens again on Monday for the week after", () => {
  assert.equal(hkWeek(ph("2026-12-11T16:59")).open, true);
  assert.equal(hkWeek(ph("2026-12-11T17:00")).open, false);
  assert.equal(hkWeek(ph("2026-12-13T23:59")).open, false); // Sunday
  const mon = hkWeek(ph("2026-12-14T00:00"));
  assert.equal(mon.open, true);
  assert.equal(mon.days[0], "2026-12-21");
});

const week = hkWeek(ph("2026-12-09T10:00"));
const ok = { campus: "capital", room: "419", date: "2026-12-14", slot: "08:40~09:10" };
const check = (input) => validatePayload("cleaning", input, { week });

test("date must be next week Mon-Fri and the slot one of the sheet's times", () => {
  assert.throws(() => check({ ...ok, date: "2026-12-19" }), /next week/); // Saturday
  assert.throws(() => check({ ...ok, date: "2026-12-10" }), /next week/); // this week
  assert.throws(() => check({ ...ok, slot: "morning" }), /valid time/);
  assert.equal(check({ ...ok, slot: "16:55~17:25" }).slot, "16:55~17:25");
});

test("campus is one of the three, and the room is free text", () => {
  assert.equal(check({ ...ok, campus: "baydream", room: "B-12" }).room, "B-12");
  assert.throws(() => check({ ...ok, campus: "tarlac" }), /valid campus/);
  assert.throws(() => check({ ...ok, room: "" }), /Room is required/);
});

test("closed times (holidays): overlapping slots close, no times = whole day, no dorm = every dorm", async () => {
  const { hkClosedKeys } = await import("../src/campus.mjs");
  const part = hkClosedKeys([{ dorm: "capital", day: "2026-12-14", time_from: "13:00", time_until: "15:00" }]);
  assert.ok(part.has("capital|2026-12-14|13:00~13:30"));
  assert.ok(part.has("capital|2026-12-14|14:45~15:15")); // overlaps 15:00
  assert.ok(!part.has("capital|2026-12-14|15:15~15:45"));
  assert.ok(!part.has("capital|2026-12-14|11:25~12:00"));
  assert.ok(!part.has("encanto|2026-12-14|13:00~13:30"));
  const day = hkClosedKeys([{ dorm: null, day: "2026-12-15", time_from: null, time_until: null }]);
  assert.equal(day.size, 14 * 3);
  assert.ok(day.has("baydream|2026-12-15|08:40~09:10"));
});

test("housekeeping editors: login IDs are trimmed, lower-cased and de-duplicated; Admin may always edit", async () => {
  const { parseLoginIds, canEditHkClosed } = await import("../src/campus.mjs");
  assert.deepEqual(parseLoginIds(" HKmanager, anna;anna\nBob "), ["hkmanager", "anna", "bob"]);
  assert.deepEqual(parseLoginIds(""), []);
  assert.equal(await canEditHkClosed({ position: "Admin", loginId: "x" }), true);
  assert.equal(await canEditHkClosed({ position: "Manager", loginId: "" }), false);
});
