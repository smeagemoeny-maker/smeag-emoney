// Checkout HOLD: office holds a checkout request (deadline + extra amount), the student answers, and approving
// waits for that answer. NO network: one in-memory campus_requests row behind a fake PostgREST.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

let row;
const reset = () => {
  row = { id: 5, person_id: 9, type: "checkout", campus: "Capital", status: "submitted", fee: 0, charge_bank_id: null, staff_note: null,
    payload: { date: "2027-01-09", time: "20:25" }, created_at: "2026-12-24T08:25:00Z", updated_at: null, handled_at: null };
};

globalThis.fetch = async (url, init = {}) => {
  const u = new URL(String(url));
  if (u.pathname === "/rest/v1/campus_requests") {
    const p = u.searchParams;
    const match = (!p.get("id") || p.get("id") === `eq.${row.id}`) &&
      (!p.get("person_id") || p.get("person_id") === `eq.${row.person_id}`) &&
      (!p.get("status") || (p.get("status").startsWith("in.") ? p.get("status").slice(4, -1).split(",").includes(row.status) : p.get("status") === `eq.${row.status}`)) &&
      (!p.get("charge_bank_id") || row.charge_bank_id == null);
    if ((init.method || "GET") === "PATCH") {
      if (!match) return new Response("[]");
      row = { ...row, ...JSON.parse(init.body) };
    }
    return new Response(JSON.stringify(match ? [row] : []));
  }
  throw new Error(`unexpected call: ${init.method || "GET"} ${url}`);
};

const { staffHold, answerHold, staffDecide } = await import("../src/campus.mjs");
const student = { person: { id: 9 } };

test("office holds: reviewing, fee set, deadline saved; approving waits for the student", async () => {
  reset();
  const { request } = await staffHold(["CAPITAL"], 5, { until: "2027-01-08", untilTime: "22:00", fee: 3000, note: "Extra night" }, "mika");
  assert.equal(request.status, "reviewing");
  assert.equal(request.fee, 3000);
  assert.deepEqual([request.payload.hold.until, request.payload.hold.untilTime, request.payload.hold.by], ["2027-01-08", "22:00", "mika"]);
  assert.equal(request.staffNote, "Extra night");
  await assert.rejects(staffDecide(["CAPITAL"], 5, { status: "approved" }, "mika"), /HOLD/);
});

test("student accepts: fee stays, choice saved", async () => {
  reset();
  await staffHold(null, 5, { until: "2027-01-08", fee: 1500 }, "mika");
  const { request } = await answerHold(student, 5, { choice: "accept" });
  assert.equal(request.fee, 1500);
  assert.equal(request.payload.hold.choice, "accept");
  assert.equal(request.payload.date, "2027-01-09", "date asked for is kept");
  await assert.rejects(answerHold(student, 5, { choice: "original" }), /no longer/, "one answer only");
});

test("student picks the original date: date/time become the deadline, no fee", async () => {
  reset();
  await staffHold(null, 5, { until: "2027-01-08", untilTime: "22:00", fee: 1500 }, "mika");
  const { request } = await answerHold(student, 5, { choice: "original" });
  assert.equal(request.fee, 0);
  assert.deepEqual([request.payload.date, request.payload.time], ["2027-01-08", "22:00"]);
});

test("checks: other campus, bad input, other types, someone else's request", async () => {
  reset();
  await assert.rejects(staffHold(["ENCANTO"], 5, { until: "2027-01-08", fee: 1500 }, "x"), /another campus/);
  await assert.rejects(staffHold(null, 5, { until: "", fee: 1500 }, "x"), /checkout date/);
  await assert.rejects(staffHold(null, 5, { until: "2027-01-08", fee: 0 }, "x"), /extra amount/);
  row.type = "graduation";
  await assert.rejects(staffHold(null, 5, { until: "2027-01-08", fee: 1500 }, "x"), /only for checkout/);
  reset();
  await assert.rejects(answerHold(student, 5, { choice: "accept" }), /no longer/, "no hold yet");
  await staffHold(null, 5, { until: "2027-01-08", fee: 1500 }, "x");
  await assert.rejects(answerHold({ person: { id: 77 } }, 5, { choice: "accept" }), /not found/);
});
