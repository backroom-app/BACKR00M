# Handoff: onboarding video (Dec 15)

## Where the video is

The onboarding video already exists as work in progress in the owner's render repo **`gliddd4/icon-render`**, not in this repo. A Dec 15 chat missed it and built a cruder scene from scratch (`brand/onboarding/stills/`, branch `claude/r4-onboarding`). That scene is not the video and must not replace it.

- `v2/scene.py` (2,041 lines), `v2/ladder.py`, `v2/fetch.py` (downloads the plant, sky and texture assets), `v2/car/porsche.glb` (Porsche 911 with textures), `v2/frames.txt` (frames to render).
- 37 commits, the newest f9ad663 (Nov 27): "Driver's-eye view: driver seat, looking down the lane, glance up at the sign, look right out the window". Before it: Porsche 911 instead of the old car, I-75 layout (grass median, far lanes, traffic, light poles, rumble strips), 6 pm light with a cumulus sky, rise facing down the road, puffy cloud sea, weathered timber ladder with charred ends, wooden door, glowing doorway.
- Workflow `.github/workflows/video2.yml`: 4 shards on ubuntu-24.04, Python 3.11, `bpy==4.5.*`, `fonts-overpass`, `python v2/fetch.py assets`, then `python v2/scene.py <shard> 4`; frames are uploaded as artifacts `frames-0` to `frames-3` (jpg and exr).
- The newest frames (run 45930642627, frames 30, 100, 182, 232) are still downloadable: `gh run download 45930642627 -R gliddd4/icon-render -n frames-<n>`. They show the wheel and dash, the overhead I-75 sign, the glance out the side window, and the aerial road view.
- The sign still reads **BACKD00R, EXIT 00**. The app is Backroom again since Dec 8, so the sign text needs changing.

## Access

- This session attached `gliddd4/icon-render` read-only (`add_repo`): clone and `gh api` reads work, pushes are refused. The owner is moving the repo to the backroom-app account (TODO "Owner to do"), after which it can be pushed to.
- Blender runs in a cloud session: `python3 -m venv bvenv && bvenv/bin/pip install bpy==5.2.6` works on Python 3.13. The v2 scene was written for bpy 4.5 on Python 3.11; try it on 5.2 first, else install Python 3.11.

## What the Dec 15 chat did (branch `claude/r4-onboarding`)

- cbde9e978: the cover-study wood material moved from `brand/onboarding/ladder.py` into `brand/onboarding/wood.py` (the ladder renders the same).
- 13ba7e7bb: `brand/onboarding/stills/` (a new, simple scene: four stills highway, exit, ladder, door; sign in IBM Plex Mono) and TODO notes. Review page https://claude.ai/artifact/TRFhzQPpRobu5j7LVYdcub shows them. These duplicate the v2 work and look worse.
- Owner answers via the manager (Dec 15): keep the door shot. IBM Plex Mono is only for the BACKROOM watermark (TODO, Personality), so the sign keeps a highway font (the v2 workflow installs Overpass).

## Next (not confirmed by the owner yet; asked in the chat)

