#!/bin/bash
set -e
here=$(cd "$(dirname "$0")" && pwd)
tools=${1:?usage: scripts/linux/setup.sh <tools folder>}
mkdir -p "$tools/cgshim" "$tools/bin"
real=$(command -v swiftc)
"$real" -emit-module -emit-library -static -parse-as-library -module-name CoreGraphics \
  -emit-module-path "$tools/cgshim/CoreGraphics.swiftmodule" -o "$tools/cgshim/libCoreGraphics.a" \
  "$here/CoreGraphics.swift"
cat > "$tools/bin/swiftc" <<EOF
#!/bin/sh
exec "$real" -I "$tools/cgshim" -L "$tools/cgshim" -lCoreGraphics "\$@"
EOF
chmod +x "$tools/bin/swiftc"
echo "$tools/bin"
