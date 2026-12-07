import http.client
import http.server
import importlib.util
import os
import shutil
import sys
import threading
import unittest

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../.."))
WORK = sys.argv.pop(1)
LAB = "http://127.0.0.1:8765"
PNG = b"\x89PNG\r\n\x1a\nnew layer"


class NoServer:
    def __init__(self, *args, **kwargs):
        pass

    def serve_forever(self):
        pass


def load_receiver():
    copy = os.path.join(WORK, "scripts/icon-lab/receive.py")
    os.makedirs(os.path.dirname(copy), exist_ok=True)
    shutil.copy(os.path.join(REPO, "scripts/icon-lab/receive.py"), copy)
    real = http.server.HTTPServer
    http.server.HTTPServer = NoServer
    try:
        spec = importlib.util.spec_from_file_location("receive_copy", copy)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
    finally:
        http.server.HTTPServer = real
    return module


receive = load_receiver()
ASSETS = os.path.join(WORK, "AppleMusicReplica/Backroom.icon/Assets")
TOKEN = getattr(receive, "TOKEN", "no token in receive.py")


class ReceiverTests(unittest.TestCase):
    def setUp(self):
        shutil.rmtree(ASSETS, ignore_errors=True)
        os.makedirs(ASSETS)
        self.server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), receive.Handler)
        self.server.daemon_threads = True
        threading.Thread(target=self.server.serve_forever, kwargs={"poll_interval": 0.05}, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)

    def send(self, method, headers, body=PNG, name="noise.png"):
        conn = http.client.HTTPConnection("127.0.0.1", self.server.server_address[1], timeout=10)
        try:
            conn.request(method, "/" + name, body=body, headers=headers)
            resp = conn.getresponse()
            return resp.status, dict((k.lower(), v) for k, v in resp.getheaders()), resp.read()
        finally:
            conn.close()

    def written(self, name="noise.png"):
        path = os.path.join(ASSETS, name)
        if not os.path.exists(path):
            return None
        with open(path, "rb") as f:
            return f.read()

    def test_lab_page_with_token_saves_the_layer(self):
        status, _, _ = self.send("POST", {"Origin": LAB, "Content-Type": "image/png", "X-Lab-Token": TOKEN})
        self.assertEqual(status, 200)
        self.assertEqual(self.written(), PNG)

    def test_other_site_cannot_overwrite_icon_assets(self):
        status, _, _ = self.send("POST", {"Origin": "https://evil.example", "Content-Type": "text/plain"})
        self.assertEqual(status, 403)
        self.assertIsNone(self.written(), "a page from another site overwrote noise.png")

    def test_other_site_with_the_token_is_still_refused(self):
        status, _, _ = self.send("POST", {"Origin": "https://evil.example", "Content-Type": "text/plain", "X-Lab-Token": TOKEN})
        self.assertEqual(status, 403)
        self.assertIsNone(self.written())

    def test_lab_page_without_the_token_is_refused(self):
        status, _, _ = self.send("POST", {"Origin": LAB, "Content-Type": "image/png"})
        self.assertEqual(status, 403)
        self.assertIsNone(self.written())

    def test_wrong_token_is_refused(self):
        status, _, _ = self.send("POST", {"Origin": LAB, "Content-Type": "image/png", "X-Lab-Token": "guess"})
        self.assertEqual(status, 403)
        self.assertIsNone(self.written())

    def test_request_without_origin_is_refused(self):
        status, _, _ = self.send("POST", {"Content-Type": "image/png", "X-Lab-Token": TOKEN})
        self.assertEqual(status, 403)
        self.assertIsNone(self.written())

    def test_svg_from_another_site_is_refused(self):
        status, _, _ = self.send("POST", {"Origin": "null", "Content-Type": "text/plain"}, body=b"<svg/>", name="note.svg")
        self.assertEqual(status, 403)
        self.assertIsNone(self.written("note.svg"))

    def test_preflight_lets_the_lab_send_its_token(self):
        status, headers, _ = self.send("OPTIONS", {"Origin": LAB, "Access-Control-Request-Method": "POST",
                                                   "Access-Control-Request-Headers": "content-type,x-lab-token"}, body=None)
        self.assertEqual(status, 204)
        self.assertEqual(headers.get("access-control-allow-origin"), LAB)
        self.assertIn("x-lab-token", headers.get("access-control-allow-headers", "").lower())


if __name__ == "__main__":
    unittest.main()
