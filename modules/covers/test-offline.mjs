import fs from 'node:fs';
import assert from 'node:assert/strict';

const asked = [];
let serve = () => undefined;
globalThis.fetch = async (url, init) => {
  asked.push({ url, headers: (init && init.headers) || {} });
  const body = serve(new URL(url));
  return body === undefined ? { ok: false, text: async () => '' } : { ok: true, text: async () => JSON.stringify(body) };
};
const mod = new Function('AsyncStorage', fs.readFileSync(new URL('./modules/covers.js', import.meta.url), 'utf8'))(new Map());

assert.equal(mod.id, 'backroom-covers');
assert.equal(mod.type, 'COVERS');
assert.equal(typeof mod.getCovers, 'function');
assert.deepEqual(mod.hosts, ['musicbrainz.org', 'coverartarchive.org', 'archive.org'], 'only MusicBrainz and the Cover Art Archive');
assert.ok(!mod.settings, 'no keys and no settings');

const caa = (id, images) => ({ images, release: `https://musicbrainz.org/release/${id}` });
serve = (u) => {
  if (u.host === 'musicbrainz.org') return { releases: [
    { id: 'r-us', score: 100, title: 'Discovery', date: '2001-03-13', country: 'US', 'release-group': { id: 'g' } },
    { id: 'r-us-2', score: 100, title: 'Discovery', date: '2001-03-13', country: 'US', 'release-group': { id: 'g' } },
    { id: 'r-jp', score: 95, title: 'Discovery', date: '2001-03-07', country: 'JP', 'release-group': { id: 'g' } },
    { id: 'r-weak', score: 40, title: 'Discovery Channel', date: '1999' },
  ] };
  if (u.host === 'coverartarchive.org' && u.pathname.endsWith('/r-us')) return caa('r-us', [
    { image: 'http://coverartarchive.org/release/r-us/1.jpg', front: true, types: ['Front'], thumbnails: { 500: 'http://coverartarchive.org/release/r-us/1-500.jpg' } },
    { image: 'http://coverartarchive.org/release/r-us/2.jpg', front: false, types: ['Back'], thumbnails: {} },
  ]);
  if (u.host === 'coverartarchive.org' && u.pathname.endsWith('/r-jp')) return caa('r-jp', [
    { image: 'http://coverartarchive.org/release/r-jp/9.jpg', front: true, types: ['Front', 'Obi'], thumbnails: { large: 'http://coverartarchive.org/release/r-jp/9-500.jpg' } },
  ]);
  return undefined;
};
const covers = await mod.getCovers({ album: 'Discovery', artist: 'Daft Punk', year: 2001 });
assert.deepEqual(covers.map((c) => c.url), [
  'https://coverartarchive.org/release/r-us/1.jpg',
  'https://coverartarchive.org/release/r-us/2.jpg',
  'https://coverartarchive.org/release/r-jp/9.jpg',
], 'one release per edition and country, weak matches left out, addresses in https');
assert.equal(covers[0].kind, 'front');
assert.equal(covers[1].kind, 'back');
assert.equal(covers[0].thumb, 'https://coverartarchive.org/release/r-us/1-500.jpg');
assert.equal(covers[2].release, 'Discovery (2001)');
const search = new URL(asked[0].url);
assert.equal(search.host, 'musicbrainz.org');
assert.equal(search.searchParams.get('query'), 'release:"Discovery" AND artist:"Daft Punk"');
assert.equal(search.searchParams.get('fmt'), 'json');
assert.ok(asked.every((r) => /^Backroom\/.*joinbackroom\.app/.test(r.headers['User-Agent'])), 'MusicBrainz asks for a User-Agent naming the app; it never names a person');
assert.ok(asked.every((r) => ['musicbrainz.org', 'coverartarchive.org'].includes(new URL(r.url).host)));
assert.equal(asked.filter((r) => new URL(r.url).host === 'musicbrainz.org').length, 1, 'one MusicBrainz search per album, within its one-a-second limit');

asked.length = 0;
await mod.getCovers({ mbid: 'r-jp' });
assert.equal(asked.length, 1, 'with a MusicBrainz id, no search is needed');

serve = () => undefined;
assert.deepEqual(await mod.getCovers({ album: 'Nothing', artist: 'Nobody' }), [], 'no answer is an empty list');
assert.deepEqual(await mod.getCovers({ album: '  ' }), [], 'no title, nothing asked');
console.log('covers module: all offline checks passed');
