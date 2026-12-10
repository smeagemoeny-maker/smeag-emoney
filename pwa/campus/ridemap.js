/* SMEAG airport ride live map (Leaflet + OpenStreetMap). Used by the student app (campus.js) and the
   driver's private link page (ride.html). The server (api/src/campus.mjs, rideUpdate) returns one state object;
   this file draws it and sends the own position / meeting pin.
   RideMap.mount(el, { side: 'student' | 'driver', lang, call(body) -> Promise<{ride}>, onClose }) */
(function () {
  'use strict';

  var LEAFLET = {
    js: 'https://unpkg.com/leaflet@1.9.4/dist/leaflet.js', jsSri: 'sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=',
    css: 'https://unpkg.com/leaflet@1.9.4/dist/leaflet.css', cssSri: 'sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY='
  };
  var CEBU = [10.3157, 123.8854];
  var POLL_MS = 5000;
  var COLORS = { student: '#2563eb', driver: '#e85a24' };

  var TX = {
    en: {
      you: 'You', driver: 'Driver', student: 'Student', call: 'Call', close: 'Close', center: 'Fit map',
      shareOn: 'Share my location', shareOff: 'Stop sharing', sharing: 'Sharing your location. Keep this screen open.',
      pin: 'Pin meeting place', pinHint: 'Tap the map where you will meet.', pinLabel: 'Where exactly? (e.g. Exit 3, Jollibee)', pinSave: 'Save pin', pinCancel: 'Cancel', pinClear: 'Remove pin',
      meet: 'Meeting place', pinnedBy: { student: 'pinned by the student', driver: 'pinned by the driver', office: 'pinned by the office' },
      notLive: 'Live locations start once the office approves this request. You can already pin the meeting place.',
      closed: 'This request is closed.', noPos: 'has not shared a location yet', seen: function (s) { return s < 60 ? 'just now' : Math.round(s / 60) + ' min ago'; },
      apart: function (m) { return m < 1000 ? Math.round(m) + ' m apart' : (m / 1000).toFixed(1) + ' km apart'; },
      geoDenied: 'Location permission is blocked. Allow location for this site in your browser settings.', geoNone: 'This phone/browser cannot share a location.',
      loadFail: 'The map could not load. Check your internet connection.'
    },
    ko: {
      you: '나', driver: '기사', student: '학생', call: '전화', close: '닫기', center: '전체 보기',
      shareOn: '내 위치 공유', shareOff: '공유 중지', sharing: '내 위치를 공유 중입니다. 이 화면을 켜 두세요.',
      pin: '미팅 장소 핀 찍기', pinHint: '만날 장소를 지도에서 탭하세요.', pinLabel: '자세한 위치 (예: 3번 출구, 졸리비 앞)', pinSave: '핀 저장', pinCancel: '취소', pinClear: '핀 삭제',
      meet: '미팅 장소', pinnedBy: { student: '학생이 지정', driver: '기사가 지정', office: '오피스가 지정' },
      notLive: '오피스가 승인하면 실시간 위치가 보입니다. 미팅 장소 핀은 지금 찍을 수 있어요.',
      closed: '종료된 신청입니다.', noPos: '아직 위치를 공유하지 않았습니다', seen: function (s) { return s < 60 ? '방금' : Math.round(s / 60) + '분 전'; },
      apart: function (m) { return m < 1000 ? Math.round(m) + 'm 거리' : (m / 1000).toFixed(1) + 'km 거리'; },
      geoDenied: '위치 권한이 차단되어 있습니다. 브라우저 설정에서 이 사이트의 위치 권한을 허용하세요.', geoNone: '이 휴대폰/브라우저는 위치 공유를 지원하지 않습니다.',
      loadFail: '지도를 불러오지 못했습니다. 인터넷 연결을 확인하세요.'
    },
    ja: {
      you: '自分', driver: 'ドライバー', student: '学生', call: '電話', close: '閉じる', center: '全体表示',
      shareOn: '現在地を共有', shareOff: '共有を停止', sharing: '現在地を共有中です。この画面を開いたままにしてください。',
      pin: '待ち合わせ場所をピン', pinHint: '待ち合わせ場所を地図でタップしてください。', pinLabel: '詳しい場所 (例: 3番出口、ジョリビー前)', pinSave: 'ピンを保存', pinCancel: 'キャンセル', pinClear: 'ピンを削除',
      meet: '待ち合わせ場所', pinnedBy: { student: '学生が指定', driver: 'ドライバーが指定', office: 'オフィスが指定' },
      notLive: 'オフィスが承認するとリアルタイムの位置が表示されます。待ち合わせ場所のピンは今から設定できます。',
      closed: 'この申請は終了しました。', noPos: 'まだ位置を共有していません', seen: function (s) { return s < 60 ? 'たった今' : Math.round(s / 60) + '分前'; },
      apart: function (m) { return m < 1000 ? 'あと' + Math.round(m) + 'm' : 'あと' + (m / 1000).toFixed(1) + 'km'; },
      geoDenied: '位置情報の許可がブロックされています。ブラウザの設定で許可してください。', geoNone: 'この端末/ブラウザは位置情報を共有できません。',
      loadFail: '地図を読み込めませんでした。インターネット接続を確認してください。'
    },
    zh: {
      you: '我', driver: '司機', student: '學生', call: '打電話', close: '關閉', center: '顯示全部',
      shareOn: '分享我的位置', shareOff: '停止分享', sharing: '正在分享你的位置。請保持此畫面開啟。',
      pin: '標記會合地點', pinHint: '在地圖上點選會合地點。', pinLabel: '詳細位置(例:3號出口、Jollibee 前)', pinSave: '儲存標記', pinCancel: '取消', pinClear: '刪除標記',
      meet: '會合地點', pinnedBy: { student: '學生標記', driver: '司機標記', office: '辦公室標記' },
      notLive: '辦公室核准後即可看到即時位置。現在就可以標記會合地點。',
      closed: '此申請已結束。', noPos: '尚未分享位置', seen: function (s) { return s < 60 ? '剛剛' : Math.round(s / 60) + ' 分鐘前'; },
      apart: function (m) { return m < 1000 ? '相距 ' + Math.round(m) + ' 公尺' : '相距 ' + (m / 1000).toFixed(1) + ' 公里'; },
      geoDenied: '位置權限被封鎖。請在瀏覽器設定中允許此網站使用位置。', geoNone: '此手機/瀏覽器無法分享位置。',
      loadFail: '地圖無法載入。請檢查網路連線。'
    },
    cn: {
      you: '我', driver: '司机', student: '学生', call: '打电话', close: '关闭', center: '显示全部',
      shareOn: '共享我的位置', shareOff: '停止共享', sharing: '正在共享你的位置。请保持此页面打开。',
      pin: '标记会合地点', pinHint: '在地图上点选会合地点。', pinLabel: '详细位置(例:3号出口、Jollibee 前)', pinSave: '保存标记', pinCancel: '取消', pinClear: '删除标记',
      meet: '会合地点', pinnedBy: { student: '学生标记', driver: '司机标记', office: '办公室标记' },
      notLive: '办公室批准后即可看到实时位置。现在就可以标记会合地点。',
      closed: '此申请已结束。', noPos: '尚未共享位置', seen: function (s) { return s < 60 ? '刚刚' : Math.round(s / 60) + ' 分钟前'; },
      apart: function (m) { return m < 1000 ? '相距 ' + Math.round(m) + ' 米' : '相距 ' + (m / 1000).toFixed(1) + ' 公里'; },
      geoDenied: '位置权限被阻止。请在浏览器设置中允许此网站使用位置。', geoNone: '此手机/浏览器无法共享位置。',
      loadFail: '地图无法加载。请检查网络连接。'
    },
    vi: {
      you: 'Bạn', driver: 'Tài xế', student: 'Học viên', call: 'Gọi', close: 'Đóng', center: 'Xem tất cả',
      shareOn: 'Chia sẻ vị trí', shareOff: 'Dừng chia sẻ', sharing: 'Đang chia sẻ vị trí của bạn. Hãy để màn hình này mở.',
      pin: 'Ghim điểm hẹn', pinHint: 'Chạm vào bản đồ tại nơi hai bên gặp nhau.', pinLabel: 'Vị trí cụ thể (vd: Cửa 3, trước Jollibee)', pinSave: 'Lưu ghim', pinCancel: 'Hủy', pinClear: 'Xóa ghim',
      meet: 'Điểm hẹn', pinnedBy: { student: 'học viên ghim', driver: 'tài xế ghim', office: 'văn phòng ghim' },
      notLive: 'Vị trí trực tiếp sẽ hiện sau khi văn phòng duyệt. Bạn có thể ghim điểm hẹn ngay bây giờ.',
      closed: 'Yêu cầu này đã đóng.', noPos: 'chưa chia sẻ vị trí', seen: function (s) { return s < 60 ? 'vừa xong' : Math.round(s / 60) + ' phút trước'; },
      apart: function (m) { return m < 1000 ? 'cách ' + Math.round(m) + ' m' : 'cách ' + (m / 1000).toFixed(1) + ' km'; },
      geoDenied: 'Quyền vị trí đang bị chặn. Hãy cho phép vị trí cho trang này trong cài đặt trình duyệt.', geoNone: 'Điện thoại/trình duyệt này không chia sẻ được vị trí.',
      loadFail: 'Không tải được bản đồ. Kiểm tra kết nối internet.'
    },
    ru: {
      you: 'Вы', driver: 'Водитель', student: 'Студент', call: 'Позвонить', close: 'Закрыть', center: 'Показать всё',
      shareOn: 'Поделиться местом', shareOff: 'Остановить', sharing: 'Ваше местоположение передаётся. Не закрывайте этот экран.',
      pin: 'Отметить место встречи', pinHint: 'Нажмите на карте место встречи.', pinLabel: 'Где именно? (напр. выход 3, у Jollibee)', pinSave: 'Сохранить', pinCancel: 'Отмена', pinClear: 'Убрать отметку',
      meet: 'Место встречи', pinnedBy: { student: 'отметил студент', driver: 'отметил водитель', office: 'отметил офис' },
      notLive: 'Местоположение в реальном времени появится после одобрения офисом. Место встречи можно отметить уже сейчас.',
      closed: 'Заявка закрыта.', noPos: 'ещё не поделился местоположением', seen: function (s) { return s < 60 ? 'только что' : Math.round(s / 60) + ' мин назад'; },
      apart: function (m) { return m < 1000 ? Math.round(m) + ' м друг от друга' : (m / 1000).toFixed(1) + ' км друг от друга'; },
      geoDenied: 'Доступ к геопозиции заблокирован. Разрешите его для этого сайта в настройках браузера.', geoNone: 'Этот телефон/браузер не может передать местоположение.',
      loadFail: 'Карта не загрузилась. Проверьте подключение к интернету.'
    },
    es: {
      you: 'Tú', driver: 'Conductor', student: 'Estudiante', call: 'Llamar', close: 'Cerrar', center: 'Ver todo',
      shareOn: 'Compartir mi ubicación', shareOff: 'Dejar de compartir', sharing: 'Compartiendo tu ubicación. Mantén esta pantalla abierta.',
      pin: 'Marcar punto de encuentro', pinHint: 'Toca el mapa donde os vais a encontrar.', pinLabel: '¿Dónde exactamente? (p. ej. Salida 3, Jollibee)', pinSave: 'Guardar', pinCancel: 'Cancelar', pinClear: 'Quitar marca',
      meet: 'Punto de encuentro', pinnedBy: { student: 'marcado por el estudiante', driver: 'marcado por el conductor', office: 'marcado por la oficina' },
      notLive: 'Las ubicaciones en vivo empiezan cuando la oficina apruebe la solicitud. Ya puedes marcar el punto de encuentro.',
      closed: 'Esta solicitud está cerrada.', noPos: 'aún no ha compartido su ubicación', seen: function (s) { return s < 60 ? 'ahora mismo' : 'hace ' + Math.round(s / 60) + ' min'; },
      apart: function (m) { return m < 1000 ? 'a ' + Math.round(m) + ' m' : 'a ' + (m / 1000).toFixed(1) + ' km'; },
      geoDenied: 'El permiso de ubicación está bloqueado. Permítelo para este sitio en los ajustes del navegador.', geoNone: 'Este teléfono/navegador no puede compartir la ubicación.',
      loadFail: 'No se pudo cargar el mapa. Revisa tu conexión a internet.'
    }
  };

  var leafletPromise = null;
  function loadLeaflet() {
    if (window.L && window.L.map) return Promise.resolve(window.L);
    if (leafletPromise) return leafletPromise;
    leafletPromise = new Promise(function (resolve, reject) {
      var css = document.createElement('link');
      css.rel = 'stylesheet'; css.href = LEAFLET.css; css.integrity = LEAFLET.cssSri; css.crossOrigin = '';
      document.head.appendChild(css);
      var js = document.createElement('script');
      js.src = LEAFLET.js; js.integrity = LEAFLET.jsSri; js.crossOrigin = '';
      js.onload = function () { resolve(window.L); };
      js.onerror = function () { leafletPromise = null; reject(new Error('leaflet')); };
      document.head.appendChild(js);
    });
    return leafletPromise;
  }

  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
  function telHref(p) { return 'tel:' + String(p || '').replace(/[^\d+]/g, ''); }
  function meters(a, b) {
    var R = 6371000, r = Math.PI / 180;
    var dLat = (b.lat - a.lat) * r, dLng = (b.lng - a.lng) * r;
    var h = Math.sin(dLat / 2) * Math.sin(dLat / 2) + Math.cos(a.lat * r) * Math.cos(b.lat * r) * Math.sin(dLng / 2) * Math.sin(dLng / 2);
    return 2 * R * Math.asin(Math.sqrt(h));
  }

  function mount(el, opts) {
    var side = opts.side, other = side === 'student' ? 'driver' : 'student';
    var tx = TX[opts.lang] || TX.en;
    var shareKey = 'smeagRideShare:' + (opts.shareKey || side);
    var st = { ride: null, map: null, L: null, marks: {}, meetMark: null, tempMark: null, pinMode: false, pinAt: null, fitted: false,
      sharing: false, watchId: null, lastFix: null, timer: null, busy: false, dead: false, err: '' };

    el.innerHTML =
      '<div class="ridebox">' +
        '<div class="ridetop" id="rtTop"></div>' +
        '<div class="ridemap" id="rtMap"><div class="muted small" style="padding:14px">…</div></div>' +
        '<div class="ridepanel">' +
          '<div class="ridestatus" id="rtStatus"></div>' +
          '<div id="rtMeet"></div>' +
          '<div class="err small" id="rtErr" role="alert"></div>' +
          '<div id="rtPinForm" hidden><input class="input" id="rtPinLabel" maxlength="120" placeholder="' + esc(tx.pinLabel) + '">' +
            '<div class="row" style="margin-top:8px"><button type="button" class="btn small" id="rtPinSave">' + esc(tx.pinSave) + '</button><button type="button" class="btn ghost small" id="rtPinCancel">' + esc(tx.pinCancel) + '</button></div></div>' +
          '<div class="row ridebtns" id="rtBtns"></div>' +
        '</div>' +
      '</div>';
    var $ = function (id) { return el.querySelector('#' + id); };

    function setErr(m) { st.err = m || ''; $('rtErr').textContent = st.err; }

    function drawTop() {
      var r = st.ride; if (!r) return;
      var o = r[other] || {};
      var sub = side === 'student'
        ? [r.driver.vehicle, o.phone].filter(Boolean).join(' · ')
        : [o.phone, r.trip.date, r.trip.time, r.trip.flight, r.trip.passengers ? r.trip.passengers + ' pax' : '', r.trip.luggage != null ? r.trip.luggage + ' bags' : ''].filter(Boolean).join(' · ');
      $('rtTop').innerHTML = '<span class="ridedot" style="background:' + COLORS[other] + '"></span><div class="ridewho"><b>' + esc(tx[other]) + ': ' + esc(o.name || '') + '</b>' +
        (sub ? '<small>' + esc(sub) + '</small>' : '') + '</div>' +
        (o.phone ? '<a class="btn small" href="' + esc(telHref(o.phone)) + '">📞 ' + esc(tx.call) + '</a>' : '') +
        (opts.onClose ? '<button type="button" class="iconbtn" id="rtClose" aria-label="' + esc(tx.close) + '">✕</button>' : '');
    }

    function drawPanel() {
      var r = st.ride; if (!r) return;
      var closed = ['rejected', 'cancelled', 'done'].indexOf(r.status) >= 0;
      var lines = [];
      if (closed) lines.push(tx.closed);
      else if (!r.live) lines.push(tx.notLive);
      else {
        var op = r.positions[other], me = r.positions[side];
        lines.push('<span class="ridedot" style="background:' + COLORS[other] + '"></span>' + esc(tx[other]) + ': ' + esc(op ? tx.seen(op.agoSec) : tx.noPos) +
          (op && me ? ' · <b>' + esc(tx.apart(meters(op, me))) + '</b>' : ''));
        if (st.sharing) lines.push('<span class="ridedot" style="background:' + COLORS[side] + '"></span>' + esc(tx.sharing));
      }
      $('rtStatus').innerHTML = lines.map(function (l) { return '<div>' + (l.indexOf('<') >= 0 ? l : esc(l)) + '</div>'; }).join('');
      $('rtMeet').innerHTML = r.meet ? '<div class="note ok">📍 <b>' + esc(tx.meet) + '</b>' + (r.meet.label ? ': ' + esc(r.meet.label) : '') +
        ' <span class="small muted">(' + esc(tx.pinnedBy[r.meet.by] || '') + (r.meet.at ? ', ' + esc(r.meet.at) : '') + ')</span></div>' : '';
      $('rtPinForm').hidden = !(st.pinMode && st.pinAt);
      var btns = [];
      if (r.live && !closed) btns.push('<button type="button" class="btn small' + (st.sharing ? ' ghost' : '') + '" id="rtShare">' + esc(st.sharing ? tx.shareOff : tx.shareOn) + '</button>');
      if (!closed) btns.push(st.pinMode ? '<span class="small muted">' + esc(tx.pinHint) + '</span><button type="button" class="btn ghost small" id="rtPinCancel2">' + esc(tx.pinCancel) + '</button>'
        : '<button type="button" class="btn ghost small" id="rtPin">' + esc(tx.pin) + '</button>' + (r.meet ? '<button type="button" class="btn ghost small" id="rtPinClear">' + esc(tx.pinClear) + '</button>' : ''));
      btns.push('<button type="button" class="btn ghost small" id="rtFit">' + esc(tx.center) + '</button>');
      $('rtBtns').innerHTML = btns.join('');
    }

    function drawMap() {
      var L = st.L, map = st.map, r = st.ride; if (!L || !map || !r) return;
      ['student', 'driver'].forEach(function (who) {
        var p = r.positions[who];
        if (!p) { if (st.marks[who]) { map.removeLayer(st.marks[who]); st.marks[who] = null; } return; }
        var label = who === side ? tx.you : tx[who];
        if (!st.marks[who]) {
          st.marks[who] = L.circleMarker([p.lat, p.lng], { radius: 9, color: '#fff', weight: 3, fillColor: COLORS[who], fillOpacity: 1 })
            .bindTooltip(label, { permanent: true, direction: 'top', offset: [0, -8] }).addTo(map);
        } else st.marks[who].setLatLng([p.lat, p.lng]);
      });
      if (r.meet) {
        if (!st.meetMark) st.meetMark = L.marker([r.meet.lat, r.meet.lng], { icon: L.divIcon({ className: 'ridepin', html: '📍', iconSize: [30, 30], iconAnchor: [15, 28] }) }).addTo(map);
        else st.meetMark.setLatLng([r.meet.lat, r.meet.lng]);
        st.meetMark.unbindTooltip().bindTooltip(esc(tx.meet + (r.meet.label ? ': ' + r.meet.label : '')), { direction: 'bottom', offset: [0, 4] });
      } else if (st.meetMark) { map.removeLayer(st.meetMark); st.meetMark = null; }
      if (!st.fitted) fit();
    }

    function points() {
      var r = st.ride, pts = [];
      if (!r) return pts;
      ['student', 'driver'].forEach(function (w) { var p = r.positions[w]; if (p) pts.push([p.lat, p.lng]); });
      if (r.meet) pts.push([r.meet.lat, r.meet.lng]);
      return pts;
    }
    function fit() {
      var pts = points(); if (!st.map) return;
      if (!pts.length) return;
      st.fitted = true;
      if (pts.length === 1) st.map.setView(pts[0], 16);
      else st.map.fitBounds(pts, { padding: [40, 40], maxZoom: 17 });
    }

    function apply(res) {
      if (st.dead || !res || !res.ride) return;
      st.ride = res.ride;
      if (!st.ride.live && st.sharing) stopShare(true);
      drawTop(); drawPanel(); drawMap();
    }

    function tick(extra) {
      if (st.dead || (st.busy && !extra)) return Promise.resolve();
      var body = extra || {};
      if (!body.pos && st.sharing && st.lastFix && st.ride && st.ride.live) body.pos = st.lastFix;
      st.busy = true;
      return opts.call(body).then(function (res) { st.busy = false; if (st.err && !extra) setErr(''); apply(res); }, function (e) { st.busy = false; setErr(e.message); throw e; });
    }

    function startShare() {
      if (!navigator.geolocation) return setErr(tx.geoNone);
      st.sharing = true; lsSet(shareKey, '1');
      st.watchId = navigator.geolocation.watchPosition(function (p) {
        var first = !st.lastFix;
        st.lastFix = { lat: p.coords.latitude, lng: p.coords.longitude, acc: p.coords.accuracy };
        if (first) tick().catch(function () {});
      }, function (e) {
        setErr(e.code === 1 ? tx.geoDenied : e.message);
        if (e.code === 1) stopShare();
      }, { enableHighAccuracy: true, maximumAge: 5000, timeout: 20000 });
      drawPanel();
    }
    function stopShare(keepPref) {
      st.sharing = false;
      if (!keepPref) lsSet(shareKey, null);
      if (st.watchId != null && navigator.geolocation) navigator.geolocation.clearWatch(st.watchId);
      st.watchId = null; st.lastFix = null;
      if (st.ride) drawPanel();
    }

    function endPin() {
      st.pinMode = false; st.pinAt = null;
      if (st.tempMark && st.map) { st.map.removeLayer(st.tempMark); st.tempMark = null; }
      drawPanel();
    }

    el.addEventListener('click', function (e) {
      var b = e.target.closest('button'); if (!b) return;
      if (b.id === 'rtClose') return opts.onClose();
      if (b.id === 'rtShare') return st.sharing ? stopShare() : startShare();
      if (b.id === 'rtFit') { st.fitted = false; return fit(); }
      if (b.id === 'rtPin') { st.pinMode = true; st.pinAt = null; return drawPanel(); }
      if (b.id === 'rtPinCancel' || b.id === 'rtPinCancel2') return endPin();
      if (b.id === 'rtPinClear') { b.disabled = true; return tick({ meet: { clear: true } }).catch(function () { b.disabled = false; }); }
      if (b.id === 'rtPinSave' && st.pinAt) {
        b.disabled = true;
        return tick({ meet: { lat: st.pinAt.lat, lng: st.pinAt.lng, label: $('rtPinLabel').value } })
          .then(function () { $('rtPinLabel').value = ''; endPin(); }, function () { b.disabled = false; });
      }
    });

    function lsGet(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
    function lsSet(k, v) { try { if (v == null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch (e) { /* ignore */ } }

    // First state, then the map.
    tick().catch(function () {}).then(function () {
      if (st.dead) return;
      if (st.ride && st.ride.live && lsGet(shareKey)) startShare();
      return loadLeaflet().then(function (L) {
        if (st.dead) return;
        st.L = L;
        var box = $('rtMap'); box.innerHTML = '';
        st.map = L.map(box, { zoomControl: true }).setView(CEBU, 12);
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19, attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>' }).addTo(st.map);
        st.map.on('click', function (ev) {
          if (!st.pinMode) return;
          st.pinAt = { lat: ev.latlng.lat, lng: ev.latlng.lng };
          if (!st.tempMark) st.tempMark = L.marker(ev.latlng, { icon: L.divIcon({ className: 'ridepin temp', html: '📍', iconSize: [30, 30], iconAnchor: [15, 28] }) }).addTo(st.map);
          else st.tempMark.setLatLng(ev.latlng);
          drawPanel();
          var inp = $('rtPinLabel'); if (inp) inp.focus();
        });
        setTimeout(function () { if (st.map) { st.map.invalidateSize(); drawMap(); } }, 60);
      }, function () { $('rtMap').innerHTML = '<div class="err" style="padding:14px">' + esc(tx.loadFail) + '</div>'; });
    });
    st.timer = setInterval(function () { if (document.visibilityState === 'visible') tick().catch(function () {}); }, POLL_MS);

    return {
      destroy: function () {
        st.dead = true; clearInterval(st.timer);
        if (st.watchId != null && navigator.geolocation) navigator.geolocation.clearWatch(st.watchId);
        if (st.map) st.map.remove();
        el.innerHTML = '';
      }
    };
  }

  window.RideMap = { mount: mount, text: TX };
})();
