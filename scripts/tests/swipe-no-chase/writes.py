import re
import sys


def code_only(text):
    out = []
    stack = ["code"]
    depth = [0]
    i = 0
    while i < len(text):
        c = text[i]
        if stack[-1] == "code":
            if text.startswith('"""', i):
                stack.append('"""')
                depth.append(0)
                out.append("   ")
                i += 3
                continue
            if c == '"':
                stack.append('"')
                depth.append(0)
                out.append(" ")
                i += 1
                continue
            if c == "(":
                depth[-1] += 1
            elif c == ")":
                if depth[-1] == 0 and len(stack) > 1:
                    stack.pop()
                    depth.pop()
                    out.append(" ")
                    i += 1
                    continue
                depth[-1] -= 1
            out.append(c)
            i += 1
            continue
        quote = stack[-1]
        if text.startswith("\\(", i):
            stack.append("code")
            depth.append(0)
            out.append("  ")
            i += 2
            continue
        if c == "\\":
            out.append("  " if i + 1 < len(text) and text[i + 1] != "\n" else " ")
            i += 2
            continue
        if text.startswith(quote, i):
            stack.pop()
            depth.pop()
            out.append(" " * len(quote))
            i += len(quote)
            continue
        out.append("\n" if c == "\n" else " ")
        i += 1
    return "".join(out)


NAME = r"(?:frame|lane)"
WRITE = re.compile(r"(?<![\w$])(?:[\w?!]+\s*\.\s*)*(?P<name>" + NAME + r")\s*(?:[-+*/]?=)(?!=)")
DECLARED = re.compile(r"\b(?:let|var)\s+(?:\(\s*)?(?:\w+\s*,\s*)*$")
TUPLE = re.compile(r"\((?P<inside>[^()]*)\)\s*=(?!=)")
INOUT = re.compile(r"(?<!&)&(?![&=\s])(?:[\w?!]+\s*\.\s*)*" + NAME + r"\b")
STORAGE = re.compile(r"(?<![\w$])_" + NAME + r"\b")
KEY_PATH = re.compile(r"\\\s*(?:\w+\s*)?\.\s*" + NAME + r"\b")


def writes(code):
    found = []
    for match in WRITE.finditer(code):
        if DECLARED.search(code[max(0, match.start() - 40):match.start()]):
            continue
        found.append((code.count("\n", 0, match.start()) + 1, match.group("name")))
    for match in TUPLE.finditer(code):
        before = code[max(0, match.start() - 20):match.start()]
        if re.search(r"\b(?:let|var|case)\s*$", before):
            continue
        for name in re.findall(r"(?<![\w$.])(?:self\s*\.\s*)?(" + NAME + r")\b", match.group("inside")):
            found.append((code.count("\n", 0, match.start()) + 1, name))
    for pattern in (INOUT, STORAGE, KEY_PATH):
        for match in pattern.finditer(code):
            found.append((code.count("\n", 0, match.start()) + 1, match.group(0)))
    return found


def main(path):
    code = code_only(open(path, encoding="utf-8").read())
    found = writes(code)
    frames = [line for line, name in found if name == "frame"]
    lanes = [line for line, name in found if name == "lane"]
    other = [(line, name) for line, name in found if name not in ("frame", "lane")]
    counts = {name: len(re.findall(r"(?<![\w$])" + name + r"(?![\w$])", code)) for name in ("refreshStack", "update", "moved", "watch")}
    fail = 0
    if len(frames) != 1 or other:
        print(f"FAIL the row's frame is written {len(frames)} times (lines {frames}) and in other ways {other}: only once, inside update's withAnimation, so it never snaps (review M1, N1)")
        fail = 1
    if len(lanes) != 1:
        print(f"FAIL the row's lane is written {len(lanes)} times (lines {lanes}): only once, in refreshStack, which only update's withAnimation calls (review M1, N1)")
        fail = 1
    expected = {"refreshStack": 2, "update": 3, "moved": 6, "watch": 3}
    for name, count in expected.items():
        if counts[name] != count:
            print(f"FAIL {name} is named {counts[name]} times in the file, in any spelling, not {count}: MiniBarFrame calls it only where swipe-no-chase pins it (review M1, N1)")
            fail = 1
    return fail


sys.exit(main(sys.argv[1]))
