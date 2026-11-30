#!/bin/sh
cd "${AMR_GATE_DIR:-$(dirname "$0")}" || exit 1
[ -n "$AMR_GATE_LOCKED" ] || AMR_GATE_LOCKED=1 exec /usr/bin/lockf -k -t 1800 /tmp/amr-gate.lockfile "$PWD/gate.sh" "$@" || exit 1
[ -n "$AMR_GATE_COPY" ] || { AMR_GATE_COPY=$(mktemp) && cp gate.sh "$AMR_GATE_COPY" && AMR_GATE_DIR=$PWD AMR_GATE_COPY=$AMR_GATE_COPY exec /bin/sh "$AMR_GATE_COPY" "$@"; } || exit 1
loose=$(grep -vE '^(#|cd |loose=|\[ -z|$)' gate.sh | grep -v '|| exit 1'); [ -z "$loose" ] || { echo "gate.sh lines must end in || exit 1:"; echo "$loose"; exit 1; }
scripts/notes-check.sh || exit 1
scripts/no-folder-locks.sh || exit 1
scripts/mcui-parse.sh || exit 1
scripts/mcui-address-comments.sh || exit 1
scripts/mcui-no-raw-memory.sh || exit 1
scripts/mcui-unread-stops.sh || exit 1
scripts/private-symbols.sh || exit 1
scripts/mcui-single-types.sh || exit 1
scripts/np-host-fence.sh || exit 1
scripts/no-quality-in-dialogs.sh || exit 1
scripts/favorites-one-path.sh || exit 1
scripts/download-menu-symbol.sh || exit 1
scripts/header-trailing-icon-one-path.sh || exit 1
scripts/header-icon-glass-search-only.sh || exit 1
scripts/tests/tap-zone.test.sh || exit 1
scripts/artist-photo-one-path.sh || exit 1
scripts/tests/artist-photo-one-path.test.sh || exit 1
scripts/tests/artist-photo.test.sh || exit 1
scripts/artist-credit-one-splitter.sh || exit 1
scripts/action-pill-one-path.sh || exit 1
scripts/delete-all-floating.sh || exit 1
scripts/swipe-delete-destructive.sh || exit 1
scripts/delete-swipe-one-way.sh || exit 1
scripts/tests/delete-swipe.test.sh || exit 1
scripts/no-press-shrink.sh || exit 1
scripts/tests/no-press-shrink.test.sh || exit 1
scripts/settings-dropdown-chevron.sh || exit 1
scripts/settings-dropdown-animation.sh || exit 1
scripts/settings-dropdown-no-animation.sh || exit 1
scripts/preview-no-divider.sh || exit 1
scripts/amr-env-debug-only.sh || exit 1
scripts/tests/amr-env-debug-only.test.sh || exit 1
scripts/create-audio-types-match.sh || exit 1
scripts/home-grid-one-path.sh || exit 1
scripts/search-field-one-path.sh || exit 1
scripts/toolbar-no-tint.sh || exit 1
scripts/native-segmented.sh || exit 1
scripts/tests/native-segmented.test.sh || exit 1
scripts/selection-one-path.sh || exit 1
scripts/artist-play-one-path.sh || exit 1
scripts/artist-header-one-path.sh || exit 1
scripts/one-start-playback.sh || exit 1
python3 scripts/text-button-universal.py || exit 1
scripts/tests/text-button.test.sh || exit 1
python3 scripts/sheet-no-accent.py || exit 1
scripts/tests/sheet-no-accent.test.sh || exit 1
python3 scripts/lone-button-section.py || exit 1
scripts/tests/lone-button-section.test.sh || exit 1
python3 scripts/button-outside-box.py || exit 1
scripts/tests/button-outside-box.test.sh || exit 1
scripts/no-done-button.sh || exit 1
scripts/tests/no-done-button.test.sh || exit 1
scripts/tests/download-ring-only.test.sh || exit 1
scripts/download-status-one-path.sh || exit 1
scripts/tests/download-status-one-path.test.sh || exit 1
scripts/sheet-heights.sh || exit 1
scripts/tests/sheet-heights.test.sh || exit 1
scripts/tests/one-start.test.sh || exit 1
scripts/tests/download-phase.test.sh || exit 1
scripts/tests/downloaded-videos.test.sh || exit 1
scripts/tests/download-reuse.test.sh || exit 1
scripts/tests/registry-prune.test.sh || exit 1
scripts/tests/album-order.test.sh || exit 1
scripts/tests/module-moves.test.sh || exit 1
scripts/tests/lyric-match.test.sh || exit 1
scripts/tests/catalog-identity.test.sh || exit 1
scripts/one-search-paint.sh || exit 1
scripts/tests/one-search-paint.test.sh || exit 1
scripts/tests-no-live-signin.sh || exit 1
scripts/tests/search-glass.test.sh || exit 1
scripts/tests/search-swipe.test.sh || exit 1
scripts/tests/page-dots.test.sh || exit 1
scripts/tests/floating-circle.test.sh || exit 1
scripts/tests/bottom-stack.test.sh || exit 1
scripts/floating-row-one-layout.sh || exit 1
scripts/tests/floating-row-one-layout.test.sh || exit 1
scripts/tests/bar-follow.test.sh || exit 1
scripts/tests/search-repeat.test.sh || exit 1
scripts/search-glass-one-path.sh || exit 1
scripts/search-one-row.sh || exit 1
scripts/tests/archive-title.test.sh || exit 1
scripts/list-action-row.sh || exit 1
scripts/tests/list-action-row.test.sh || exit 1
scripts/tests/list-box-gap.test.sh || exit 1
python3 scripts/popover-no-universal.py || exit 1
scripts/tests/popover-no-universal.test.sh || exit 1
scripts/tests/artist-header.test.sh || exit 1
scripts/tests/artist-play.test.sh || exit 1
scripts/tests/toolbar-no-tint.test.sh || exit 1
scripts/one-store.sh || exit 1
scripts/tests/one-store.test.sh || exit 1
scripts/one-file-store.sh || exit 1
scripts/tests/one-file-store.test.sh || exit 1
scripts/tests/favorite-symbol.test.sh || exit 1
scripts/tests/favorite-symbol-guard.test.sh || exit 1
scripts/tests/library-pins.test.sh || exit 1
scripts/tests/pin-menu.test.sh || exit 1
scripts/tests/song-row-badge.test.sh || exit 1
scripts/top-bar-one-button.sh || exit 1
scripts/tests/top-bar-one-button.test.sh || exit 1
scripts/tile-grid-one-path.sh || exit 1
scripts/tests/tile-grid-one-path.test.sh || exit 1
scripts/one-song-length.sh || exit 1
scripts/tests/one-song-length.test.sh || exit 1
scripts/song-pages-one-path.sh || exit 1
scripts/tests/song-pages.test.sh || exit 1
scripts/tests/music-folder-change.test.sh || exit 1
scripts/tests/favorites-file.test.sh || exit 1
scripts/tests/music-models.test.sh || exit 1
scripts/tests/tracker-text.test.sh || exit 1
scripts/tests/share-text.test.sh || exit 1
scripts/tests/share-text-guard.test.sh || exit 1
scripts/one-memo.sh || exit 1
scripts/tests/one-memo.test.sh || exit 1
scripts/tests/versioned-memo.test.sh || exit 1
scripts/tests/page-swipe.test.sh || exit 1
scripts/tests/page-swipe-guard.test.sh || exit 1
scripts/tests/library-jump.test.sh || exit 1
scripts/tests/mcui-add-to-playlist-sheet.test.sh || exit 1
scripts/tests-leave-app-tree-alone.sh || exit 1
scripts/tests/tests-leave-app-tree-alone.test.sh || exit 1
scripts/tests/workflow-hooks.test.sh || exit 1
scripts/one-work.sh || exit 1
scripts/tests/one-work.test.sh || exit 1
scripts/one-state.sh || exit 1
scripts/one-local-id.sh || exit 1
scripts/tests/one-local-id.test.sh || exit 1
scripts/shared-pieces-left.sh || exit 1
scripts/tests/shared-pieces-left.test.sh || exit 1
scripts/tests/one-state.test.sh || exit 1
scripts/no-build-wait-loops.sh || exit 1
scripts/tests-own-temp.sh || exit 1
scripts/np-no-touch-trackers.sh || exit 1
scripts/tests/np-close-window-watchers.test.sh || exit 1
scripts/tests/np-no-touch-trackers.test.sh || exit 1
scripts/tests/meaning-pages.test.sh || exit 1
scripts/one-enclosing-scroll.sh || exit 1
scripts/one-sliding-title.sh || exit 1
scripts/tests/one-sliding-title.test.sh || exit 1
scripts/tests/one-enclosing-scroll.test.sh || exit 1
scripts/tests/no-build-wait-loops.test.sh || exit 1
scripts/tests/tests-own-temp.test.sh || exit 1
scripts/mcui-no-placeholder-fields.sh || exit 1
scripts/tests/mcui-no-placeholder-fields.test.sh || exit 1
scripts/tests/tdd-check.test.sh || exit 1
scripts/tests/tdd-open-bugs.test.sh || exit 1
scripts/db-flush-outside-lock.sh || exit 1
scripts/tests/db-flush-outside-lock.test.sh || exit 1
zsh scripts/tests/duplicate-finder.test.sh || exit 1
zsh scripts/tests/version-duplicates.test.sh || exit 1
zsh scripts/tests/duplicate-library.test.sh || exit 1
scripts/tdd-check.sh || exit 1
swiftlint lint --quiet --strict --baseline .swiftlint-baseline.json || exit 1
scripts/website-no-placeholders.sh || exit 1
scripts/website-asset-version.sh || exit 1
zsh scripts/tests/website-asset-version.test.sh || exit 1
scripts/mcui-strict-check.sh || exit 1
scripts/tests/project-files-in-git.test.sh || exit 1
scripts/app-typecheck.sh || exit 1
scripts/lnpopup-no-new-uses.sh || exit 1
scripts/tests/home-page-by-name.test.sh || exit 1
touch .gate-passed || exit 1
scripts/tests/tab-bar-follows-page.test.sh || exit 1
