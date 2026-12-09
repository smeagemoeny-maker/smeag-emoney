// Room change fee, clinic (date only, Mon-Sat), balance refund (weekday office hours), car rental gone.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const { _test, phToday, REQUEST_TYPES } = await import("../src/campus.mjs");
const { validatePayload, feeFor } = _test;
const today = phToday();
// The next day on or after today with this weekday (0 = Sunday).
const nextDow = (dow) => { for (let k = 0; k < 7; k++) { const d = new Date(Date.parse(today) + k * 864e5); if (d.getUTCDay() === dow) return d.toISOString().slice(0, 10); } };

test("room change costs a flat 500", () => {
  assert.equal(feeFor("room_change", null, {}), 500);
  assert.equal(REQUEST_TYPES.room_change.pricing.flat, 500);
});

test("clinic: a day from Monday to Saturday, no time", () => {
  assert.ok(!REQUEST_TYPES.clinic.fields.some((f) => f.kind === "time" || f.name === "slot"));
  assert.equal(validatePayload("clinic", { date: nextDow(6), symptoms: "fever" }, {}).date, nextDow(6));
  assert.throws(() => validatePayload("clinic", { date: nextDow(0), symptoms: "fever" }, {}), /Monday to Saturday/);
  assert.throws(() => validatePayload("clinic", { date: nextDow(1) }, {}), /required/);
});

test("refund: a weekday between 08:30 and 16:30", () => {
  const mon = nextDow(1);
  assert.equal(validatePayload("refund", { date: mon, time: "08:30" }, {}).time, "08:30");
  assert.equal(validatePayload("refund", { date: mon, time: "16:30" }, {}).time, "16:30");
  assert.throws(() => validatePayload("refund", { date: mon, time: "17:00" }, {}), /08:30 to 16:30/);
  assert.throws(() => validatePayload("refund", { date: mon, time: "08:00" }, {}), /08:30 to 16:30/);
  assert.throws(() => validatePayload("refund", { date: nextDow(6), time: "10:00" }, {}), /weekday/);
  assert.throws(() => validatePayload("refund", { date: nextDow(0), time: "10:00" }, {}), /weekday/);
});

test("car rental is no longer a request type (E-MAX covers it)", () => {
  assert.equal(REQUEST_TYPES.car_rental, undefined);
});

test("review reward: a web link is required; staff pick one of two rewards", () => {
  const person = { id: 42 };
  const ok = validatePayload("review", { platform: "google", link: "https://maps.app.goo.gl/abc123" }, { person });
  assert.equal(ok.link, "https://maps.app.goo.gl/abc123");
  assert.throws(() => validatePayload("review", { platform: "google", link: "not a link" }, { person }), /web link/);
  assert.throws(() => validatePayload("review", { platform: "google", link: "javascript:alert(1)" }, { person }), /web link/);
  assert.throws(() => validatePayload("review", { platform: "google" }, { person }), /required/);
  assert.deepEqual(REQUEST_TYPES.review.rewards.map((r) => r.value), ["electricity30", "freeNight"]);
  assert.equal(REQUEST_TYPES.review.group, "departure");
  assert.equal(feeFor("review", null, ok), 0);
});
