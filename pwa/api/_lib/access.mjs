import crypto from "node:crypto";
import "./env.mjs";
import { httpError } from "./repository.mjs";
import { PUSAN_MART, PUSAN_MART_ENCANTO, isPusanMart } from "./stores.mjs";

// mgperson.campus enum uses the typo 'Talrac'; store_menus / the PWA use 'Tarlac'.
const CAFE_CAMPUS_BY_ACCOUNT = { CAPITAL: "Capital", ENCANTO: "Encanto", TALRAC: "Tarlac", TARLAC: "Tarlac" };
export const ALL_CAFE_CAMPUSES = ["Capital", "Encanto", "Tarlac"];
// Campus Manager accounts that may also use PusanMart pay / Pay List (login_id, case-insensitive).
const PUSAN_PAY_MANAGERS = new Set(["key"]);
// Accounts that run BOTH Pusan Marts (Capital + Encanto): products / stock / sales / reports of each,
// plus Pusan Pay / Pay List. No cafe, no office program (login_id, case-insensitive).
const PUSAN_MART_ALL_ACCOUNTS = new Set(["busan"]);
// The only Pusan Mart staff account that may edit the name / barcode or DELETE a Pusan Mart product (login_id,
// case-insensitive). The store staff (pscapital, psencanto) add stock, remove expired, return, register new products
// and, since 2026-12-29, change the cost and selling price. The stock quantity itself is edited by Head Office Admins
// only (pusanStockEdit), see allowedProductChanges().
const PUSAN_PRODUCT_EDITORS = new Set(["psmart"]);
// Pusan Mart admin accounts: BOTH Pusan Marts (Capital + Encanto), Pusan Pay, Pay List of each, and product
// edit / delete (login_id, case-insensitive). 2026-12-22: psmart (password login, PASSWORD_LOGIN_ACCOUNTS).
const PUSAN_MART_ADMIN_ACCOUNTS = new Set(["psmart"]);
// Accounts that must also give a password at login (mgperson.password = SHA-256 hex of it). Other accounts
// still log in by ID only. 2026-12-22. key: 2026-12-24, when it became a Head Office Admin.
const PASSWORD_LOGIN_ACCOUNTS = new Set(["psmart", "key"]);

// Role-only Campus Office accounts: login_id -> the student request types they handle. 2026-12-23.
//   overnight = Stay-out permission, cleaning = Housekeeping, pickup = E-MAX (CAR SERVICE = rent a car)
// They log in with a password (mgperson.password) and see ONLY those request types of their own campus in
// Campus Office (/campus-admin/): no POS, no office program, no other Campus Office tab.
// key is not role-limited: Head Office Admin since 2026-12-24 (every campus), with a password.
export const CAMPUS_ROLE_ACCOUNTS = {
  fumi: ["overnight", "cleaning"],
  aoi: ["overnight"],
  miku: ["overnight", "cleaning", "pickup"],
  doris: ["overnight"],
  anna: ["overnight"],
  choi: ["overnight", "cleaning", "pickup"],
};
for (const id of Object.keys(CAMPUS_ROLE_ACCOUNTS)) PASSWORD_LOGIN_ACCOUNTS.add(id);

// Accounts that may no longer log in (login_id, case-insensitive): refused at login, and accessFor() returns
// null so an already-open session is refused on its next request. The mgperson row and its sales stay.
// 2026-12-22: busan and ps-encanto, replaced by psmart (admin) / pscapital / psencanto (store staff).
const DISABLED_ACCOUNTS = new Set(["busan", "ps-encanto"]);
export function accountDisabled(loginId) {
  return DISABLED_ACCOUNTS.has(String(loginId || "").trim().toLowerCase());
}

export function passwordRequired(loginId) {
  return PASSWORD_LOGIN_ACCOUNTS.has(String(loginId || "").trim().toLowerCase());
}
// storedHash: mgperson.password (64-char SHA-256 hex). Throws 401 on a missing / wrong password.
export function assertPassword(storedHash, password) {
  const given = crypto.createHash("sha256").update(String(password || "")).digest("hex");
  const stored = String(storedHash || "").trim().toLowerCase();
  if (!password || stored.length !== given.length ||
      !crypto.timingSafeEqual(Buffer.from(given), Buffer.from(stored))) {
    throw httpError(401, password ? "Wrong password." : "This account needs a password.");
  }
}

