/* @8spine-meta
 * type: MODULE
 * category: modules
 * featured: false
 * trusted: false
 * nsfw: false
 */

// Finds songs on Soulseek through your own slskd (github.com/slskd/slskd), and
// plays them once slskd has downloaded them. slskd keeps files in its downloads
// folder; share that folder on your home network (the share-music script from the
// Music Folder module does it) and type both addresses into this module's settings.
// Backroom lets this module reach those two addresses and nothing else, and puts
// your slskd API key only into requests to your slskd.

const AUDIO = ['mp3', 'm4a', 'aac', 'alac', 'flac', 'wav', 'aif', 'aiff', 'ogg', 'opus'];
const LOSSLESS = ['flac', 'alac', 'wav', 'aif', 'aiff'];
const SEARCH_SECONDS = 5;
const LONGEST_WAIT_MS = 9000;
const POLL_MS = 700;
const tries = {};

function wait(ms) {
    return new Promise(function (resolve) { setTimeout(resolve, ms); });
}

function setting(context, key) {
    const found = context && context.settings && context.settings[key];
    return found && typeof found.value === 'string' ? found.value : '';
}

function slskd(context) {
    const address = setting(context, 'slskd');
    if (!address) throw new Error('Type your slskd address in this module\'s settings first.');
    return address.replace(/\/+$/, '');
}

function apiKey(context) {
    const key = setting(context, 'apiKey');
    if (!key) throw new Error('Type your slskd API key in this module\'s settings first.');
    return key;
}

function downloads(context) {
    const address = setting(context, 'files');
    if (!address) throw new Error('Type the address of slskd\'s shared downloads folder in this module\'s settings.');
    return address.replace(/\/+$/, '');
}

async function api(context, method, path, body) {
    const res = await fetch(slskd(context) + '/api/v0/' + path, {
        method: method,
        headers: { 'X-API-Key': apiKey(context), 'Content-Type': 'application/json', Accept: 'application/json' },
        body: body === undefined ? undefined : JSON.stringify(body),
        timeout: 15000,
    });
    if (res.status === 401 || res.status === 403) throw new Error('slskd refused the API key. Check it in this module\'s settings.');
    if (res.status === 404) return null;
    if (res.status === 429) throw new Error('slskd is busy with another search. Try again in a moment.');
    if (!res.ok) throw new Error('slskd answered ' + res.status + '.');
    const text = await res.text();
    return text ? JSON.parse(text) : null;
}

function extension(name) {
    const dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.slice(dot + 1).toLowerCase();
}

function plain(text) {
    return String(text || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();
}

function tidy(name) {
    return String(name || '').replace(/\s*[([](?:19|20)\d{2}[)\]]\s*/g, ' ').replace(/\s*\[[^\]]*\]\s*/g, ' ').replace(/\s+/g, ' ').trim();
}

function describe(user, file) {
    const parts = String(file.filename || '').split(/[\\/]/).filter(Boolean);
    const base = parts[parts.length - 1] || '';
    let title = base.replace(/\.[^.]+$/, '').replace(/^\d{1,2}[-.]\d{1,3}\s*[-.]?\s+/, '').replace(/^\d{1,3}\s*[-.]?\s+/, '').trim();
    const parent = tidy(parts[parts.length - 2] || '');
    let artist = tidy(parts[parts.length - 3] || '');
    let album = parent;
    const pair = parent.indexOf(' - ');
    if (pair > 0) {
        artist = parent.slice(0, pair).trim();
        album = parent.slice(pair + 3).trim();
    }
    const inTitle = title.indexOf(' - ');
    if (inTitle > 0 && (!artist || plain(title.slice(0, inTitle)) === plain(artist))) {
        artist = title.slice(0, inTitle).trim();
        title = title.slice(inTitle + 3).trim();
    }
    return { title: title || base, artist: artist || 'Unknown Artist', album: album || null };
}

function points(response, file, prefers) {
    const ext = extension(file.filename || '');
    const lossless = LOSSLESS.indexOf(ext) >= 0;
    const bitrate = Number(file.bitRate) || 0;
    let score = 0;
    if (prefers === 'LOSSLESS') score += lossless ? 40 : Math.min(bitrate, 320) / 10;
    else score += lossless ? 20 : (bitrate >= 320 ? 40 : Math.min(bitrate, 320) / 10);
    if (response.hasFreeUploadSlot) score += 30;
    score -= Math.min(Number(response.queueLength) || 0, 50);
    score += Math.min((Number(response.uploadSpeed) || 0) / 100000, 20);
    return score;
}

function trackID(user, file) {
    return [encodeURIComponent(user), String(Number(file.size) || 0), encodeURIComponent(file.filename)].join('/');
}

function parseID(id) {
    const parts = String(id || '').split('/');
    if (parts.length !== 3) throw new Error('That isn\'t a Soulseek song.');
    return { user: decodeURIComponent(parts[0]), size: Number(parts[1]) || 0, file: decodeURIComponent(parts[2]) };
}

