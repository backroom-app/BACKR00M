# Making a Backroom module

A module is one JavaScript file that adds something to Backroom: a place to find and play songs, lyrics, covers, scrobbling, and more. People install it by pasting its address under **Settings › Modules › Add Module**. Backroom shows them who made it and which servers it talks to before anything runs.

Modules live on GitHub. The App Store build comes with no modules; Debug builds install Backroom's own defaults by themselves.

Working examples in this repository, each with an offline test you can copy:

| Folder | Kind | Shows how to |
|---|---|---|
| `modules/music-folder/` | Streaming | Reach a server the user types (a Mac on the home network), list a folder, hand back song links |
| `modules/soulseek/` | Streaming | Use an API key sent only to the user's server, answer "still downloading" while a song gets ready |
| `modules/covers/` | Cover Art | Call public APIs, rank results |
| `modules/scrobble/` | Scrobbling | A secret setting sent to one server, signing requests |
| `modules/import/` | Import | Read pages Backroom fetches for the module, with no network of its own |

## 1. The shape of a module

The file's top level is the body of a function. It ends by returning one object:

```js
/* @8spine-meta
 * type: MODULE
 */

async function searchTracks(query, limit, context) {
    return { tracks: [] };
}

async function getTrackStreamUrl(trackID, quality, context) {
    return { streamUrl: 'https://cdn.example.com/' + encodeURIComponent(trackID) + '.m4a' };
}

return {
    id: 'my-module',                 // letters, numbers, dots, dashes, underscores
    name: 'My Module',
    version: '1.0.0',
    author: 'Your name',
    description: 'One line that says what it adds.',
    type: 'MODULE',                  // see the kinds below
    hosts: ['api.example.com', 'cdn.example.com'],
    searchTracks: searchTracks,
    getTrackStreamUrl: getTrackStreamUrl,
    settings: {},
};
```

Rules Backroom checks when it loads a module (it refuses to load it otherwise):

- **`id`** is required and may use only letters, numbers, dots, dashes and underscores.
- **`hosts`** is required. It lists every server the module talks to, as exact names: `api.example.com`, not `*.example.com`, not `https://…`, not an address by number, not a port. Use `[]` for a module that talks to no server of its own. Backroom blocks every other server, every redirect to one, and plain `http`.
- **`type`** decides what the module must export (next section).
- The file can be at most 4 MB.

The `/* @8spine-meta */` header is optional; Backroom reads the returned object.

## 2. Kinds

A module's kind comes from what it exports. One module can be several kinds.

| `type` | Must export | Kind in the app | What Backroom asks it |
|---|---|---|---|
| `MODULE` | `searchTracks` | Streaming | Find songs, give a link to play or download them. Also `getAlbum`, `getArtist`, `getPlaylist` |
| `LYRICS` | `getLyrics` | Lyrics | Lyrics for a song, synced if it can. Also `translateLines`, `romanizeLines` (Translation), `getMeanings`, `getArtistBio` (Genius) |
| `COVERS` | `getCovers` | Cover Art | Other covers for an album |
| `ARTWORK` | `getAnimatedArtwork` or `getAnimatedArtistArtwork` | Moving Covers | Moving album and artist covers |
| `SCROBBLE` | `scrobble` | Scrobbling | Send plays to a service. Also `scrobbleTargets`, `nowPlaying` |
| `IMPORT` | `readPage` or `readFile` | Import | Read playlists from other services. It gets **no network and no storage**: Backroom makes every request |
| `TRACKER` | `resolveLinks` | Trackers | Songs from community trackers |
| `WEB` | `applePage` or `ampGet` | Apple Web | Apple Music's public pages |
| | `getDescription` | Wikipedia | The From Wikipedia text |

Users see the same list, with what each kind can and can't do, from the list button at the top of **Settings › Modules**.

## 3. Streaming modules

Backroom calls these with the arguments shown, plus a last `context` argument (section 5).

### `searchTracks(query, limit, context)`

Return `{ tracks: [...] }`. Each track:

| Field | Required | Notes |
|---|---|---|
| `id` | yes | A string your module understands later. Backroom hands it back unchanged |
| `title` | yes | |
| `artist` | yes | The full credit, as you'd show it |
| `album` | no | |
| `albumArtist` | no | |
| `duration` | no | Seconds (or `durationMs`) |
| `artwork` | no | An https link on one of your `hosts` (or on the user's server, section 6) |

Search waits 12 seconds for a module, then shows what the others found.

### `getTrackStreamUrl(trackID, quality, context)` and `getTrackDownloadUrl(trackID, quality, context)`

Return `{ streamUrl }` or `{ downloadUrl }`: a link on one of your `hosts` or on the user's server. `quality` is the user's choice from your `quality` setting, if you have one.

If the song isn't ready yet (it is still downloading on the user's server, say), return:

