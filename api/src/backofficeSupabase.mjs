// Supabase (PostgREST) version of backoffice.mjs: same exports, same return shapes.
// Office transactions run in the pos_office_transaction RPC
// (migrations/supabase_backoffice_functions.sql) so bank rows + balance change together.
//
// Supabase notes: timestamps are timestamptz (absolute time); the screens work in
// Philippine time (UTC+8, no DST). PostgREST returns at most 1000 rows per request.
import { normalizeUid } from "./db.mjs";
import { httpError } from "./repository.mjs";
import { cleanBarcode, escapeLike, holderRowsFilter, q, rest, withProductColumns } from "./supabaseRepository.mjs";
import { validateOfficeLines } from "./backoffice.mjs";
import { PUSAN_MART, PUSAN_MARTS, PUSAN_MART_ENCANTO } from "./stores.mjs";

const PAGE_SIZE = 1000;
const PH_OFFSET_MS = 8 * 60 * 60 * 1000;
const PRODUCT_SELECT = "id,Campus,m_menu,s_menu,image_path,payment,stock,sales_number,min_stock";
const PERSON_SELECT = "id,uid,studentid,name,age,gender,campus,s_date,e_date,totalmoney";

// ---------- products (store_menus) ----------

export async function createProduct({ campus, mMenu, sMenu, imagePath, payment, cost, stock, minStock, barcode }, staffLoginId) {
  if (!campus) throw httpError(400, "Campus is required.");
  if (!String(sMenu || "").trim()) throw httpError(400, "Product name is required.");
  const price = Number(payment);
  if (!(price >= 0)) throw httpError(400, "Price must be 0 or more.");
  const unitCost = toCost(cost);
  const code = cleanBarcode(barcode);
  if (code) await assertBarcodeFree(campus, code);
  const body = {
    Campus: campus,
    m_menu: mMenu || null,
    s_menu: String(sMenu).trim(),
    image_path: imagePath || null,
    payment: price,
    stock: toInt(stock, 0),
    min_stock: toInt(minStock, 5),
    manager: staffLoginId || null,
  };
  const [row] = await withProductColumns((columns, extras) => {
    if ((code || unitCost != null) && !extras) throw httpError(503, "Barcode / cost columns are not set up yet: run api/migrations/supabase_pusanmart_products_import.sql.");
    const extra = { ...(code ? { barcode: code } : {}), ...(unitCost != null ? { cost: unitCost } : {}) };
    return rest(`store_menus?select=${columns}`, {
      method: "POST",
      headers: { prefer: "return=representation" },
      body: { ...body, ...extra },
    });
  });
  return mapProduct(row);
}

// One barcode = one product per campus, so a scan at the counter always finds exactly one item.
async function assertBarcodeFree(campus, code, exceptId) {
  const rows = await withProductColumns((_, extras) => (extras
    ? rest(`store_menus?select=id,s_menu&barcode=eq.${encodeURIComponent(code)}&Campus=ilike.${encodeURIComponent(escapeLike(campus))}&limit=2`)
    : []));
  const other = rows.find((r) => Number(r.id) !== Number(exceptId));
  if (other) throw httpError(409, `Barcode ${code} is already used by ${other.s_menu || `product ${other.id}`}.`);
}

const PRODUCT_FIELDS = {
  campus: "Campus",
  mMenu: "m_menu",
  sMenu: "s_menu",
  imagePath: "image_path",
  payment: "payment",
  stock: "stock",
  minStock: "min_stock",
  barcode: "barcode",
  cost: "cost",
};

// Unit cost (PHP): null/"" = not set; otherwise a number >= 0.
function toCost(value) {
  if (value === undefined || value === null || value === "") return null;
  const n = Number(value);
  if (!(n >= 0)) throw httpError(400, "Cost price must be 0 or more.");
  return Math.round(n * 100) / 100;
}

export async function updateProduct(id, changes) {
  const body = {};
  for (const [key, column] of Object.entries(PRODUCT_FIELDS)) {
    if (changes[key] === undefined) continue;
    let value = changes[key];
    if (key === "payment") {
      value = Number(value);
      if (!(value >= 0)) throw httpError(400, "Price must be 0 or more.");
    } else if (key === "stock" || key === "minStock") {
      value = toInt(value, NaN);
      if (!(value >= 0)) throw httpError(400, `${key === "stock" ? "Stock" : "Minimum stock"} must be 0 or more.`);
    } else if (key === "barcode") {
      value = cleanBarcode(value);
    } else if (key === "cost") {
      value = toCost(value);
    } else if (key === "sMenu" && !String(value || "").trim()) {
      throw httpError(400, "Product name is required.");
    }
    body[column] = value === "" ? null : value;
  }
  if (!Object.keys(body).length) throw httpError(400, "Nothing to update.");
  if (body.barcode) {
    const [current] = await rest(`store_menus?id=eq.${productId(id)}&select=Campus`);
    if (current) await assertBarcodeFree(current.Campus, body.barcode, id);
  }
  const rows = await withProductColumns((columns, extras) => {
    if (("barcode" in body || "cost" in body) && !extras) throw httpError(503, "Barcode / cost columns are not set up yet: run api/migrations/supabase_pusanmart_products_import.sql.");
    return rest(`store_menus?id=eq.${productId(id)}&select=${columns}`, {
      method: "PATCH",
      headers: { prefer: "return=representation" },
      body,
    });
  });
  if (!rows.length) throw httpError(404, "Product not found.");
  return mapProduct(rows[0]);
}

export async function deleteProduct(id) {
  const rows = await rest(`store_menus?id=eq.${productId(id)}&select=id`, {
    method: "DELETE",
    headers: { prefer: "return=representation" },
  });
  if (!rows.length) throw httpError(404, "Product not found.");
  return { id: Number(id) };
}

export async function getProduct(id) {
  const rows = await withProductColumns((columns) => rest(`store_menus?id=eq.${productId(id)}&select=${columns}`));
  if (!rows[0]) throw httpError(404, "Product not found.");
  return mapProduct(rows[0]);
}

// ---------- stock moves: Add Stock / Expired (pusanmart_stock_moves + pos_stock_move RPC) ----------

const MISSING_STOCK_MOVES = "Stock in / expired is not set up yet: run api/migrations/supabase_pusanmart_stock_moves.sql in the Supabase SQL Editor.";
const isMissingStockMoves = (e) => /pusanmart_stock_moves|pos_stock_move/.test(String(e?.message || "")) &&
  /schema cache|does not exist|Could not find/i.test(String(e?.message || ""));

function mapMove(r) {
  return {
    id: r.id,
    productId: r.product_id,
    campus: r.campus,
    category: r.category,
    productName: r.product_name,
    barcode: r.barcode,
    kind: r.kind,
    quantity: Number(r.quantity),
    unitCost: r.unit_cost == null ? null : Number(r.unit_cost),
    expiryDate: r.expiry_date || null,
    note: r.note,
    stockBefore: Number(r.stock_before),
    stockAfter: Number(r.stock_after),
    staff: r.staff,
    refNo: r.ref_no || null,
    consignee: r.consignee || null,
    approvedBy: r.approved_by || null,
    charges: r.charges == null ? null : Number(r.charges),
    date: phDateTime(r.created_at),
  };
}