// What a manager account may do in the POS.
//   Admin/Manager in PUSAN_MART_ADMIN_ACCOUNTS (psmart) -> both Pusan Marts, PusanMart pay, product edit / delete
//   Admin/Manager in PUSAN_MART_ALL_ACCOUNTS -> both Pusan Marts (Capital + Encanto) and PusanMart pay
//   Admin/Manager @ Pusan Mart       -> Pusan Mart sales, buyer lookup, PusanMart pay (no cafe, no charge)
//   Admin/Manager @ Pusan Mart Encanto -> ONLY the Encanto Pusan Mart (sales / stock in / register), no Pusan Pay
//                                        (Pusan Pay is the Capital Pusan Mart's PusanmartPayments); Pay List of the
//                                        Encanto store itself (daily closing / X Reading, payListCampuses)
//   Admin/Manager @ Capital/Encanto/Talrac -> ONLY the own campus: cafe AND mart sales, buyer lookup, office program
//                                        (Admin, and Managers in PUSAN_PAY_MANAGERS, also keep PusanMart pay)
//   Admin @ a campus that is none of the above -> every campus (incl. the office program)
//   martCampuses = campuses whose mart the account may sell at (each campus has its own mart).
//   E-money is charged ONLY in the office program (OFFICE MENU -> + INCREASE), never at a POS: canCharge is false for all.
//   anything else (Baydream Manager, Security, StoreOrder) -> no POS access
export function accessFor(manager) {
  const position = String(manager?.position || "");
  const campus = String(manager?.campus || "").toUpperCase();
  const loginId = String(manager?.login_id ?? manager?.loginId ?? "").toLowerCase();
  if (accountDisabled(loginId)) return null;

  const roleTypes = CAMPUS_ROLE_ACCOUNTS[loginId];
  if (roleTypes) {
    const own = CAFE_CAMPUS_BY_ACCOUNT[campus];
    // Any position: the rows were made as StoreOrder first, so older deployed code (which only lets Admin /
    // Manager in) refused them until this code was live.
    if (!own) return null;
    return { stores: [], cafeCampuses: [], martCampuses: [], canCharge: false, canPusanPay: false, office: false, pusanProductEdit: false,
      campusRequests: { campuses: [own], types: [...roleTypes] } };
  }

  if ((position === "Admin" || position === "Manager") && PUSAN_MART_ADMIN_ACCOUNTS.has(loginId)) {
    return { stores: ["mart"], cafeCampuses: [], martCampuses: [PUSAN_MART, PUSAN_MART_ENCANTO], canCharge: false, canPusanPay: true, office: false, pusanProductEdit: true };
  }
  if ((position === "Admin" || position === "Manager") && PUSAN_MART_ALL_ACCOUNTS.has(loginId)) {
    return { stores: ["mart"], cafeCampuses: [], martCampuses: [PUSAN_MART, PUSAN_MART_ENCANTO], canCharge: false, canPusanPay: true, office: false, pusanProductEdit: false };
  }
  if ((position === "Admin" || position === "Manager") && campus === PUSAN_MART_ENCANTO.toUpperCase()) {
    // Store staff (psencanto, ps-encanto): own store only. 2026-12-22.
    return { stores: ["mart"], cafeCampuses: [], martCampuses: [PUSAN_MART_ENCANTO], canCharge: false, canPusanPay: false, office: false, pusanProductEdit: false };
  }
  if ((position === "Admin" || position === "Manager") && campus === "PUSAN MART") {
    // Store staff (pscapital): Capital Pusan Mart only, input only (no product edit / delete). 2026-12-22.
    return { stores: ["mart"], cafeCampuses: [], martCampuses: [PUSAN_MART], canCharge: false, canPusanPay: true, office: false, pusanProductEdit: PUSAN_PRODUCT_EDITORS.has(loginId) };
  }
  if ((position === "Admin" || position === "Manager") && CAFE_CAMPUS_BY_ACCOUNT[campus]) {
    const own = CAFE_CAMPUS_BY_ACCOUNT[campus];
    return { stores: ["cafe", "mart"], cafeCampuses: [own], martCampuses: [own], canCharge: false, canPusanPay: position === "Admin" || PUSAN_PAY_MANAGERS.has(loginId), office: true, pusanProductEdit: false };
  }
  if (position === "Admin") {
    return { stores: ["cafe", "mart"], cafeCampuses: ALL_CAFE_CAMPUSES, martCampuses: [...ALL_CAFE_CAMPUSES, PUSAN_MART, PUSAN_MART_ENCANTO], canCharge: false, canPusanPay: true, office: true, pusanProductEdit: true, pusanStockEdit: true };
  }
  return null;
}

