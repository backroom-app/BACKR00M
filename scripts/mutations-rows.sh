#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${MUTATIONS_ROOT:-$here/..}" || exit 1
exec python3 -I - "${MUTATIONS_LIST:-scripts/mutations.tsv}" <<'PY'
import os, re, sys
path = sys.argv[1]
bad = []
seen = {}
literal = re.compile(r'"(?:[^"\\]|\\[^(])*"|\b\d[\d_]*(?:\.\d+)?\b')
declared = re.compile(r'\b(?:enum|struct|class|actor|protocol|extension|typealias|func|var|let)\s+([A-Za-z_]\w*)')
for number, line in enumerate(open(path), 1):
    fields = line.rstrip("\n").split("\t")
    if number == 1 or not line.strip():
        continue
    where = f"{path}:{number}"
    if len(fields) != 5:
        bad.append(f"{where}: a row has {len(fields)} fields, not 5 (file, original, replacement, suite, why)")
        continue
    file, original, replacement, suite, why = fields
    if not why.strip():
        bad.append(f"{where}: the row says no why (what bug the plant stands for)")
    if (file, original, replacement) in seen:
        bad.append(f"{where}: the same plant as row {seen[(file, original, replacement)]} ({why})")
    seen.setdefault((file, original, replacement), number)
    if replacement == original:
        bad.append(f"{where}: the replacement is the original, so nothing is planted ({why})")
    if not (file.startswith("Backroom/") or re.match(r"Packages/[^/]+/Sources/", file)):
        bad.append(f"{where}: {file} is not app code; a plant goes into the code under test ({why})")
    if literal.sub("#", original) == literal.sub("#", replacement) and not why.startswith("rule:"):
        bad.append(f"{where}: the plant only changes a number or a string; keep it only for a CLAUDE.md rule, with a why starting 'rule:' ({why})")
    if not os.path.isfile(file):
        bad.append(f"{where}: {file} does not exist ({why})")
        continue
    text = open(file).read()
    count = text.count(original)
    if count != 1:
        bad.append(f"{where}: '{original}' occurs {count} times in {file}, not once ({why})")
    suite_file = f"Tests/BackroomCoreTests/{suite}.swift"
    if not os.path.isfile(suite_file):
        bad.append(f"{where}: no suite file {suite_file} ({why})")
        continue
    names = set(declared.findall(text)) - {"body", "id", "value", "count", "result", "text"}
    suite_text = open(suite_file).read()
    if not any(re.search(r"\b" + re.escape(name) + r"\b", suite_text) for name in names):
        bad.append(f"{where}: {suite} names nothing declared in {file}, so it does not test that file ({why})")
if bad:
    print("Every mutation row must plant a real change once into the code under test, with a why, and name a suite that tests that file; fix or remove these rows:")
    print("\n".join(bad))
    sys.exit(1)
PY
