// E-MAX service (request type "pickup"): which fields are asked per service, the party-size limits and the poster prices.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const { _test, phToday } = await import("../src/campus.mjs");
const { validatePayload, feeFor } = _test;
const day = phToday();
const base = { date: day, time: "10:00", place: "capital", luggage: 1 };
const fee = (input) => feeFor("pickup", null, validatePayload("pickup", input, {}));

test("sending: priced per person by party size (one way 800/600/500/400, round 1200/1000/800/550)", () => {
  const send = (n) => fee({ ...base, service: "sending", trip: "oneway", flight: "5J 123", passengers: n });
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(send), [800, 1200, 1500, 1600, 2000, 2400]);
  const round = (n) => fee({ ...base, service: "sending", trip: "round", flight: "5J 123", passengers: n });
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(round), [1200, 2000, 2400, 2200, 2750, 3300]);
});

test("sending: up to 6 persons, and a flight is required", () => {
  assert.throws(() => validatePayload("pickup", { ...base, service: "sending", trip: "oneway", flight: "5J 1", passengers: 7 }, {}), /from 1 to 6/);
  assert.throws(() => validatePayload("pickup", { ...base, service: "sending", trip: "oneway", passengers: 2 }, {}), /Flight number is required/);
});

test("car service: Club Filipino and south-Cebu day packages", () => {
  const car = (hours) => fee({ ...base, service: "car", hours, dropoff: "encanto", passengers: 4 });
  assert.deepEqual(["club", "south1", "south2", "south2d"].map(car), [2800, 4800, 5800, 8000]);
});

test("car service: priced by the hour, 30-minute step at 1.5 h, up to 6 persons, no flight asked", () => {
  assert.equal(fee({ ...base, service: "car", hours: "1", dropoff: "encanto", passengers: 6 }), 390);
  assert.equal(fee({ ...base, service: "car", hours: "1.5", dropoff: "encanto", passengers: 2 }), 580);
  assert.equal(fee({ ...base, service: "car", hours: "24", dropoff: "encanto", passengers: 2 }), 6000);
  const out = validatePayload("pickup", { ...base, service: "car", hours: "3", dropoff: "encanto", flight: "ignored", passengers: 2 }, {});
  assert.equal(out.flight, undefined);
  assert.throws(() => validatePayload("pickup", { ...base, service: "car", hours: "3", dropoff: "encanto", passengers: 7 }, {}), /from 1 to 6/);
  assert.throws(() => validatePayload("pickup", { ...base, service: "car", hours: "2.5", dropoff: "encanto", passengers: 2 }, {}), /valid hours/);
});

test("drop-off is no longer a service", () => {
  assert.throws(() => validatePayload("pickup", { ...base, service: "dropoff", passengers: 3 }, {}));
});

test("a service must be chosen", () => {
  assert.throws(() => validatePayload("pickup", { ...base, passengers: 1 }, {}), /Service is required/);
});

test("pickup time is on the half hour", () => {
  const car = (time) => validatePayload("pickup", { ...base, time, service: "car", hours: "2", dropoff: "encanto", passengers: 2 }, {});
  assert.equal(car("09:30").time, "09:30");
  assert.equal(car("14:00").time, "14:00");
  assert.throws(() => car("15:43"), /30-minute mark/);
});

test("car service: drop-off time is worked out from pickup date, time and hours", () => {
  const car = (hours, time = "09:00") => validatePayload("pickup", { ...base, time, service: "car", hours, dropoff: "encanto", passengers: 2, dropTime: "forged" }, {}).dropTime;
  const next = (n) => new Date(Date.parse(day) + n * 864e5).toISOString().slice(0, 10);
  assert.equal(car("2"), `${day} 11:00`);
  assert.equal(car("1.5", "22:30"), `${next(1)} 00:00`);
  assert.equal(car("south1", "05:00"), `${day} 15:00`);
  assert.equal(car("club"), `${day} 16:00`);
  assert.equal(car("south2d", "06:00"), `${next(1)} 12:00`);
  const send = validatePayload("pickup", { ...base, service: "sending", trip: "oneway", flight: "5J 1", passengers: 1, dropTime: "x" }, {});
  assert.equal(send.dropTime, undefined);
});

test("car service: drop-off is one of the three campuses, or Other with a typed place", () => {
  const car = (extra) => validatePayload("pickup", { ...base, service: "car", hours: "2", passengers: 2, ...extra }, {});
  assert.equal(car({ dropoff: "baydream", dropoffOther: "ignored" }).dropoffOther, undefined);
  assert.equal(car({ dropoff: "other", dropoffOther: "SM Seaside" }).dropoffOther, "SM Seaside");
  assert.throws(() => car({ dropoff: "other" }), /Other drop-off place is required/);
  assert.throws(() => car({ dropoff: "IT Park" }));
});

test("E-MAX: optional companion names", () => {
  const car = { ...base, service: "car", hours: "club", dropoff: "capital", passengers: 3 };
  assert.equal(validatePayload("pickup", car, {}).companionNames, undefined);
  assert.match(validatePayload("pickup", { ...car, companionNames: "Kim Minsu\nLee Jiwon" }, {}).companionNames, /Lee Jiwon/);
});
