import glob
import hashlib
import json
import math
import os
import plistlib
import re
import select
import shutil
import subprocess
import sys
import tempfile
import time
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CORE = [
    "Backroom/Core/Support/NamedScreen.swift",
    "Backroom/Core/Library/HomePage.swift",
    "Backroom/Core/Shared/FavoriteSymbol.swift",
]
MAIN = "scripts/screens/main.swift"
FLAG = "-AMR-screen"
SHOTS = 6
BOOT_SECONDS = 300
READY = re.compile(r"^SCREEN-READY (\S+) top=([0-9.]+) scale=([0-9.]+)\s*$")
FAIL = re.compile(r"^SCREEN-FAIL (\S+) (.*)$")
PID = re.compile(r":\s*(\d+)\s*$")


class Timeout(Exception):
    pass


def names():
    folder = tempfile.mkdtemp()
    try:
        binary = os.path.join(folder, "screens")
        sources = [os.path.join(ROOT, p) for p in CORE + [MAIN]]
        subprocess.run(["swiftc", "-o", binary] + sources, check=True, cwd=folder)
        out = subprocess.run([binary, "names"], check=True, capture_output=True, text=True).stdout
        return [line for line in out.splitlines() if line]
    finally:
        shutil.rmtree(folder, ignore_errors=True)


def left(deadline):
    return deadline - time.monotonic()


def run(args, deadline, floor=0.0):
    remaining = max(left(deadline), floor)
    if remaining <= 0:
        raise Timeout(" ".join(args[:3]))
    try:
        return subprocess.run(args, capture_output=True, timeout=remaining)
    except subprocess.TimeoutExpired:
        raise Timeout(" ".join(args[:3]))


def text(result):
    return (result.stdout + result.stderr).decode("utf-8", "replace").strip()


class Console:
    def __init__(self, fd, log):
        self.fd = fd
        self.log = log
        self.tail = b""
        self.ended = False

    def lines(self, wait):
        if self.ended:
            return []
        ready, _, _ = select.select([self.fd], [], [], max(wait, 0))
        if not ready:
            return []
        chunk = os.read(self.fd, 65536)
        if not chunk:
            self.ended = True
            rest, self.tail = self.tail, b""
            return [self.decode(rest)] if rest else []
        self.log.write(chunk)
        self.log.flush()
        parts = (self.tail + chunk).split(b"\n")
        self.tail = parts.pop()
        return [self.decode(p) for p in parts]

    def drain(self):
        while not self.ended and select.select([self.fd], [], [], 0)[0]:
            self.lines(0)

    @staticmethod
    def decode(raw):
        return raw.rstrip(b"\r").decode("utf-8", "replace")


class Shot:
    def __init__(self, path):
        self.path = path
        with open(path, "rb") as f:
            self.data = f.read()
        self.rows = None

    def row_hashes(self, counter):
        if self.rows is None:
            counter[0] += 1
            self.rows = [hashlib.sha256(r).digest() for r in png_rows(self.data)]
        return self.rows

    def below(self, mask, counter):
        rows = self.row_hashes(counter)
        return hashlib.sha256(b"".join(rows[mask:])).hexdigest()


def same(a, b, mask, counter):
    if a.data == b.data:
        return True
    return a.below(mask, counter) == b.below(mask, counter)


