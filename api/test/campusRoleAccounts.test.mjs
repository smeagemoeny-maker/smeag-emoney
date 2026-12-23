import { test } from "node:test";
import assert from "node:assert/strict";
import { CAMPUS_ROLE_ACCOUNTS, accessFor, issueToken, passwordRequired, verifyRequest } from "../src/access.mjs";
import { staffCampuses, staffTypes } from "../src/campus.mjs";

const reqWith = (manager) => ({ headers: { authorization: `Bearer ${issueToken(manager)}` } });

test("role accounts: stay-out / housekeeping / rent a car per the office note (2026-12-23)", () => {
  assert.deepEqual(CAMPUS_ROLE_ACCOUNTS, {
    fumi: ["overnight", "cleaning"],
    aoi: ["overnight"],
    miku: ["overnight", "cleaning", "pickup"],
    doris: ["overnight"],
    anna: ["overnight"],
    choi: ["overnight", "cleaning", "pickup"],
  });
  for (const id of Object.keys(CAMPUS_ROLE_ACCOUNTS)) assert.equal(passwordRequired(id), true, id);
  assert.equal(passwordRequired("key"), false);
});

test("role account: own campus, own request types, no POS / office", () => {
  const access = accessFor({ login_id: "miku", position: "Manager", campus: "Capital" });
  assert.deepEqual(access.stores, []);
  assert.equal(access.office, false);
  assert.equal(access.canPusanPay, false);
  assert.deepEqual(access.campusRequests, { campuses: ["Capital"], types: ["overnight", "cleaning", "pickup"] });
  assert.deepEqual(staffCampuses({ position: "Manager" }, access), ["CAPITAL"]);
  assert.deepEqual(staffTypes(access), ["overnight", "cleaning", "pickup"]);
  assert.deepEqual(accessFor({ login_id: "choi", position: "StoreOrder", campus: "Capital" }).campusRequests.types, ["overnight", "cleaning", "pickup"]);
  // Not a campus (e.g. Head Office) -> no access at all.
  assert.equal(accessFor({ login_id: "aoi", position: "Manager", campus: "Head Office" }), null);
});

test("role account token passes only the request routes", () => {
  const req = reqWith({ id: 99, login_id: "aoi", name: "Aoi", position: "Manager", campus: "Capital" });
  assert.throws(() => verifyRequest(req), /only handle its student requests/);
  assert.deepEqual(verifyRequest(req, { allowRoleAccount: true }).access.campusRequests.types, ["overnight"]);
});

test("key keeps full Capital Manager access", () => {
  const access = accessFor({ login_id: "key", position: "Manager", campus: "Capital" });
  assert.equal(access.office, true);
  assert.equal(access.campusRequests, undefined);
  assert.equal(staffTypes(access), null);
});
