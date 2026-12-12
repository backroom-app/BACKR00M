#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "${MUTATIONS_ROOT:-$here/..}" || exit 1
exec python3 -I - "${MUTATIONS_LIST:-scripts/mutations.tsv}" <<'PY'
import os, sys
path = sys.argv[1]
bad = []
for number, line in enumerate(open(path), 1):
    fields = line.rstrip("\n").split("\t")
    if number == 1 or not line.strip():
        continue
    if len(fields) != 5:
        bad.append(f"{path}:{number}: a row has {len(fields)} fields, not 5 (file, original, replacement, suite, why)")
        continue
    file, original, replacement, suite, why = fields
    if not os.path.isfile(file):
        bad.append(f"{path}:{number}: {file} does not exist ({why})")
        continue
    count = open(file).read().count(original)
    if count != 1:
        bad.append(f"{path}:{number}: '{original}' occurs {count} times in {file}, not once ({why})")
    if not os.path.isfile(f"Tests/BackroomCoreTests/{suite}.swift"):
        bad.append(f"{path}:{number}: no suite file Tests/BackroomCoreTests/{suite}.swift ({why})")
if bad:
    print("Every mutation row must name text that occurs once in its file and a suite that exists; fix or remove these rows:")
    print("\n".join(bad))
    sys.exit(1)
PY
