// Office › ID CARD › NAT SYNC: one pass over EVERY student in person, reading smeadmin (read-only there):
//   - nationality: filled where person.nationality is empty
//   - passport:    linked (hash + last 4 in student_identity, studentPassport.mjs) where the student has no link yet
// Saved right away, batch by batch; the screen calls syncBatch({ after }) again with `next` until `done`
// and downloads the per-student result as a CSV at the end.
//
// Matching (same rule as PASSPORT SYNC): smeadmin student_list.php searched by name, same name ignoring
// case/order/"(family)". A student has one smeadmin row per course.
//   nationality: every row found gives the same nation -> that one; else the row starting on person.s_date.
//   passport:    the row starting on person.s_date, or the only row found (never a guess between several).
// smeadmin writes the nation in Korean ("중국"); it is stored as an ISO 3166 alpha-3 code (CHN).
import { httpError } from "./repository.mjs";
import { rest } from "./supabaseRepository.mjs";
import { createSmeadminClient, normalizePassport, sameName } from "./smeadmin.mjs";
import { linkPassport, passportReady } from "./studentPassport.mjs";

const BATCH = 15;
const CONCURRENCY = 5;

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


async function linkedIds(ids) {
  try {
    const rows = await rest(`student_identity?select=person_id&person_id=in.(${ids.join(",")})`);
    return new Set(rows.map((r) => Number(r.person_id)));
  } catch (error) {
    if (/student_identity/.test(String(error?.message || ""))) return null; // table missing: skip passports
    throw error;
  }
}

function uniq(list) {
  return [...new Set(list)];
}

export async function syncBatch({ after } = {}, staffLoginId = "") {
  await requireColumn();
  const start = Number(after) || 0;
  const people = await rest(`person?select=id,name,campus,nationality,s_date,e_date&id=gt.${start}&order=id.asc&limit=${BATCH}`);
  const report = { checked: people.length, natSaved: 0, ppLinked: 0, rows: [], errors: [], passportOff: "", next: start, done: people.length < BATCH };
  if (!people.length) return { ...report, done: true };
  report.next = Number(people[people.length - 1].id);

  const linked = await linkedIds(people.map((p) => p.id));
  const doPassport = passportReady() && linked !== null;
  if (!passportReady()) report.passportOff = "PASSPORT_HMAC_SECRET is not set: passports were skipped.";
  else if (linked === null) report.passportOff = "student_identity table is missing: passports were skipped.";

  const todo = people.filter((p) => !String(p.nationality || "").trim() || (doPassport && !linked.has(Number(p.id))));
  if (!todo.length) return report;

  const client = createSmeadminClient({
    baseUrl: process.env.SMEADMIN_BASE_URL || "http://www.smeadmin.com/gnuboard4",
    loginId: process.env.SMEADMIN_LOGIN_ID, password: process.env.SMEADMIN_PASSWORD,
  });
  try {
    await client.login();
    const results = await pool(todo, CONCURRENCY, async (p) => {
      const needNat = !String(p.nationality || "").trim();
      const needPp = doPassport && !linked.has(Number(p.id));
      const out = { id: Number(p.id), name: p.name, campus: p.campus, nationality: p.nationality || "", nat: needNat ? "" : "had", passport: needPp ? "" : (doPassport ? "had" : "skipped") };
      const found = (await client.searchStudents(p.name)).filter((s) => sameName(s.name, p.name) || sameName(s.englishName, p.name));
      if (!found.length) {
        if (needNat) out.nat = "not found";
        if (needPp) out.passport = "not found";
        return out;
      }
      const exact = found.filter((s) => p.s_date && s.startDate === p.s_date);
      if (needNat) {
        const all = uniq(found.map((s) => nationCode(s.nationality)).filter(Boolean));
        const ex = uniq(exact.map((s) => nationCode(s.nationality)).filter(Boolean));
        const nation = all.length === 1 ? all[0] : ex.length === 1 ? ex[0] : "";
        if (nation) {
          const rows = await rest(`person?id=eq.${out.id}&${EMPTY}&select=id`, { method: "PATCH", headers: { prefer: "return=representation" }, body: { nationality: nation } });
          out.nat = rows.length ? "saved" : "had";
          out.nationality = nation;
        } else out.nat = all.length ? `different (${all.join("/")})` : "blank on smeadmin";
      }
      if (needPp) {
        const pick = exact.length === 1 ? exact[0] : found.length === 1 ? found[0] : null;
        if (!pick) out.passport = "several on smeadmin";
        else {
          const d = await client.studentDetail(pick.studentNo);
          const norm = normalizePassport(d.passport);
          if (!norm) out.passport = "blank on smeadmin";
          else {
            const birth = /^\d{4}-\d{2}-\d{2}$/.test(d.birthDate) ? d.birthDate : null;
            const r = await linkPassport({ id: out.id }, norm, { nameEn: d.englishName || pick.englishName || p.name, birthDate: birth, by: `natsync:${staffLoginId}` });
            out.passport = r === "kept" ? "used by a newer row" : `linked •••${norm.slice(-4)}`;
          }
        }
      }
      return out;
    });
    results.forEach((r, i) => {
      if (!r.ok) { report.errors.push(`${todo[i].name}: ${r.error.message}`); return; }
      const v = r.value;
      if (v.nat === "saved") report.natSaved++;
      if (v.passport.startsWith("linked")) report.ppLinked++;
      report.rows.push(v);
    });
  } finally {
    await client.logout();
  }
  return report;
}
