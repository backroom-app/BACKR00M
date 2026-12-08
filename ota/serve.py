#!/usr/bin/env python3
"""Tiny static server + upload sink for the remote dev loop.

Serves THIS directory over the tailnet (via `tailscale serve --bg 8099`) so the
phone can install builds over HTTPS and push evidence back. See
../../REMOTE-DEV-LOOP.md.

Why not `tailscale serve <dir>` directly: that mode returned 403 here, and it
does not let us (a) force `application/x-plist` on the manifest, which iOS is
picky about, or (b) accept POSTs.

ROOT is the script's own directory, so this keeps working wherever the folder is
moved to.
"""
import hmac
import http.server
import os
import plistlib
import secrets
import socketserver
import sys
import time
import urllib.parse

ROOT = os.path.dirname(os.path.abspath(__file__))
UP = os.path.join(ROOT, "uploads")
os.makedirs(UP, exist_ok=True)
TYPES = {
    ".plist": "application/x-plist",
    ".ipa": "application/octet-stream",
    ".html": "text/html",
    ".mov": "video/quicktime",
    ".mp4": "video/mp4",
}
PAGES = ("install.html", "manifest.plist", "build.txt", "upload.html")
MAX_UPLOAD = 512 << 20
TOKEN = secrets.token_urlsafe(24)


def served_files():
    names = set(PAGES)
    try:
        with open(os.path.join(ROOT, "manifest.plist"), "rb") as fh:
            for item in plistlib.load(fh)["items"]:
                for asset in item["assets"]:
                    names.add(os.path.basename(urllib.parse.urlsplit(asset["url"]).path))
    except Exception:
        pass
    names.discard("")
    return names


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=ROOT, **k)

    def guess_type(self, path):
        ext = os.path.splitext(path)[1].lower()
        return TYPES.get(ext) or super().guess_type(path)

    def send_head(self):
        name = urllib.parse.unquote(urllib.parse.urlsplit(self.path).path)
        if not name.startswith("/") or name[1:] not in served_files():
            self.send_error(404)
            return None
        return super().send_head()

    def do_POST(self):
        url = urllib.parse.urlparse(self.path)
        if url.path != "/upload":
            return self.send_error(404)
        key = (self.headers.get("X-Upload-Token") or "").encode()
        if not hmac.compare_digest(key, TOKEN.encode()):
            return self.send_error(403, "Open upload.html with the link serve.py printed")
        try:
            n = int(self.headers.get("Content-Length") or "")
        except ValueError:
            return self.send_error(411)
        if n < 0 or n > MAX_UPLOAD:
            return self.send_error(413)
        q = urllib.parse.parse_qs(url.query)
        name = os.path.basename((q.get("name") or ["upload"])[0].replace("/", "_")) or "upload"
        dst = os.path.join(UP, time.strftime("%H%M%S") + "-" + name)
        left = n
        with open(dst, "wb") as fh:
            while left > 0:
                chunk = self.rfile.read(min(1 << 20, left))
                if not chunk:
                    break
                fh.write(chunk)
                left -= len(chunk)
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(b"saved\n")
        # NB: `import sys` above is not optional -- an earlier version wrote the
        # file, then raised NameError here, so POSTs looked fine while the
        # traceback hid in the log.
        sys.stderr.write("UPLOAD %s %s bytes -> %s\n" % (name, n, dst))
        sys.stderr.flush()

    def log_message(self, fmt, *args):
        try:
            with open(os.path.join(ROOT, "requests.log"), "a") as fh:
                fh.write("%s %s\n" % (time.strftime("%H:%M:%S"), fmt % args))
        except Exception:
            pass


def main():
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("127.0.0.1", 8099), Handler) as httpd:
        sys.stderr.write("upload page: https://<tailnet host>/upload.html#%s\n" % TOKEN)
        sys.stderr.flush()
        httpd.serve_forever()


if __name__ == "__main__":
    main()
