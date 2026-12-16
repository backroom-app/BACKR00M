# Hand-off: trackers for any spreadsheet, ArtistGrid, tracker module builder (Dec 16)

Branches: BACKR00M `claude/sleepy-pascal-q2bjdq` (from `claude/intelligent-brown-pag8o4`), backroom-app/trackers `claude/sleepy-pascal-q2bjdq`.

## Done
- backroom-app/trackers: `modules/artistgrid.js` (old Trackers, id `artistgrid`); `modules/trackers.js` reads Google Sheets links itself (gviz CSV, columns found by header, eras grouped), plays links with no ArtistGrid proxy; no site list (sites make their own module). `node test.mjs` passes.
- App: every tracker module used together (`applyTracker`, `TrackerSource` in TrackerKit, `ModuleTracker`); ArtistGrid default + pins (adee6b52); Trackers page + adds a sheet link (`MyTrackers`); Settings › Modules › Make a Tracker Module (`TrackerModuleBuilderView`; recipe in Core `TrackerRecipe`, `TrackerRecipeRuntime`, `TrackerRecipeBrief`, `TrackerRecipeTestRun`; test runs via `ModuleEngine.tryOut`; installs via `reviewBuilt` + `ModuleReviewSheet`; `backroom://tracker-recipe?r=` via `TrackerRecipeInbox`).
- Tests: TrackerKit (TrackerSourceTests) and Core (TrackerRecipeTests, DefaultModules, ModulePins, ModuleKind) pass on Linux; portable gate passes except swiftlint steps (not installed) and an older commit's tdd failure (5e39a6a42).

## Confirmed by owner
- Rename the ArtistGrid-only module to ArtistGrid; a real Trackers module for any spreadsheet.
- No built-in site list: sites make their own module.
- In-app builder with a form and JSON editor; it connects to agents.

## Next
1. Owner merges backroom-app/trackers branch to main first (pins expect the new files).
2. Build on the Mac (the app was not compiled here) and run the phone checks in TODO.md.
3. Try a live Google Sheet: if gviz redirects to another server, add it to Trackers' hosts.
