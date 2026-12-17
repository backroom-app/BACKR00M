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
print -r -- '{"workflow_runs": [{"head_sha": "HEAD"}, {"head_sha": "'${known[1,7]}'"}]}' > $tmpdir/short.json
print -r -- '{"workflow_runs": []}' > $tmpdir/none.json
coproc python3 -I -c '
import http.server, os, sys
folder = sys.argv[1]
class Api(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        name = self.path.split("/")[2]
        if name == "hang":
            import time; time.sleep(60); return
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
ask() { NO_PROXY=127.0.0.1 no_proxy=127.0.0.1 GH_TOKEN=x GITHUB_REPOSITORY=$1 GITHUB_API_URL=http://127.0.0.1:$port AMR_TDD_START=${2:-} AMR_GREEN_EXTRA=${3:-/dev/null} sh scripts/ci-last-green.sh 2>&1 }
out=$(ask green); [[ $? -eq 0 && $out == "AMR_TDD_GREEN=$known" ]] || { print -r -- "FAIL: a green head in this clone is not returned: $out"; fail=1 }
out=$(ask broken) && { print -r -- "FAIL: an API error passed instead of stopping the check: $out"; fail=1 }
[[ $out == *"did not list the green Gate runs"*"Re-run the job"* ]] || { print -r -- "FAIL: an API error does not say why and what to do: $out"; fail=1 }
out=$(ask strangers) && { print -r -- "FAIL: no green head in this clone passed: $out"; fail=1 }
[[ $out == *"none of the 1 green Gate runs"*"AMR_TDD_START"* ]] || { print -r -- "FAIL: no green head in this clone does not say why and what to do: $out"; fail=1 }
out=$(ask garbage) && { print -r -- "FAIL: an answer that is not JSON passed: $out"; fail=1 }
[[ $out == *"was not a list of runs"*"Re-run the job"* ]] || { print -r -- "FAIL: an answer that is not JSON does not say why: $out"; fail=1 }
out=$(ask short) && { print -r -- "FAIL: commit ids that are not 40 hex characters passed: $out"; fail=1 }
out=$(ask none) && { print -r -- "FAIL: no green run ever passed without a start point: $out"; fail=1 }
[[ $out == *"no Gate run has passed yet"*"AMR_TDD_START"* && $out != *"none of the"* ]] || { print -r -- "FAIL: no green run ever does not say so and name AMR_TDD_START: $out"; fail=1 }
out=$(ask none $known); [[ $? -eq 0 && $out == *"AMR_TDD_GREEN=$known"* ]] || { print -r -- "FAIL: AMR_TDD_START is not used as the start point: $out"; fail=1 }
out=$(ask none HEAD) && { print -r -- "FAIL: an AMR_TDD_START that is not a full commit id passed: $out"; fail=1 }
stray=$(git commit-tree -m "green run off this history" "$(git rev-parse 'HEAD^{tree}')")
print -r -- "{\"workflow_runs\": [{\"head_sha\": \"$stray\"}]}" > $tmpdir/stray.json
out=$(ask stray $known); [[ $? -eq 0 && $out == *"AMR_TDD_GREEN="*"$stray"* && $out == *"AMR_TDD_GREEN="*"$known"* ]] || { print -r -- "FAIL: AMR_TDD_START is dropped when a green run that is not under HEAD is in the clone (the check then walks all history): $out"; fail=1 }
grep -q 'AMR_TDD_START: ${{ vars.AMR_TDD_START }}' .github/workflows/gate.yml || { print "FAIL: the Gate workflow does not pass the AMR_TDD_START variable"; fail=1 }
grep -q 'ci-last-green.sh >> "$GITHUB_ENV" ||' .github/workflows/gate.yml && { print "FAIL: the Gate workflow falls back when the green heads cannot be read"; fail=1 }
print -r -- "$known # rewritten id" > $tmpdir/extra.txt
out=$(ask strangers "" $tmpdir/extra.txt); [[ $? -eq 0 && $out == "AMR_TDD_GREEN=$known" ]] || { print -r -- "FAIL: a commit listed in .tdd/green-extra is not used as green: $out"; fail=1 }
started=$SECONDS
out=$(AMR_GITHUB_SECONDS=2 ask hang) && { print -r -- "FAIL: a GitHub that never answers passed: $out"; fail=1 }
(( SECONDS - started < 20 )) || { print -r -- "FAIL: a GitHub that never answers held the check for $((SECONDS - started)) s"; fail=1 }
[[ $out == *"did not list the green Gate runs"* ]] || { print -r -- "FAIL: a GitHub that never answers does not say why: $out"; fail=1 }
[[ $fail -eq 0 ]] && print "ci-last-green: ok"
exit $fail
