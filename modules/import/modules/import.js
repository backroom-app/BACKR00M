/* @8spine-meta
 * type: IMPORT
 * category: modules
 * featured: false
 * trusted: false
 * nsfw: false
 */

// Reads playlists and liked songs for Backroom's Import Library.
// This module never makes a request and never sees a sign-in: it only says which pages to read
// (readPage answers with `next`) and reads what Backroom brings back. Backroom checks every
// request (the service's own server, reading only) and makes it with the sign-in it holds.

const SPOTIFY = 'https://api.spotify.com/v1/';
const YTM_BROWSE = 'https://music.youtube.com/youtubei/v1/browse';
const LIKED_SPOTIFY = 'Liked Songs';
const LIKED_YTM = 'Liked Music';
const MOST_PLAYLISTS = 300;

function clean(text) {
    return typeof text === 'string' ? text.replace(/\s+/g, ' ').trim() : '';
}

function parse(body) {
    try { return JSON.parse(body); } catch (e) { return null; }
}

function step(id, url, body) {
    return body == null ? { id: id, url: url } : { id: id, url: url, method: 'POST', body: JSON.stringify(body) };
}

// ---------- Spotify (Web API, read with the token Backroom caught) ----------

function spotifyNext(json, id) {
    var next = json && typeof json.next === 'string' && json.next.indexOf(SPOTIFY) === 0 ? json.next : null;
    return next ? [step(id, next)] : [];
}

function spotifySongs(json) {
    var items = json && Array.isArray(json.items) ? json.items : [];
    return items.map(function (row) {
        var track = row && row.track;
        if (!track || (track.type || 'track') !== 'track') return null;
        var artists = (track.artists || []).map(function (a) { return clean(a && a.name); }).filter(Boolean);
        var title = clean(track.name);
        if (!title || !artists.length) return null;
        return { title: title, artist: artists.join(', '), album: clean(track.album && track.album.name) || null };
    }).filter(Boolean);
}

function readSpotify(request, status, body) {
    if (!request) {
        return { lists: [], next: [step('liked', SPOTIFY + 'me/tracks?limit=50'), step('playlists', SPOTIFY + 'me/playlists?limit=50')] };
    }
    var json = status === 200 ? parse(body) : null;
    if (!json || json.error) return { lists: [], next: [] };
    if (request.id === 'playlists') {
        var lists = (json.items || []).filter(function (p) { return p && /^[A-Za-z0-9]+$/.test(p.id || '') && clean(p.name); })
            .slice(0, MOST_PLAYLISTS)
            .map(function (p) { return step('list:' + clean(p.name), SPOTIFY + 'playlists/' + p.id + '/tracks?limit=100'); });
        return { lists: [], next: lists.concat(spotifyNext(json, 'playlists')) };
    }
    var name = request.id === 'liked' ? LIKED_SPOTIFY : request.id.slice('list:'.length);
    return { lists: [{ name: name, songs: spotifySongs(json) }], next: spotifyNext(json, request.id) };
}

// ---------- Spotify sign-in (Exportify's public app key; Backroom opens the page and makes the trade) ----------

// Exportify (exportify.app) is a free open-source tool whose Spotify app is open to everyone. Backroom opens
// Spotify's own sign-in with Exportify's app key, adds its own PKCE code and state, catches Spotify's answer
// on its way to exportify.app before that page loads, and trades the code at Spotify's token server itself.
// This module never sees the code or the token. If Exportify's key or Spotify's pages change, change them here.
const EXPORTIFY_APP = '9950ac751e34487dbbe027c4fd7f8e99';

const SIGN_IN = {
    spotify: {
        catch: 'code',
        open: 'https://accounts.spotify.com/authorize',
        params: {
            response_type: 'code',
            client_id: EXPORTIFY_APP,
            scope: 'playlist-read-private playlist-read-collaborative user-library-read',
        },
        redirect: 'https://exportify.app/',
        token: 'https://accounts.spotify.com/api/token',
        fields: { client_id: EXPORTIFY_APP, grant_type: 'authorization_code' },
        shows: ['accounts.spotify.com', 'challenge.spotify.com', 'appleid.apple.com'],
    },
};

function signIn(asked) {
    var service = asked && asked.service;
    return Object.prototype.hasOwnProperty.call(SIGN_IN, service) ? SIGN_IN[service] : null;
}

// ---------- YouTube Music (its own browse call, made by Backroom inside the signed-in page) ----------