def png_rows(data):
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a PNG")
    at = 8
    idat = []
    width = height = depth = kind = None
    while at < len(data):
        size = int.from_bytes(data[at:at + 4], "big")
        name = data[at + 4:at + 8]
        body = data[at + 8:at + 8 + size]
        at += 12 + size
        if name == b"IHDR":
            width = int.from_bytes(body[0:4], "big")
            height = int.from_bytes(body[4:8], "big")
            depth, kind, interlace = body[8], body[9], body[12]
            if interlace:
                raise ValueError("interlaced PNG")
        elif name == b"IDAT":
            idat.append(body)
        elif name == b"IEND":
            break
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[kind]
    unit = max(1, channels * depth // 8)
    stride = (width * channels * depth + 7) // 8
    raw = zlib.decompress(b"".join(idat))
    rows = []
    prior = bytearray(stride)
    for y in range(height):
        start = y * (stride + 1)
        kind_of_filter = raw[start]
        line = bytearray(raw[start + 1:start + 1 + stride])
        unfilter(kind_of_filter, line, prior, unit)
        rows.append(bytes(line))
        prior = line
    return rows


def unfilter(kind, line, prior, unit):
    n = len(line)
    if kind == 0:
        return
    if kind == 1:
        for i in range(unit, n):
            line[i] = (line[i] + line[i - unit]) & 255
    elif kind == 2:
        for i in range(n):
            line[i] = (line[i] + prior[i]) & 255
    elif kind == 3:
        for i in range(n):
            a = line[i - unit] if i >= unit else 0
            line[i] = (line[i] + ((a + prior[i]) >> 1)) & 255
    elif kind == 4:
        for i in range(n):
            a = line[i - unit] if i >= unit else 0
            b = prior[i]
            c = prior[i - unit] if i >= unit else 0
            p = a + b - c
            pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
            line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
    else:
        raise ValueError("unknown PNG filter %d" % kind)


def mask_rows(top, scale):
    return int(math.ceil(top * scale))


def reports():
    return set(glob.glob(os.path.expanduser("~/Library/Logs/DiagnosticReports/Backroom*.ips")))


class Run:
    def __init__(self, udid, app, out, deadline):
        self.udid = udid
        self.app = app
        self.out = out
        self.deadline = deadline
        self.index = os.path.join(out, "index.txt")
        self.work = tempfile.mkdtemp()
        self.results = {}

    def simctl(self, *args):
        return ["xcrun", "simctl"] + list(args)

    def write_index(self, line):
        with open(self.index, "a") as f:
            f.write(line + "\n")

    def head(self, bundle):
        bound = time.monotonic() + BOOT_SECONDS
        boot = run(self.simctl("bootstatus", self.udid, "-b"), bound)
        if boot.returncode != 0:
            raise SystemExit("the simulator did not boot: " + text(boot))
        bar = run(self.simctl("status_bar", self.udid, "override", "--time", "9:41", "--batteryState", "charged",
                              "--batteryLevel", "100", "--cellularBars", "4", "--wifiBars", "3"), bound)
        status = "ok" if bar.returncode == 0 else "failed: " + text(bar)
        print("status bar override: " + status)
        device, runtime = "unknown", "unknown"
        listing = run(self.simctl("list", "devices", "-j"), bound)
        try:
            for key, devices in json.loads(listing.stdout)["devices"].items():
                for d in devices:
                    if d.get("udid") == self.udid:
                        device, runtime = d.get("name", "unknown"), key
        except (ValueError, KeyError, AttributeError):
            pass
        locale = self.spawned(bound, "defaults", "read", "-g", "AppleLocale")
        zone = self.spawned(bound, "date", "+%Z")
        commit = os.environ.get("GITHUB_SHA") or subprocess.run(
            ["git", "-C", ROOT, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip() or "unknown"
        os.makedirs(self.out, exist_ok=True)
        with open(self.index, "w") as f:
            f.write("commit\t%s\n" % commit)
            f.write("device\t%s\n" % device)
            f.write("runtime\t%s\n" % runtime)
            f.write("image\t%s %s\n" % (os.environ.get("ImageOS", "unknown"), os.environ.get("ImageVersion", "unknown")))
            f.write("locale\t%s\n" % locale)
            f.write("timezone\t%s\n" % zone)
            f.write("statusbar\t%s\n" % status)
            f.write("bundle\t%s\n" % bundle)

    def spawned(self, bound, *args):
        result = run(self.simctl("spawn", self.udid, *args), bound)
        value = result.stdout.decode("utf-8", "replace").strip()
        return value if result.returncode == 0 and value else "unknown"

    def screen(self, bundle, name, number):
        deadline = time.monotonic() + self.deadline
        before = reports()
        log_path = os.path.join(self.out, "console-%s-%d.log" % (name, number))
        log = open(log_path, "wb")
        row = {"result": "", "sha": "-", "shot": "-", "slow": 0, "network": "-", "said": False, "mask": 0}
        proc = None
        console = None
        try:
            run(self.simctl("uninstall", self.udid, bundle), deadline)
            reset = run(self.simctl("keychain", self.udid, "reset"), deadline)
            if reset.returncode != 0:
                log.write(("keychain reset failed: %s\n" % text(reset)).encode())
            install = run(self.simctl("install", self.udid, self.app), deadline)
            if install.returncode != 0:
                row["result"] = "install failed: " + text(install)
                return row
            proc = subprocess.Popen(
                self.simctl("launch", "--console-pty", "--terminate-running-process", self.udid, bundle, FLAG, name),
                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            console = Console(proc.stdout.fileno(), log)
            pid, top, scale = None, None, None
            while row["result"] == "" and top is None:
                remaining = left(deadline)
                if remaining <= 0:
                    row["result"] = "deadline passed before SCREEN-READY"
                    break
                for line in console.lines(remaining):
                    if pid is None and line.strip():
                        found = PID.search(line)
                        pid = found.group(1) if found else "unknown"
                    if line.startswith("SCREEN-"):
                        row["said"] = True
                    ready = READY.match(line)
                    fail = FAIL.match(line)
                    if ready and ready.group(1) == name:
                        top, scale = float(ready.group(2)), float(ready.group(3))
                        break
                    if fail and fail.group(1) == name:
                        row["result"] = "SCREEN-FAIL " + fail.group(2)
                        break
                if console.ended and row["result"] == "" and top is None:
                    row["result"] = "console ended (crash?)"
            if top is None:
                return row
            row["network"] = self.probe(pid, deadline, console)
            log.write(("network: %s\n" % row["network"]).encode())
            self.pictures(name, number, mask_rows(top, scale), deadline, console, row)
            return row
        except Timeout as gone:
            row["result"] = "timeout: " + str(gone)
            return row
        finally:
            self.close(bundle, proc, console, deadline, log)
            for found in sorted(reports() - before):
                shutil.copy(found, self.out)

    def probe(self, pid, deadline, console):
        if pid is None or not pid.isdigit():
            return "no pid"
        try:
            result = run(["lsof", "-a", "-i", "-n", "-P", "-p", pid], deadline)
        except FileNotFoundError:
            return "no lsof"
        console.drain()
        lines = text(result).splitlines()[1:]
        if result.returncode != 0 and not lines:
            return "none"
        return "; ".join(" ".join(l.split()) for l in lines) or "none"

    def pictures(self, name, number, mask, deadline, console, row):
        folder = os.path.join(self.work, "pass%d" % number, name)
        os.makedirs(folder, exist_ok=True)
        counter = [0]
        previous = None
        for i in range(1, SHOTS + 1):
            path = os.path.join(folder, "%d.png" % i)
            shot = run(self.simctl("io", self.udid, "screenshot", path), deadline)
            console.drain()
            if shot.returncode != 0 or not os.path.isfile(path):
                row["result"] = "screenshot failed: " + text(shot)
                row["slow"] = counter[0]
                return
            current = Shot(path)
            if previous is not None and same(previous, current, mask, counter):
                keep = os.path.join(self.out, "pass%d" % number)
                os.makedirs(keep, exist_ok=True)
                shutil.copy(path, os.path.join(keep, name + ".png"))
                row.update(result="ready", sha=hashlib.sha256(current.data).hexdigest(), shot=i,
                           slow=counter[0], picture=current, mask=mask)
                return
            previous = current
        row["result"] = "still moving"
        row["slow"] = counter[0]

    def close(self, bundle, proc, console, deadline, log):
        try:
            if proc is not None:
                try:
                    run(self.simctl("terminate", self.udid, bundle), deadline, floor=1.0)
                except Timeout:
                    log.write(b"terminate did not return\n")
                try:
                    proc.wait(timeout=max(left(deadline), 1.0))
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
                (console or Console(proc.stdout.fileno(), log)).drain()
                proc.stdout.close()
        finally:
            log.close()

    def one_pass(self, bundle, screens, number):
        for name in screens:
            row = self.screen(bundle, name, number)
            self.results[(name, number)] = row
            self.write_index("\t".join([name, "pass=%d" % number, "result=%s" % row["result"], "sha=%s" % row["sha"],
                                        "shot=%s" % row["shot"], "slow=%d" % row["slow"], "network=%s" % row["network"]]))
            print("%s pass %d: %s" % (name, number, row["result"]), flush=True)

    def compare(self, screens):
        failed = []
        for name in screens:
            counter = [0]
            first, second = self.results.get((name, 1)), self.results.get((name, 2))
            if not first or not second or first["result"] != "ready" or second["result"] != "ready":
                equal = "no (not pictured in both passes)"
            else:
                mask = max(first["mask"], second["mask"])
                equal = "yes" if same(first["picture"], second["picture"], mask, counter) else "no"
            if equal == "yes":
                os.remove(os.path.join(self.out, "pass2", name + ".png"))
            else:
                failed.append("%s: pass 2 differs from pass 1 (%s)" % (name, equal))
            self.write_index("equal\t%s\t%s\tdecodes=%d" % (name, equal, counter[0]))
        return failed


def take(udid, app, out, deadline):
    with open(os.path.join(app, "Info.plist"), "rb") as f:
        bundle = plistlib.load(f)["CFBundleIdentifier"]
    screens = names()
    print("screens: %s; worst case %d s (%d screens x 2 passes x %g s)" % (
        " ".join(screens), len(screens) * 2 * deadline, len(screens), deadline), flush=True)
    work = Run(udid, app, out, deadline)
    try:
        try:
            work.head(bundle)
        except Timeout as gone:
            print("FAILED the simulator did not answer within %d s: %s" % (BOOT_SECONDS, gone))
            return 1
        work.one_pass(bundle, screens, 1)
        failed = ["%s (pass 1): %s" % (n, work.results[(n, 1)]["result"])
                  for n in screens if work.results[(n, 1)]["result"] != "ready"]
        if not any(work.results[(n, 1)]["said"] for n in screens):
            work.write_index("pass2\tskipped: console channel carried nothing")
            failed.append("console channel carried nothing: no screen in pass 1 printed a SCREEN- line")
        else:
            work.one_pass(bundle, screens, 2)
            failed += ["%s (pass 2): %s" % (n, work.results[(n, 2)]["result"])
                       for n in screens if work.results[(n, 2)]["result"] != "ready"]
            failed += work.compare(screens)
    finally:
        shutil.rmtree(work.work, ignore_errors=True)
    for line in failed:
        print("FAILED " + line)
    return 1 if failed else 0


def main(argv):
    if argv[:1] == ["names"]:
        print("\n".join(names()))
        return 0
    if argv[:1] == ["run"]:
        rest = argv[1:]
        deadline = 90.0
        if rest[:1] == ["--deadline"] and len(rest) >= 2:
            deadline = float(rest[1])
            rest = rest[2:]
        if len(rest) == 3:
            return take(rest[0], rest[1], rest[2], deadline)
    print("usage: take.py names | take.py run [--deadline <s>] <udid> <app> <out>", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
