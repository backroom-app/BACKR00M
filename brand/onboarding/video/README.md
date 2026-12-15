# Onboarding video: v2 changes

The onboarding video is the owner's Blender scene in `gliddd4/icon-render`, folder `v2/` (Porsche 911 on I-75 at 6 pm, the exit sign, the rise, the cloud sea). `v2.patch` is a diff of `v2/scene.py` against icon-render commit `f9ad663`. It lives here until icon-render moves to the backroom-app account; then it is applied and committed there.

What the patch changes (owner decisions, Dec 15):

- The sign reads **BACKROOM** and **EXIT 1** (was BACKD00R, EXIT 00), still in the highway font (Overpass Bold).
- No ladder, no ladder-top flame and firelight, no door in the sky, and no cloud mound under where the ladder stood. The clouds, sky and stars are otherwise untouched, and the camera follows the original path up to 13.7 s (frame 330 matches the original but for the ladder and door).
- No text at the end. After the camera comes up through the cloud sea it settles into a float over the clouds, at the original's height and view, that loops: `floating()` is a closed path over `LOOP` (8 s), so frame `LOOP_START * FPS` (348) follows the last frame (539) with no jump. The flight into the loop meets its position and speed at 14.5 s.
- The video is 22.5 s at 24 fps, frames 0 to 539: 0-347 play once, 348-539 repeat behind onboarding.

## Render

```sh
git clone https://github.com/gliddd4/icon-render && cd icon-render
git checkout f9ad663 && git apply /path/to/BACKR00M/brand/onboarding/video/v2.patch
python3.11 -m venv bvenv && bvenv/bin/pip install "bpy==4.5.*" numpy
bvenv/bin/python v2/fetch.py assets      # Poly Haven sky, textures and plants (api.polyhaven.com, dl.polyhaven.org)
bvenv/bin/python v2/scene.py 0 1         # renders the frames listed in v2/frames.txt into out/
```

- `v2/frames.txt` lists the frames to render (`all` or a missing file renders every frame). `PREVIEW=1` renders at half size with 16 samples, `HIGH=1` at double size with 256.
- The sign needs an Overpass Bold font file whose name starts with `overpass` under `/usr/share/fonts`, else it falls back to DejaVu Sans Bold. Ubuntu 24.04 has no `fonts-overpass` package (the `video2` workflow's install line fails quietly, so its frames used DejaVu); the TTF can be made from `@fontsource/overpass` (npm, `overpass-latin-700-normal.woff2`) with fontTools.
- Shards: `v2/scene.py <shard> <count>` renders every `count`-th listed frame, as the `video2` workflow does with 4 shards.
- A whole video from all frames: `ffmpeg -framerate 24 -i out/f%04d.jpg -c:v libx264 -pix_fmt yuv420p intro.mp4`; the loop alone: add `-start_number 348 -frames:v 192`.

Don't copy `v2/car/porsche.glb` or the fetched assets into this repo (licenses and size).
