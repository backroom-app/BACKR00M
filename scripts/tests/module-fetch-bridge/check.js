const fs = require('fs');
const [polyfillsFile, fetchFile, repliesFile] = process.argv.slice(2);
delete globalThis.TextEncoder;
delete globalThis.TextDecoder;
const replies = JSON.parse(fs.readFileSync(repliesFile, 'utf8'));
const byURL = {};
for (const row of replies) byURL['https://example.com/' + row.name] = row;
globalThis.__nativeFetch = function (url, optsJSON, callback) {
  const row = byURL[url];
  setImmediate(() => callback(null, row.meta, row.body));
};
(0, eval)(fs.readFileSync(polyfillsFile, 'utf8'));
(0, eval)('(function () {\n' + fs.readFileSync(fetchFile, 'utf8') + '\n})();');

let failures = 0;
function check(ok, name) {
  if (!ok) { console.log('FAIL ' + name); failures += 1; }
}
function same(a, b) {
  if (a.length !== b.length) return false;
  for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) return false;
  return true;
}

(async () => {
  for (const row of replies) {
    const url = 'https://example.com/' + row.name;
    const expected = Uint8Array.from(Buffer.from(row.bytes, 'base64'));
    const res = await fetch(url);
    check(res.ok && res.status === 200 && res.statusText === 'OK', row.name + ': status is kept');
    check(res.headers.get('content-type') === 'text/plain', row.name + ': headers are kept');
    check(res.url === url, row.name + ': the address is kept');
    check((await res.clone().text()) === row.body, row.name + ': text() gives the reply text');
    const bytes = await res.clone().bytes();
    check(same(bytes, expected), row.name + ': bytes() gives the original bytes');
    const buffer = await res.clone().arrayBuffer();
    check(buffer.byteLength === expected.length && same(new Uint8Array(buffer), expected), row.name + ': arrayBuffer() gives the original bytes');
    if (row.name === 'utf8') {
      check((await res.clone().json()).title === 'Café ☕️ "quoted" 🎵', row.name + ': json() parses the reply');
    }
    await res.text();
    let refused = false;
    try { await res.text(); } catch (e) { refused = true; }
    check(refused, row.name + ': a body is read only once');
  }
  if (failures > 0) process.exit(1);
  console.log('module-fetch-bridge ok');
})().catch((e) => { console.log('FAIL ' + e); process.exit(1); });
