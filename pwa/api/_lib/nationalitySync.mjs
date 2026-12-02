// Office › ID CARD › NAT SYNC: fill person.nationality of current students from smeadmin (read-only there).
//
// Two steps so staff see the result before anything is written:
//   previewBatch({ after })  -> matches found on smeadmin for one batch of current students with no nationality.
//                               Nothing is written. The browser loops over batches with `next` until `done`.
//   apply({ items })         -> writes [{ id, nationality }] (only where person.nationality is still empty).
//
// Matching (same rule as PASSPORT SYNC): smeadmin student_list.php searched by name, same name ignoring
// case/order/"(family)". A student has one smeadmin row per course; when every row found gives the same
// nation that nation is used, otherwise the row that starts on the same day as person.s_date.
// smeadmin writes the nation in Korean ("중국"); it is stored as an ISO 3166 alpha-3 code (CHN).
import { httpError } from "./repository.mjs";
import { rest } from "./supabaseRepository.mjs";
import { createSmeadminClient, sameName } from "./smeadmin.mjs";

const BATCH = 20;
const CONCURRENCY = 4;
const PH_OFFSET_MS = 8 * 60 * 60 * 1000;

const KO_NATIONS = {
  중국: "CHN", 일본: "JPN", 대만: "TWN", 타이완: "TWN", 베트남: "VNM", 한국: "KOR", 대한민국: "KOR", 태국: "THA",
  몽골: "MNG", 러시아: "RUS", 사우디: "SAU", 사우디아라비아: "SAU", 카자흐스탄: "KAZ", 우즈베키스탄: "UZB",
  키르기스스탄: "KGZ", 타지키스탄: "TJK", 투르크메니스탄: "TKM", 아제르바이잔: "AZE", 우크라이나: "UKR",
  브라질: "BRA", 콜롬비아: "COL", 칠레: "CHL", 멕시코: "MEX", 페루: "PER", 에콰도르: "ECU", 아르헨티나: "ARG",
  베네수엘라: "VEN", 이탈리아: "ITA", 스페인: "ESP", 프랑스: "FRA", 독일: "DEU", 터키: "TUR", 튀르키예: "TUR",
  인도네시아: "IDN", 말레이시아: "MYS", 필리핀: "PHL", 싱가포르: "SGP", 캄보디아: "KHM", 라오스: "LAO",
  미얀마: "MMR", 인도: "IND", 방글라데시: "BGD", 네팔: "NPL", 파키스탄: "PAK", 스리랑카: "LKA", 쿠웨이트: "KWT",
  아랍에미리트: "ARE", 카타르: "QAT", 오만: "OMN", 바레인: "BHR", 이라크: "IRQ", 이란: "IRN", 요르단: "JOR",
  리비아: "LBY", 예멘: "YEM", 이집트: "EGY", 모로코: "MAR", 알제리: "DZA", 미국: "USA", 영국: "GBR",
  캐나다: "CAN", 호주: "AUS", 뉴질랜드: "NZL", 홍콩: "HKG", 마카오: "MAC",
};

// "중국" -> "CHN"; English codes/names are kept (upper case); unknown text is kept as written.
export function nationCode(value) {
  const raw = String(value ?? "").replace(/\s+/g, " ").trim();
  if (!raw) return "";
  const ko = KO_NATIONS[raw.replace(/\s+/g, "")];
  return ko || raw.toUpperCase();
}

function phToday() {
  return new Date(Date.now() + PH_OFFSET_MS).toISOString().slice(0, 10);
}

async function pool(items, size, fn) {
  const out = new Array(items.length);
  let next = 0;
  async function worker() {
    while (next < items.length) {
      const i = next++;
      try { out[i] = { ok: true, value: await fn(items[i]) }; } catch (error) { out[i] = { ok: false, error }; }
    }
  }
  await Promise.all(Array.from({ length: Math.min(size, items.length) }, worker));
  return out;
}