// kind 'in' (Add Stock) or 'expired' (remove expired stock). Returns { move, product }.
export async function createStockMove(id, { kind, quantity, expiryDate, note } = {}, staffLoginId) {
  const qty = Number(quantity);
  if (!Number.isInteger(qty) || qty <= 0) throw httpError(400, "Quantity must be a whole number of 1 or more.");
  if (kind !== "in" && kind !== "expired") throw httpError(400, "kind must be 'in' or 'expired'.");
  const exp = String(expiryDate || "").trim();
  if (exp && !/^\d{4}-\d{2}-\d{2}$/.test(exp)) throw httpError(400, "Expiry date must be YYYY-MM-DD.");
  let result;
  try {
    result = await rest("rpc/pos_stock_move", {
      method: "POST",
      body: {
        p_product_id: productId(id),
        p_kind: kind,
        p_quantity: qty,
        p_expiry_date: exp || null,
        p_note: String(note || "").trim() || null,
        p_staff: staffLoginId || null,
      },
    });
  } catch (e) {
    if (isMissingStockMoves(e)) throw httpError(503, MISSING_STOCK_MOVES);
    throw e;
  }
  return { move: mapMove(result.move), product: await getProduct(id) };
}

const STOCK_OUT_KINDS = ["pullout", "transfer", "return"];
const MISSING_STOCK_OUT = "Stock Out is not set up yet: run api/migrations/supabase_pusanmart_stock_out.sql in the Supabase SQL Editor.";

// Product Stock-Out document (Pull Out / Transfer / Return): several lines, one ref no, all-or-nothing.
// Returns { refNo, moves, received, products }.
export async function createStockOut({ campus, kind, consignee, approvedBy, note, lines } = {}, staffLoginId) {
  if (!STOCK_OUT_KINDS.includes(kind)) throw httpError(400, "kind must be pullout, transfer or return.");
  if (!String(consignee || "").trim()) throw httpError(400, "Consignee (branch / stock room / supplier) is required.");
  if (!Array.isArray(lines) || !lines.length) throw httpError(400, "Add at least one product.");
  if (lines.length > 300) throw httpError(400, "Too many lines (max 300).");
  const body = lines.map((l) => {
    const qty = Number(l?.quantity);
    if (!Number.isInteger(qty) || qty <= 0) throw httpError(400, "Quantity must be a whole number of 1 or more.");
    const ch = l?.charges == null || l.charges === "" ? null : Number(l.charges);
    if (ch != null && (!Number.isFinite(ch) || ch < 0)) throw httpError(400, "Charges must be 0 or more.");
    return { product_id: productId(l?.productId), quantity: qty, charges: ch };
  });
  let result;
  try {
    result = await rest("rpc/pos_stock_out", {
      method: "POST",
      body: {
        p_campus: String(campus || ""),
        p_kind: kind,
        p_lines: body,
        p_consignee: String(consignee).trim(),
        p_approved_by: String(approvedBy || "").trim() || null,
        p_note: String(note || "").trim() || null,
        p_staff: staffLoginId || null,
      },
    });
  } catch (e) {
    if (/pos_stock_out|pusanmart_stock_out_seq|ref_no|consignee/.test(String(e?.message || "")) &&
      /schema cache|does not exist|Could not find|violates check/i.test(String(e?.message || ""))) throw httpError(503, MISSING_STOCK_OUT);
    if (isMissingStockMoves(e)) throw httpError(503, MISSING_STOCK_MOVES);
    throw e;
  }
  const products = await Promise.all(body.map((l) => getProduct(l.product_id)));
  // received: kind 'in' rows at the other Pusan Mart for a return to Encanto / Capital (supabase_pusanmart_return_receive.sql).
  return { refNo: result.refNo, moves: (result.moves || []).map(mapMove), received: (result.received || []).map(mapMove), products };
}

export async function listStockMoves({ from, to, campus, productId: pid }) {
  const [start, end] = range(from, to);
  if (from > to) throw httpError(400, "Start date must be on or before the end date.");
  const parts = [
    "select=*",
    `created_at=gte.${encodeURIComponent(start)}`,
    `created_at=lte.${encodeURIComponent(end)}`,
    "order=created_at.asc,id.asc",
  ];
  if (campus && campus !== "All Campuses") parts.push(`campus=ilike.${encodeURIComponent(escapeLike(campus))}`);
  if (pid) parts.push(`product_id=eq.${productId(pid)}`);
  const rows = [];
  try {
    for (let offset = 0; ; offset += PAGE_SIZE) {
      const page = await rest(`pusanmart_stock_moves?${parts.join("&")}&limit=${PAGE_SIZE}&offset=${offset}`);
      rows.push(...page);
      if (page.length < PAGE_SIZE) break;
    }
  } catch (e) {
    if (isMissingStockMoves(e)) throw httpError(503, MISSING_STOCK_MOVES);
    throw e;
  }
  return rows.map(mapMove);
}

// Latest stock-in batches with an expiry date on or before `until` (for the "expiring soon" list).
export async function listExpiring({ until, since, campus }) {
  const re = /^\d{4}-\d{2}-\d{2}$/;
  if (!re.test(String(until || ""))) throw httpError(400, "until must be YYYY-MM-DD.");
  if (since && !re.test(since)) throw httpError(400, "since must be YYYY-MM-DD.");
  const parts = ["select=*", "kind=eq.in", `expiry_date=lte.${until}`, "order=expiry_date.asc,id.asc", `limit=${PAGE_SIZE}`];
  if (since) parts.push(`expiry_date=gte.${since}`);
  if (campus && campus !== "All Campuses") parts.push(`campus=ilike.${encodeURIComponent(escapeLike(campus))}`);
  try {
    return (await rest(`pusanmart_stock_moves?${parts.join("&")}`)).map(mapMove);
  } catch (e) {
    if (isMissingStockMoves(e)) throw httpError(503, MISSING_STOCK_MOVES);
    throw e;
  }
}

