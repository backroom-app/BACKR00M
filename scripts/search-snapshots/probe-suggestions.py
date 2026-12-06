#!/usr/bin/env python3
"""Apple's search *suggestions* — the completion rows above the results.

These had no data source in the app: six endpoints were tried and all were dead
or unauthorised (MZSearchHints echoes the query, the web host's
/search/suggestions 404s, amp-api answers 401 without a token, the server-
rendered page carries `suggestions` only as an `aria-controls` reference to
something a script fills in later). This is the route that works, and it is
Apple's own — the same call its web player makes:

  1. GET music.apple.com/{sf}/search?term=<q> and find the app bundle it loads
     (/assets/index~<hash>.js).
  2. Pull the player's bearer token out of that bundle. There is no
     config/environment meta tag on the page any more; the token is a JWT
     embedded in the bundle next to the MusicKit configure call. Its `exp` claim
     is ~1 year out, and the bundle hash changes with each deployment, so both
     the token and the bundle URL have to be re-read rather than hardcoded.
  3. GET amp-api.music.apple.com/v1/catalog/{sf}/search/suggestions with that
     token, and with the exact parameter set the player sends: `kinds=terms,
     topResults` (not `types`), repeated `types=` for the resource kinds,
     `limit[results:terms]`, and a `l=<language>` tag. Two traps: `l` is the
     language, *not* the limit, and the flag `naturalLanguage` is rejected.

The answer is in results.suggestions: entries of kind `terms` carry
displayTerm/searchTerm, entries of kind `topResults` point at resources.

Usage:
    python3 scripts/search-snapshots/probe-suggestions.py [term ...]

Prints the terms Apple would offer for each term. Exit status 0 if any term
came back with suggestions, 1 otherwise.
"""

import base64
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 "
    "(KHTML, like Gecko) Version/17.0 Safari/605.1.15"
)
STOREFRONT = "us"
LANGUAGE = "en-US"

# The resource kinds the web player asks for, verbatim from its own bundle.
TYPES = [
    "activities", "artists", "albums", "editorial-items", "music-movies",
    "music-videos", "playlists", "record-labels", "songs", "stations",
    "tv-episodes",
]
BUNDLE_SCRIPT = re.compile(r'<script[^>]*src="(/assets/index[^"]*\.js)"')
# The bundle declares the token as `developerToken:Ua`; `Ua` is the JWT. Anchor
# on the assignment the player actually uses, then fall back to any AMPWebPlay
# JWT in the file.
DEVELOPER_TOKEN = re.compile(r'developerToken:\s*(\w+)\b')
JWTS = re.compile(r'"(eyJ[A-Za-z0-9_\-\.]{100,})"')


def get(url, headers=None):
    request = urllib.request.Request(url, headers={"User-Agent": UA, **(headers or {})})
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.status, response.read().decode("utf-8", "replace")


def jwt_claims(token):
    payload = token.split(".")[1]
    payload += "=" * (-len(payload) % 4)
    try:
        return json.loads(base64.urlsafe_b64decode(payload))
    except Exception:  # noqa: BLE001 - a probe reports, it does not raise
        return {}


def find_bundle_url(html):
    match = BUNDLE_SCRIPT.search(html)
    return f"https://music.apple.com{match.group(1)}" if match else None


def find_token(bundle):
    """The player's bearer token, preferring the MusicKit developerToken."""
    for name_match in DEVELOPER_TOKEN.finditer(bundle):
        name = name_match.group(1)
        for candidate in re.finditer(re.escape(name) + r'\s*=\s*"([^"]+)"', bundle):
            token = candidate.group(1)
            if token.startswith("eyJ") and jwt_claims(token).get("iss") == "AMPWebPlay":
                return token, f"bundle variable {name}"
    for candidate in JWTS.finditer(bundle):
        token = candidate.group(1)
        claims = jwt_claims(token)
        if claims.get("iss") == "AMPWebPlay":
            return token, "bundle JWT scan"
    return None, None


def suggestions_url(term, storefront=STOREFRONT):
    params = [
        ("term", term),
        ("l", LANGUAGE),
        ("platform", "web"),
        ("fields[albums]", "artistName,artwork,contentRating,name,playParams,url"),
        ("fields[artists]", "url,name,artwork"),
        ("kinds", "terms,topResults"),
        ("omit[resource]", "autos"),
        ("art[url]", "c,f"),
        ("limit[results:terms]", "5"),
        ("limit[results:topResults]", "10"),
    ]
    params += [("types", kind) for kind in TYPES]
    base = f"https://amp-api.music.apple.com/v1/catalog/{storefront}/search/suggestions"
    return f"{base}?{urllib.parse.urlencode(params)}"


def probe(term, token, token_where, verbose):
    print(f"\n=== {term!r} ===")
    url = suggestions_url(term)
    headers = {
        "Authorization": f"Bearer {token}",
        "Origin": "https://music.apple.com",
        "Accept": "application/json",
    }
    try:
        status, body = get(url, headers)
    except urllib.error.HTTPError as error:
        print(f"  suggestions: HTTP {error.code} {error.reason}")
        print(f"  body: {error.read().decode('utf-8', 'replace')[:300]}")
        return False
    payload = json.loads(body)
    suggestions = payload.get("results", {}).get("suggestions", [])
    terms = [s.get("displayTerm") or s.get("searchTerm")
             for s in suggestions if s.get("kind") == "terms"]
    others = [s.get("kind") for s in suggestions if s.get("kind") != "terms"]
    print(f"  HTTP {status} from token via {token_where}; {len(suggestions)} suggestions")
    print(f"  terms: {terms}")
    if others:
        print(f"  other kinds present: {sorted(set(others))} (they reference results.resources)")
    if verbose:
        print(json.dumps(payload, indent=2)[:4000])
    return bool(terms)


def main():
    args = [a for a in sys.argv[1:] if a != "--verbose"]
    verbose = "--verbose" in sys.argv
    terms = args or ["mus"]
    print(f"suggestions probe; storefront {STOREFRONT}, language {LANGUAGE}")

    status, html = get(f"https://music.apple.com/{STOREFRONT}/search?{urllib.parse.urlencode({'term': terms[0]})}")
    bundle_url = find_bundle_url(html)
    print(f"  page: HTTP {status}, {len(html)} bytes")
    if not bundle_url:
        print("  no /assets/index~*.js bundle referenced — Apple changed the page")
        return 1
    print(f"  bundle: {bundle_url}")
    _, bundle = get(bundle_url)
    print(f"  bundle: {len(bundle)} bytes")
    token, where = find_token(bundle)
    if not token:
        print("  no AMPWebPlay token in the bundle — Apple changed the player")
        return 1
    claims = jwt_claims(token)
    print(f"  token: {len(token)} chars from {where}, iss {claims.get('iss')}, "
          f"iat {claims.get('iat')}, exp {claims.get('exp')}")

    results = [probe(term, token, where, verbose) for term in terms]
    ok = sum(1 for result in results if result)
    print(f"\n{ok}/{len(results)} terms returned suggestions")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
