# UI library picks

Goal: one UI library that covers every screen and can't break. That means:
- Looks (effects) are locked once picked. Rounds after that change structure: what an element holds and where things sit.
- Every layout is tried with very long names, the largest text size and an iPhone SE before it can be picked.
- Each winner becomes one shared component, and a gate rule stops hand-made copies (same pattern as the rules in CLAUDE.md).

Live pages:
- Library (screens + elements): https://claude.ai/artifact/KNLJuhGbr1vi52wLFwGVFV (library.html)
- UI Lab (experimental, working prototypes): https://claude.ai/artifact/H65eKTLHYjybfDkwutfPcw (lab.html)

## Decisions

| Element | Pick | Notes |
|---|---|---|
| Action button look | A (Today) | Solid accent capsule, glass sheen (`.universal`). Owner: "I don't want effects over structure, I want new structure." |

## Structure round 1 (library.html): waiting on picks
Owner (Dec 7): "Not just that, how stuff is arranged". Read as whole screens, so the page now leads with screens: Library home, album page, artist page, search, Stats overview, Settings home (3 ways each), then the elements.
Album actions, song row, album tile, setting row, section header, page header, sheet, download state, item menu, page switching, empty state.
Stress finding: item menu B (header + grid) cuts its labels at the largest text size.

## Found in the code (Dec 7)
173 hand-set font sizes (~25 values) and ~15 corner radii outside the shared pieces. After the picks: a small set of type and radius tokens, and a gate rule against raw sizes.

## UI Lab round 1 (lab.html): waiting on keeps
Owner (Dec 7): "I want u to build experimental ui", and removed the names / text size / phone controls from the library page.
Experiments: record crate, color wall, mood pad, dial player, type to play, listening river, queue deck.

## Notes (Dec 7)
Owner wants to comment on parts, e.g. "mostly no, but one thing would fit the app now". Both pages load notes.js: a verdict (lab only: Keep it / Take a part / Not this), pins on the exact spot of a phone, and a free note. Notes save on the device and to each artifact's database, collection `notes`, docs `<page>--<item>`; read them with db_list.
Delete: every concept has a trash button (both pages). Deleted items hide for good on that device and save to the database with deleted: true; drop them from the next round.
