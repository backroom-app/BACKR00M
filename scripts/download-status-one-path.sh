#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rnE 'TrackDownloadStatus\.(make|of)\(|DownloadJobSnapshot\(' "$root" --include='*.swift' | grep -vE '/Backend/Downloads/AlbumDownload(s|Summary)\.swift:')
[ -z "$hits" ] || { echo "A song's download state comes only from AlbumDownloads (it also checks the saved downloads):"; echo "$hits"; exit 1; }
