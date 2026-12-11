#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
need() { grep -qE -- "$2" "$1" || { print -r -- "FAIL $3"; fail=1 } }
create=Backroom/Views/Create/CreateView.swift
album=Backroom/Views/Album/AlbumDetailView.swift
pieces=Backroom/Views/Album/AlbumEditPieces.swift
wheel=Backroom/Views/Album/AlbumActionRow.swift
need $create 'editCart: \.drop\(onEdit: .*onUpload: \{ importing = true \}\)' "your own drop gets the button wheel, its edit side uploads into the drop"
need $pieces 'static func drop\(.*\) -> AlbumEditCart' "one drop edit cart"
need $pieces 'AlbumEditCart\(onEdit: onEdit, onArtwork: \{\}, onMerge: \{\}, startsOnEditSide: true, onUpload: onUpload\)' "a drop's wheel starts on the edit side"
need $album 'else if let editCart, hasThirdButton \|\| editCart\.onUpload != nil \{' "a drop shows the wheel even with no third button"
need $album 'if let upload = editCart\.onUpload \{' "a drop's edit side is Upload and Edit"
need $album 'CircleActionButton\(icon: "square\.and\.arrow\.up", action: upload\)' "Upload sits on the drop's edit side"
need $wheel 'var right: AnyView\?' "a wheel side can hold two buttons"
need $wheel 'shift: cart\.right == nil \? Self\.pairShift : 0' "a two-button side sits centered"
exit $fail
