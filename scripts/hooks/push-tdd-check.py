#!/usr/bin/env python3
import json, os, re, shlex, subprocess, sys, tempfile

GIT_OPTS_WITH_VALUE = {"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--exec-path", "--config-env"}
PUSH_OPTS_WITH_VALUE = {"-o", "--push-option", "--repo", "--receive-pack", "--exec", "--signed"}


def segments(cmd):
    lexer = shlex.shlex(cmd, posix=True, punctuation_chars=";&|\n()")
    lexer.whitespace_split = True
    part = []
    try:
        for tok in lexer:
            if tok and set(tok) <= set(";&|\n()"):
                if part:
                    yield part
                part = []
            else:
                part.append(tok)
    except ValueError:
        part = cmd.split()
    if part:
        yield part


def pushes(cmd, cwd):
    found = []
    for words in segments(cmd):
        while words and (re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", words[0]) or words[0] in ("env", "command", "exec", "time", "nohup")):
            words = words[1:]
        if not words:
            continue
        if words[0] == "cd" and len(words) > 1:
            cwd = os.path.normpath(os.path.join(cwd, os.path.expanduser(words[1])))
            continue
        if words[0] in ("zsh", "bash", "sh") and ("-c" in words[1:] or "-lc" in words[1:]):
            i = max(words.index(f) for f in ("-c", "-lc") if f in words)
            if i + 1 < len(words):
                found += pushes(words[i + 1], cwd)
            continue
        if os.path.basename(words[0]) != "git":
            continue
        i, here = 1, cwd
        while i < len(words) and words[i].startswith("-"):
            w = words[i]
            if w == "-C" and i + 1 < len(words):
                here = os.path.normpath(os.path.join(here, os.path.expanduser(words[i + 1])))
            if w in GIT_OPTS_WITH_VALUE:
                i += 1
            i += 1
        if i < len(words) and words[i] == "push":
            found.append((here, words[i + 1:]))
    return found


def git(repo, *args, check=True):
    r = subprocess.run(["git", "-C", repo] + list(args), capture_output=True, text=True, timeout=120)
    if check and r.returncode != 0:
        raise RuntimeError((r.stderr or r.stdout).strip().splitlines()[-1:] or ["git %s failed" % args[0]])
    return r.stdout.strip()


def refuse(msg):
    print(msg, file=sys.stderr)
    sys.exit(2)


def targets(repo, args):
    positional, skip, flags = [], False, set()
    for a in args:
        if skip:
            skip = False
            continue
        if a.startswith("-"):
            flags.add(a.split("=")[0])
            if a in PUSH_OPTS_WITH_VALUE:
                skip = True
            continue
        positional.append(a)
    if flags & {"--all", "--mirror", "--branches"}:
        refuse("push-tdd-check: push one branch at a time (git push <remote> <branch>), so its commits can be checked first.")
    if flags & {"-d", "--delete"} or (flags & {"--tags"} and len(positional) < 2):
        return None, []
    remote = positional[0] if positional else None
    specs = positional[1:]
    branch = git(repo, "symbolic-ref", "-q", "--short", "HEAD", check=False)
    if remote is None:
        remote = git(repo, "config", "branch.%s.remote" % branch, check=False) or "origin"
    if not specs:
        if not branch:
            refuse("push-tdd-check: HEAD is detached; name what to push (git push <remote> HEAD:<branch>).")
        specs = [branch]
    out = []
    for s in specs:
        s = s.lstrip("+")
        if s.startswith("refs/tags/"):
            continue
        src, _, dst = s.partition(":")
        if not src:
            continue
        dst = dst or (branch if src == "HEAD" else src)
        dst = re.sub(r"^refs/heads/", "", dst)
        out.append((src, dst))
    return remote, out


def remote_base(repo, remote, dst, commit):
    try:
        heads = git(repo, "ls-remote", "--symref", remote, "HEAD", "refs/heads/" + dst)
    except Exception as e:
        refuse("push-tdd-check: could not reach remote '%s' (%s), so the commits being pushed cannot be checked. Nothing was pushed; try again when it can be reached." % (remote, e))
    tip = None
    default = None
    for line in heads.splitlines():
        m = re.match(r"^ref: refs/heads/(\S+)\s+HEAD$", line)
        if m:
            default = m.group(1)
        parts = line.split()
        if len(parts) == 2 and parts[1] == "refs/heads/" + dst:
            tip = parts[0]
    try:
        if tip:
            git(repo, "fetch", "-q", remote, dst)
            return tip
        default = default or "main"
        git(repo, "fetch", "-q", remote, default)
        base_tip = git(repo, "rev-parse", "FETCH_HEAD")
        return git(repo, "merge-base", base_tip, commit)
    except Exception as e:
        refuse("push-tdd-check: could not fetch from remote '%s' (%s), so the commits being pushed cannot be checked. Nothing was pushed." % (remote, e))


def listed_green(repo):
    ask = os.environ.get("AMR_TDD_ASK") or "sh scripts/ci-last-green.sh"
    env = dict(os.environ)
    try:
        url = subprocess.run(["git", "-C", repo, "remote", "get-url", "origin"], capture_output=True, text=True).stdout.strip()
        m = re.search(r"[/:]([^/]+/[^/]+?)(\.git)?$", url)
        if m and not env.get("GITHUB_REPOSITORY"):
            env["GITHUB_REPOSITORY"] = m.group(1)
        if not env.get("GH_TOKEN"):
            try:
                env["GH_TOKEN"] = subprocess.run(["gh", "auth", "token"], capture_output=True, text=True, timeout=30).stdout.strip()
            except Exception:
                env.pop("GH_TOKEN", None)
        out = subprocess.run(ask, shell=True, cwd=repo, env=env, capture_output=True, text=True, timeout=60).stdout
    except Exception:
        return []
    for line in out.splitlines():
        if line.startswith("AMR_TDD_GREEN="):
            return line[len("AMR_TDD_GREEN="):].split()
    return []


def run_check(repo, commit, green):
    green = " ".join([green] + listed_green(repo))
    env = dict(os.environ)
    env.update(AMR_TDD_GREEN=green, AMR_TDD_ASK="false", AMR_GATE_LISTS="scripts/gate/portable.txt", GITHUB_ACTIONS="true")
    env.pop("AMR_TDD_ROOT", None)
    if os.path.isdir("/opt/swift/usr/bin"):
        env["PATH"] = "/opt/swift/usr/bin:" + env.get("PATH", "")
    head = git(repo, "rev-parse", "HEAD")
    tmp = None
    where = repo
    if head != commit:
        tmp = tempfile.mkdtemp(prefix="push-tdd-")
        where = os.path.join(tmp, "tree")
        git(repo, "worktree", "add", "-q", "--detach", where, commit)
    try:
        if not os.path.isfile(os.path.join(where, "scripts/tdd-check.sh")):
            return 0, ""
        r = subprocess.run(["zsh", "scripts/tdd-check.sh"], cwd=where, env=env, capture_output=True, text=True, timeout=1500)
        return r.returncode, r.stdout + r.stderr
    finally:
        if tmp:
            git(repo, "worktree", "remove", "--force", where, check=False)
            subprocess.run(["rm", "-rf", tmp])


def main():
    data = json.load(sys.stdin)
    cmd = str((data.get("tool_input") or {}).get("command", ""))
    if "push" not in cmd:
        return 0
    cwd = data.get("cwd") or os.getcwd()
    for here, args in pushes(cmd, cwd):
        if "-n" in args or "--dry-run" in args:
            continue
        try:
            repo = git(here, "rev-parse", "--show-toplevel")
        except Exception:
            continue
        remote, specs = targets(repo, args)
        for src, dst in specs:
            try:
                commit = git(repo, "rev-parse", "--verify", src + "^{commit}")
            except Exception:
                continue
            green = remote_base(repo, remote, dst, commit)
            code, out = run_check(repo, commit, green)
            if code == 0:
                continue
            lines = [l for l in out.splitlines() if l.startswith("tdd: commit") or "fails at" in l or "nothing checked" in l or "no trailer allows" in l]
            if not lines:
                lines = out.splitlines()[-15:]
            refuse("push-tdd-check: the commits pushed to %s/%s fail the test-first check (scripts/tdd-check.sh from %s), so the push was stopped:\n%s" % (remote, dst, green[:12], "\n".join(lines[:15])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