const EMPTY = "or=(nationality.is.null,nationality.eq.)";

async function requireColumn() {
  try {
    await rest("person?select=nationality&limit=1");
  } catch (error) {
    if (/nationality/.test(String(error?.message || ""))) {
      throw httpError(400, "Run api/migrations/supabase_person_nationality.sql in the Supabase SQL Editor first.");
    }
    throw error;
  }
}

// One batch of current students (course not ended) whose nationality is empty, by id after `after`.
export async function previewBatch({ after } = {}) {
  await requireColumn();
  const start = Number(after) || 0;
  const todo = await rest(`person?select=id,name,campus,s_date,e_date&id=gt.${start}&e_date=gte.${phToday()}&${EMPTY}&order=id.asc&limit=${BATCH}`);
  const report = { checked: todo.length, matches: [], noMatch: [], ambiguous: [], errors: [], next: start, done: todo.length < BATCH };
  if (!todo.length) return { ...report, done: true };
  report.next = todo[todo.length - 1].id;

  const client = createSmeadminClient({
    baseUrl: process.env.SMEADMIN_BASE_URL || "http://www.smeadmin.com/gnuboard4",
    loginId: process.env.SMEADMIN_LOGIN_ID, password: process.env.SMEADMIN_PASSWORD,
  });
  try {
    await client.login();
    const results = await pool(todo, CONCURRENCY, async (p) => {
      const found = (await client.searchStudents(p.name))
        .filter((s) => sameName(s.name, p.name) || sameName(s.englishName, p.name))
        .filter((s) => nationCode(s.nationality));
      if (!found.length) return { status: "noMatch" };
      const nations = [...new Set(found.map((s) => nationCode(s.nationality)))];
      if (nations.length === 1) return { status: "match", nation: nations[0], raw: found[0].nationality };
      const exact = found.filter((s) => p.s_date && s.startDate === p.s_date);
      const exactNations = [...new Set(exact.map((s) => nationCode(s.nationality)))];
      if (exactNations.length === 1) return { status: "match", nation: exactNations[0], raw: exact[0].nationality };
      return { status: "ambiguous", options: nations };
    });
    results.forEach((r, i) => {
      const p = todo[i];
      if (!r.ok) { report.errors.push(`${p.name}: ${r.error.message}`); return; }
      const v = r.value;
      if (v.status === "match") report.matches.push({ id: Number(p.id), name: p.name, campus: p.campus, nationality: v.nation, smeadmin: v.raw });
      else if (v.status === "ambiguous") report.ambiguous.push(`${p.name} (${v.options.join("/")})`);
      else report.noMatch.push(p.name);
    });
  } finally {
    await client.logout();
  }
  return report;
}

// Write the confirmed matches. Rows that got a nationality in the meantime are left alone.
export async function apply({ items } = {}) {
  await requireColumn();
  if (!Array.isArray(items) || !items.length) throw httpError(400, "Nothing to save.");
  if (items.length > 5000) throw httpError(400, "Too many rows at once (max 5000).");
  const byNation = new Map();
  for (const it of items) {
    const id = Number(it?.id);
    const nation = nationCode(it?.nationality);
    if (!Number.isInteger(id) || id <= 0) throw httpError(400, "Invalid student id.");
    if (!nation || nation.length > 30) throw httpError(400, `Invalid nationality for id ${id}.`);
    if (!byNation.has(nation)) byNation.set(nation, []);
    byNation.get(nation).push(id);
  }
  let saved = 0;
  for (const [nation, ids] of byNation) {
    for (let i = 0; i < ids.length; i += 200) {
      const part = ids.slice(i, i + 200);
      const rows = await rest(`person?id=in.(${part.join(",")})&${EMPTY}&select=id`, {
        method: "PATCH",
        headers: { prefer: "return=representation" },
        body: { nationality: nation },
      });
      saved += rows.length;
    }
  }
  return { saved, skipped: items.length - saved };
}
