/* E-MONEY BALANCE tab — registers window.OfficeTabs['E-MONEY BALANCE'] (see showPage() in office.js).
   One e-money pool for every campus: a card charged at the Encanto office can be spent at Capital or Tarlac.
   GET /api/office/emoney-balance?from&to (api/src/emoneyBalance.mjs) traces every peso from the office that
   took the cash (origin) to the store / office that sold against it (point of use), oldest charge first, and
   checks the ledger balance against SUM(person.totalmoney). */
(function () {
  'use strict';

  /* ---- small WinForms control kit (same in every group-3 tab file) ---- */
  // All coordinates are relative to `base` (the 1698x875 WinForms UserControl area).
  function kit(base) {
    function px(v) { return typeof v === 'number' ? v + 'px' : v; }
    function place(node, x, y, w, h) {
      node.style.left = px(x); node.style.top = px(y);
      if (w != null) node.style.width = px(w);
      if (h != null) node.style.height = px(h);
      return node;
    }
    function make(tag, cls, parent) {
      var n = document.createElement(tag);
      if (cls) n.className = cls;
      (parent || base).appendChild(n);
      return n;
    }
    function box(cls, x, y, w, h, parent) { return place(make('div', cls + ' g3-abs', parent), x, y, w, h); }
    // label: x = text left, cy = vertical centre of the text
    function lbl(text, x, cy, cls, parent) {
      var n = place(make('span', 'g3-lbl g3-abs' + (cls ? ' ' + cls : ''), parent), x, cy - 10);
      n.textContent = text;
      return n;
    }
    function txt(x, y, w, h, placeholder, cls, parent) {
      var n = place(make('input', 'g3-txt g3-abs' + (cls ? ' ' + cls : ''), parent), x, y, w, h);
      n.type = 'text'; n.spellcheck = false; n.autocomplete = 'off';
      if (placeholder) n.placeholder = placeholder;
      return n;
    }
    function combo(x, y, w, h, options, value, parent) {
      var c = box('g3-combo', x, y, w, h, parent);
      var s = make('select', '', c);
      options.forEach(function (o) {
        var opt = document.createElement('option');
        opt.value = o; opt.textContent = o;
        s.appendChild(opt);
      });
      s.value = value != null ? value : options[0];
      make('span', 'g3-chev', c);
      return s;
    }
    function pad2(n) { return (n < 10 ? '0' : '') + n; }
    function fmt(d) { return (d.getMonth() + 1) + '/' + (d.getDate() < 10 ? ' ' : '') + d.getDate() + '/' + d.getFullYear(); }
    function parse(t) {
      var m = /^\s*(\d{1,2})\s*\/\s*(\d{1,2})\s*\/\s*(\d{4})\s*$/.exec(t);
      if (!m) return null;
      var d = new Date(+m[3], +m[1] - 1, +m[2]);
      return d.getMonth() === +m[1] - 1 && d.getDate() === +m[2] ? d : null;
    }
    var CAL_SVG = '<svg width="24" height="14" viewBox="0 0 24 14">' +
      '<rect x="0.5" y="1.5" width="10" height="11" fill="#E8E8E8" stroke="#6E6E6E"/>' +
      '<path d="M2 4h2v2H2zM5 4h2v2H5zM8 4h1.5v2H8zM2 7h2v2H2zM5 7h2v2H5zM8 7h1.5v2H8zM2 10h2v1.5H2zM5 10h2v1.5H5z" fill="#A8A8A8"/>' +
      '<path d="M13 6h7l-3.5 4z" fill="#404040"/></svg>';
    // DateTimePicker (Format = Short): typable "M/d/yyyy" text + calendar button backed by a native date input
    function dtp(x, y, w, h, date, parent) {
      var c = box('g3-dtp', x, y, w, h, parent);
      var t = make('input', 'g3-dtp-text', c);
      t.type = 'text'; t.spellcheck = false; t.autocomplete = 'off';
      var b = make('span', 'g3-dtp-btn', c);
      b.innerHTML = CAL_SVG;
      var nat = make('input', 'g3-dtp-native', c);
      nat.type = 'date'; nat.tabIndex = -1;
      var cur = new Date(date.getFullYear(), date.getMonth(), date.getDate());
      var enabled = true;
      function set(d) {
        cur = d; t.value = fmt(d);
        nat.value = d.getFullYear() + '-' + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate());
      }
      set(cur);
      t.addEventListener('blur', function () { var d = parse(t.value); set(d || cur); });
      t.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); t.blur(); } });
      nat.addEventListener('change', function () {
        var m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(nat.value);
        if (m) set(new Date(+m[1], +m[2] - 1, +m[3]));
      });
      b.addEventListener('mousedown', function (e) {
        e.preventDefault();
        if (!enabled) return;
        try { if (nat.showPicker) { nat.showPicker(); return; } } catch (err) { /* fall through */ }
        nat.focus();
      });
      return {
        el: c,
        value: function () { return cur; },
        setValue: set,
        setEnabled: function (on) { enabled = !!on; c.classList.toggle('dis', !on); t.disabled = !on; }
      };
    }
    function chk(text, x, y, parent) {
      var l = place(make('label', 'g3-chk g3-abs', parent), x, y);
      var i = make('input', '', l);
      i.type = 'checkbox';
      l.appendChild(document.createTextNode(text));
      return i;
    }
    function btn(text, x, y, w, h, bg, cls, parent) {
      var n = place(make('button', 'g3-btn g3-abs' + (cls ? ' ' + cls : ''), parent), x, y, w, h);
      n.type = 'button'; n.textContent = text; n.style.background = bg;
      return n;
    }
    return { box: box, lbl: lbl, txt: txt, combo: combo, dtp: dtp, chk: chk, btn: btn };
  }

  // The WinForms UserControl sits in the tab content at (4,1), 1698 x 875.
  function makePage(root) {
    root.classList.add('g3');
    var page = document.createElement('div');
    page.className = 'g3-page';
    root.appendChild(page);
    return page;
  }
  // WinForms AutoSize Label at Location (x, y): glyphs start ~5px right and are centred ~10px below.
  function wlbl(k, text, x, y, cls, parent) { return k.lbl(text, x + 4, y + 10, cls, parent); }

  function pad(n) { return (n < 10 ? '0' : '') + n; }
  function isoDate(d) { return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }
  function stamp(d) { return isoDate(d) + ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes()); }

  var CSS =
    '.emb{position:absolute;left:20px;top:130px;width:1658px;height:730px;overflow:auto;background:#fff;border:1px solid #DADADA;padding:14px 18px;box-sizing:border-box;font-size:13px;}' +
    '.emb h3{margin:18px 0 6px;font-size:15px;color:#000080;} .emb h3:first-child{margin-top:0;}' +
    '.emb .note{color:#555;font-size:12px;margin:2px 0 8px;line-height:1.45;}' +
    '.emb table{border-collapse:collapse;margin-bottom:6px;} .emb th,.emb td{border:1px solid #D0D0D0;padding:4px 8px;white-space:nowrap;}' +
    '.emb th{background:#F0F3F8;font-weight:600;text-align:center;} .emb td.n{text-align:right;font-variant-numeric:tabular-nums;}' +
    '.emb tr.tot td{font-weight:700;background:#FAFAF0;} .emb td.neg{color:#C62828;} .emb td.z{color:#BBB;}' +
    '.emb th.grp{background:#E3EAF5;} .emb td.cross{background:#FFF4D6;font-weight:600;}' +
    '.emb .cards{display:flex;gap:12px;flex-wrap:wrap;margin:4px 0 8px;}' +
    '.emb .card{border:1px solid #D0D0D0;border-radius:4px;padding:8px 12px;min-width:200px;background:#FBFBFD;}' +
    '.emb .card b{display:block;font-size:18px;margin-top:2px;font-variant-numeric:tabular-nums;} .emb .card.bad b{color:#C62828;} .emb .card.ok b{color:#2E7D32;}' +
    '.emb .empty{color:#888;padding:30px;text-align:center;}';

  function money(v) { return OfficeKit.money(v); }
  function numCell(v, cls) {
    var n = Number(v || 0);
    var c = 'n' + (Math.abs(n) < 0.005 ? ' z' : n < 0 ? ' neg' : '') + (cls ? ' ' + cls : '');
    return '<td class="' + c + '">' + (Math.abs(n) < 0.005 ? '-' : money(n)) + '</td>';
  }

  // the report body (also used for printing)
  function render(res) {
    var esc = OfficeKit.esc, h = [];
    var c = res.check || {};

    h.push('<h3>1. Total e-money balance check <span style="font-weight:400;color:#555;font-size:12px">(as of ' + esc(String(c.asOf || '').slice(0, 16).replace('T', ' ')) + ' UTC, every campus)</span></h3>');
    h.push('<div class="note">Ledger = every card\'s balance rebuilt from bank + beforebank since ' + esc(res.historyStart || '') +
      '. Office = SUM(person.totalmoney). They should be equal for the cards students hold now.</div>');
    var diffBad = Math.abs(c.difference || 0) > 0.5;
    h.push('<div class="cards">' +
      '<div class="card">E-money on all student cards (office)<b>' + money(c.personBalance) + '</b></div>' +
      '<div class="card">Cards held now: office<b>' + money((c.activeBalance || 0) - (c.noHistoryAmount || 0)) + '</b></div>' +
      '<div class="card">Cards held now: ledger<b>' + money(c.matchedLedger) + '</b></div>' +
      '<div class="card ' + (diffBad ? 'bad' : 'ok') + '">Difference (office - ledger)<b>' + money(c.difference) + '</b>' + (c.mismatchCards || 0) + ' card(s), list below</div>' +
      '</div>');
    var nh = c.notHeld || {};
    function nhRow(label, x, office) {
      x = x || {};
      return '<tr><td>' + label + '</td><td class="n">' + (x.cards || 0) + '</td>' + numCell(x.ledger) + (office ? numCell(x.office) : '<td class="z n">-</td>') + '</tr>';
    }
    h.push('<table><thead><tr><th>Other balances</th><th>Cards</th><th>Ledger (last row)</th><th>Office (person)</th></tr></thead><tbody>' +
      nhRow('Released cards ("G" uid)', nh.released, true) +
      nhRow('Graduated (person_graduate_backup)', nh.graduated, true) +
      nhRow('Card in ledger, no person any more', nh.none, false) +
      '<tr><td>Current persons with a balance but no ledger row</td><td class="n">' + (c.noHistoryCards || 0) + '</td><td class="z n">-</td>' + numCell(c.noHistoryAmount) + '</tr>' +
      '<tr><td>Negative balances (person)</td><td class="n">' + (c.negativeCount || 0) + '</td><td class="z n">-</td>' + numCell(c.negativeBalance) + '</tr>' +
      '</tbody></table>');
    h.push('<div class="note">Released / graduated / deleted cards whose last ledger row still shows money: the balance was changed without a bank row (cash-out, MODIFY, or deleted rows). Check these before treating the money as gone.</div>');

    // origins
    h.push('<h3>2. E-money by charging office (origin) — ' + esc(res.from) + ' ~ ' + esc(res.to) + '</h3>');
    h.push('<div class="note">Origin = the campus office that took the cash (staff account of the recharge; older rows: the row\'s campus). ' +
      'Every purchase uses the oldest charge on the card first. "Unknown" = balance changes that no bank row explains.</div>');
    var t = res.totals || {};
    h.push('<table><thead><tr><th>Origin (charged at)</th><th>Opening balance</th><th>+ Charged</th><th>- Used</th><th>± Unrecorded changes</th><th>= Closing balance</th></tr></thead><tbody>' +
      (res.origins || []).map(function (o) {
        return '<tr><td><b>' + esc(o.origin) + '</b></td>' + numCell(o.opening) + numCell(o.charged) + numCell(o.used) + numCell(o.corrections) + numCell(o.closing) + '</tr>';
      }).join('') +
      '<tr class="tot"><td>TOTAL</td>' + numCell(t.opening) + numCell(t.charged) + numCell(t.used) + numCell(t.corrections) + numCell(t.closing) + '</tr></tbody></table>');

    // matrix
    var cols = res.columns || [];
    var origins = (res.origins || []).map(function (o) { return o.origin; }).filter(function (o) { return res.cells && res.cells[o]; });
    h.push('<h3>3. Where it was spent (point of use) — origin × store / office</h3>');
    h.push('<div class="note">Yellow = spent at another campus than where it was charged. CashOut = cash handed back at that office.</div>');
    if (!cols.length) h.push('<div class="empty">No e-money was used in this period.</div>');
    else {
      var groups = [];
      cols.forEach(function (col) {
        var g = groups[groups.length - 1];
        if (g && g.campus === col.campus) g.n++; else groups.push({ campus: col.campus, n: 1 });
      });
      h.push('<table><thead><tr><th rowspan="2">Origin \\ used at</th>' +
        groups.map(function (g) { return '<th class="grp" colspan="' + g.n + '">' + esc(g.campus) + '</th>'; }).join('') + '<th rowspan="2">Total</th></tr><tr>' +
        cols.map(function (col) { return '<th>' + esc(col.place.replace(col.campus + ' ', '')) + '</th>'; }).join('') + '</tr></thead><tbody>');
      var colTot = cols.map(function () { return 0; }), all = 0;
      origins.forEach(function (o) {
        var row = res.cells[o] || {}, sum = 0;
        h.push('<tr><td><b>' + esc(o) + '</b></td>' + cols.map(function (col, i) {
          var v = row[col.place] || 0;
          sum += v; colTot[i] += v;
          var cross = v && o !== 'Unknown' && col.campus !== 'Unknown' && o !== col.campus;
          return numCell(v, cross ? 'cross' : '');
        }).join('') + numCell(sum) + '</tr>');
        all += sum;
      });
      h.push('<tr class="tot"><td>TOTAL</td>' + colTot.map(function (v) { return numCell(v); }).join('') + numCell(all) + '</tr></tbody></table>');
    }

    // settlement
    h.push('<h3>4. Campus-to-campus settlement</h3>');
    h.push('<div class="note">E-money charged at campus A (A holds the cash) and spent at campus B\'s stores / services (B gave the goods): A pays B. CashOut is not counted. Net per pair.</div>');
    var s = res.settlement || [];
    if (!s.length) h.push('<div class="empty">No e-money crossed campuses in this period.</div>');
    else h.push('<table><thead><tr><th>Pays</th><th>Receives</th><th>Net amount</th><th>Detail</th></tr></thead><tbody>' +
      s.map(function (p) {
        return '<tr><td><b>' + esc(p.payer) + '</b></td><td><b>' + esc(p.payee) + '</b></td>' + numCell(p.net) +
          '<td>' + esc(p.a) + '→' + esc(p.b) + ' ' + money(p.aToB) + ' · ' + esc(p.b) + '→' + esc(p.a) + ' ' + money(p.bToA) + '</td></tr>';
      }).join('') + '</tbody></table>');

    // mismatches
    h.push('<h3>5. Cards where office balance ≠ ledger (' + (c.mismatchCards || 0) + ')</h3>');
    h.push('<div class="note">person.totalmoney does not match the balance after the card\'s last bank row. Rows in the period whose before-balance does not follow from the previous row: ' +
      (c.chainBreaks || 0) + ' on ' + (c.chainBreakCards || 0) + ' card(s), net ' + money(c.chainBreakAmount) + '.</div>');
    var m = c.mismatches || [];
    if (m.length) h.push('<table><thead><tr><th>UID</th><th>Student ID</th><th>Name</th><th>Campus</th><th>Office (person)</th><th>Ledger</th><th>Difference</th></tr></thead><tbody>' +
      m.map(function (r) {
        return '<tr><td>' + esc(r.uid) + '</td><td>' + esc(r.studentId || '') + '</td><td>' + esc(r.name || '') + (r.people > 1 ? ' (+' + (r.people - 1) + ')' : '') + '</td><td>' + esc(r.campus || '') + '</td>' +
          numCell(r.person) + numCell(r.ledger) + numCell(r.diff) + '</tr>';
      }).join('') + '</tbody></table>');
    return h.join('');
  }

  window.OfficeTabs = window.OfficeTabs || {};
  window.OfficeTabs['E-MONEY BALANCE'] = {
    mount: function (root, ctx) {
      var page = makePage(root);
      var k = kit(page);
      var style = document.createElement('style');
      style.textContent = CSS;
      page.appendChild(style);
      var today = new Date();
      var monthStart = new Date(today.getFullYear(), today.getMonth(), 1);

      k.box('g3-top', 0, 0, 1698, 60);
      wlbl(k, 'Start Date:', 20, 18);
      var dtpStart = k.dtp(100, 15, 120, 25, monthStart);
      wlbl(k, 'End Date:', 240, 18);
      var dtpEnd = k.dtp(315, 15, 120, 25, today);
      var btnSearch = k.btn('SEARCH', 460, 10, 120, 38, '#007ACC');
      var btnPrint = k.btn('PRINT / PDF', 595, 10, 140, 38, '#219653');
      var info = k.lbl('Every campus together. The first search reads the whole history (about 15 seconds).', 760, 29);
      info.style.color = '#555';

      var band = k.box('g3-band', 0, 60, 1698, 60);
      band.textContent = 'E-MONEY BALANCE · ORIGIN → POINT OF USE';
      band.style.lineHeight = '60px';
      band.style.fontSize = '22.67px';

      var body = document.createElement('div');
      body.className = 'emb';
      body.innerHTML = '<div class="empty">Choose the period and press SEARCH.</div>';
      page.appendChild(body);

      var last = null;
      function search() {
        var from = isoDate(dtpStart.value()), to = isoDate(dtpEnd.value());
        body.innerHTML = '<div class="empty">Reading every bank row and replaying each card…</div>';
        return OfficeKit.busy(btnSearch, ctx.api.request('GET', '/api/office/emoney-balance?from=' + from + '&to=' + to)).then(function (res) {
          last = res;
          body.innerHTML = render(res);
        }).catch(function (err) {
          body.innerHTML = '<div class="empty">' + OfficeKit.esc(err && err.message ? err.message : String(err)) + '</div>';
          return OfficeKit.fail(ctx, 'Error loading the e-money balance')(err);
        });
      }
      function print() {
        if (!last) return ctx.messageBox('Press SEARCH first.', 'SMEAG', 'OK', 'info');
        var now = new Date();
        var html = '<div style="font-size:16pt;font-weight:600;color:#2196F3">E-MONEY BALANCE · ORIGIN → POINT OF USE</div>' +
          '<div style="font-size:9pt;margin-bottom:8pt">Period ' + OfficeKit.esc(last.from) + ' ~ ' + OfficeKit.esc(last.to) + ' · printed ' + stamp(now) + '</div>' +
          '<div class="emb">' + render(last) + '</div>';
        var css = '@page{size:A4 landscape;margin:1cm;} body{font-family:"Segoe UI",Arial,sans-serif;-webkit-print-color-adjust:exact;print-color-adjust:exact;}' +
          CSS.replace(/position:absolute;left:20px;top:130px;width:1658px;height:730px;overflow:auto;/, '').replace('font-size:13px', 'font-size:8pt') +
          ' .emb th,.emb td{padding:2px 4px;} .emb table{page-break-inside:auto;} .emb tr{page-break-inside:avoid;}';
        OfficeKit.printDoc('EmoneyBalance_' + last.from + '_' + last.to, html, { landscape: true, css: css });
      }
      btnSearch.addEventListener('click', search);
      btnPrint.addEventListener('click', print);
    },
    show: function () {}
  };
})();
