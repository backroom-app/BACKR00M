import fs from 'node:fs';
import http from 'node:http';
import assert from 'node:assert/strict';

const folders = {
  '': [dir('Daft Punk'), dir('Björk'), dir('.Trash'), file('notes.txt')],
  'Daft Punk': [dir('Discovery (2001)')],
  'Daft Punk/Discovery (2001)': [file('01 - One More Time.flac'), file('02. Aerodynamic.mp3'), file('cover.jpg'), file('.DS_Store')],
  'Björk': [dir('Homogenic')],
  'Björk/Homogenic': [file('03 Jóga.m4a')],
};
function dir(name) { return { name: name + '/', is_dir: true, size: 0 }; }
function file(name) { return { name, is_dir: false, size: 10 }; }

const key = 'k3y';
const asked = [];
const server = http.createServer((req, res) => {
  asked.push(req.url);
  const path = decodeURIComponent(req.url.split('?')[0]);
  if (!path.startsWith('/' + key + '/')) { res.writeHead(404); res.end(); return; }
  const inner = path.slice(key.length + 2).replace(/\/$/, '');
  if (!(inner in folders)) { res.writeHead(404); res.end(); return; }
  assert.equal(req.headers.accept, 'application/json', 'folders are asked for as JSON');
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(folders[inner]));
});
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
const base = `http://127.0.0.1:${server.address().port}/${key}`;

const mod = new Function('AsyncStorage', fs.readFileSync(new URL('./modules/music-folder.js', import.meta.url), 'utf8'))(new Map());
const context = (value) => ({ settings: { folder: { value } } });

try {
  assert.equal(mod.id, 'music-folder');
  assert.equal(mod.type, 'MODULE');
  assert.deepEqual(mod.hosts, [], 'it lists no servers: it reaches only the address the user types');
  assert.equal(mod.settings.folder.type, 'server');
  assert.equal(mod.settings.folder.defaultValue, undefined, 'a server setting never ships its own address');

  await assert.rejects(mod.searchTracks('one', 10, context('')), /settings/, 'no address says where to type it');

  const found = await mod.searchTracks('one more', 10, context(base));
  assert.equal(found.tracks.length, 1);
  assert.deepEqual(found.tracks[0], {
    id: 'Daft Punk/Discovery (2001)/01 - One More Time.flac',
    title: 'One More Time', artist: 'Daft Punk', album: 'Discovery',
    artwork: base + '/Daft%20Punk/Discovery%20(2001)/cover.jpg',
  }, 'title without its number, artist and album from the folders, the album cover next to it');

  const accents = await mod.searchTracks('bjork joga', 10, context(base));
  assert.equal(accents.tracks[0].title, 'Jóga', 'accents are ignored when searching');
  assert.equal(accents.tracks[0].artwork, undefined, 'no cover in that folder');

  const all = await mod.searchTracks('daft', 10, context(base));
  assert.deepEqual(all.tracks.map((t) => t.title).sort(), ['Aerodynamic', 'One More Time']);
  assert.equal((await mod.searchTracks('trash', 10, context(base))).tracks.length, 0, 'hidden folders are skipped');
  assert.equal((await mod.searchTracks('notes', 10, context(base))).tracks.length, 0, 'only audio files are songs');

  const walked = asked.length;
  await mod.searchTracks('aerodynamic', 10, context(base));
  assert.equal(asked.length, walked, 'the folder is read once and kept for a while');

  const stream = await mod.getTrackStreamUrl('Daft Punk/Discovery (2001)/01 - One More Time.flac', 'HIGH', context(base));
  assert.equal(stream.streamUrl, base + '/Daft%20Punk/Discovery%20(2001)/01%20-%20One%20More%20Time.flac');
  const download = await mod.getTrackDownloadUrl('Björk/Homogenic/03 Jóga.m4a', 'HIGH', context(base));
  assert.equal(download.downloadUrl, base + '/Bj%C3%B6rk/Homogenic/03%20J%C3%B3ga.m4a');
  await assert.rejects(mod.getTrackStreamUrl('../etc/passwd', 'HIGH', context(base)), /isn't in your music folder/);

  await assert.rejects(mod.searchTracks('x', 10, context(`http://127.0.0.1:${server.address().port}/wrongkey`)), /not found/,
    'a wrong key says to check the address');
  console.log('ok   music-folder module: reads the shared folder, finds songs and hands back their links');
} finally {
  server.close();
}
