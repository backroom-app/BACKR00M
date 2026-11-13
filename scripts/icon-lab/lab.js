// Backroom icon lab: a padded block of balloon-warped static on dark glass, funnelling
// along curved sides into a point, drawn rotated so the point is at the bottom edge.
const S = 1024, CY = S/2;
const $ = id => document.getElementById(id);
const keys = ["grain", "ramp", "falloff", "vmix", "vreps", "sat", "black", "light", "pad", "block", "corner", "rblur", "rdark", "wedge", "curve", "flat", "bulge", "seed"];
const P = () => Object.fromEntries(keys.map(k => [k, +$(k).value]));
const STYLES = ["RGB primaries", "RGB static", "Full spectrum"];
let style = STYLES[0];

function rng(seed){ return () => { seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed);
  t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

// Apple-like continuous corner: superellipse, n = 5.
function squircle(ctx, size){
  const r = size/2; ctx.beginPath();
  for (let i = 0; i <= 360; i++){ const a = i*Math.PI/180, c = Math.cos(a), s = Math.sin(a);
    ctx[i ? "lineTo" : "moveTo"](r + r*Math.sign(c)*Math.abs(c)**0.4, r + r*Math.sign(s)*Math.abs(s)**0.4); }
  ctx.closePath();
}

/// Layout from the sliders: block from xL to x0 (half-height H), funnel from x0 to the point at x1.
function geometry(p){
  const xL = p.pad, H = S/2 - p.pad, x1 = S - p.pad, x0 = xL + (x1 - xL) * p.block/100, R = Math.min(p.corner, H);
  // Funnel half-height: full at x0, zero at the point; the power curves the sides inward like a horn.
  const half = x => x <= x0 ? H : H * Math.max(0, 1 - (x - x0)/(x1 - x0)) ** p.curve;
  return { xL, x0, x1, H, R, half };
}

/// The visible outline: rounded left corners, straight block top/bottom, curved funnel into the point.
function shapePath(g){
  const path = new Path2D(), steps = 120;
  path.moveTo(g.xL + g.R, CY - g.H);
  for (let i = 0; i <= steps; i++){ const x = g.x0 + (g.x1 - g.x0)*i/steps; path.lineTo(x, CY - g.half(x)); }
  for (let i = steps; i >= 0; i--){ const x = g.x0 + (g.x1 - g.x0)*i/steps; path.lineTo(x, CY + g.half(x)); }
  path.lineTo(g.xL + g.R, CY + g.H);
  path.arcTo(g.xL, CY + g.H, g.xL, CY + g.H - g.R, g.R);
  path.lineTo(g.xL, CY - g.H + g.R);
  path.arcTo(g.xL, CY - g.H, g.xL + g.R, CY - g.H, g.R);
  path.closePath();
  return path;
}

function hsl2rgb(h, s, l){
  s /= 100; l /= 100; const k = n => (n + h/30) % 12, a = s * Math.min(l, 1 - l);
  const f = n => 255 * (l - a * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1)));
  return [f(0), f(8), f(4)];
}
/// `v` is the cell's height in the unwarped texture, 0 at the top and 1 at the bottom.
function cellRGB(r, p, v = 0.5){
  if (r()*100 < p.black) return [0, 0, 0];
  if (style === "RGB primaries"){
    // One pure primary per cell (each cell lights a single subpixel colour). The odds shift
    // with height: red at the top, green in the middle, blue at the bottom, `vreps` times over.
    const phase = ((v * p.vreps) % 1) * 3, m = p.vmix/100;
    const band = i => Math.max(0, 1 - Math.min(Math.abs(phase - i), 3 - Math.abs(phase - i)));
    const w = [0, 1, 2].map(i => (1 - m)/3 + m*band(i)), total = w[0] + w[1] + w[2];
    let pick = r()*total, idx = 0; while (idx < 2 && pick > w[idx]){ pick -= w[idx]; idx++; }
    const c = [[255, 0, 0], [0, 255, 0], [0, 0, 255]][idx], mix = p.sat/100, gr = 85;
    return c.map(x => gr + (x - gr)*mix);
  }
  if (style === "RGB static"){
    const ch = () => r() < .5 ? 0 : 255, mix = p.sat/100, c = [ch(), ch(), ch()], gr = (c[0] + c[1] + c[2])/3;
    return c.map(v => gr + (v - gr)*mix);
  }
  return hsl2rgb(r()*360, p.sat, Math.max(0, Math.min(100, 50 + (r()*2 - 1)*p.light)));
}

