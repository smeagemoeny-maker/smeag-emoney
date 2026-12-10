#!/usr/bin/env node
// Export the staff activity log (Supabase staff_activity_log — the only copy for the Vercel site) as files,
// grouped by staff ID, by date and by hour (Philippine time).
//
//   node scripts/export-staff-logs.mjs                 # last 30 days up to today
//   node scripts/export-staff-logs.mjs 2026-11-01 2026-12-05
//
// Writes api/logs/export/<from>_<to>/
//   by-date/YYYY-MM-DD.csv        every entry of that day (all staff)
//   by-id/<loginId>.csv           every entry of one staff ID
//   by-id/<loginId>/YYYY-MM-DD.csv  one staff ID, one day
//   by-hour.csv                   date x hour x staff ID: number of actions, changes, failures, first/last time
//   summary-by-id.csv             one row per staff ID: days active, actions, changes, failures, logins, first/last seen
//   summary-by-date.csv           one row per date: staff active, actions, failures
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import "../src/env.mjs";
import { rest } from "../src/supabaseRepository.mjs";
import { safeLoginId } from "../src/activityLog.mjs";

const PH = 8 * 3600e3;
const phDay = (d) => new Date(d.getTime() + PH).toISOString().slice(0, 10);
const [fromArg, toArg] = process.argv.slice(2);
const to = toArg || phDay(new Date());
const from = fromArg || phDay(new Date(Date.parse(`${to}T00:00:00Z`) - 29 * 86400e3));
for (const d of [from, to]) if (!/^\d{4}-\d{2}-\d{2}$/.test(d)) throw new Error(`Bad date ${d} (YYYY-MM-DD).`);

const outDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), `../logs/export/${from}_${to}`);
const enc = encodeURIComponent;
const select = "id,created_at,login_id,staff_name,position,campus,action,method,path,status,ok,error,detail,ip,user_agent,duration_ms";
const filter = `created_at=gte.${enc(`${from}T00:00:00+08:00`)}&created_at=lte.${enc(`${to}T23:59:59.999+08:00`)}`;

const rows = [];
for (let offset = 0; ; offset += 1000) {
  const page = await rest(`staff_activity_log?select=${select}&${filter}&order=id.asc&offset=${offset}&limit=1000`);
  rows.push(...page);
  if (page.length < 1000) break;
}

const entries = rows.map((r) => {
  const ph = new Date(Date.parse(r.created_at) + PH).toISOString();
  return {
    date: ph.slice(0, 10), hour: ph.slice(11, 13), time: ph.slice(11, 19),
    loginId: r.login_id || "(no id)", name: r.staff_name || "", position: r.position || "", campus: r.campus || "",
    action: r.action, method: r.method, result: r.ok ? "OK" : `FAIL ${r.status}`, error: r.error || "",
    detail: r.detail ? JSON.stringify(r.detail) : "", ip: r.ip || "", device: r.user_agent || "", ms: r.duration_ms ?? "",
  };
});

const COLS = ["date", "time", "hour", "loginId", "name", "position", "campus", "action", "method", "result", "error", "detail", "ip", "device", "ms"];
const cell = (v) => { const s = String(v ?? ""); return /[",\n\r]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s; };
const csv = (cols, list) => `﻿${cols.join(",")}\n${list.map((e) => cols.map((c) => cell(e[c])).join(",")).join("\n")}\n`;
function write(rel, text) {
  const file = path.join(outDir, rel);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, text);
}
const groupBy = (list, key) => list.reduce((m, e) => { const k = key(e); (m.get(k) || m.set(k, []).get(k)).push(e); return m; }, new Map());

fs.rmSync(outDir, { recursive: true, force: true });
for (const [day, list] of groupBy(entries, (e) => e.date)) write(`by-date/${day}.csv`, csv(COLS, list));
// File names are case-insensitive on Mac/Windows: "MERYWIN" and "merywin" share one file (each row keeps its loginId).
for (const [file, list] of groupBy(entries, (e) => safeLoginId(e.loginId))) {
  write(`by-id/${file}.csv`, csv(COLS, list));
  for (const [day, dl] of groupBy(list, (e) => e.date)) write(`by-id/${file}/${day}.csv`, csv(COLS, dl));
}

const stats = (list) => ({
  actions: list.length,
  changes: list.filter((e) => e.method !== "GET").length,
  failures: list.filter((e) => e.result !== "OK").length,
  logins: list.filter((e) => e.action === "Login").length,
});
const byHour = [...groupBy(entries, (e) => `${e.date}|${e.hour}|${e.loginId}`)].map(([k, list]) => {
  const [date, hour, loginId] = k.split("|");
  return { date, hour: `${hour}:00-${hour}:59`, loginId, name: list[0].name, campus: list[0].campus, ...stats(list), first: list[0].time, last: list.at(-1).time };
}).sort((a, b) => (a.date + a.hour + a.loginId).localeCompare(b.date + b.hour + b.loginId));
write("by-hour.csv", csv(["date", "hour", "loginId", "name", "campus", "actions", "changes", "failures", "logins", "first", "last"], byHour));

const byId = [...groupBy(entries, (e) => e.loginId)].map(([loginId, list]) => ({
  loginId, name: list[0].name, position: list[0].position, campus: list[0].campus,
  days: new Set(list.map((e) => e.date)).size, ...stats(list),
  firstSeen: `${list[0].date} ${list[0].time}`, lastSeen: `${list.at(-1).date} ${list.at(-1).time}`,
})).sort((a, b) => b.actions - a.actions);
write("summary-by-id.csv", csv(["loginId", "name", "position", "campus", "days", "actions", "changes", "failures", "logins", "firstSeen", "lastSeen"], byId));

const byDate = [...groupBy(entries, (e) => e.date)].map(([date, list]) => ({
  date, staff: new Set(list.map((e) => e.loginId)).size, ...stats(list),
}));
write("summary-by-date.csv", csv(["date", "staff", "actions", "changes", "failures", "logins"], byDate));

console.log(`${entries.length} entries, ${byId.length} staff IDs, ${byDate.length} days -> ${outDir}`);
