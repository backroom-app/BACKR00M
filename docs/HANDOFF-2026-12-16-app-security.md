# Handoff: app security (Dec 16, branch claude/r6-app-security)

Full findings: docs/security-review-2026-12-16-app.md. Round 1 is merged into claude/build-dec14 (b83e4d779). Round 2 is pushed and waiting for the manager to merge it: tip f107a2c.

## Done (tests failed first; written on Linux, not compiled for iOS)
- Guard `scripts/app-network-guard.sh` (gate): no plain http, no App Transport Security exceptions, web views keep no cookies, Keychain items stay on the device, no certificate overrides, no files without Data Protection.
- Modules:
  - a module that hangs while loading or running is skipped at the next launch (`ModuleLoadMark`);
  - Made by Backroom only for backroom-app modules on `main`;
  - review sheet shows name and author as one line;
  - module code downloads uncached, 4 MB cap;
  - error messages use fixed words;
  - any code change of a non-Backroom module is reviewed again;
  - https only;
  - addresses a module hands back must be on its servers (`ModuleHosts.handsBack`);
  - the four defaults are pinned by commit and SHA-256 (`ModulePins`; update with `scripts/module-pins.sh`).
- Sign-in:
  - web sign-in tokens come only from the site's own main page (`WebSignIn.trusts`);
  - a junk auth-callback link no longer cancels a pending sign-in;
  - Debug's no-email shortcut works only for @backroom.test addresses;
  - PKCE is written but off (`CreateService.pkceLinks`, in CreateService+Links.swift).
- Privacy:
  - Listening Map trail moved to Application Support, out of backups;
  - Network Activity counts the app's own requests;
  - the privacy manifest is complete.

## Not confirmed by the owner
- Turning PKCE on (try it live with a throwaway account first).
- Protecting `main` (required review) on backroom-app/streaming, web-catalog, lyrics and trackers.

## Next
- Move module code (JavaScriptCore) off the main thread with a deadline. This needs a Mac to compile.
- Have the default modules list their media domains in `hosts`, then drop `ModulePins.media`.
- Gate failures that predate this branch:
  - `tests-leave-app-tree-alone` (two steps);
  - `mutations-rows`: rows 790-791 point at a `DownloadHandoff.swift` file that no longer exists.
