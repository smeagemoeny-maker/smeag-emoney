import assert from "node:assert/strict";
import test from "node:test";

process.env.STUDENT_QR_SECRET = "test-secret";
const { studentQrLinks, studentPurchasesByQr } = await import("../src/purchases.mjs");

test("QR links are stable per student and differ between students", () => {
  const a = studentQrLinks([12, "12", 13]).links;
  assert.equal(a[0].token, a[1].token);
  assert.notEqual(a[0].token, a[2].token);
  assert.match(a[0].token, /^12\.[A-Za-z0-9_-]{22}$/);
});

test("QR links reject bad ids", () => {
  assert.throws(() => studentQrLinks([]), /at least one/);
  assert.throws(() => studentQrLinks(["x"]), /Invalid student id/);
  assert.throws(() => studentQrLinks([0]), /Invalid student id/);
});

test("a forged or edited QR token is refused before any DB call", async () => {
  const { token } = studentQrLinks([12]).links[0];
  const otherId = token.replace(/^12\./, "13.");
  await assert.rejects(studentPurchasesByQr({ token: otherId }), /not valid/);
  await assert.rejects(studentPurchasesByQr({ token: "12.short" }), /not valid/);
  await assert.rejects(studentPurchasesByQr({}), /not valid/);
});
