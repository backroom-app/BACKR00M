/* @8spine-meta
 * type: MODULE
 * category: modules
 * featured: false
 * trusted: false
 * nsfw: false
 */

// Plays the music in a folder shared from your own computer (a Mac, a PC or a
// home server). The folder is shared over your home network by any web server
// that lists folders as JSON, like the share-music.command script next to this
// module, which uses Caddy. Backroom lets this module reach only the address you
// type into its settings.

const AUDIO = ['mp3', 'm4a', 'aac', 'alac', 'flac', 'wav', 'aif', 'aiff', 'caf', 'ogg', 'opus'];
const COVERS = ['cover.jpg', 'cover.jpeg', 'cover.png', 'folder.jpg', 'folder.jpeg', 'folder.png', 'front.jpg', 'front.png'];
const FRESH_MS = 10 * 60 * 1000;
const MOST_FOLDERS = 5000;
const MOST_DEPTH = 8;
const AT_ONCE = 4;
const NO_ADDRESS = 'Type your music folder address in this module\'s settings first.';

let index = null;

function address(context) {
    const setting = context && context.settings && context.settings.folder;
    const value = setting && typeof setting.value === 'string' ? setting.value : '';
    if (!value) throw new Error(NO_ADDRESS);
    return value.replace(/\/+$/, '');
}

function link(base, parts) {
    return base + '/' + parts.map(encodeURIComponent).join('/');
}

function extension(name) {
    const dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.slice(dot + 1).toLowerCase();
}

async function listing(base, parts) {
    const res = await fetch(link(base, parts) + (parts.length ? '/' : ''), { headers: { Accept: 'application/json' }, timeout: 15000 });
    if (res.status === 404) throw new Error('Your music folder answered "not found". Check the address, key included, in this module\'s settings.');
    if (!res.ok) throw new Error('Your music folder answered ' + res.status + '.');
    const rows = JSON.parse(await res.text());
    if (!Array.isArray(rows)) throw new Error('That address doesn\'t list a folder as JSON. Use the share-music script or Caddy with file_server browse.');
    return rows;
}

async function walk(base) {
    const tracks = [];
    const covers = {};
    let waiting = [[]];
    let folders = 0;
    while (waiting.length && folders < MOST_FOLDERS) {
        const batch = waiting.splice(0, AT_ONCE);
        folders += batch.length;
        const answers = await Promise.all(batch.map(function (parts) {
            return listing(base, parts).then(function (rows) { return { parts: parts, rows: rows }; });
        }));
        answers.forEach(function (answer) {
            answer.rows.forEach(function (row) {
                if (!row || typeof row.name !== 'string') return;
                const name = row.name.replace(/\/$/, '');
                if (!name || name.charAt(0) === '.') return;
                const parts = answer.parts.concat([name]);
                if (row.is_dir) {
                    if (parts.length <= MOST_DEPTH) waiting.push(parts);
                } else if (AUDIO.indexOf(extension(name)) >= 0) {
                    tracks.push(parts);
                } else if (COVERS.indexOf(name.toLowerCase()) >= 0) {
                    const folder = answer.parts.join('/');
                    if (!covers[folder]) covers[folder] = parts;
                }
            });
        });
    }
    return { base: base, at: Date.now(), tracks: tracks.map(function (parts) { return describe(parts, covers); }) };
}

function plain(text) {
    return String(text || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}

function describe(parts, covers) {
    const file = parts[parts.length - 1];
    let title = file.replace(/\.[^.]+$/, '').replace(/^\d{1,2}[-.]\d{1,3}\s*[-.]?\s+/, '').replace(/^\d{1,3}\s*[-.]?\s+/, '').trim() || file;
    const album = parts.length >= 2 ? parts[parts.length - 2].replace(/\s*[([]\d{4}[)\]]\s*$/, '').trim() : '';
    let artist = parts.length >= 3 ? parts[parts.length - 3] : '';
    const split = title.indexOf(' - ');
    if (!artist && split > 0) {
        artist = title.slice(0, split).trim();
        title = title.slice(split + 3).trim();
    }
    const folder = parts.slice(0, -1).join('/');
    return {
        id: parts.join('/'),
        parts: parts,
        title: title,
        artist: artist || 'Unknown Artist',
        album: album || null,
        cover: covers[folder] || null,
        words: plain([artist, album, title, parts.join(' ')].join(' ')),
    };
}

async function tracks(base) {
    if (index && index.base === base && Date.now() - index.at < FRESH_MS) return index.tracks;
    index = await walk(base);
    return index.tracks;
}

function score(track, words) {
    const title = plain(track.title);
    const artist = plain(track.artist);
    let points = 0;
    words.forEach(function (word) {
        if (title === word) points += 4;
        else if (title.indexOf(word) >= 0) points += 2;
        if (artist.indexOf(word) >= 0) points += 1;
    });
    return points;
}

async function searchTracks(query, limit, context) {
    const base = address(context);
    const words = plain(query).split(/\s+/).filter(Boolean);
    if (!words.length) return { tracks: [] };
    const found = (await tracks(base)).filter(function (track) {
        return words.every(function (word) { return track.words.indexOf(word) >= 0; });
    });
    found.sort(function (a, b) { return score(b, words) - score(a, words) || a.id.localeCompare(b.id); });
    return {
        tracks: found.slice(0, limit || 25).map(function (track) {
            return {
                id: track.id,
                title: track.title,
                artist: track.artist,
                album: track.album,
                artwork: track.cover ? link(base, track.cover) : undefined,
            };
        }),
    };
}

function fileLink(trackID, context) {
    const parts = String(trackID || '').split('/');
    if (!parts.length || parts.some(function (part) { return !part || part === '.' || part === '..'; })) {
        throw new Error('That song isn\'t in your music folder.');
    }
    return link(address(context), parts);
}

async function getTrackStreamUrl(trackID, quality, context) {
    return { streamUrl: fileLink(trackID, context) };
}

async function getTrackDownloadUrl(trackID, quality, context) {
    return { downloadUrl: fileLink(trackID, context) };
}

return {
    id: 'music-folder',
    name: 'Music Folder',
    version: '1.0.0',
    author: 'Backroom',
    description: 'Plays the music in a folder shared from your own computer on your home network.',
    type: 'MODULE',
    hosts: [],
    searchTracks: searchTracks,
    getTrackStreamUrl: getTrackStreamUrl,
    getTrackDownloadUrl: getTrackDownloadUrl,
    settings: {
        folder: {
            label: 'Music folder address',
            type: 'server',
            description: 'The address the share-music script shows on your computer, like http://my-mac.local:8080/abc123. Backroom lets this module reach this address and nothing else.',
        },
    },
};
