#!/usr/bin/env python3
"""Targeted matching of the supplied album reference; no production edits."""
from pathlib import Path
import hashlib
import json
import sys

from PIL import Image
import workflow as w

reference = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
ref = Image.open(reference).convert('RGB')
source = (w.ROOT / 'AppleMusicReplica/Views/Album/AlbumDetailView.swift').read_text()
session = w.CaptureSession()
parameters = {}
history = []


def evaluate(values):
    directory = out / f'{len(history):03d}'
    png = session.capture(directory, values)
    got = Image.open(png).convert('RGB')
    measurements = w.measure(ref, got, {k: v for k, v in w.REGIONS.items() if k != 'artwork'})
    history.append({'parameters': values.copy(), 'directory': str(directory), 'regions': measurements})
    w.write_json(out / 'history.json', history)
    return measurements, directory


def select(candidates, regions):
    global parameters, report, directory
    winner = (sum(report[r]['score'] for r in regions), parameters, report, directory)
    for candidate in candidates:
        measured, capture_directory = evaluate(candidate)
        score = sum(measured[r]['score'] for r in regions)
        if score < winner[0]:
            winner = (score, candidate, measured, capture_directory)
    _, parameters, report, directory = winner
    print('Selected', regions, {k: v for k, v in parameters.items()}, flush=True)


def align(key, region, axis='yPixels', direction=1):
    default = w.PARAMETERS[key][1]
    delta = report[region]['inkDelta'][axis]
    value = round(parameters.get(key, default) - direction * delta / 3, 5)
    return {**parameters, key: value}


report, directory = evaluate(parameters)
baseline = report
# Artist size is already independently established; offset changes ink only.
select([{**parameters, 'artist_font': 20, 'artist_ink_y': 1}], ['artists'])
# Metadata width indicates 11pt rather than 12pt; test weights explicitly.
select([{**parameters, 'metadata_font': font, 'metadata_weight': weight}
        for font, weight in [(11, 2), (11, 1), (11, 0), (11.5, 0)]], ['metadata'])
select([align('metadata_ink_y', 'metadata')], ['metadata'])
# Fix button background and header-divider translation together.
select([align('buttons_gap', 'header_divider')], ['header_divider', 'button_backgrounds'])
# Match the disc header typography, then align its ink without shifting rows.
select([{**parameters, 'disc_font': font, 'disc_weight': weight, 'disc_left': 20}
        for font, weight in [(16, 2), (17, 1), (16, 3), (17, 2)]], ['disc'])
select([align('disc_ink_y', 'disc')], ['disc'])
# Song titles are 16pt in the reference; align rows and preserve their pitch.
select([{**parameters, 'song_font': 16, 'song_left': 23}], ['song_title_1', 'song_title_2'])
select([align('disc_bottom', 'song_title_1')], ['song_title_1', 'song_title_2'])
select([align('song_bottom', 'row_divider')], ['row_divider', 'song_title_2'])
select([align('number_ink_x', 'song_number_1', 'xPixels')], ['song_number_1', 'song_number_2'])
# Buttons: content size/weight has no effect on their fixed 48pt backgrounds.
select([{**parameters, 'button_font': font, 'button_weight': weight}
        for font, weight in [(17, 2), (17, 1), (17, 0), (16.5, 2)]], ['play_text', 'shuffle_text'])
select([align('button_ink_y', 'play_text')], ['play_text', 'shuffle_text', 'play_icon', 'shuffle_icon'])
select([{**parameters, 'button_icon': value} for value in [14, 14.5, 15]], ['play_icon', 'shuffle_icon'])
# Render the selected combination (not the last rejected candidate).
report, directory = evaluate(parameters)
result = {'parameters': parameters, 'bestCapture': str(directory.resolve()),
          'sourceSHA256': hashlib.sha256(source.encode()).hexdigest(), 'applied': False,
          'baselineScore': sum(r['score'] for r in baseline.values()) / len(baseline),
          'score': sum(r['score'] for r in report.values()) / len(report),
          'captures': len(history)}
w.write_json(out / 'best.json', result)
w.write_json(out / 'parameters.json', parameters)
w.compare(reference, directory / 'capture.png', directory)
print(json.dumps(result, indent=2))
