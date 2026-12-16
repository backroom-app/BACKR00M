/* @8spine-meta
 * type: COVERS
 * category: modules
 * featured: false
 * trusted: false
 * nsfw: false
 */

// Album covers from the Cover Art Archive, found through MusicBrainz.
// getCovers({ album, artist, year, mbid }) answers ranked covers on this module's own servers;
// Backroom downloads them itself, within its own size limits.

const UA = 'Backroom/1.0 ( https://joinbackroom.app )';
const MB = 'https://musicbrainz.org/ws/2/';
const CAA = 'https://coverartarchive.org/';
const MB_GAP_MS = 1100;
const MOST_RELEASES = 6;

let lastMusicBrainz = 0;

function q(params) {
    return Object.keys(params)
        .filter(function (k) { return params[k] !== undefined && params[k] !== null; })
        .map(function (k) { return encodeURIComponent(k) + '=' + encodeURIComponent(params[k]); })
        .join('&');
}

function wait(ms) {
    return new Promise(function (resolve) { setTimeout(resolve, ms); });
}

async function getJSON(url, timeoutMs) {
    var timer;
    var timeout = new Promise(function (resolve) { timer = setTimeout(function () { resolve(null); }, timeoutMs || 10000); });
    try {
        var res = await Promise.race([fetch(url, { headers: { 'User-Agent': UA, 'Accept': 'application/json' } }).catch(function () { return null; }), timeout]);
        if (!res || !res.ok) return null;
        return JSON.parse(await res.text());
    } catch (e) {
        return null;
    } finally { clearTimeout(timer); }
}

async function musicBrainz(path, params) {
    var since = Date.now() - lastMusicBrainz;
    if (since < MB_GAP_MS) await wait(MB_GAP_MS - since);
    lastMusicBrainz = Date.now();
    return getJSON(MB + path + '?' + q(Object.assign({ fmt: 'json' }, params)));
}

function phrase(text) {
    return '"' + String(text || '').replace(/["\\]/g, ' ').trim() + '"';
}

function https(url) {
    return typeof url === 'string' ? url.replace(/^http:\/\//i, 'https://') : null;
}

function yearOf(date) {
    var m = /^(\d{4})/.exec(String(date || ''));
    return m ? Number(m[1]) : null;
}

async function releases(input) {
    if (input.mbid) return [{ id: String(input.mbid), title: input.album || '', date: '' }];
    var album = String(input.album || '').trim();
    if (!album) return [];
    var query = 'release:' + phrase(album) + (input.artist ? ' AND artist:' + phrase(input.artist) : '');
    var j = await musicBrainz('release/', { query: query, limit: '15' });
    var found = (j && Array.isArray(j.releases) ? j.releases : []).filter(function (r) { return r && r.id && (r.score == null || r.score >= 80); });
    var year = Number(input.year) || null;
    found.sort(function (a, b) {
        var ay = yearOf(a.date), by = yearOf(b.date);
        var aw = (year && ay === year ? 0 : 1), bw = (year && by === year ? 0 : 1);
        return aw - bw || (b.score || 0) - (a.score || 0);
    });
    var seenGroups = {};
    var picked = [];
    found.forEach(function (r) {
        var group = r['release-group'] && r['release-group'].id;
        var key = group ? group + '|' + (r.country || '') + '|' + yearOf(r.date) : r.id;
        if (seenGroups[key] || picked.length >= MOST_RELEASES) return;
        seenGroups[key] = true;
        picked.push({ id: r.id, title: r.title || album, date: r.date || '' });
    });
    return picked;
}

async function getCovers(input) {
    input = input || {};
    var list = await releases(input);
    var out = [];
    for (var i = 0; i < list.length; i++) {
        var release = list[i];
        var j = await getJSON(CAA + 'release/' + encodeURIComponent(release.id));
        var images = j && Array.isArray(j.images) ? j.images : [];
        images.forEach(function (image) {
            var url = https(image.image);
            if (!url) return;
            var thumbs = image.thumbnails || {};
            var types = Array.isArray(image.types) ? image.types.map(function (t) { return String(t).toLowerCase(); }) : [];
            var year = yearOf(release.date);
            out.push({
                url: url,
                thumb: https(thumbs['500'] || thumbs.large || thumbs['250'] || thumbs.small) || url,
                kind: image.front || types.indexOf('front') >= 0 ? 'front' : (types[0] || 'other'),
                release: release.title + (year ? ' (' + year + ')' : ''),
                source: 'Cover Art Archive',
            });
        });
    }
    return out;
}

return {
    id: 'backroom-covers',
    name: 'Cover Art',
    version: '1.0.0',
    author: 'Backroom',
    description: 'Sharper and other album covers from the Cover Art Archive (MusicBrainz).',
    type: 'COVERS',
    hosts: ['musicbrainz.org', 'coverartarchive.org', 'archive.org'],
    getCovers: getCovers,
};
