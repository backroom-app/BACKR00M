import fs from 'node:fs';
import http from 'node:http';
import assert from 'node:assert/strict';

const key = 'slskd-key-123';
const asked = [];
const state = { polls: 0, transfer: null, enqueued: [], fail: false };
const responses = [
  { username: 'fast', hasFreeUploadSlot: true, queueLength: 0, uploadSpeed: 2000000, files: [
    { filename: '@@music\\Daft Punk\\Discovery (2001)\\01 - One More Time.flac', size: 30000000, length: 320, extension: 'flac' },
    { filename: '@@music\\Daft Punk\\Discovery (2001)\\cover.jpg', size: 100, extension: 'jpg' },
  ] },
  { username: 'slow', hasFreeUploadSlot: false, queueLength: 40, uploadSpeed: 1000, files: [
    { filename: 'Music\\Daft Punk - Discovery [FLAC]\\01 One More Time.flac', size: 29000000, length: 320 },
    { filename: 'Music\\Daft Punk - Discovery [FLAC]\\02 Aerodynamic.mp3', size: 8000000, bitRate: 320, length: 212 },
    { filename: 'Music\\locked\\x.flac', size: 1, isLocked: true },
  ] },
];

function reply(res, status, body) {
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(body === undefined ? '' : JSON.stringify(body));
}

