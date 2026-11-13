// Backroom icon lab: the song's spectrogram (or static), balloon-warped, fanning out off the bottom
// edge, frosted more and more toward the bottom; a glass whole note on top; dark glass behind.
const S = 1024, CY = S/2;
const $ = id => document.getElementById(id);
const keys = ["grain", "ramp", "vmix", "vreps", "sat", "black", "light", "pad", "fanlen", "frost", "note", "liftfrom", "liftto", "liftedge", "liftwidth", "lifttaper", "lift", "flat", "bulge", "seed"];
const P = () => Object.fromEntries(keys.map(k => [k, +$(k).value]));
const STYLES = ["RGB primaries", "Song", "Spectrogram", "RGB static", "Full spectrum"];
let style = "Song";

// "Song": the real spectrogram of the intro of "Backroom" (45 s from 0:04, just after the 808 comes in
// at 0:03.5; before that the bottom of the spectrogram is empty), 1.5x the icon's resolution, made with
//   ffmpeg -ss 4 -t 45 -i BackRoom.mp3 -lavfi "showspectrumpic=s=1536x1536:legend=0:color=magma:scale=log:fscale=log:mode=combined:drange=45" spectrogram.png
// High frequencies on top (mostly black), bass at the bottom (bright), time left to right.
// "Lift": the same clip with drange=90 (spectrogram-lift.png), so quieter sounds show; blended in
// by height to keep the warp visible where the high frequencies go sparse (see `liftAt`).
let song = null, lift = null;
const loadImage = (src, done) => { const im = new Image(); im.onload = () => { const c = document.createElement("canvas"); c.width = im.width; c.height = im.height;
    const x = c.getContext("2d"); x.drawImage(im, 0, 0); done({ w: im.width, h: im.height, d: x.getImageData(0, 0, im.width, im.height).data });
    if (style === "Song") draw(); };
  im.src = src; };
loadImage("spectrogram.png", s => song = s);
loadImage("spectrogram-lift.png", s => lift = s);
// RGB primaries: each cell lights a single subpixel colour. Spectrogram: the hot end of a heat
// scale (purple, magenta, red, orange, yellow), which sits on black like a real spectrogram.
const PALETTES = {
  "RGB primaries": [[255, 0, 0], [0, 255, 0], [0, 0, 255]],
  "Spectrogram": [[110, 0, 200], [225, 0, 130], [255, 30, 0], [255, 140, 0], [255, 235, 0]],
};

