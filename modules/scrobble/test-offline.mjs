import fs from 'node:fs';
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';

const asked = [];
let serve = () => undefined;
globalThis.fetch = async (url, init) => {
  asked.push({ url, init: init || {} });
  const answer = serve(new URL(url), init || {});
  if (!answer) throw new Error('offline');
  return { status: answer.status, ok: answer.status === 200, text: async () => JSON.stringify(answer.body) };
};
Object.defineProperty(globalThis, 'crypto', { configurable: true, value: { subtle: { digest: async (alg, bytes) => {
  assert.equal(alg, 'MD5');
  return new Uint8Array(createHash('md5').update(Buffer.from(bytes)).digest()).buffer;
} } } });
const mod = new Function('AsyncStorage', fs.readFileSync(new URL('./modules/scrobble.js', import.meta.url), 'utf8'))(new Map());

assert.equal(mod.id, 'backroom-scrobble');
assert.equal(mod.type, 'SCROBBLE');
assert.deepEqual(mod.hosts, ['ws.audioscrobbler.com', 'api.listenbrainz.org']);
assert.deepEqual(mod.settings.listenbrainzToken.sendsTo, ['api.listenbrainz.org'], 'the ListenBrainz token goes only to ListenBrainz');
assert.equal(mod.settings.listenbrainzToken.type, 'secret');

const stand = (name) => `brsecret${name}terces`;
const lastfm = { credentials: { lastfmKey: stand('key'), lastfmSecret: stand('sec'), lastfmSession: stand('sk') }, settings: {} };
const play = { artist: 'Daft Punk', track: 'One More Time', album: 'Discovery', timestamp: 1000000, duration: 320 };

serve = (u) => u.host === 'ws.audioscrobbler.com' ? { status: 200, body: { scrobbles: { '@attr': { accepted: 2, ignored: 0 } } } } : undefined;
let answer = await mod.scrobble({ target: 'lastfm', plays: [play, play] }, lastfm);
assert.deepEqual(answer, { accepted: 2, ignored: 0 });
const form = new URLSearchParams(asked[0].init.body);
assert.equal(asked[0].init.method, 'POST');
assert.equal(form.get('api_key'), stand('key'), 'the key goes as its stand-in; Backroom fills it in for ws.audioscrobbler.com only');
assert.equal(form.get('sk'), stand('sk'));
assert.equal(form.get('artist[1]'), 'Daft Punk');
assert.equal(form.get('timestamp[0]'), '1000000');
assert.equal(form.get('format'), 'json');
const signed = [...form.keys()].filter((k) => k !== 'api_sig' && k !== 'format').sort().map((k) => k + form.get(k)).join('') + stand('sec');
assert.equal(form.get('api_sig'), createHash('md5').update(signed).digest('hex'), 'signed the way Last.fm asks, with the secret last (Backroom swaps the stand-ins before hashing)');
assert.ok(!form.has('lastfmSecret') && !asked[0].init.body.includes(stand('sec')), 'the secret is never sent, only its hash');

for (const [code, expected] of [[9, { signedOut: true }], [29, { retry: true }], [11, { retry: true }], [6, { rejected: true }]]) {
  serve = () => ({ status: 200, body: { error: code, message: 'x' } });
  assert.deepEqual(await mod.scrobble({ target: 'lastfm', plays: [play] }, lastfm), expected, `Last.fm error ${code}`);
}
serve = () => ({ status: 503, body: null });
assert.deepEqual(await mod.scrobble({ target: 'lastfm', plays: [play] }, lastfm), { retry: true });
serve = () => undefined;
assert.equal(await mod.scrobble({ target: 'lastfm', plays: [play] }, lastfm), null, 'no answer is null, so Backroom sends it itself');
assert.equal(await mod.scrobble({ target: 'lastfm', plays: [play] }, { settings: {} }), null, 'without Backroom\'s keys it does nothing');

asked.length = 0;
serve = (u) => u.host === 'ws.audioscrobbler.com' ? { status: 200, body: { nowplaying: {} } } : undefined;
assert.ok(await mod.nowPlaying({ target: 'lastfm', play }, lastfm));
assert.equal(new URLSearchParams(asked[0].init.body).get('method'), 'track.updateNowPlaying');
assert.equal(new URLSearchParams(asked[0].init.body).get('duration'), '320');

const lb = { settings: { listenbrainzToken: { value: stand('lb') } } };
assert.deepEqual(mod.scrobbleTargets(lb).map((t) => [t.id, t.ready]), [['lastfm', false], ['listenbrainz', true]], 'Last.fm is Backroom\'s own queue; ListenBrainz is ready once its token is set');
assert.equal(mod.scrobbleTargets({ settings: {} })[1].ready, false);

asked.length = 0;
serve = (u) => u.host === 'api.listenbrainz.org' ? { status: 200, body: { status: 'ok' } } : undefined;
answer = await mod.scrobble({ target: 'listenbrainz', plays: [play, play] }, lb);
assert.deepEqual(answer, { accepted: 2, ignored: 0 });
const sent = JSON.parse(asked[0].init.body);
assert.equal(asked[0].init.headers.Authorization, `Token ${stand('lb')}`);
assert.equal(sent.listen_type, 'import');
assert.equal(sent.payload[0].listened_at, 1000000);
assert.equal(sent.payload[0].track_metadata.release_name, 'Discovery');
assert.equal(sent.payload[0].track_metadata.additional_info.duration_ms, 320000);
for (const [status, expected] of [[401, { signedOut: true }], [429, { retry: true }], [400, { rejected: true }]]) {
  serve = () => ({ status, body: {} });
  assert.deepEqual(await mod.scrobble({ target: 'listenbrainz', plays: [play] }, lb), expected, `ListenBrainz ${status}`);
}
asked.length = 0;
serve = () => ({ status: 200, body: {} });
await mod.nowPlaying({ target: 'listenbrainz', play }, lb);
assert.equal(JSON.parse(asked[0].init.body).listen_type, 'playing_now');
assert.equal(JSON.parse(asked[0].init.body).payload[0].listened_at, undefined);
assert.ok(asked.every((r) => !String(r.init.body).includes(stand('key'))), 'Last.fm keys never go to ListenBrainz');
assert.equal(await mod.scrobble({ target: 'other', plays: [play] }, lb), null);
console.log('scrobble module: all offline checks passed');
