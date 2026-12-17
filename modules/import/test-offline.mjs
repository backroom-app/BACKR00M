import fs from 'node:fs';
import assert from 'node:assert/strict';

let fetched = 0;
globalThis.fetch = async () => { fetched += 1; throw new Error('an import module never fetches'); };
const mod = new Function('AsyncStorage', fs.readFileSync(new URL('./modules/import.js', import.meta.url), 'utf8'))(new Map());

assert.equal(mod.id, 'backroom-import');
assert.equal(mod.type, 'IMPORT');
assert.deepEqual(mod.hosts, ['api.spotify.com', 'accounts.spotify.com', 'music.youtube.com']);

// Spotify sign-in: where Backroom opens Spotify's page and where it catches the answer
const recipe = mod.signIn({ service: 'spotify' });
assert.equal(recipe.catch, 'code', 'Backroom trades the code itself; the module never sees it');
assert.equal(recipe.open, 'https://accounts.spotify.com/authorize');
assert.equal(recipe.params.response_type, 'code');
assert.equal(recipe.params.client_id, recipe.fields.client_id, 'the same app key signs in and trades');
assert.equal(recipe.redirect, 'https://exportify.app/', "Exportify's registered address, caught before its page loads");
assert.equal(recipe.token, 'https://accounts.spotify.com/api/token');
assert.equal(recipe.fields.grant_type, 'authorization_code');
assert.ok(recipe.shows.includes('accounts.spotify.com') && !recipe.shows.some((h) => h.endsWith('exportify.app')), "Exportify's page is never shown");
for (const key of ['state', 'code_challenge', 'redirect_uri', 'code_verifier']) {
  assert.ok(!(key in recipe.params) && !(key in recipe.fields), `Backroom sets ${key} itself`);
}
assert.equal(mod.signIn({ service: 'youtubeMusic' }), null, 'YouTube Music signs in on its own page');
assert.equal(mod.signIn({ service: 'toString' }), null);
assert.equal(mod.signIn(null), null);
assert.ok(!mod.settings, 'no keys and no settings: Backroom holds every sign-in');

// Spotify
let page = mod.readPage({ service: 'spotify' });
assert.deepEqual(page.next.map((s) => s.id), ['liked', 'playlists'], 'Liked Songs first, then the playlists');
assert.ok(page.next.every((s) => s.url.startsWith('https://api.spotify.com/v1/') && !s.method), 'Spotify is read with plain GETs');

page = mod.readPage({ service: 'spotify', request: { id: 'liked' }, status: 200, body: JSON.stringify({
  items: [{ track: { type: 'track', name: 'One More Time', artists: [{ name: 'Daft Punk' }], album: { name: 'Discovery' } } },
          { track: { type: 'episode', name: 'A podcast', artists: [{ name: 'Host' }] } },
          { track: { type: 'track', name: 'No Artist', artists: [] } }],
  next: 'https://api.spotify.com/v1/me/tracks?offset=50&limit=50' }) });
assert.deepEqual(page.lists, [{ name: 'Liked Songs', songs: [{ title: 'One More Time', artist: 'Daft Punk', album: 'Discovery' }] }]);
assert.deepEqual(page.next, [{ id: 'liked', url: 'https://api.spotify.com/v1/me/tracks?offset=50&limit=50' }]);

page = mod.readPage({ service: 'spotify', request: { id: 'liked' }, status: 200, body: JSON.stringify({ items: [], next: 'https://evil.com/next' }) });
assert.deepEqual(page.next, [], 'a next page anywhere else is not followed');

page = mod.readPage({ service: 'spotify', request: { id: 'playlists' }, status: 200, body: JSON.stringify({
  items: [{ id: 'abc123', name: ' Road Trip ' }, { id: '../x', name: 'Bad' }, { id: 'def', name: '' }], next: null }) });
assert.deepEqual(page.next, [{ id: 'list:Road Trip', url: 'https://api.spotify.com/v1/playlists/abc123/tracks?limit=100' }]);

page = mod.readPage({ service: 'spotify', request: { id: 'list:Road Trip' }, status: 200, body: JSON.stringify({
  items: [{ track: { name: 'Digital Love', artists: [{ name: 'Daft Punk' }, { name: 'Someone' }] } }] }) });