function rng(seed){ return () => { seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed);
  t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

// Apple-like continuous corner: superellipse, n = 5.
function squircle(ctx, size){
  const r = size/2; ctx.beginPath();
  for (let i = 0; i <= 360; i++){ const a = i*Math.PI/180, c = Math.cos(a), s = Math.sin(a);
    ctx[i ? "lineTo" : "moveTo"](r + r*Math.sign(c)*Math.abs(c)**0.4, r + r*Math.sign(s)*Math.abs(s)**0.4); }
  ctx.closePath();
}

/// Layout, laid out pointing right (drawn rotated 90° clockwise): the noise runs from xL (the
/// icon's top, padded) to x1 = S (off the bottom edge), half-height H, corner radius R.
/// Bottom fan: over the last `fanlen`% of the length the sides flare out on a curve, to
/// 1 + bulge times the half-height at the bottom edge.
function geometry(p){
  const xL = p.pad, x1 = S, H = S/2 - p.pad, L = Math.max(1, (x1 - xL)*p.fanlen/100), x0 = x1 - L;
  const spread = x => { const f = Math.min(1, Math.max(0, (x - x0)/L)); return 1 + p.bulge/100*f*f; };
  return { xL, x0, x1, H, R: Math.min(0.16*S, H), spread, half: x => H*spread(x) };
}

// Superellipse corner (like the icon mask) from angle a0 through a quarter turn.
const corner = (path, R, cx, cy, a0) => { for (let i = 0; i <= 30; i++){ const a = a0 + Math.PI/2*i/30, c = Math.cos(a), s = Math.sin(a);
  path.lineTo(cx + R*Math.sign(c)*Math.abs(c)**0.4, cy + R*Math.sign(s)*Math.abs(s)**0.4); } };

/// The noise outline: squircle corners at the top, sides flaring with the fan, open off the bottom.
function shapePath(g){
  const path = new Path2D();
  corner(path, g.R, g.xL + g.R, CY + g.H - g.R, Math.PI/2);
  corner(path, g.R, g.xL + g.R, CY - g.H + g.R, Math.PI);
  for (let x = g.xL + g.R; x < g.x1; x += 4) path.lineTo(x, CY - g.half(x));
  path.lineTo(g.x1, CY - g.half(g.x1)); path.lineTo(g.x1, CY + g.half(g.x1));
  for (let x = g.x1 - 4; x >= g.xL + g.R; x -= 4) path.lineTo(x, CY + g.half(x));
  path.closePath();
  return path;
}

function hsl2rgb(h, s, l){
  s /= 100; l /= 100; const k = n => (n + h/30) % 12, a = s * Math.min(l, 1 - l);
  const f = n => 255 * (l - a * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1)));
  return [f(0), f(8), f(4)];
}
/// `v` is the cell's height in the unwarped texture, 0 at the top and 1 at the bottom;
/// `u` its position along the shape, 0 at the top and 1 at the bottom edge.
function cellRGB(r, p, v = 0.5, u = 1){
  // Noise thickens downward: at the top `ramp`% more of the cells are black.
  if (r()*100 < p.black + (100 - p.black) * p.ramp/100 * (1 - u)) return [0, 0, 0];
  if (style in PALETTES){
    // One solid palette colour per cell (no blending). The odds shift with height through the
    // palette in order, `vreps` times over; `vmix` is how strongly the bands win over random.
    const pal = PALETTES[style], n = pal.length, phase = ((v * p.vreps) % 1) * n, m = p.vmix/100;
    const band = i => Math.max(0, 1 - Math.min(Math.abs(phase - i), n - Math.abs(phase - i)));
    const w = pal.map((_, i) => (1 - m)/n + m*band(i)), total = w.reduce((a, b) => a + b);
    let pick = r()*total, idx = 0; while (idx < n - 1 && pick > w[idx]){ pick -= w[idx]; idx++; }
    const mix = p.sat/100, gr = 85;
    return pal[idx].map(x => gr + (x - gr)*mix);
  }
  if (style === "RGB static"){
    const ch = () => r() < .5 ? 0 : 255, mix = p.sat/100, c = [ch(), ch(), ch()], gr = (c[0] + c[1] + c[2])/3;
    return c.map(v => gr + (v - gr)*mix);
  }
  return hsl2rgb(r()*360, p.sat, Math.max(0, Math.min(100, 50 + (r()*2 - 1)*p.light)));
}

/// The spectrogram pixel at texture point (tx, ty), placed so it reads upright once the layout
/// is rotated clockwise: screen x = S - ty, screen y = tx.
function songAt(tx, ty, g, f = 0){
  const ix = Math.min(song.w - 1, Math.max(0, Math.floor((CY + g.H - ty)/(2*g.H)*song.w)));
  const iy = Math.min(song.h - 1, Math.max(0, Math.floor((tx - g.xL)/(g.x1 - g.xL)*song.h)));
  const o = (iy*song.w + ix)*4, a = song.d, b = f && lift ? lift.d : a;
  return [0, 1, 2].map(c => a[o + c] + (b[o + c] - a[o + c])*f);
}

