// E-MONEY BALANCE: one e-money pool across all campuses, traced from where it was charged to where it was spent.
//
// A card can be charged at one campus office (Encanto) and spent at another campus's store (Capital Cafe,
// Tarlac Store, ...). The office that took the cash holds it, the campus that sold the goods earns it,
// so the report shows, for a period:
//   - per origin (charging office): opening balance + charged - used = closing balance still on cards;
//   - an origin x point-of-use matrix (who sold the e-money charged where);
//   - what each campus owes the others (e-money charged at A, spent at B => A pays B);
//   - the balance check: the traced closing balance vs SUM(person.totalmoney), and card chain breaks.
//
// How e-money is traced: every card's bank + beforebank rows are replayed from the first row (2025-04,
// the start of the online history). Each increase becomes a "lot" tagged with its origin; each decrease
// uses up the oldest lots first (FIFO). Where a row's beforeamount does not match the replayed balance
// (balance from before the history starts, manual fixes, deleted rows), the gap is booked as an
// "Unknown" lot (gap > 0) or taken from the oldest lots (gap < 0), and counted as a chain break.
//
// Origin of an increase (office rows): the campus of the staff account in bank."order" (mgperson.campus),
// else bank.campus (older rows have no staff). Store-side increases (rare reversals) take the store campus.
// Point of use of a decrease: store rows -> the store named by the category ("Capital Cafe", "ENCANTO MART",
// "Pusan Mart Encanto Mart", ...); office rows -> the office campus + the category (Visa, Admin, CashOut, ...).
// PusanmartPayments (Pusan Pay) never touch the e-money balance and are not part of this report.
import { httpError } from "./repository.mjs";
import { rest } from "./supabaseRepository.mjs";

const PAGE = 1000;
const PARALLEL = 8;
const CACHE_MS = 2 * 60 * 1000;
const PH_OFFSET_MS = 8 * 60 * 60 * 1000;
const COLS = "id,uid,campus,beforeamount,category,transaction_type,payment,quantity,totalmoney,transaction_source,order,transaction_date";

export const CAMPUS_ORDER = ["Capital", "Encanto", "Tarlac", "Head Office", "Unknown"];

const round = (n) => Math.round(Number(n || 0) * 100) / 100;
const upper = (v) => String(v ?? "").trim().toUpperCase();
const EPS = 0.005;

function isoDay(value, name) {
  const s = String(value || "");
  const t = /^\d{4}-\d{2}-\d{2}$/.test(s) ? Date.parse(`${s}T00:00:00Z`) : NaN;
  if (Number.isNaN(t) || new Date(t).toISOString().slice(0, 10) !== s) throw httpError(400, `${name} must be a real date (YYYY-MM-DD).`);
  return s;
}

// campus of a campus/category/staff text ("Talrac" typo, "Pusan Mart" = the Capital store, ...)
export function campusOf(value) {
  const u = upper(value).replace(/\s+/g, " ");
  if (!u) return null;
  if (u.startsWith("PUSAN MART ENCANTO") || u.startsWith("ENCANTO")) return "Encanto";
  if (u.startsWith("PUSAN MART") || u.startsWith("CAPITAL")) return "Capital";
  if (/^(TARLAC|TALRAC|TALAC)/.test(u)) return "Tarlac";
  if (u.startsWith("HEAD OFFICE")) return "Head Office";
  if (u.startsWith("BAYDREAM")) return "Baydream";
  return null;
}

// Store (point of sale) of a store-side row: { campus, place }.
function storeOf(category, rowCampus) {
  const u = upper(category).replace(/\s+/g, " ");
  if (u.startsWith("PUSAN MART ENCANTO")) return { campus: "Encanto", place: "Pusan Mart Encanto" };
  if (u.startsWith("PUSAN MART")) return { campus: "Capital", place: "Pusan Mart (Capital)" };
  const campus = campusOf(category) || campusOf(rowCampus) || "Unknown";
  const place = /CAFE|CAFÉ|AMERICANO/.test(u) ? "Cafe" : /MART|STORE/.test(u) ? (campus === "Tarlac" ? "Store" : "Mart") : "Store (other)";
  return { campus, place: `${campus} ${place}`.replace(/^Unknown /, "") };
}