async function searchTracks(query, limit, context) {
    const text = String(query || '').trim();
    if (!text) return { tracks: [] };
    const started = await api(context, 'POST', 'searches', {
        searchText: text, searchTimeout: SEARCH_SECONDS, responseLimit: 60, fileLimit: 3000, filterResponses: true,
    });
    if (!started || !started.id) throw new Error('slskd didn\'t start the search.');
    const id = encodeURIComponent(started.id);
    const until = Date.now() + LONGEST_WAIT_MS;
    let search = started;
    while (!search.isComplete && Date.now() < until) {
        await wait(POLL_MS);
        search = (await api(context, 'GET', 'searches/' + id)) || search;
    }
    const responses = (await api(context, 'GET', 'searches/' + id + '/responses')) || [];
    api(context, 'DELETE', 'searches/' + id).catch(function () {});
    const prefers = setting(context, 'quality') || 'LOSSLESS';
    const best = {};
    responses.forEach(function (response) {
        if (!response || !response.username || !Array.isArray(response.files)) return;
        response.files.forEach(function (file) {
            if (!file || !file.filename || file.isLocked || AUDIO.indexOf(extension(file.filename)) < 0) return;
            const found = describe(response.username, file);
            const key = plain(found.artist) + '|' + plain(found.title);
            const score = points(response, file, prefers);
            if (best[key] && best[key].score >= score) return;
            best[key] = {
                score: score,
                track: {
                    id: trackID(response.username, file),
                    title: found.title,
                    artist: found.artist,
                    album: found.album,
                    duration: Number(file.length) || undefined,
                },
            };
        });
    });
    const words = plain(text).split(' ');
    const ranked = Object.keys(best).map(function (key) { return best[key]; });
    ranked.forEach(function (entry) {
        const title = plain(entry.track.title);
        if (words.every(function (word) { return (title + ' ' + plain(entry.track.artist)).indexOf(word) >= 0; })) entry.score += 50;
    });
    ranked.sort(function (a, b) { return b.score - a.score; });
    return { tracks: ranked.slice(0, limit || 25).map(function (entry) { return entry.track; }) };
}

async function transfer(context, song) {
    const user = await api(context, 'GET', 'transfers/downloads/' + encodeURIComponent(song.user));
    const files = [];
    ((user && user.directories) || []).forEach(function (directory) {
        (directory.files || []).forEach(function (file) { if (file && file.filename === song.file && !file.removed) files.push(file); });
    });
    files.sort(function (a, b) { return String(b.requestedAt || '').localeCompare(String(a.requestedAt || '')); });
    return files[0] || null;
}

async function located(context, song) {
    const parts = song.file.split(/[\\/]/).filter(Boolean);
    const name = parts[parts.length - 1];
    const parent = parts[parts.length - 2];
    const base = downloads(context);
    const places = [parent ? [parent, name] : null, [name], parent ? [song.user, parent, name] : null].filter(Boolean);
    for (const place of places) {
        const url = base + '/' + place.map(encodeURIComponent).join('/');
        const res = await fetch(url, { headers: { Range: 'bytes=0-0' }, timeout: 10000 }).catch(function () { return null; });
        if (res && (res.status === 206 || res.status === 200)) return url;
    }
    throw new Error('slskd finished "' + name + '", but it isn\'t in the downloads folder address in this module\'s settings.');
}

async function ready(trackIDText, context) {
    const song = parseID(trackIDText);
    const found = await transfer(context, song);
    const state = String((found && found.state) || '');
    if (/Succeeded/.test(state)) {
        delete tries[trackIDText];
        return { url: await located(context, song) };
    }
    if (!found || /Completed/.test(state)) {
        tries[trackIDText] = (tries[trackIDText] || 0) + 1;
        if (found && tries[trackIDText] > 2) {
            delete tries[trackIDText];
            throw new Error('Soulseek couldn\'t get this song (' + state.replace('Completed, ', '').toLowerCase() + '). Try another result.');
        }
        await api(context, 'POST', 'transfers/downloads/' + encodeURIComponent(song.user), [{ filename: song.file, size: song.size }]);
        return { pending: true, retryAfter: 2, progress: 0 };
    }
    return {
        pending: true,
        retryAfter: /Queued/.test(state) ? 5 : 2,
        progress: Math.max(0, Math.min(1, (Number(found.percentComplete) || 0) / 100)),
    };
}

async function getTrackStreamUrl(id, quality, context) {
    const answer = await ready(id, context);
    return answer.pending ? answer : { streamUrl: answer.url };
}

async function getTrackDownloadUrl(id, quality, context) {
    const answer = await ready(id, context);
    return answer.pending ? answer : { downloadUrl: answer.url };
}

return {
    id: 'soulseek',
    name: 'Soulseek',
    version: '1.0.0',
    author: 'Backroom',
    description: 'Finds songs on Soulseek through your own slskd and plays them once slskd has them.',
    type: 'MODULE',
    hosts: [],
    searchTracks: searchTracks,
    getTrackStreamUrl: getTrackStreamUrl,
    getTrackDownloadUrl: getTrackDownloadUrl,
    settings: {
        slskd: {
            label: 'slskd address',
            type: 'server',
            description: 'Where slskd runs, like http://192.168.1.20:5030 or https://slskd.example.com.',
        },
        apiKey: {
            label: 'slskd API key',
            type: 'secret',
            sendsTo: ['slskd'],
            description: 'An API key from slskd\'s settings (web.authentication.api_keys). It stays sealed on this iPhone and is sent only to your slskd.',
        },
        files: {
            label: 'Downloads folder address',
            type: 'server',
            description: 'slskd\'s downloads folder shared on your network, like the address the share-music script shows.',
        },
        quality: {
            label: 'Prefer',
            type: 'selector',
            options: [{ label: 'Lossless first', value: 'LOSSLESS' }, { label: 'MP3 320 first', value: 'HIGH' }],
            defaultValue: 'LOSSLESS',
        },
    },
};