/// How much of the lifted (lower-threshold) spectrogram to use at screen height Y: none below
/// `liftfrom`% of the icon (where the warp still shows on its own), rising smoothly to `lift`% at
/// `liftto`% (where the warp stops; 50 = the whole note's middle). Above that it carries on only
/// along the left and right edges, `liftedge`% of the icon further: two bands hugging the sides,
/// `liftwidth`% of the half-width wide (the warped edge zone) at the line and ending at the wall at the
/// top. Their inner edge is a superellipse quarter; `lifttaper` 0..1 maps evenly (log scale) to its
/// exponent 0.03..1: 0 = an L hugging the line then the wall (90°), 1 = straight; the middle
/// fades out over 16 px, so only the bands rise above the line. `e` is the pixel's distance in from the side, `half` the row's half-width; the bands'
/// inner edge is softened by half their width.
function liftAt(Y, e, half, p){
  const ya = S*p.liftfrom/100, yb = Math.min(ya, S*p.liftto/100), yc = yb - S*p.liftedge/100;
  const ss = t => { t = Math.min(1, Math.max(0, t)); return t*t*(3 - 2*t); };
  const t = Math.min(1, Math.max(0, (Y - yc)/Math.max(1, yb - yc))), a = 0.03**(1 - p.lifttaper), w = half*p.liftwidth/100*Math.max(0, 1 - (1 - t)**a)**(1/a);
  const f = Y >= yb ? ss((ya - Y)/Math.max(1, ya - yb)) : Math.max(t > 0 ? 1 - ss((e - w)/(1 + w/2)) : 0, 1 - ss((yb - Y)/16));
  return f*p.lift/100;
}

// Texture point (tx, ty) each unrotated pixel sampled on the last full-res draw; NaN = none.
const warpMap = new Float32Array(S*S*2);

/// Reverse the warp: take the finished noise exactly as the icon shows it (rotated, clipped to the
/// shape and to the icon's squircle mask) and put every visible pixel back where it came from in
/// the texture. Holes are what the icon lost. Shows the result and the share recovered.
function unwarp(p){
  const g = geometry(p), T = 512, out = $("unwarp"), x = out.getContext("2d");
  const shown = noiseCanvas(p).getContext("2d").getImageData(0, 0, S, S).data;
  if (p.frost) frost(shown, p, true);   // un-frost: replay the swaps backwards
  const rec = x.createImageData(T, T), d = rec.data; let filled = 0;
  for (let Y = 0; Y < S; Y++) for (let X = 0; X < S; X++){
    const o = (Y*S + X)*4, u = (X + .5)/(S/2) - 1, v = (Y + .5)/(S/2) - 1;
    if (shown[o + 3] < 255 || Math.abs(u)**5 + Math.abs(v)**5 > 1) continue;   // not visible in the icon
    const px = Y, py = S - 1 - X, tx = warpMap[(py*S + px)*2], ty = warpMap[(py*S + px)*2 + 1];  // undo the rotation
    if (Number.isNaN(tx)) continue;
    const ix = Math.floor((CY + g.H - ty)/(2*g.H)*T), iy = Math.floor((tx - g.xL)/(g.x1 - g.xL)*T);
    if (ix < 0 || iy < 0 || ix >= T || iy >= T) continue;
    const q = (iy*T + ix)*4; if (!d[q + 3]) filled++;
    d[q] = shown[o]; d[q + 1] = shown[o + 1]; d[q + 2] = shown[o + 2]; d[q + 3] = 255;
  }
  out.width = out.height = T; x.putImageData(rec, 0, 0);
  $("unwarpinfo").textContent = `unwarped: ${(100*filled/(T*T)).toFixed(1)}% of the texture recovered at ${T}px`;
}