```js
{ pending: true, retryAfter: 5, progress: 0.4 }
```

Backroom asks again after `retryAfter` seconds (1 to 30, 3 if you leave it out), for at most ten minutes, then tells the user to try again later. `progress` (0 to 1) is optional. `modules/soulseek/` does this.

A link on the user's own server may come with headers the server needs, like a key:

```js
{ streamUrl: url, headers: { 'X-API-Key': context.settings.apiKey.value } }
```

Backroom sends those headers only to that one server, and never lets a module set `Range`, `Host` or `Cookie`.

## 4. Settings

Declare settings and Backroom draws them on the module's page:

```js
settings: {
    quality: {
        label: 'Quality',
        type: 'selector',
        options: [{ label: 'Lossless', value: 'LOSSLESS' }, { label: 'High', value: 'HIGH' }],
        defaultValue: 'LOSSLESS',
    },
    token: {
        label: 'API token',
        type: 'secret',
        sendsTo: ['api.example.com'],
        description: 'Shown under the field.',
    },
}
```

| `type` | Drawn as | Notes |
|---|---|---|
| `text` | Text field | |
| `toggle` | Switch | Its value reaches you as `true` or `false` |
| `selector` | Menu | Needs `options` |
| `secret` or `password` | Hidden field | Sealed on the phone; see below |
| `server` | Address field | The user's own server; see section 6 |

**Secrets.** Your module never sees a secret's real value. It gets a stand-in; put the stand-in where the key goes (a header, the address, the body) and Backroom swaps in the real key only on requests to the servers in `sendsTo` (which must be among your `hosts`, or name a `server` setting). A request that would carry it anywhere else is refused. With no `sendsTo` it may go to any of your `hosts` and the user's server. Add `signs: true` only if you must hash the key (Last.fm's signatures do; see `modules/scrobble/`).

## 5. What a module gets

- **`context.settings.<key>.value`**: each setting's value, on every call.
- **`fetch(url, options)`**: like a browser's. `options` takes `method`, `headers`, `body` (a string, `URLSearchParams`, `FormData` or bytes) and `timeout` in milliseconds (30 seconds if left out). Replies have `ok`, `status`, `headers`, `text()`, `json()`. Only your `hosts` and the user's server are reached.
- **`AsyncStorage.getItem / setItem / removeItem`**: this module's own storage, sealed on the phone. Removing the module erases it.
- `setTimeout`, `clearTimeout`, `URL`, `URLSearchParams`, `TextEncoder`, `TextDecoder`, `atob`, `btoa`, `AbortController`, `console.log`.

A module never gets the user's library, history, location, messages or Backroom account. Every request it makes shows in Network Activity.

## 6. Reaching the user's own server

A `server` setting lets a module reach one server the user types in: a Mac or PC at home, a NAS, slskd. The module can then reach exactly that address (scheme, machine and port), on top of its `hosts`.

```js
settings: {
    folder: {
        label: 'Music folder address',
        type: 'server',
        description: 'The address the share-music script shows on your computer.',
    },
},
```

- The value reaches you as a full address, like `http://192.168.1.20:8080/abc123`, or `""` until the user types a valid one. Tell the user what to type when it's empty.
- The address must be typed by the user: Backroom ignores a `defaultValue` for a `server` setting.
- Plain `http://` works only on the home network: `192.168.x.x`, `10.x.x.x`, `172.16–31.x.x`, Tailscale's `100.64–127.x.x`, `name.local`, and one-word names like `nas`. Anywhere else needs `https://`.
- A secret goes to it when its `sendsTo` names the setting: `sendsTo: ['slskd']`.
- The install screen tells the user the module talks to the server they type and no other.

## 7. Test it before you publish

Copy one of the `test-offline.mjs` files. They load the module the way Backroom does, with `new Function('AsyncStorage', script)`, stand in for its servers with small local ones, and check what it answers:

```sh
node modules/music-folder/test-offline.mjs
```

Then on the phone: publish the file (below), paste its raw address in **Settings › Modules › Add Module**, check the install screen lists the servers you expect, and try it in Search.

## 8. Publish it on GitHub

1. Make a public repository with the file, for example `modules/my-module.js`, plus a README that says what it does and how to set it up.
2. Share the file's raw address: `https://raw.githubusercontent.com/<you>/<repo>/main/modules/my-module.js`.
3. Users paste that address into **Settings › Modules › Add Module**.

When you change the file, Backroom updates it. If an update adds a server, Backroom asks the user again first. Modules not made by Backroom are marked **Unverified**.