const slskd = http.createServer((req, res) => {
  let body = '';
  req.on('data', (c) => { body += c; });
  req.on('end', () => {
    asked.push({ method: req.method, url: req.url, key: req.headers['x-api-key'], body });
    if (req.headers['x-api-key'] !== key) return reply(res, 401);
    const path = req.url.replace(/^\/api\/v0\//, '');
    if (req.method === 'POST' && path === 'searches') {
      const sent = JSON.parse(body);
      assert.equal(sent.searchText, 'one more time');
      assert.ok(sent.searchTimeout >= 5, 'slskd needs at least five seconds');
      return reply(res, 200, { id: 's-1', isComplete: false });
    }
    if (req.method === 'GET' && path === 'searches/s-1') return reply(res, 200, { id: 's-1', isComplete: ++state.polls >= 2 });
    if (req.method === 'GET' && path === 'searches/s-1/responses') return reply(res, 200, responses);
    if (req.method === 'DELETE' && path === 'searches/s-1') return reply(res, 204);
    if (req.method === 'GET' && path === 'transfers/downloads/fast') {
      if (!state.transfer) return reply(res, 404);
      return reply(res, 200, { username: 'fast', directories: [{ directory: '@@music\\Daft Punk\\Discovery (2001)', fileCount: 1, files: [state.transfer] }] });
    }
    if (req.method === 'POST' && path === 'transfers/downloads/fast') {
      state.enqueued.push(JSON.parse(body));
      state.transfer = { id: 't-1', filename: '@@music\\Daft Punk\\Discovery (2001)\\01 - One More Time.flac', state: 'Queued, Remotely', percentComplete: 0, requestedAt: '2026-12-16T10:00:00Z' };
      return reply(res, 201, { enqueued: [state.transfer], failed: [] });
    }
    return reply(res, 404);
  });
});

const files = http.createServer((req, res) => {
  asked.push({ method: req.method, url: req.url, key: req.headers['x-api-key'], files: true });
  if (decodeURIComponent(req.url) === '/dl/Discovery (2001)/01 - One More Time.flac') {
    res.writeHead(206, { 'Content-Type': 'audio/flac', 'Content-Range': 'bytes 0-0/30000000' });
    return res.end('f');
  }
  res.writeHead(404); res.end();
});

await new Promise((r) => slskd.listen(0, '127.0.0.1', r));
await new Promise((r) => files.listen(0, '127.0.0.1', r));
const context = (over = {}) => ({ settings: {
  slskd: { value: `http://127.0.0.1:${slskd.address().port}` },
  apiKey: { value: key },
  files: { value: `http://127.0.0.1:${files.address().port}/dl` },
  quality: { value: 'LOSSLESS' },
  ...over,
} });

const mod = new Function('AsyncStorage', fs.readFileSync(new URL('./modules/soulseek.js', import.meta.url), 'utf8'))(new Map());
try {
  assert.equal(mod.id, 'soulseek');
  assert.equal(mod.type, 'MODULE');
  assert.deepEqual(mod.hosts, [], 'it lists no servers: it reaches only the addresses the user types');
  assert.equal(mod.settings.slskd.type, 'server');
  assert.equal(mod.settings.files.type, 'server');
  assert.deepEqual(mod.settings.apiKey.sendsTo, ['slskd'], 'the key goes only to slskd, never to the downloads folder');
  assert.equal(mod.settings.slskd.defaultValue, undefined);

  await assert.rejects(mod.searchTracks('x', 10, context({ slskd: { value: '' } })), /slskd address/);
  await assert.rejects(mod.searchTracks('x', 10, context({ apiKey: { value: 'wrong' } })), /API key/);

  const found = await mod.searchTracks('one more time', 10, context());
  assert.deepEqual(found.tracks.map((t) => t.title), ['One More Time', 'Aerodynamic'], 'one result per song, the best copy kept');
  assert.equal(found.tracks[0].artist, 'Daft Punk');
  assert.equal(found.tracks[0].album, 'Discovery', 'the year is left out of the album');
  assert.equal(found.tracks[0].duration, 320);
  assert.ok(found.tracks[0].id.startsWith('fast/'), 'the copy from the user with a free slot wins');
  assert.equal(found.tracks[1].album, 'Discovery', 'an "Artist - Album [FLAC]" folder is read too');
  assert.ok(!found.tracks.some((t) => /cover|x$/.test(t.title)), 'pictures and locked files are not songs');

  const id = found.tracks[0].id;
  const first = await mod.getTrackStreamUrl(id, 'LOSSLESS', context());
  assert.deepEqual(first, { pending: true, retryAfter: 2, progress: 0 }, 'a song not downloaded yet is asked for and reported pending');
  assert.deepEqual(state.enqueued, [[{ filename: '@@music\\Daft Punk\\Discovery (2001)\\01 - One More Time.flac', size: 30000000 }]]);

  const queued = await mod.getTrackStreamUrl(id, 'LOSSLESS', context());
  assert.equal(queued.pending, true);
  assert.equal(queued.retryAfter, 5, 'a queued song is asked about less often');
  assert.equal(state.enqueued.length, 1, 'a song already asked for is not asked for again');

  state.transfer.state = 'InProgress';
  state.transfer.percentComplete = 42;
  const going = await mod.getTrackStreamUrl(id, 'LOSSLESS', context());
  assert.equal(going.progress, 0.42);

  state.transfer.state = 'Completed, Succeeded';
  const done = await mod.getTrackStreamUrl(id, 'LOSSLESS', context());
  assert.equal(done.streamUrl, `http://127.0.0.1:${files.address().port}/dl/Discovery%20(2001)/01%20-%20One%20More%20Time.flac`);
  const saved = await mod.getTrackDownloadUrl(id, 'LOSSLESS', context());
  assert.equal(saved.downloadUrl, done.streamUrl);
  assert.ok(asked.filter((a) => a.files).every((a) => a.key === undefined), 'the API key never goes to the downloads folder');

  state.transfer.state = 'Completed, Rejected';
  const again = await mod.getTrackStreamUrl(id, 'LOSSLESS', context());
  assert.equal(again.pending, true, 'a failed download is asked for again once');
  state.transfer.state = 'Completed, Rejected';
  await mod.getTrackStreamUrl(id, 'LOSSLESS', context());
  state.transfer.state = 'Completed, Rejected';
  await assert.rejects(mod.getTrackStreamUrl(id, 'LOSSLESS', context()), /couldn't get this song \(rejected\)/, 'then it gives up and says why');

  console.log('ok   soulseek module: searches slskd, asks it for a song, waits and hands back the downloaded file');
} finally {
  slskd.close();
  files.close();
}
