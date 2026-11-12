// Backroom icon lab: half split, balloon noise on the left, dark glass on the right.
const S = 1024, W = S/2 - 24, R = 0.13 * S;   // noise panel width, its inner corner radius
const $ = id => document.getElementById(id);
const keys = ["grain", "sat", "black", "light", "flat", "bulge", "lift", "seed"];
const P = () => Object.fromEntries(keys.map(k => [k, +$(k).value]));
let style = "RGB static";

function rng(seed){ return () => { seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed);
  t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

// Apple-like continuous corner: superellipse, n = 5.
const insideSquircle = (x, y) => Math.abs(2*x/S - 1)**5 + Math.abs(2*y/S - 1)**5 <= 1;
function squircle(ctx, size){
  const r = size/2; ctx.beginPath();
  for (let i = 0; i <= 360; i++){ const a = i*Math.PI/180, c = Math.cos(a), s = Math.sin(a);
    ctx[i ? "lineTo" : "moveTo"](r + r*Math.sign(c)*Math.abs(c)**0.4, r + r*Math.sign(s)*Math.abs(s)**0.4); }
  ctx.closePath();
}

// The noise panel: left of x = W, flush to the icon, inner corners rounded by R.
function insidePanel(x, y){
  if (x < 0 || y < 0 || x > W || y > S || !insideSquircle(x, y)) return false;
  if (x > W - R && y < R) return Math.hypot(x - (W - R), y - R) <= R;
  if (x > W - R && y > S - R) return Math.hypot(x - (W - R), y - (S - R)) <= R;
  return true;
}
const panelPath = ctx => { ctx.beginPath(); ctx.roundRect(0, 0, W, S, [0, R, R, 0]); };

function hsl2rgb(h, s, l){
  s /= 100; l /= 100; const k = n => (n + h/30) % 12, a = s * Math.min(l, 1 - l);
  const f = n => 255 * (l - a * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1)));
  return [f(0), f(8), f(4)];
}
function cellRGB(r, p){
  if (r()*100 < p.black) return [0, 0, 0];
  if (style === "RGB static"){
    const ch = () => r() < .5 ? 0 : 255, mix = p.sat/100, c = [ch(), ch(), ch()], g = (c[0] + c[1] + c[2])/3;
    return c.map(v => g + (v - g)*mix);
  }
  return hsl2rgb(r()*360, p.sat, Math.max(0, Math.min(100, 50 + (r()*2 - 1)*p.light)));
}

/// Static printed on a balloon. The panel outline is traced as a radius per angle from its
/// centre; scaled by `flat` it is the inner outline. Inside that there is no warp (square
/// cells). Between the outlines the surface rolls off along the line from the outer to the
/// inner outline, and the texture follows its arc length, so it squeezes toward the edge.
function balloon(p){
  const b = p.bulge/100, size = Math.max(1, p.grain), k = p.flat/100, cx = W/2, cy = S/2;
  const N = 1440, rOuter = new Float32Array(N);
  for (let i = 0; i < N; i++){
    const a = i/N*2*Math.PI, dx = Math.cos(a), dy = Math.sin(a); let lo = 0, hi = S;
    for (let it = 0; it < 26; it++){ const mid = (lo + hi)/2; insidePanel(cx + dx*mid, cy + dy*mid) ? lo = mid : hi = mid; }
    rOuter[i] = lo;
  }
  const height = b * W * 0.7, MAXS = 60;
  const prof = t => Math.sqrt(Math.max(0, 1 - t**4));
  const slope = (t, band) => Math.max(-MAXS, height * (-2*t**3 / Math.max(1e-6, prof(t))) / band);
  const cells = new Map();
  const cell = (c, r) => { const key = c*100003 + r; let v = cells.get(key);
    if (!v){ v = cellRGB(rng((c*73856093) ^ (r*19349663) ^ p.seed), p); cells.set(key, v); } return v; };
  // Low ambient so the sides turned away from the top-left light fall off into shadow.
  const AMB = 0.15, DIF = 1.0;
  const L = norm([-0.45, -0.6, 0.66]), H = norm([L[0], L[1], L[2] + 1]), flatShade = AMB + DIF*L[2];
  const out = document.createElement("canvas"); out.width = W; out.height = S;
  const ctx = out.getContext("2d"), img = ctx.createImageData(W, S), d = img.data;
  for (let py = 0; py < S; py++) for (let px = 0; px < W; px++){
    const vx = px + .5 - cx, vy = py + .5 - cy, r = Math.hypot(vx, vy), dx = r ? vx/r : 0, dy = r ? vy/r : 0;
    const ang = Math.atan2(vy, vx), ro = rOuter[Math.round((ang < 0 ? ang + 2*Math.PI : ang)/(2*Math.PI)*N) % N], ri = ro*k;
    let tx = px + .5, ty = py + .5, m = 0;
    if (r > ri && ro > ri){
      const band = ro - ri, t = Math.min(1, (r - ri)/band); let arc = 0;
      for (let s = 0; s < 14; s++){ const sl = slope((s + .5)/14*t, band); arc += Math.sqrt(1 + sl*sl); }
      const texR = ri + band*arc*t/14; tx = cx + dx*texR; ty = cy + dy*texR; m = slope(t, band);
    }
    const rgb = cell(Math.floor(tx/size), Math.floor(ty/size)), n = norm([-m*dx, -m*dy, 1]);
    const shade = (AMB + DIF*Math.max(0, dot(n, L))) / flatShade, spec = Math.max(0, dot(n, H))**40 * 0.8 * b;
    const o = (py*W + px)*4;
    for (let c = 0; c < 3; c++) d[o + c] = Math.min(255, rgb[c]*shade + 255*spec);
    d[o + 3] = 255;
  }
  ctx.putImageData(img, 0, 0);
  return out;
}
function norm(v){ const n = Math.hypot(...v); return v.map(x => x/n); }
function dot(a, b){ return a[0]*b[0] + a[1]*b[1] + a[2]*b[2]; }

