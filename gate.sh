#!/bin/sh
cd "$(dirname "$0")" || exit 1
swiftlint lint --quiet --strict --baseline .swiftlint-baseline.json