/// Two warps, applied in order from screen to texture:
/// 1. Funnel: a pixel in the funnel is stretched back to the block's full height
///    (y scaled by H / half-height), so the static squeezes into the point.
/// 2. Balloon: on that straightened band (block plus funnel length), the outline is traced as
///    a radius per angle; scaled by `flat` it is the no-warp zone. Between the outlines the
///    texture follows the arc length of a rolled-off surface, so it squeezes toward the edge.
function noiseImage(p, g, step = 1){
  const b = p.bulge/100, size = Math.max(1, p.grain), k = p.flat/100;
  const bx0 = g.xL, bx1 = g.x1, cx = (bx0 + bx1)/2, H = g.H, R = g.R;
  const insideBand = (x, y) => {
    if (x < bx0 || x > bx1 || Math.abs(y - CY) > H) return false;
    if (x < bx0 + R && Math.abs(y - CY) > H - R) return Math.hypot(x - (bx0 + R), Math.abs(y - CY) - (H - R)) <= R;
    return true;
  };
  const N = 1440, rOuter = new Float32Array(N);
  for (let i = 0; i < N; i++){
    const a = i/N*2*Math.PI, dx = Math.cos(a), dy = Math.sin(a); let lo = 0, hi = S;
    for (let it = 0; it < 26; it++){ const mid = (lo + hi)/2; insideBand(cx + dx*mid, CY + dy*mid) ? lo = mid : hi = mid; }
    rOuter[i] = lo;
  }
  const height = b * H * 0.9, MAXS = 60;
  const prof = t => Math.sqrt(Math.max(0, 1 - t**4));
  const slope = (t, band) => Math.max(-MAXS, height * (-2*t**3 / Math.max(1e-6, prof(t))) / band);
  const cells = new Map();
  const cell = (c, r) => { const key = c*100003 + r; let v = cells.get(key);
    if (!v){ const rr = rng((c*73856093) ^ (r*19349663) ^ p.seed); v = cellRGB(rr, p, (r*size - (CY - H))/(2*H)); v.k = rr(); cells.set(key, v); } return v; };
  const out = document.createElement("canvas"); out.width = out.height = S;
  const ctx = out.getContext("2d"), img = ctx.createImageData(S, S), d = img.data;
  const yTop = Math.floor(CY - H), yBot = Math.ceil(CY + H);
  for (let py = yTop; py < yBot; py += step) for (let px = Math.floor(g.xL); px < Math.ceil(g.x1); px += step){
    const x = px + .5, hh = g.half(x);
    if (Math.abs(py + .5 - CY) > hh + 1) continue;            // outside the funnel (the path clips the rest)
    const y = CY + (py + .5 - CY) * H / Math.max(hh, 0.5);    // 1. funnel
    const vx = x - cx, vy = y - CY, r = Math.hypot(vx, vy), dx = r ? vx/r : 0, dy = r ? vy/r : 0;
    const ang = Math.atan2(vy, vx), ro = rOuter[Math.round((ang < 0 ? ang + 2*Math.PI : ang)/(2*Math.PI)*N) % N], ri = ro*k;
    let tx = x, ty = y;
    if (r > ri && ro > ri){                                    // 2. balloon
      const band = ro - ri, t = Math.min(1, (r - ri)/band); let arc = 0;
      for (let s = 0; s < 14; s++){ const sl = slope((s + .5)/14*t, band); arc += Math.sqrt(1 + sl*sl); }
      const texR = ri + band*arc*t/14; tx = cx + dx*texR; ty = CY + dy*texR;
    }
    // Blacker the further the pixel is from the point: each cell has a fixed random `k`, so the
    // cut-off dithers cell by cell; `falloff` > 1 keeps the tip clean longer, < 1 darkens sooner.
    const dist = Math.min(1, Math.hypot(x - g.x1, py + .5 - CY)/(g.x1 - g.xL));
    const c = cell(Math.floor(tx/size), Math.floor(ty/size)), dark = c.k < p.ramp/100 * dist**p.falloff;
    const rgb = dark ? [0, 0, 0] : c;
    // `step` > 1 is the drag preview: one sample fills a step x step block.
    for (let yy = py; yy < Math.min(py + step, S); yy++) for (let xx = px; xx < Math.min(px + step, S); xx++){
      const o = (yy*S + xx)*4; d[o] = rgb[0]; d[o + 1] = rgb[1]; d[o + 2] = rgb[2]; d[o + 3] = 255; }
  }
  ctx.putImageData(img, 0, 0);
  return out;
}

