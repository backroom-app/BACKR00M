// Literal port attempt of MediaCoreUI/PPT+Scrubber.swift (iOS 27.0.1, 24A446). Nothing in this file is compiled code: the single
// function that lives in it was only partly read, and the instructions say unread parts are comment lines only.
// NOT in the app target yet.
//
// Membership evidence: "MediaCoreUI/PPT+Scrubber.swift" is referenced at 0x1cdf6ef20, 0x1cdf6f1cc, 0x1cdf6f46c, 0x1cdf6f6fc, 0x1cdf6f810,
// every time as the file argument of swift_unexpectedError (filename length 0x1e). These are the resume points of ONE async function
// (a Swift async state machine: task_alloc / task_switch / resume closures 0x1cdf6e9bc .. 0x1cdf6f7d0), not 15 independent functions.
// The `line` argument of each unexpectedError call is 12, 14, 16, 18, 20 (w4 = 0xc, 0xe, 0x10, 0x12, 0x14): five `try!`-style
// ContinuousClock sleeps, two source lines apart. The code before it (0x1cdf6e858) and the signposter code after it (0x1cdf6f844+,
// "Looper Configuration", "Geometry Computation", "Looper Begin Playback") are neighbours; whether they are in this file is NOT proven
// (no file string in them).
//
// Depends on (other files): PPTRunnerModifier (descriptor 0x1ce240a2c, not read), the PPT test host object whose field at +0x68 holds an
// object with a Combine PassthroughSubject at +0x70 (type not read).
//
// What was read (async function body, entry 0x1cdf6e9bc; arguments: Double d0 (+0x10), object x0 (+0x18), pairs x1/x2 (+0x20/+0x28),
// x3/x4 (+0x30/+0x38), context +0x40..):
//   0x1cdf6e9f8  ContinuousClock metadata; five task_alloc for the sleeps (0x1cdf6ea48..0x1cdf6ea7c); hops to MainActor.shared executor (0x1cdf6ea90..0x1cdf6eae8)  => @MainActor
//   0x1cdf6eb70  sleep #1: Duration = 2e18 attoseconds = 2 seconds (x0 = 0x1bc16d674ec80000, x1 = 0, tolerance nil, clock ContinuousClock), `try await`; error path rethrows (no unexpectedError)
//   0x1cdf6ed18  call 0x1cdf6e858(d0, x0, x1, x2, x3, x4) = unread helper (computes Date() and 5220 * d0, see below)
//   0x1cdf6ed24  sleep #2: Duration.seconds(Double at 0x1ce1eb600 = 0.1)
//   0x1cdf6ef18  unexpectedError (line 12) after sleep #2's resume
//   0x1cdf6efac  witness call at slot 0x28 of a protocol (x1 = witness table +0x38) returns object; object[+0x68][+0x70] is a PassthroughSubject<enum, Never>
//   0x1cdf6efc0  PassthroughSubject.send(raw 1)   (byte 1 stored at stack +0x100)
//   0x1cdf6f034  sleep #3: 2e18 attoseconds = 2 seconds
//   0x1cdf6f1cc  unexpectedError (line 14)
//   0x1cdf6f254  PassthroughSubject.send(raw 2)   (byte 2 at +0x101)
//   0x1cdf6f278  sleep #4: Duration.seconds(0.1)
//   0x1cdf6f46c  unexpectedError (line 16)
//   0x1cdf6f4f0  PassthroughSubject.send(raw 0)   (zero byte at +0x102)
//   0x1cdf6f564  sleep #5: 1e18 attoseconds = 1 second (x8 = 0x0de0b6b3a7640000)
//   0x1cdf6f6fc  unexpectedError (line 18);  0x1cdf6f810 unexpectedError (line 20)
//   0x1cdf6f730  function epilogue: task_dealloc x5, returns through the continuation
//
// Helper 0x1cdf6e858 (read in full, signature (Double d0, x0, x2, x4 witness table)): Date() -> timeIntervalSince1970; builds a
// 0x30-byte record { d9 = 5220 * d0, q0 loaded from 0x1ce1ef580 (16 bytes), 1, timeIntervalSince1970, 0, 0 } and passes it to 0x1ce1323f4.
// The enum type of the PassthroughSubject payload, the record type, and the names of all of these are UNREAD (no symbols are exported).
//
// UNREAD 0x1cdf6e858 record type and the call at 0x1ce1323f4
// UNREAD PassthroughSubject payload enum (cases raw 0, 1, 2)
// UNREAD the Swift declaration (name, parameters, owning type) of this async function; PPTRunnerModifier (0x1ce240a2c) is not referenced by it
// UNREAD which of the two unexpectedError sites per sleep belongs to which `try!` line (12/14/16/18/20 vs sleeps #2..#5 plus one more resume)