/// Dark Big Sur glass: top-to-bottom gradient with a soft top-left highlight.
function glass(ctx){
  const g = ctx.createLinearGradient(0, 0, 0, S); g.addColorStop(0, "#202026"); g.addColorStop(1, "#060608");
  ctx.fillStyle = g; ctx.fillRect(0, 0, S, S);
  const sheen = ctx.createRadialGradient(S*.25, S*.1, 0, S*.25, S*.1, S*.7);
  sheen.addColorStop(0, "rgba(255,255,255,.10)"); sheen.addColorStop(1, "rgba(255,255,255,0)");
  ctx.fillStyle = sheen; ctx.fillRect(0, 0, S, S);
}

/// Shadows on the glass (light from top-left): a long soft cast shadow that grows with the
/// balloon's height, faint at the top and darkest at the bottom, plus a tight contact shadow
/// where the balloon touches the glass.
function shadow(ctx, p){
  if (!p.lift) return;
  const reach = p.lift * (0.6 + p.bulge/100);   // a puffier balloon throws a longer shadow
  const layer = (blur, dx, dy, alpha, fadeTop) => {
    const c = document.createElement("canvas"); c.width = c.height = S; const x = c.getContext("2d");
    x.shadowColor = `rgba(0,0,0,${alpha})`; x.shadowBlur = blur; x.shadowOffsetX = dx + S*2; x.shadowOffsetY = dy;
    x.translate(-S*2, 0); panelPath(x); x.fill(); x.setTransform(1, 0, 0, 1, 0, 0);
    x.globalCompositeOperation = "destination-in";
    const fade = x.createLinearGradient(0, 0, 0, S); fade.addColorStop(0, `rgba(0,0,0,${fadeTop})`); fade.addColorStop(1, "#000");
    x.fillStyle = fade; x.fillRect(0, 0, S, S);
    ctx.drawImage(c, 0, 0);
  };
  layer(reach*1.4, reach*0.45, reach*0.7, .85, .2);   // cast
  layer(reach*0.18, reach*0.06, reach*0.08, .95, .6); // contact
}

/// The noise layer on its own (transparent around it): shadow, balloon, thin rim.
function noiseLayer(ctx, p){
  shadow(ctx, p);
  ctx.save(); panelPath(ctx); ctx.clip(); ctx.drawImage(balloon(p), 0, 0); ctx.restore();
  ctx.save(); ctx.strokeStyle = `rgba(255,255,255,${.35*p.lift/120 + .1})`; ctx.lineWidth = 3; panelPath(ctx); ctx.stroke(); ctx.restore();
}

const canvas = (paint) => { const c = document.createElement("canvas"); c.width = c.height = S; paint(c.getContext("2d")); return c; };
let art;
function masked(size){
  const c = document.createElement("canvas"); c.width = c.height = size; const x = c.getContext("2d");
  squircle(x, size); x.clip(); x.drawImage(art, 0, 0, size, size); return c;
}

function draw(){
  const p = P();
  art = canvas(ctx => { glass(ctx); noiseLayer(ctx, p); });
  const big = $("big").getContext("2d"); big.clearRect(0, 0, S, S);
  big.save(); squircle(big, S); big.clip(); big.drawImage(art, 0, 0); big.restore();
  const src = masked(Math.round(60*(devicePixelRatio || 1))).toDataURL(), others = ["#34c759", "#0a84ff", "#ff9f0a", "#fff"];
  $("track").replaceChildren(...Array.from({ length: 24 }, (_, i) => {
    if (i % 2 === 0){ const im = new Image(); im.src = src; return im; }
    return canvas(x => { x.canvas.width = x.canvas.height = 120; squircle(x, 120); x.fillStyle = others[i % 4]; x.fill(); });
  }));
}

// Sub-pixel drift so the grain's shimmer shows.
let pos = 0, last = performance.now();
(function tick(now){
  pos -= 18*(now - last)/1000; last = now;
  const t = $("track"), half = t.scrollWidth/2; if (-pos > half) pos += half;
  t.style.transform = `translateX(${pos}px)`;
  requestAnimationFrame(tick);
})(last);

const save = (name, c) => { const a = document.createElement("a"); a.download = name; a.href = c.toDataURL("image/png"); a.click(); };
$("style").onclick = () => { style = style === "RGB static" ? "Full spectrum" : "RGB static"; $("style").textContent = style; draw(); };
for (const k of keys) $(k).addEventListener("input", draw);
$("export").onclick = () => save("backroom-1024.png", art);
// Icon Composer layers, bottom to top: glass, noise. Transparent so it can add its own glass.
$("layers").onclick = () => {
  const p = P();
  save("backroom-1-glass.png", canvas(glass));
  setTimeout(() => save("backroom-2-noise.png", canvas(ctx => noiseLayer(ctx, p))), 300);
};
draw();