function walk(node, visit) {
    if (Array.isArray(node)) { node.forEach(function (v) { walk(v, visit); }); return; }
    if (node && typeof node === 'object') {
        visit(node);
        Object.keys(node).forEach(function (k) { walk(node[k], visit); });
    }
}

function runs(value) {
    return value && Array.isArray(value.runs) ? value.runs : [];
}

function runText(value) {
    return clean(runs(value).map(function (r) { return r.text || ''; }).join(''));
}

function browseID(endpoint) {
    return endpoint && endpoint.browseEndpoint && endpoint.browseEndpoint.browseId;
}

function continuation(root) {
    var token = null;
    walk(root, function (node) {
        if (token) return;
        if (node.nextContinuationData && node.nextContinuationData.continuation) token = node.nextContinuationData.continuation;
        else if (node.continuationCommand && node.continuationCommand.token) token = node.continuationCommand.token;
    });
    return token;
}

function ytmSong(row) {
    var columns = (row.flexColumns || []).map(function (c) { return c && c.musicResponsiveListItemFlexColumnRenderer && c.musicResponsiveListItemFlexColumnRenderer.text; });
    if (columns.length < 2) return null;
    var title = runText(columns[0]);
    if (!title) return null;
    var second = runs(columns[1]);
    var artists = second.filter(function (r) { return (browseID(r.navigationEndpoint) || '').indexOf('UC') === 0; }).map(function (r) { return clean(r.text); });
    if (!artists.length && second.length === 1 && clean(second[0].text)) artists = [clean(second[0].text)];
    if (!artists.length) return null;
    var album = null;
    columns.slice(1).forEach(function (c) {
        runs(c).forEach(function (r) { if ((browseID(r.navigationEndpoint) || '').indexOf('MPRE') === 0) album = clean(r.text); });
    });
    return { title: title, artist: artists.join(', '), album: album };
}

function readYouTubeMusic(request, status, body) {
    if (!request) {
        return { lists: [], next: [step('list:' + LIKED_YTM, YTM_BROWSE, { browseId: 'VLLM' }), step('playlists', YTM_BROWSE, { browseId: 'FEmusic_liked_playlists' })] };
    }
    var root = status === 200 ? parse(body) : null;
    if (!root || root.error) return { lists: [], next: [] };
    var more = continuation(root);
    if (request.id === 'playlists') {
        var next = [];
        walk(root, function (node) {
            var tile = node.musicTwoRowItemRenderer;
            if (!tile) return;
            var id = browseID(tile.navigationEndpoint) || '';
            var title = runText(tile.title);
            if (id.indexOf('VL') === 0 && id !== 'VLSE' && id !== 'VLLM' && title && next.length < MOST_PLAYLISTS) next.push(step('list:' + title, YTM_BROWSE, { browseId: id }));
        });
        if (more) next.push(step('playlists', YTM_BROWSE, { continuation: more }));
        return { lists: [], next: next };
    }
    var songs = [];
    walk(root, function (node) {
        if (node.musicResponsiveListItemRenderer) {
            var song = ytmSong(node.musicResponsiveListItemRenderer);
            if (song) songs.push(song);
        }
    });
    return { lists: [{ name: request.id.slice('list:'.length), songs: songs }], next: more ? [step(request.id, YTM_BROWSE, { continuation: more })] : [] };
}

// ---------- Export files (Spotify, Exportify, TuneMyMusic, Soundiiz, Takeout, Apple) ----------

const TITLE_KEYS = ['track name', 'song title', 'song name', 'track title', 'title', 'song', 'track', 'trackname', 'name'];
const ARTIST_KEYS = ['artist name(s)', 'artist names', 'artist name', 'artist name 1', 'artist(s)', 'artists', 'artist', 'artistname', 'creator'];
const ALBUM_KEYS = ['album name', 'album title', 'album', 'albumname', 'release'];
const LIST_KEYS = ['playlist name', 'playlist title', 'playlist'];

function listName(fileName) {
    var base = String(fileName || '').replace(/\.[^.]*$/, '').replace(/_/g, ' ').trim();
    return base || 'Imported';
}

function csvRows(text) {
    var first = text.split(/\r?\n/)[0] || '';
    var separator = [',', ';', '\t'].reduce(function (best, c) { return first.split(c).length > first.split(best).length ? c : best; }, ',');
    var rows = [], row = [], field = '', quoted = false;
    var chars = text + '\n';
    for (var i = 0; i < chars.length; i++) {
        var c = chars[i];
        if (quoted) {
            if (c === '"') { if (chars[i + 1] === '"') { field += '"'; i++; } else quoted = false; } else field += c;
        } else if (c === '"') quoted = true;
        else if (c === separator) { row.push(field); field = ''; }
        else if (c === '\n' || c === '\r') {
            if (c === '\r' && chars[i + 1] === '\n') i++;
            row.push(field); field = '';
            if (row.some(function (f) { return f.trim(); })) rows.push(row);
            row = [];
        } else field += c;
    }
    return rows;
}

