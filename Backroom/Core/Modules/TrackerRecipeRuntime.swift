import Foundation

enum TrackerRecipeRuntime {
    static let code = #"""
    function clean(s) { return String(s == null ? '' : s).replace(/\r/g, '').trim(); }

    function pick(value, path) {
        if (path == null || path === '') return value;
        return String(path).split('.').reduce(function (v, key) {
            if (v == null) return null;
            if (Array.isArray(v) && /^\d+$/.test(key)) return v[parseInt(key, 10)];
            return v[key] == null ? null : v[key];
        }, value);
    }

    function text(value) {
        if (value == null) return null;
        if (typeof value === 'object') return null;
        const t = clean(value);
        return t ? t : null;
    }

    function fill(template, id) {
        return String(template).split('{id}').join(encodeURIComponent(id == null ? '' : id));
    }

    async function load(url) {
        const res = await Promise.race([fetch(url), new Promise(function (r) { setTimeout(function () { r(null); }, 15000); })]);
        if (!res) throw new Error(url + " didn't answer in time.");
        if (res.status < 200 || res.status >= 300) throw new Error(url + ' answered with error ' + res.status + '.');
        return res.text();
    }

    function parseTable(body) {
        body = String(body || '').replace(/^﻿/, '');
        const firstLine = body.split('\n')[0] || '';
        const sep = firstLine.split('\t').length > firstLine.split(',').length ? '\t' : ',';
        const rows = [];
        let row = [], cell = '', quoted = false;
        for (let i = 0; i < body.length; i++) {
            const c = body[i];
            if (quoted) {
                if (c === '"') { if (body[i + 1] === '"') { cell += '"'; i++; } else quoted = false; } else cell += c;
            } else if (c === '"' && cell === '') quoted = true;
            else if (c === sep) { row.push(cell); cell = ''; }
            else if (c === '\n') { row.push(cell); rows.push(row); row = []; cell = ''; }
            else if (c !== '\r') cell += c;
        }
        if (cell !== '' || row.length) { row.push(cell); rows.push(row); }
        return rows.map(function (r) { return r.map(clean); });
    }

    function tableObjects(body) {
        const rows = parseTable(body);
        const header = (rows[0] || []).map(function (h) { return h.toLowerCase(); });
        return rows.slice(1).filter(function (r) { return r.some(Boolean); }).map(function (r) {
            const o = {};
            header.forEach(function (h, i) { if (h) o[h] = r[i] == null ? '' : r[i]; });
            return o;
        });
    }

    function field(row, name) {
        if (name == null) return null;
        if (typeof row !== 'object' || row == null) return null;
        const direct = pick(row, name);
        if (direct != null) return direct;
        return row[String(name).toLowerCase()] == null ? null : row[String(name).toLowerCase()];
    }

    const URL_RE = /https?:\/\/[^\s"'<>,]+/g;

    function linksOf(value, linkField) {
        const out = [];
        function add(u) {
            u = clean(u).replace(/[).\]]+$/, '');
            if (/^https?:\/\//.test(u) && !out.some(function (l) { return l.url === u; })) out.push({ url: u });
        }
        (Array.isArray(value) ? value : [value]).forEach(function (v) {
            if (v == null) return;
            if (typeof v === 'object') { const u = text(field(v, linkField || 'url')); if (u) add(u); return; }
            (String(v).match(URL_RE) || []).forEach(add);
        });
        return out;
    }

    const TRACK_FIELDS = [
        ['notes', 'notes'], ['length', 'track_length'], ['fileDate', 'file_date'], ['leakDate', 'leak_date'],
        ['availableLength', 'available_length'], ['quality', 'quality'], ['type', 'type'], ['image', 'image'],
    ];

    function track(row, map) {
        const name = text(field(row, map.name || 'name'));
        if (!name) return null;
        const out = { name: { raw: name, title: name.split('\n')[0], credits: [] }, links: linksOf(field(row, map.links || 'links'), map.link) };
        TRACK_FIELDS.forEach(function (f) {
            const v = text(field(row, map[f[0]]));
            if (map[f[0]] != null && v) out[f[1]] = v;
        });
        return out;
    }

    function eraOf(row, map, tracks) {
        const out = { name: text(field(row, map.name || 'name')) || 'Tracks', tracks: tracks };
        [['description', 'description'], ['image', 'cover_art'], ['color', 'color'], ['timeline', 'timeline']].forEach(function (f) {
            const v = text(field(row, map[f[0]]));
            if (map[f[0]] != null && v) out[f[1]] = v;
        });
        return out;
    }

    function shape(data, id) {
        const t = RECIPE.tracker;
        const eraMap = t.era || {};
        const trackMap = t.track || {};
        let eras = [];
        if (t.eras != null) {
            (pick(data, t.eras) || []).forEach(function (row) {
                const tracks = (pick(row, eraMap.tracks || 'tracks') || []).map(function (r) { return track(r, trackMap); }).filter(Boolean);
                eras.push(eraOf(row, eraMap, tracks));
            });
        } else {
            const byName = {};
            (pick(data, t.tracks) || []).forEach(function (row) {
                const made = track(row, trackMap);
                if (!made) return;
                const name = text(field(row, trackMap.era)) || 'Tracks';
                if (!byName[name]) { byName[name] = { name: name, tracks: [] }; eras.push(byName[name]); }
                byName[name].tracks.push(made);
            });
        }
        eras = eras.filter(function (e) { return e.tracks.length; });
        return {
            name: text(t.title != null ? pick(data, t.title) : null) || RECIPE.name,
            tab: { name: 'Main', slug: 'main', gid: String(id || '0') },
            tabs: [{ name: 'Main', slug: 'main', gid: String(id || '0') }],
            eras: eras,
            last_updated: Math.floor(Date.now() / 1000),
        };
    }

    async function readTracker(input) {
        const id = typeof input === 'object' && input ? (input.id || input.source || '') : (input || '');
        const body = await load(fill(RECIPE.tracker.url, id));
        let data;
        if (RECIPE.tracker.format === 'csv') data = tableObjects(body);
        else {
            try { data = JSON.parse(body); } catch (e) { throw new Error("The tracker address didn't send JSON."); }
        }
        return shape(data, id);
    }

    async function getArtists() {
        const a = RECIPE.artists;
        const body = await load(a.url);
        let rows;
        if (a.format === 'csv') rows = tableObjects(body);
        else {
            try { rows = pick(JSON.parse(body), a.list); } catch (e) { throw new Error("The artist list didn't send JSON."); }
        }
        return (Array.isArray(rows) ? rows : []).map(function (row) {
            const name = text(field(row, a.name || 'name'));
            const id = text(field(row, a.id || 'id'));
            if (!name || !id) return null;
            const out = { name: name, id: id };
            const image = text(field(row, a.image));
            if (a.image != null && image) out.image = image;
            const credit = text(field(row, a.credit));
            if (a.credit != null && credit) out.credit = credit;
            return out;
        }).filter(Boolean);
    }

    async function resolveLinks(urls) {
        const rules = RECIPE.links || [];
        for (const raw of (urls || []).map(String)) {
            for (const rule of rules) {
                const m = new RegExp(rule.match).exec(raw);
                if (!m) continue;
                return String(rule.play || '{0}').replace(/\{(\d)\}/g, function (_, n) { return m[parseInt(n, 10)] || ''; });
            }
        }
        return null;
    }
    """#
}