// ---------- signed session token (HMAC, no extra dependency) ----------

const TOKEN_TTL_MS = 12 * 60 * 60 * 1000;
const secret = process.env.TOKEN_SECRET || crypto.randomBytes(32).toString("hex");
if (!process.env.TOKEN_SECRET) {
  console.warn("TOKEN_SECRET is not set: using a random secret, so logins expire when the API restarts.");
}

function sign(data) {
  return crypto.createHmac("sha256", secret).update(data).digest("base64url");
}

export function issueToken(manager) {
  const payload = {
    id: manager.id,
    loginId: manager.login_id,
    name: manager.name,
    position: manager.position,
    campus: manager.campus,
    exp: Date.now() + TOKEN_TTL_MS,
  };
  const data = Buffer.from(JSON.stringify(payload)).toString("base64url");
  return `${data}.${sign(data)}`;
}

// allowRoleAccount: only the Campus Office request routes (app.mjs campusRequestRoute) accept role-only accounts
// (CAMPUS_ROLE_ACCOUNTS); every other route refuses them.
export function verifyRequest(req, { allowRoleAccount = false } = {}) {
  const header = String(req.headers.authorization || "");
  const token = header.startsWith("Bearer ") ? header.slice(7) : "";
  const [data, signature] = token.split(".");
  if (!data || !signature) throw httpError(401, "Login required.");
  const expected = sign(data);
  if (signature.length !== expected.length || !crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) {
    throw httpError(401, "Invalid login session. Please log in again.");
  }
  const payload = JSON.parse(Buffer.from(data, "base64url").toString("utf8"));
  if (!(payload.exp > Date.now())) throw httpError(401, "Login session expired. Please log in again.");
  const access = accessFor(payload);
  if (!access) throw httpError(403, "This account cannot use the POS.");
  if (access.campusRequests && !allowRoleAccount) throw httpError(403, "This account can only handle its student requests in Campus Office.");
  return { session: payload, access };
}

// Signed session payload for the activity log, or null. Expired tokens still name who sent them.
export function peekSession(req) {
  try {
    const header = String(req.headers.authorization || "");
    const [data, signature] = (header.startsWith("Bearer ") ? header.slice(7) : "").split(".");
    if (!data || !signature) return null;
    const expected = sign(data);
    if (signature.length !== expected.length || !crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) return null;
    return JSON.parse(Buffer.from(data, "base64url").toString("utf8"));
  } catch {
    return null;
  }
}

// Activity log viewer (Admin page /admin/ and Office > LOG): every Admin account, all campuses
// (every Admin row in mgperson has a campus, the CEO's included, so a campus limit would hide the whole log).
export function activityLogScope(session) {
  if (session.position !== "Admin") throw httpError(403, "Only Admin accounts can view the activity log.");
  return {};
}

export function assertCanSell(access, store, campus) {
  if (!access.stores.includes(store)) throw httpError(403, `This account cannot sell at the ${store === "cafe" ? "cafe" : "mart"}.`);
  if (store === "cafe" && !access.cafeCampuses.some((c) => c.toUpperCase() === String(campus || "").toUpperCase())) {
    throw httpError(403, `This account cannot sell at the ${campus} cafe.`);
  }
  if (store === "mart" && !(access.martCampuses || []).some((c) => c.toUpperCase() === String(campus || "").toUpperCase())) {
    throw httpError(403, `This account cannot sell at the ${campus} mart.`);
  }
}

export function assertCanCharge(access, campus) {
  if (!access.canCharge) throw httpError(403, "E-money can only be charged in the SMEAG Office program (OFFICE MENU > + INCREASE).");
  if (!access.cafeCampuses.some((c) => c.toUpperCase() === String(campus || "").toUpperCase())) {
    throw httpError(403, `This account cannot charge at the ${campus} cafe.`);
  }
}

