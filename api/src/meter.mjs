// Office ELECTRIC METER tab (전기검침): room-by-room electricity meter readings.
//
//   readPhoto()   one meter photo -> Claude reads every meter in it: [{ room, reading, status, note }]
//                 (needs ANTHROPIC_API_KEY; without it the staff types the numbers by hand)
//   list()        readings of one campus on one day + each room's previous reading (usage = now - previous)
//   dates()       days that have saved readings (newest first)
//   save()        upsert rows for (campus, room, read_date); empty reading = unreadable / not read yet
//   remove()      delete one reading row (a room added by mistake)
//
// Table: api/migrations/supabase_electric_meter.sql. Photos are NOT stored (only the numbers).
import { httpError } from "./repository.mjs";
import { rest } from "./supabaseRepository.mjs";

const enc = encodeURIComponent;
const TABLE = "electric_meter_reading";
const COLS = "id,campus,room,read_date,reading,status,note,source,created_by,updated_by,created_at,updated_at";
const STATUSES = ["ok", "check", "unreadable"];
const SOURCES = ["photo", "manual", "excel"];
const MODEL = process.env.METER_MODEL || "claude-opus-5-5";
const MAX_IMAGE_BYTES = 3_500_000; // base64 JSON body must stay under Vercel's 4.5 MB limit

async function db(path, opts) {
  try {
    return await rest(path, opts);
  } catch (e) {
    if (new RegExp(TABLE).test(e.message) && /does not exist|Could not find|schema cache/i.test(e.message)) {
      throw httpError(501, "Run api/migrations/supabase_electric_meter.sql in the Supabase SQL Editor first.");
    }
    throw e;
  }
}

function campusOf(access, campus) {
  const c = String(campus || "").trim();
  if (!c) throw httpError(400, "Choose a campus.");
  if (access && access.cafeCampuses.length < 3 && !access.cafeCampuses.some((x) => x.toUpperCase() === c.toUpperCase())) {
    throw httpError(403, `This account cannot handle ${c}.`);
  }
  return c.toUpperCase();
}

function day(v, label = "Date") {
  const s = String(v || "").trim();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(s) || Number.isNaN(Date.parse(`${s}T00:00:00Z`))) throw httpError(400, `${label} must be YYYY-MM-DD.`);
  return s;
}

// "Room 415" / "415호" / " 415 " -> "415"; keeps letters such as "A-201"
export function cleanRoom(v) {
  return String(v ?? "").replace(/^\s*(room|rm\.?|no\.?)\s*/i, "").replace(/호\s*$/, "").replace(/\s+/g, "").toUpperCase().slice(0, 20);
}

function cleanReading(v) {
  if (v === null || v === undefined || String(v).trim() === "") return null;
  const n = Number(String(v).replace(/[,\s]/g, ""));
  if (!Number.isFinite(n) || n < 0 || n > 1e9) throw httpError(400, `Invalid meter reading: ${v}`);
  return Math.round(n * 10) / 10;
}

const roomSort = (a, b) => a.localeCompare(b, "en", { numeric: true });

// ---------- read ----------

export async function dates({ campus } = {}, access) {
  const c = campusOf(access, campus);
  const rows = await db(`${TABLE}?select=read_date&campus=eq.${enc(c)}&order=read_date.desc&limit=5000`);
  const count = new Map();
  for (const r of rows) count.set(r.read_date, (count.get(r.read_date) || 0) + 1);
  return { campus: c, dates: [...count].map(([d, n]) => ({ date: d, rooms: n })) };
}

export async function list({ campus, date } = {}, access) {
  const c = campusOf(access, campus);
  const d = day(date);
  const rows = await db(`${TABLE}?select=${COLS}&campus=eq.${enc(c)}&read_date=eq.${d}&limit=5000`);
  // previous = the newest earlier reading of each room that has a number
  const prev = await db(`${TABLE}?select=room,read_date,reading&campus=eq.${enc(c)}&read_date=lt.${d}&reading=not.is.null&order=read_date.desc&limit=20000`);
  const prevBy = new Map();
  for (const p of prev) if (!prevBy.has(p.room)) prevBy.set(p.room, p);
  const out = rows.map((r) => {
    const p = prevBy.get(r.room);
    const reading = r.reading == null ? null : Number(r.reading);
    const prevReading = p ? Number(p.reading) : null;
    return {
      id: Number(r.id), room: r.room, reading, status: r.status, note: r.note, source: r.source,
      prevDate: p ? p.read_date : null, prevReading,
      usage: reading != null && prevReading != null ? Math.round((reading - prevReading) * 10) / 10 : null,
      updatedBy: r.updated_by || r.created_by, updatedAt: r.updated_at,
    };
  });
  // rooms read last time but missing today, so staff can see what is left
  const missing = [...prevBy.values()].filter((p) => !rows.some((r) => r.room === p.room))
    .map((p) => ({ room: p.room, prevDate: p.read_date, prevReading: Number(p.reading) }));
  out.sort((a, b) => roomSort(a.room, b.room));
  missing.sort((a, b) => roomSort(a.room, b.room));
  return { campus: c, date: d, rows: out, missing };
}

// ---------- write ----------

