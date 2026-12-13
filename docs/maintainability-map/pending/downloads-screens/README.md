# Pending: screens stop observing the downloader (branch dl-screens-a581, never pushed)

Base commit: 7ade8c87d8166188c9d4a4ab9b1d5e4ec02aef96 (on the branch since b5b8f783). Apply on a branch from it with `git am docs/maintainability-map/pending/downloads-screens/*.patch`, then merge into the branch with a merge commit and run `python3 scripts/code-map.py --write`.
Red proofs: none needed (new Core type DownloadJobRows with its own suite; the rest is moves). Suggested mutation row: DownloadJobSnapshot.swift `return job.isCompleted ? 2 : 0` -> `return job.isCompleted ? 0 : 2`, DownloadJobRowsTests.
What it does: DownloadJobSnapshot (Core) is the one job value; LibraryState .downloads carries it and gains `case downloadLine(String?)` for the Queue status line; AlbumDownloads.job/jobs/batchLine read LibraryState; 8 screens drop `@ObservedObject OfflineDownloadManager.shared` (files naming the downloader outside the door 12 -> 5); DownloadJobRows.shown orders the Queue job log.
Reviewer conditions (session_017c3W6sGdEjFEVopgTnGmhW, 00:06 UTC Dec 13), to apply before merging:
- DownloadJobSnapshot carries no public fileURL: savedFile(for:) is the one file answer (make it internal to the downloads folder or drop it).
- Not both error and failure fields: one failure field (DownloadFailure, with its words).
- Only Downloads.swift applies .downloadLine and .downloads; the one-state check gets that line; batchLine stays the only read.
- The line clears in the same apply turn as .downloadBatchFinished; after a relaunch with waiting batches the line shows what resumeAtLaunch sets, never nil while a batch waits (say so in the door).
- DownloadAccessoryIDs (one main turn later is OK) moves behind the door: AlbumDownloads.accessoryIDs from LibraryState.downloads plus saved matches, or from LibraryState.shown(...).download; no loadRemap() in a screen file.
