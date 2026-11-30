import json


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
                if isinstance(b, dict) and b.get("type") == "tool_use" and any(w in str((b.get("input") or {}).get("command", "")) for w in ("sign-install", "install-commit")):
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
