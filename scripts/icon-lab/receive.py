# Receives "Send layers" (PNG or SVG) from the icon lab (POST /<name>.png on 127.0.0.1:8767) and writes each PNG
# straight into the app icon's Assets folder. Localhost only; PNG/SVG names only, no paths.
#   python3 scripts/icon-lab/receive.py, then open the lab with the link it prints
import hmac
import os
import secrets
from http.server import BaseHTTPRequestHandler, HTTPServer

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../Backroom/Backroom.icon/Assets")
LAB = "http://127.0.0.1:8765"
TOKEN = secrets.token_urlsafe(24)

class Handler(BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", LAB)
        self.send_header("Access-Control-Allow-Methods", "POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Lab-Token")  # the browser checks this before every send

    def _from_lab(self):
        token = (self.headers.get("X-Lab-Token") or "").encode()
        return self.headers.get("Origin") == LAB and hmac.compare_digest(token, TOKEN.encode())

    def do_OPTIONS(self):
        self.send_response(204); self._cors(); self.end_headers()

    def do_POST(self):
        if not self._from_lab():
            # Read the refused body first: closing with it unread sends a TCP reset, which macOS delivers before the 403.
            self.rfile.read(min(int(self.headers.get("Content-Length", 0) or 0), 1 << 20))
            self.close_connection = True
            self.send_response(403); self._cors(); self.end_headers()
            self.wfile.write(b"refused: open the lab with the link receive.py printed"); return
        name = os.path.basename(self.path.strip("/"))
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if not ((name.endswith(".png") and body.startswith(b"\x89PNG")) or (name.endswith(".svg") and body.lstrip().startswith(b"<svg"))):
            self.send_response(400); self._cors(); self.end_headers(); return
        with open(os.path.join(OUT, name), "wb") as f:
            f.write(body)
        self.send_response(200); self._cors(); self.end_headers()
        self.wfile.write(f"saved {name} ({len(body)} bytes)".encode())

if __name__ == "__main__":
    print(f"open {LAB}/index.html#{TOKEN}", flush=True)
    HTTPServer(("127.0.0.1", 8767), Handler).serve_forever()
