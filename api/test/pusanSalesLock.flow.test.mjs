// Pusan Mart: who may change what on a product, and locked sales / settlement records (2026-12-29).
// No network: global fetch is an in-memory PostgREST.
import test from "node:test";
import assert from "node:assert/strict";

process.env.SUPABASE_URL = "http://supabase.test";
process.env.SUPABASE_SERVICE_KEY = "test-key";

const calls = [];
let reply = () => [];
globalThis.fetch = async (url, init = {}) => {
  const u = new URL(String(url));
  assert.equal(u.host, "supabase.test");
  const call = { method: init.method || "GET", path: u.pathname.replace("/rest/v1/", ""), params: u.searchParams, body: init.body ? JSON.parse(init.body) : undefined };
  calls.push(call);
  return new Response(JSON.stringify(reply(call)), { status: 200 });
};
const { accessFor, allowedProductChanges } = await import("../src/access.mjs");
const office = await import("../src/office.mjs");
const back = await import("../src/backofficeSupabase.mjs");

const capital = accessFor({ login_id: "pscapital", position: "Manager", campus: "Pusan Mart" });
const encanto = accessFor({ login_id: "psencanto", position: "Manager", campus: "Pusan Mart Encanto" });
const psmart = accessFor({ login_id: "psmart", position: "Admin", campus: "Pusan Mart" });
const head = accessFor({ login_id: "kenneth", position: "Admin", campus: "Head Office" });
const item = { id: 1, campus: "PUSAN MART", sMenu: "RAMEN", payment: 100, cost: 70, stock: 10, minStock: 5, barcode: null };
const denied = (status) => (e) => (e.status ?? e.statusCode) === status;

test("store staff: cost and price yes, quantity and everything else no", () => {
  assert.deepEqual(allowedProductChanges(capital, item, { payment: 120, cost: 80 }), { payment: 120, cost: 80 });
  assert.deepEqual(allowedProductChanges(encanto, { ...item, campus: "PUSAN MART ENCANTO" }, { cost: 75 }), { cost: 75 });
  assert.throws(() => allowedProductChanges(capital, item, { stock: 11 }), denied(403));
  assert.throws(() => allowedProductChanges(capital, item, { payment: 120, stock: 0 }), denied(403));
  for (const body of [{ sMenu: "X" }, { barcode: "123" }, { minStock: 1 }]) assert.throws(() => allowedProductChanges(capital, item, body), denied(403));
  assert.throws(() => allowedProductChanges(capital, { ...item, campus: "PUSAN MART ENCANTO" }, { cost: 75 }), denied(403));
});

test("psmart: all but the quantity; Head Office: quantity too", () => {
  assert.deepEqual(allowedProductChanges(psmart, item, { sMenu: "RAMEN 2", stock: 10 }), { sMenu: "RAMEN 2" });
  assert.throws(() => allowedProductChanges(psmart, item, { stock: 9 }), denied(403));
  assert.deepEqual(allowedProductChanges(head, item, { stock: 9 }), { stock: 9 });
});

test("price rules: cost above 0, price not below cost", () => {
  assert.throws(() => allowedProductChanges(capital, item, { cost: 0 }), denied(400));
  assert.throws(() => allowedProductChanges(capital, item, { cost: null }), denied(400));
  assert.throws(() => allowedProductChanges(capital, item, { cost: 101 }), denied(400));
  assert.throws(() => allowedProductChanges(capital, item, { payment: 60 }), denied(400));
});

test("a campus mart product is not affected", () => {
  const own = accessFor({ login_id: "x", position: "Manager", campus: "Capital" });
  assert.deepEqual(allowedProductChanges(own, { ...item, campus: "Capital" }, { stock: 3, payment: 1 }), { stock: 3, payment: 1 });
});

test("office cannot edit / delete / move a Pusan Mart sale", async () => {
  for (const category of ["Pusan Mart Mart", "Pusan Mart Encanto Mart", "Pusan Mart"]) {
    reply = () => [{ id: 5, category }];
    calls.length = 0;
    await assert.rejects(office.updateBank(5, { quantity: 1 }), denied(409));
    await assert.rejects(office.deleteBank(5), denied(409));
    assert.ok(calls.every((c) => c.method === "GET"));
  }
  reply = (c) => (c.path.startsWith("rpc/") ? c.body.p_ids.length : [{ id: 5, category: "Pusan Mart Mart" }, { id: 6, category: "Cafe" }]);
  calls.length = 0;
  assert.deepEqual(await office.transDataMove([5, 6]), { moved: 1, kept: 1, atomic: true });
  assert.deepEqual(calls.at(-1).body.p_ids.map(Number), [6]);
});

test("Pusan Pay daily cost: first entry only", async () => {
  reply = (c) => (c.method === "GET" ? [{ day: "2026-11-20", cost: 365 }] : []);
  calls.length = 0;
  await assert.rejects(back.savePusanmartCost("2026-11-20", { cost: 400 }, "psmart"), denied(409));
  await assert.rejects(back.savePusanmartCost("2026-11-20", { cost: null }, "psmart"), denied(409));
  assert.ok(calls.every((c) => c.method === "GET"));
  reply = (c) => (c.method === "GET" ? [] : [{ ...c.body }]);
  assert.equal((await back.savePusanmartCost("2026-11-21", { cost: 400 }, "psmart")).cost, 400);
});

test("daily report uses the cost and list price of the sale, not today's list", async () => {
  reply = (c) => {
    if (c.path === "store_menus") return [{ s_menu: "RAMEN", payment: 120, cost: 80 }];
    if (c.path !== "bank") return [];
    const select = c.params.get("select");
    if (select === "id,unit_cost") return [{ id: 1, unit_cost: 70 }];
    if (select === "id,list_price") return [{ id: 1, list_price: 100 }];
    return [{ id: 1, category: "Pusan Mart Mart", subcategory: "RAMEN", quantity: 2, payment: 200, order: "o1", transaction_date: "2026-12-28T03:00:00+00:00" }];
  };
  const r = await back.pusanmartDaily({ from: "2026-12-28", to: "2026-12-28" });
  assert.equal(r.totals.sales, 200);
  assert.equal(r.totals.cost, 140);
  assert.equal(r.totals.gross, 200);
  assert.equal(r.totals.discount, 0);
});