// Pay List (daily closing / X Reading / payments) is per Pusan Mart: the Capital one holds the Pusan Pay payments,
// so it needs canPusanPay; the Encanto one (barcode sales only, no Pusan Pay) is open to every account running that mart.
export function payListCampuses(access) {
  const marts = (access?.martCampuses || []).map((c) => c.toUpperCase());
  return [
    ...(access?.canPusanPay ? [PUSAN_MART] : []),
    ...(marts.includes(PUSAN_MART_ENCANTO.toUpperCase()) ? [PUSAN_MART_ENCANTO] : []),
  ];
}

// Returns the Pay List campus (default: the Capital Pusan Mart).
export function assertCanPayList(access, campus) {
  const wanted = String(campus || PUSAN_MART).trim().toUpperCase();
  const hit = payListCampuses(access).find((c) => c.toUpperCase() === wanted);
  if (!hit) throw httpError(403, `This account cannot view the ${campus || PUSAN_MART} Pay List.`);
  return hit;
}

export function assertCanPusanPay(access) {
  if (!access.canPusanPay) throw httpError(403, "This account cannot record PusanMart payments.");
}

// Products/history/report belong to one store: the Pusan Marts are marts, every other campus a cafe.
export function storeForCampus(campus) {
  return isPusanMart(campus) ? "mart" : "cafe";
}

export function assertCanManageStore(access, campus) {
  assertCanSell(access, storeForCampus(campus), campus);
}

// Full edit / delete of a Pusan Mart product (name, barcode, ...): psmart and Head Office Admins only.
export function assertCanEditProduct(access, campus) {
  assertCanManageStore(access, campus);
  if (isPusanMart(campus) && !access.pusanProductEdit) {
    throw httpError(403, "This account can change the cost and selling price only. Only psmart can edit or delete a Pusan Mart product.");
  }
}

// PATCH /api/products/:id. Pusan Mart rules (2026-12-29):
//   - store staff (pscapital, psencanto): cost and selling price only;
//   - psmart: everything except the stock quantity and the store;
//   - stock quantity: Head Office Admins only. Everyone else moves stock with Add Stock / Expired / Return / a sale,
//     which all leave a record.
// Fields sent with their current value are not a change (older screens send the whole form); they are dropped from
// the returned body, so an old stock number on a screen never overwrites what was sold meanwhile.
const PRICE_FIELDS = new Set(["payment", "cost"]);
export function allowedProductChanges(access, current, body = {}) {
  assertCanManageStore(access, current.campus);
  if (body.campus !== undefined) assertCanManageStore(access, body.campus);
  if (!isPusanMart(current.campus)) {
    if (body.campus !== undefined) assertCanEditProduct(access, body.campus);
    return body;
  }
  const numeric = new Set(["payment", "cost", "stock", "minStock"]);
  const same = (key, a, b) => {
    const blank = (v) => v === null || v === undefined || v === "";
    if (blank(a) || blank(b)) return blank(a) && blank(b);
    return numeric.has(key) ? Number(a) === Number(b) : String(a) === String(b);
  };
  const changes = Object.fromEntries(Object.entries(body).filter(([key, value]) => value !== undefined && !same(key, value, current[key])));
  if (!access.pusanStockEdit && (changes.stock !== undefined || changes.campus !== undefined)) {
    throw httpError(403, "재고 수량은 직접 수정할 수 없습니다. 입고 / 폐기 / 반품으로 처리하세요. / Stock quantity cannot be edited. Use Add Stock, Expired or Return.");
  }
  if (!access.pusanProductEdit && Object.keys(changes).some((key) => !PRICE_FIELDS.has(key))) {
    throw httpError(403, "이 계정은 원가와 판매가만 수정할 수 있습니다. / This account can change the cost and selling price only.");
  }
  if (changes.payment !== undefined || changes.cost !== undefined) {
    const cost = changes.cost !== undefined ? changes.cost : current.cost;
    const price = Number(changes.payment !== undefined ? changes.payment : current.payment);
    if (changes.cost !== undefined && !(Number(cost) > 0)) throw httpError(400, "원가는 0보다 커야 합니다. / Cost price must be above 0.");
    if (!(price >= Number(cost || 0))) throw httpError(400, "판매가는 원가보다 크거나 같아야 합니다. / Selling price must be equal to or higher than cost.");
  }
  return changes;
}

// Editing buyer profiles: office staff (Admin / campus Managers).
export function assertCanEditPeople(access) {
  if (!access.canCharge && !access.office) throw httpError(403, "This account cannot edit buyers.");
}

export function assertCanUseOffice(access) {
  if (!access.office) throw httpError(403, "This account cannot use the office program.");
}