// Point-of-use columns, grouped by campus. Office categories are folded into a few columns.
function officePlace(category) {
  const c = upper(category);
  if (c === "CASHOUT") return "CashOut";
  if (c === "VISA") return "Visa";
  if (c === "ADMIN" || c === "EBILL" || c === "OFFICE") return "Admin / EBILL";
  if (c === "ACADEMIC" || c === "RECORDS") return "Academic / Records";
  if (/MASSAGE|CAR SERVICE|AIRPORT|VAN|DIVING|ACTIVIT/.test(c)) return "Services";
  return "Other office";
}

const isOfficeRow = (r) => String(r.transaction_source || "").trim().toLowerCase() === "office";

// ---------- loading (whole history, cached for 2 minutes) ----------

async function idBounds(table) {
  const [lo] = await rest(`${table}?select=id&order=id.asc&limit=1`);
  const [hi] = await rest(`${table}?select=id&order=id.desc&limit=1`);
  return lo && hi ? [Number(lo.id), Number(hi.id)] : null;
}

async function loadTable(table) {
  const b = await idBounds(table);
  if (!b) return [];
  const ranges = [];
  for (let a = b[0]; a <= b[1]; a += PAGE) ranges.push(a);
  const out = new Array(ranges.length);
  let next = 0;
  async function worker() {
    while (next < ranges.length) {
      const i = next++;
      const a = ranges[i];
      // ids are not dense, but a 1000-wide id window never holds more than 1000 rows
      out[i] = await rest(`${table}?select=${COLS}&id=gte.${a}&id=lt.${a + PAGE}&order=id.asc&limit=${PAGE}`);
    }
  }
  await Promise.all(Array.from({ length: PARALLEL }, worker));
  return out.flat().map((r) => ({ ...r, table }));
}

let cache = null;
async function loadAll() {
  if (cache && cache.until > Date.now()) return cache.value;
  const [before, bank, staff, people, graduates] = await Promise.all([
    loadTable("beforebank"),
    loadTable("bank"),
    rest("mgperson?select=login_id,campus"),
    loadPeople("person"),
    loadPeople("person_graduate_backup").catch(() => []),
  ]);
  const value = { rows: [...before, ...bank], staff, people, graduates, loadedAt: new Date().toISOString() };
  cache = { value, until: Date.now() + CACHE_MS };
  return value;
}

async function loadPeople(table) {
  const out = [];
  for (let offset = 0; ; offset += PAGE) {
    const page = await rest(`${table}?select=id,uid,studentid,name,campus,totalmoney&order=id.asc&offset=${offset}&limit=${PAGE}`);
    out.push(...page);
    if (page.length < PAGE) return out;
  }
}

// ---------- replay ----------

// One wallet = one card uid: the terminals and the office read and write the balance by card
// (bank.beforeamount is the card's balance), so the chain is continuous per uid.
function walletKey(r) {
  const uid = String(r.uid || "").trim().toLowerCase();
  return uid || null;
}

function phDay(ts) {
  return new Date(new Date(ts).getTime() + PH_OFFSET_MS).toISOString().slice(0, 10);
}

const SKEW_MS = 3 * 60 * 60 * 1000;