// ---------- item history (품목 히스토리): one product's ledger, from `from` until now ----------
// Events: stock moves (in / expired / return / ...; each keeps stock_before / stock_after) and barcode sales
// (bank 'decrease' rows of this store whose subcategory is the product's name, current or as it was at a move).
// The balance runs forward from the moves' snapshots; before the first move it is worked back from it (or from the
// current stock when there is no move). A gap between the computed and the recorded stock (a stock decrease typed
// in Products, the first stock typed in when the product was made, ...) becomes an 'adjust' row.
// A negative opening balance means stock came in with no Stock In record.
export async function productHistory(id, { from } = {}) {
  const today = new Date(Date.now() + PH_OFFSET_MS).toISOString().slice(0, 10);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(from || ""))) throw httpError(400, "from must be YYYY-MM-DD.");
  if (from > today) throw httpError(400, "from must be on or before today.");
  const product = await getProduct(id);
  const campus = product.campus;
  const moves = await listStockMoves({ from, to: today, campus, productId: id });

  const names = new Map();
  for (const n of [product.sMenu, ...moves.map((m) => m.productName)]) {
    const k = pusanmartNameKey(n);
    if (k && !names.has(k)) names.set(k, String(n).trim());
  }
  const [start, end] = range(from, today);
  const or = [...names.values()].map((n) => `subcategory.ilike.${q(escapeLike(n))}`).join(",");
  const filter = [
    `transaction_date=gte.${encodeURIComponent(start)}`,
    `transaction_date=lte.${encodeURIComponent(end)}`,
    `campus=ilike.${encodeURIComponent(escapeLike(campus))}`,
    "transaction_type=eq.decrease",
    `or=${encodeURIComponent(`(${or})`)}`,
  ].join("&");
  const sales = names.size ? await pagedBank(filter, "id,subcategory,payment,quantity,transaction_date", 20000) : [];
  // Other products of this store with the same name: their sales cannot be told apart from this one's.
  const twins = (await rest(`store_menus?select=id,s_menu&Campus=ilike.${encodeURIComponent(escapeLike(campus))}&limit=5000`))
    .filter((r) => Number(r.id) !== Number(id) && names.has(pusanmartNameKey(r.s_menu))).length;

  const events = [
    ...moves.map((m) => ({ t: m.date, order: 0, id: m.id, move: m })),
    ...sales.map((r) => ({ t: phDateTime(r.transaction_date), order: 1, id: Number(r.id), sale: r })),
  ].sort((a, b) => a.t.localeCompare(b.t) || a.order - b.order || a.id - b.id);

  const rows = [];
  let bal = null;
  for (const e of events) {
    if (e.move) {
      const m = e.move;
      if (bal !== null && bal !== m.stockBefore) rows.push({ date: m.date, kind: "adjust", delta: m.stockBefore - bal, after: m.stockBefore });
      rows.push({ date: m.date, kind: m.kind, delta: m.stockAfter - m.stockBefore, after: m.stockAfter, staff: m.staff || "",
        note: m.note || "", expiryDate: m.expiryDate, consignee: m.consignee, refNo: m.refNo, unitCost: m.unitCost });
      bal = m.stockAfter;
    } else {
      const qty = Number(e.sale.quantity) || 1;
      if (bal !== null) bal -= qty;
      rows.push({ date: e.t, kind: "sale", delta: -qty, after: bal, amount: Number(e.sale.payment || 0), name: e.sale.subcategory });
    }
  }
  const current = Number(product.stock || 0);
  if (bal !== null && bal !== current) rows.push({ date: `${today} (now)`, kind: "adjust", delta: current - bal, after: current });
  // Before the first move (or everywhere, with no move): work back from the first known balance.
  let firstKnown = rows.findIndex((r) => r.after !== null && r.kind !== "sale");
  let known = firstKnown < 0 ? current : rows[firstKnown].after - rows[firstKnown].delta;
  if (firstKnown < 0) firstKnown = rows.length;
  for (let i = firstKnown - 1; i >= 0; i--) {
    rows[i].after = known;
    known -= rows[i].delta;
  }
  const opening = known;

  const totals = { in: 0, sold: 0, soldAmount: 0, expired: 0, return: 0, otherOut: 0, adjust: 0, sales: 0 };
  for (const r of rows) {
    if (r.kind === "sale") { totals.sold += -r.delta; totals.soldAmount += r.amount; totals.sales++; }
    else if (r.kind === "in") totals.in += r.delta;
    else if (r.kind === "expired") totals.expired += -r.delta;
    else if (r.kind === "return") totals.return += -r.delta;
    else if (r.kind === "adjust") totals.adjust += r.delta;
    else totals.otherOut += -r.delta;
  }
  totals.soldAmount = Math.round(totals.soldAmount * 100) / 100;
  return {
    product: { id: product.id, name: product.sMenu, campus, stock: current },
    from, to: today, opening, current, totals, rows,
    names: [...names.values()], sameNameProducts: twins,
  };
}

// ---------- sales history / report (bank) ----------

// "YYYY-MM-DD".."YYYY-MM-DD" in Philippine time -> absolute timestamptz bounds.
function range(from, to) {
  const re = /^\d{4}-\d{2}-\d{2}$/;
  if (!re.test(String(from || "")) || !re.test(String(to || ""))) throw httpError(400, "from/to must be YYYY-MM-DD.");
  return [`${from}T00:00:00+08:00`, `${to}T23:59:59.999+08:00`];
}

function phDateTime(value) {
  if (!value) return null;
  return new Date(new Date(value).getTime() + PH_OFFSET_MS).toISOString().slice(0, 19).replace("T", " ");
}

// Same filter as the MySQL version: date range, campus (both 'Tarlac' and legacy 'Talrac'),
// optional category; all comparisons case-insensitive.
function bankFilter({ from, to, campus, category }) {
  const [start, end] = range(from, to);
  const parts = [
    `transaction_date=gte.${encodeURIComponent(start)}`,
    `transaction_date=lte.${encodeURIComponent(end)}`,
  ];
  if (campus && campus !== "All Campuses") {
    const names = [campus];
    if (String(campus).toUpperCase() === "TARLAC") names.push("Talrac");
    const or = names.map((name) => `campus.ilike.${q(escapeLike(name))}`).join(",");
    parts.push(`or=${encodeURIComponent(`(${or})`)}`);
  }
  if (category) parts.push(`category=ilike.${encodeURIComponent(escapeLike(category))}`);
  return parts.join("&");
}

async function pagedBank(filter, select, max) {
  const rows = [];
  for (let offset = 0; offset < max; offset += PAGE_SIZE) {
    const limit = Math.min(PAGE_SIZE, max - offset);
    const page = await rest(`bank?select=${select}&${filter}&order=transaction_date.desc,id.desc&offset=${offset}&limit=${limit}`);
    rows.push(...page);
    if (page.length < limit) break;
  }
  return rows;
}

export async function listSales(filter) {
  const select = "id,uid,studentid,name,campus,beforeamount,category,subcategory,transaction_type,payment,totalmoney,quantity,transaction_date,remark,transaction_source,order";
  const rows = await pagedBank(bankFilter(filter), select, 5000);
  return rows.map((r) => ({
    id: Number(r.id),
    uid: r.uid,
    studentId: r.studentid,
    name: r.name,
    campus: r.campus,
    beforeAmount: Number(r.beforeamount || 0),
    category: r.category,
    subcategory: r.subcategory,
    type: r.transaction_type,
    payment: Number(r.payment || 0),
    totalMoney: Number(r.totalmoney || 0),
    quantity: Number(r.quantity || 0),
    date: phDateTime(r.transaction_date),
    remark: r.remark,
    source: r.transaction_source,
    order: r.order,
  }));
}

