/* @8spine-meta
 * type: SCROBBLE
 * category: modules
 * featured: false
 * trusted: false
 * nsfw: false
 */

// Sends the songs you play to Last.fm and ListenBrainz.
// Backroom decides when a play counts and keeps the queue; this module only speaks each service's API.
// Keys arrive as stand-ins: Backroom puts the real values in only for that service's own server.

const LASTFM = 'https://ws.audioscrobbler.com/2.0/';
const LISTENBRAINZ = 'https://api.listenbrainz.org/1/submit-listens';
const TIMEOUT_MS = 15000;

function text(value) {
    return value == null ? '' : String(value);
}

function setting(context, key) {
    var s = context && context.settings && context.settings[key];
    return s && typeof s.value === 'string' && s.value.trim() ? s.value.trim() : null;
}

function credential(context, key) {
    var c = context && context.credentials && context.credentials[key];
    return typeof c === 'string' && c ? c : null;
}

async function send(url, options) {
    var timer;
    var timeout = new Promise(function (resolve) { timer = setTimeout(function () { resolve(null); }, TIMEOUT_MS); });
    try {
        var res = await Promise.race([fetch(url, options).catch(function () { return null; }), timeout]);
        if (!res) return null;
        var body = null;
        try { body = JSON.parse(await res.text()); } catch (e) { body = null; }
        return { status: res.status, body: body };
    } finally { clearTimeout(timer); }
}

async function md5Hex(input) {
    var bytes = new TextEncoder().encode(input);
    var digest = await crypto.subtle.digest('MD5', bytes);
    return Array.prototype.map.call(new Uint8Array(digest), function (b) { return (b + 256).toString(16).slice(1); }).join('');
}

// ---------- Last.fm (Audioscrobbler 2.0) ----------

function lastFMKeys(context) {
    var key = credential(context, 'lastfmKey'), secret = credential(context, 'lastfmSecret'), session = credential(context, 'lastfmSession');
    return key && secret && session ? { key: key, secret: secret, session: session } : null;
}

async function lastFM(method, params, keys) {
    var all = Object.assign({}, params, { method: method, api_key: keys.key, sk: keys.session });
    var names = Object.keys(all).sort();
    var signing = names.map(function (k) { return k + all[k]; }).join('') + keys.secret;
    all.api_sig = await md5Hex(signing);
    all.format = 'json';
    var body = Object.keys(all).map(function (k) { return encodeURIComponent(k) + '=' + encodeURIComponent(all[k]); }).join('&');
    return send(LASTFM, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: body });
}

function lastFMAnswer(reply, asked) {
    if (!reply) return null;
    var body = reply.body || {};
    if (body.error != null) {
        var code = Number(body.error);
        if (code === 9) return { signedOut: true };
        if (code === 11 || code === 16 || code === 29) return { retry: true };
        return { rejected: true };
    }
    if (reply.status >= 500 || reply.status === 429) return { retry: true };
    if (reply.status !== 200) return { rejected: true };
    var attr = body.scrobbles && body.scrobbles['@attr'];
    if (!attr) return asked == null ? { accepted: 0 } : null;
    return { accepted: Number(attr.accepted) || 0, ignored: Number(attr.ignored) || 0 };
}

function lastFMPlay(play, i) {
    var out = {};
    var suffix = i == null ? '' : '[' + i + ']';
    out['artist' + suffix] = text(play.artist);
    out['track' + suffix] = text(play.track);
    if (i != null) out['timestamp' + suffix] = text(play.timestamp);
    if (play.album) out['album' + suffix] = text(play.album);
    if (play.albumArtist) out['albumArtist' + suffix] = text(play.albumArtist);
    if (i == null && play.duration) out.duration = text(play.duration);
    return out;
}

// ---------- ListenBrainz ----------

function listen(play, withTime) {
    var info = { media_player: 'Backroom', submission_client: 'Backroom' };
    if (play.duration) info.duration_ms = Number(play.duration) * 1000;
    var meta = { artist_name: text(play.artist), track_name: text(play.track), additional_info: info };
    if (play.album) meta.release_name = text(play.album);
    var out = { track_metadata: meta };
    if (withTime) out.listened_at = Number(play.timestamp);
    return out;
}

async function listenBrainz(type, listens, token) {
    var reply = await send(LISTENBRAINZ, {
        method: 'POST',
        headers: { 'Authorization': 'Token ' + token, 'Content-Type': 'application/json' },
        body: JSON.stringify({ listen_type: type, payload: listens }),
    });
    if (!reply) return null;
    if (reply.status === 200) return { accepted: listens.length, ignored: 0 };
    if (reply.status === 401) return { signedOut: true };
    if (reply.status === 429 || reply.status >= 500) return { retry: true };
    return { rejected: true };
}

// ---------- What Backroom calls ----------

function scrobbleTargets(context) {
    return [
        { id: 'lastfm', name: 'Last.fm', ready: false },
        { id: 'listenbrainz', name: 'ListenBrainz', ready: !!setting(context, 'listenbrainzToken') },
    ];
}

async function nowPlaying(input, context) {
    var target = input && input.target, play = input && input.play;
    if (!play) return null;
    if (target === 'lastfm') {
        var keys = lastFMKeys(context);
        return keys ? lastFMAnswer(await lastFM('track.updateNowPlaying', lastFMPlay(play, null), keys), null) : null;
    }
    if (target === 'listenbrainz') {
        var token = setting(context, 'listenbrainzToken');
        return token ? listenBrainz('playing_now', [listen(play, false)], token) : null;
    }
    return null;
}

async function scrobble(input, context) {
    var target = input && input.target;
    var plays = input && Array.isArray(input.plays) ? input.plays.slice(0, 50) : [];
    if (!plays.length) return null;
    if (target === 'lastfm') {
        var keys = lastFMKeys(context);
        if (!keys) return null;
        var params = {};
        plays.forEach(function (play, i) { Object.assign(params, lastFMPlay(play, i)); });
        return lastFMAnswer(await lastFM('track.scrobble', params, keys), plays.length);
    }
    if (target === 'listenbrainz') {
        var token = setting(context, 'listenbrainzToken');
        if (!token) return { signedOut: true };
        return listenBrainz(plays.length === 1 ? 'single' : 'import', plays.map(function (p) { return listen(p, true); }), token);
    }
    return null;
}

return {
    id: 'backroom-scrobble',
    name: 'Scrobbling',
    version: '1.0.0',
    author: 'Backroom',
    description: 'Sends the songs you play to Last.fm and ListenBrainz.',
    type: 'SCROBBLE',
    hosts: ['ws.audioscrobbler.com', 'api.listenbrainz.org'],
    scrobbleTargets: scrobbleTargets,
    nowPlaying: nowPlaying,
    scrobble: scrobble,
    settings: {
        listenbrainzToken: {
            label: 'ListenBrainz user token',
            type: 'secret',
            sendsTo: ['api.listenbrainz.org'],
            description: 'Sends the songs you play to ListenBrainz. Copy your user token from listenbrainz.org/settings. It stays on this phone and is sent only to api.listenbrainz.org.',
        },
    },
};
