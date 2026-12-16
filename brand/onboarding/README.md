# How to remake the cover study

This folder remakes the cover of "Highest in the Room" as a practice picture for the onboarding: a burning ladder above the clouds. Do not ship the picture in the app. It copies another artist's artwork, and the onboarding needs its own scene.

| File | What it does |
| --- | --- |
| `cover.cpp` | Paints the sky, clouds, stars, mist and flame, then adds the ladder |
| `ladder.py` | Renders the ladder in Blender |
| `wood.py` | The weathered wood material, shared with the onboarding stills |
| `ladder.png` | The final ladder render |
| `stars.py` | Measures star positions from the cover |
| `make.sh` | Builds the picture |

## Build the picture

You need `magick`, `clang++` and `python3`. The cover picture is not in the repository. Pass the path to your copy, which must be 1000 x 998 pixels.

```sh
brand/onboarding/make.sh ~/Downloads/TRAVIS.jpg /tmp/cover-study
```

The result is `cover.png` in the output folder. The build takes about one minute.

## Change the ladder

Blender renders the ladder on GitHub Actions. Use the workflow in `brand/README.md` under "Remake the profile picture" with these changes:

1. Copy `ladder.py` and `wood.py` to `blender/`.
2. Run `python blender/ladder.py` instead of the eclipse script.
3. Download the `ladder.png` result.

Then pass the new render as the third argument:

```sh
brand/onboarding/make.sh ~/Downloads/TRAVIS.jpg /tmp/cover-study path/to/ladder.png
```

## What is measured from the cover

The ladder and flame outlines are traced from the cover. The sky colours, star positions, flame tones, and the colour balance of the clouds and wood are sampled from it. The clouds are generated, so their shapes differ.
