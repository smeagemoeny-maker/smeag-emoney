/* E money Tag: the OFFICE MENU of the office console (../office/), made for a phone.
   Tap a student card (Web NFC, Android Chrome) -> pick an item -> DECREASE / INCREASE / EXCEPTION -> Confirm.
   Same API and rules as createOfficeMenu() in ../office/office.js:
     (Connect to PC: the phone is the card reader of a PC running the office console, /api/card-relay)
     /api/auth/login, /api/people/by-nfc/:uid, /api/office/menus, /api/office/local-fee-paid, /api/office/transactions */
(() => {
  'use strict';
  const $ = (id) => document.getElementById(id);
  const local = /^(localhost|127\.0\.0\.1)$/.test(location.hostname);
  const API = local ? new URLSearchParams(location.search).get('api') || 'http://localhost:8787' : location.origin;
  const SESSION = 'emoneyTagSession', LAST_ID = 'emoneyTagLastId', PC_KEY = 'emoneyTagPc';
  const NFC = window.PusanNfc;

  let session = null;
  let student = null;       // { uid, name, campus, studentId, balance (cents) }
  let menus = [], cat = null, item = null;
  let lines = [];           // { type, mMenu, sMenu, price (cents), qty }
  let pending = null;       // { sig, key }: the same cart keeps its key until it is saved, so a retry never charges twice
  let lookup = 0, saving = false;
  let pc = null, sending = false, sentTimer;   // pc = { code } while this phone is a PC's card reader
  let unsure = false;       // the last Save got no clear answer: the cart is locked until it is retried or checked

  /* ---------- helpers ---------- */
  const store = {
    get(area, k) { try { return window[area].getItem(k); } catch { return null; } },
    set(area, k, v) { try { v == null ? window[area].removeItem(k) : window[area].setItem(k, v); } catch { /* ignore */ } },
  };
  const cents = (v) => Math.round((parseFloat(v) || 0) * 100);
  const money = (c) => (c < 0 ? '−' : '') + (Math.abs(c) / 100).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  const signed = (c) => (c > 0 ? '+' : '') + money(c);
  // EXCEPTION is recorded but does not move the balance.
  const effect = (l) => (l.type === 'EXCEPTION' ? 0 : l.price * l.qty * (l.type === 'INCREASE' ? 1 : -1));
  const net = () => lines.reduce((a, l) => a + effect(l), 0);
  function node(tag, text, cls) {
    const n = document.createElement(tag);
    if (text != null) n.textContent = text;
    if (cls) n.className = cls;
    return n;
  }
  let toastTimer;
  function toast(msg, bad) {
    const t = $('toast');
    t.textContent = msg; t.className = bad ? 'bad' : ''; t.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { t.hidden = true; }, bad ? 5000 : 2500);
    if (bad && navigator.vibrate) navigator.vibrate([80, 60, 80]);
  }
  const openDialog = () => document.querySelector('dialog[open]');

  function ask(msg, yes) {
    return new Promise((resolve) => {
      const d = $('askDlg');
      let ok = false;
      $('aMsg').textContent = msg; $('aYes').textContent = yes;
      $('aYes').onclick = () => { ok = true; d.close(); };
      $('aNo').onclick = () => d.close();
      d.onclose = () => resolve(ok);
      d.showModal();
    });
  }

  async function api(method, path, body) {
    const headers = { Accept: 'application/json' };
    if (body) headers['Content-Type'] = 'application/json';
    if (session) headers.Authorization = 'Bearer ' + session.token;
    const ctl = new AbortController();
    const timer = setTimeout(() => ctl.abort(), 30000);
    let res, data;
    try {
      res = await fetch(API + path, { method, headers, cache: 'no-store', body: body && JSON.stringify(body), signal: ctl.signal });
      data = await res.json().catch(() => null);
    } catch {
      throw Object.assign(new Error('No connection to the server. Check the internet and try again.'), { status: 0 });
    } finally { clearTimeout(timer); }
    if (res.status === 401 && path !== '/api/auth/login') {
      setSession(null);
      throw Object.assign(new Error('Your login has expired. Log in again.'), { status: 401 });
    }
    if (!res.ok || !data) throw Object.assign(new Error(data?.error || data?.message || 'HTTP ' + res.status), { status: res.status });
    return data;
  }

  /* ---------- login ---------- */
  function setSession(s) {
    session = s;
    store.set('sessionStorage', SESSION, s && JSON.stringify(s));
    if (!s) {                                  // no student data or cart is left behind a login screen
      document.querySelectorAll('dialog[open]').forEach((d) => d.close());
      clearStudent(); menus = []; cat = null;
    }
    $('login').hidden = !!s; $('work').hidden = !s; $('logout').hidden = !s;
    $('who').textContent = s ? s.manager.login_id : '';
  }
  $('login').addEventListener('submit', async (e) => {
    e.preventDefault();
    const btn = $('loginBtn'), err = $('loginErr');
    btn.disabled = true; err.textContent = '';
    try {
      const r = await api('POST', '/api/auth/login', { loginId: $('loginId').value.trim(), password: $('loginPw').value || undefined, app: 'emoney-tag' });
      if (!r.manager || !r.token) throw new Error('Unknown ID.');
      if (!r.access?.office) throw new Error('This account cannot use the office menu.');
      store.set('localStorage', LAST_ID, r.manager.login_id);
      $('loginPw').value = '';
      setSession({ token: r.token, manager: r.manager });
      loadMenus(); ping();
    } catch (ex) { err.textContent = ex.message; }
    btn.disabled = false;
  });
  $('logout').addEventListener('click', async () => {
    if (saving) return;
    if (lines.length && !(await ask('Items are not saved yet.\nLog out anyway?', 'Log out'))) return;
    api('POST', '/api/auth/logout', { app: 'emoney-tag' }).catch(() => {});
    setPc(null); setSession(null);
  });

  /* ---------- student ---------- */
  function idle() { clearTimeout(sentTimer); $('tapMsg').textContent = 'Tap the student card'; $('tapBox').className = ''; }
  function clearStudent() {
    lookup++; student = null; lines = []; pending = null; unsure = false;
    $('uid').value = '';
    render();
  }
  async function loadStudent(raw) {
    const uid = String(raw).trim().toUpperCase();
    if (!uid || !session || saving) return;
    if (pc) return sendToPc(uid);
    const other = !student || student.uid.toUpperCase() !== uid;
    if (other && lines.length && !(await ask(`${lines.length} item(s) for ${student.name} are not saved.\nDiscard them and open the new card?`, 'Discard and open'))) return;
    if (other) clearStudent();                 // never leave the previous student on screen while the next one loads
    const seq = ++lookup;
    $('toast').hidden = true;                  // an old error must not cover the next student's name
    $('tapMsg').textContent = 'Reading card…'; $('tapBox').className = 'reading';
    try {
      const { person: p } = await api('GET', '/api/people/by-nfc/' + encodeURIComponent(uid));
      if (seq !== lookup) return;
      if (!p) throw new Error('This card is not registered.\nUID ' + uid);
      student = { uid: p.uid, name: p.name, campus: p.campus, studentId: p.studentId, balance: cents(p.totalMoney) };
      if (navigator.vibrate) navigator.vibrate(60);
      render();
      if (other) window.scrollTo(0, 0);
      loadHistory(seq);
      if (!menus.length) loadMenus();
    } catch (ex) {
      if (seq === lookup || ex.status === 401) toast(ex.message, true);
    }
    if (seq === lookup) idle();
  }
  async function loadHistory(seq) {
    const ul = $('histList');
    ul.replaceChildren(node('li', 'Loading…'));
    try {
      const { rows = [] } = await api('GET', '/api/office/local-fee-paid?uid=' + encodeURIComponent(student.uid));
      if (seq !== lookup) return;
      ul.replaceChildren(...rows.slice().reverse().map((r) => {
        const li = node('li'), s = node('span', r.sMenu), c = cents(r.payment);
        const day = r.date ? new Date(r.date).toLocaleDateString('en-CA', { timeZone: 'Asia/Manila' }) : '';
        s.append(node('small', [day, r.mMenu, r.qty > 1 ? '×' + r.qty : '', r.type === 'EXCEPTION' ? 'EXCEPTION' : ''].filter(Boolean).join(' · ')));
        li.append(s, node('b', r.type === 'INCREASE' ? signed(c) : r.type === 'EXCEPTION' ? money(c) : signed(-c), r.type));
        return li;
      }));
      if (!rows.length) ul.append(node('li', 'No office payments yet.'));
    } catch (ex) { if (seq === lookup) ul.replaceChildren(node('li', 'Could not load: ' + ex.message)); }
  }
  $('uidForm').addEventListener('submit', (e) => { e.preventDefault(); $('uid').blur(); loadStudent($('uid').value.replace(/[\s:-]/g, '')); });
  $('clearStudent').addEventListener('click', async () => {
    if (lines.length && !(await ask('Items are not saved yet.\nDiscard them?', 'Discard'))) return;
    clearStudent();
  });

  /* ---------- menu ---------- */
  async function loadMenus() {
    try {
      const r = await api('GET', '/api/office/menus?campus=' + encodeURIComponent(session.manager.campus || ''));
      menus = (r.menus || []).slice().sort((a, b) => a.id - b.id);
      renderMenu();
    } catch (ex) { toast('Could not load the menu.\n' + ex.message, true); }
  }
  function renderMenu() {
    const cats = [...new Set(menus.map((m) => m.mMenu))];
    if (!cats.includes(cat)) cat = null;
    $('cats').replaceChildren(...cats.map((c) => {
      const b = node('button', c);
      b.type = 'button'; b.setAttribute('aria-pressed', String(c === cat));
      b.onclick = () => { cat = c; renderMenu(); };
      return b;
    }));
    $('items').replaceChildren(...(cat == null
      ? [node('p', menus.length ? 'Choose a category.' : 'Loading menu…')]
      : menus.filter((m) => m.mMenu === cat).map((m) => {
        const b = node('button');
        b.type = 'button';
        b.append(node('span', m.sMenu), node('b', money(cents(m.payment))));
        b.onclick = () => openItem(m);
        return b;
      })));
  }

  const qty = () => Math.min(999, Math.max(1, parseInt($('iQty').value, 10) || 1));
  function price() {
    const t = $('iPrice').value.replace(/,/g, '').trim();
    return /^\d+(\.\d{0,2})?$|^\.\d{1,2}$/.test(t) ? cents(t) : 0;
  }
  function itemTotal() { $('iTotal').textContent = money(price() * qty()) + ' PHP'; $('iErr').textContent = ''; }
  function openItem(m) {
    item = m;
    $('iCat').textContent = m.mMenu; $('iName').textContent = m.sMenu;
    $('iPrice').value = (cents(m.payment) / 100).toFixed(2); $('iQty').value = '1';
    itemTotal();
    $('itemDlg').showModal();
    $('iName').scrollIntoView();
    document.activeElement?.blur();            // no keyboard until the price is touched
  }
  $('iPrice').addEventListener('input', itemTotal);
  $('iPrice').addEventListener('focus', () => setTimeout(() => $('iPrice').select(), 0));
  $('iQty').addEventListener('input', itemTotal);
  $('qMinus').onclick = () => { $('iQty').value = Math.max(1, qty() - 1); itemTotal(); };
  $('qPlus').onclick = () => { $('iQty').value = Math.min(999, qty() + 1); itemTotal(); };
  // Enter in a field must not close the sheet as if it were Cancel.
  $('itemDlg').addEventListener('keydown', (e) => { if (e.key === 'Enter' && e.target.tagName === 'INPUT') { e.preventDefault(); e.target.blur(); } });
  $('itemDlg').querySelectorAll('[data-type]').forEach((b) => b.addEventListener('click', () => {
    const l = { type: b.dataset.type, mMenu: item.mMenu, sMenu: item.sMenu, price: price(), qty: qty() };
    if (!l.price) { $('iErr').textContent = 'Enter a price above 0 (up to 2 decimals).'; return; }
    if (l.type === 'DECREASE' && student.balance + net() + effect(l) < 0) {
      $('iErr').textContent = `Insufficient balance.\nAvailable: ${money(student.balance + net())} PHP`; return;
    }
    if (lines.length >= 50) { $('iErr').textContent = 'Save these 50 items first.'; return; }
    lines.push(l);
    $('itemDlg').close();
    render();
  }));

  /* ---------- confirm ---------- */
  function renderPay() {
    $('pName').textContent = `${student.name} · ${student.campus}`;
    $('pLines').replaceChildren(...lines.map((l, i) => {
      const li = node('li'), s = node('span', l.sMenu), x = node('button', '✕');
      s.append(node('small', `${l.type} · ${l.mMenu} · ${money(l.price)} × ${l.qty}`));
      x.type = 'button'; x.setAttribute('aria-label', 'Remove ' + l.sMenu); x.disabled = saving || unsure;
      x.onclick = () => { lines.splice(i, 1); render(); if (lines.length) renderPay(); else $('payDlg').close(); };
      li.append(s, node('b', l.type === 'EXCEPTION' ? money(l.price * l.qty) : signed(effect(l)), l.type), x);
      return li;
    }));
    const after = student.balance + net();
    $('pNow').textContent = money(student.balance); $('pNet').textContent = signed(net()); $('pAfter').textContent = money(after) + ' PHP';
    $('pErr').textContent = after < 0 ? 'Insufficient balance.' : '';
    $('pSave').disabled = saving || after < 0; $('pBack').disabled = saving;
    $('pBack').textContent = unsure ? 'Stop and check the history' : 'Back';
    $('pSave').textContent = saving ? 'Saving…' : 'Save';
  }
  $('review').addEventListener('click', () => { if (student && lines.length) { renderPay(); $('payDlg').showModal(); } });
  $('pBack').onclick = () => {
    $('payDlg').close();
    if (!unsure) return;
    // Editing the cart now would make a new key and could charge twice: drop it and reload balance + history.
    const uid = student.uid;
    clearStudent(); loadStudent(uid).then(() => { if (student) $('hist').open = true; });
  };
  $('payDlg').addEventListener('cancel', (e) => { if (saving || unsure) e.preventDefault(); });
  const newKey = () => (crypto.randomUUID ? crypto.randomUUID() : Array.from(crypto.getRandomValues(new Uint8Array(16)), (b) => b.toString(16).padStart(2, '0')).join(''));
  $('pSave').onclick = async () => {
    if (saving || !student || !lines.length) return;
    const payload = lines.map((l) => ({ type: l.type, mMenu: l.mMenu, sMenu: l.sMenu, unitPrice: l.price / 100, qty: l.qty }));
    const sig = student.uid + '|' + JSON.stringify(payload);
    if (pending?.sig !== sig) pending = { sig, key: newKey() };
    saving = true; renderPay();
    try {
      const { transaction: t } = await api('POST', '/api/office/transactions', { uid: student.uid, lines: payload, clientKey: pending.key });
      saving = false; unsure = false; pending = null; lines = [];
      student.balance = cents(t.balanceAfter);
      $('payDlg').close();
      render(); loadHistory(lookup);
      $('dTitle').textContent = t.repeated ? 'Already saved' : 'Saved';
      $('dMsg').textContent = `${student.name} · No. ${t.id}` + (t.repeated ? '\nIt was not charged again.' : '');
      $('dBal').textContent = money(student.balance) + ' PHP';
      $('doneDlg').showModal();
      if (navigator.vibrate) navigator.vibrate(120);
    } catch (ex) {
      saving = false;
      if (!session) { $('loginErr').textContent = 'Your login expired, so this was not saved. Log in, tap the card again and check the office history.'; return; }
      if (ex.status === 0 || ex.status >= 500) unsure = true;   // it may have been saved
      renderPay();
      $('pErr').textContent = unsure ? 'No clear answer from the server. Press Save again: it will not be charged twice.\n' + (ex.status ? ex.message : '') : 'Not saved. ' + ex.message;
    }
  };
  $('dNext').onclick = () => { $('doneDlg').close(); clearStudent(); };
  $('dStay').onclick = () => $('doneDlg').close();

  /* ---------- screen ---------- */
  function render() {
    $('tapBox').hidden = !!student; $('student').hidden = !student; $('menu').hidden = !student;
    if (student) {
      $('sName').textContent = student.name;
      $('sInfo').textContent = [student.campus, student.studentId, student.uid.toUpperCase()].filter(Boolean).join(' · ');
      $('sBal').textContent = money(student.balance) + ' PHP';
      renderMenu();
    } else { $('hist').open = false; $('histList').replaceChildren(); idle(); }
    $('bar').hidden = !lines.length;
    document.body.classList.toggle('has-bar', lines.length > 0);
    $('barCount').textContent = lines.length + (lines.length === 1 ? ' item' : ' items') + ' · Net change';
    $('barNet').textContent = signed(net()) + ' PHP';
  }

  /* ---------- connect to PC (same pairing as the office console's "PC reader", api/src/cardRelay.mjs) ---------- */
  function setPc(p) {
    pc = p; sending = false;
    store.set('localStorage', PC_KEY, p && JSON.stringify(p));
    $('pcOpen').hidden = !!p; $('pcState').hidden = !p;
    $('pcInfo').textContent = p ? `● Connected to PC · ${p.code}` : '';
    idle(); keepAwake();
  }
  // Android stops reading cards when the screen sleeps, so the screen stays on while connected.
  let wake = null;
  async function keepAwake() {
    try {
      if (pc && document.visibilityState === 'visible') { if (!wake || wake.released) wake = await navigator.wakeLock.request('screen'); }
      if (!pc && wake) { const w = wake; wake = null; await w.release(); }
    } catch { /* not supported or battery saver */ }
  }
  const pcGone = (ex) => ex.status === 404 || ex.status === 501;
  async function sendToPc(uid) {
    if (sending) return;
    const p = pc;
    idle(); sending = true;
    $('toast').hidden = true; $('uid').value = '';
    $('tapMsg').textContent = 'Sending to the PC…'; $('tapBox').className = 'reading';
    try {
      await api('POST', `/api/card-relay/${p.code}/tap`, { uid });
      if (pc !== p) return;
      $('tapMsg').textContent = '✓ Sent to the PC';
      if (navigator.vibrate) navigator.vibrate(60);
      sentTimer = setTimeout(idle, 1800);
    } catch (ex) {
      if (pc === p) { if (pcGone(ex)) setPc(null); else idle(); }
      toast(pcGone(ex) ? 'The PC closed the connection. Press Connect to PC again.' : 'Not sent to the PC. Tap the card again.\n' + ex.message, true);
    } finally { if (pc === p) sending = false; }
  }
  // Tells the PC every 30 s that this phone is still here.
  async function ping() {
    const p = pc;
    if (!p || !session || document.visibilityState !== 'visible') return;
    try { await api('POST', `/api/card-relay/${p.code}/join`); } catch (ex) {
      if (pc === p && pcGone(ex)) { setPc(null); toast('The PC closed the connection.', true); }
    }
  }
  setInterval(ping, 30000);
  document.addEventListener('visibilitychange', () => { keepAwake(); ping(); });
  $('pcOpen').onclick = () => { $('pcCode').value = ''; $('pcErr').textContent = ''; $('pcDlg').showModal(); $('pcCode').focus(); };
  $('pcCancel').onclick = () => $('pcDlg').close();
  $('pcStop').onclick = () => setPc(null);
  $('pcForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    const code = $('pcCode').value.trim(), btn = $('pcJoin');
    if (!/^\d{4}$/.test(code)) { $('pcErr').textContent = 'Type the 4-digit code shown on the PC.'; return; }
    btn.disabled = true; $('pcErr').textContent = '';
    try {
      await api('POST', `/api/card-relay/${code}/join`);
      if ($('pcDlg').open) { setPc({ code }); $('pcDlg').close(); }
    } catch (ex) { $('pcErr').textContent = ex.message; }
    btn.disabled = false;
  });

  /* ---------- NFC ---------- */
  NFC.listenForNfc(({ uid }) => {
    if (!session) return toast('Log in first, then tap the card.', true);
    if (saving) return;
    const d = openDialog();
    if (d === $('doneDlg')) d.close();         // the next card may be tapped straight away after a save
    else if (d) return toast('Close this window first, then tap the card.', true);
    loadStudent(uid);
  });
  window.addEventListener('nfc-error', (e) => toast(e.detail?.message || 'Could not read the card. Tap again.', true));
  NFC.enableKeyboardReader(() => !!session && !openDialog());   // Bluetooth / USB reader that types the UID
  NFC.keepPhoneNfc();

  /* ---------- start ---------- */
  let saved = null;
  try { saved = JSON.parse(store.get('sessionStorage', SESSION)); } catch { /* ignore */ }
  $('loginId').value = store.get('localStorage', LAST_ID) || '';
  setSession(saved?.token && saved.manager ? saved : null);
  try { const p = JSON.parse(store.get('localStorage', PC_KEY)); if (/^\d{4}$/.test(p?.code)) { setPc({ code: p.code }); ping(); } } catch { /* ignore */ }
  if (session) loadMenus();
  if ('serviceWorker' in navigator && !local) navigator.serviceWorker.register('../sw.js').catch(() => {});
})();