/// Dark Big Sur glass: top-to-bottom gradient with a soft top-left highlight.
function glass(ctx){
  const gr = ctx.createLinearGradient(0, 0, 0, S); gr.addColorStop(0, "#202026"); gr.addColorStop(1, "#060608");
  ctx.fillStyle = gr; ctx.fillRect(0, 0, S, S);
  const sheen = ctx.createRadialGradient(S*.25, S*.1, 0, S*.25, S*.1, S*.7);
  sheen.addColorStop(0, "rgba(255,255,255,.10)"); sheen.addColorStop(1, "rgba(255,255,255,0)");
  ctx.fillStyle = sheen; ctx.fillRect(0, 0, S, S);
}

/// The noise layer on its own (transparent around it): warped static, plus a thin rim in the
/// preview. The Icon Composer export leaves the rim out; Liquid Glass draws its own edge.
// Everything is laid out pointing right, then drawn rotated 90° clockwise: wide end on top, tip down.
const rotated = ctx => { ctx.save(); ctx.translate(S/2, S/2); ctx.rotate(Math.PI/2); ctx.translate(-S/2, -S/2); };

/// One piece of the noise, cut where the block ends: "block" (top rectangle, the mailbox opening)
/// or "funnel". Each is its own glass layer in Icon Composer, so iOS draws a glass edge on each and
/// along the seam. The glass rim only reads over dark pixels, so the pieces are shaded: the block
/// darkens from its top edge down (`rblur` deep, following the rounded corners, plus `rdark`
/// overall) so it looks recessed; the funnel gets a thin blurred black border (`wedge`).
function piece(img, g, path, part, p){
  const region = ctx => { ctx.clip(path); ctx.beginPath();
    part === "block" ? ctx.rect(0, 0, g.x0, S) : ctx.rect(g.x0, 0, S - g.x0, S); ctx.clip(); };
  const c = document.createElement("canvas"); c.width = c.height = S; const x = c.getContext("2d");
  x.save(); region(x); x.drawImage(img, 0, 0); x.restore();
  if (part === "block"){
    // Unrotated, the icon's top is the left edge: per row, find where the shape starts and fade
    // from black there to clear `rblur` px in (smoothstep), then darken everything by `rdark`.
    const im = x.getImageData(0, 0, S, S), d = im.data, keep = 1 - p.rdark/100;
    for (let y = 0; y < S; y++){
      let x0 = -1; for (let i = 0; i < S; i++) if (d[(y*S + i)*4 + 3]){ x0 = i; break; }
      if (x0 < 0) continue;
      for (let i = x0; i < S; i++){
        const o = (y*S + i)*4; if (!d[o + 3]) break;
        const t = p.rblur ? Math.min(1, (i - x0)/p.rblur) : 1, f = keep * t*t*(3 - 2*t);
        d[o] *= f; d[o + 1] *= f; d[o + 2] *= f;
      }
    }
    x.putImageData(im, 0, 0);
    return c;
  }
  const blur = p.wedge;
  x.globalCompositeOperation = "source-atop";
  if (blur){
    const o = document.createElement("canvas"); o.width = o.height = S; const y = o.getContext("2d");
    y.fillRect(0, 0, S, S); y.save(); region(y); y.clearRect(0, 0, S, S); y.restore();  // black outside the piece
    x.filter = `blur(${blur}px)`; x.drawImage(o, 0, 0); x.drawImage(o, 0, 0); x.filter = "none";
  }
  return c;
}

