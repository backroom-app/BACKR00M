# Hand-off: module server lock (Dec 15, claude/r5-module-server-lock)

Asked by the manager session (session_017c3W6sNFaCHC3JTbrvgDv9) for the module security plan the owner approved on Dec 15, piece 1.

## Done
- Every code module lists its servers (`hosts`, exact names). `ModuleHosts` (Core/Modules/ModuleHosts.swift) decides each module fetch, its redirects (`ModuleRedirects` in ModuleEngine) and the tracker addresses a module names. It refuses subdomains and parents, addresses by number, other ports, encoded names, `name@` tricks and https to http redirects. A module with no list does not load; a saved one is downloaded again once per launch.
- One screen asks before a module gets new servers: `ModuleReviewSheet` (`ModuleReview`, merged from the other chat's 68e29252). It shows for every install from Settings, and from the app root (`.moduleServersAsk()`) when a module updated by itself lists a server not allowed before. Allowed servers are saved per module address in settings.json (`ModuleHostConsent`). The defaults added by themselves the first time ask nothing. Unverified unless the address starts with backroom-app's raw address.
- Network Activity lists module requests, and refused ones, per module and server (`NetworkLedger.module` / `.refused`).
- Modules get only song facts, their own settings and their own storage, on a cookie-less session (checked by reading the host API).
- Tests: `ModuleHostsTests`, `ModuleReviewTests`, `NetworkLedgerTests`, `DefaultModulesTests` (now 4 defaults), `scripts/tests/module-server-lock.test.sh`; 21 mutation rows for ModuleHosts and ModuleReview, all killed.
- Module repos, branch `claude/module-hosts` in each (not main): web-catalog d013022, streaming 8e4023d, trackers bec20d6, lyrics 1860b79.

## Not done / needs a decision
- Blanking of addresses a module hands back (`ModuleHosts.scrubbed` / `passes`, from the other chat's ad1f321d) is in Core with tests but not switched on: with exact names it would refuse every YouTube stream (rr…googlevideo.com changes per song), Apple's motion-cover links and the trackers' CDN links. Options: a second list of media domains a module may hand back (suffix match, only for addresses the player loads), or leave them unchecked.
- Nothing compiled for iPhone (Linux only). Watch in the IPA build: the async `willPerformHTTPRedirection` delegate in `ModuleRedirects`, the root `.sheet(item:)` in ModuleServersAsk.swift.

## Next
- Owner: merge the four `claude/module-hosts` branches to main before installing a build from this branch, or the default modules stop loading.
- Phone checks: the defaults load and work with no prompt; adding a third-party module shows the review with "Unverified" and swiping down keeps it out; Settings › Network Activity shows "<Module> module" rows per server and a "…, refused" row when a module calls a server it did not list.
