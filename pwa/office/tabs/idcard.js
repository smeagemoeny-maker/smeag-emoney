/* IDCARD tab — registers window.OfficeTabs['IDCARD'] (see showPage() in office.js).
   Port of the WinForms IdCardControl.cs: SEARCH (GET /api/office/people) -> check rows -> ADD to the print list ->
   DOWNLOAD PDF renders the cards like Services/IdCardPdfService.cs (Big 3x3 / Small 2x3 per A4) via OfficeKit.printDoc. */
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

  var CAMPUSES = ['All', 'Capital', 'Encanto', 'Tarlac', 'Baydream1', 'Baydream2'];

  // absolute base URL of this script's folder (print iframe documents need absolute image URLs)
  var BASE = (function () {
    var src = document.currentScript && document.currentScript.src;
    return src ? src.replace(/[^\/]*$/, '') : new URL('tabs/', document.baseURI).href;
  })();
  var LOGO = BASE + 'idcard/smeag-logo.png';
  var DEFAULT_PHOTO = BASE + 'human.png';

  /* ---------- nationality: code / name / demonym -> full country name + flag (tabs/idcard/flags/<iso2>.svg) ---------- */
  // Flags are local images: Windows browsers do not draw flag emoji.
  var NATIONS = [
    ['kr', 'KOR', 'KOREA', 'SOUTH KOREA', 'KOREAN', 'ROK', 'REPUBLIC OF KOREA', 'KR'],
    ['jp', 'JPN', 'JAPAN', 'JAPANESE', 'JAP', 'JP'],
    ['tw', 'TWN', 'TAIWAN', 'TAIWANESE', 'TAI', 'TWA', 'ROC', 'TW'],
    ['cn', 'CHN', 'CHINA', 'CHINESE', 'PRC', 'CN', 'CHI'],
    ['hk', 'HKG', 'HONG KONG', 'HONGKONG', 'HK'],
    ['mo', 'MAC', 'MACAU', 'MACAO'],
    ['vn', 'VNM', 'VIETNAM', 'VIET NAM', 'VIETNAMESE', 'VN', 'VIE'],
    ['th', 'THA', 'THAILAND', 'THAI', 'TH'],
    ['mn', 'MNG', 'MONGOLIA', 'MONGOLIAN', 'MON', 'MGL'],
    ['ru', 'RUS', 'RUSSIA', 'RUSSIAN', 'RU'],
    ['sa', 'SAU', 'SAUDI ARABIA', 'SAUDI', 'KSA', 'SA'],
    ['kz', 'KAZ', 'KAZAKHSTAN', 'KAZAKH', 'KZ'],
    ['uz', 'UZB', 'UZBEKISTAN', 'UZBEK', 'UZ'],
    ['kg', 'KGZ', 'KYRGYZSTAN', 'KYRGYZ'],
    ['tj', 'TJK', 'TAJIKISTAN', 'TAJIK'],
    ['tm', 'TKM', 'TURKMENISTAN', 'TURKMEN'],
    ['az', 'AZE', 'AZERBAIJAN', 'AZERBAIJANI'],
    ['ua', 'UKR', 'UKRAINE', 'UKRAINIAN'],
    ['br', 'BRA', 'BRAZIL', 'BRAZILIAN', 'BR'],
    ['co', 'COL', 'COLOMBIA', 'COLOMBIAN'],
    ['cl', 'CHL', 'CHILE', 'CHILEAN'],
    ['mx', 'MEX', 'MEXICO', 'MEXICAN'],
    ['pe', 'PER', 'PERU', 'PERUVIAN'],
    ['ec', 'ECU', 'ECUADOR', 'ECUADORIAN'],
    ['ar', 'ARG', 'ARGENTINA', 'ARGENTINE', 'ARGENTINIAN'],
    ['ve', 'VEN', 'VENEZUELA', 'VENEZUELAN'],
    ['it', 'ITA', 'ITALY', 'ITALIAN'],
    ['es', 'ESP', 'SPAIN', 'SPANISH', 'SPA'],
    ['fr', 'FRA', 'FRANCE', 'FRENCH'],
    ['de', 'DEU', 'GERMANY', 'GERMAN', 'GER'],
    ['tr', 'TUR', 'TURKEY', 'TURKIYE', 'TURKISH'],
    ['id', 'IDN', 'INDONESIA', 'INDONESIAN', 'INA', 'INDO'],
    ['my', 'MYS', 'MALAYSIA', 'MALAYSIAN', 'MAS'],
    ['ph', 'PHL', 'PHILIPPINES', 'FILIPINO', 'PHI'],
    ['sg', 'SGP', 'SINGAPORE', 'SINGAPOREAN'],
    ['kh', 'KHM', 'CAMBODIA', 'CAMBODIAN'],
    ['la', 'LAO', 'LAOS', 'LAOTIAN'],
    ['mm', 'MMR', 'MYANMAR', 'BURMA', 'BURMESE'],
    ['in', 'IND', 'INDIA', 'INDIAN'],
    ['bd', 'BGD', 'BANGLADESH', 'BANGLADESHI'],
    ['np', 'NPL', 'NEPAL', 'NEPALI', 'NEPALESE'],
    ['pk', 'PAK', 'PAKISTAN', 'PAKISTANI'],
    ['lk', 'LKA', 'SRI LANKA', 'SRI LANKAN'],
    ['kw', 'KWT', 'KUWAIT', 'KUWAITI', 'KUW'],
    ['ae', 'ARE', 'UAE', 'UNITED ARAB EMIRATES', 'EMIRATI'],
    ['qa', 'QAT', 'QATAR', 'QATARI'],
    ['om', 'OMN', 'OMAN', 'OMANI'],
    ['bh', 'BHR', 'BAHRAIN', 'BAHRAINI'],
    ['iq', 'IRQ', 'IRAQ', 'IRAQI'],
    ['ir', 'IRN', 'IRAN', 'IRANIAN'],
    ['jo', 'JOR', 'JORDAN', 'JORDANIAN'],
    ['ly', 'LBY', 'LIBYA', 'LIBYAN'],
    ['ye', 'YEM', 'YEMEN', 'YEMENI'],
    ['eg', 'EGY', 'EGYPT', 'EGYPTIAN'],
    ['ma', 'MAR', 'MOROCCO', 'MOROCCAN'],
    ['dz', 'DZA', 'ALGERIA', 'ALGERIAN'],
    ['us', 'USA', 'UNITED STATES', 'AMERICA', 'AMERICAN', 'US'],
    ['gb', 'GBR', 'UNITED KINGDOM', 'UK', 'BRITISH', 'ENGLAND', 'ENGLISH'],
    ['ca', 'CAN', 'CANADA', 'CANADIAN'],
    ['au', 'AUS', 'AUSTRALIA', 'AUSTRALIAN'],
    ['nz', 'NZL', 'NEW ZEALAND', 'NZ']
  ];
  var NATION_BY_KEY = {};
  NATIONS.forEach(function (n) { for (var i = 1; i < n.length; i++) NATION_BY_KEY[n[i]] = n; });
  // -> { name: 'JAPAN', flag: url } ; unknown text is shown as typed (upper case) without a flag
  function nation(v) {
    var raw = String(v || '').trim().toUpperCase();
    if (!raw) return null;
    var n = NATION_BY_KEY[raw.replace(/[^A-Z ]+/g, ' ').replace(/\s+/g, ' ').trim()];
    return n ? { name: n[2], flag: BASE + 'idcard/flags/' + n[0] + '.svg' } : { name: raw, flag: null };
  }
  // flag + full name on one line, shrunk to the card width
  function natIt(v, h, fs, widthPt) {
    var n = nation(v);
    if (!n) return '';
    var flagW = n.flag ? fs * 1.5 : 0, gapW = n.flag ? fs * 0.35 : 0;
    if (!measureCtx) measureCtx = document.createElement('canvas').getContext('2d');
    var size = fs;
    for (; size > fs * 0.6; size -= 0.25) {
      measureCtx.font = '700 ' + size + 'pt "Segoe UI",Arial,sans-serif';
      if (measureCtx.measureText(n.name).width * 0.75 + flagW + gapW <= widthPt - 8) break;
    }
    var flag = n.flag ? '<img src="' + OfficeKit.esc(n.flag) + '" style="width:' + flagW.toFixed(2) + 'pt;height:' + (flagW * 2 / 3).toFixed(2) +
      'pt;object-fit:cover;border:.375pt solid rgba(0,0,0,.45);margin-right:' + gapW.toFixed(2) + 'pt;flex:none">' : '';
    return it(h, 'b', 'font-size:' + size.toFixed(2) + 'pt', flag + '<span>' + OfficeKit.esc(n.name) + '</span>');
  }

  /* ---------- IdCardPdfService.cs ---------- */
  var DISCLAIMER = 'This card is an exclusive property\nof SMEAG. PLEASE return it\nfound. Must be surrendered upon\nseparation from the company.';
  function lc(s) { return String(s || '').toLowerCase(); }
  function bgColor(p) {
    var adult = Number(p.age) >= 19;
    if (lc(p.campus) === 'capital') return adult ? '#FF7F50' : '#FFFF00';
    if (lc(p.campus) === 'encanto') return adult ? '#C9C351' : '#FFFF00';
    return '#E6E6E6';
  }
  function campusName(c) {
    if (lc(c) === 'capital') return '1st CAMPUS CAPITAL';
    if (lc(c) === 'encanto') return '2nd CAMPUS ENCANTO';
    return String(c || '').toUpperCase();
  }
  function campusAddress(c) {
    if (lc(c) === 'capital') return 'Emillio Osmena cor., Bataan St,\nGuadalupe, Cebu City, Cebu 6000,\nPhilippines\nOffice: 032)520-9208\nGuard House: 032)412-4787';
    if (lc(c) === 'encanto') return 'Datang Baybayon,\nMaribago, Lapu-Lapu City,\n6015 Cebu SMEAG 2nd Campus.\nFront desk:\n09310700508';
    return '';
  }
  // resolves to the uploaded photo when it loads, else the default human.png (ResolvePhotoPath)
  function resolvePhoto(url) {
    return new Promise(function (resolve) {
      if (!url) { resolve(DEFAULT_PHOTO); return; }
      var img = new Image();
      var t = setTimeout(function () { resolve(DEFAULT_PHOTO); }, 8000);
      img.onload = function () { clearTimeout(t); resolve(url); };
      img.onerror = function () { clearTimeout(t); resolve(DEFAULT_PHOTO); };
      img.src = url;
    });
  }
  var CARD_CSS =
    '@page{size:A4 portrait;margin:15pt;}' +
    'body{margin:0;font-family:"Segoe UI",Arial,sans-serif;color:#000;-webkit-print-color-adjust:exact;print-color-adjust:exact;}' +
    '.pg{page-break-after:always;break-after:page;} .pg:last-child{page-break-after:auto;break-after:auto;}' +
    '.row{display:flex;gap:8pt;margin-bottom:8pt;}' +
    '.card{box-sizing:border-box;border:.75pt solid #000;overflow:hidden;display:flex;page-break-inside:avoid;}' +
    '.card.big{width:152.25pt;height:240.75pt;flex-direction:column;}' +
    '.card.small{width:243pt;height:188.25pt;flex-direction:row;}' +
    '.half{width:50%;display:flex;flex-direction:column;} .half.front{border-right:.375pt solid #000;}' +
    '.it{flex:none;display:flex;align-items:center;justify-content:center;text-align:center;overflow:hidden;white-space:nowrap;}' +
    '.blk{background:#000;color:#FFF;font-weight:700;} .wht{background:#FFF;font-weight:700;}' +
    '.b{font-weight:700;} .pre{white-space:pre-line;line-height:1.2;}' +
    '.photo{width:75pt;height:75pt;box-sizing:border-box;border:.75pt solid #000;background:#FFF;display:block;}' +
    '.photo img{width:100%;height:100%;display:block;object-fit:fill;}' +
    '.sp{flex:1 1 auto;}' +
    '.logo img{object-fit:contain;display:block;}';
  function it(h, cls, style, inner) {
    return '<div class="it ' + (cls || '') + '" style="height:' + h + 'pt;' + (style || '') + '">' + (inner || '') + '</div>';
  }
  // Long names ("CHEN I WEN(supporter)(Encanto campus)") used to be clipped on one line:
  // wrap onto at most 2 lines (never inside a "(...)" group) and shrink the font until the measured text fits.
  var measureCtx = null;
  function nameLines(tokens, fs, widthPt) {
    if (!measureCtx) measureCtx = document.createElement('canvas').getContext('2d');
    measureCtx.font = '700 ' + fs + 'pt "Segoe UI",Arial,sans-serif';
    var maxPx = widthPt * 4 / 3 * 0.96, lines = 1, cur = '';
    for (var i = 0; i < tokens.length; i++) {
      var next = cur + tokens[i];
      if (cur && measureCtx.measureText(next.trim()).width > maxPx) { lines++; cur = tokens[i].replace(/^\s+/, ''); }
      else cur = next;
      if (measureCtx.measureText(cur.trim()).width > maxPx) lines++; // a single token wider than the line
    }
    return lines;
  }
  function nameIt(name, base, minH, padPt, widthPt) {
    var n = String(name || ''), fs = base;
    // break points: before each "(...)" group and at spaces outside the groups
    var tokens = n.match(/\s*\([^()]*\)|\s*[^\s(]+/g) || [n];
    while (fs > base * 0.6 && nameLines(tokens, fs, widthPt - 2 * padPt) > 2) fs -= 0.25;
    var html = OfficeKit.esc(n).replace(/\([^()]*\)/g, function (g) { return '<wbr><span style="white-space:nowrap">' + g + '</span>'; });
    return '<div class="it b" style="height:auto;min-height:' + minH + 'pt;max-height:' + (fs * 2.3).toFixed(2) + 'pt;' +
      'white-space:normal;overflow-wrap:anywhere;line-height:1.1;padding:0 ' + padPt + 'pt;font-size:' + fs.toFixed(2) + 'pt"><div>' + html + '</div></div>';
  }
  function gap(h) { return '<div style="flex:none;height:' + h + 'pt"></div>'; }
  function photoBox(src) { return '<div class="photo"><img src="' + OfficeKit.esc(src) + '"></div>'; }
  function logo(w, h, boxH) {
    return it(boxH, 'logo', '', '<img src="' + LOGO + '" style="width:' + w + 'pt;height:' + h + 'pt">');
  }
  function bigCard(p) {
    var esc = OfficeKit.esc;
    return '<div class="card big" style="background:' + bgColor(p) + '">' +
      it(18, 'blk', 'font-size:8.25pt', 'SMEAG GLOBAL EDUCATION') +
      it(14, 'wht', 'font-size:7.5pt', '( ' + esc(campusName(p.campus)) + ' )') +
      gap(14) + it(75, '', '', photoBox(p.photoSrc)) + gap(8) +
      nameIt(p.name, 9.75, 12, 4, 150.75) + gap(4) +
      it(11, 'b', 'font-size:9pt', esc(p.studentId)) +
      // nationality between the Student ID and the disclaimer (sized so a 2-line name still fits 240.75pt)
      (p.nationality ? gap(1) + natIt(p.nationality, 10, 8.25, 150.75) + gap(1) : gap(4)) +
      it(36, 'b pre', 'font-size:7.5pt;padding:0 4pt', esc(DISCLAIMER)) +
      '<div class="sp"></div>' + logo(78.75, 18.75, 24.75) + '</div>';
  }
  function smallCard(p) {
    var esc = OfficeKit.esc;
    return '<div class="card small" style="background:' + bgColor(p) + '">' +
      '<div class="half front">' +
      it(16.5, 'blk', 'font-size:6.75pt', 'SMEAG GLOBAL EDUCATION') +
      it(12, 'wht', 'font-size:6pt', '( ' + esc(campusName(p.campus)) + ' )') +
      gap(12.5) + it(75, '', '', photoBox(p.photoSrc)) + gap(6) +
      nameIt(p.name, 8.25, 12, 3, 120.75) + gap(4.5) +
      it(10.5, 'b', 'font-size:7.5pt', esc(p.studentId)) +
      // nationality between the Student ID and the SMEAG logo
      (p.nationality ? gap(2) + natIt(p.nationality, 10.5, 7.5, 120.75) : '') +
      '<div class="sp"></div>' + logo(71.25, 15, 19.5) + '</div>' +
      '<div class="half">' +
      it(16.5, 'blk', 'font-size:6.75pt', 'SMEAG GLOBAL EDUCATION') + gap(7.5) +
      // half-card text wraps more than in QuestPDF (narrower Segoe UI there): let these blocks grow instead of clipping
      it(52, 'pre', 'height:auto;min-height:52pt;white-space:pre-line;font-size:7.5pt;padding:0 3pt', esc(campusAddress(p.campus))) + gap(6) +
      it(36, 'b pre', 'height:auto;min-height:36pt;font-size:7.5pt;padding:0 3.75pt', esc(DISCLAIMER)) +
      '<div class="sp"></div>' + logo(71.25, 15, 19.5) + '</div></div>';
  }
  function cardsHtml(list, big) {
    var perPage = big ? 9 : 6, cols = big ? 3 : 2, html = '';
    for (var p = 0; p < list.length; p += perPage) {
      var page = list.slice(p, p + perPage);
      html += '<div class="pg">';
      for (var r = 0; r < page.length; r += cols) {
        html += '<div class="row">' + page.slice(r, r + cols).map(big ? bigCard : smallCard).join('') + '</div>';
      }
      html += '</div>';
    }
    return html;
  }

  /* ---------- QR PDF: personal "balance & purchases" QR per student (not in the WinForms program) ----------
     Each slip opens /campus/#q=<signed token> (api purchases.mjs studentQrLinks): the Campus app signs the
     student in view-only (balance + history; campus.mjs qrLogin); the same student always gets
     the same QR, so reprinting is safe. 3 x 4 slips per A4, cut along the dashed lines. */
  var QR_CSS =
    '@page{size:A4 portrait;margin:18pt;}' +
    'body{margin:0;font-family:"Segoe UI",Arial,sans-serif;color:#000;-webkit-print-color-adjust:exact;print-color-adjust:exact;}' +
    '.pg{display:grid;grid-template-columns:repeat(3,1fr);grid-auto-rows:190pt;page-break-after:always;break-after:page;}' +
    '.pg:last-child{page-break-after:auto;break-after:auto;}' +
    '.slip{box-sizing:border-box;border:.75pt dashed #999;padding:8pt 8pt 6pt;display:flex;flex-direction:column;align-items:center;text-align:center;overflow:hidden;}' +
    '.hd{font-size:7.5pt;font-weight:700;letter-spacing:.06em;background:#000;color:#fff;padding:1.5pt 6pt;border-radius:2pt;}' +
    '.nm{font-size:10pt;font-weight:700;line-height:1.2;margin-top:3pt;max-height:2.4em;overflow:hidden;overflow-wrap:anywhere;flex:none;}' +
    '.nm.long{font-size:8pt;}' +
    '.sid{font-size:8pt;color:#333;margin-top:1pt;white-space:nowrap;}' +
    '.qr{width:108pt;height:108pt;margin-top:2pt;flex:none;} .qr svg{width:100%;height:100%;display:block;}' +
    '.cap{font-size:7pt;line-height:1.25;margin-top:3pt;color:#222;}';
  function qrSvg(text) {
    var q = window.qrcode(0, 'M');
    q.addData(text);
    q.make();
    return q.createSvgTag({ cellSize: 4, margin: 8, scalable: true }); // 2-module white quiet zone
  }
  function qrSlipsHtml(list) {
    var esc = OfficeKit.esc, html = '';
    for (var p = 0; p < list.length; p += 12) {
      html += '<div class="pg">' + list.slice(p, p + 12).map(function (s) {
        return '<div class="slip"><div class="hd">SMEAG · MY BALANCE</div>' +
          '<div class="nm' + (String(s.name || '').length > 24 ? ' long' : '') + '">' + esc(s.name) + '</div>' +
          '<div class="sid">' + esc([s.studentId, s.campus].filter(Boolean).join(' · ')) + '</div>' +
          '<div class="qr">' + qrSvg(s.url) + '</div>' +
          '<div class="cap">Scan with your phone camera to see<br>your balance and purchases.<br><b>Keep this QR private.</b></div></div>';
      }).join('') + '</div>';
    }
    return html;
  }

  function pad(n) { return (n < 10 ? '0' : '') + n; }
  function isoDate(d) { return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }

  window.OfficeTabs = window.OfficeTabs || {};
  window.OfficeTabs['IDCARD'] = {
    mount: function (root, ctx) {
      var k = kit(makePage(root));

      /* ---- pnlHeader (Dock Top, 110, white): title + FlowLayoutPanel at (15,50) ---- */
      k.box('g3-top', 0, 0, 1698, 110);
      var title = k.lbl('ID CARD ISSUANCE', 21, 25.5, 'b navy');
      title.style.fontSize = '20.5px'; title.style.height = '28px'; title.style.lineHeight = '28px'; title.style.top = '11.5px';
      k.lbl('UID:', 29, 67.5);
      var txtUid = k.txt(70, 53, 110, 25, 'NFC UID');
      k.lbl('Name:', 196, 67.5);
      var txtName = k.txt(249, 53, 120, 25, 'Name');
      k.lbl('Campus:', 385, 67.5);
      var cbCampus = k.combo(451, 53, 110, 25, CAMPUSES, 'All');
      k.lbl('Age:', 578, 67.5);
      var txtAge = k.txt(619, 53, 60, 25, 'Age');
      var chkReg = k.chk('Reg. Date', 691, 58);
      var dtpReg = k.dtp(786, 53, 120, 25, new Date());
      var btnSearch = k.btn('SEARCH', 924, 50, 100, 32, '#0078D7');
      var btnAdd = k.btn('ADD', 1034, 50, 100, 32, '#0099BC');

      /* ---- pnlGrid (Fill, padding 15/0/15/15): TableLayoutPanel rows 28 / 50% / 28 / 50% ---- */
      k.lbl('SEARCH RESULTS', 22, 128.5, 'b navy').style.fontSize = '12.67px';
      var gStudents = OfficeKit.grid(k.box('g3-white', 18, 141, 1662, 308), {
        select: 'multi', rowHeight: 28, font: '12px',
        columns: [
          { key: 'id', header: 'ID', width: 60 },
          { key: 'studentId', header: 'STUDENT ID', width: 150 },
          { key: 'name', header: 'NAME', width: 300 },
          { key: 'nationality', header: 'NAT', width: 70 },
          { key: 'age', header: 'AGE', width: 60, format: 'int' },
          { key: 'gender', header: 'GENDER', width: 80 },
          { key: 'campus', header: 'CAMPUS', width: 120 },
          { key: 'startDate', header: 'START DATE', width: 130 },
          { key: 'endDate', header: 'END DATE', width: 130 },
          { key: 'totalMoney', header: 'BALANCE', width: 120, align: 'right', format: 'money' },
          { key: 'registerDate', header: 'REG. DATE', width: 180 }
        ]
      });
      k.lbl('PRINT LIST', 22, 470.5, 'b navy').style.fontSize = '12.67px';
      // dgvAddedStudents is bound to a BindingList<StudentDto>, so its headers show from the start.
      var gAdded = OfficeKit.grid(k.box('g3-white', 18, 483, 1662, 309), {
        select: 'row', rowHeight: 28, font: '12px',
        columns: [
          { key: 'id', header: 'ID', width: 44 },
          { key: 'studentId', header: 'STUDENT ID', width: 395 },
          { key: 'name', header: 'NAME', width: 396 },
          { key: 'nationality', header: 'NAT', width: 70 },
          { key: 'age', header: 'AGE', width: 53, format: 'int' },
          { key: 'campus', header: 'CAMPUS', width: 644 }
        ],
        onDblClick: function (row) { removeAdded(row); }
      });
      var added = [];

      /* ---- pnlBottom (Dock Bottom, 65) ---- */
      k.box('g3-bar', 0, 810, 1698, 65);
      wlbl(k, 'Card Size:', 20, 22 + 810, 'b');
      var cbSize = k.combo(105, 827, 110, 25, ['Big', 'Small'], 'Big');
      var dl = k.btn('DOWNLOAD PDF', 235, 824, 150, 36, '#008000');
      dl.style.fontSize = '13.75px';
      var btnFolder = k.btn('PDF FOLDER', 395, 824, 130, 36, '#0078D7');
      var btnQr = k.btn('QR PDF', 545, 824, 130, 36, '#6A1B9A');
      btnQr.title = 'Print a personal QR code per student: scanning it shows the balance and purchase history.';
      // Passport -> My Balance (/balance): link passports from smeadmin, or type one by hand.
      var btnPpSync = k.btn('PASSPORT SYNC', 685, 824, 150, 36, '#B8461C');
      btnPpSync.title = 'Read the passport number of every current student from smeadmin, so students can open /balance with it.';
      var btnPpSet = k.btn('SET PASSPORT', 845, 824, 140, 36, '#6E6E78');
      btnPpSet.title = 'Type the passport number of the one student checked in SEARCH RESULTS.';
      var btnNatSync = k.btn('NAT SYNC', 995, 824, 130, 36, '#00796B');
      btnNatSync.title = 'Read the nationality of every current student with no nationality from smeadmin (preview first, then save).';

      txtAge.addEventListener('input', function () { var v = this.value.replace(/\D/g, ''); if (v !== this.value) this.value = v; });
      [txtUid, txtName, txtAge].forEach(function (t) {
        t.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); search(); } });
      });

      function search() {
        var q = [];
        if (txtUid.value.trim()) q.push('uidLike=' + encodeURIComponent(txtUid.value.trim()));
        if (txtName.value.trim()) q.push('name=' + encodeURIComponent(txtName.value.trim()));
        if (cbCampus.selectedIndex > 0) q.push('campus=' + encodeURIComponent(cbCampus.value));
        if (/^\d+$/.test(txtAge.value.trim())) q.push('age=' + txtAge.value.trim());
        if (chkReg.checked) q.push('regDate=' + isoDate(dtpReg.value()));
        return OfficeKit.busy(btnSearch, ctx.api.request('GET', '/api/office/people' + (q.length ? '?' + q.join('&') : ''))).then(function (res) {
          gStudents.setRows(res.people || []);
          if (res.truncated) ctx.messageBox('Too many results: only the first rows are shown. Please narrow the search.', 'SMEAG', 'OK', 'warning');
        }).catch(OfficeKit.fail(ctx, 'Search Error'));
      }

      function uncheck(row) {
        var ri = gStudents.rows().indexOf(row);
        var cb = gStudents.el.querySelector('tr[data-ri="' + ri + '"] input[data-ck]');
        if (cb && cb.checked) cb.click();   // grid.js has no per-row setChecked(): toggle through the DOM
      }

      function add() {
        var rows = gStudents.checked();
        if (!rows.length) return ctx.messageBox('Please select at least one student using the checkboxes.', 'SMEAG', 'OK', 'info');
        var n = 0;
        rows.forEach(function (r) {
          if (r.id == null) return;
          if (added.some(function (a) { return a.id === r.id; })) return;
          added.push({ id: r.id, studentId: r.studentId || '', name: r.name || '', nationality: r.nationality || '', age: r.age == null ? 0 : r.age, campus: r.campus || '', photoUrl: r.photoUrl || '' });
          n++;
          uncheck(r);
        });
        if (!n) return ctx.messageBox('Selected students are already in the print list.', 'SMEAG', 'OK', 'info');
        gAdded.setRows(added);
        return null;
      }

      // not in the original (its print list is read-only with no way to remove): double-click a row to remove it
      function removeAdded(row) {
        if (!row) return;
        ctx.messageBox('Remove ' + row.name + ' from the print list?', 'SMEAG', 'YesNo', 'question').then(function (a) {
          if (a !== 'Yes') return;
          added = added.filter(function (x) { return x !== row; });
          gAdded.setRows(added);
        });
      }

      function print() {
        if (!added.length) return ctx.messageBox('Please add at least one student to the print list.', 'SMEAG', 'OK', 'info');
        var big = cbSize.value === 'Big';
        var list = added.slice();
        return OfficeKit.busy(dl, Promise.all(list.map(function (p) { return resolvePhoto(p.photoUrl); }))).then(function (srcs) {
          var cards = list.map(function (p, i) { return Object.assign({}, p, { photoSrc: srcs[i] }); });
          var d = new Date();
          var name = 'IdCard_Drafts_' + isoDate(d).replace(/-/g, '') + '_' + pad(d.getHours()) + pad(d.getMinutes()) + pad(d.getSeconds());
          OfficeKit.printDoc(name, cardsHtml(cards, big), { landscape: false, css: CARD_CSS });
        }).catch(OfficeKit.fail(ctx, 'PDF generation error'));
      }

      function printQr() {
        if (!added.length) return ctx.messageBox('Please add at least one student to the print list.', 'SMEAG', 'OK', 'info');
        if (typeof window.qrcode !== 'function') return ctx.messageBox('The QR code library did not load. Please reload the page.', 'SMEAG', 'OK', 'error');
        var list = added.slice();
        var site = new URL('../campus/', location.href).href;
        return OfficeKit.busy(btnQr, ctx.api.request('POST', '/api/office/people/qr-links', { ids: list.map(function (p) { return p.id; }) })).then(function (res) {
          var token = {};
          (res.links || []).forEach(function (l) { token[l.id] = l.token; });
          var slips = list.filter(function (p) { return token[p.id]; }).map(function (p) {
            return { name: p.name, studentId: p.studentId, campus: p.campus, url: site + '#q=' + token[p.id] };
          });
          var d = new Date();
          var name = 'Student_QR_' + isoDate(d).replace(/-/g, '') + '_' + pad(d.getHours()) + pad(d.getMinutes()) + pad(d.getSeconds());
          OfficeKit.printDoc(name, qrSlipsHtml(slips), { landscape: false, css: QR_CSS });
        }).catch(OfficeKit.fail(ctx, 'QR PDF error'));
      }

      function passportSync() {
        return ctx.messageBox('Read the passport numbers of all current students from smeadmin?\n\n' +
          'Students are matched by name and course start date. Only a hash and the last 4 characters are saved.\n' +
          'This can take a few minutes.', 'PASSPORT SYNC', 'YesNo', 'question').then(function (a) {
          if (a !== 'Yes') return;
          var total = { checked: 0, linked: 0, noMatch: [], noPassport: [], errors: [] };
          var label = btnPpSync.textContent;
          btnPpSync.disabled = true;
          function step(after) {
            btnPpSync.textContent = 'SYNC… ' + total.linked + ' linked';
            return ctx.api.request('POST', '/api/office/passports/sync', { after: after }).then(function (r) {
              total.checked += r.checked; total.linked += r.linked;
              total.noMatch = total.noMatch.concat(r.noMatch); total.noPassport = total.noPassport.concat(r.noPassport);
              total.errors = total.errors.concat(r.errors);
              if (!r.done && r.next > after) return step(r.next);
            });
          }
          return step(0).then(function () {
            var msg = 'Checked ' + total.checked + ' student(s) without a passport link.\nLinked now: ' + total.linked + '.';
            if (total.noMatch.length) msg += '\n\nNot found on smeadmin (name / start date) — use SET PASSPORT:\n' + total.noMatch.slice(0, 25).join(', ') + (total.noMatch.length > 25 ? ' … +' + (total.noMatch.length - 25) : '');
            if (total.noPassport.length) msg += '\n\nNo passport on smeadmin:\n' + total.noPassport.slice(0, 15).join(', ');
            if (total.errors.length) msg += '\n\nErrors:\n' + total.errors.slice(0, 5).join('\n');
            return ctx.messageBox(msg, 'PASSPORT SYNC', 'OK', total.errors.length ? 'warning' : 'info');
          }).catch(OfficeKit.fail(ctx, 'PASSPORT SYNC failed')).then(function () {
            btnPpSync.disabled = false; btnPpSync.textContent = label;
          });
        });
      }

      // smeadmin nationality -> person.nationality: preview every batch, show the result, save only after Yes
      function natSync() {
        return ctx.messageBox('Read the nationality of all current students with no nationality from smeadmin?\n\n' +
          'Students are matched by name (and course start date). Nothing is saved until you confirm the result.\n' +
          'This can take a few minutes.', 'NAT SYNC', 'YesNo', 'question').then(function (a) {
          if (a !== 'Yes') return;
          var total = { checked: 0, matches: [], noMatch: [], ambiguous: [], errors: [] };
          var label = btnNatSync.textContent;
          btnNatSync.disabled = true;
          function step(after) {
            btnNatSync.textContent = 'READING… ' + total.checked;
            return ctx.api.request('POST', '/api/office/nationalities/preview', { after: after }).then(function (r) {
              total.checked += r.checked;
              total.matches = total.matches.concat(r.matches); total.noMatch = total.noMatch.concat(r.noMatch);
              total.ambiguous = total.ambiguous.concat(r.ambiguous); total.errors = total.errors.concat(r.errors);
              if (!r.done && r.next > after) return step(r.next);
            });
          }
          function list(names, n) { return names.slice(0, n).join(', ') + (names.length > n ? ' … +' + (names.length - n) : ''); }
          return step(0).then(function () {
            var by = {};
            total.matches.forEach(function (m) { by[m.nationality] = (by[m.nationality] || 0) + 1; });
            var counts = Object.keys(by).sort(function (x, y) { return by[y] - by[x]; }).map(function (k) { return k + ' ' + by[k]; }).join(', ');
            var msg = 'Checked ' + total.checked + ' current student(s) with no nationality.\n' +
              'Found on smeadmin: ' + total.matches.length + (counts ? '\n(' + counts + ')' : '') + '.';
            if (total.noMatch.length) msg += '\n\nNot found on smeadmin — type it in MODIFY INFO:\n' + list(total.noMatch, 25);
            if (total.ambiguous.length) msg += '\n\nSame name with different nations (not saved):\n' + list(total.ambiguous, 10);
            if (total.errors.length) msg += '\n\nErrors:\n' + total.errors.slice(0, 5).join('\n');
            if (!total.matches.length) return ctx.messageBox(msg, 'NAT SYNC', 'OK', total.errors.length ? 'warning' : 'info');
            OfficeKit.downloadCsv('NatSync_preview_' + isoDate(new Date()).replace(/-/g, '') + '.csv', [
              { key: 'id', header: 'ID' }, { key: 'name', header: 'NAME' }, { key: 'campus', header: 'CAMPUS' },
              { key: 'nationality', header: 'NATIONALITY' }, { key: 'smeadmin', header: 'SMEADMIN NATION' }
            ], total.matches);
            return ctx.messageBox(msg + '\n\nThe list was downloaded as a CSV file.\nSave these ' + total.matches.length + ' nationalities now?',
              'NAT SYNC', 'YesNo', 'question').then(function (ans) {
              if (ans !== 'Yes') return;
              btnNatSync.textContent = 'SAVING…';
              return ctx.api.request('POST', '/api/office/nationalities/apply', {
                items: total.matches.map(function (m) { return { id: m.id, nationality: m.nationality }; })
              }).then(function (r) {
                return ctx.messageBox('Saved ' + r.saved + ' nationalities.' + (r.skipped ? '\n(' + r.skipped + ' already had one and were left as they were.)' : ''), 'NAT SYNC', 'OK', 'info');
              });
            });
          }).catch(OfficeKit.fail(ctx, 'NAT SYNC failed')).then(function () {
            btnNatSync.disabled = false; btnNatSync.textContent = label;
          });
        });
      }

      function passportSet() {
        var rows = gStudents.checked();
        if (rows.length !== 1) return ctx.messageBox('Check exactly one student in SEARCH RESULTS.', 'SMEAG', 'OK', 'info');
        var p = rows[0];
        return ctx.inputDialog('SET PASSPORT', 'Passport number of ' + p.name + ':').then(function (v) {
          if (!v) return;
          return OfficeKit.busy(btnPpSet, ctx.api.request('POST', '/api/office/people/' + p.id + '/passport', { passport: v })).then(function (r) {
            return ctx.messageBox('Passport •••' + r.passportLast4 + ' is linked to ' + p.name + '.' +
              (r.result === 'moved' ? '\n(It was linked to another student row before.)' : '') +
              '\n\nThe student can now open /balance and enter this passport number.', 'SMEAG', 'OK', 'info');
          }).catch(OfficeKit.fail(ctx, 'SET PASSPORT failed'));
        });
      }

      btnPpSync.addEventListener('click', function () { if (!btnPpSync.disabled) passportSync(); });
      btnNatSync.addEventListener('click', function () { if (!btnNatSync.disabled) natSync(); });
      btnPpSet.addEventListener('click', passportSet);
      btnSearch.addEventListener('click', search);
      btnQr.addEventListener('click', printQr);
      btnAdd.addEventListener('click', add);
      dl.addEventListener('click', print);
      btnFolder.addEventListener('click', function () {
        ctx.messageBox('In the web version the PDF is saved by the browser.\n\nClick DOWNLOAD PDF and choose "Save as PDF" in the print dialog; ' +
          'the file goes to your Downloads folder (or the folder you pick).', 'SMEAG', 'OK', 'info');
      });

      // NFC tap: search this card only (other filters cleared)
      return {
        onNfc: function (uid) {
          if (btnSearch.disabled) return;
          txtUid.value = uid; txtName.value = ''; txtAge.value = ''; cbCampus.selectedIndex = 0; chkReg.checked = false;
          search();
        }
      };
    },
    show: function () {}
  };
})();