/// Balloon warp: the block outline is traced as a radius per angle; scaled by `flat` it is the no-warp zone. Between the outlines the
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
    if (!v){ v = cellRGB(rng((c*73856093) ^ (r*19349663) ^ p.seed), p, (r*size - (CY - H))/(2*H), Math.min(1, Math.max(0, (c*size - g.xL)/(g.x1 - g.xL)))); cells.set(key, v); } return v; };
  const out = document.createElement("canvas"); out.width = out.height = S;
  const ctx = out.getContext("2d"), img = ctx.createImageData(S, S), d = img.data;
  const yTop = 0, yBot = S;
  if (step === 1) warpMap.fill(NaN);
  for (let py = yTop; py < yBot; py += step) for (let px = Math.floor(g.xL); px < Math.ceil(g.x1); px += step){
    const x = px + .5;
    if (Math.abs(py + .5 - CY) > g.half(x) + 1) continue;        // outside the flared sides
    const y = CY + (py + .5 - CY)/g.spread(x);                   // undo the fan, then the balloon
    const vx = x - cx, vy = y - CY, r = Math.hypot(vx, vy), dx = r ? vx/r : 0, dy = r ? vy/r : 0;
    const ang = Math.atan2(vy, vx), ro = rOuter[Math.round((ang < 0 ? ang + 2*Math.PI : ang)/(2*Math.PI)*N) % N], ri = ro*k;
    let tx = x, ty = y;
    if (r > ri && ro > ri){
      const band = ro - ri, t = Math.min(1, (r - ri)/band); let arc = 0;
      for (let s = 0; s < 14; s++){ const sl = slope((s + .5)/14*t, band); arc += Math.sqrt(1 + sl*sl); }
      // The roll-off fades out toward the bottom edge (`w`, over the last half-height of the sides).
      const hx = cx + dx*ro, w = Math.min(1, Math.max(0, (hx - (bx1 - H/2))/(H/2)));
      const texR = r + (ri + band*arc*t/14 - r)*(1 - w); tx = cx + dx*texR; ty = CY + dy*texR;
    }
    if (step === 1){ warpMap[(py*S + px)*2] = tx; warpMap[(py*S + px)*2 + 1] = ty; }
    const rgb = style === "Song" && song ? songAt(tx, ty, g, liftAt(px + .5, g.half(x) - Math.abs(py + .5 - CY), g.half(x), p)) : cell(Math.floor(tx/size), Math.floor(ty/size));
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

const rotated = ctx => { ctx.save(); ctx.translate(S/2, S/2); ctx.rotate(Math.PI/2); ctx.translate(-S/2, -S/2); };

/// Frosted glass that can be undone: real frost scatters light rather than averaging it, so this
/// scatters pixels. Each pixel of the noise swaps with a seeded random neighbour up to `frost`
/// px away, the reach growing (squared) from nothing at the top to full at the bottom edge. Swaps only
/// move pixels, never mix them, so replaying them backwards (`inverse`) restores every pixel.
function frost(d, p, inverse = false){
  const g = geometry(p), top = g.xL, span = g.x1 - g.xL, idx = [];   // screen y = unrotated x
  for (let i = 0; i < S*S; i++) if (d[i*4 + 3] === 255) idx.push(i);
  if (inverse) idx.reverse();
  for (const i of idx){
    const Y = Math.floor(i/S), t = Math.min(1, Math.max(0, (Y - top)/span)), reach = Math.round(p.frost*t*t);
    if (!reach) continue;
    const r = rng((i*2654435761) ^ (p.seed*40503)), dx = Math.round((r()*2 - 1)*reach), dy = Math.round((r()*2 - 1)*reach);
    const X = i % S + dx, Y2 = Y + dy; if (X < 0 || X >= S || Y2 < 0 || Y2 >= S) continue;
    const j = Y2*S + X; if (d[j*4 + 3] !== 255) continue;                 // partners stay inside the shape
    for (let c = 0; c < 3; c++){ const v = d[i*4 + c]; d[i*4 + c] = d[j*4 + c]; d[j*4 + c] = v; }
  }
}

/// The noise layer on its own (transparent around it): warped, clipped, frosted. The preview adds
/// a thin rim; the Icon Composer export leaves it out, Liquid Glass draws its own edge.
function noiseCanvas(p, step = 1){
  const g = geometry(p), path = shapePath(g), img = noiseImage(p, g, step);
  const c = canvas(x => { rotated(x); x.clip(path); x.drawImage(img, 0, 0); x.restore(); });
  if (p.frost && step === 1){ const cx = c.getContext("2d"), im = cx.getImageData(0, 0, S, S); frost(im.data, p); cx.putImageData(im, 0, 0); }
  return c;
}
function noiseLayer(ctx, p, rim = true, step = 1){
  ctx.drawImage(noiseCanvas(p, step), 0, 0);
  if (rim){ rotated(ctx); ctx.strokeStyle = "rgba(255,255,255,.3)"; ctx.lineWidth = 3; ctx.stroke(shapePath(geometry(p))); ctx.restore(); }
}

/// A whole note: an oval with a tilted oval hole, `note`% of the icon wide, centred. Its own glass
/// layer on top.
function noteLayer(ctx, p, preview = true){
  const k = S*p.note/100;
  ctx.save(); ctx.fillStyle = preview ? "rgba(255,255,255,.9)" : "#fff"; ctx.beginPath();
  ctx.ellipse(S/2, S/2, 0.5*k, 0.33*k, 0, 0, 2*Math.PI);
  ctx.moveTo(S/2 + 0.2*k, S/2); ctx.ellipse(S/2, S/2, 0.2*k, 0.3*k, -0.9, 0, 2*Math.PI);
  ctx.fill("evenodd"); ctx.restore();
}

// The same note as noteLayer, as vector paths so Icon Composer renders the glass on the true shape.
function noteSVG(p){
  const k = S*p.note/100, c = S/2, f = n => +n.toFixed(3);
  // Full ellipse as two half arcs from (c±dx, c±dy); `deg` is the arc's own rotation, so the hole tilts like ctx.ellipse(-0.9).
  const ring = (rx, ry, rad) => { const dx = rx*Math.cos(rad), dy = rx*Math.sin(rad), deg = f(rad*180/Math.PI);
    return `M${f(c+dx)} ${f(c+dy)}A${f(rx)} ${f(ry)} ${deg} 1 0 ${f(c-dx)} ${f(c-dy)}A${f(rx)} ${f(ry)} ${deg} 1 0 ${f(c+dx)} ${f(c+dy)}Z`; };
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${S}" height="${S}" viewBox="0 0 ${S} ${S}">`
    + `<path fill="#fff" fill-rule="evenodd" d="${ring(0.5*k, 0.33*k, 0)}${ring(0.2*k, 0.3*k, -0.9)}"/></svg>`;
}

// Exported noise has the note's ring cut out, so the glass note sits over the plain fill, not the spectrogram.
function noiseLayerOut(p){
  const c = noiseCanvas(p), x = c.getContext("2d");
  x.globalCompositeOperation = "destination-out"; noteLayer(x, p, false);
  return c;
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
  art = canvas(ctx => { glass(ctx); noiseLayer(ctx, p, true, step); noteLayer(ctx, p); });
  const big = $("big").getContext("2d"); big.clearRect(0, 0, S, S);
  big.save(); squircle(big, S); big.clip(); big.drawImage(art, 0, 0); big.restore();
  const px = Math.round(60*(devicePixelRatio || 1)), small = $("small");
  small.width = small.height = px; small.getContext("2d").drawImage(masked(px), 0, 0);
  if (step === 1) unwarp(p);
}

const save = (name, c) => { const a = document.createElement("a"); a.download = name; a.href = c.toDataURL("image/png"); a.click(); };
// Hands the noise PNG and note SVG to the local receiver (port 8766) for the next phone build.
$("send").onclick = async () => {
  const p = P(), send = async (name, c) => {
    const blob = typeof c === "string" ? new Blob([c], { type: "image/svg+xml" }) : await new Promise(r => c.toBlob(r, "image/png"));
    return (await fetch(`http://127.0.0.1:8766/${name}`, { method: "POST", body: blob })).text();
  };
  try { $("status").textContent = [await send("noise.png", noiseLayerOut(p)), await send("note.svg", noteSVG(p))].join(", "); }
  catch { $("status").textContent = "receiver not running"; }
};
$("style").onclick = () => { style = STYLES[(STYLES.indexOf(style) + 1) % STYLES.length]; $("style").textContent = style; draw(); };
// While dragging: one coarse frame per display frame. On release: cancel any queued preview
// (it would land after and replace the full-res draw), then draw full res.
let frame = 0;
for (const k of keys){
  $(k).addEventListener("input", () => { frame ||= requestAnimationFrame(() => { frame = 0; draw(2); }); });
  $(k).addEventListener("change", () => { cancelAnimationFrame(frame); frame = 0; draw(); });
}
$("export").onclick = () => save("backroom-1024.png", art);
// Icon Composer layers, bottom to top: noise, note (vector). The background is the icon's own fill, not a layer.
$("layers").onclick = () => {
  const p = P();
  save("backroom-1-noise.png", noiseLayerOut(p));
  setTimeout(() => { const a = document.createElement("a"); a.download = "backroom-2-note.svg"; a.href = URL.createObjectURL(new Blob([noteSVG(p)], { type: "image/svg+xml" })); a.click(); }, 300);
};
draw();