assert.deepEqual(page.lists[0], { name: 'Road Trip', songs: [{ title: 'Digital Love', artist: 'Daft Punk, Someone', album: null }] });
assert.deepEqual(mod.readPage({ service: 'spotify', request: { id: 'liked' }, status: 429, body: '' }), { lists: [], next: [] });
assert.deepEqual(mod.readPage({ service: 'spotify', request: { id: 'liked' }, status: 200, body: '{"error":{"status":401}}' }), { lists: [], next: [] });

// YouTube Music
page = mod.readPage({ service: 'youtubeMusic' });
assert.deepEqual(page.next.map((s) => [s.id, s.method, JSON.parse(s.body)]), [
  ['list:Liked Music', 'POST', { browseId: 'VLLM' }], ['playlists', 'POST', { browseId: 'FEmusic_liked_playlists' }]]);
assert.ok(page.next.every((s) => s.url === 'https://music.youtube.com/youtubei/v1/browse'));

const tile = (id, title) => ({ musicTwoRowItemRenderer: { navigationEndpoint: { browseEndpoint: { browseId: id } }, title: { runs: [{ text: title }] } } });
page = mod.readPage({ service: 'youtubeMusic', request: { id: 'playlists' }, status: 200, body: JSON.stringify({
  contents: [tile('VLPL1', 'Gym'), tile('VLLM', 'Liked Music'), tile('VLSE', 'Episodes'), tile('MPRE1', 'An album')],
  continuations: [{ nextContinuationData: { continuation: 'tok' } }] }) });
assert.deepEqual(page.next.map((s) => [s.id, JSON.parse(s.body)]), [['list:Gym', { browseId: 'VLPL1' }], ['playlists', { continuation: 'tok' }]],
  'playlists only (no Liked twice, no episodes or albums), then the next page');

const row = (title, artists, album) => ({ musicResponsiveListItemRenderer: { flexColumns: [
  { musicResponsiveListItemFlexColumnRenderer: { text: { runs: [{ text: title }] } } },
  { musicResponsiveListItemFlexColumnRenderer: { text: { runs: artists.map((a) => ({ text: a, navigationEndpoint: { browseEndpoint: { browseId: 'UC' + a } } })) } } },
  { musicResponsiveListItemFlexColumnRenderer: { text: { runs: album ? [{ text: album, navigationEndpoint: { browseEndpoint: { browseId: 'MPRE' + album } } }] : [] } } },
] } });
page = mod.readPage({ service: 'youtubeMusic', request: { id: 'list:Gym' }, status: 200, body: JSON.stringify({ contents: [row('Harder', ['Daft Punk'], 'Discovery'), row('', ['x'])] }) });
assert.deepEqual(page.lists, [{ name: 'Gym', songs: [{ title: 'Harder', artist: 'Daft Punk', album: 'Discovery' }] }]);
assert.deepEqual(page.next, []);

// Export files
let file = mod.readFile({ name: 'Road_Trip.csv', text: 'Track Name,Artist Name(s),Album Name\n"One More Time","Daft Punk","Discovery"\n"Say ""Hi""",X,\n' });
assert.deepEqual(file.lists, [{ name: 'Road Trip', songs: [{ title: 'One More Time', artist: 'Daft Punk', album: 'Discovery' }, { title: 'Say "Hi"', artist: 'X', album: null }] }]);
file = mod.readFile({ name: 'export.csv', text: 'Playlist name;Title;Artist\nGym;Harder;Daft Punk\nChill;Aerodynamic;Daft Punk\n' });
assert.deepEqual(file.lists.map((l) => l.name), ['Gym', 'Chill'], 'TuneMyMusic and Soundiiz files keep their playlists');
file = mod.readFile({ name: 'YourLibrary.json', text: JSON.stringify({ tracks: [{ artist: 'Daft Punk', track: 'Digital Love', album: 'Discovery' }],
  playlists: [{ name: 'Mix', items: [{ track: { trackName: 'Harder', artistName: 'Daft Punk' } }] }] }) });
assert.deepEqual(file.lists.map((l) => [l.name, l.songs.length]), [['Liked Songs', 1], ['Mix', 1]]);
file = mod.readFile({ name: 'list.txt', text: 'Daft Punk - One More Time\nnot a song\n' });
assert.deepEqual(file.lists, [{ name: 'list', songs: [{ title: 'One More Time', artist: 'Daft Punk' }] }]);
assert.deepEqual(mod.readFile({ name: 'x.txt', text: '' }).lists, []);

assert.equal(fetched, 0, 'nothing was fetched');
console.log('import module: all offline checks passed');
