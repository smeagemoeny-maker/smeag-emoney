/* ELECTRIC METER tab (전기검침) — registers window.OfficeTabs['ELECTRIC METER'] (see showPage() in office.js).
   Made for a phone: staff walk the dormitory, take photos of the meters (one meter or a whole panel per photo),
   the server reads the numbers (Claude vision), staff fix what is marked CHECK / UNREADABLE, SAVE, then
   download the Excel sheet (room, reading, previous reading, usage kWh, amount).
   A previous month's Excel file can be imported to set the previous readings.
   API: GET /api/office/meter/dates, GET|POST /api/office/meter/readings, DELETE /api/office/meter/readings/:id,
        POST /api/office/meter/read-photo (api/src/meter.mjs). Photos stay in this browser only. */
(function () {
  'use strict';

  var ST = {
    ok: { text: 'OK', ko: '확인됨', bg: '#E3F2E5', fg: '#1B5E20', xl: null },
    check: { text: 'CHECK', ko: '확인 필요', bg: '#FFF3C4', fg: '#7A5A00', xl: 'FFF2CC' },
    unreadable: { text: 'UNREADABLE', ko: '판독 불가', bg: '#FBDDDB', fg: '#9B1C14', xl: 'F8CBAD' }
  };
  var CAMPUSES = ['CAPITAL', 'ENCANTO', 'TARLAC'];

  var CSS =
    '.page[data-tab="ELECTRIC METER"]{overflow:auto;background:#F4F5F8}' +
    '.mt-wrap{box-sizing:border-box;width:100%;max-width:1100px;margin:0 auto;padding:14px 16px 90px;font:14px "Segoe UI",Tahoma,Arial,sans-serif;color:#111}' +
    // the phone reflow (office.js flowPage) must not turn this page into fixed-height scroll boxes
    'body.m .page[data-tab="ELECTRIC METER"] .mt-wrap{display:block !important;height:auto !important;overflow:visible !important;width:100% !important;padding:10px 10px 96px}' +
    'body.m .page[data-tab="ELECTRIC METER"] .mt-wrap > *{height:auto !important;min-height:0 !important;overflow:visible !important;width:auto !important}' +
    'body.m .page[data-tab="ELECTRIC METER"] .mt-wrap > .m-hide{display:block !important}' +
    'body.m .page[data-tab="ELECTRIC METER"] .mt-wrap > .mt-save{display:flex !important;position:sticky !important}' +
    'body.m .page[data-tab="ELECTRIC METER"] .mt-wrap > .mt-sum{display:flex !important}' +
    '.mt-wrap h2{margin:0 0 10px;font-size:20px}.mt-wrap h2 small{font-size:13px;color:#666;font-weight:400}' +
    '.mt-card{background:#FFF;border:1px solid #D8D8DE;border-radius:8px;padding:12px;margin-bottom:12px}' +
    '.mt-row{display:flex;flex-wrap:wrap;gap:8px;align-items:center}' +
    '.mt-row label{font-size:12px;color:#555;display:flex;flex-direction:column;gap:3px}' +
    '.mt-wrap input,.mt-wrap select{font:inherit;font-size:16px;padding:6px 8px;border:1px solid #9A9AA2;border-radius:4px;background:#FFF;box-sizing:border-box}' +
    '.mt-btn{font:inherit;font-weight:700;border:0;border-radius:6px;padding:10px 14px;min-height:44px;color:#FFF;background:#0078D7;cursor:pointer}' +
    '.mt-btn:disabled{opacity:.5;cursor:default}.mt-btn.gray{background:#6E6E78}.mt-btn.green{background:#2E7D32}.mt-btn.orange{background:#E07B00}' +
    '.mt-cam{display:flex;gap:8px}.mt-cam .mt-btn{flex:1 1 0;font-size:17px;min-height:58px}' +
    '.mt-tools{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin-top:8px}' +
    '.mt-tools .mt-btn{font-size:13px;padding:8px 6px}' +
    '.mt-photos{display:flex;gap:8px;overflow-x:auto;padding-top:8px}' +
    '.mt-ph{position:relative;flex:0 0 92px;height:92px;border-radius:6px;overflow:hidden;background:#222;cursor:pointer}' +
    '.mt-ph img{width:100%;height:100%;object-fit:cover}' +
    '.mt-ph span{position:absolute;left:0;right:0;bottom:0;background:rgba(0,0,0,.65);color:#FFF;font-size:11px;padding:2px 4px;text-align:center}' +
    '.mt-ph b{position:absolute;left:4px;top:3px;background:#0078D7;color:#FFF;font-size:11px;border-radius:8px;padding:0 6px}' +
    '.mt-ph.err span{background:#B71C1C}.mt-ph.busy span{background:#0078D7}' +
    '.mt-sum{display:flex;flex-wrap:wrap;gap:6px;margin:4px 0 8px}' +
    '.mt-pill{display:inline-block;border-radius:10px;padding:2px 10px;font-size:12px;font-weight:700}' +
    '.mt-list{display:flex;flex-direction:column;gap:6px}' +
    '.mt-item{display:grid;grid-template-columns:90px 130px 120px 1fr 120px 34px;gap:8px;align-items:center;background:#FFF;border:1px solid #D8D8DE;border-left:6px solid #2E7D32;border-radius:6px;padding:8px}' +
    '.mt-item.check{border-left-color:#E0A800;background:#FFFBEA}.mt-item.unreadable{border-left-color:#C62828;background:#FFF3F2}' +
    '.mt-item.dirty{box-shadow:0 0 0 2px #0078D7 inset}' +
    '.mt-item input{width:100%}.mt-item .mt-room{font-weight:700}.mt-item .mt-read{font-weight:700;text-align:right}' +
    '.mt-prev{font-size:12px;color:#555;line-height:1.35}.mt-prev b{font-size:15px;color:#111}' +
    '.mt-use{font-size:12px;color:#555;text-align:right;line-height:1.35}.mt-use b{font-size:16px;color:#0B4F8A}.mt-use b.neg{color:#C62828}' +
    '.mt-del{border:0;background:none;font-size:20px;color:#999;cursor:pointer;min-height:34px}' +
    '.mt-note{grid-column:1/-1;font-size:12px}.mt-note input{font-size:14px;padding:4px 6px}' +
    '.mt-missing{font-size:12px;color:#555}.mt-missing button{font:inherit;font-size:12px;margin:2px;border:1px dashed #888;background:#FFF;border-radius:10px;padding:3px 9px;cursor:pointer}' +
    '.mt-save{position:sticky;bottom:0;display:flex;gap:8px;padding:10px 0;background:linear-gradient(rgba(244,245,248,0),#F4F5F8 30%)}' +
    '.mt-save .mt-btn{flex:1 1 0;min-height:52px;font-size:16px}' +
    '.mt-zoom{position:fixed;inset:0;background:rgba(0,0,0,.88);z-index:9999;display:flex;align-items:center;justify-content:center}' +
    '.mt-zoom img{max-width:100%;max-height:100%;touch-action:pinch-zoom}' +
    '.mt-zoom button{position:absolute;right:10px;top:10px;font-size:22px;width:44px;height:44px;border:0;border-radius:22px;background:#FFF}' +
    '.mt-narrow .mt-item{grid-template-columns:1fr 1fr 34px;grid-template-areas:"room read del" "prev use use" "st st st" "note note note"}' +
    '.mt-narrow .mt-item .mt-room{grid-area:room}' +
    '.mt-narrow .mt-item .mt-read{grid-area:read}' +
    '.mt-narrow .mt-item .mt-del{grid-area:del}' +
    '.mt-narrow .mt-item .mt-prev{grid-area:prev}' +
    '.mt-narrow .mt-item .mt-use{grid-area:use}' +
    '.mt-narrow .mt-item .mt-st{grid-area:st}' +
    '.mt-narrow .mt-item .mt-note{grid-area:note}' +
    '.mt-narrow .mt-tools{grid-template-columns:repeat(2,1fr)}';

  function esc(s) { return OfficeKit.esc(s); }
  function two(n) { return ('0' + n).slice(-2); }
  function phToday() { var d = new Date(Date.now() + 8 * 3600e3); return d.toISOString().slice(0, 10); }
  function lsGet(k, d) { try { return localStorage.getItem(k) || d; } catch (e) { return d; } }
  function lsSet(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* ignore */ } }
  function num(v) {
    if (v === null || v === undefined || String(v).trim() === '') return null;
    var n = Number(String(v).replace(/[,\s]/g, ''));
    return isFinite(n) ? n : NaN;
  }
  function fmt(n, dec) {
    if (n === null || n === undefined || isNaN(n)) return '';
    return Number(n).toLocaleString('en-US', { minimumFractionDigits: dec || 0, maximumFractionDigits: dec == null ? 1 : dec });
  }
  function cleanRoom(v) {
    return String(v == null ? '' : v).replace(/^\s*(room|rm\.?|no\.?)\s*/i, '').replace(/호\s*$/, '').replace(/\s+/g, '').toUpperCase().slice(0, 20);
  }
  function roomCmp(a, b) { return String(a.room).localeCompare(String(b.room), 'en', { numeric: true }); }

  window.OfficeTabs = window.OfficeTabs || {};
  window.OfficeTabs['ELECTRIC METER'] = {
    mount: function (root, ctx) {
      if (!document.getElementById('meterCss')) {
        var st = document.createElement('style');
        st.id = 'meterCss';
        st.textContent = CSS;
        document.head.appendChild(st);
      }
      var api = ctx.api;
      var sess = api.session && api.session();
      var myCampus = sess && sess.manager ? String(sess.manager.campus || '').toUpperCase() : '';
      var campusList = CAMPUSES.indexOf(myCampus) >= 0 && !(sess && sess.manager && sess.manager.position === 'Admin') ? [myCampus] : CAMPUSES;

      var rows = [];      // { id?, room, reading, status, note, source, prevDate, prevReading, photo?, dirty }
      var missing = [];   // rooms read last time, not yet today
      var photos = [];    // { n, url, state: 'busy'|'done'|'err', msg }
      var photoSeq = 0, loadSeq = 0;

      var wrap = document.createElement('div');
      wrap.className = 'mt-wrap';
      wrap.setAttribute('data-noi18n', '');
      wrap.innerHTML =
        '<h2>⚡ ELECTRIC METER · 전기검침 <small>사진으로 방별 계량기 검침 → 엑셀</small></h2>' +
        '<div class="mt-card"><div class="mt-row">' +
          '<label>Campus 캠퍼스<select data-k="campus">' + campusList.map(function (c) { return '<option>' + c + '</option>'; }).join('') + '</select></label>' +
          '<label>검침일 Reading date<input type="date" data-k="date"></label>' +
          '<label>저장된 검침 Saved<select data-k="saved"><option value="">—</option></select></label>' +
          '<label>₱ / kWh (선택)<input type="number" step="0.01" min="0" inputmode="decimal" data-k="rate" style="width:110px" placeholder="예: 14.50"></label>' +
        '</div></div>' +
        '<div class="mt-card">' +
          '<div class="mt-cam">' +
            '<button type="button" class="mt-btn" data-k="shoot">📷 사진 촬영<br><small style="font-weight:400">Take photo</small></button>' +
            '<button type="button" class="mt-btn gray" data-k="pick">🖼 앨범에서 선택<br><small style="font-weight:400">Choose photos</small></button>' +
          '</div>' +
          '<input type="file" accept="image/*" capture="environment" data-k="fileCam" hidden>' +
          '<input type="file" accept="image/*" multiple data-k="fileLib" hidden>' +
          '<input type="file" accept=".xlsx,.xls,.csv" data-k="fileXls" hidden>' +
          '<div class="mt-photos" data-k="photos"></div>' +
          '<div class="mt-tools">' +
            '<button type="button" class="mt-btn gray" data-k="add">＋ 방 추가</button>' +
            '<button type="button" class="mt-btn gray" data-k="import">📥 엑셀 불러오기</button>' +
            '<button type="button" class="mt-btn green" data-k="excel">📤 엑셀 다운로드</button>' +
            '<button type="button" class="mt-btn gray" data-k="reload">↻ 새로고침</button>' +
          '</div>' +
        '</div>' +
        '<div class="mt-sum" data-k="sum"></div>' +
        '<div class="mt-missing" data-k="missing"></div>' +
        '<div class="mt-list" data-k="list"></div>' +
        '<div class="mt-save"><button type="button" class="mt-btn" data-k="save">💾 저장 SAVE</button></div>';
      root.appendChild(wrap);
      // phone layout by the panel's own width (works in the PC view on a narrow window too)
      function narrow() { wrap.classList.toggle('mt-narrow', wrap.clientWidth > 0 && wrap.clientWidth < 760); }
      if (window.ResizeObserver) new ResizeObserver(narrow).observe(wrap); else window.addEventListener('resize', narrow);

      function q(k) { return wrap.querySelector('[data-k="' + k + '"]'); }
      var fail = OfficeKit.fail(ctx);
      q('date').value = phToday();
      q('rate').value = lsGet('meterRate', '');
      var savedCampus = lsGet('meterCampus', '');
      if (campusList.indexOf(savedCampus) >= 0) q('campus').value = savedCampus;

      function campus() { return q('campus').value; }
      function date() { return q('date').value; }
      function rate() { var r = num(q('rate').value); return r && !isNaN(r) ? r : null; }
      function dirtyCount() { return rows.filter(function (r) { return r.dirty; }).length; }

      /* ---------- load ---------- */
      function loadDates() {
        return api.request('GET', '/api/office/meter/dates?campus=' + encodeURIComponent(campus())).then(function (d) {
          var sel = q('saved');
          sel.innerHTML = '<option value="">— ' + (d.dates.length ? d.dates.length + '개 날짜' : '없음') + ' —</option>' +
            d.dates.map(function (x) { return '<option value="' + x.date + '">' + x.date + ' (' + x.rooms + '실)</option>'; }).join('');
          sel.value = d.dates.some(function (x) { return x.date === date(); }) ? date() : '';
        });
      }
      function load() {
        var seq = ++loadSeq;
        return api.request('GET', '/api/office/meter/readings?campus=' + encodeURIComponent(campus()) + '&date=' + date()).then(function (d) {
          if (seq !== loadSeq) return;
          setFromServer(d);
        });
      }
      function setFromServer(d) {
        rows = d.rows.map(function (r) {
          return { id: r.id, room: r.room, reading: r.reading, status: r.status, note: r.note || '', source: r.source,
                   prevDate: r.prevDate, prevReading: r.prevReading, dirty: false };
        });
        missing = d.missing || [];
        render();
      }
      function refresh() {
        if (dirtyCount()) {
          return ctx.messageBox('저장하지 않은 ' + dirtyCount() + '개 방이 있습니다. 버리고 다시 불러올까요?\nDiscard unsaved changes?', 'ELECTRIC METER', 'YesNo', 'question')
            .then(function (a) { if (a === 'Yes') return Promise.all([load(), loadDates()]).catch(fail); });
        }
        return Promise.all([load(), loadDates()]).catch(fail);
      }

      /* ---------- render ---------- */
      function prevOf(room) {
        var m = missing.filter(function (x) { return x.room === room; })[0];
        return m ? { prevDate: m.prevDate, prevReading: m.prevReading } : null;
      }
      function render() {
        rows.sort(roomCmp);
        var c = { ok: 0, check: 0, unreadable: 0 };
        rows.forEach(function (r) { c[r.status] = (c[r.status] || 0) + 1; });
        var total = 0, r8 = rate();
        rows.forEach(function (r) { var u = usage(r); if (u != null && u > 0) total += u; });
        q('sum').innerHTML =
          '<span class="mt-pill" style="background:#DCEBFA;color:#0B4F8A">' + rows.length + '실</span>' +
          ['ok', 'check', 'unreadable'].map(function (k) {
            return '<span class="mt-pill" style="background:' + ST[k].bg + ';color:' + ST[k].fg + '">' + ST[k].ko + ' ' + (c[k] || 0) + '</span>';
          }).join('') +
          '<span class="mt-pill" style="background:#EEE">사용량 합계 ' + fmt(total) + ' kWh' + (r8 ? ' · ₱' + fmt(total * r8, 2) : '') + '</span>' +
          (dirtyCount() ? '<span class="mt-pill" style="background:#0078D7;color:#FFF">미저장 ' + dirtyCount() + '</span>' : '');
        var left = missing.filter(function (m) { return !rows.some(function (r) { return r.room === m.room; }); });
        q('missing').innerHTML = left.length ? '아직 안 읽은 방 (지난 검침 기준) · Not read yet: ' + left.map(function (m) {
          return '<button type="button" data-room="' + esc(m.room) + '">' + esc(m.room) + '</button>';
        }).join('') : '';
        q('list').innerHTML = rows.length ? rows.map(itemHtml).join('') :
          '<div class="mt-card" style="text-align:center;color:#666">아직 검침값이 없습니다. 📷 사진 촬영으로 시작하세요.<br>No readings yet — take a photo of the meters.</div>';
      }
      function usage(r) {
        return r.reading != null && !isNaN(r.reading) && r.prevReading != null ? Math.round((r.reading - r.prevReading) * 10) / 10 : null;
      }
      function itemHtml(r, i) {
        var u = usage(r), r8 = rate();
        var idx = rows.indexOf(r);
        return '<div class="mt-item ' + r.status + (r.dirty ? ' dirty' : '') + '" data-i="' + idx + '">' +
          '<input class="mt-room" data-f="room" value="' + esc(r.room) + '" placeholder="방 Room" inputmode="text" autocomplete="off">' +
          '<input class="mt-read" data-f="reading" value="' + (r.reading == null || isNaN(r.reading) ? '' : r.reading) + '" placeholder="kWh" inputmode="decimal" autocomplete="off">' +
          '<select class="mt-st" data-f="status">' + ['ok', 'check', 'unreadable'].map(function (k) {
            return '<option value="' + k + '"' + (r.status === k ? ' selected' : '') + '>' + ST[k].ko + ' · ' + ST[k].text + '</option>';
          }).join('') + '</select>' +
          '<div class="mt-prev">전월 Prev ' + (r.prevReading != null ? '<b>' + fmt(r.prevReading) + '</b><br>' + esc(r.prevDate || '') : '<br>—') + '</div>' +
          '<div class="mt-use">사용량 Usage<br><b class="' + (u != null && u < 0 ? 'neg' : '') + '">' + (u == null ? '—' : fmt(u) + ' kWh') + '</b>' +
            (u != null && r8 && u > 0 ? '<br>₱' + fmt(u * r8, 2) : '') + '</div>' +
          '<button type="button" class="mt-del" data-act="del" title="삭제 Delete">✕</button>' +
          '<div class="mt-note"><input data-f="note" value="' + esc(r.note || '') + '" placeholder="메모 Note' + (r.photo ? ' (사진 ' + r.photo + ')' : '') + '"></div>' +
          '</div>';
      }
      function renderPhotos() {
        q('photos').innerHTML = photos.map(function (p) {
          return '<div class="mt-ph ' + p.state + '" data-ph="' + p.n + '" title="' + esc(p.msg || '') + '"><img src="' + p.url + '" alt=""><b>' + p.n + '</b><span>' +
            esc(p.state === 'busy' ? '판독 중…' : p.state === 'err' ? '수동 입력' : p.msg) + '</span></div>';
        }).join('');
      }

      /* ---------- editing ---------- */
      q('list').addEventListener('change', function (e) {
        var f = e.target.getAttribute('data-f');
        var item = e.target.closest('.mt-item');
        if (!f || !item) return;
        var r = rows[Number(item.getAttribute('data-i'))];
        if (!r) return;
        if (f === 'room') {
          var room = cleanRoom(e.target.value);
          if (room && rows.some(function (x) { return x !== r && x.room === room; })) {
            ctx.warn('방 ' + room + ' 은(는) 이미 목록에 있습니다.\nRoom ' + room + ' is already in the list.');
            e.target.value = r.room;
            return;
          }
          r.room = room;
          if (r.prevReading == null) { var p = prevOf(room); if (p) { r.prevDate = p.prevDate; r.prevReading = p.prevReading; } }
        } else if (f === 'reading') {
          var n = num(e.target.value);
          if (isNaN(n) || (n != null && n < 0)) { ctx.warn('숫자만 입력하세요. Numbers only.'); e.target.value = r.reading == null ? '' : r.reading; return; }
          r.reading = n;
          if (n == null) r.status = 'unreadable';
          else if (r.status === 'unreadable') r.status = 'check';
        } else if (f === 'status') r.status = e.target.value;
        else if (f === 'note') r.note = e.target.value.trim();
        r.dirty = true;
        render();
      });
      q('list').addEventListener('click', function (e) {
        if (!e.target.closest('[data-act="del"]')) return;
        var item = e.target.closest('.mt-item');
        var r = rows[Number(item.getAttribute('data-i'))];
        if (!r) return;
        ctx.messageBox('방 ' + (r.room || '?') + ' 검침값을 삭제할까요?\nDelete this reading?', 'ELECTRIC METER', 'YesNo', 'question').then(function (a) {
          if (a !== 'Yes') return;
          var done = r.id ? api.request('DELETE', '/api/office/meter/readings/' + r.id) : Promise.resolve();
          return done.then(function () { rows.splice(rows.indexOf(r), 1); render(); });
        }).catch(fail);
      });
      q('missing').addEventListener('click', function (e) {
        var b = e.target.closest('button[data-room]');
        if (b) addRow(b.getAttribute('data-room'));
      });
      function addRow(room) {
        var p = room ? prevOf(room) : null;
        var r = { room: room || '', reading: null, status: 'check', note: '', source: 'manual',
                  prevDate: p ? p.prevDate : null, prevReading: p ? p.prevReading : null, dirty: true };
        rows.push(r);
        render();
        var el = q('list').querySelector('.mt-item[data-i="' + rows.indexOf(r) + '"] [data-f="' + (room ? 'reading' : 'room') + '"]');
        if (el) { el.scrollIntoView({ block: 'center' }); el.focus(); }
      }
      q('add').addEventListener('click', function () { addRow(''); });

      // merge one reading (from a photo or Excel) into the list
      function merge(m, source, photoNo) {
        var room = cleanRoom(m.room);
        var hit = room ? rows.filter(function (r) { return r.room === room; })[0] : null;
        if (hit) {
          if (hit.reading != null && m.reading != null && hit.reading !== m.reading) {
            hit.note = [hit.note, '다른 값 ' + fmt(m.reading) + (photoNo ? ' (사진 ' + photoNo + ')' : '')].filter(Boolean).join(' · ');
            hit.status = 'check';
          } else if (hit.reading == null && m.reading != null) {
            hit.reading = m.reading; hit.status = m.status; hit.note = m.note || hit.note;
          }
          hit.dirty = true;
          return;
        }
        var p = prevOf(room);
        rows.push({ room: room, reading: m.reading, status: m.status || 'ok', note: m.note || '', source: source, photo: photoNo,
                    prevDate: p ? p.prevDate : null, prevReading: p ? p.prevReading : null, dirty: true });
      }

      /* ---------- photos ---------- */
      q('shoot').addEventListener('click', function () { q('fileCam').click(); });
      q('pick').addEventListener('click', function () { q('fileLib').click(); });
      function onFiles(input) {
        var files = Array.prototype.slice.call(input.files || []);
        input.value = '';
        // one at a time: keeps the phone's memory and the server calls small
        files.reduce(function (p, f) { return p.then(function () { return readOne(f); }); }, Promise.resolve());
      }
      q('fileCam').addEventListener('change', function () { onFiles(this); });
      q('fileLib').addEventListener('change', function () { onFiles(this); });
      function readOne(file) {
        var ph = { n: ++photoSeq, url: '', state: 'busy', msg: '' };
        return OfficeKit.readImage(file, 2000).then(function (dataUrl) {
          ph.url = dataUrl;
          photos.push(ph);
          renderPhotos();
          return api.request('POST', '/api/office/meter/read-photo', { image: dataUrl });
        }).then(function (d) {
          var ms = d.meters || [];
          ms.forEach(function (m) { merge(m, 'photo', ph.n); });
          var bad = ms.filter(function (m) { return m.status !== 'ok'; }).length;
          ph.state = 'done';
          ph.msg = ms.length + '개' + (bad ? ' · 확인 ' + bad : '');
          renderPhotos();
          render();
          if (!ms.length) ctx.warn('사진 ' + ph.n + '에서 계량기를 찾지 못했습니다. 다시 찍거나 직접 입력하세요.\nNo meter found in photo ' + ph.n + '.');
        }).catch(function (err) {
          if (!ph.url) { fail(err); return; }
          ph.state = 'err';
          ph.msg = err.message;
          renderPhotos();
          if (err.status === 501 || err.status === 422) {
            if (!photos.some(function (p) { return p !== ph && p.state === 'err'; })) ctx.warn(err.message + '\n\n사진을 눌러 크게 보면서 ＋ 방 추가로 입력하세요.');
          } else fail(err);
        });
      }
      q('photos').addEventListener('click', function (e) {
        var t = e.target.closest('[data-ph]');
        if (!t) return;
        var p = photos.filter(function (x) { return String(x.n) === t.getAttribute('data-ph'); })[0];
        if (!p) return;
        var z = document.createElement('div');
        z.className = 'mt-zoom';
        z.innerHTML = '<img src="' + p.url + '" alt=""><button type="button" aria-label="Close">✕</button>';
        z.addEventListener('click', function (ev) { if (ev.target.tagName !== 'IMG') document.body.removeChild(z); });
        document.body.appendChild(z);
      });

      /* ---------- save ---------- */
      q('save').addEventListener('click', function () {
        var bad = rows.filter(function (r) { return !r.room; });
        if (bad.length) { ctx.warn('방 번호가 없는 줄이 ' + bad.length + '개 있습니다.\nEvery row needs a room number.'); return; }
        if (!rows.length) { ctx.warn('저장할 검침값이 없습니다. Nothing to save.'); return; }
        var body = { campus: campus(), date: date(), rows: rows.map(function (r) {
          return { room: r.room, reading: r.reading, status: r.status, note: r.note, source: r.source };
        }) };
        OfficeKit.busy(q('save'), api.request('POST', '/api/office/meter/readings', body)).then(function (d) {
          setFromServer(d);
          loadDates();
          ctx.messageBox(d.rows.length + '실 저장했습니다. Saved.', 'ELECTRIC METER', 'OK', 'info');
        }).catch(fail);
      });

      /* ---------- Excel export ---------- */
      q('excel').addEventListener('click', function () {
        if (!rows.length) { ctx.warn('검침값이 없습니다. Nothing to export.'); return; }
        var r8 = rate();
        var cols = [
          { key: 'room', header: '방 Room', width: 80 },
          { key: 'date', header: '검침일 Date', width: 100, align: 'center' },
          { key: 'reading', header: '검침값 kWh', width: 100, align: 'right', format: 'int' },
          { key: 'prevDate', header: '전월 검침일', width: 100, align: 'center' },
          { key: 'prevReading', header: '전월 검침값 kWh', width: 120, align: 'right', format: 'int' },
          { key: 'usage', header: '사용량 kWh', width: 100, align: 'right', format: 'int' }
        ];
        if (r8) cols.push({ key: 'amount', header: '금액 ₱ (' + r8 + '/kWh)', width: 130, align: 'right', format: 'money' });
        cols.push({ key: 'status', header: '상태 Status', width: 100 }, { key: 'note', header: '메모 Note', width: 320 });
        var out = rows.slice().sort(roomCmp).map(function (r) {
          var u = usage(r);
          return { room: r.room, date: date(), reading: r.reading, prevDate: r.prevDate || '', prevReading: r.prevReading, usage: u,
                   amount: r8 && u != null && u > 0 ? Math.round(u * r8 * 100) / 100 : null, status: ST[r.status].ko, note: r.note || '', _st: r.status };
        });
        var tot = out.reduce(function (s, r) { return s + (r.usage > 0 ? r.usage : 0); }, 0);
        out.push({ room: 'TOTAL', usage: Math.round(tot * 10) / 10, amount: r8 ? Math.round(tot * r8 * 100) / 100 : null, status: '', note: '' });
        var c = { check: 0, unreadable: 0 };
        rows.forEach(function (r) { if (c[r.status] != null) c[r.status]++; });
        OfficeKit.busy(q('excel'), OfficeKit.downloadXlsx('전기검침_' + campus() + '_' + date() + '.xlsx', [{
          name: '검침표',
          title: ['전기 검침표 · Electric meter readings — ' + campus() + ' — ' + date(),
                  rows.length + '실 · 확인 필요 ' + c.check + ' (노란색) · 판독 불가 ' + c.unreadable + ' (빨간색) · 출력 ' + new Date().toLocaleString()],
          columns: cols, rows: out, totalRows: 1,
          cellFill: function (row) { return row._st && ST[row._st].xl; }
        }])).then(function () {
          if (dirtyCount()) ctx.warn('엑셀은 받았지만 아직 저장하지 않은 방이 ' + dirtyCount() + '개 있습니다. 💾 저장을 눌러 주세요.');
        }).catch(fail);
      });

      /* ---------- Excel import (e.g. last month's sheet) ---------- */
      q('import').addEventListener('click', function () { q('fileXls').click(); });
      q('fileXls').addEventListener('change', function () {
        var f = this.files && this.files[0];
        this.value = '';
        if (!f) return;
        OfficeKit.loadSheetJs().then(function (XLSX) {
          return f.arrayBuffer().then(function (buf) {
            var wb = XLSX.read(buf, { type: 'array', cellDates: true });
            return parseSheet(XLSX, wb.Sheets[wb.SheetNames[0]]);
          });
        }).then(function (res) {
          if (!res.rows.length) throw new Error('방 번호 / 검침값 열을 찾지 못했습니다.\nNeed columns like "방" (Room) and "검침값" (Reading).');
          return ctx.inputDialog('엑셀 불러오기 · Import',
            res.rows.length + '실 · 이 파일의 검침일 (지난달 파일 = 전월 값):',
            res.date || date()).then(function (d) {
            if (!d) return;
            if (!/^\d{4}-\d{2}-\d{2}$/.test(d)) throw new Error('날짜는 YYYY-MM-DD 형식으로 입력하세요.');
            if (d === date()) {
              res.rows.forEach(function (m) { merge(m, 'excel'); });
              render();
              ctx.messageBox(res.rows.length + '실을 목록에 넣었습니다. 확인 후 💾 저장하세요.', 'ELECTRIC METER', 'OK', 'info');
              return;
            }
            return api.request('POST', '/api/office/meter/readings', { campus: campus(), date: d, rows: res.rows.map(function (m) {
              return { room: m.room, reading: m.reading, status: m.status, note: m.note, source: 'excel' };
            }) }).then(function () {
              return ctx.messageBox(d + ' 검침값 ' + res.rows.length + '실을 저장했습니다.' + (d < date() ? '\n오늘 화면의 전월 값으로 사용됩니다.' : ''), 'ELECTRIC METER', 'OK', 'info');
            }).then(function () { return dirtyCount() ? loadDates() : Promise.all([load(), loadDates()]); });
          });
        }).catch(fail);
      });
      // header row = first row with a room column and a reading column; reading column prefers "검침값"/"reading" over "전월"
      function parseSheet(XLSX, ws) {
        var aoa = XLSX.utils.sheet_to_json(ws, { header: 1, raw: true, defval: '' });
        var head = -1, cRoom = -1, cRead = -1, cDate = -1, cNote = -1, cSt = -1;
        for (var i = 0; i < Math.min(aoa.length, 30) && head < 0; i++) {
          var h = aoa[i].map(function (x) { return String(x).replace(/\s+/g, '').toLowerCase(); });
          var room = h.findIndex(function (x) { return /^(방|호실|방번호|room|roomno\.?|rm)/.test(x); });
          var read = h.findIndex(function (x) { return /(검침값|당월|현재|reading|kwh)/.test(x) && !/(전월|이전|prev|사용량|usage)/.test(x); });
          if (room >= 0 && read >= 0) {
            head = i; cRoom = room; cRead = read;
            cDate = h.findIndex(function (x) { return /(검침일|date)/.test(x) && !/(전월|prev)/.test(x); });
            cNote = h.findIndex(function (x) { return /(메모|비고|note|remark)/.test(x); });
            cSt = h.findIndex(function (x) { return /(상태|status|판독)/.test(x); });
          }
        }
        if (head < 0) return { rows: [], date: null };
        var out = [], dates = {};
        aoa.slice(head + 1).forEach(function (r) {
          var room = cleanRoom(r[cRoom]);
          if (!room || /^(TOTAL|합계)/i.test(room)) return;
          var v = num(r[cRead]);
          var stTxt = cSt >= 0 ? String(r[cSt]) : '';
          var status = v == null || isNaN(v) ? 'unreadable' : /확인|check/i.test(stTxt) ? 'check' : /불가|unread/i.test(stTxt) ? 'unreadable' : 'ok';
          if (cDate >= 0 && r[cDate]) {
            var dv = r[cDate] instanceof Date ? r[cDate] : new Date(String(r[cDate]));
            if (!isNaN(dv)) { var k = dv.getFullYear() + '-' + two(dv.getMonth() + 1) + '-' + two(dv.getDate()); dates[k] = (dates[k] || 0) + 1; }
          }
          out.push({ room: room, reading: v == null || isNaN(v) ? null : Math.floor(v), status: status, note: cNote >= 0 ? String(r[cNote] || '').trim() : '' });
        });
        var best = Object.keys(dates).sort(function (a, b) { return dates[b] - dates[a]; })[0] || null;
        return { rows: out, date: best };
      }

      /* ---------- campus / date / rate ---------- */
      function switchTo(fn) {
        var go = function () { fn(); Promise.all([load(), loadDates()]).catch(fail); };
        if (!dirtyCount()) { go(); return; }
        ctx.messageBox('저장하지 않은 ' + dirtyCount() + '개 방이 있습니다. 버리고 이동할까요?\nDiscard unsaved changes?', 'ELECTRIC METER', 'YesNo', 'question')
          .then(function (a) { if (a === 'Yes') go(); else { q('campus').value = lastCampus; q('date').value = lastDate; } });
      }
      var lastCampus = campus(), lastDate = date();
      q('campus').addEventListener('change', function () { switchTo(function () { lastCampus = campus(); lsSet('meterCampus', campus()); }); });
      q('date').addEventListener('change', function () { if (!date()) { q('date').value = lastDate; return; } switchTo(function () { lastDate = date(); }); });
      q('saved').addEventListener('change', function () { if (!this.value) return; q('date').value = this.value; q('date').dispatchEvent(new Event('change')); });
      q('rate').addEventListener('change', function () { lsSet('meterRate', q('rate').value); render(); });
      q('reload').addEventListener('click', refresh);

      Promise.all([load(), loadDates()]).catch(fail);
      return {};
    },
    show: function () { /* keeps unsaved edits while switching tabs */ }
  };
})();
