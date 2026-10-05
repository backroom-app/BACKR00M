from pathlib import Path
import json
import sys
from PIL import Image
import workflow as w

out = w.HERE / 'results/controls'
out.mkdir(parents=True, exist_ok=True)
reference = Path('/Users/ab/Downloads/Screenshot 2026-09-30 at 7.04.29\u202fPM.png')
ref = Image.open(reference).convert('RGB')
parameters = w.read_json(w.HERE / 'results/matched/parameters.json')
session = w.CaptureSession()
history = []


def capture(values):
    directory = out / f'{len(history):03d}'
    png = session.capture(directory, values)
    got = Image.open(png).convert('RGB')
    measured = w.measure(ref, got, w.REGIONS)
    history.append({'parameters': values.copy(), 'directory': str(directory), 'regions': measured})
    w.write_json(out / 'history.json', history)
    return measured, directory


def choose(candidates, regions):
    global parameters, report, directory
    winner = (sum(report[r]['score'] for r in regions), parameters, report, directory)
    for candidate in candidates:
        result, folder = capture(candidate)
        score = sum(result[r]['score'] for r in regions)
        if score < winner[0]:
            winner = (score, candidate, result, folder)
    _, parameters, report, directory = winner
    print('Selected', regions, parameters, flush=True)


report, directory = capture(parameters)
choose([{**parameters, 'play_spacing': 6, 'shuffle_spacing': 2, 'play_icon_y': -1 / 3}],
       ['play_icon', 'play_text', 'shuffle_icon', 'shuffle_text'])
# Font 16 regular/medium/semibold/bold, plus 16.33 medium: keep ink top fixed.
choices = []
for font, weight in [(16, 0), (16, 1), (16, 2), (16, 3), (16.33333, 1)]:
    candidate = {**parameters, 'disc_font': font, 'disc_weight': weight}
    result, _ = capture(candidate)
    delta = result['disc']['inkDelta']['yPixels']
    choices.append({**candidate, 'disc_ink_y': parameters['disc_ink_y'] - delta / 3})
choose(choices, ['disc'])
choose([{**parameters, 'dots_font': size, 'dots_y': -2 / 3} for size in (16, 16.33333, 16.66667, 17)], ['dots_1'])
report, directory = capture(parameters)
w.write_json(out / 'parameters.json', parameters)
w.write_json(out / 'best.json', {'parameters': parameters, 'bestCapture': str(directory), 'applied': False})
w.compare(reference, directory / 'capture.png', directory)
print('FINAL', directory)
