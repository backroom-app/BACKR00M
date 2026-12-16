# Music.app values read straight from the binary

iOS 27.0.1 (24A446), Music.app main executable. Each value is a lazy global (zero in the file,
set once by a `swift_once` initializer); the initializer was decompiled and is quoted here.

| Global | Set by | Value | Used in |
|---|---|---|---|
| 0x1014d2e38 | 0x1005c47f4 | `UISpringTimingParameters(mass: 1.0, stiffness: 300.0, damping: 40.0, initialVelocity: (0, 0))` | 0x1001a857c: `UIView.animate(withSpringTimingParameters:delay:options:animations:completion:)` (MusicUtilities helper), delay 0 |
| 0x1014d2e30 | 0x1005c4888 | `CAMediaTimingFunction(controlPoints: 0.75, 0, 0.25, 1)` | 0x1001a857c, next to the spring above |
| 0x1014d3650 | 0x1008f3b5c | `Int(50).seconds / Int(2048).seconds` (MusicUtilities `Int.seconds`) = 50/2048 | 0x1006f53e0: duration = value * view width when the width is over a threshold, else `8.seconds` |

How to read more of these: find the `swift_once(&DAT_x, FUN_y)` before the read, then export
`FUN_y` with `scripts/reverse/ghidra/ExportCallTree.java` and seed regex `^FUN_y$`, depth 1.
