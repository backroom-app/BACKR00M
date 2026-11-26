# Handoff: sky picture and "Highest in the Room" onboarding (Nov 26)

## Next task: onboarding

Owner's words, in order:
- "i want the onboarding to look cool asf ... open the app for the first time, it rises to the sky with a ladder leading to a backdoor"
- "plays by itself. door opens dramatically and the door expands to fullscreen while fading in onboarding"
- "blender ofc", "not stylized"
- Colours and mood: Travis Scott's "Highest in the Room" cover (burning ladder into the clouds). Our own scene, not their art. The app colours matter to the owner ("its not our apps colors").

Plan told to the owner: four still pictures for approval before any animation (ground and ladder, climbing into the sky, the back door, the door opening). Keep a Skip control.

### Where it stands (Nov 26, evening)
- Owner: "for now i only want to see images" (stills render faster than video), then "recreate that cover", then "i want 1 to 1".
- The cover study is finished and saved in `brand/onboarding/` (read its README). Last picture shown: `~/Downloads/backroom-hitr-14-compare.png`; flame close-up `backroom-hitr-14-fire.png`. The owner said the flame was the last item. No verdict on that last flame yet.
- Rebuilt from the saved files and compared with the shown picture before saving.
- The owner was told a 1:1 copy must not ship in the app. The four stills of our own scene are the next work and are not started.
- The cover is at `~/Downloads/TRAVIS.jpg`.
- Method that worked: show side by side (original left), zoom compare each area, trace outlines on a gridded close-up, match colours by sampling. Ladder renders on GitHub (about 3 minutes); sky, clouds and flame paint locally in C++ (about 1 minute).
- The owner's notes ran through ladder angle, wood, stars, cloud tilt, cloud colour, square steps, thicker back clouds, then the flame.

## Rendering
- Blender runs on GitHub, not on the Mac: private repo `gliddd4/icon-render` (workflow `blender.yml`, `pip install bpy==4.5.*` on ubuntu-24.04, about 5 minutes a run). Xcode 27 icon renders use `render.yml` there.
- Sources saved here: `brand/sky/` (`sky.py`, `eclipse.py` which runs on top of `sky.py` saved as `real.py`, sample points, sun rays). Guide: `brand/README.md`.
- Owner rule: new file name for every try; never overwrite a picture they have seen; no unasked tweaks.

## Profile picture (done)
- Final: eclipse picture, `brand/backroom-pfp.png` (`~/Downloads/backroom-pfp-eclipse.png`). On GitHub. Sent to the Discord chat for the bot and server. The owner changes their own Discord picture.

## Other open items
- Website: new iOS 27 icon saved, not published; owner has not answered whether to publish or push.
- Old-account repo `gliddd4/icon-render`: keep or delete, unanswered.
- All repos now live on github.com/backroom-app (app is BACKR00M). Push with `git -c credential.helper= -c credential.helper='!gh auth git-credential' push`.
