/* 911 and MANUAL tabs — register window.OfficeTabs['911'] and window.OfficeTabs['MANUAL'] (see showPage() in office.js).
   Content: GET /api/office/manual -> { contacts, sections } (api/src/staffManual.mjs; edit the text there).
   Both tabs have the STAFF HELPER chat on the right: POST /api/office/bot { message, history } -> { answer, source }
   (api/src/staffBot.mjs: Claude answers from the manual + 911 guide, or the best-matching manual section).
   The chat history is shared by the two tabs. Manual text and chat stay in their own language ([data-noi18n]). */
(function () {
  'use strict';

  var esc = function (s) { return OfficeKit.esc(s); };
  var manualPromise = null;
  function loadManual(api) {
    if (!manualPromise) {
      manualPromise = api.request('GET', '/api/office/manual').catch(function (err) { manualPromise = null; throw err; });
    }
    return manualPromise;
  }

  var chat = [];            // [{ role: 'user'|'assistant', text }] shared by both tabs
  var chatViews = [];       // render functions of the mounted chat panels

  function makePage(root) {
    root.classList.add('g3', 'sh');
    var page = document.createElement('div');
    page.className = 'g3-page';
    root.appendChild(page);
    return page;
  }
  function div(cls, parent, x, y, w, h) {
    var n = document.createElement('div');
    n.className = cls;
    if (x != null) { n.style.left = x + 'px'; n.style.top = y + 'px'; n.style.width = w + 'px'; n.style.height = h + 'px'; }
    parent.appendChild(n);
    return n;
  }

  function sectionHtml(s, open) {
    return '<details class="sh-sec" id="sh-' + esc(s.id) + '"' + (open ? ' open' : '') + '><summary>' + esc(s.title) + '</summary><ol>' +
      s.steps.map(function (x) { return '<li>' + esc(x) + '</li>'; }).join('') + '</ol></details>';
  }

  /* ---- STAFF HELPER chat panel ---- */
  function chatPanel(parent, ctx, x, y, w, h, hint) {
    var box = div('sh-chat g3-abs', parent, x, y, w, h);
    box.innerHTML = '<div class="sh-chat-h">STAFF HELPER <span>· ask anything about the work</span></div>' +
      '<div class="sh-msgs" data-noi18n></div>' +
      '<form class="sh-ask"><textarea rows="2" placeholder="' + esc(hint) + '"></textarea><button type="submit" class="g3-btn">ASK</button></form>' +
      '<div class="sh-note">Answers come from the manual. Emergency now? Call 911 first.</div>';
    var msgs = box.querySelector('.sh-msgs');
    var form = box.querySelector('form');
    var input = form.querySelector('textarea');
    var send = form.querySelector('button');
    var waiting = false;

    function render() {
      msgs.innerHTML = (chat.length ? '' : '<div class="sh-empty">e.g. "How do I recharge a card?", "Student not back from overnight", "카드 분실하면?"</div>') +
        chat.map(function (m) { return '<div class="sh-m ' + m.role + '">' + esc(m.text) + '</div>'; }).join('') +
        (waiting ? '<div class="sh-m assistant wait">…</div>' : '');
      msgs.scrollTop = msgs.scrollHeight;
    }
    chatViews.push(render);
    function renderAll() { chatViews.forEach(function (f) { f(); }); }

    function ask() {
      var q = input.value.trim();
      if (!q || waiting) return;
      var history = chat.slice(-8);
      chat.push({ role: 'user', text: q });
      input.value = '';
      waiting = true; send.disabled = true;
      renderAll();
      ctx.api.request('POST', '/api/office/bot', { message: q, history: history }).then(function (res) {
        chat.push({ role: 'assistant', text: res.answer || '' });
      }, function (err) {
        chat.push({ role: 'assistant', text: '⚠ ' + (err && err.message ? err.message : String(err)) });
      }).then(function () {
        waiting = false; send.disabled = false;
        renderAll();
        input.focus();
      });
    }
    form.addEventListener('submit', function (e) { e.preventDefault(); ask(); });
    input.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' && !e.shiftKey && !e.isComposing) { e.preventDefault(); ask(); }
    });
    render();
  }

  window.OfficeTabs = window.OfficeTabs || {};

  /* ================= 911 ================= */
  window.OfficeTabs['911'] = {
    mount: function (root, ctx) {
      var page = makePage(root);
      var band = div('sh-band911 g3-abs', page, 0, 0, 1698, 70);
      band.innerHTML = '<b>EMERGENCY · CALL 911</b><span>Police · Fire · Ambulance — free, 24 hours. Then call security and the manager on duty.</span>';

      var contacts = div('sh-col g3-abs', page, 20, 85, 520, 775);
      var steps = div('sh-col g3-abs', page, 555, 85, 640, 775);
      chatPanel(page, ctx, 1210, 85, 468, 775, 'Ask: what to do if… (Enter = send)');
      contacts.innerHTML = steps.innerHTML = '<div class="sh-load">Loading…</div>';

      loadManual(ctx.api).then(function (m) {
        var groups = {};
        m.contacts.forEach(function (c) { (groups[c.group] = groups[c.group] || []).push(c); });
        contacts.innerHTML = '<h3>EMERGENCY CONTACTS</h3><div data-noi18n>' + Object.keys(groups).map(function (g) {
          return '<h4>' + esc(g) + '</h4>' + groups[g].map(function (c) {
            return '<div class="sh-ct"><div><div class="n">' + esc(c.name) + '</div>' + (c.note ? '<div class="t">' + esc(c.note) + '</div>' : '') + '</div>' +
              (c.phone ? '<a class="p" href="tel:' + esc(c.phone) + '">' + esc(c.phone) + '</a>' : '<span class="p unset">not set — ask your manager</span>') + '</div>';
          }).join('');
        }).join('') + '</div>';
        steps.innerHTML = '<h3>WHAT TO DO</h3><div data-noi18n>' + m.sections.filter(function (s) { return s.group === 'emergency'; })
          .map(function (s, i) { return sectionHtml(s, i === 0); }).join('') + '</div>';
      }, function (err) {
        contacts.innerHTML = steps.innerHTML = '<div class="sh-load err">' + esc(err && err.message ? err.message : err) + '</div>';
      });
    },
    show: function () {}
  };

  /* ================= MANUAL ================= */
  window.OfficeTabs['MANUAL'] = {
    mount: function (root, ctx) {
      var page = makePage(root);
      var band = div('g3-band g3-abs', page, 0, 0, 1698, 60);
      band.textContent = 'STAFF WORK MANUAL';
      band.style.lineHeight = '60px'; band.style.fontSize = '23px';

      var left = div('sh-col g3-abs', page, 20, 75, 300, 785);
      var body = div('sh-col g3-abs', page, 335, 75, 860, 785);
      chatPanel(page, ctx, 1210, 75, 468, 785, 'Ask how to do something (Enter = send)');
      left.innerHTML = '<input class="g3-txt sh-find" type="text" placeholder="Search the manual"><div class="sh-toc" data-noi18n></div>';
      body.innerHTML = '<div class="sh-load">Loading…</div>';
      var find = left.querySelector('.sh-find'), toc = left.querySelector('.sh-toc');

      loadManual(ctx.api).then(function (m) {
        var list = m.sections.filter(function (s) { return s.group === 'manual'; })
          .concat(m.sections.filter(function (s) { return s.group === 'emergency'; }));
        body.innerHTML = '<div data-noi18n>' + list.map(function (s) {
          return (s.group === 'emergency' && s === list.filter(function (x) { return x.group === 'emergency'; })[0] ? '<h3 class="sh-911h">911 — EMERGENCIES</h3>' : '') + sectionHtml(s, false);
        }).join('') + '</div>';
        function drawToc() {
          var q = find.value.trim().toLowerCase();
          var hits = list.filter(function (s) {
            return !q || (s.title + ' ' + s.keywords + ' ' + s.steps.join(' ')).toLowerCase().indexOf(q) >= 0;
          });
          list.forEach(function (s) { body.querySelector('#sh-' + s.id).hidden = hits.indexOf(s) < 0; });
          toc.innerHTML = hits.map(function (s) {
            return '<a href="#" data-id="' + esc(s.id) + '"' + (s.group === 'emergency' ? ' class="em"' : '') + '>' + esc(s.title) + '</a>';
          }).join('') || '<div class="sh-load">No match. Ask the STAFF HELPER →</div>';
        }
        find.addEventListener('input', drawToc);
        toc.addEventListener('click', function (e) {
          var a = e.target.closest('a[data-id]');
          if (!a) return;
          e.preventDefault();
          var sec = body.querySelector('#sh-' + a.getAttribute('data-id'));
          sec.open = true;
          sec.scrollIntoView({ block: 'start', behavior: 'smooth' });
        });
        drawToc();
      }, function (err) {
        body.innerHTML = '<div class="sh-load err">' + esc(err && err.message ? err.message : err) + '</div>';
      });
    },
    show: function () {}
  };
})();