// Same numbers as the MySQL version (Android Report screen), aggregated here because
// PostgREST has no GROUP BY. Capped at 50,000 sale rows per report.
export async function salesReport({ from, to, campus, category, productCampus }) {
  const rows = await pagedBank(
    `${bankFilter({ from, to, campus, category })}&transaction_type=eq.decrease`,
    "id,subcategory,payment,quantity,transaction_date,order",
    50000,
  );

  const totals = new Map();
  const orders = new Set();
  const top = new Map();
  for (const r of rows) {
    const day = phDateTime(r.transaction_date).slice(0, 10);
    totals.set(day, (totals.get(day) || 0) + Number(r.payment || 0));
    orders.add(r.order ?? `id:${r.id}`);
    const item = top.get(r.subcategory) || { name: r.subcategory, quantity: 0, amount: 0 };
    item.quantity += Number(r.quantity || 0);
    item.amount += Number(r.payment || 0);
    top.set(r.subcategory, item);
  }

  const stockCampus = productCampus || campus;
  const stockFilter = stockCampus && stockCampus !== "All Campuses"
    ? `&or=${encodeURIComponent(`(Campus.ilike.${q(escapeLike(stockCampus))},Campus.ilike.all)`)}`
    : "";
  const products = [];
  for (let offset = 0; ; offset += PAGE_SIZE) {
    const page = await rest(`store_menus?select=${PRODUCT_SELECT}${stockFilter}&order=id.asc&offset=${offset}&limit=${PAGE_SIZE}`);
    products.push(...page);
    if (page.length < PAGE_SIZE) break;
  }
  // stock <= min_stock compares two columns, which PostgREST filters can't express.
  const lowStock = products
    .filter((p) => Number(p.stock || 0) <= Number(p.min_stock || 0))
    .sort((a, b) => Number(a.stock || 0) - Number(b.stock || 0))
    .map(mapProduct);

  const days = [];
  for (let d = new Date(`${from}T00:00:00Z`); d <= new Date(`${to}T00:00:00Z`) && days.length < 400; d.setUTCDate(d.getUTCDate() + 1)) {
    const key = d.toISOString().slice(0, 10);
    days.push({ date: key, total: round(totals.get(key) || 0) });
  }
  return {
    daily: days,
    total: round(days.reduce((sum, d) => sum + d.total, 0)),
    orderCount: orders.size,
    topProducts: [...top.values()]
      .sort((a, b) => b.quantity - a.quantity)
      .slice(0, 10)
      .map((t) => ({ ...t, amount: round(t.amount) })),
    lowStock,
  };
}

// ---------- buyers (person) ----------

export async function searchPeople({ search }) {
  const term = String(search || "").trim();
  if (!term) {
    const rows = await rest(`person?select=${PERSON_SELECT}&order=register_date.desc.nullslast,id.desc&limit=200`);
    return rows.map(mapPerson);
  }
  const like = q(`*${escapeLike(term)}*`);
  const or = `(uid.ilike.${like},studentid.ilike.${like},name.ilike.${like})`;
  const rows = await rest(`person?select=${PERSON_SELECT}&or=${encodeURIComponent(or)}&order=name.asc&limit=200`);
  return rows.map(mapPerson);
}

// Profile fields only; balances change only through payments/charges/office transactions.
export async function updatePerson(id, { name, studentId, age }) {
  const body = {};
  if (name !== undefined) {
    if (!String(name).trim()) throw httpError(400, "Name is required.");
    body.name = String(name).trim();
  }
  if (studentId !== undefined) body.studentid = String(studentId).trim() || null;
  if (age !== undefined) {
    const value = age === "" || age === null ? null : toInt(age, NaN);
    if (value !== null && !(value >= 0)) throw httpError(400, "Age must be 0 or more.");
    body.age = value;
  }
  if (!Object.keys(body).length) throw httpError(400, "Nothing to update.");
  const rows = await rest(`person?id=eq.${productId(id)}&select=${PERSON_SELECT}`, {
    method: "PATCH",
    headers: { prefer: "return=representation" },
    body,
  });
  if (!rows.length) throw httpError(404, "Buyer not found.");
  return mapPerson(rows[0]);
}

// ---------- PusanMart pay list ----------

export async function listPusanmartPayments({ from, to }) {
  const [start, end] = range(from, to);
  const filter = `center=eq.PusanMart&register_days=gte.${encodeURIComponent(start)}&register_days=lte.${encodeURIComponent(end)}`;
  // memo exists only after supabase_pusanmart_memo.sql: fall back to the old column list until then.
  const load = async (cols) => {
    const rows = [];
    for (let offset = 0; offset < 5000; offset += PAGE_SIZE) {
      const page = await rest(
        `PusanmartPayments?select=${cols}&${filter}&order=register_days.desc,id.desc&offset=${offset}&limit=${PAGE_SIZE}`,
      );
      rows.push(...page);
      if (page.length < PAGE_SIZE) break;
    }
    return rows;
  };
  const baseCols = "id,nfcid,center,name,allpayments,stock,register_days";
  let rows;
  try {
    rows = await load(`${baseCols},memo,bank_order,staff`);
  } catch (e) {
    if (!/memo|bank_order|staff/.test(String(e?.message || ""))) throw e;
    rows = await load(baseCols);
  }

  // Discount label lives on the linked bank row (remark = "<label>" or "<label> · <memo>", pos_pusanmart_pay).
  // Unit price (before discount) = paid / (1 - rate), so the export can show list price, discount and paid.
  const labels = new Map();
  if (rows.some((r) => r.bank_order)) {
    const bankFilter = `category=eq.${encodeURIComponent("Pusan Mart")}&transaction_source=eq.${encodeURIComponent("PWA POS")}` +
      `&transaction_date=gte.${encodeURIComponent(start)}&transaction_date=lte.${encodeURIComponent(end)}`;
    for (let offset = 0; offset < 20000; offset += PAGE_SIZE) {
      const page = await rest(`bank?select=id,order,remark&${bankFilter}&order=id.asc&offset=${offset}&limit=${PAGE_SIZE}`);
      for (const b of page) if (b.order) labels.set(b.order, String(b.remark || "").split(" · ")[0].trim());
      if (page.length < PAGE_SIZE) break;
    }
  }
  return rows.map((r) => {
    const paid = Number(r.allpayments || 0);
    const label = (r.bank_order && labels.get(r.bank_order)) || "No Discount";
    const pct = /(\d+(?:\.\d+)?)\s*%/.exec(label);
    const rate = pct ? Math.min(0.99, Number(pct[1]) / 100) : 0;
    const unitPrice = round(paid / (1 - rate));
    return {
      id: Number(r.id),
      nfcid: r.nfcid,
      center: r.center,
      name: r.name,
      allPayments: paid,
      unitPrice,
      discountLabel: label,
      discountRate: rate,
      discountAmount: round(unitPrice - paid),
      stock: Number(r.stock || 0),
      date: phDateTime(r.register_days),
      memo: r.memo || "",
      staff: r.staff || "",
    };
  });
}

// ---------- PusanMart daily sales / cost / net (closing report, R1:SUMMARY) ----------
// Two kinds of Pusan Mart sales:
//   1. Barcode sales: items scanned on the Sales screen (pos_checkout -> one bank row per item,
//      category "Pusan Mart Mart"). Their cost is calculated automatically: quantity x store_menus.cost
//      (unit cost from the Bizmatech POS export, matched by product name).
//   2. Pusan Pay: amount-only payments (PusanmartPayments). Items were rung up on the Bizmatech POS,
//      so their cost is the "Cost Exp." typed in from its Daily Sales Report (pusanmart_daily_cost).
// Cost = auto (barcode) + typed (Pusan Pay). Profit = net sales - cost.
// Settlement (what Pusan Mart is paid) = cost + SETTLE_SHARE x profit.
export const PUSANMART_SETTLE_SHARE = 0.5;
const PUSANMART_ITEM_CATEGORY = "Pusan Mart Mart";
const PUSANMART_CAMPUS = "Pusan Mart";

