import json
import os
import re
import shlex

INSTALL_SCRIPTS = ("sign-install.sh", "install-commit.sh")
SHELLS = ("sh", "bash", "zsh")
PREFIXES = SHELLS + ("exec", "nohup", "time", "caffeinate", "env", "command", "lockf", "timeout", "do", "then", "else", "if", "while", "until", "!", "{")


def is_install(cmd):
    text = cmd.replace("\\\n", " ")
    text = re.sub(r"<<-?[ \t]*(['\"]?)(\w+)\1([^\n]*)\n.*?^[ \t]*\2[ \t]*$", r"\3", text, flags=re.S | re.M)
    lex = shlex.shlex(text, posix=True, punctuation_chars=";&|()<>\n")
    lex.whitespace = " \t\r"
    lex.whitespace_split = True
    lex.commenters = ""
    try:
        tokens = list(lex)
    except ValueError:
        return any(name in cmd for name in INSTALL_SCRIPTS)
    words = []
    for token in tokens + ["\n"]:
        if set(token) <= set(";&|()\n"):
            if runs_install(words):
                return True
            words = []
        else:
            words.append(token)
    return False


def runs_install(words):
    prefix = ""
    i = 0
    while i < len(words):
        word = words[i]
        name = os.path.basename(word)
        if name in INSTALL_SCRIPTS:
            return True
        if name in PREFIXES:
            prefix = name
        elif prefix in SHELLS and re.match(r"-[a-z]*c$", word):
            return i + 1 < len(words) and is_install(words[i + 1])
        elif prefix in SHELLS and word == "-n":
            return False
        elif prefix == "lockf" and word == "-t":
            i += 1
        elif prefix in ("lockf", "timeout") and not word.startswith("-"):
            prefix = ""
        elif not (word.startswith("-") or re.match(r"\w+=", word)):
            return False
        i += 1
    return False


def entries(path):
    out = []
    for line in open(path, errors="ignore"):
        try:
            out.append(json.loads(line))
        except ValueError:
            pass
    return [e for e in out if not e.get("isSidechain")]


def is_owner_message(e):
    if e.get("type") != "user" or e.get("isMeta"):
        return False
    c = (e.get("message") or {}).get("content")
    if isinstance(c, list):
        c = " ".join(b.get("text", "") for b in c if isinstance(b, dict) and b.get("type") == "text")
    return isinstance(c, str) and c.strip() != "" and not c.lstrip().startswith("<")


def context_tokens(es):
    for e in reversed(es):
        u = (e.get("message") or {}).get("usage") if e.get("type") == "assistant" else None
        if u:
            return u.get("input_tokens", 0) + u.get("cache_read_input_tokens", 0) + u.get("cache_creation_input_tokens", 0)
    return 0


def installs_since_owner_spoke(es):
    n = 0
    for e in es:
        if is_owner_message(e):
            n = 0
        elif e.get("type") == "assistant":
            for b in (e.get("message") or {}).get("content") or []:
                if isinstance(b, dict) and b.get("type") == "tool_use" and is_install(str((b.get("input") or {}).get("command", ""))):
                    n += 1
    return n


def owner_message_count(es):
    return sum(1 for e in es if is_owner_message(e))


def warn_once(key):
    import os, tempfile
    path = os.path.join(tempfile.gettempdir(), "amr-warned-" + key)
    if os.path.exists(path):
        return False
    open(path, "w").close()
    return True
