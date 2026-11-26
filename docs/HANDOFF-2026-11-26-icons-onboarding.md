# Handoff: sky picture and "Highest in the Room" onboarding (Nov 26)

## Next task: onboarding

Owner's words, in order:
- "i want the onboarding to look cool asf ... open the app for the first time, it rises to the sky with a ladder leading to a backdoor"
- "plays by itself. door opens dramatically and the door expands to fullscreen while fading in onboarding"
- "blender ofc", "not stylized"
- Colours and mood: Travis Scott's "Highest in the Room" cover (burning ladder into the clouds). Our own scene, not their art. The app colours matter to the owner ("its not our apps colors").

Plan told to the owner: four still pictures for approval before any animation (ground and ladder, climbing into the sky, the back door, the door opening). Keep a Skip control.
Open: ask the owner to save the cover to Downloads so the colours can be matched. Nothing is built. Item is in TODO.md.

## Rendering
- Blender runs on GitHub, not on the Mac: private repo `gliddd4/icon-render` (workflow `blender.yml`, `pip install bpy==4.5.*` on ubuntu-24.04, about 5 minutes a run). Xcode 27 icon renders use `render.yml` there.
- Sources saved here: `brand/sky/` (`sky.py`, `eclipse.py` which runs on top of `sky.py` saved as `real.py`, sample points, sun rays). Guide: `brand/README.md`.
- Owner rule: new file name for every try; never overwrite a picture they have seen; no unasked tweaks.

## Profile picture
- Chosen sky: `brand/backroom-pfp.png`. It is on GitHub (backroom-app) now.
- Eclipse variant: owner likes version 1 of the first curved set, `~/Downloads/backroom-eclipse-warp1-1.png` ("i like 1", "its already clean asf"). Their one remark: a real eclipse does not spill light onto the moon that much. The blacker-moon version `backroom-eclipse-warp2-1.png` was shown beside it (`backroom-eclipse-old-vs-new.png`); waiting for the pick.
- Not yet applied anywhere. Once the final one is picked: GitHub, Discord bot and server (other chat, told to hold), owner changes their own Discord picture, save in `brand/` and update the guide.

## Other open items
- Website: new iOS 27 icon saved, not published; owner has not answered whether to publish or push.
- Old-account repo `gliddd4/icon-render`: keep or delete, unanswered.
- All repos now live on github.com/backroom-app (app is BACKR00M). Push with `git -c credential.helper= -c credential.helper='!gh auth git-credential' push`.