export const pusanmartNameKey = (v) => String(v ?? "").trim().toUpperCase().replace(/\s+/g, " ");
const nameKey = pusanmartNameKey;

// storeCampus: store_menus Campus whose list comes first (the Encanto Pusan Mart's own list, then the Capital one).
export async function pusanmartUnitCosts(storeCampus = "PUSAN MART") {
  // Current Pusan Mart list first, then the old hand-made list, so a name only on the old list still has a price.
  const byName = new Map();
  const lists = [...new Set([String(storeCampus).toUpperCase(), "PUSAN MART", "PUSAN MART (OLD)"])];
  for (const campus of lists) {
    let rows;
    try {
      rows = await rest(`store_menus?select=s_menu,payment,cost&Campus=ilike.${encodeURIComponent(escapeLike(campus))}&limit=5000`);
    } catch (e) {
      if (!/cost/.test(String(e?.message || ""))) throw e;
      rows = (await rest(`store_menus?select=s_menu,payment&Campus=ilike.${encodeURIComponent(escapeLike(campus))}&limit=5000`))
        .map((r) => ({ ...r, cost: null }));
    }
    for (const r of rows) {
      const key = nameKey(r.s_menu);
      const prev = byName.get(key);
      if (!prev || (prev.cost == null && r.cost != null)) {
        byName.set(key, { cost: r.cost == null ? null : Number(r.cost), price: Number(r.payment || 0) });
      }
    }
  }
  return byName;
}

// Unit cost fixed on each Pusan Mart sale row when it was sold (bank.unit_cost, filled by a trigger:
// api/migrations/supabase_pusanmart_sale_unit_cost.sql). id -> cost, only rows that have one. Reports use it
// before the current store_menus list, so renaming a product or editing its cost no longer changes past days.
// Before that migration is run the column does not exist: an empty map, and reports cost from the list as before.
export async function pusanmartSaleUnitCosts(ids) {
  return saleSnapshot(ids, "unit_cost", "gt.0");
}

// Same for the list (undiscounted) price at the sale: bank.list_price, supabase_pusanmart_sales_lock.sql.
export async function pusanmartSaleListPrices(ids) {
  return saleSnapshot(ids, "list_price", "gte.0");
}

async function saleSnapshot(ids, column, filter) {
  const out = new Map();
  const list = [...new Set(ids.map(Number).filter((id) => Number.isInteger(id) && id > 0))];
  try {
    for (let i = 0; i < list.length; i += 300) {
      const part = list.slice(i, i + 300);
      const rows = await rest(`bank?select=id,${column}&id=in.(${part.join(",")})&${column}=${filter}&limit=${part.length}`);
      for (const r of rows) out.set(Number(r.id), Number(r[column]));
    }
  } catch (e) {
    if (!String(e?.message || "").includes(column)) throw e;
    return new Map();
  }
  return out;
}