/// The noise as drawn in the icon (both pieces, or one for the Icon Composer layers).
function noiseLayer(ctx, p, rim = true, step = 1, part = "all"){
  const g = geometry(p), path = shapePath(g), img = noiseImage(p, g, step);
  rotated(ctx);
  for (const pt of part === "all" ? ["block", "funnel"] : [part]) ctx.drawImage(piece(img, g, path, pt, p), 0, 0);
  if (rim){ ctx.strokeStyle = "rgba(255,255,255,.3)"; ctx.lineWidth = 3; ctx.stroke(path); }
  ctx.restore();
}

const canvas = paint => { const c = document.createElement("canvas"); c.width = c.height = S; paint(c.getContext("2d")); return c; };
let art;
function masked(size){
  const c = document.createElement("canvas"); c.width = c.height = size; const x = c.getContext("2d");
  squircle(x, size); x.clip(); x.drawImage(art, 0, 0, size, size); return c;
}

function draw(step = 1){
  const p = P();
  for (const k of keys) $(k).nextElementSibling.textContent = $(k).value;
  art = canvas(ctx => { glass(ctx); noiseLayer(ctx, p, true, step); });
  const big = $("big").getContext("2d"); big.clearRect(0, 0, S, S);
  big.save(); squircle(big, S); big.clip(); big.drawImage(art, 0, 0); big.restore();
  const px = Math.round(60*(devicePixelRatio || 1)), small = $("small");
  small.width = small.height = px; small.getContext("2d").drawImage(masked(px), 0, 0);
}

const save = (name, c) => { const a = document.createElement("a"); a.download = name; a.href = c.toDataURL("image/png"); a.click(); };
// Hands both layers to the local receiver (port 8766) for the next phone build.
$("send").onclick = async () => {
  const p = P(), send = async (name, c) => {
    const blob = await new Promise(r => c.toBlob(r, "image/png"));
    return (await fetch(`http://127.0.0.1:8766/${name}`, { method: "POST", body: blob })).text();
  };
  try { $("status").textContent = [await send("background.png", canvas(glass)), await send("block.png", canvas(ctx => noiseLayer(ctx, p, false, 1, "block"))), await send("funnel.png", canvas(ctx => noiseLayer(ctx, p, false, 1, "funnel")))].join(", "); }
  catch { $("status").textContent = "receiver not running"; }
};
$("style").onclick = () => { style = STYLES[(STYLES.indexOf(style) + 1) % STYLES.length]; $("style").textContent = style; draw(); };
// While dragging: one coarse frame per display frame, dropping stale ones. On release: full res.
let frame = 0;
for (const k of keys){
  $(k).addEventListener("input", () => { frame ||= requestAnimationFrame(() => { frame = 0; draw(2); }); });
  // Drop any preview still queued, or it would land after (and replace) the full-res draw.
  $(k).addEventListener("change", () => { cancelAnimationFrame(frame); frame = 0; draw(); });
}
$("export").onclick = () => save("backroom-1024.png", art);
// Icon Composer: background, then one glass group holding the funnel and block noise layers. Transparent so it can add its own glass.
$("layers").onclick = () => {
  const p = P();
  save("backroom-1-glass.png", canvas(glass));
  setTimeout(() => save("backroom-2-funnel.png", canvas(ctx => noiseLayer(ctx, p, false, 1, "funnel"))), 300);
  setTimeout(() => save("backroom-3-block.png", canvas(ctx => noiseLayer(ctx, p, false, 1, "block"))), 600);
};
draw();
