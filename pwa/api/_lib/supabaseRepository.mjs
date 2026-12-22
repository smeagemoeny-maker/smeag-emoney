// Supabase (PostgREST) data access. Same exports/return shapes as repository.mjs (MySQL).
// Checkout and charge run inside the pos_checkout / pos_charge RPCs
// (migrations/supabase_pos_functions.sql) so balance + stock changes stay in one transaction.
import "./env.mjs";
import { normalizeUid, requiredEnv } from "./db.mjs";
import { hasUnitPrice, httpError, itemDiscount, lineUnitPrice, validateChargeInput, validateCheckoutInput } from "./repository.mjs";
import { checkoutCategory, filterProductsForStore } from "./stores.mjs";
import { accountDisabled, assertPassword, passwordRequired } from "./access.mjs";

const PAGE_SIZE = 1000;

function config() {
  return {
    url: requiredEnv("SUPABASE_URL").replace(/\/+$/, ""),
    key: requiredEnv("SUPABASE_SERVICE_KEY"),
  };
}

export async function rest(path, { method = "GET", body, headers = {} } = {}) {
  const { url, key } = config();
  const res = await fetch(`${url}/rest/v1/${path}`, {
    method,
    headers: {
      apikey: key,
      authorization: `Bearer ${key}`,
      "content-type": "application/json",
      ...headers,
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  const data = text ? JSON.parse(text) : null;
  if (!res.ok) {
    // PTxxx errors raised by the RPCs carry their own HTTP status (400/401/404/409).
    const status = res.status >= 400 && res.status < 500 && data?.code?.startsWith?.("PT") ? res.status : 500;
    throw httpError(status, data?.message || `Supabase error ${res.status}`);
  }
  return data;
}

// Quote a PostgREST filter value so spaces/commas/parentheses are safe.
export function q(value) {
  return `"${String(value).replace(/\\/g, "\\\\").replace(/"/g, '\\"')}"`;
}

// Cards are re-issued to new students, so a uid alone also matches earlier holders' bank rows.
// This PostgREST filter keeps the given holder's rows: their student ID, also with the "G"/"GG" a release
// adds in front (older releases: at the end) - same person, card handed back and issued again.
// Empty when the ID is unknown.
export function holderRowsFilter(studentId) {
  const sid = String(studentId || "").trim();
  if (!sid) return "";
  return `studentid=in.(${encodeURIComponent([sid, `G${sid}`, `GG${sid}`, `${sid}G`, `${sid}GG`].map(q).join(","))})`;
}

// Pusan Mart payments (PusanmartPayments) have no student ID, only the name the card had when paid:
// compare names this way. "ZHANG CAIMEI(family)" and "Zhang Caimei" are the same holder.
export function holderNameKey(name) {
  return String(name || "").toLowerCase().replace(/\(family\)/g, "").replace(/[^a-z0-9\u3131-\uD79D]/g, "");
}

// Login is by ID only, except accounts in access.mjs PASSWORD_LOGIN_ACCOUNTS (psmart), which must also give the
// password (checked against mgperson.password, SHA-256 hex). The account's position/campus decides what it may use.
export async function login({ loginId, password }) {
  const id = String(loginId || "").trim();
  if (!id) return null;
  const needsPassword = passwordRequired(id);
  const rows = await rest(
    `mgperson?select=id,login_id,name,position,campus${needsPassword ? ",password" : ""}&login_id=eq.${encodeURIComponent(id)}&order=id.asc&limit=1`,
  );
  const row = rows[0];
  if (!row) return null;
  if (accountDisabled(row.login_id)) throw httpError(403, "This account has been disabled.");
  if (needsPassword) {
    assertPassword(row.password, password);
    delete row.password;
  }
  return row;
}

// store_menus barcode / item_code / cost / unit / sub_category come from
// migrations/supabase_pusanmart_products_import.sql. Until that is run the columns do not exist: the calls
// below retry once with the old column list, so product screens keep working either way.
export const PRODUCT_BASE_COLUMNS = "id,Campus,m_menu,s_menu,image_path,payment,stock,sales_number,min_stock";
const PRODUCT_EXTRA_COLUMNS = "barcode,item_code,cost,unit,sub_category";
let extraColumns = true;

function missingExtraColumn(e) {
  return /barcode|item_code|cost|unit|sub_category/.test(String(e?.message || "")) &&
    /does not exist|Could not find|schema cache/i.test(String(e?.message || ""));
}

// run(selectList, extrasOn) performs the request; it is repeated without the new columns if they are missing.
export async function withProductColumns(run) {
  if (extraColumns) {
    try {
      return await run(`${PRODUCT_BASE_COLUMNS},${PRODUCT_EXTRA_COLUMNS}`, true);
    } catch (e) {
      if (!missingExtraColumn(e)) throw e;
      extraColumns = false;
    }
  }
  return run(PRODUCT_BASE_COLUMNS, false);
}

// "8801382147503", " 8801382147503 " -> "8801382147503"; letters upper-cased; empty -> null.
export function cleanBarcode(value) {
  const code = String(value ?? "").replace(/\s+/g, "").toUpperCase();
  return code ? code.slice(0, 64) : null;
}

export async function listProducts({ campus }) {
  const hasCampus = campus && campus !== "All Campuses";
  // ilike without wildcards = case-insensitive equality (MySQL compared with UPPER()).
  const filter = hasCampus
    ? `&or=${encodeURIComponent(`(Campus.ilike.${q(escapeLike(campus))},Campus.ilike.all)`)}`
    : "";
  const order = hasCampus ? "&order=m_menu.asc,s_menu.asc,id.asc" : "&order=Campus.asc,m_menu.asc,s_menu.asc,id.asc";

  return withProductColumns(async (columns) => {
    const rows = [];
    for (let offset = 0; ; offset += PAGE_SIZE) {
      const page = await rest(`store_menus?select=${columns}${filter}${order}&offset=${offset}&limit=${PAGE_SIZE}`);
      rows.push(...page);
      if (page.length < PAGE_SIZE) break;
    }
    return rows.map(mapProduct);
  });
}

export async function findPersonByUid(uid) {
  const normalized = normalizeUid(uid);
  if (!normalized) return null;
  const rows = await rest(
    `person?select=id,uid,studentid,name,age,gender,campus,s_date,e_date,totalmoney&uid=eq.${encodeURIComponent(normalized)}&order=id.asc&limit=1`,
  );
  return rows[0] ? mapPerson(rows[0]) : null;
}

export async function createCheckout({ uid, store, campus, cart, discountLabel, discountRate }) {
  validateCheckoutInput({ uid, store, campus, cart, discountRate });
  const sellStore = store || "mart";

  // Campuses are never mixed: every product must be one this campus store lists (stores.mjs).
  // Every line is booked to the store it was sold at: a mart item (cola) sold at the cafe counter
  // is cafe sales ("ENCANTO CAFE"), as the old terminals did.
  const ids = [...new Set(cart.map((item) => Number(item.productId)))];
  const rows = await rest(`store_menus?select=id,Campus,m_menu,s_menu&id=in.(${ids.join(",")})`);
  const byId = new Map(rows.map((row) => [Number(row.id), mapProduct(row)]));
  const lines = cart.map((item) => {
    const product = byId.get(Number(item.productId));
    if (!product) throw httpError(404, `Product not found: ${item.productId}`);
    if (!filterProductsForStore([product], { campus, store: sellStore }).length) {
      throw httpError(403, `${product.sMenu || product.id} is not sold at the ${campus} ${sellStore}.`);
    }
    const line = {
      productId: Number(item.productId),
      quantity: Number(item.quantity),
      category: checkoutCategory(sellStore, campus),
    };
    // Per-item discount (replaces the cart-wide discount for this line) — supabase_pos_checkout_item_discount.sql.
    const d = itemDiscount(item);
    if (d && d.amount != null) line.discountAmount = d.amount;
    else if (d) line.discountRate = d.rate;
    // Price edited at the counter for this sale only — supabase_pos_checkout_unit_price.sql.
    if (hasUnitPrice(item)) line.unitPrice = lineUnitPrice(item, 0);
    return line;
  });
  const priceEdit = lines.some((line) => line.unitPrice != null);

  return rest("rpc/pos_checkout", {
    method: "POST",
    body: {
      p_uid: normalizeUid(uid),
      p_store: store ?? null,
      p_campus: campus,
      p_cart: lines,
      p_discount_label: discountLabel || "No Discount",
      p_discount_rate: Number(discountRate || 0),
      p_category: checkoutCategory(store || "mart", campus),
      // Sent only with an edited price: before that migration runs, the old function rejects the call
      // (unknown parameter) instead of charging the full price.
      ...(priceEdit ? { p_price_edit: true } : {}),
    },
  });
}

export async function createCharge({ uid, campus, amount, staffLoginId }) {
  validateChargeInput({ uid, campus, amount, staffLoginId });
  return rest("rpc/pos_charge", {
    method: "POST",
    body: {
      p_uid: normalizeUid(uid),
      p_campus: campus,
      p_amount: Number(amount),
      p_staff_id: String(staffLoginId),
    },
  });
}

// Pusan Mart "amount only" payment: the cashier types the total, the student taps the card and the amount is
// paid from e-money (bank row + person.totalmoney + PusanmartPayments row, one transaction in
// pos_pusanmart_pay — api/migrations/supabase_pusanmart_pay.sql).
export async function createPusanmartPayment({ uid, totalAmount, discountLabel, clientKey, staffLoginId, memo }) {
  const amount = Math.round(Number(totalAmount) * 100) / 100;
  if (!(amount > 0)) throw httpError(400, "Total amount must be greater than 0.");
  const card = normalizeUid(uid);
  if (!card) throw httpError(400, "Tap a card first.");
  const note = String(memo || "").trim().slice(0, 200);
  const body = {
    p_uid: card,
    p_amount: amount,
    p_discount_label: String(discountLabel || "No Discount").slice(0, 40),
    p_staff: staffLoginId ? String(staffLoginId) : null,
    p_client_key: clientKey ? String(clientKey).slice(0, 80) : null,
  };
  const missingFn = (e) => /pos_pusanmart_pay/.test(String(e?.message || "")) && /schema cache|does not exist|Could not find/i.test(String(e?.message || ""));
  let r;
  let memoSaved = !note;
  try {
    // p_memo only exists after api/migrations/supabase_pusanmart_memo.sql; without a memo use the old call shape.
    r = await rest("rpc/pos_pusanmart_pay", { method: "POST", body: note ? { ...body, p_memo: note } : body });
    memoSaved = true;
  } catch (e) {
    if (!missingFn(e)) throw e;
    if (!note) throw httpError(503, "Pusan Mart card payment is not set up yet: run api/migrations/supabase_pusanmart_pay.sql in the Supabase SQL Editor.");
    // Memo column/function not migrated yet: the RPC never ran, so paying without the memo is safe.
    try {
      r = await rest("rpc/pos_pusanmart_pay", { method: "POST", body });
    } catch (e2) {
      if (missingFn(e2)) throw httpError(503, "Pusan Mart card payment is not set up yet: run api/migrations/supabase_pusanmart_pay.sql in the Supabase SQL Editor.");
      throw e2;
    }
    memoSaved = false;
  }
  return {
    id: r.id,
    nfcid: card,
    name: r.name,
    studentId: r.studentId,
    allPayments: Number(r.amount),
    orderId: r.orderId,
    balanceBefore: r.balanceBefore == null ? null : Number(r.balanceBefore),
    remainingBalance: Number(r.remainingBalance),
    repeated: !!r.repeated,
    memo: note || null,
    memoSaved,
  };
}

export function escapeLike(value) {
  return String(value).replace(/[\\%_]/g, (c) => `\\${c}`);
}

function mapProduct(row) {
  return {
    id: row.id,
    campus: row.Campus,
    mMenu: row.m_menu,
    sMenu: row.s_menu,
    imagePath: row.image_path,
    payment: row.payment,
    stock: row.stock,
    salesNumber: row.sales_number,
    minStock: row.min_stock,
    barcode: row.barcode ?? null,
    itemCode: row.item_code ?? null,
    cost: row.cost ?? null,
    unit: row.unit ?? null,
    subCategory: row.sub_category ?? null,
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
    totalMoney: row.totalmoney,
  };
}
