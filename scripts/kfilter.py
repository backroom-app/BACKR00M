#!/usr/bin/env python3
"""kfilter "<question>" "<shell command>"

Runs the command, asks Kios (free) which output lines answer the question, and prints
only those lines, verbatim from the real output. Kios returns line numbers only, so it
cannot alter text. Full output is saved; the footer names the file.
"""
import json, os, re, subprocess, sys, tempfile, urllib.request

MODEL = os.environ.get("KFILTER_MODEL", "deepseek-v4-flash-free")
URL = "https://kiosapi.com/v1/chat/completions"
SMALL = 60          # output this short is printed as is
CHUNK = 40_000      # chars per Kios request (its token limit is low)


def key():
    if os.environ.get("KIOS_API_KEY"):
        return os.environ["KIOS_API_KEY"]
    for line in open(os.path.expanduser("~/.dsh/agent/creds.env")):
        if line.startswith("KIOS_API_KEY="):
            return line.split("=", 1)[1].strip().strip('"\'')
    sys.exit("kfilter: KIOS_API_KEY not found")


def parse_ranges(text, n):
    picked = set()
    for a, b, single in re.findall(r"(\d+)\s*(?:-|\.\.|–)\s*(\d+)|(\d+)", text):
        lo, hi = sorted((int(a or single), int(b or single)))
        picked.update(i for i in range(lo, hi + 1) if 1 <= i <= n)
    return picked


def ask(question, numbered):
    body = {"model": MODEL, "temperature": 0, "messages": [
        {"role": "system", "content": "You select lines. Reply ONLY with line numbers or ranges "
         "(e.g. 3, 10-14) of the lines that answer or support the question, including lines needed "
         "to understand them. Reply NONE if no line is relevant. No other text."},
        {"role": "user", "content": f"Question: {question}\n\nOutput:\n{numbered}"}]}
    req = urllib.request.Request(URL, json.dumps(body).encode(), {
        "Content-Type": "application/json", "Authorization": f"Bearer {key()}", "User-Agent": "curl/8.7.1"})
    with urllib.request.urlopen(req, timeout=240) as r:
        return json.load(r)["choices"][0]["message"]["content"] or ""


def main():
    if sys.argv[1:] == ["--selftest"]:
        assert parse_ranges("3, 10-12, 99", 20) == {3, 10, 11, 12}
        assert parse_ranges("NONE", 20) == set()
        assert parse_ranges("5..6", 20) == {5, 6}
        return print("ok")
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    question, cmd = sys.argv[1:]
    out = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    lines = (out.stdout + out.stderr).splitlines()
    if len(lines) <= SMALL:
        print("\n".join(lines))
        sys.exit(out.returncode)
    fd, path = tempfile.mkstemp(prefix="kfilter-", suffix=".txt",
                                dir=os.environ.get("KFILTER_DIR"))
    with os.fdopen(fd, "w") as f:
        f.write("\n".join(lines))
    picked, chunk, failed = set(), [], False
    for i, line in enumerate(lines + [None], 1):
        if line is not None:
            chunk.append(f"{i}: {line}")
        if line is None or sum(map(len, chunk)) > CHUNK:
            try:
                picked |= parse_ranges(ask(question, "\n".join(chunk)), len(lines))
            except Exception as e:  # Kios down/slow: fall back to the head
                failed = str(e)
            chunk = []
    if failed and not picked:
        picked = set(range(1, SMALL + 1))
    prev = 0
    for i in sorted(picked):
        if i != prev + 1:
            print("…")
        print(lines[i - 1])
        prev = i
    note = f"; kios error: {failed}" if failed else ""
    print(f"[kfilter: {len(picked)}/{len(lines)} lines shown; full output: {path}{note}]")
    sys.exit(out.returncode)


if __name__ == "__main__":
    main()
