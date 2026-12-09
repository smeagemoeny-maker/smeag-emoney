/* CAMPUS REQUESTS tab — registers window.OfficeTabs['CAMPUS REQUESTS'] (see showPage() in office.js).
   Shows the SMEAG Campus staff screen (/campus-admin/, opens on its Requests tab) inside the office program,
   so requests sent from the student web app (/campus/) are handled without a second sign-in.
   Both screens use the same /api/auth/login token, and an iframe on the same origin shares sessionStorage
   with this page, so the office session is copied into campus-admin's key ('smeagCampusOffice') before the
   frame loads. Campus-admin itself scopes the list: Admin sees every campus, a Manager their own. */
(function () {
  'use strict';

  var KEY = 'smeagCampusOffice';
  var SRC = '../campus-admin/';

  var css = document.createElement('style');
  css.textContent =
    '.cr-bar{position:absolute;left:0;top:0;right:0;height:34px;display:flex;align-items:center;gap:12px;padding:0 12px;' +
    'background:#F3F6FA;border-bottom:1px solid #D0D7E2;font:600 13px "Segoe UI",system-ui,sans-serif;color:#1F2937}' +
    '.cr-bar small{font-weight:400;color:#6B7280}' +
    '.cr-bar a,.cr-bar button{margin-left:auto;font:600 12px "Segoe UI",system-ui,sans-serif;color:#0078D7;background:none;border:0;cursor:pointer;text-decoration:none}' +
    '.cr-bar button{margin-left:0}' +
    '.cr-frame{position:absolute;left:0;top:35px;width:100%;height:calc(100% - 35px);border:0;background:#fff}' +
    'body.m .cr-bar{position:static}' +
    'body.m .cr-frame{position:static;display:block;height:calc(100vh - 150px);min-height:480px}';
  document.head.appendChild(css);

  function officeSession(ctx) {
    var s = ctx && ctx.api && ctx.api.session ? ctx.api.session() : null;
    return s && s.token && s.manager ? s : null;
  }

  // Hand the office sign-in to campus-admin. Returns true when the stored campus-admin session changed.
  function seed(ctx) {
    var s = officeSession(ctx);
    if (!s) return false;
    var cur = null;
    try { cur = JSON.parse(sessionStorage.getItem(KEY) || 'null'); } catch (e) { cur = null; }
    if (cur && cur.token === s.token) return false;
    var m = s.manager;
    try {
      sessionStorage.setItem(KEY, JSON.stringify({
        token: s.token, loginId: m.login_id, name: m.name, position: m.position, campus: m.campus
      }));
    } catch (e) { return false; }
    return true;
  }

  window.OfficeTabs['CAMPUS REQUESTS'] = {
    mount: function (root, ctx) {
      var bar = document.createElement('div');
      bar.className = 'cr-bar';
      bar.innerHTML = '<span>CAMPUS REQUESTS <small>· requests sent from the student app (approval deducts e-money)</small></span>' +
        '<a href="' + SRC + '" target="_blank" rel="noopener">Open in new window ↗</a>' +
        '<button type="button" data-k="reload">Refresh</button>';
      root.appendChild(bar);

      var frame = document.createElement('iframe');
      frame.className = 'cr-frame';
      frame.title = 'Campus requests';
      root.appendChild(frame);

      bar.querySelector('[data-k="reload"]').addEventListener('click', function () {
        seed(ctx);
        frame.src = SRC + '?t=' + Date.now();
      });

      this._ctx = ctx;
      this._frame = frame;
      seed(ctx);
      frame.src = SRC;
    },
    // Each time the tab opens: if the office signed in again as someone else (new token), reload the frame.
    show: function () {
      if (this._frame && seed(this._ctx)) this._frame.src = SRC + '?t=' + Date.now();
    }
  };
})();
