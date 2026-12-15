# Onboarding stills

Four still pictures of the first-launch video, for the owner to approve before any animation (plan in `docs/HANDOFF-2026-11-26-icons-onboarding.md`, shots in TODO.md under Onboarding). Our own scene: nothing here is traced from another artist's work.

| Shot | What it shows |
| --- | --- |
| `highway` | From the passenger seat of a low black car on a Florida interstate at sunset, the green Backroom exit sign ahead (EXIT 1, 1/2 MILE) |
| `exit` | The same seat, floating above the exit ramp: the highway, the ramp and a pond below, the sun on the horizon |
| `ladder` | Night above a sea of clouds: the ladder rises to a back door standing in the sky, ajar, warm light at its edge |
| `door` | Closer: the back door swung open onto a warm lit room (the moment the door grows into "Welcome to Backroom") |

The sign uses IBM Plex Mono, the app's own font (`Backroom/Resources/Fonts/IBMPlexMono-SemiBold.ttf`). The ladder's wood is the cover-study wood the owner picked (`brand/onboarding/wood.py`). The owner kept the door shot (Dec 15).

## Render

You need Python 3.13 and Blender's `bpy` module (5.2):

```sh
python3 -m venv bvenv && bvenv/bin/pip install bpy==5.2.6
brand/onboarding/stills/make.sh bvenv/bin/python /tmp/stills
```

`make.sh` renders all four at half the phone's size (590 x 1278) with 128 samples. To render one shot, or at another size:

```sh
bvenv/bin/python brand/onboarding/stills/scene.py door --scale 1 --samples 256 --out /tmp/stills
```

`--scale 1` is the iPhone 15 Pro screen, 1179 x 2556. On four CPU cores, half size takes about 5 minutes for each Florida shot and about 15 for each cloud shot.

## How the scene is built

- Florida: an asphalt interstate (lanes, dashes, edge lines, shoulders), the opposite carriageway, an exit ramp, a pond, wooden power poles, and about 3,000 palms, pines and oaks placed by a fixed seed, so every render is the same.
- The car: dash, hood, A-pillars, roof, doors, mirrors, steering wheel and windshield, built around the passenger's eyes. The car rises 30 m above the ramp in `exit`.
- Sky: Blender's sky at 1.2 degrees of sun for the sunset. At night: a star field, a moon and a cloud volume.
- The room behind the door is reached through a ray portal in the doorway, so it shows only through the door, never from outside.
