// Shared notes for the UI Library and UI Lab pages.
// Each item gets a verdict, pins dropped on the exact part you mean, and a free note.
// Saves on this device at once, and to the artifact's database (which Claude reads) when it is there.
window.UINotes = function (cfg) {
  const VERD = [['keep', 'Keep it'], ['part', 'Take a part'], ['no', 'Not this']];
  const page = cfg.page, items = cfg.items, byId = Object.fromEntries(items.map(i => [i.id, i]));
  const LS = 'uinotes-' + page;
  let state = {}, db = null, timers = {}, chain = {};
  try { state = JSON.parse(localStorage.getItem(LS) || '{}') } catch (e) {}
  const st = id => state[id] || (state[id] = { verdict: '', note: '', pins: [], updated: 0 });

  const css = document.createElement('style');
  css.textContent = `
.nt{margin-top:8px;display:grid;gap:6px}
.nt .vd{display:flex;gap:4px}
.nt .vd[hidden]{display:none}
.nt .vd button,.nt .pinb{flex:1;min-height:34px;border:0;border-radius:99px;background:#2c2c2e;color:#fff;font:inherit;font-size:12.5px;font-weight:600;cursor:pointer;padding:0 6px;white-space:nowrap}
.nt .vd button[aria-pressed=true]{background:#fff;color:#000}
.nt .vd button[data-v=no][aria-pressed=true]{background:#5a5a5e;color:#fff}
.nt .pinb{flex:none;width:100%;background:none;box-shadow:inset 0 0 0 1px #3a3a3c;color:#c8c8cc}
.nt .pinb[aria-pressed=true]{background:#fff;color:#000;box-shadow:none}
.nt textarea,.nt input{width:100%;background:#151517;border:1px solid #2a2a2b;border-radius:10px;color:#fff;font:inherit;font-size:16px;padding:8px 10px;line-height:1.35}
.nt textarea{min-height:58px;resize:vertical}
.nt textarea::placeholder,.nt input::placeholder{color:#6c6c72}
.nt ol{list-style:none;margin:0;padding:0;display:grid;gap:4px}
.nt li{display:flex;gap:6px;align-items:center}
.nt li button{flex:none;width:30px;height:30px;border:0;border-radius:50%;background:#2c2c2e;color:#aaa;cursor:pointer;font-size:14px}
.pn{flex:none;width:22px;height:22px;border-radius:50%;background:#ffd60a;color:#000;font-size:12px;font-weight:800;display:grid;place-items:center}
.pl{position:absolute;inset:0;z-index:60;pointer-events:none}
.pinning .pl{pointer-events:auto;cursor:crosshair;background:rgba(255,214,10,.06);box-shadow:inset 0 0 0 2px #ffd60a}
.pl .pn{position:absolute;margin:-11px 0 0 -11px;box-shadow:0 0 0 2px #000,0 2px 8px rgba(0,0,0,.6)}
.verd-no .vphone{opacity:.45}
.verd-keep{border-color:#fff!important;box-shadow:0 0 0 1px #fff}
.verd-part{border-color:#ffd60a!important;box-shadow:0 0 0 1px #ffd60a}`;
  document.head.appendChild(css);

  function mount(id) {
    const s = st(id), slot = cfg.slot(id), area = cfg.area(id);
    slot.innerHTML = `<div class="nt"><div class="vd" role="group" aria-label="Verdict"${cfg.noVerdict ? ' hidden' : ''}>${VERD.map(([v, l]) => `<button type="button" data-v="${v}" aria-pressed="false">${l}</button>`).join('')}</div>
<button type="button" class="pinb" aria-pressed="false">Point at a part</button><ol></ol>
<textarea rows="2" placeholder="What to keep, what to drop, or the one thing that would fit the app as it looks now"></textarea></div>`;
    area.classList.add('vphone');
    if (getComputedStyle(area).position === 'static') area.style.position = 'relative';
    const pl = document.createElement('div'); pl.className = 'pl'; area.appendChild(pl);
    const card = cfg.card(id), vd = slot.querySelector('.vd'), pb = slot.querySelector('.pinb'), ol = slot.querySelector('ol'), ta = slot.querySelector('textarea');
    ta.value = s.note;
    const paint = () => {
      for (const b of vd.children) b.setAttribute('aria-pressed', b.dataset.v === s.verdict);
      card.classList.remove('verd-keep', 'verd-part', 'verd-no'); if (s.verdict) card.classList.add('verd-' + s.verdict);
      pl.innerHTML = s.pins.map((p, i) => `<span class="pn" style="left:${+p.x}%;top:${+p.y}%">${i + 1}</span>`).join('');
      ol.innerHTML = s.pins.map((p, i) => `<li><span class="pn">${i + 1}</span><input data-i="${i}" placeholder="What about this part?"><button type="button" data-i="${i}" aria-label="Remove pin ${i + 1}">✕</button></li>`).join('');
      ol.querySelectorAll('input').forEach(inp => inp.value = s.pins[+inp.dataset.i].t || '');
    };
    vd.addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; s.verdict = s.verdict === b.dataset.v ? '' : b.dataset.v; paint(); save(id) });
    pb.addEventListener('click', () => { const on = !area.classList.contains('pinning'); area.classList.toggle('pinning', on); pb.setAttribute('aria-pressed', on); pb.textContent = on ? 'Tap the part on the phone' : 'Point at a part' });
    pl.addEventListener('click', e => {
      const r = area.getBoundingClientRect();
      s.pins.push({ x: Math.round((e.clientX - r.left) / r.width * 1000) / 10, y: Math.round((e.clientY - r.top) / r.height * 1000) / 10, t: '' });
      area.classList.remove('pinning'); pb.setAttribute('aria-pressed', false); pb.textContent = 'Point at a part';
      paint(); save(id); const ins = ol.querySelectorAll('input'); ins[ins.length - 1].focus();
    });
    ol.addEventListener('input', e => { const i = e.target.dataset.i; if (i == null) return; s.pins[+i].t = e.target.value; save(id) });
    ol.addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; s.pins.splice(+b.dataset.i, 1); paint(); save(id) });
    ta.addEventListener('input', () => { s.note = ta.value; save(id) });
    cfg._paint = cfg._paint || {}; cfg._paint[id] = () => { ta.value = s.note; paint() };
    paint();
  }

  const out = cfg.out, cp = cfg.copy, status = cfg.status;
  const said = s => !!(s.verdict || s.note.trim() || s.pins.length);
  const VL = Object.fromEntries(VERD);
  function text() {
    return cfg.title + ' notes:\n' + items.filter(i => said(st(i.id))).map(i => {
      const s = st(i.id), bits = [];
      if (s.verdict) bits.push(VL[s.verdict]);
      if (s.note.trim()) bits.push('Note: ' + s.note.trim());
      s.pins.forEach((p, k) => bits.push(`Pin ${k + 1} (${Math.round(p.x)}% across, ${Math.round(p.y)}% down): ${p.t.trim() || 'no words'}`));
      return '- ' + i.name + ': ' + bits.join('. ');
    }).join('\n');
  }
  function summary() {
    const n = items.filter(i => said(st(i.id))).length;
    out.textContent = n ? `Notes on ${n} of ${items.length}.` : 'No notes yet.';
    cp.disabled = !n; cp.textContent = 'Copy notes';
  }
  function save(id) {
    const s = st(id); s.updated = Date.now();
    try { localStorage.setItem(LS, JSON.stringify(state)) } catch (e) {}
    summary();
    if (!db) return;
    clearTimeout(timers[id]);
    status.textContent = 'Saving…';
    timers[id] = setTimeout(() => {
      const body = { page, item: id, name: byId[id].name, verdict: s.verdict, note: s.note, pins: s.pins.map(p => ({ x: p.x, y: p.y, t: p.t })), updated: s.updated };
      chain[id] = (chain[id] || Promise.resolve()).then(() => db.doc(`notes/${page}--${id}`).set(body))
        .then(() => { status.textContent = 'Saved. Claude can read these.' })
        .catch(() => { status.textContent = 'Saved on this device only. Copy notes to send them.' });
    }, 800);
  }
  cp.addEventListener('click', async () => { try { await navigator.clipboard.writeText(text()); cp.textContent = 'Copied' } catch (e) { cp.textContent = 'Copy failed' } });

  items.forEach(i => mount(i.id));
  summary();
  status.textContent = 'Saved on this device.';
  if (window.claude && claude.use) {
    claude.use('db').then(async d => {
      if (!d) return;
      db = d;
      try {
        const snap = await db.collection('notes').where('page', '==', page).get();
        for (const doc of snap.docs) {
          const v = doc.data(), id = v.item;
          if (!byId[id] || !(v.updated > st(id).updated)) continue;
          Object.assign(st(id), { verdict: v.verdict || '', note: v.note || '', pins: Array.isArray(v.pins) ? v.pins.map(p => ({ x: +p.x || 0, y: +p.y || 0, t: String(p.t || '') })) : [], updated: v.updated });
          if (cfg._paint[id]) { cfg._paint[id]() }
        }
        try { localStorage.setItem(LS, JSON.stringify(state)) } catch (e) {}
        summary();
        status.textContent = 'Notes save where Claude can read them.';
      } catch (e) { status.textContent = 'Saved on this device only. Copy notes to send them.' }
    });
  }
};
