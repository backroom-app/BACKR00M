import json
import math
import re
import subprocess
import sys

root = "."
args = sys.argv[1:]
if args and args[0] not in ("--json", "--check"):
    root = args.pop(0)
mode = args[0] if args else "--write"
looks_file = "Backroom/Views/Shared/PictureCardLooks.swift"
design_file = "Backroom/Views/Shared/Design.swift"
doc_file = "docs/PICTURE-CARDS.md"
text_sizes = {"largeTitle": 34, "title": 28, "title2": 22, "title3": 20, "headline": 17, "body": 17, "callout": 16,
              "subheadline": 15, "footnote": 13, "caption": 12, "caption2": 11}


def design_values():
    values = {}
    section = None
    for line in open(f"{root}/{design_file}"):
        opened = re.match(r"\s{4}enum (\w+) \{", line)
        if opened:
            section = opened.group(1)
            continue
        found = re.match(r"\s+static let (\w+): CGFloat = ([-\d.]+)\s*$", line)
        if found and section:
            values[f"Design.{section}.{found.group(1)}"] = float(found.group(2))
    return values


design = design_values()
rule = {name: design[f"Design.Shared.{name}"] for name in
        ("pictureCornerShare", "pictureCornerCap", "picturePadding", "picturePaddingSide")}
rule["boxCorner"] = design["Design.List.boxCorner"]


def number(expr):
    expr = expr.strip()
    if re.fullmatch(r"[-\d.]+", expr):
        return float(expr)
    return design.get(expr)


def padding(side):
    return rule["picturePadding"] * math.sqrt(max(0.0, side) / rule["picturePaddingSide"])


def nest(side):
    pad = padding(side)
    box = min(rule["boxCorner"], (side + 2 * pad) / 2)
    picture = min(side * rule["pictureCornerCap"], max(side * rule["pictureCornerShare"], box - pad))
    return picture, pad, min(box, picture + pad)


def column(width):
    square = rule["picturePadding"] ** 2 / rule["picturePaddingSide"]
    pad = math.sqrt(square * square + square * width) - square
    side = width - 2 * pad
    picture = min(side * rule["pictureCornerCap"], max(side * rule["pictureCornerShare"], rule["boxCorner"] - pad))
    return side, picture, pad, rule["boxCorner"]


def font(expr):
    if expr is None:
        return None
    expr = expr.strip()
    system = re.fullmatch(r"\.system\(size: ([\w.]+)\)", expr)
    if system:
        return f"{fmt(number(system.group(1)))} ({system.group(1)})"
    style = re.match(r"\.(\w+)", expr)
    weight = re.search(r"\.weight\(\.(\w+)\)", expr)
    size = text_sizes.get(style.group(1)) if style else None
    return f"{size} ({style.group(1)}{' ' + weight.group(1) if weight else ''})" if size else expr


def fmt(value):
    if value is None:
        return "-"
    return f"{value:.2f}".rstrip("0").rstrip(".")


def split_args(body):
    parts, depth, current, quoted = [], 0, "", False
    for char in body:
        if char == '"':
            quoted = not quoted
        if quoted:
            current += char
            continue
        if char in "([":
            depth += 1
        elif char in ")]":
            depth -= 1
        if char == "," and depth == 0:
            parts.append(current)
            current = ""
        else:
            current += char
    if current.strip():
        parts.append(current)
    return {part.split(":", 1)[0].strip(): part.split(":", 1)[1].strip() for part in parts if ":" in part}


source = open(f"{root}/{looks_file}").read()
views = [name for name in subprocess.run(["git", "-C", root, "ls-files", "Backroom/*.swift"], capture_output=True,
                                         text=True).stdout.split() if not name.endswith("PictureCardLooks.swift")]
view_text = {name: open(f"{root}/{name}").read() for name in views}
looks = []
for match in re.finditer(r"static let (\w+) = PictureCardLook\(", source):
    start = match.end() - 1
    depth, end = 0, start
    while True:
        if source[end] == "(":
            depth += 1
        elif source[end] == ")":
            depth -= 1
            if depth == 0:
                break
        end += 1
    fields = split_args(source[start + 1:end])
    key = match.group(1)
    side = number(fields["side"])
    use = re.compile(r"PictureCardLook\.%s\b|look: \.%s\b|pictureBoxRow\(\.%s\b" % (key, key, key))
    used = sorted(name for name, text in view_text.items() if use.search(text))
    if side == 0:
        side, picture, pad, box = column(329)
        note = "column card: padding solved from the card width (329 here)"
    else:
        picture, pad, box = nest(side)
        note = ""
    looks.append({
        "look": f"PictureCardLook.{key}",
        "name": json.loads(fields["name"]),
        "line": source.count("\n", 0, match.start()) + 1,
        "side": side, "sideFrom": fields["side"],
        "pictureCorner": picture, "padding": pad, "boxCorner": box,
        "spacing": number(fields.get("spacing", "0")), "spacingFrom": fields.get("spacing", "0"),
        "textGap": number(fields.get("textGap", "0")), "textGapFrom": fields.get("textGap", "0"),
        "fonts": {role: font(fields.get(role)) for role in ("title", "subtitle", "detail") if fields.get(role)},
        "usedIn": used, "note": note,
    })

if mode == "--json":
    print(json.dumps({"rule": rule, "file": looks_file, "looks": looks}, indent=2))
    sys.exit(0)

lines = [
    "# Picture cards",
    "",
    f"Written by `scripts/picture-cards.py` from `{looks_file}`. Do not edit by hand.",
    "",
    "Every picture that sits in a box (cards, chips, boxed list rows, code card centers) takes its size, gaps and fonts from one `PictureCardLook`. Its corner, padding and box corner come from `Picture.card(side)`: padding "
    f"{fmt(rule['picturePadding'])} at a {fmt(rule['picturePaddingSide'])} pt picture, growing with the square root of the picture; picture corner {fmt(rule['pictureCornerCap'] * 100)}% of its side (big art {fmt(rule['pictureCornerShare'] * 100)}%); box corner = picture corner + padding, never past {fmt(rule['boxCorner'])}; every corner continuous (squircle).",
    "",
    "A new card or boxed row: add a `PictureCardLook` next to the closest one below and copy its values. Never set a picture card's size, padding, corner, gap or font anywhere else.",
    "",
    "| Look | Item | Picture | Picture corner | Padding | Box corner | Gap to text | Text gap | Fonts | Used in |",
    "|---|---|---|---|---|---|---|---|---|---|",
]
for look in looks:
    fonts = "<br>".join(f"{role} {value}" for role, value in look["fonts"].items()) or "-"
    used = "<br>".join(f"`{name.replace('Backroom/Views/', '')}`" for name in look["usedIn"]) or "-"
    item = look["name"] + (f" ({look['note']})" if look["note"] else "")
    lines.append(f"| [`{look['look']}`](../{looks_file}#L{look['line']}) | {item} | {fmt(look['side'])} (`{look['sideFrom']}`) | {fmt(look['pictureCorner'])} | {fmt(look['padding'])} | {fmt(look['boxCorner'])} | {fmt(look['spacing'])} (`{look['spacingFrom']}`) | {fmt(look['textGap'])} (`{look['textGapFrom']}`) | {fonts} | {used} |")
doc = "\n".join(lines) + "\n"
if mode == "--check":
    current = open(f"{root}/{doc_file}").read() if __import__("os").path.exists(f"{root}/{doc_file}") else ""
    if current != doc:
        print(f"{doc_file} is out of date: run python3 scripts/picture-cards.py")
        sys.exit(1)
    sys.exit(0)
open(f"{root}/{doc_file}", "w").write(doc)
