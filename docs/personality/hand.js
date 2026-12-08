const fs = require('fs');
const rough = require('/tmp/claude-0/s/740226803968/scratchpad/rough/package/bundled/rough.cjs.js');
const L = '/tmp/claude-0/s/740226803968/scratchpad/lucide/package/icons/';
const names = JSON.parse(process.argv[2]);
const filled = new Set(JSON.parse(process.argv[3]));
const gen = rough.generator();
const STYLES = {
  a: { roughness: 1.1, bowing: 0.8, strokeWidth: 1.3, fillStyle: 'hachure', hachureGap: 1.6, fillWeight: 0.9, hachureAngle: -41 },
  b: { roughness: 1.05, bowing: 2.4, strokeWidth: 2.1, disableMultiStroke: true, fillStyle: 'solid' }
};
const attrs = s => Object.fromEntries([...s.matchAll(/([\w-]+)="([^"]*)"/g)].map(m => [m[1], m[2]]));
const n = v => parseFloat(v || 0);
const roundRect = (x, y, w, h, r) => `M${x + r} ${y}H${x + w - r}A${r} ${r} 0 0 1 ${x + w} ${y + r}V${y + h - r}A${r} ${r} 0 0 1 ${x + w - r} ${y + h}H${x + r}A${r} ${r} 0 0 1 ${x} ${y + h - r}V${y + r}A${r} ${r} 0 0 1 ${x + r} ${y}Z`;
const seedOf = s => [...s].reduce((a, c) => (a * 31 + c.charCodeAt(0)) % 2147483647, 7) || 1;
const out = { a: {}, b: {} };
for (const name of names) {
  const [file, flag] = name.split('@');
  const src = fs.readFileSync(L + file + '.svg', 'utf8');
  const els = [...src.matchAll(/<(path|circle|ellipse|rect|line|polyline|polygon)\s([^>]*?)\/?>/g)];
  for (const k of ['a', 'b']) {
    const o = Object.assign({ seed: seedOf(name + k), stroke: '#S' }, STYLES[k]);
    if (flag === 'f' || filled.has(file)) o.fill = '#F';
    let svg = '';
    for (const [, tag, at] of els) {
      const a = attrs(at);
      let d;
      if (tag === 'path') d = gen.path(a.d, o);
      else if (tag === 'circle') d = gen.circle(n(a.cx), n(a.cy), 2 * n(a.r), o);
      else if (tag === 'ellipse') d = gen.ellipse(n(a.cx), n(a.cy), 2 * n(a.rx), 2 * n(a.ry), o);
      else if (tag === 'rect') d = n(a.rx) ? gen.path(roundRect(n(a.x), n(a.y), n(a.width), n(a.height), Math.min(n(a.rx), n(a.width) / 2, n(a.height) / 2)), o) : gen.rectangle(n(a.x), n(a.y), n(a.width), n(a.height), o);
      else if (tag === 'line') d = gen.line(n(a.x1), n(a.y1), n(a.x2), n(a.y2), o);
      else {
        const pts = a.points.trim().split(/[\s,]+/).map(Number);
        const p = []; for (let i = 0; i < pts.length; i += 2) p.push([pts[i], pts[i + 1]]);
        d = tag === 'polygon' ? gen.polygon(p, o) : gen.linearPath(p, o);
      }
      for (const p of gen.toPaths(d)) {
        const dd = p.d.replace(/(\d+\.\d{2})\d+/g, '$1');
        if (p.fill === '#F') svg += `<path class="hf" d="${dd}"/>`;
        else if (p.stroke === '#F' || p.stroke === '#S') svg += `<path class="hs" stroke-width="${p.strokeWidth}" d="${dd}"/>`;
      }
    }
    out[k][name] = svg;
  }
}
process.stdout.write(JSON.stringify(out));
