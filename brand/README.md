# How to remake the Backroom icons

| File | Used for | Source |
| --- | --- | --- |
| `brand/backroom-icon.png` | Website | `AppleMusicReplica/Backroom.icon` |
| `brand/backroom-pfp.png` | Discord and GitHub profiles | `brand/sky/` |
| `brand/backroom-icon-circle.png` | Spare round app icon | `brand/Backroom-circle.icon` |

The two icons are the iOS 27 dark rendition at 1024 px. You need Xcode 27 to render them, plus `magick` and `cwebp` on your Mac.

## Render on GitHub Actions

If your Mac has Xcode 27, run the `ictool` line from the workflow on your Mac instead.

1. Make a private repository.
2. Copy `AppleMusicReplica/Backroom.icon` and `brand/Backroom-circle.icon` into its root.
3. Save this workflow as `.github/workflows/render.yml`:

```yaml
name: render
on: push
jobs:
  render:
    runs-on: xcode-27
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - run: |
          T="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
          mkdir out
          for n in Backroom Backroom-circle; do
            "$T" $n.icon --export-image --output-file out/$n.png --platform iOS --rendition Dark --width 1024 --height 1024 --scale 1
          done
      - uses: actions/upload-artifact@v4
        with:
          name: icon
          path: out
```

4. Push with an account whose token has the `workflow` scope.
5. Download the result with `gh run download -n icon -D out`.

## Save the app icon

```sh
cp out/Backroom.png brand/backroom-icon.png
```

## Crop the circle icon

```sh
magick out/Backroom-circle.png -background black -flatten \
	-profile "/System/Library/ColorSync/Profiles/sRGB Profile.icc" -depth 8 \
	\( -size 1024x1024 xc:black -fill white -draw 'circle 511.5,511.5 511.5,0' \) \
	-alpha off -compose CopyOpacity -composite brand/backroom-icon-circle.png
```

## Update the website pictures

```sh
I=brand/backroom-icon.png
W=website/img
magick $I -resize 256x256 /tmp/icon-256.png
cwebp -q 90 -alpha_q 100 /tmp/icon-256.png -o $W/icon.webp
magick $I -resize 180x180 -strip $W/apple-touch-icon.png
magick $I -resize 64x64 -strip $W/favicon.png
magick $W/share.jpg \( $I -resize 190x190 \) -geometry +603+100 -composite -quality 92 $W/share.jpg
```

The last command pastes over the old icon in the link preview picture. If the icon's outline changes, rebuild `share.jpg` from a clean background.

## Change the shape of the circle icon

1. Run `python3 -m http.server 8765 -d scripts/icon-lab`.
2. Open `http://127.0.0.1:8765/index-circle.html`. The saved shape uses padding 0 and top corner radius 140, which are the defaults.
3. Move the sliders, then click **Export layers**.
4. Replace `brand/Backroom-circle.icon/Assets/noise.png` with the downloaded `backroom-1-noise.png`.
5. Render and crop the icon again.

Do not click **Send layers** for the circle icon. It writes into the app icon.

## Remake the profile picture

The picture is a Blender render of a sky, recoloured to the app's colours.

To recolour the saved render, run:

```sh
cd brand/sky
magick render.png -alpha extract /tmp/alpha.png
magick render.png -alpha off -channel G -separate +channel -level 3%,97% -gamma 0.78 /tmp/gray.png
magick xc:'#000000' xc:'#0e0522' xc:'#2e1362' xc:'#7a2078' xc:'#c93c70' xc:'#ff7a66' xc:'#fff1ea' +append -filter triangle -resize '256x1!' /tmp/lut.png
magick /tmp/gray.png /tmp/lut.png -clut /tmp/alpha.png -alpha off -compose CopyOpacity -composite ../backroom-pfp.png
```

GitHub accepts files under 1 MB. Make the upload copy with `magick ../backroom-pfp.png -resize 700x700 -strip /tmp/backroom-pfp.png`.

To render the sky again, use a private repository with this workflow. Put the three files from `brand/sky` in a `blender` folder.

```yaml
name: blender
on: push
jobs:
  render:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - run: |
          sudo apt-get update -qq
          sudo apt-get install -y -qq libxi6 libxxf86vm1 libxfixes3 libxrender1 libgl1 libsm6 libxkbcommon0 libegl1
          pip install -q "bpy==4.5.*"
          python blender/sky.py
      - uses: actions/upload-artifact@v4
        with:
          name: sky
          path: out
```

The script writes `q1.png`, `q2.png`, and `q3.png`, which differ in sun strength. The saved render is a `q2` from before the sun rays were made warmer, so a new render differs slightly.
