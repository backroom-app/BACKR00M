#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
server=
trap '[[ -n $server ]] && kill $server 2>/dev/null; rm -rf "$tmpdir"' EXIT
fail=0
known=$(git rev-parse HEAD)
print -r -- "{\"workflow_runs\": [{\"head_sha\": \"$known\"}, {\"head_sha\": \"1111111111111111111111111111111111111111\"}]}" > $tmpdir/green.json
print -r -- '{"workflow_runs": [{"head_sha": "1111111111111111111111111111111111111111"}]}' > $tmpdir/strangers.json
print -r -- 'not json' > $tmpdir/garbage.json
coproc python3 -I -c '
import http.server, os, sys
folder = sys.argv[1]
class Api(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        name = self.path.split("/")[2]
        path = os.path.join(folder, name + ".json")
        if not os.path.exists(path):
            self.send_response(500); self.end_headers(); return
        body = open(path, "rb").read()
        self.send_response(200); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *args):
        pass
s = http.server.HTTPServer(("127.0.0.1", 0), Api)
print(s.server_port, flush=True)
s.serve_forever()
' $tmpdir
server=$!
read -p port || { print "FAIL: the stand-in API did not start"; exit 1 }
ask() { NO_PROXY=127.0.0.1 no_proxy=127.0.0.1 GH_TOKEN=x GITHUB_REPOSITORY=$1 GITHUB_API_URL=http://127.0.0.1:$port sh scripts/ci-last-green.sh 2>&1 }
out=$(ask green); [[ $? -eq 0 && $out == "AMR_TDD_GREEN=$known" ]] || { print -r -- "FAIL: a green head in this clone is not returned: $out"; fail=1 }
out=$(ask broken) && { print -r -- "FAIL: an API error passed instead of stopping the check: $out"; fail=1 }
[[ $out == *"did not list the green Gate runs"* ]] || { print -r -- "FAIL: an API error does not say why: $out"; fail=1 }
out=$(ask strangers) && { print -r -- "FAIL: no green head in this clone passed: $out"; fail=1 }
[[ $out == *"no start point"* ]] || { print -r -- "FAIL: no green head does not say why: $out"; fail=1 }
out=$(ask garbage) && { print -r -- "FAIL: an answer that is not JSON passed: $out"; fail=1 }
grep -q 'ci-last-green.sh >> "$GITHUB_ENV" ||' .github/workflows/gate.yml && { print "FAIL: the Gate workflow falls back when the green heads cannot be read"; fail=1 }
[[ $fail -eq 0 ]] && print "ci-last-green: ok"
exit $fail
