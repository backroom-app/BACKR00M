#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/picture-shape-test" Backroom/Views/Shared/Picture.swift Backroom/Views/Shared/Design.swift scripts/tests/picture-shape/main.swift 2>&1 || exit 1
"$tmpdir/picture-shape-test" || exit 1
grep -q 'fit: \.person' Backroom/Views/Artist/ArtistPhotoView.swift || { print "artist pictures round like profile pictures (PictureFit.person)"; exit 1 }
[[ $(grep -c '\.picture(side, \.person)' Backroom/Views/Shared/AvatarImage.swift) == 2 ]] || { print "profile photos and initial pictures round at the profile corner (PictureFit.person)"; exit 1 }
grep -q '\.picture(Self.faceSide, \.person)' Backroom/Views/Social/SocialProfileCode.swift || { print "the QR code's face rounds at the profile corner (PictureFit.person)"; exit 1 }
python3 scripts/continuous-corners.py . || exit 1
grep -q '\.picture(Self.coverSide, \.card)' Backroom/Views/Social/SongShareSheet.swift && grep -q 'PictureCardLook.songCode.nest' Backroom/Views/Social/SongShareSheet.swift || { print "the song code card's cover sits in its white box like every picture card (PictureCardLook.songCode)"; exit 1 }
grep -q 'PictureCardLook.profileCode.nest' Backroom/Views/Social/SocialProfileCode.swift || { print "the profile code card's face sits in its white box like every picture card (PictureCardLook.profileCode)"; exit 1 }