// One sale of several lines repeats the balance before/after the WHOLE sale on every line: rows next to
// each other (date order) with the same table, source, beforeamount and totalmoney are one group.
// Line amount: payment, except older terminal rows where payment is the unit price (x quantity); the
// group's own before - after decides which reading fits.
function toGroups(list) {
  const ts = (r) => new Date(r.transaction_date).getTime();
  const sorted = [...list].sort((a, b) => ts(a) - ts(b) || (a.table === b.table ? a.id - b.id : a.table === "beforebank" ? -1 : 1));
  const groups = [];
  for (const r of sorted) {
    const g = groups[groups.length - 1];
    const same = g && r.beforeamount != null && r.totalmoney != null
      && g.before === Number(r.beforeamount) && g.after === Number(r.totalmoney)
      && g.rows[0].table === r.table && String(g.rows[0].transaction_source) === String(r.transaction_source)
      && ts(r) - g.at < 10 * 60 * 1000;
    if (same) g.rows.push(r);
    else groups.push({ rows: [r], at: ts(r), before: r.beforeamount == null ? null : Number(r.beforeamount), after: r.totalmoney == null ? null : Number(r.totalmoney) });
  }
  for (const g of groups) {
    const sign = (r) => { const t = String(r.transaction_type || "").toLowerCase(); return t === "increase" ? 1 : t === "decrease" ? -1 : 0; };
    const plain = g.rows.map((r) => Math.abs(Number(r.payment || 0)));
    const times = g.rows.map((r, i) => plain[i] * Math.max(1, Number(r.quantity || 1)));
    const net = (list) => list.reduce((s, v, i) => s + sign(g.rows[i]) * v, 0);
    const want = g.before != null && g.after != null ? g.after - g.before : null;
    g.amounts = want != null && Math.abs(net(plain) - want) > 0.5 && Math.abs(net(times) - want) <= 0.5 ? times : plain;
  }
  return groups;
}

// Date order is not enough: the store terminal clock runs ~1h behind the office, and beforebank ids are
// not chronological. Walk the groups in date order, but when a group within the next few hours starts
// exactly at the running balance, take that one first (the balance chain decides).
function orderGroups(groups) {
  const out = [];
  const done = new Array(groups.length).fill(false);
  let balance = 0;
  let start = 0;
  for (let n = 0; n < groups.length; n++) {
    while (done[start]) start++;
    let pick = start;
    if (groups[start].before != null && Math.abs(groups[start].before - balance) > 0.5) {
      for (let i = start + 1; i < groups.length && groups[i].at - groups[start].at <= SKEW_MS; i++) {
        if (!done[i] && groups[i].before != null && Math.abs(groups[i].before - balance) <= 0.5) { pick = i; break; }
      }
    }
    done[pick] = true;
    const g = groups[pick];
    out.push(g);
    if (g.after != null) balance = g.after;
  }
  return out;
}

