import {
  createCharge,
  createCheckout,
  createPusanmartPayment,
  findPersonByUid,
  listProducts,
  login,
} from "./repository.mjs";
import {
  mockCreateCharge,
  mockCreateCheckout,
  mockCreatePusanmartPayment,
  mockFindPersonByUid,
  mockListProducts,
  mockLogin,
} from "./mockRepository.mjs";
import * as supabaseRepo from "./supabaseRepository.mjs";
import {
  accessFor,
  assertCanCharge,
  assertCanEditPeople,
  assertCanManageStore,
  allowedProductChanges,
  assertCanEditProduct,
  assertCanPusanPay,
  assertCanPayList,
  assertCanSell,
  assertCanUseOffice,
  activityLogScope,
  issueToken,
  peekSession,
  verifyRequest,
} from "./access.mjs";
import { listActivity, recordActivity, shouldLog } from "./activityLog.mjs";
import * as mysqlBackoffice from "./backoffice.mjs";
import * as supabaseBackoffice from "./backofficeSupabase.mjs";
import { httpError } from "./repository.mjs";
import { PUSAN_MART, checkoutCategory, filterProductsForStore } from "./stores.mjs";
import * as office from "./office.mjs";
import { emoneyBalance } from "./emoneyBalance.mjs";
import * as studentPassport from "./studentPassport.mjs";
import * as nationalitySync from "./nationalitySync.mjs";
import { adminPurchases, purchaseCampuses, studentPurchasesById, studentPurchasesByQr, studentQrLinks } from "./purchases.mjs";
import * as campus from "./campus.mjs";
import * as campusBot from "./campusBot.mjs";
import * as smeRefund from "./smeadminRefund.mjs";
import * as localFee from "./localFee.mjs";
import * as localFeeRoster from "./localFeeRoster.mjs";
import { wiseRates } from "./fx.mjs";
import * as outing from "./outing.mjs";
import * as meter from "./meter.mjs";
import * as cardRelay from "./cardRelay.mjs";
import * as staffBot from "./staffBot.mjs";
import { manualFor } from "./staffManual.mjs";

const corsOrigin = process.env.CORS_ORIGIN || "*";
const useMockDb = process.env.USE_MOCK_DB === "true";
// DB_BACKEND=supabase (default) | mysql (legacy server, kept as a fallback during cutover).
const dbBackend = useMockDb ? "mock" : (process.env.DB_BACKEND || "supabase").toLowerCase();
if (!["mock", "supabase", "mysql"].includes(dbBackend)) throw new Error(`Unknown DB_BACKEND: ${dbBackend}`);
// Back-office screens (register/modify/history/report/buyers/pay list/office) follow the same switch.
const backoffice = dbBackend === "supabase" ? supabaseBackoffice : mysqlBackoffice;

const repo = useMockDb
  ? {
      createCharge: mockCreateCharge,
      createCheckout: mockCreateCheckout,
      createPusanmartPayment: mockCreatePusanmartPayment,
      findPersonByUid: mockFindPersonByUid,
      listProducts: mockListProducts,
      login: mockLogin,
    }
  : dbBackend === "supabase"
  ? {
      createCharge: supabaseRepo.createCharge,
      createCheckout: supabaseRepo.createCheckout,
      createPusanmartPayment: supabaseRepo.createPusanmartPayment,
      findPersonByUid: supabaseRepo.findPersonByUid,
      listProducts: supabaseRepo.listProducts,
      login: supabaseRepo.login,
    }
  : {
      createCharge,
      createCheckout,
      createPusanmartPayment,
      findPersonByUid,
      listProducts,
      login,
    };

