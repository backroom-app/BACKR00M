# Core-Stats

Folder `Backroom/Core/Stats`: 1 files, 1 types, 5 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Views-Stats (1).

## Files

- `Core/Stats/StatsGraphHold.swift`: StatsGraphHold

## Types

### StatsGraphHold (enum)

Declared: `Core/Stats/StatsGraphHold.swift:3`

Used by 1 files: `Views/Stats/StatsGraph.swift` 5

- `static let pressSeconds: TimeInterval` (Core/Stats/StatsGraphHold.swift:4)
- `static let stillSlop: CGFloat` (Core/Stats/StatsGraphHold.swift:5)
- `static func bar(at x: CGFloat, width: CGFloat, count: Int) -> Int?` (Core/Stats/StatsGraphHold.swift:7)
- `static func center(of bar: Int, width: CGFloat, count: Int) -> CGFloat` (Core/Stats/StatsGraphHold.swift:12)
- `static func cardLeft(center: CGFloat, width: CGFloat, card: CGFloat, overhang: CGFloat) -> CGFloat` (Core/Stats/StatsGraphHold.swift:16)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### bar (2 types)

- MiniBarFrame: `Views/Onboarding/Tips.swift:242`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:7`

### center (3 types)

- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:9`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:12`
- WheelCart: `Views/Album/AlbumActionRow.swift:206`
