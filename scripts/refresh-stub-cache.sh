#!/bin/sh
DD="$1"
STUBS="$(cd "$(dirname "$0")/.." && pwd)/Stubs"
for m in "$DD"/Build/Intermediates.noindex/SwiftExplicitPrecompiledModules/*.swiftmodule; do
  [ -e "$m" ] || continue
  base=$(basename "$m"); name=${base%%-*}
  [ -d "$STUBS/$name.framework" ] || continue
  [ -n "$(find "$STUBS/$name.framework" "$STUBS/$name.stub.swift" -newer "$m" 2>/dev/null | head -1)" ] && rm -f "$m"
done
exit 0
