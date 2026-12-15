// Stay-out permission (request type "overnight"): leave/return date + time, contact kind + id, optional attachment.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const { _test, phToday } = await import("../src/campus.mjs");
const { validatePayload } = _test;
const day = phToday();
const next = new Date(Date.parse(day) + 864e5).toISOString().slice(0, 10);
const person = { id: 42 };
const base = {
  campus: "capital", room: "512", passportName: "KIM MINSU", nationality: "Korea", stayNight: "saturday", travelTo: "bohol",
  stayPlace: "Bohol Beach Resort, Panglao", earlyGo: "no", leaveDate: day, leaveTime: "18:00", returnDate: next, returnTime: "20:30", contactType: "kakao", contact: "smeag_kim" };
const check = (extra) => validatePayload("overnight", { ...base, ...extra }, { person });

test("leave and return need a date and a half-hour time, and the return comes after the leave", () => {
  assert.equal(check({}).returnTime, "20:30");
  assert.throws(() => check({ leaveTime: "" }), /Leave time is required/);
  assert.throws(() => check({ returnTime: "20:15" }), /30-minute mark/);
  assert.throws(() => check({ returnDate: day, returnTime: "17:30" }), /after the leave/);
  assert.equal(check({ returnDate: day, returnTime: "23:00" }).returnDate, day);
});

test("contact can be a phone number or a messenger id", () => {
  assert.equal(check({ contactType: "wechat", contact: "kim_wx" }).contact, "kim_wx");
  assert.equal(check({ contactType: "phone", contact: "+63 917 123 4567" }).contact, "+63 917 123 4567");
  assert.throws(() => check({ contactType: "phone", contact: "kakao id" }), /phone number/);
  assert.throws(() => check({ contactType: "fax" }), /valid contact/);
});

test("an attachment must be a file this student uploaded", () => {
  assert.equal(check({}).attachment, undefined);
  assert.equal(check({ attachment: "42/20261209151500_ab12cd34.jpg" }).attachment, "42/20261209151500_ab12cd34.jpg");
  assert.throws(() => check({ attachment: "7/20261209151500_ab12cd34.jpg" }), /Attach the file again/);
  assert.throws(() => check({ attachment: "42/../secret.pdf" }), /Attach the file again/);
});

test("stay-out night and destination: 'other' asks for the text, the listed choices do not", () => {
  assert.equal(check({}).stayNightOther, undefined);
  assert.throws(() => check({ stayNight: "other" }), /which night/);
  assert.equal(check({ stayNight: "other", stayNightOther: "Holiday Monday" }).stayNightOther, "Holiday Monday");
  assert.throws(() => check({ travelTo: "other" }), /Other destination is required/);
  assert.equal(check({ travelTo: "other", travelToOther: "Siquijor" }).travelToOther, "Siquijor");
  assert.throws(() => check({ travelTo: "manila" }), /valid travel destination/);
  assert.throws(() => check({ earlyGo: "" }), /Early go permission is required/);
  assert.throws(() => check({ passportName: "" }), /as on passport/);
});