const routes = [
  ["GET", /^\/api\/health$/, async () => ({ ok: true, service: "pusan-mart-api", mode: useMockDb ? "mock" : "live", db: dbBackend })],
  ["POST", /^\/api\/auth\/login$/, async ({ body }) => {
    const manager = await repo.login(body);
    if (!manager) return { manager: null };
    const access = accessFor(manager);
    if (!access) throw httpError(403, "This account cannot use the POS.");
    return { manager, access, token: issueToken(manager) };
  }],
  // Logout only writes the activity log row ("Logout"); the token is stateless, the screen forgets it.
  // The (possibly expired) token names who logged out — see peekSession().
  ["POST", /^\/api\/auth\/logout$/, async () => ({ ok: true })],
  // Student balance + purchases (/student/): the student ID is the key, no PIN; wrong IDs limited per IP.
  ["POST", /^\/api\/student\/by-id$/, async ({ req, body }) => {
    supabaseOnly();
    const ip = String(req.headers["x-forwarded-for"] || req.socket?.remoteAddress || "").split(",")[0].trim();
    return studentPurchasesById(body || {}, ip);
  }],
  // Same screen opened from the student's personal QR code (/student/#q=<token>); the signed token is the key.
  ["POST", /^\/api\/student\/qr$/, async ({ body }) => {
    supabaseOnly();
    return studentPurchasesByQr(body || {});
  }],
  // Same screen by passport number (/balance). Tries are limited per IP (studentPassport.mjs).
  ["POST", /^\/api\/student\/passport$/, async ({ req, body }) => {
    supabaseOnly();
    const ip = String(req.headers["x-forwarded-for"] || req.socket?.remoteAddress || "").split(",")[0].trim();
    return studentPassport.byPassport(body || {}, ip);
  }],
  // My Purchases on a PC without a card reader: a staff phone (Mart / Office "PC reader") sends the taps.
  // No login on this screen: the pairing's secret key is what lets it read the taps (cardRelay.createKiosk).
  ["POST", /^\/api\/card-relay\/kiosk$/, async () => {
    supabaseOnly();
    return cardRelay.createKiosk();
  }],
  ["POST", /^\/api\/card-relay\/kiosk\/(\d{4})\/poll$/, async ({ match, body }) => {
    supabaseOnly();
    return cardRelay.poll(match[1], body?.key, body?.after, body?.phone);
  }],
  ["POST", /^\/api\/card-relay\/kiosk\/(\d{4})\/close$/, async ({ match, body }) => {
    supabaseOnly();
    return cardRelay.close(match[1], body?.key);
  }],
  // Everything below needs a login token; sales/charges are checked against the account's access.
  // Store purchase history (receipts + items): Admin = every campus, campus Admin/Manager = own campus only.
  ["GET", /^\/api\/purchases$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    supabaseOnly();
    return adminPurchases(query(url, "from", "to", "campus", "store", "search"), purchaseCampuses(access));
  }],
  ["GET", /^\/api\/products$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const campus = url.searchParams.get("campus");
    const store = url.searchParams.get("store");
    if (store) {
      if (store !== "cafe" && store !== "mart") throw httpError(400, "Store must be 'cafe' or 'mart'.");
      if (!campus) throw httpError(400, "Campus is required with store.");
      // A sales screen only gets the products of a store this account may sell at (no other campus).
      assertCanSell(access, store, campus);
    }
    const rows = await repo.listProducts({ campus });
    // ?store=cafe|mart: only this campus, this store + unclassified products (stores.mjs).
    if (!store) return rows;
    return filterProductsForStore(rows, { campus, store });
  }],
  ["GET", /^\/api\/people\/by-nfc\/([^/]+)$/, async ({ req, match }) => {
    verifyRequest(req);
    return { person: await repo.findPersonByUid(decodeURIComponent(match[1])) };
  }],
  ["POST", /^\/api\/checkouts$/, async ({ req, body }) => {
    const { access } = verifyRequest(req);
    assertCanSell(access, body.store || "mart", body.campus);
    // A card the student froze in the SMEAG Campus app (lost card) cannot pay.
    if (dbBackend === "supabase") await campus.assertCardUsable(body.uid);
    return { checkout: await repo.createCheckout(body) };
  }],
  ["POST", /^\/api\/charges$/, async ({ req, body }) => {
    const { session, access } = verifyRequest(req);
    assertCanCharge(access, body.campus);
    // The staff id recorded in bank.`order` comes from the session, not the request body.
    return { charge: await repo.createCharge({ ...body, staffLoginId: session.loginId }) };
  }],
  // Phone as the PC's card reader (cardRelay.mjs): the PC pairs (4-digit code), the phone joins and sends taps.
  ["POST", /^\/api\/card-relay$/, async ({ req, body }) => {
    const { session } = verifyRequest(req);
    supabaseOnly();
    return cardRelay.create(session.loginId, body?.campus);
  }],
  ["POST", /^\/api\/card-relay\/(\d{4})\/poll$/, async ({ req, match, body }) => {
    verifyRequest(req);
    supabaseOnly();
    return cardRelay.poll(match[1], body?.key, body?.after, body?.phone);
  }],
  ["POST", /^\/api\/card-relay\/(\d{4})\/join$/, async ({ req, match }) => {
    const { session } = verifyRequest(req);
    supabaseOnly();
    return cardRelay.join(match[1], session.loginId);
  }],
  ["POST", /^\/api\/card-relay\/(\d{4})\/tap$/, async ({ req, match, body }) => {
    const { session } = verifyRequest(req);
    supabaseOnly();
    return cardRelay.tap(match[1], body?.uid, session.loginId);
  }],
  ["POST", /^\/api\/card-relay\/(\d{4})\/close$/, async ({ req, match, body }) => {
    verifyRequest(req);
    supabaseOnly();
    return cardRelay.close(match[1], body?.key);
  }],
  ["POST", /^\/api\/pusanmart\/payments$/, async ({ req, body }) => {
    const { session, access } = verifyRequest(req);
    assertCanPusanPay(access);
    // Pays from e-money now, so a frozen (lost) card is refused like at any other store.
    if (dbBackend === "supabase") await campus.assertCardUsable(body.uid);
    return { payment: await repo.createPusanmartPayment({ ...body, staffLoginId: session.loginId }) };
  }],

  // ----- back-office screens (MySQL or Supabase; the DBSQL mock does not have these tables) -----
  ["GET", /^\/api\/pusanmart\/payments$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "from", "to", "campus");
    const campusName = assertCanPayList(access, filter.campus);
    liveOnly();
    // Pusan Pay (PusanmartPayments) exists only at the Capital Pusan Mart.
    if (campusName !== PUSAN_MART) return { payments: [] };
    return { payments: await backoffice.listPusanmartPayments(filter) };
  }],
  ["GET", /^\/api\/pusanmart\/daily$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "from", "to", "campus");
    const campusName = assertCanPayList(access, filter.campus);
    if (dbBackend !== "supabase") throw httpError(501, "The PusanMart daily summary needs DB_BACKEND=supabase.");
    return supabaseBackoffice.pusanmartDaily({ ...filter, campus: campusName });
  }],
  ["PUT", /^\/api\/pusanmart\/daily\/(\d{4}-\d{2}-\d{2})$/, async ({ req, match, body }) => {
    const { session, access } = verifyRequest(req);
    assertCanPusanPay(access);
    if (dbBackend !== "supabase") throw httpError(501, "The PusanMart daily summary needs DB_BACKEND=supabase.");
    return { day: await supabaseBackoffice.savePusanmartCost(match[1], body, session.loginId) };
  }],
  ["POST", /^\/api\/products$/, async ({ req, body }) => {
    const { session, access } = verifyRequest(req);
    assertCanManageStore(access, body.campus);
    liveOnly();
    return { product: await backoffice.createProduct(body, session.loginId) };
  }],
  ["PATCH", /^\/api\/products\/(\d+)$/, async ({ req, match, body }) => {
    const { access } = verifyRequest(req);
    liveOnly();
    const current = await backoffice.getProduct(match[1]);
    const changes = allowedProductChanges(access, current, body);
    if (!Object.keys(changes).length) return { product: current };
    return { product: await backoffice.updateProduct(match[1], changes) };
  }],
  ["POST", /^\/api\/products\/(\d+)\/stock-moves$/, async ({ req, match, body }) => {
    const { session, access } = verifyRequest(req);
    if (dbBackend !== "supabase") throw httpError(501, "Stock in / expired needs DB_BACKEND=supabase.");
    const current = await backoffice.getProduct(match[1]);
    assertCanManageStore(access, current.campus);
    return await supabaseBackoffice.createStockMove(match[1], body, session.loginId);
  }],
  ["GET", /^\/api\/products\/(\d+)\/history$/, async ({ req, match, url }) => {
    const { access } = verifyRequest(req);
    if (dbBackend !== "supabase") throw httpError(501, "Item history needs DB_BACKEND=supabase.");
    const current = await backoffice.getProduct(match[1]);
    assertCanManageStore(access, current.campus);
    return await supabaseBackoffice.productHistory(match[1], query(url, "from"));
  }],
  ["POST", /^\/api\/stock-out$/, async ({ req, body }) => {
    const { session, access } = verifyRequest(req);
    if (!body?.campus) throw httpError(400, "campus is required.");
    assertCanManageStore(access, body.campus);
    if (dbBackend !== "supabase") throw httpError(501, "Stock Out needs DB_BACKEND=supabase.");
    return await supabaseBackoffice.createStockOut(body, session.loginId);
  }],
  ["GET", /^\/api\/stock-moves$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "from", "to", "campus", "productId");
    if (!filter.campus) throw httpError(400, "campus is required.");
    assertCanManageStore(access, filter.campus);
    if (dbBackend !== "supabase") throw httpError(501, "Stock in / expired needs DB_BACKEND=supabase.");
    return { moves: await supabaseBackoffice.listStockMoves(filter) };
  }],
  ["GET", /^\/api\/pusanmart\/restock$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "campus", "date");
    if (!filter.campus) throw httpError(400, "campus is required.");
    assertCanManageStore(access, filter.campus);
    if (dbBackend !== "supabase") throw httpError(501, "The restock list needs DB_BACKEND=supabase.");
    return supabaseBackoffice.pusanmartRestock(filter);
  }],
  ["GET", /^\/api\/stock-moves\/expiring$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "until", "since", "campus");
    if (!filter.campus) throw httpError(400, "campus is required.");
    assertCanManageStore(access, filter.campus);
    if (dbBackend !== "supabase") throw httpError(501, "Stock in / expired needs DB_BACKEND=supabase.");
    return { moves: await supabaseBackoffice.listExpiring(filter) };
  }],
  ["DELETE", /^\/api\/products\/(\d+)$/, async ({ req, match }) => {
    const { access } = verifyRequest(req);
    liveOnly();
    const current = await backoffice.getProduct(match[1]);
    assertCanEditProduct(access, current.campus);
    return await backoffice.deleteProduct(match[1]);
  }],
  ["GET", /^\/api\/sales$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "from", "to", "campus", "category");
    storeSalesFilter(access, filter, url);
    liveOnly();
    return { sales: await backoffice.listSales(filter) };
  }],
  ["GET", /^\/api\/reports\/sales$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    const filter = query(url, "from", "to", "campus", "category", "productCampus");
    storeSalesFilter(access, filter, url);
    liveOnly();
    return { report: await backoffice.salesReport(filter) };
  }],
  ["GET", /^\/api\/people$/, async ({ req, url }) => {
    verifyRequest(req);
    liveOnly();
    return { people: await backoffice.searchPeople(query(url, "search")) };
  }],
  ["PATCH", /^\/api\/people\/(\d+)$/, async ({ req, match, body }) => {
    const { access } = verifyRequest(req);
    assertCanEditPeople(access);
    liveOnly();
    return { person: await backoffice.updatePerson(match[1], body) };
  }],
  ["GET", /^\/api\/admin\/activity-log$/, async ({ req, url }) => {
    const { session } = verifyRequest(req);
    activityLogScope(session);
    if (dbBackend !== "supabase") throw httpError(501, "The activity log needs DB_BACKEND=supabase.");
    return listActivity(activityFilter(url));
  }],
  ["GET", /^\/api\/office\/menus$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    assertCanUseOffice(access);
    liveOnly();
    return { menus: await backoffice.listOfficeMenus(query(url, "campus")) };
  }],
  ["POST", /^\/api\/office\/transactions$/, async ({ req, body }) => {
    const { session, access } = verifyRequest(req);
    assertCanUseOffice(access);
    liveOnly();
    // bank.`order` = staff login_id, taken from the session like charges.
    return { transaction: await backoffice.createOfficeTransaction(body, session.loginId) };
  }],
  // Public: Wise live exchange rates for the office fee calculator (fixed currency list).
  ["GET", /^\/api\/fx\/wise$/, ({ url }) => wiseRates(url.searchParams.get("pairs"))],
  ["GET", /^\/api\/office\/local-fee-paid$/, async ({ req, url }) => {
    const { access } = verifyRequest(req);
    assertCanUseOffice(access);
    liveOnly();
    if (!backoffice.localFeesPaid) throw httpError(501, "Needs the Supabase backend.");
    return { rows: await backoffice.localFeesPaid(url.searchParams.get("uid")) };
  }],
  ["POST", /^\/api\/office\/transactions\/undo$/, async ({ req, body }) => {
    const { session, access } = verifyRequest(req);
    assertCanUseOffice(access);
    liveOnly();
    if (!backoffice.undoOfficeTransaction) throw httpError(501, "Undo needs the Supabase backend.");
    return { undo: await backoffice.undoOfficeTransaction(body, session.loginId) };
  }],

  // ----- SMEAG OFFICE tabs (office.mjs, Supabase only) -----
  officeRoute("GET", /^\/api\/office\/people$/, ({ url }) =>
    office.searchPeople(query(url, "uid", "uidLike", "name", "campus", "age", "startFrom", "endTo", "regDate", "endBefore"))),
  officeRoute("POST", /^\/api\/office\/people$/, ({ body }) => office.registerPeople(Array.isArray(body.people) ? body.people : [body])),
  officeRoute("POST", /^\/api\/office\/people\/import-new$/, ({ body, session }) => office.importNewStudents(body, session.loginId)),
  officeRoute("GET", /^\/api\/office\/people\/imports$/, ({ url }) => office.listImports(query(url, "from", "to", "campus"))),
  officeRoute("GET", /^\/api\/office\/people\/for-default$/, ({ url }) => office.findPersonForDefault(url.searchParams.get("uid"))),
  // ID CARD › QR PDF: personal "balance & purchases" QR link per student (purchases.mjs studentQrLinks).
  officeRoute("POST", /^\/api\/office\/people\/qr-links$/, ({ body }) => studentQrLinks(body?.ids)),
  // ID CARD › PASSPORT SYNC (smeadmin -> student_identity, a batch per call) / SET PASSPORT (one student by hand).
  officeRoute("POST", /^\/api\/office\/passports\/sync$/, ({ body, session }) => studentPassport.syncBatch(body || {}, session.loginId)),
  // ID CARD › NAT SYNC: every student, nationality + passport from smeadmin, one batch per call
  officeRoute("POST", /^\/api\/office\/nationalities\/sync$/, ({ body, session }) => nationalitySync.syncBatch(body || {}, session.loginId)),
  officeRoute("POST", /^\/api\/office\/people\/(\d+)\/passport$/, ({ match, body, session }) =>
    studentPassport.setPassport(match[1], body || {}, session.loginId)),
  officeRoute("PATCH", /^\/api\/office\/people\/(\d+)$/, ({ match, body }) => office.updatePerson(match[1], body)),
  officeRoute("POST", /^\/api\/office\/people\/(\d+)\/default$/, ({ match }) => office.defaultCard(match[1])),
  officeRoute("POST", /^\/api\/office\/photos$/, ({ body }) => office.uploadPhoto(body)),
  officeRoute("POST", /^\/api\/office\/graduates\/backup$/, ({ body }) => office.backupGraduates(body.ids)),
  officeRoute("GET", /^\/api\/office\/menu-list$/, ({ url }) => office.listMenus(query(url, "campus"))),
  officeRoute("POST", /^\/api\/office\/menu-list$/, ({ body }) => office.createMenu(body)),
  officeRoute("PATCH", /^\/api\/office\/menu-list\/(\d+)$/, ({ match, body }) => office.updateMenu(match[1], body)),
  officeRoute("DELETE", /^\/api\/office\/menu-list\/(\d+)$/, ({ match }) => office.deleteMenu(match[1])),
  officeRoute("GET", /^\/api\/office\/bank$/, ({ url }) =>
    office.listBank(query(url, "from", "to", "campus", "name", "age", "category", "subcategory"))),
  officeRoute("PATCH", /^\/api\/office\/bank\/(\d+)$/, ({ match, body }) => office.updateBank(match[1], body)),
  officeRoute("DELETE", /^\/api\/office\/bank\/(\d+)$/, ({ match }) => office.deleteBank(match[1])),
  officeRoute("GET", /^\/api\/office\/bank-categories$/, () => office.bankCategories()),
  officeRoute("GET", /^\/api\/office\/recharge-cashout$/, ({ url }) =>
    office.rechargeCashout(query(url, "campus", "from", "to", "rechargeCategory", "cashoutCategory"))),
  officeRoute("GET", /^\/api\/office\/payments$/, ({ url }) => office.paymentInquiry(query(url, "uid", "name", "campus", "from", "to"))),
  officeRoute("GET", /^\/api\/office\/transdata$/, ({ url }) => office.transDataList(query(url, "from", "to"))),
  officeRoute("POST", /^\/api\/office\/transdata$/, ({ body }) => office.transDataMove(body.ids)),
  officeRoute("GET", /^\/api\/office\/report$/, ({ url }) => office.report(query(url, "campus", "from", "to"))),
  // E-MONEY BALANCE: every campus, origin (charging office) -> point of use, ledger vs person balance
  officeRoute("GET", /^\/api\/office\/emoney-balance$/, ({ url }) => emoneyBalance(query(url, "from", "to"))),
  officeRoute("GET", /^\/api\/office\/report\/detail$/, ({ url }) => office.reportDetail(query(url, "campus", "from", "to", "category"))),
  // REPORT numbers are read-only: editing/saving corrections is disabled.
  officeRoute("PUT", /^\/api\/office\/report$/, () => { throw httpError(403, "The report cannot be edited."); }),
  // ----- SME REFUND tab: smeadmin refund requests -> e-money refund (smeadminRefund.mjs) -----
  officeRoute("GET", /^\/api\/office\/sme-refunds$/, ({ url, access }) => smeRefund.list(query(url, "status", "days"), access)),
  officeRoute("POST", /^\/api\/office\/sme-refunds\/sync$/, ({ session }) => smeRefund.sync(session.loginId)),
  officeRoute("GET", /^\/api\/office\/sme-refunds\/by-passport$/, ({ url, access }) =>
    smeRefund.findByPassport(url.searchParams.get("passport"), access)),
  officeRoute("POST", /^\/api\/office\/sme-refunds\/(\d+)\/link$/, ({ match, body, session, access }) =>
    smeRefund.linkCard(match[1], body, session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/sme-refunds\/(\d+)\/pay$/, ({ match, body, session, access }) =>
    smeRefund.pay(match[1], body, session.loginId, access)),
  // ----- LOCAL FEE (/simulator): fee sheets + payments received (localFee.mjs) -----
  officeRoute("GET", /^\/api\/office\/local-fees$/, ({ url, access }) =>
    localFee.list(query(url, "search", "status", "personId", "campus"), access)),
  officeRoute("POST", /^\/api\/office\/local-fees$/, ({ body, session, access }) => localFee.create(body, session.loginId, access)),
  officeRoute("GET", /^\/api\/office\/local-fees\/(\d+)$/, ({ match, access }) => localFee.get(match[1], access)),
  officeRoute("PUT", /^\/api\/office\/local-fees\/(\d+)$/, ({ match, body, session, access }) =>
    localFee.update(match[1], body, session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/local-fees\/(\d+)\/payments$/, ({ match, body, session, access }) =>
    localFee.pay(match[1], body, session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/local-fees\/(\d+)\/cancel$/, ({ match, session, access }) =>
    localFee.cancel(match[1], session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/local-fee-payments\/(\d+)\/void$/, ({ match, body, session, access }) =>
    localFee.voidPayment(match[1], body, session.loginId, access)),
  // ----- CALC popup: local fee list from Excel, linked to the tagged card (localFeeRoster.mjs) -----
  officeRoute("GET", /^\/api\/office\/local-fee-roster$/, ({ url, access }) =>
    url.searchParams.get("uid") ? localFeeRoster.forCard(url.searchParams.get("uid"), access) : localFeeRoster.search(url.searchParams.get("q"), access)),
  officeRoute("POST", /^\/api\/office\/local-fee-roster\/import$/, ({ body, session, access }) =>
    localFeeRoster.importRows(body, session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/local-fee-roster\/(\d+)\/link$/, ({ match, body, session, access }) =>
    localFeeRoster.link(match[1], body, session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/local-fee-roster\/(\d+)\/unlink$/, ({ match, session, access }) =>
    localFeeRoster.unlink(match[1], session.loginId, access)),
  // ----- ELECTRIC METER tab: room meter readings from photos (meter.mjs) -----
  officeRoute("GET", /^\/api\/office\/meter\/dates$/, ({ url, access }) => meter.dates(query(url, "campus"), access)),
  officeRoute("GET", /^\/api\/office\/meter\/readings$/, ({ url, access }) => meter.list(query(url, "campus", "date"), access)),
  officeRoute("POST", /^\/api\/office\/meter\/readings$/, ({ body, session, access }) => meter.save(body, session.loginId, access)),
  officeRoute("DELETE", /^\/api\/office\/meter\/readings\/(\d+)$/, ({ match, access }) => meter.remove(match[1], access)),
  officeRoute("POST", /^\/api\/office\/meter\/read-photo$/, ({ body }) => meter.readPhoto(body)),
  // ----- OUTING tab: students going out / overnight and coming back (outing.mjs) -----
  officeRoute("GET", /^\/api\/office\/outings$/, ({ url, access }) => outing.list(query(url, "view", "day", "from", "to", "campus"), access)),
  officeRoute("GET", /^\/api\/office\/outings\/by-uid\/([^/]+)$/, ({ match, access }) => outing.byUid(decodeURIComponent(match[1]), access)),
  officeRoute("POST", /^\/api\/office\/outings$/, ({ body, session, access }) => outing.checkOut(body, session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/outings\/(\d+)\/return$/, ({ match, session, access }) => outing.checkIn(match[1], session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/outings\/(\d+)\/undo-return$/, ({ match, session, access }) =>
    outing.undoReturn(match[1], session.loginId, access)),
  officeRoute("POST", /^\/api\/office\/outings\/(\d+)\/void$/, ({ match, body, session, access }) =>
    outing.voidOuting(match[1], body, session.loginId, access)),
  officeRoute("GET", /^\/api\/office\/activity-log$/, ({ url, session }) => {
    activityLogScope(session);
    return listActivity(activityFilter(url));
  }),
  // Staff work manual + 911 guide (staffManual.mjs) and the staff help bot that answers from it (staffBot.mjs).
  officeRoute("GET", /^\/api\/office\/manual$/, () => manualFor()),
  officeRoute("POST", /^\/api\/office\/bot$/, ({ body, session }) => staffBot.ask(session, body)),

  // ----- SMEAG Campus app: students (campus.mjs; student token, not a staff token) -----
  ["GET", /^\/api\/campus\/config$/, async () => campus.config()],
  ["POST", /^\/api\/campus\/activate$/, async ({ body }) => { supabaseOnly(); return campus.activate(body || {}); }],
  ["POST", /^\/api\/campus\/login$/, async ({ body }) => { supabaseOnly(); return campus.login(body || {}); }],
  ["POST", /^\/api\/campus\/find-id$/, async ({ req, body }) => {
    supabaseOnly();
    const ip = String(req.headers["x-forwarded-for"] || req.socket?.remoteAddress || "").split(",")[0].trim();
    return campus.findStudentId(body || {}, ip);
  }],
  // Personal QR code -> view-only session. A full PIN session for the same student (Authorization header) is kept.
  ["POST", /^\/api\/campus\/qr-login$/, async ({ req, body }) => {
    supabaseOnly();
    const current = await campus.verifyStudent(req).then((s) => ({ ...s, token: String(req.headers.authorization).slice(7) }), () => null);
    return campus.qrLogin(body || {}, current);
  }],
  studentViewRoute("GET", /^\/api\/campus\/me$/, ({ student }) => campus.me(student)),
  studentRoute("POST", /^\/api\/campus\/pin$/, ({ student, body }) => campus.changePin(student, body)),
  studentRoute("POST", /^\/api\/campus\/lang$/, ({ student, body }) => campus.setLang(student, body)),
  studentViewRoute("GET", /^\/api\/campus\/wallet$/, ({ student, url }) => campus.wallet(student, query(url, "kind", "before"))),
  studentRoute("POST", /^\/api\/campus\/card$/, ({ student, body }) => campus.setFrozen(student, body)),
  studentRoute("GET", /^\/api\/campus\/notices$/, ({ student }) => campus.notices(student)),
  studentRoute("GET", /^\/api\/campus\/catalog$/, ({ student, url }) => campus.catalog(student, query(url, "kind"))),
  studentRoute("GET", /^\/api\/campus\/housekeeping$/, () => campus.housekeeping()),
  studentRoute("POST", /^\/api\/campus\/upload$/, ({ student, body }) => campus.uploadFile(student, body || {})),
  studentRoute("GET", /^\/api\/campus\/requests$/, ({ student }) => campus.listRequests(student)),
  studentRoute("POST", /^\/api\/campus\/requests$/, ({ student, body }) => campus.submitRequest(student, body)),
  studentRoute("POST", /^\/api\/campus\/requests\/(\d+)\/cancel$/, ({ student, match }) => campus.cancelRequest(student, match[1])),
  // Checkout HOLD answer: {choice: "accept" (pay the extra amount) | "original" (check out by the deadline)}
  studentRoute("POST", /^\/api\/campus\/requests\/(\d+)\/hold$/, ({ student, match, body }) => campus.answerHold(student, match[1], body || {})),
  // Airport pickup / drop-off live map: GET = state, POST {pos?, meet?} = share position / pin the meeting place.
  studentRoute("GET", /^\/api\/campus\/requests\/(\d+)\/ride$/, ({ student, match }) => campus.studentRide(student, match[1])),
  studentRoute("POST", /^\/api\/campus\/requests\/(\d+)\/ride$/, ({ student, match, body }) => campus.studentRide(student, match[1], body || {})),
  // Driver's private link (no login): {token, pos?, meet?}
  ["POST", /^\/api\/campus\/driver$/, async ({ body }) => { supabaseOnly(); return campus.driverRide(body || {}); }],
  studentRoute("GET", /^\/api\/campus\/scores$/, ({ student }) => campus.scores(student)),
  studentRoute("POST", /^\/api\/campus\/bot$/, ({ student, body }) => campusBot.ask(student, body)),
  studentRoute("GET", /^\/api\/campus\/bot\/faq$/, ({ student, url }) => campusBot.faqList(student, query(url, "lang"))),

  // ----- SMEAG Campus app: staff (office login; campus managers see their own campus only) -----
  // Requests are also open to role-only accounts (access.campusRequests), limited to their request types.
  campusRequestRoute("GET", /^\/api\/campus-admin\/requests$/, ({ campuses, types, url }) =>
    campus.staffListRequests(campuses, query(url, "status", "type", "search", "from", "to"), types)),
  campusRequestRoute("POST", /^\/api\/campus-admin\/requests\/(\d+)$/, ({ campuses, types, match, body, session }) =>
    campus.staffDecide(campuses, match[1], body, session.loginId, types)),
  // Checkout HOLD: {until: "YYYY-MM-DD", untilTime?: "HH:MM", fee, note?}
  campusRequestRoute("POST", /^\/api\/campus-admin\/requests\/(\d+)\/hold$/, ({ campuses, types, match, body, session }) =>
    campus.staffHold(campuses, match[1], body || {}, session.loginId, types)),
  campusRequestRoute("GET", /^\/api\/campus-admin\/requests\/(\d+)\/file$/, ({ campuses, types, match, url }) =>
    campus.staffFileLink(campuses, match[1], url.searchParams.get("field") || "attachment", types)),
  campusRequestRoute("POST", /^\/api\/campus-admin\/requests\/(\d+)\/ride$/, ({ campuses, types, match, body, session }) =>
    campus.staffAssignRide(campuses, match[1], body || {}, session.loginId, types)),
  campusHkRoute("GET", /^\/api\/campus-admin\/hkschedule$/, ({ campuses, url }) => campus.staffHkSchedule(campuses, query(url, "week", "dorm"))),
  campusHkRoute("GET", /^\/api\/campus-admin\/(hkclosed)$/, ({ campuses, match, session }) => campus.staffList(match[1], campuses, session)),
  campusHkRoute("POST", /^\/api\/campus-admin\/(hkclosed)$/, ({ campuses, match, body, session }) =>
    campus.staffCreate(match[1], campuses, body, session)),
  campusHkRoute("PATCH", /^\/api\/campus-admin\/(hkclosed)\/(\d+)$/, ({ campuses, match, body, session }) =>
    campus.staffUpdate(match[1], campuses, match[2], body, session)),
  campusHkRoute("DELETE", /^\/api\/campus-admin\/(hkclosed)\/(\d+)$/, ({ campuses, match, session }) =>
    campus.staffDelete(match[1], campuses, match[2], session)),
  campusStaffRoute("GET", /^\/api\/campus-admin\/(notices|catalog|faq)$/, ({ campuses, match, session }) => campus.staffList(match[1], campuses, session)),
  campusStaffRoute("POST", /^\/api\/campus-admin\/(notices|catalog|faq)$/, ({ campuses, match, body, session }) =>
    campus.staffCreate(match[1], campuses, body, session)),
  campusStaffRoute("PATCH", /^\/api\/campus-admin\/(notices|catalog|faq)\/(\d+)$/, ({ campuses, match, body, session }) =>
    campus.staffUpdate(match[1], campuses, match[2], body, session)),
  campusStaffRoute("DELETE", /^\/api\/campus-admin\/(notices|catalog|faq)\/(\d+)$/, ({ campuses, match, session }) =>
    campus.staffDelete(match[1], campuses, match[2], session)),
  campusStaffRoute("GET", /^\/api\/campus-admin\/hkeditors$/, ({ session }) => campus.staffHkEditors(session)),
  campusStaffRoute("PUT", /^\/api\/campus-admin\/hkeditors$/, ({ body, session }) => campus.staffSetHkEditors(session, body)),
  campusStaffRoute("GET", /^\/api\/campus-admin\/students$/, ({ campuses, url }) => campus.staffStudents(campuses, query(url, "search"))),
  campusStaffRoute("POST", /^\/api\/campus-admin\/students\/(\d+)\/activation$/, ({ campuses, match }) =>
    campus.staffActivationCode(campuses, match[1])),
  campusStaffRoute("POST", /^\/api\/campus-admin\/students\/(\d+)\/pin$/, ({ campuses, match, body }) =>
    campus.staffSetPin(campuses, match[1], body)),
  campusStaffRoute("POST", /^\/api\/campus-admin\/students\/(\d+)\/unfreeze$/, ({ campuses, match }) => campus.staffUnfreeze(campuses, match[1])),
  campusStaffRoute("GET", /^\/api\/campus-admin\/scores\/bycourse$/, ({ campuses }) => campus.staffScoresByCourse(campuses)),
  campusStaffRoute("GET", /^\/api\/campus-admin\/scores$/, ({ url }) => campus.staffScores(query(url, "studentId"))),
  campusStaffRoute("POST", /^\/api\/campus-admin\/scores$/, ({ body, session }) => campus.staffImportScores(body.rows, session.loginId)),
];

// Student route (SMEAG Campus app): student token only. Supabase backend only.
function studentRoute(method, pattern, handler) {
  return [method, pattern, async (ctx) => {
    supabaseOnly();
    const student = await campus.verifyStudent(ctx.req);
    return handler({ ...ctx, student });
  }];
}

// Balance / wallet only: student token or the view-only token from the personal QR code.
function studentViewRoute(method, pattern, handler) {
  return [method, pattern, async (ctx) => {
    supabaseOnly();
    const student = await campus.verifyStudentView(ctx.req);
    return handler({ ...ctx, student });
  }];
}

// Campus app staff route: office login, scoped to the campuses the account may handle.
function campusStaffRoute(method, pattern, handler) {
  return officeRoute(method, pattern, (ctx) => handler({ ...ctx, campuses: campus.staffCampuses(ctx.session, ctx.access) }));
}

// Campus Office request route: office accounts (every request type) or role-only accounts (access.mjs
// CAMPUS_ROLE_ACCOUNTS: their own campus and request types only).
function campusRequestRoute(method, pattern, handler) {
  return [method, pattern, async (ctx) => {
    const { session, access } = verifyRequest(ctx.req, { allowRoleAccount: true });
    if (!access.campusRequests) assertCanUseOffice(access);
    if (dbBackend !== "supabase") throw httpError(501, "The office program needs DB_BACKEND=supabase.");
    return handler({ ...ctx, session, access, campuses: campus.staffCampuses(session, access), types: campus.staffTypes(access) });
  }];
}

// Housekeeping closed times: office accounts, and role-only accounts that handle housekeeping ("cleaning").
// Who may change them is still campus.canEditHkClosed (Admin or campus_hk_editors).
function campusHkRoute(method, pattern, handler) {
  return [method, pattern, async (ctx) => {
    const { session, access } = verifyRequest(ctx.req, { allowRoleAccount: true });
    if (access.campusRequests) {
      if (!access.campusRequests.types.includes("cleaning")) throw httpError(403, "This account can only handle its student requests in Campus Office.");
    } else assertCanUseOffice(access);
    if (dbBackend !== "supabase") throw httpError(501, "The office program needs DB_BACKEND=supabase.");
    return handler({ ...ctx, session, access, campuses: campus.staffCampuses(session, access) });
  }];
}

// Office-program route: login + office access, Supabase backend only.
function officeRoute(method, pattern, handler) {
  return [method, pattern, async (ctx) => {
    const { session, access } = verifyRequest(ctx.req);
    assertCanUseOffice(access);
    if (dbBackend !== "supabase") throw httpError(501, "The office program needs DB_BACKEND=supabase.");
    return handler({ ...ctx, session, access });
  }];
}

function activityFilter(url) {
  return { ...query(url, "from", "to", "loginId", "action", "campus"), onlyWrites: url.searchParams.get("writes") === "1",
    onlyAuth: url.searchParams.get("auth") === "1" };
}

function supabaseOnly() {
  if (dbBackend !== "supabase") throw httpError(501, "Purchase history needs DB_BACKEND=supabase.");
}

function liveOnly() {
  if (useMockDb) throw httpError(501, "This screen needs the MySQL database (USE_MOCK_DB=false).");
}

// ?store=cafe|mart narrows history/report to that campus store's bank.category.
function storeSalesFilter(access, filter, url) {
  const store = url.searchParams.get("store");
  if (!store) {
    assertCanManageStore(access, filter.campus);
    return;
  }
  if (store !== "cafe" && store !== "mart") throw httpError(400, "Store must be 'cafe' or 'mart'.");
  assertCanSell(access, store, filter.campus);
  if (!filter.category) filter.category = checkoutCategory(store, filter.campus);
}

function query(url, ...names) {
  return Object.fromEntries(names.map((name) => [name, url.searchParams.get(name) || undefined]));
}

// Shared request handler: used by the local Node server (server.mjs) and the Vercel function (pwa/api).
// `pathname` overrides the URL path when a platform rewrite changed req.url.
export async function handleRequest(req, res, pathname) {
  setCors(res);
  if (req.method === "OPTIONS") {
    res.writeHead(204);
    res.end();
    return;
  }

  const startedAt = Date.now();
  // Fixed base: a bad Host header must not throw before the try block.
  const url = new URL(req.url || "/", "http://localhost");
  if (pathname) url.pathname = pathname;
  let body = {};
  let result = null;
  let status = 200;
  let errorMessage = null;
  try {
    const route = routes.find(([method, pattern]) => method === req.method && pattern.test(url.pathname));
    if (!route) throw httpError(404, "Not found");

    const [, pattern, handler] = route;
    const match = url.pathname.match(pattern);
    body = await readJson(req);
    result = await handler({ req, url, match, body });
  } catch (error) {
    status = error.status || 500;
    errorMessage = error.message || "Internal server error";
    if (status >= 500) console.error(error);
  }

  // Staff activity log (activityLog.mjs). Awaited before replying: a serverless function may stop after the response.
  if (shouldLog(req.method, url.pathname)) {
    await recordActivity({
      req, url, method: req.method, pathname: url.pathname, body, result, status,
      error: errorMessage, actor: peekSession(req), startedAt,
    });
  }
  if (errorMessage) sendJson(res, status, { error: errorMessage });
  else sendJson(res, 200, result);
}

async function readJson(req) {
  if (req.method === "GET" || req.method === "HEAD") return {};
  // Some hosts hand over an already-read stream; fall back to a pre-parsed body if there is one.
  if (req.readableEnded) return req.body && typeof req.body === "object" ? req.body : {};
  const chunks = [];
  for await (const chunk of req) chunks.push(chunk);
  const text = Buffer.concat(chunks).toString("utf8");
  if (!text) return {};
  try {
    return JSON.parse(text);
  } catch {
    const error = new Error("Invalid JSON body.");
    error.status = 400;
    throw error;
  }
}

function sendJson(res, status, payload) {
  res.writeHead(status, { "content-type": "application/json; charset=utf-8" });
  res.end(JSON.stringify(payload));
}

function setCors(res) {
  res.setHeader("access-control-allow-origin", corsOrigin);
  res.setHeader("access-control-allow-methods", "GET,POST,PUT,PATCH,DELETE,OPTIONS");
  res.setHeader("access-control-allow-headers", "content-type, authorization");
}