// campus: "Pusan Mart" (Capital, default) or "Pusan Mart Encanto". The Encanto store has barcode sales only
// (no Pusan Pay, no typed cost): every row is a barcode line, costed from its own store_menus list.
export async function pusanmartDaily({ from, to, campus = PUSANMART_CAMPUS }) {
  const encanto = String(campus).toUpperCase() === PUSAN_MART_ENCANTO.toUpperCase();
  const bankCampus = encanto ? PUSAN_MART_ENCANTO : PUSANMART_CAMPUS;
  const [start, end] = range(from, to);
  if (from > to) throw httpError(400, "Start date must be on or before the end date.");
  const blank = () => ({
    payOrders: new Set(), paySales: 0, payGross: 0,
    itemOrders: new Set(), itemSales: 0, itemGross: 0, itemCost: 0, itemQty: 0, itemLines: 0, uncosted: new Map(), uncostedSales: 0,
  });
  const agg = new Map();
  const dayOf = (key) => { if (!agg.has(key)) agg.set(key, blank()); return agg.get(key); };

  // Same rows as the Report Summary (salesReport for campus "Pusan Mart"): every bank decrease row of the
  // Pusan Mart campus, any source. So Net Sales / Trans. here always equal Total Revenue / Transactions there.
  //   category "Pusan Mart Mart" -> barcode item line; anything else -> Pusan Pay (amount only).
  const rows = await pagedBank(
    `${bankFilter({ from, to, campus: bankCampus })}&transaction_type=eq.decrease`,
    "id,category,subcategory,quantity,payment,remark,order,transaction_date",
    100000,
  );
  const itemRows = [];
  for (const b of rows) {
    if (encanto || nameKey(b.category) === nameKey(PUSANMART_ITEM_CATEGORY)) { itemRows.push(b); continue; }
    // Pusan Pay: discount label is the remark ("<label>" or "<label> · <memo>"); gross = paid / (1 - rate).
    const d = dayOf(phDateTime(b.transaction_date).slice(0, 10));
    const paid = Number(b.payment || 0);
    const pct = /(\d+(?:\.\d+)?)\s*%/.exec(String(b.remark || "").split(" · ")[0]);
    const rate = pct ? Math.min(0.99, Number(pct[1]) / 100) : 0;
    d.payOrders.add(b.order ?? `id:${b.id}`);
    d.paySales += paid;
    d.payGross += round(paid / (1 - rate));
  }

  // Same unit cost rule as the office REPORT (pusanmartProfit): the store's own list first, and a name with no
  // cost there takes the other store's cost, so both screens settle with the same numbers.
  const [ownCosts, otherCosts, saleCosts, salePrices] = itemRows.length
    ? await Promise.all([
      pusanmartUnitCosts(encanto ? "PUSAN MART ENCANTO" : "PUSAN MART"),
      pusanmartUnitCosts(encanto ? "PUSAN MART" : "PUSAN MART ENCANTO"),
      pusanmartSaleUnitCosts(itemRows.map((b) => b.id)),
      pusanmartSaleListPrices(itemRows.map((b) => b.id)),
    ])
    : [new Map(), new Map(), new Map(), new Map()];
  // A unit cost of 0 counts as not entered (same as the office REPORT).
  const hasCost = (p) => !!p && p.cost != null && Number(p.cost) > 0;
  const costOf = (name) => {
    const key = nameKey(name);
    const own = ownCosts.get(key), other = otherCosts.get(key);
    return hasCost(own) ? own : hasCost(other) ? other : { cost: null, price: (own || other)?.price || 0 };
  };
  for (const b of itemRows) {
    const d = dayOf(phDateTime(b.transaction_date).slice(0, 10));
    const qty = Number(b.quantity || 0);
    const paid = Number(b.payment || 0);
    const listed = costOf(b.subcategory);
    // the cost fixed at the sale comes first; the current list only for rows sold without a known cost
    const fixed = saleCosts.get(Number(b.id));
    const p = { cost: fixed ?? listed.cost, price: salePrices.get(Number(b.id)) ?? listed.price };
    d.itemOrders.add(b.order ?? `id:${b.id}`);
    d.itemSales += paid;
    d.itemQty += qty;
    d.itemLines += 1;
    d.itemGross += p && p.price ? Math.max(paid, p.price * qty) : paid;
    if (p.cost != null) d.itemCost += p.cost * qty;
    else {
      // no unit cost yet: costed at its sale price (no profit on it), marked as missing
      d.itemCost += paid;
      const name = String(b.subcategory || "?").trim();
      d.uncosted.set(name, (d.uncosted.get(name) || 0) + qty);
      d.uncostedSales += paid;
    }
  }

  const typed = new Map();
  let costTableMissing = false;
  // pusanmart_daily_cost is the Capital store's Pusan Pay cost (keyed by day only): not read for Encanto.
  if (!encanto) try {
    const costRows = await rest(`pusanmart_daily_cost?select=day,cost,note,updated_by,updated_at&day=gte.${from}&day=lte.${to}&limit=${PAGE_SIZE}`);
    for (const c of costRows) typed.set(c.day, c);
  } catch (e) {
    if (!isMissingCostTable(e)) throw e;
    costTableMissing = true; // sales still show until the migration is run
  }

  const days = [];
  for (let dt = new Date(`${to}T00:00:00Z`); dt >= new Date(`${from}T00:00:00Z`) && days.length < 400; dt.setUTCDate(dt.getUTCDate() - 1)) {
    const key = dt.toISOString().slice(0, 10);
    const a = agg.get(key) || blank();
    const c = typed.get(key);
    const payCost = c ? Number(c.cost) : null;
    const sales = round(a.paySales + a.itemSales);
    const gross = round(a.payGross + a.itemGross);
    const itemCost = round(a.itemCost);
    // Cost is known when every Pusan Pay day has its typed cost (barcode cost is always automatic).
    const payCount = a.payOrders.size;
    const payNeedsCost = payCount > 0 && payCost === null;
    const cost = payNeedsCost ? null : round(itemCost + (payCost || 0));
    const net = cost === null ? null : round(sales - cost);
    days.push({
      date: key,
      count: payCount + a.itemOrders.size,
      gross,
      discount: round(Math.max(0, gross - sales)),
      sales,
      cost,
      // cost found so far: barcode (auto) + typed Pusan Pay cost; equals cost once nothing is missing
      knownCost: round(itemCost + (payCost || 0)),
      // cost used by the weekly settlement report: a Pusan Pay day without its typed cost is costed at its
      // sales (no profit until typed), same as the office REPORT
      settleCost: round(itemCost + (payNeedsCost ? a.paySales : (payCost || 0))),
      net,
      settlement: net === null ? null : round(cost + round(net * PUSANMART_SETTLE_SHARE)),
      pay: { count: payCount, sales: round(a.paySales), cost: payCost, missing: payNeedsCost },
      items: {
        count: a.itemOrders.size, lines: a.itemLines, qty: a.itemQty, sales: round(a.itemSales), cost: itemCost,
        uncosted: [...a.uncosted].map(([name, qty]) => ({ name, qty })),
        // barcode sales of products with no unit cost in either store's list (orange "cost missing" in the weekly report)
        uncostedSales: round(a.uncostedSales),
      },
      // the typed Pusan Pay cost so far, even when the day still has no sales
      typedCost: payCost,
      note: c?.note || null,
      updatedBy: c?.updated_by || null,
      updatedAt: c ? phDateTime(c.updated_at) : null,
    });
  }
  const withCost = days.filter((d) => d.cost !== null && (d.count > 0 || d.cost > 0));
  return {
    campus: bankCampus,
    days,
    costTableMissing,
    settleShare: PUSANMART_SETTLE_SHARE,
    totals: {
      count: days.reduce((a, d) => a + d.count, 0),
      gross: round(days.reduce((a, d) => a + d.gross, 0)),
      discount: round(days.reduce((a, d) => a + d.discount, 0)),
      sales: round(days.reduce((a, d) => a + d.sales, 0)),
      cost: round(withCost.reduce((a, d) => a + d.cost, 0)),
      net: round(withCost.reduce((a, d) => a + d.net, 0)),
      settlement: round(withCost.reduce((a, d) => a + d.settlement, 0)),
      itemCost: round(days.reduce((a, d) => a + d.items.cost, 0)),
      itemSales: round(days.reduce((a, d) => a + d.items.sales, 0)),
      knownCost: round(days.reduce((a, d) => a + d.knownCost, 0)),
      // Pusan Pay sales whose cost is still to be typed in (Bizmatech "Cost Exp.")
      paySalesMissingCost: round(days.filter((d) => d.pay.missing).reduce((a, d) => a + d.pay.sales, 0)),
      // sales of the days that have a cost, so the margin compares like with like
      salesWithCost: round(withCost.reduce((a, d) => a + d.sales, 0)),
      daysWithCost: withCost.length,
      daysMissingCost: days.filter((d) => d.cost === null).length,
    },
  };
}

function isMissingCostTable(e) {
  return /pusanmart_daily_cost/.test(String(e?.message || "")) && /schema cache|does not exist/i.test(String(e?.message || ""));
}

const MISSING_COST_TABLE = "The pusanmart_daily_cost table is missing: run api/migrations/supabase_pusanmart_daily_cost.sql in the Supabase SQL Editor.";

// First entry of a day only: see writePusanmartCost.
export async function savePusanmartCost(date, input, staffLoginId) {
  try {
    return await writePusanmartCost(date, input, staffLoginId);
  } catch (e) {
    if (isMissingCostTable(e)) throw httpError(503, MISSING_COST_TABLE);
    throw e;
  }
}

async function writePusanmartCost(date, { cost, note } = {}, staffLoginId) {
  const [day] = range(date, date);
  const key = day.slice(0, 10);
  // A saved day is part of the settlement: it can be entered once, never changed or cleared (2026-12-29).
  const [saved] = await rest(`pusanmart_daily_cost?select=day,cost&day=eq.${key}`);
  const locked = () => httpError(409, `${key} 원가는 이미 저장되어 수정할 수 없습니다. / The cost of ${key} is already saved and cannot be changed.`);
  if (cost === null || cost === undefined || String(cost).trim() === "") {
    if (saved) throw locked();
    return { date: key, cost: null };
  }
  const value = Number(String(cost).replace(/,/g, ""));
  if (!Number.isFinite(value) || value < 0) throw httpError(400, "Cost must be 0 or more.");
  if (saved) throw locked();
  const [row] = await rest("pusanmart_daily_cost?select=day,cost,note,updated_by,updated_at", {
    method: "POST",
    headers: { prefer: "return=representation" },
    body: {
      day: key,
      cost: round(value),
      note: String(note || "").trim() || null,
      updated_by: staffLoginId || null,
      updated_at: new Date().toISOString(),
    },
  });
  return { date: row.day, cost: Number(row.cost), note: row.note, updatedBy: row.updated_by, updatedAt: phDateTime(row.updated_at) };
}

