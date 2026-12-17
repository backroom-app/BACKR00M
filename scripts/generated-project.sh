#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
command -v xcodegen >/dev/null 2>&1 || exec zsh scripts/skip-step.sh "generated-project: no xcodegen, skipped"
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
xcodegen generate --quiet --spec project.yml --project "$tmp" || { print -r -- "generated-project: xcodegen could not make the project from project.yml"; exit 1 }
zsh scripts/release-strip.sh "$tmp/Backroom.xcodeproj/project.pbxproj" project.yml