// Replays every card; calls onMove(day, origin, use, amount) for each piece of e-money used,
// onCharge(day, origin, amount) for each charge. Returns the lots still on each card.
function replay(rows, staffCampus, { onCharge, onUse, onBreak }) {
  const byCard = new Map();
  for (const r of rows) {
    const key = walletKey(r);
    if (!key) continue;
    if (!byCard.has(key)) byCard.set(key, []);
    byCard.get(key).push(r);
  }
  const lotsByCard = new Map();
  for (const [card, list] of byCard) {
    const groups = orderGroups(toGroups(list));
    const lots = []; // { origin, amount }, oldest first
    let balance = 0;
    let debt = 0;    // spent beyond the lots (overdraft); the next charge pays it back first
    let first = true;
    const take = (amount, day, use) => {
      let rest = amount;
      while (rest > EPS && lots.length) {
        const lot = lots[0];
        const used = Math.min(lot.amount, rest);
        onUse(day, lot.origin, use, used);
        lot.amount -= used;
        rest -= used;
        if (lot.amount <= EPS) lots.shift();
      }
      if (rest > EPS) { onUse(day, "Unknown", use, rest); debt += rest; }
    };
    const add = (origin, amount, day, gap) => {
      onCharge(day, origin, amount, gap);
      let left = amount;
      if (debt > EPS) {
        // pays back an overdraft: that money already went to a store, booked as "Unknown" origin
        const repay = Math.min(debt, left);
        onUse(day, origin, { campus: "Unknown", place: "Overdraft repaid" }, repay);
        onCharge(day, "Unknown", repay, true);
        debt -= repay;
        left -= repay;
      }
      if (left > EPS) lots.push({ origin, amount: left });
    };
    const fixTo = (target, r, day) => {
      const gap = target - balance;
      if (Math.abs(gap) <= 0.5) return;
      if (first && gap > 0) {
        // balance carried in from before the online history: the card's campus
        add(campusOf(r.campus) || "Unknown", gap, day, true);
      } else {
        onBreak(card, r, gap);
        if (gap > 0) add("Unknown", gap, day, true);
        else take(-gap, day, { campus: "Unknown", place: "Balance correction" });
      }
      balance = target;
    };
    for (const { rows: group, amounts } of groups) {
      const r0 = group[0];
      const day0 = phDay(r0.transaction_date);
      if (r0.beforeamount != null) fixTo(Number(r0.beforeamount), r0, day0);
      first = false;
      let moved = false;
      for (const [k, r] of group.entries()) {
        const day = phDay(r.transaction_date);
        const t = String(r.transaction_type || "").toLowerCase();
        const pay = amounts[k];
        const office = isOfficeRow(r);
        const officeCampus = office
          ? campusOf(staffCampus.get(String(r.order || "").trim().toLowerCase())) || campusOf(r.campus) || "Unknown"
          : null;
        if (t === "increase" && pay > 0) {
          add(office ? officeCampus : storeOf(r.category, r.campus).campus, pay, day, false);
          balance += pay;
          moved = true;
        } else if (t === "decrease" && pay > 0) {
          const useCampus = office ? campusOf(r.category) || officeCampus : null;
          take(pay, day, office ? { campus: useCampus, place: `${useCampus} ${officePlace(r.category)}` } : storeOf(r.category, r.campus));
          balance -= pay;
          moved = true;
        }
        // "exception" rows do not change the balance
      }
      const last = group[group.length - 1];
      if (moved && last.totalmoney != null) fixTo(Number(last.totalmoney), last, phDay(last.transaction_date));
    }
    lotsByCard.set(card, { lots, balance });
  }
  return lotsByCard;
}

// ---------- report ----------