export async function save(body = {}, loginId, access) {
  const c = campusOf(access, body.campus);
  const d = day(body.date);
  const input = Array.isArray(body.rows) ? body.rows : [];
  if (!input.length) throw httpError(400, "No readings to save.");
  if (input.length > 2000) throw httpError(400, "Too many rows (max 2000).");
  const byRoom = new Map();
  for (const r of input) {
    const room = cleanRoom(r.room);
    if (!room) throw httpError(400, "Every row needs a room number.");
    const reading = cleanReading(r.reading);
    let status = STATUSES.includes(r.status) ? r.status : "ok";
    if (reading == null) status = "unreadable";
    const source = SOURCES.includes(r.source) ? r.source : "manual";
    byRoom.set(room, {
      campus: c, room, read_date: d, reading, status, source,
      note: String(r.note ?? "").trim().slice(0, 300) || null,
      updated_by: loginId || null, updated_at: new Date().toISOString(), created_by: loginId || null,
    });
  }
  // keep the first author of a row that already exists
  const existing = await db(`${TABLE}?select=room,created_by&campus=eq.${enc(c)}&read_date=eq.${d}&limit=5000`);
  for (const e of existing) if (byRoom.has(e.room)) byRoom.get(e.room).created_by = e.created_by;
  await db(`${TABLE}?on_conflict=campus,room,read_date`, {
    method: "POST", body: [...byRoom.values()], headers: { Prefer: "resolution=merge-duplicates,return=minimal" },
  });
  return list({ campus: c, date: d }, access);
}

export async function remove(id, access) {
  const n = Number(id);
  if (!Number.isInteger(n) || n <= 0) throw httpError(400, "Invalid id.");
  const r = (await db(`${TABLE}?select=id,campus&id=eq.${n}`))[0];
  if (!r) throw httpError(404, "Reading not found.");
  campusOf(access, r.campus);
  await db(`${TABLE}?id=eq.${n}`, { method: "DELETE" });
  return { ok: true };
}

// ---------- photo -> numbers (Claude vision) ----------

const SYSTEM = `You read electricity meters (kWh) in photos taken by dormitory staff at SMEAG, a school in the Philippines.
A photo can show one meter or a panel with several meters. Each meter belongs to a room; the room number is usually written on a label, sticker, tape or the breaker next to the meter (it may be handwritten, upside down or partly hidden).

For every meter you can see, return:
- room: the room number exactly as written (digits/letters only, e.g. "415"). If no label is visible, give your best guess from the layout and say so in note, or "" if you cannot tell.
- reading: the whole-kWh number on the counter as a string of digits, ignoring the last digit if it is a red/differently coloured decimal drum or after a decimal point. Use "?" for each digit you cannot read (e.g. "?8232").
- status: "ok" when every digit and the room are clearly readable; "check" when a digit or the room is uncertain (glare, blur, dark, rolling digit) — put the alternative in note (e.g. "3rd digit may be 9 -> 1596"); "unreadable" when the number cannot be read at all.
- note: short reason in Korean when status is not "ok", else "".
Never invent meters that are not in the photo. A rolling drum between two digits: give the lower digit and mark "check".`;

const SCHEMA = {
  type: "object",
  properties: {
    meters: {
      type: "array",
      items: {
        type: "object",
        properties: {
          room: { type: "string" },
          reading: { type: "string" },
          status: { type: "string", enum: STATUSES },
          note: { type: "string" },
        },
        required: ["room", "reading", "status", "note"],
        additionalProperties: false,
      },
    },
  },
  required: ["meters"],
  additionalProperties: false,
};

let clientPromise = null;
function claudeClient() {
  if (!process.env.ANTHROPIC_API_KEY) return Promise.resolve(null);
  if (!clientPromise) {
    clientPromise = import("@anthropic-ai/sdk").then((m) => new m.default()).catch((error) => {
      console.error("Meter reader: @anthropic-ai/sdk is not installed.", error.message);
      return null;
    });
  }
  return clientPromise;
}

export async function readPhoto(body = {}) {
  const m = /^data:(image\/(?:jpeg|png|webp));base64,([A-Za-z0-9+/=]+)$/.exec(String(body.image || ""));
  if (!m) throw httpError(400, "Send the photo as a JPEG/PNG data URL.");
  if (m[2].length > MAX_IMAGE_BYTES) throw httpError(413, "The photo is too large. Take it again (it is resized automatically).");
  const client = await claudeClient();
  if (!client) {
    throw httpError(501, "Automatic reading is off (ANTHROPIC_API_KEY is not set on the server). Type the numbers by hand.");
  }
  const hint = String(body.hint || "").trim().slice(0, 200);
  const response = await client.beta.messages.create({
    model: MODEL,
    max_tokens: 8000,
    betas: ["server-side-fallback-2026-07-01"],
    fallbacks: "default",
    output_config: { effort: "high", format: { type: "json_schema", schema: SCHEMA } },
    system: SYSTEM,
    messages: [{
      role: "user",
      content: [
        { type: "image", source: { type: "base64", media_type: m[1], data: m[2] } },
        { type: "text", text: `Read every electricity meter in this photo.${hint ? `\nStaff hint: ${hint}` : ""}` },
      ],
    }],
  });
  if (response.stop_reason === "refusal") throw httpError(422, "The photo could not be read. Type the numbers by hand.");
  const text = response.content.filter((b) => b.type === "text").map((b) => b.text).join("");
  let parsed;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw httpError(502, "The meter reader gave an unexpected answer. Try again or type the numbers.");
  }
  const meters = (Array.isArray(parsed?.meters) ? parsed.meters : []).map((x) => {
    const raw = String(x.reading || "").replace(/[^\d?]/g, "");
    const clear = raw && !raw.includes("?");
    let status = STATUSES.includes(x.status) ? x.status : "check";
    if (!clear) status = "unreadable";
    const room = cleanRoom(x.room);
    const note = [String(x.note || "").trim(), !clear && raw ? `판독: ${raw}` : "", !room ? "방 번호 불명" : ""].filter(Boolean).join(" · ");
    return { room, reading: clear ? Number(raw) : null, raw, status: !room && status === "ok" ? "check" : status, note };
  });
  return { meters };
}

export const _test = { cleanRoom, cleanReading };
