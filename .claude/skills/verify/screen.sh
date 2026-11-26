#!/bin/bash
OUT="$(cd "$(dirname "$0")" && pwd)/evidence/${1:-screen}-$(date +%Y%m%d-%H%M%S).png"
pymobiledevice3 developer dvt screenshot "$OUT" && echo "evidence: $OUT"