export async function emoneyBalance({ from, to }) {
  const a = isoDay(from, "from");
  const b = isoDay(to, "to");
  if (b < a) throw httpError(400, "End date is before start date.");
  const { rows, staff, people, graduates, loadedAt } = await loadAll();
  const staffCampus = new Map(staff.map((s) => [String(s.login_id).toLowerCase(), s.campus]));

  const origins = new Map(); // origin -> { opening, charged, chargedUnknown, used, closing }
  const o = (k) => {
    if (!origins.has(k)) origins.set(k, { opening: 0, charged: 0, gapIn: 0, used: 0, gapOut: 0 });
    return origins.get(k);
  };
  const matrix = new Map(); // `${origin}|${useCampus}|${place}` -> amount (period only)
  let breaks = 0;
  const breakCards = new Set();
  let breakAmount = 0;
  let firstDay = null;

  const lotsByCard = replay(rows, staffCampus, {
    onCharge(day, origin, amount, gap) {
      if (!firstDay || day < firstDay) firstDay = day;
      if (day < a) o(origin).opening += amount;
      else if (day <= b) { if (gap) o(origin).gapIn += amount; else o(origin).charged += amount; }
    },
    onUse(day, origin, use, amount) {
      if (day < a) { o(origin).opening -= amount; return; }
      if (day > b) return;
      const correction = use.place === "Balance correction" || use.place === "Overdraft repaid";
      if (correction) o(origin).gapOut += amount;
      else o(origin).used += amount;
      if (!correction) {
        const k = `${origin}|${use.campus}|${use.place}`;
        matrix.set(k, (matrix.get(k) || 0) + amount);
      }
    },
    onBreak(card, r, gap) {
      const day = phDay(r.transaction_date);
      if (day >= a && day <= b) { breaks++; breakCards.add(card); breakAmount += gap; }
    },
  });

  // origin rows
  const originRows = [...origins.entries()].map(([origin, v]) => ({
    origin,
    opening: round(v.opening),
    charged: round(v.charged),
    used: round(v.used),
    corrections: round(v.gapIn - v.gapOut),
    closing: round(v.opening + v.charged + v.gapIn - v.used - v.gapOut),
  })).sort((x, y) => rank(x.origin) - rank(y.origin));

  // point-of-use columns
  const places = new Map(); // place -> campus
  for (const k of matrix.keys()) { const [, campus, place] = k.split("|"); places.set(place, campus); }
  const columns = [...places.entries()]
    .map(([place, campus]) => ({ place, campus }))
    .sort((x, y) => rank(x.campus) - rank(y.campus) || placeRank(x.place) - placeRank(y.place) || x.place.localeCompare(y.place));
  const cells = {};
  for (const [k, v] of matrix) {
    const [origin, , place] = k.split("|");
    (cells[origin] ||= {})[place] = round((cells[origin]?.[place] || 0) + v);
  }

  // settlement: e-money charged at A and spent at B's stores/services (not CashOut: that is A's cash going back)
  const owe = new Map(); // `${from}|${to}` -> amount
  for (const [k, v] of matrix) {
    const [origin, useCampus, place] = k.split("|");
    if (/CashOut$/.test(place)) continue;
    if (origin === useCampus || origin === "Unknown" || useCampus === "Unknown") continue;
    const key = `${origin}|${useCampus}`;
    owe.set(key, (owe.get(key) || 0) + v);
  }
  const pairs = [];
  const seen = new Set();
  for (const key of owe.keys()) {
    const [x, y] = key.split("|");
    const id = [x, y].sort().join("|");
    if (seen.has(id)) continue;
    seen.add(id);
    const xy = owe.get(`${x}|${y}`) || 0;
    const yx = owe.get(`${y}|${x}`) || 0;
    const net = xy - yx;
    pairs.push({
      a: x, b: y, aToB: round(xy), bToA: round(yx),
      payer: net >= 0 ? x : y, payee: net >= 0 ? y : x, net: round(Math.abs(net)),
    });
  }
  pairs.sort((p, q) => q.net - p.net);

  // ----- balance check, as of now (all rows replayed) -----
  // Ledger: the replayed balance of every card. Office: SUM(person.totalmoney).
  // Cards are matched by uid; a person whose uid starts with "G" has a released (Defaulted) card.
  let traced = 0;
  const outstanding = new Map();
  for (const { lots } of lotsByCard.values()) for (const l of lots) {
    traced += l.amount;
    outstanding.set(l.origin, (outstanding.get(l.origin) || 0) + l.amount);
  }
  const isReleased = (uid) => /^g[0-9a-f]{8,}$/i.test(String(uid || "").trim());
  const person = { total: 0, active: 0, released: 0, negative: 0, negativeCount: 0 };
  const byCard = new Map(); // active card uid -> { money, people: [...] }
  for (const p of people) {
    const m = Number(p.totalmoney || 0);
    person.total += m;
    if (m < 0) { person.negative += m; person.negativeCount++; }
    if (isReleased(p.uid)) { person.released += m; continue; }
    person.active += m;
    const k = walletKey(p);
    if (!k) continue;
    const c = byCard.get(k) || { money: 0, people: [] };
    c.money += m;
    c.people.push(p);
    byCard.set(k, c);
  }
  const mismatches = [];
  let matchedLedger = 0;
  for (const [card, { balance }] of lotsByCard) {
    const c = byCard.get(card);
    if (!c) continue;
    matchedLedger += balance;
    if (Math.abs(c.money - balance) > 0.5) {
      const p = c.people[c.people.length - 1];
      mismatches.push({ uid: p.uid, studentId: p.studentid, name: p.name, campus: p.campus, people: c.people.length, person: round(c.money), ledger: round(balance), diff: round(c.money - balance) });
    }
  }
  mismatches.sort((x, y) => Math.abs(y.diff) - Math.abs(x.diff));
  let noHistory = 0, noHistoryAmount = 0;
  for (const [card, c] of byCard) if (!lotsByCard.has(card) && Math.abs(c.money) > EPS) { noHistory++; noHistoryAmount += c.money; }
  // ledger cards no current person holds: released ("G" uid) or graduated (moved to person_graduate_backup)
  const plainUid = (uid) => String(uid || "").trim().toLowerCase().replace(/^g(?=[0-9a-f]{8,}$)/, "");
  const releasedCards = new Map();
  for (const p of people) if (isReleased(p.uid)) releasedCards.set(plainUid(p.uid), (releasedCards.get(plainUid(p.uid)) || 0) + Number(p.totalmoney || 0));
  const graduatedCards = new Map();
  let graduatedTotal = 0;
  for (const p of graduates) {
    const m = Number(p.totalmoney || 0);
    graduatedTotal += m;
    const k = plainUid(p.uid);
    if (k) graduatedCards.set(k, (graduatedCards.get(k) || 0) + m);
  }
  const leftOn = { released: { cards: 0, ledger: 0, office: 0 }, graduated: { cards: 0, ledger: 0, office: 0 }, none: { cards: 0, ledger: 0 } };
  for (const [card, { balance }] of lotsByCard) {
    if (byCard.has(card) || Math.abs(balance) <= EPS) continue;
    const kind = releasedCards.has(card) ? "released" : graduatedCards.has(card) ? "graduated" : "none";
    const x = leftOn[kind];
    x.cards++;
    x.ledger += balance;
    if (kind !== "none") x.office += (kind === "released" ? releasedCards : graduatedCards).get(card);
  }
  for (const x of Object.values(leftOn)) for (const k of Object.keys(x)) if (k !== "cards") x[k] = round(x[k]);

  return {
    from: a,
    to: b,
    historyStart: firstDay,
    loadedAt,
    rows: rows.length,
    origins: originRows,
    totals: sumRows(originRows),
    columns,
    cells,
    settlement: pairs,
    check: {
      asOf: loadedAt,
      // Ledger side
      ledgerBalance: round(traced),                       // every card, replayed
      outstandingByOrigin: Object.fromEntries([...outstanding].sort((x, y) => rank(x[0]) - rank(y[0])).map(([k, v]) => [k, round(v)])),
      matchedLedger: round(matchedLedger),                // cards held by a current (non-released) person
      notHeld: leftOn,                                    // ledger cards no current person holds, money left on them
      // Office side
      personBalance: round(person.total),                 // SUM(person.totalmoney), every row
      activeBalance: round(person.active),
      releasedBalance: round(person.released),            // persons with a "G" (released) uid
      graduatedBalance: round(graduatedTotal),            // person_graduate_backup (not in person any more)
      negativeBalance: round(person.negative),
      negativeCount: person.negativeCount,
      noHistoryCards: noHistory,                          // current persons with money but no ledger row
      noHistoryAmount: round(noHistoryAmount),
      // matched cards: person.totalmoney vs ledger
      difference: round(person.active - noHistoryAmount - matchedLedger),
      mismatchCards: mismatches.length,
      mismatches: mismatches.slice(0, 100),
      // breaks in the period: a row whose beforeamount/totalmoney does not follow from the previous row
      chainBreaks: breaks,
      chainBreakCards: breakCards.size,
      chainBreakAmount: round(breakAmount),
    },
  };
}

function rank(campus) {
  const i = CAMPUS_ORDER.indexOf(campus);
  return i < 0 ? CAMPUS_ORDER.length - 1 : i;
}

const PLACE_ORDER = ["Cafe", "Mart", "Store", "Pusan Mart", "Services", "Visa", "Admin", "Academic", "Other office", "CashOut"];
function placeRank(place) {
  const i = PLACE_ORDER.findIndex((p) => place.includes(p));
  return i < 0 ? PLACE_ORDER.length : i;
}

function sumRows(list) {
  const t = { opening: 0, charged: 0, used: 0, corrections: 0, closing: 0 };
  for (const r of list) for (const k of Object.keys(t)) t[k] += r[k];
  for (const k of Object.keys(t)) t[k] = round(t[k]);
  return t;
}
