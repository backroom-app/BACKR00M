#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
server=
trap '[[ -n $server ]] && kill $server 2>/dev/null; rm -rf "$tmpdir"' EXIT
out=$tmpdir/track-downloader-size-test
kit=Packages/TrackerKit/Sources/TrackerKit
swiftc -o "$out" $kit/TrackDownloader.swift $kit/Models.swift scripts/tests/track-downloader-size/main.swift 2>&1 || exit 1
coproc python3 -I -c '
import http.server
class Song(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"song" if self.path.endswith("/small.m4a") else b"x" * 5000
        self.send_response(200)
        self.send_header("Content-Type", "audio/mp4")
        if not self.path.endswith("/nolength.m4a"):
            self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self, *args):
        pass
s = http.server.HTTPServer(("127.0.0.1", 0), Song)
print(s.server_port, flush=True)
s.serve_forever()
'
server=$!
read -p port || { echo "FAIL the test server did not start"; exit 1 }
no_proxy=127.0.0.1 NO_PROXY=127.0.0.1 "$out" "$tmpdir/downloads" "http://127.0.0.1:$port"
