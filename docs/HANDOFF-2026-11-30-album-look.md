# Album Look chat, Nov 30

Done:
- Album page see-through parts take on the album color through `.seeThrough(color)` (d19fea87, 056bdd03).
- Song-row 3-dots were plain: a SwiftUI Menu draws its label on its own, so the see-through blend was lost. `rowMenuHost` now draws the glyph outside and lays the Menu (clear label) over it (9d8d9c78). Owner confirmed the song-row dots were the ones meant; the top-bar 3-dot stays glass.
- Gate: `scripts/see-through-one-path.sh` stops album page Menus whose label is anything but a `Label` or `Color.clear`.

Open: owner to check on the next build that the row dots are tinted and a tap still opens the menu. Not installed by this chat.
