// Live exchange rates from Wise (the public rate the wise.com converter shows).
// wise.com sends no CORS headers, so the office calculator reads them through this route.
// Only a fixed set of currencies is allowed, so this is not an open proxy.
import { httpError } from "./repository.mjs";

const ALLOWED = new Set(["USD", "JPY", "KRW", "PHP", "CNY", "TWD", "VND"]);
const TTL_MS = 60_000;
const cache = new Map(); // "USD-KRW" -> { at, rate }

async function fetchRate(source, target) {
  const key = `${source}-${target}`;
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < TTL_MS) return hit.rate;
  const res = await fetch(`https://wise.com/rates/live?source=${source}&target=${target}`, {
    headers: { accept: "application/json" },
    signal: AbortSignal.timeout(8000),
  });
  if (!res.ok) throw httpError(502, `Wise rate ${key} failed (${res.status}).`);
  const j = await res.json();
  const value = Number(j?.value);
  if (!(value > 0)) throw httpError(502, `Wise rate ${key} returned no value.`);
  const rate = { source, target, value, time: Number(j.time) || Date.now() };
  cache.set(key, { at: Date.now(), rate });
  return rate;
}

// pairs = "USD-KRW,JPY-KRW" (at most 8)
export async function wiseRates(pairs) {
  const list = String(pairs || "USD-KRW,JPY-KRW").split(",").map((p) => p.trim().toUpperCase()).filter(Boolean);
  if (list.length > 8) throw httpError(400, "Too many pairs.");
  const out = [];
  for (const p of list) {
    const [s, t] = p.split("-");
    if (!ALLOWED.has(s) || !ALLOWED.has(t) || s === t) throw httpError(400, `Pair not allowed: ${p}`);
    out.push(fetchRate(s, t));
  }
  return { provider: "wise", rates: await Promise.all(out) };
}