1. Revert 13ba7e7bb on `claude/r4-onboarding` (a revert commit, no force push) and fix the TODO Onboarding lines to point at `gliddd4/icon-render` v2.
2. Continue from `v2/scene.py`: sign text BACKD00R → BACKROOM (and EXIT 00), and no ladder or door in the sky (owner, Dec 15, in the onboarding chat: "when it is in the sky, no ladder", then "Or door"; this replaces the manager's earlier relay "keep the door shot"): in `main()` drop `build_ladder(ladder_root)` (line 1899), the ladder-top flame and its light (`build_flame`, `firelight`, lines 1897-1898) and `build_door(ladder_root)` (line 1900) with what reads `door`, `hinge` and `spill` after it; `LADDER_AT` still centres the cloud sea. The ending (owner, Dec 15: "No text the video will end with the looping sky and clouds"): no "Welcome to Backroom" or any other text; the video ends on the night sky and cloud sea, which loop seamlessly (render a loop whose last frame flows into its first, so it can repeat behind onboarding). Keep everything else.
3. Render `v2/frames.txt` here and replace the review page with those frames, or a short draft video.
4. Until the repo moves, keep the changed `v2/` files in a scratch copy and send the diff to the manager; push once the repo is in backroom-app.
5. App side waits for an approved look: the video plays before the terms screen with Skip, silent, then its sky-and-clouds loop keeps playing (no text in the video).

## Done (Dec 15, branch `claude/r5-onboarding-video`)

- 13ba7e7bb reverted (cbde9e978, wood.py, kept); TODO Onboarding points at icon-render v2 and the owner's final decisions.
- `brand/onboarding/video/v2.patch` (against icon-render f9ad663) and its README: sign BACKROOM / EXIT 1 in Overpass Bold; no ladder, flame, firelight or door; after the cloud sea the camera floats on a closed 8 s path (`floating()`), so frames 348-539 loop seamlessly; the video is 22.5 s (frames 0-539). No text.
- Rendered here with bpy 4.5 on Python 3.11. Poly Haven hosts (api.polyhaven.com, dl.polyhaven.org) were added to the BACKR00M backend environment for `fetch.py`. Ubuntu 24.04 has no `fonts-overpass`, so the `video2` workflow's frames used DejaVu Sans; the TTF was made from `@fontsource/overpass`.
- Review page: https://claude.ai/artifact/STvR6xBDGGYUTwnhwUgCGL (stills 30, 100, 182, 232, 300, 348, 444 at full quality; the loop as a half-size 12 fps clip; the wrap from frame 539 to 348 is no bigger a step than any other).
- Open for the owner: the exit number (EXIT 1 is a placeholder); the cloud mound where the ladder stood now stands alone (frame 300), keep or flatten; the cloud sea ends 330 m out and shows as a thin line at the horizon during the loop, extend or keep; loop length (8 s).
- Owner (Dec 15, via the manager and in this chat: "clouds are so bad", "That's shit clouds are off"; "same for sky and stars"): the first draft lowered the camera toward the cloud mound that held the ladder. The same unchanged scene rendered here matches GitHub's original frame 330 (mean difference about 4/255), so Blender, sky, stars and settings were never the cause. Fix: mound flattened, original camera keys kept to 13.7 s, the loop floats at the original's height and view; frame 330 now matches the original but for the ladder and door. Questions held until the owner approves the clouds; next, a full-quality clip of the loop.
- Owner (Dec 15, via the manager): "the clouds are like super fucked up and there's still like no stars in the sky... this like still isn't what we left off with." So the 8282e74 patch is on hold; no scene change until the owner picks a version. Every render run in icon-render was searched (58 runs, one branch `main`): the sky part survives from v2 a6e5690, afbe9ee, 989f220, 9cd00b6 (blue night, thin stars, volume cloud sea) and v1 445d363, 7983d21 (`video.yml`: painted purple night sky, dense stars, violet clouds; 445d363 is the only full draft, frames 0-374). The review page now shows one sky frame per version, newest first, and the whole v1 draft as a clip. Note for a v1 pick: its sky colours, stars and cloud tint were sampled from the "Highest in the Room" cover (brand/onboarding/README.md says not to ship that look). The artifact downloads needed six more GitHub storage hosts (productionresultssa3, 4, 12, 15, 16, 17) on the environment.
- Not on GitHub (found by a read-only session, Dec 15): the owner's Nov 27-28 Mac chats ("BACKD00R-video", "night intro handoff", "ladder clouds", "Blender live", "real ladder turn", "BACKD00R-video full video 8 handoff") worked in a Mac folder that is not a git repo and was never pushed, including a cover sky with stars (v2/cover_sky.png, never test-rendered) and "video 8". That is most likely "what we left off with". 92852d8 (run 45915642311, the last full render) stops at frame 269, before the night sky, so it shows no stars. No computer is attached to the cloud sessions; the Mac folder can only be read if the owner shares it through Remote Control (the TODO says the Mac was wiped Dec 8).
