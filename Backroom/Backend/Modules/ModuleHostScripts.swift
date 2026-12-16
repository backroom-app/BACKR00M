import Foundation

struct ModuleFetchReply: Sendable {
    let meta: String
    let body: String
    let bytes: Int

    init(status: Int, data: Data, url: String, headers: [String: String], statusText: String) {
        let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) ?? ""
        var fields: [String: Any] = ["status": status, "url": url, "headers": headers, "statusText": statusText]
        if Data(text.utf8) != data { fields["bodyBase64"] = data.base64EncodedString() }
        let json = (try? JSONSerialization.data(withJSONObject: fields)).flatMap { String(data: $0, encoding: .utf8) }
        meta = json ?? "{}"
        body = text
        bytes = data.count
    }

    private init(meta: String, body: String, bytes: Int) {
        self.meta = meta
        self.body = body
        self.bytes = bytes
    }

    func hiding(_ hide: (String) -> String) -> ModuleFetchReply {
        ModuleFetchReply(meta: hide(meta), body: hide(body), bytes: bytes)
    }
}

extension ModuleEngine {
    static let webPolyfills = #"""
(function () {
  if (globalThis.__webPolyfillsInstalled) { return; }
  globalThis.__webPolyfillsInstalled = true;
  var G = globalThis;
  G.self = G.self || G; G.window = G.window || G;

  // ---- base64 ----
  var B64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  var B64_INDEX = {};
  for (var k = 0; k < B64.length; k++) { B64_INDEX[B64[k]] = k; }
  function bytesToB64(bytes) {
    var out = '', i;
    for (i = 0; i + 2 < bytes.length; i += 3) {
      var n = (bytes[i] << 16) | (bytes[i + 1] << 8) | bytes[i + 2];
      out += B64[(n >> 18) & 63] + B64[(n >> 12) & 63] + B64[(n >> 6) & 63] + B64[n & 63];
    }
    var rest = bytes.length - i;
    if (rest === 1) { var a = bytes[i] << 16; out += B64[(a >> 18) & 63] + B64[(a >> 12) & 63] + '=='; }
    else if (rest === 2) { var b = (bytes[i] << 16) | (bytes[i + 1] << 8); out += B64[(b >> 18) & 63] + B64[(b >> 12) & 63] + B64[(b >> 6) & 63] + '='; }
    return out;
  }
  function b64ToBytes(str) {
    str = String(str).replace(/[\s=]/g, '').replace(/-/g, '+').replace(/_/g, '/');
    var out = [], buf = 0, bits = 0;
    for (var i = 0; i < str.length; i++) {
      var v = B64_INDEX[str[i]];
      if (v === undefined) throw new Error('InvalidCharacterError: invalid base64');
      buf = (buf << 6) | v; bits += 6;
      if (bits >= 8) { bits -= 8; out.push((buf >> bits) & 255); }
    }
    return new Uint8Array(out);
  }
  G.__bytesToB64 = bytesToB64; G.__b64ToBytes = b64ToBytes;
  G.btoa = G.btoa || function (s) {
    s = String(s); var bytes = new Array(s.length);
    for (var i = 0; i < s.length; i++) {
      var c = s.charCodeAt(i); if (c > 255) throw new Error('InvalidCharacterError: btoa expects Latin-1');
      bytes[i] = c;
    }
    return bytesToB64(bytes);
  };
  G.atob = G.atob || function (s) {
    var bytes = b64ToBytes(s), out = '';
    for (var i = 0; i < bytes.length; i++) out += String.fromCharCode(bytes[i]);
    return out;
  };

  // ---- TextEncoder / TextDecoder (UTF-8) ----
  if (!G.TextEncoder) {
    G.TextEncoder = function () { this.encoding = 'utf-8'; };
    G.TextEncoder.prototype.encode = function (s) {
      s = String(s === undefined ? '' : s);
      var out = [];
      for (var i = 0; i < s.length; i++) {
        var c = s.codePointAt(i);
        if (c > 0xffff) i++;
        if (c < 0x80) out.push(c);
        else if (c < 0x800) out.push(0xc0 | (c >> 6), 0x80 | (c & 63));
        else if (c < 0x10000) out.push(0xe0 | (c >> 12), 0x80 | ((c >> 6) & 63), 0x80 | (c & 63));
        else out.push(0xf0 | (c >> 18), 0x80 | ((c >> 12) & 63), 0x80 | ((c >> 6) & 63), 0x80 | (c & 63));
      }
      return new Uint8Array(out);
    };
  }
  if (!G.TextDecoder) {
    G.TextDecoder = function (label, options) { this.encoding = 'utf-8'; this.fatal = !!(options && options.fatal); };
    G.TextDecoder.prototype.decode = function (input) {
      if (!input) return '';
      var b = input instanceof ArrayBuffer ? new Uint8Array(input)
        : new Uint8Array(input.buffer || input, input.byteOffset || 0, input.byteLength === undefined ? input.length : input.byteLength);
      var fatal = this.fatal, out = '', i = 0;
      while (i < b.length) {
        var c = b[i++], need, cp, min;
        if (c < 0x80) { out += String.fromCharCode(c); continue; }
        if (c >= 0xc2 && c < 0xe0) { need = 1; cp = c & 31; min = 0x80; }
        else if (c >= 0xe0 && c < 0xf0) { need = 2; cp = c & 15; min = 0x800; }
        else if (c >= 0xf0 && c < 0xf5) { need = 3; cp = c & 7; min = 0x10000; }
        else { need = -1; }
        while (need > 0 && i < b.length && (b[i] & 0xc0) === 0x80) { cp = (cp << 6) | (b[i++] & 63); need--; }
        if (need !== 0 || cp < min || cp > 0x10ffff || (cp >= 0xd800 && cp <= 0xdfff)) {
          if (fatal) throw new TypeError('The encoded data was not valid utf-8.');
          out += '\ufffd';
          continue;
        }
        out += String.fromCodePoint(cp);
      }
      return out;
    };
  }

  function toBytes(data) {
    if (data === undefined || data === null) return new Uint8Array(0);
    if (typeof data === 'string') return new TextEncoder().encode(data);
    if (data instanceof ArrayBuffer) return new Uint8Array(data);
    if (ArrayBuffer.isView(data)) return new Uint8Array(data.buffer, data.byteOffset, data.byteLength);
    return new TextEncoder().encode(String(data));
  }

  // ---- URLSearchParams ----
  if (!G.URLSearchParams) {
    var dec = function (s) { return decodeURIComponent(String(s).replace(/\+/g, ' ')); };
    var enc = function (s) { return encodeURIComponent(String(s)).replace(/%20/g, '+'); };
    G.URLSearchParams = function (init) {
      this._list = [];
      if (init === undefined || init === null) return;
      if (typeof init === 'string') {
        var q = init.charAt(0) === '?' ? init.slice(1) : init;
        var self = this;
        q.split('&').forEach(function (part) {
          if (!part) return;
          var eq = part.indexOf('=');
          self._list.push(eq < 0 ? [dec(part), ''] : [dec(part.slice(0, eq)), dec(part.slice(eq + 1))]);
        });
      } else if (Array.isArray(init)) {
        for (var i = 0; i < init.length; i++) this._list.push([String(init[i][0]), String(init[i][1])]);
      } else if (init instanceof G.URLSearchParams) {
        this._list = init._list.slice();
      } else if (typeof init === 'object') {
        for (var k in init) if (Object.prototype.hasOwnProperty.call(init, k)) this._list.push([k, String(init[k])]);
      }
    };
    var P = G.URLSearchParams.prototype;
    P.append = function (k, v) { this._list.push([String(k), String(v)]); this._sync(); };
    P.set = function (k, v) {
      k = String(k); var found = false, out = [];
      for (var i = 0; i < this._list.length; i++) {
        if (this._list[i][0] === k) { if (!found) { out.push([k, String(v)]); found = true; } }
        else out.push(this._list[i]);
      }
      if (!found) out.push([k, String(v)]);
      this._list = out; this._sync();
    };
    P.get = function (k) { for (var i = 0; i < this._list.length; i++) if (this._list[i][0] === String(k)) return this._list[i][1]; return null; };
    P.getAll = function (k) { return this._list.filter(function (e) { return e[0] === String(k); }).map(function (e) { return e[1]; }); };
    P.has = function (k) { return this.get(k) !== null; };
    P['delete'] = function (k) { this._list = this._list.filter(function (e) { return e[0] !== String(k); }); this._sync(); };
    P.forEach = function (fn, thisArg) { var l = this._list.slice(); for (var i = 0; i < l.length; i++) fn.call(thisArg, l[i][1], l[i][0], this); };
    P.keys = function () { return this._list.map(function (e) { return e[0]; })[Symbol.iterator](); };
    P.values = function () { return this._list.map(function (e) { return e[1]; })[Symbol.iterator](); };
    P.entries = function () { return this._list.map(function (e) { return [e[0], e[1]]; })[Symbol.iterator](); };
    P[Symbol.iterator] = P.entries;
    P.sort = function () { this._list.sort(function (a, b) { return a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0; }); this._sync(); };
    P.toString = function () { return this._list.map(function (e) { return enc(e[0]) + '=' + enc(e[1]); }).join('&'); };
    P._sync = function () { if (this._url) { var s = this.toString(); this._url._search = s ? '?' + s : ''; } };
    Object.defineProperty(P, 'size', { get: function () { return this._list.length; } });
  }

  // ---- URL ----
  if (!G.URL) {
    var RX = /^([a-zA-Z][a-zA-Z0-9+.\-]*:)\/\/(?:([^:@\/?#]*)(?::([^@\/?#]*))?@)?(\[[^\]]+\]|[^:\/?#]*)(?::(\d*))?([^?#]*)(\?[^#]*)?(#.*)?$/;
    var DEFAULT_PORT = { 'http:': '80', 'https:': '443', 'ws:': '80', 'wss:': '443' };
    var normalizePath = function (path) {
      var parts = path.split('/'), out = [];
      for (var i = 0; i < parts.length; i++) {
        var p = parts[i];
        if (p === '..') { if (out.length > 1) out.pop(); if (i === parts.length - 1) out.push(''); }
        else if (p === '.') { if (i === parts.length - 1) out.push(''); }
        else out.push(p);
      }
      var r = out.join('/');
      return r.charAt(0) === '/' ? r : '/' + r;
    };
    var resolve = function (rel, base) {
      if (/^[a-zA-Z][a-zA-Z0-9+.\-]*:/.test(rel)) return rel;
      var b = new G.URL(base);
      if (rel.slice(0, 2) === '//') return b.protocol + rel;
      if (rel.charAt(0) === '#') return b.href.split('#')[0] + rel;
      if (rel.charAt(0) === '?') return b.origin + b.pathname + rel;
      if (rel.charAt(0) === '/') return b.origin + rel;
      var dir = b.pathname.slice(0, b.pathname.lastIndexOf('/') + 1);
      return b.origin + dir + rel;
    };
    G.URL = function (input, base) {
      var s = String(input).trim();
      if (base !== undefined) s = resolve(s, String(base));
      var m = RX.exec(s);
      if (!m) throw new TypeError('Invalid URL: ' + s);
      this.protocol = m[1].toLowerCase();
      this.username = m[2] || ''; this.password = m[3] || '';
      this.hostname = (m[4] || '').toLowerCase();
      var port = m[5] || '';
      this.port = DEFAULT_PORT[this.protocol] === port ? '' : port;
      this.pathname = normalizePath(m[6] || '/');
      this._search = m[7] && m[7] !== '?' ? m[7] : '';
      this.hash = m[8] && m[8] !== '#' ? m[8] : '';
      this._params = null;
    };
    var U = G.URL.prototype;
    Object.defineProperty(U, 'host', { get: function () { return this.hostname + (this.port ? ':' + this.port : ''); } });
    Object.defineProperty(U, 'origin', { get: function () { return this.protocol + '//' + this.host; } });
    Object.defineProperty(U, 'search', {
      get: function () { return this._search; },
      set: function (v) { v = String(v); this._search = v && v !== '?' ? (v.charAt(0) === '?' ? v : '?' + v) : ''; this._params = null; }
    });
    Object.defineProperty(U, 'searchParams', { get: function () {
      if (!this._params) { this._params = new G.URLSearchParams(this._search); this._params._url = this; }
      return this._params;
    } });
    Object.defineProperty(U, 'href', {
      get: function () {
        var auth = this.username ? this.username + (this.password ? ':' + this.password : '') + '@' : '';
        return this.protocol + '//' + auth + this.host + this.pathname + this._search + this.hash;
      },
      set: function (v) { var u = new G.URL(v); for (var k in u) if (Object.prototype.hasOwnProperty.call(u, k)) this[k] = u[k]; }
    });
    U.toString = function () { return this.href; };
    U.toJSON = function () { return this.href; };
  }

  // ---- Headers ----
  if (!G.Headers) {
    G.Headers = function (init) {
      this._map = {};
      if (!init) return;
      var self = this;
      if (init instanceof G.Headers) init.forEach(function (v, k) { self.append(k, v); });
      else if (Array.isArray(init)) init.forEach(function (p) { self.append(p[0], p[1]); });
      else for (var k in init) if (Object.prototype.hasOwnProperty.call(init, k)) this.append(k, init[k]);
    };
    var H = G.Headers.prototype;
    H.append = function (k, v) { k = String(k).toLowerCase(); this._map[k] = this._map[k] !== undefined ? this._map[k] + ', ' + v : String(v); };
    H.set = function (k, v) { this._map[String(k).toLowerCase()] = String(v); };
    H.get = function (k) { var v = this._map[String(k).toLowerCase()]; return v === undefined ? null : v; };
    H.has = function (k) { return this._map[String(k).toLowerCase()] !== undefined; };
    H['delete'] = function (k) { delete this._map[String(k).toLowerCase()]; };
    H.forEach = function (fn, thisArg) { for (var k in this._map) fn.call(thisArg, this._map[k], k, this); };
    H.entries = function () { var m = this._map; return Object.keys(m).map(function (k) { return [k, m[k]]; })[Symbol.iterator](); };
    H.keys = function () { return Object.keys(this._map)[Symbol.iterator](); };
    H.values = function () { var m = this._map; return Object.keys(m).map(function (k) { return m[k]; })[Symbol.iterator](); };
    H[Symbol.iterator] = H.entries;
    H.toJSON = function () { return this._map; };
  }

  // ---- FormData (string fields; serialized as multipart by fetch) ----
  if (!G.FormData) {
    G.FormData = function () { this._list = []; };
    var F = G.FormData.prototype;
    F.append = function (k, v) { this._list.push([String(k), String(v)]); };
    F.set = function (k, v) { this['delete'](k); this.append(k, v); };
    F.get = function (k) { for (var i = 0; i < this._list.length; i++) if (this._list[i][0] === String(k)) return this._list[i][1]; return null; };
    F.getAll = function (k) { return this._list.filter(function (e) { return e[0] === String(k); }).map(function (e) { return e[1]; }); };
    F.has = function (k) { return this.get(k) !== null; };
    F['delete'] = function (k) { this._list = this._list.filter(function (e) { return e[0] !== String(k); }); };
    F.forEach = function (fn, thisArg) { var l = this._list.slice(); for (var i = 0; i < l.length; i++) fn.call(thisArg, l[i][1], l[i][0], this); };
    F.entries = function () { return this._list.slice()[Symbol.iterator](); };
    F[Symbol.iterator] = F.entries;
  }

  // ---- AbortController ----
  if (!G.AbortController) {
    G.AbortSignal = function () { this.aborted = false; this.reason = undefined; this._listeners = []; this.onabort = null; };
    G.AbortSignal.prototype.addEventListener = function (type, fn) { if (type === 'abort') this._listeners.push(fn); };
    G.AbortSignal.prototype.removeEventListener = function (type, fn) { this._listeners = this._listeners.filter(function (f) { return f !== fn; }); };
    G.AbortSignal.prototype.throwIfAborted = function () { if (this.aborted) throw this.reason; };
    G.AbortSignal.timeout = function (ms) { var c = new G.AbortController(); setTimeout(function () { c.abort(); }, ms); return c.signal; };
    G.AbortController = function () { this.signal = new G.AbortSignal(); };
    G.AbortController.prototype.abort = function (reason) {
      var s = this.signal; if (s.aborted) return;
      s.aborted = true; s.reason = reason === undefined ? __abortError() : reason;
      if (typeof s.onabort === 'function') s.onabort({ type: 'abort' });
      s._listeners.slice().forEach(function (fn) { fn({ type: 'abort' }); });
    };
  }
  G.__abortError = function () { var e = new Error('The operation was aborted.'); e.name = 'AbortError'; return e; };

  // ---- fetch plumbing (used by the shim's fetch) ----
  G.__prepareRequest = function (opts) {
    var out = {};
    if (opts.method) out.method = String(opts.method).toUpperCase();
    if (typeof opts.timeout === 'number') out.timeout = opts.timeout;
    var headers = new G.Headers(opts.headers || {});
    var body = opts.body;
    if (body !== undefined && body !== null) {
      if (typeof body === 'string') out.body = body;
      else if (body instanceof G.URLSearchParams) {
        out.body = body.toString();
        if (!headers.has('content-type')) headers.set('content-type', 'application/x-www-form-urlencoded;charset=UTF-8');
      } else if (body instanceof G.FormData) {
        var boundary = '----8spine' + Math.random().toString(16).slice(2);
        var parts = body._list.map(function (e) {
          return '--' + boundary + '\r\nContent-Disposition: form-data; name="' + e[0] + '"\r\n\r\n' + e[1] + '\r\n';
        });
        out.body = parts.join('') + '--' + boundary + '--\r\n';
        headers.set('content-type', 'multipart/form-data; boundary=' + boundary);
      } else if (body instanceof ArrayBuffer || ArrayBuffer.isView(body)) {
        out.bodyBase64 = bytesToB64(toBytes(body));
      } else {
        out.body = String(body);
      }
    }
    out.headers = headers._map;
    return out;
  };
  G.__makeResponse = function (payload, requestURL) {
    var used = false;
    var take = function () { if (used) return Promise.reject(new TypeError('Body has already been consumed.')); used = true; return null; };
    var bodyBytes = function () {
      return payload.bodyBase64 != null ? b64ToBytes(payload.bodyBase64) : new G.TextEncoder().encode(payload.body || '');
    };
    var res = {
      ok: payload.status >= 200 && payload.status < 300,
      status: payload.status,
      statusText: payload.statusText || '',
      url: payload.url || requestURL,
      redirected: !!payload.url && payload.url !== requestURL,
      type: 'basic',
      headers: new G.Headers(payload.headers || {}),
      text: function () { return take() || Promise.resolve(payload.body); },
      json: function () { return take() || new Promise(function (ok) { ok(JSON.parse(payload.body)); }); },
      arrayBuffer: function () { return take() || Promise.resolve(bodyBytes().buffer); },
      bytes: function () { return take() || Promise.resolve(bodyBytes()); },
      clone: function () { return G.__makeResponse(payload, requestURL); }
    };
    Object.defineProperty(res, 'bodyUsed', { get: function () { return used; } });
    return res;
  };

  // ---- timers / misc ----
  if (!G.setInterval) {
    var intervals = {}, nextInterval = 1;
    G.setInterval = function (fn, ms) {
      var id = nextInterval++;
      var tick = function () { if (!intervals[id]) return; intervals[id] = setTimeout(tick, ms); try { fn(); } catch (e) { console.error(String(e)); } };
      intervals[id] = setTimeout(tick, ms);
      return id;
    };
    G.clearInterval = function (id) { if (intervals[id]) { clearTimeout(intervals[id]); delete intervals[id]; } };
  }
  G.queueMicrotask = G.queueMicrotask || function (fn) { Promise.resolve().then(fn); };
  G.structuredClone = G.structuredClone || function (v) { return v === undefined ? v : JSON.parse(JSON.stringify(v)); };

  // ---- crypto ----
  var cryptoObj = G.crypto || {};
  cryptoObj.getRandomValues = cryptoObj.getRandomValues || function (arr) {
    if (arr.byteLength > 65536) { var quota = new Error('getRandomValues: at most 65536 bytes at a time.'); quota.name = 'QuotaExceededError'; throw quota; }
    var bytes = b64ToBytes(__nativeRandom(arr.byteLength));
    if (bytes.length !== arr.byteLength) throw new Error('getRandomValues: no random bytes available.');
    new Uint8Array(arr.buffer, arr.byteOffset, arr.byteLength).set(bytes);
    return arr;
  };
  cryptoObj.randomUUID = cryptoObj.randomUUID || function () {
    var b = cryptoObj.getRandomValues(new Uint8Array(16));
    b[6] = (b[6] & 15) | 64; b[8] = (b[8] & 63) | 128;
    var h = Array.prototype.map.call(b, function (x) { return (x + 256).toString(16).slice(1); }).join('');
    return h.slice(0, 8) + '-' + h.slice(8, 12) + '-' + h.slice(12, 16) + '-' + h.slice(16, 20) + '-' + h.slice(20);
  };
  var algName = function (a) { return String(typeof a === 'string' ? a : (a && a.name) || ''); };
  var hashName = function (a) { return algName(a && a.hash ? a.hash : a); };
  cryptoObj.subtle = cryptoObj.subtle || {
    digest: function (alg, data) {
      return new Promise(function (ok, fail) {
        var out = __nativeDigest(algName(alg), bytesToB64(toBytes(data)));
        if (!out) fail(new Error('Unsupported digest: ' + algName(alg))); else ok(b64ToBytes(out).buffer);
      });
    },
    importKey: function (format, keyData, alg) {
      if (format !== 'raw') return Promise.reject(new Error('Only raw keys are supported'));
      return Promise.resolve({ type: 'secret', algorithm: { name: algName(alg), hash: { name: hashName(alg) } },
                               _raw: bytesToB64(toBytes(keyData)) });
    },
    sign: function (alg, key, data) {
      return new Promise(function (ok, fail) {
        if (algName(alg).toUpperCase() !== 'HMAC') { fail(new Error('Only HMAC signing is supported')); return; }
        var out = __nativeHmac(key.algorithm.hash.name, key._raw, bytesToB64(toBytes(data)));
        if (!out) fail(new Error('Unsupported HMAC hash')); else ok(b64ToBytes(out).buffer);
      });
    }
  };
  G.crypto = cryptoObj;
})();
"""#
}