// ---------- PusanMart restock list (적정재고 / 입고 예정, downloaded at the daily closing) ----------
// Per product: daily rate from the store's barcode sales of the last RESTOCK.windowDays days (divided by the days
// the store actually sold something), target = rate x coverDays (at least minFace), order = target - stock.
// A new store (Pusan Mart Encanto, opened 2026-11-25) has little history of its own: its rate is blended with the
// Capital Pusan Mart's rate of the same product, w = own selling days / matureDays (0..1):
//   rate = w x own + (1 - w) x Capital.
// Products never sold: the new store keeps a display stock (displayFace) of items the Capital store carries,
// until it has matureDays of its own; after that (and in the Capital store) they get min_stock only.
// Phone loads (SMART / GLOBE ...) and SERVICES are not physical stock and are left out.
export const RESTOCK = { windowDays: 14, coverDays: 10, minFace: 3, displayFace: 2, matureDays: 10 };
const RESTOCK_SKIP = /^(SMART|GLOBE|TNT|TM|DITO)\b/i;

function phDayAdd(day, n) {
  const d = new Date(`${day}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
}

async function restockSales(storeCampus, from, to) {
  const rows = await pagedBank(
    `${bankFilter({ from, to })}&category=eq.${encodeURIComponent(`${storeCampus} Mart`)}&transaction_type=eq.decrease`,
    "subcategory,quantity,transaction_date",
    100000,
  );
  const qty = new Map();
  const days = new Set();
  for (const b of rows) {
    days.add(phDateTime(b.transaction_date).slice(0, 10));
    const k = nameKey(b.subcategory);
    qty.set(k, (qty.get(k) || 0) + Number(b.quantity || 0));
  }
  return { qty, days: days.size };
}

async function restockProducts(storeCampus) {
  return rest(`store_menus?select=id,m_menu,s_menu,payment,stock,min_stock,barcode,item_code,cost` +
    `&Campus=ilike.${encodeURIComponent(escapeLike(storeCampus))}&order=m_menu.asc,s_menu.asc&limit=5000`);
}

export async function pusanmartRestock({ campus, date }) {
  const store = PUSAN_MARTS.find((c) => c.toUpperCase() === String(campus || "").trim().toUpperCase());
  if (!store) throw httpError(400, "The restock list is for Pusan Mart / Pusan Mart Encanto only.");
  const to = /^\d{4}-\d{2}-\d{2}$/.test(String(date || "")) ? date : phDateTime(new Date()).slice(0, 10);
  const from = phDayAdd(to, -(RESTOCK.windowDays - 1));
  const isRef = store === PUSAN_MART;

  const [products, own, ref, refProducts] = await Promise.all([
    restockProducts(store),
    restockSales(store, from, to),
    isRef ? null : restockSales(PUSAN_MART, from, to),
    isRef ? null : restockProducts(PUSAN_MART),
  ]);
  const w = isRef ? 1 : Math.min(1, own.days / RESTOCK.matureDays);
  const refStock = new Map((refProducts || []).map((p) => [nameKey(p.s_menu), Number(p.stock || 0)]));

  const rows = [];
  for (const p of products) {
    const name = String(p.s_menu || "").trim();
    const category = String(p.m_menu || "").replace(/^Pusan Mart\(|\)$/g, "");
    if (!name || RESTOCK_SKIP.test(name) || /SERVICES/i.test(category)) continue;
    const k = nameKey(name);
    const ownQty = own.qty.get(k) || 0;
    const refQty = ref ? ref.qty.get(k) || 0 : 0;
    const ownRate = own.days ? ownQty / own.days : 0;
    const refRate = ref && ref.days ? refQty / ref.days : 0;
    const rate = w * ownRate + (1 - w) * refRate;
    const minStock = Number(p.min_stock || 0);
    let target;
    if (rate > 0) target = Math.max(Math.ceil(rate * RESTOCK.coverDays - 1e-9), RESTOCK.minFace);
    else if (!isRef && w < 1 && (refStock.get(k) || 0) > 0) target = Math.max(RESTOCK.displayFace, minStock);
    else target = minStock;
    const stock = Number(p.stock || 0);
    const order = target - Math.max(stock, 0);
    if (order <= 0) continue;
    const grade = rate >= 1 ? "A" : rate * 7 >= 3 ? "B" : rate > 0 ? "C" : "D";
    const cost = p.cost == null ? null : Number(p.cost);
    rows.push({
      id: p.id, grade, category, name, barcode: p.barcode || "", itemCode: p.item_code || "",
      soldOwn: ownQty, soldRef: ref ? refQty : null, rate: round(rate), target, stock, order,
      cost, price: Number(p.payment || 0), amount: cost == null ? null : round(order * cost),
    });
  }
  rows.sort((a, b) => a.grade.localeCompare(b.grade) || b.rate - a.rate || a.category.localeCompare(b.category) || a.name.localeCompare(b.name));

  const byGrade = {};
  for (const g of ["A", "B", "C", "D"]) {
    const list = rows.filter((r) => r.grade === g);
    byGrade[g] = { items: list.length, qty: list.reduce((a, r) => a + r.order, 0), amount: round(list.reduce((a, r) => a + (r.amount || 0), 0)) };
  }
  return {
    campus: store, date: to, from, to,
    params: { ...RESTOCK, ownDays: own.days, refDays: ref ? ref.days : null, weight: round(w), refCampus: isRef ? null : PUSAN_MART },
    totals: { items: rows.length, qty: rows.reduce((a, r) => a + r.order, 0), amount: round(rows.reduce((a, r) => a + (r.amount || 0), 0)),
      noCost: rows.filter((r) => r.cost == null).length },
    byGrade,
    rows,
  };
}

// ---------- office program (office_menus + bank) ----------

export async function listOfficeMenus({ campus }) {
  const names = ["All"];
  if (campus) names.push(campus);
  const upper = String(campus || "").toUpperCase();
  if (upper === "TARLAC") names.push("Talrac");
  if (upper === "TALRAC") names.push("Tarlac");
  const or = names.map((name) => `Campus.ilike.${q(escapeLike(name))}`).join(",");
  const rows = await rest(`office_menus?select=id,Campus,m_menu,s_menu,payment&or=${encodeURIComponent(`(${or})`)}&order=id.asc&limit=${PAGE_SIZE}`);
  return rows.map((r) => ({ id: r.id, campus: r.Campus, mMenu: r.m_menu, sMenu: r.s_menu, payment: Number(r.payment || 0) }));
}

export async function createOfficeTransaction({ uid, lines, clientKey }, staffLoginId) {
  const normalized = normalizeUid(uid);
  if (!normalized) throw httpError(400, "UID is required.");
  if (!staffLoginId) throw httpError(401, "Staff login is required.");
  validateOfficeLines(lines);
  const result = await rest("rpc/pos_office_transaction", {
    method: "POST",
    body: {
      p_uid: normalized,
      p_lines: lines.map((line) => ({
        type: String(line.type).toUpperCase(),
        mMenu: String(line.mMenu).trim(),
        sMenu: String(line.sMenu).trim(),
        unitPrice: Number(line.unitPrice),
        qty: Number(line.qty),
      })),
      p_staff_id: String(staffLoginId),
      // One key per cart on the office screen: a repeated Confirm returns the first result, no second charge.
      p_client_key: typeof clientKey === "string" && /^[A-Za-z0-9_-]{8,80}$/.test(clientKey) ? clientKey : null,
    },
  });
  return {
    id: Number(result.id),
    repeated: result.repeated === true,
    bankIds: (result.bankIds || []).map(Number),
    balanceBefore: Number(result.balanceBefore),
    balanceAfter: Number(result.balanceAfter),
    netChange: Number(result.netChange),
  };
}

// Office-menu lines of this card (bank + beforebank): every OFFICE MENU category plus LOCAL FEE (calculator "적용").
// Shown checked in the office grid on tag; the calculator matches its local fees (Visa SSP, Admin, ...) against them.
const OFFICE_HISTORY_CATEGORIES = ["LOCAL FEE", "Recharge", "CashOut", "Refund", "Souvenir", "Records", "Visa", "EBILL",
  "Academic", "Admin", "Activities", "Diving Shop"];
export async function localFeesPaid(uid) {
  const normalized = normalizeUid(uid);
  if (!normalized) throw httpError(400, "UID is required.");
  const cols = "id,category,subcategory,transaction_type,payment,quantity,beforeamount,totalmoney,transaction_date,order";
  // Cards are re-issued to new students, so the uid alone also matches earlier holders' rows.
  // Keep only the current holder's rows (bank.studentid = person.studentid).
  const [holder] = await rest(`person?select=studentid&uid=eq.${encodeURIComponent(normalized)}&order=id.desc&limit=1`);
  const holderF = holderRowsFilter(holder?.studentid);
  const bySid = holderF ? `&${holderF}` : "";
  const f = `uid=eq.${encodeURIComponent(normalized)}${bySid}&category=in.(${encodeURIComponent(OFFICE_HISTORY_CATEGORIES.map((c) => `"${c}"`).join(","))})&order=id.asc&limit=500`;
  const [a, b] = await Promise.all([
    rest(`bank?select=${cols}&${f}`),
    rest(`beforebank?select=${cols}&${f}`).catch(() => []),
  ]);
  const map = (table) => (r) => ({
    id: Number(r.id), table, mMenu: r.category, sMenu: r.subcategory, type: String(r.transaction_type || "").toUpperCase(),
    payment: Number(r.payment), qty: Number(r.quantity || 1), balanceAfter: Number(r.totalmoney),
    date: r.transaction_date, staff: r.order,
  });
  return [...b.map(map("beforebank")), ...a.map(map("bank"))];
}

// REMOVE ITEM on saved office rows (one or more lines, not necessarily the whole transaction).
// Allowed only for the staff's own office rows of the last 12 h, and only while every bank row of the card
// from the first removed one on is such a row (nothing else was bought or charged after it). The removed
// rows are deleted, the rows after them get their before/after balances recomputed, and the card balance
// follows (only if it still equals the newest row, so a concurrent change is never overwritten).
export async function undoOfficeTransaction({ uid, bankIds }, staffLoginId) {
  const normalized = normalizeUid(uid);
  if (!normalized) throw httpError(400, "UID is required.");
  if (!staffLoginId) throw httpError(401, "Staff login is required.");
  const ids = [...new Set((Array.isArray(bankIds) ? bankIds : []).map(Number))].sort((a, b) => a - b);
  if (!ids.length || ids.length > 50 || ids.some((n) => !Number.isInteger(n) || n <= 0)) throw httpError(400, "Invalid bank ids.");
  const u = encodeURIComponent(normalized);
  const tail = await rest(`bank?select=id,uid,transaction_type,payment,beforeamount,totalmoney,transaction_source,order,transaction_date&uid=eq.${u}&id=gte.${ids[0]}&order=id.asc&limit=200`);
  const byId = new Map(tail.map((r) => [Number(r.id), r]));
  if (ids.some((id) => !byId.has(id))) throw httpError(404, "Some rows are already gone. Reload the student.");
  for (const r of tail) {
    if (String(r.transaction_source || "").toLowerCase() !== "office" || String(r.order || "") !== String(staffLoginId) ||
        Date.now() - new Date(r.transaction_date).getTime() > 12 * 3600 * 1000) {
      throw httpError(409, ids.includes(Number(r.id))
        ? "Only your own office rows of the last 12 hours can be removed here."
        : "The card was used after this row, so it cannot be removed here.");
    }
  }
  const cents = (v) => Math.round(Number(v) * 100);
  const startCents = cents(tail[0].beforeamount), oldEnd = Number(tail[tail.length - 1].totalmoney);
  let run = startCents;
  const keep = [];
  for (const r of tail) {
    if (ids.includes(Number(r.id))) continue;
    const delta = cents(r.totalmoney) - cents(r.beforeamount);
    const before = run;
    run += delta;
    if (run < 0) throw httpError(409, "Removing these lines would make the balance negative.");
    if (before !== cents(r.beforeamount) || run !== cents(r.totalmoney)) keep.push({ id: Number(r.id), before: before / 100, after: run / 100, old: r });
  }
  const newEnd = run / 100;
  const patched = await rest(`person?uid=eq.${u}&totalmoney=eq.${oldEnd}`, {
    method: "PATCH", body: { totalmoney: newEnd }, headers: { Prefer: "return=representation" },
  });
  if (!patched?.length) throw httpError(409, "The balance changed meanwhile. Reload the student.");
  try {
    await rest(`bank?id=in.(${ids.join(",")})&uid=eq.${u}`, { method: "DELETE" });
    for (const k of keep) {
      await rest(`bank?id=eq.${k.id}`, { method: "PATCH", body: { beforeamount: k.before, totalmoney: k.after } });
    }
  } catch (e) {
    await rest(`person?uid=eq.${u}&totalmoney=eq.${newEnd}`, { method: "PATCH", body: { totalmoney: oldEnd } }).catch(() => {});
    throw e;
  }
  return { undone: ids, balanceBefore: oldEnd, balanceAfter: newEnd, rechained: keep.map((k) => ({ id: k.id, beforeamount: k.before, totalmoney: k.after })) };
}

// ---------- helpers ----------

function productId(id) {
  const n = Number(id);
  if (!Number.isInteger(n) || n <= 0) throw httpError(400, "Invalid id.");
  return n;
}

function mapProduct(row) {
  return {
    id: row.id,
    campus: row.Campus,
    mMenu: row.m_menu,
    sMenu: row.s_menu,
    imagePath: row.image_path,
    payment: Number(row.payment || 0),
    stock: Number(row.stock || 0),
    salesNumber: Number(row.sales_number || 0),
    minStock: Number(row.min_stock || 0),
    barcode: row.barcode ?? null,
    itemCode: row.item_code ?? null,
    cost: row.cost == null ? null : Number(row.cost),
    unit: row.unit ?? null,
  };
}

function mapPerson(row) {
  return {
    id: row.id,
    uid: row.uid,
    studentId: row.studentid,
    name: row.name,
    age: row.age,
    gender: row.gender,
    campus: row.campus,
    startDate: row.s_date,
    endDate: row.e_date,
    totalMoney: Number(row.totalmoney || 0),
  };
}

function toInt(value, fallback) {
  if (value === undefined || value === null || value === "") return fallback;
  const n = Number(value);
  return Number.isInteger(n) ? n : fallback;
}

function round(value) {
  return Math.round((Number(value) + Number.EPSILON) * 100) / 100;
}
