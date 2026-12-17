#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
downloads=$app/Backend/Library/OfflineDownloadManager.swift
fail=0
{
  echo 'import Foundation'
  echo 'enum OfflineDownloadMap {'
  sed -n '/static func rebased(/,/^    }$/p' $downloads
  echo '}'
  echo 'enum DatabaseStore {'
  sed -n '/static func canonicalLocalPath(/,/^    }$/p' $app/Backend/Library/DatabaseStore.swift
  echo '}'
} > $tmpdir/map.swift
out=$tmpdir/download-map-cache-test
if swiftc -swift-version 6 -o "$out" $tmpdir/map.swift Backroom/Core/Library/SongKey.swift scripts/tests/download-map-cache/main.swift >$tmpdir/build.log 2>&1; then
  "$out" || fail=1
else
  echo "FAIL the download map test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
grep -q 'rebased(FileDefaults.shared.dictionary(forKey: remapKey)' $downloads \
  || { echo "FAIL the download map is read back through rebased"; fail=1 }
grep -qF 'map[remoteID] = DatabaseStore.canonicalLocalPath(localURL.path)' $downloads \
  || { echo "FAIL a new download is saved with the same path spelling the map is read back with"; fail=1 }
grep -qF 'remapCache.set(value)' $downloads \
  || { echo "FAIL saving the download map keeps it in memory instead of rebuilding it on the next read"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: download map cache"
exit $fail
