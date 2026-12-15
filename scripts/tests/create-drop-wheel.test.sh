#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
need() { grep -qE -- "$2" "$1" || { print -r -- "FAIL $3"; fail=1 } }
app=Backroom
create=$app/Views/Create/CreateView.swift
album=$app/Views/Album/AlbumDetailView.swift
pieces=$app/Views/Album/AlbumEditPieces.swift
wheel=$app/Views/Album/AlbumActionRow.swift
need $create 'editCart: AlbumEditCart\(onEdit: \{ editing = true \}, onArtwork: \{\}, onMerge: \{\}, onUpload: pickFiles\)' "your own drop gets the button wheel, its edit side uploads into the drop"
grep -q 'startsOnEditSide' $create && { print -r -- "FAIL your own drop's wheel opens on its Play side (owner, Dec 15: it only showed Share and Edit)"; fail=1 }
need $create 'onShareAlbum: share,' "your own drop's Share sits in the top bar and shares, it never opens Files (owner, Dec 15)"
need $album 'else if let editCart, hasThirdButton \|\| editCart\.onUpload != nil \{' "a drop shows the wheel even with no third button"
need $album 'if let upload = editCart\.onUpload \{' "a drop's edit side is Upload and Edit"
need $album 'CircleActionButton\(icon: "square\.and\.arrow\.up", action: upload\)' "Upload sits on the drop's edit side"
need $wheel 'var right: AnyView\?' "a wheel side can hold two buttons"
need $wheel 'shift: cart\.right == nil \? Self\.pairShift : 0' "a two-button side sits centered"
exit $fail