function column(header, keys) {
    for (var i = 0; i < keys.length; i++) { var at = header.indexOf(keys[i]); if (at >= 0) return at; }
    return -1;
}

function fromCSV(text, name) {
    var rows = csvRows(text);
    if (!rows.length) return [];
    var header = rows[0].map(function (h) { return h.trim().toLowerCase(); });
    var title = column(header, TITLE_KEYS), artist = column(header, ARTIST_KEYS);
    if (title < 0 || artist < 0) return [];
    var album = column(header, ALBUM_KEYS), list = column(header, LIST_KEYS);
    var order = [], grouped = {};
    rows.slice(1).forEach(function (row) {
        var cell = function (i) { return i >= 0 && i < row.length ? row[i].trim() : ''; };
        if (!cell(title) || !cell(artist)) return;
        var listTitle = cell(list) || name;
        if (!grouped[listTitle]) { grouped[listTitle] = []; order.push(listTitle); }
        grouped[listTitle].push({ title: cell(title), artist: cell(artist), album: cell(album) || null });
    });
    return order.map(function (n) { return { name: n, songs: grouped[n] }; });
}

function fromLines(text, name) {
    var songs = text.split(/\r?\n/).map(function (line) {
        var parts = line.split(' - ');
        if (parts.length < 2) return null;
        var artist = parts[0].trim(), title = parts.slice(1).join(' - ').trim();
        return artist && title ? { title: title, artist: artist } : null;
    }).filter(Boolean);
    return [{ name: name, songs: songs }];
}

function pick(entry, keys) {
    for (var i = 0; i < keys.length; i++) { var v = entry[keys[i]]; if (typeof v === 'string' && v.trim()) return v.trim(); }
    return null;
}

function jsonSong(entry) {
    var inner = entry && typeof entry.track === 'object' && entry.track ? entry.track : entry;
    if (!inner || typeof inner !== 'object') return null;
    var title = pick(inner, ['trackName', 'track', 'Title', 'title', 'Song Name', 'name', 'Name']);
    var artist = pick(inner, ['artistName', 'artist', 'Artist', 'Artist Name', 'artists']);
    return title && artist ? { title: title, artist: artist, album: pick(inner, ['albumName', 'album', 'Album', 'Album Name']) } : null;
}

function fromJSON(json, name) {
    if (Array.isArray(json)) return [{ name: name, songs: json.map(jsonSong).filter(Boolean) }];
    if (!json || typeof json !== 'object') return [];
    var lists = [];
    if (Array.isArray(json.tracks)) lists.push({ name: LIKED_SPOTIFY, songs: json.tracks.map(jsonSong).filter(Boolean) });
    if (Array.isArray(json.playlists)) {
        json.playlists.forEach(function (p) {
            lists.push({ name: pick(p, ['name', 'title']) || name, songs: (p.items || []).map(jsonSong).filter(Boolean) });
        });
    }
    return lists;
}

function readFile(input) {
    var text = String(input && input.text || '');
    var name = listName(input && input.name);
    var json = parse(text);
    var lists = json != null && typeof json === 'object' ? fromJSON(json, name) : fromCSV(text, name);
    if (!lists.length && (json == null || typeof json !== 'object')) lists = fromLines(text, name);
    return { lists: lists.filter(function (l) { return l.songs.length; }) };
}

// ---------- What Backroom calls ----------

function readPage(input) {
    var service = input && input.service;
    var request = input && input.request || null;
    var status = Number(input && input.status) || 0;
    var body = String(input && input.body || '');
    if (service === 'spotify') return readSpotify(request, status, body);
    if (service === 'youtubeMusic') return readYouTubeMusic(request, status, body);
    return { lists: [], next: [] };
}

return {
    id: 'backroom-import',
    name: 'Import',
    version: '1.1.0',
    author: 'Backroom',
    description: 'Says where to sign in to Spotify, and reads your playlists and liked songs from Spotify, YouTube Music and export files for Import Library.',
    type: 'IMPORT',
    hosts: ['api.spotify.com', 'accounts.spotify.com', 'music.youtube.com'],
    signIn: signIn,
    readPage: readPage,
    readFile: readFile,
};
