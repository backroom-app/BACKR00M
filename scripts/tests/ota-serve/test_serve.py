import http.client
import http.server
import importlib.util
import os
import shutil
import socketserver
import sys
import threading
import unittest
from unittest import mock

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../.."))
WORK = os.path.join(sys.argv.pop(1), "ota")
MANIFEST = b"""<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>items</key><array><dict>
<key>assets</key><array><dict><key>kind</key><string>software-package</string>
<key>url</key><string>https://phone-host.example/App-7.ipa</string></dict></array>
<key>metadata</key><dict><key>bundle-identifier</key><string>com.example.app</string>
<key>bundle-version</key><string>7</string><key>kind</key><string>software</string>
<key>title</key><string>App 7</string></dict>
</dict></array></dict></plist>
"""
FILES = {
    "install.html": b"<html>install</html>",
    "upload.html": b"<html>upload</html>",
    "manifest.plist": MANIFEST,
    "build.txt": b"build 7\n",
    "App-7.ipa": b"current app",
    "Old-6.ipa": b"old app",
    "requests.log": b"12:00:00 GET /secret\n",
    "serve.log": b"server log\n",
    "cmd.txt": b"cycle-1\n",
    "uploads/120000-trace.txt": b"private evidence",
}


class NoServer:
    allow_reuse_address = False

    def __init__(self, *args, **kwargs):
        pass

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def serve_forever(self):
        pass


def load_server():
    for name, data in FILES.items():
        path = os.path.join(WORK, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as fh:
            fh.write(data)
    copy = os.path.join(WORK, "serve.py")
    shutil.copy(os.path.join(REPO, "ota/serve.py"), copy)
    real = socketserver.TCPServer
    socketserver.TCPServer = NoServer
    try:
        spec = importlib.util.spec_from_file_location("serve_copy", copy)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
    finally:
        socketserver.TCPServer = real
    return module


serve = load_server()
TOKEN = getattr(serve, "TOKEN", "no token in serve.py")
UPLOADS = os.path.join(WORK, "uploads")


class ServeTests(unittest.TestCase):
    def setUp(self):
        self.before = set(os.listdir(UPLOADS))
        self.server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), serve.Handler)
        self.server.daemon_threads = True
        threading.Thread(target=self.server.serve_forever, kwargs={"poll_interval": 0.05}, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)

    def request(self, method, path, body=None, headers=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.server.server_address[1], timeout=10)
        try:
            conn.request(method, path, body=body, headers=headers or {})
            resp = conn.getresponse()
            return resp.status, resp.getheader("Content-Type"), resp.read()
        finally:
            conn.close()

    def headers_only(self, path, headers):
        conn = http.client.HTTPConnection("127.0.0.1", self.server.server_address[1], timeout=10)
        try:
            conn.putrequest("POST", path)
            for name, value in headers.items():
                conn.putheader(name, value)
            conn.endheaders()
            resp = conn.getresponse()
            return resp.status
        finally:
            conn.close()

    def new_uploads(self):
        return set(os.listdir(UPLOADS)) - self.before

    def test_install_files_are_served(self):
        for name in ("install.html", "upload.html", "manifest.plist", "build.txt", "App-7.ipa"):
            status, _, body = self.request("GET", "/" + name)
            self.assertEqual(status, 200, name)
            self.assertEqual(body, FILES[name], name)
        status, kind, _ = self.request("GET", "/manifest.plist")
        self.assertEqual(kind, "application/x-plist")
        status, _, body = self.request("HEAD", "/App-7.ipa")
        self.assertEqual(status, 200)

    def test_folder_listing_is_hidden(self):
        for path in ("/", "/uploads/", "/tools/"):
            status, _, body = self.request("GET", path)
            self.assertEqual(status, 404, path)
            self.assertNotIn(b"120000-trace.txt", body)

    def test_logs_uploads_and_other_files_are_hidden(self):
        for path in ("/requests.log", "/serve.log", "/serve.py", "/cmd.txt", "/Old-6.ipa",
                     "/uploads/120000-trace.txt", "/%72equests.log", "/./requests.log", "/install.html/"):
            status, _, body = self.request("GET", path)
            self.assertEqual(status, 404, path)
            self.assertNotIn(b"private evidence", body)
            self.assertNotIn(b"/secret", body)
            status, _, _ = self.request("HEAD", path)
            self.assertEqual(status, 404, path)

    def test_upload_without_the_key_is_refused(self):
        status, _, _ = self.request("POST", "/upload?name=x.txt", body=b"from a web page",
                                    headers={"Content-Type": "text/plain"})
        self.assertEqual(status, 403)
        self.assertEqual(self.new_uploads(), set())

    def test_upload_with_a_wrong_key_is_refused(self):
        status, _, _ = self.request("POST", "/upload?name=x.txt", body=b"guess",
                                    headers={"X-Upload-Token": "guess"})
        self.assertEqual(status, 403)
        self.assertEqual(self.new_uploads(), set())

    def test_upload_with_the_key_is_saved(self):
        status, _, body = self.request("POST", "/upload?name=../clip.mov", body=b"evidence",
                                       headers={"X-Upload-Token": TOKEN})
        self.assertEqual(status, 200)
        self.assertEqual(body, b"saved\n")
        saved = self.new_uploads()
        self.assertEqual(len(saved), 1)
        name = saved.pop()
        self.assertTrue(name.endswith("-.._clip.mov"), name)
        with open(os.path.join(UPLOADS, name), "rb") as fh:
            self.assertEqual(fh.read(), b"evidence")

    def test_oversized_upload_is_refused(self):
        with mock.patch.object(serve, "MAX_UPLOAD", 10, create=True):
            status = self.headers_only("/upload?name=big.mov", {"X-Upload-Token": TOKEN, "Content-Length": "11"})
        self.assertEqual(status, 413)
        self.assertEqual(self.new_uploads(), set())

    def test_upload_without_a_length_is_refused(self):
        status = self.headers_only("/upload?name=chunked.mov", {"X-Upload-Token": TOKEN, "Transfer-Encoding": "chunked"})
        self.assertEqual(status, 411)
        self.assertEqual(self.new_uploads(), set())

    def test_post_to_another_path_is_refused(self):
        status, _, _ = self.request("POST", "/install.html?name=x.txt", body=b"x",
                                    headers={"X-Upload-Token": TOKEN})
        self.assertEqual(status, 404)
        self.assertEqual(self.new_uploads(), set())


if __name__ == "__main__":
    unittest.main()
