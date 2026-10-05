#!/usr/bin/env python3
"""Native album capture and strict comparisons; never resizes comparison images."""
import argparse
import difflib
import fcntl
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import signal
import shutil
import subprocess
import time
import uuid

from PIL import Image, ImageChops, ImageEnhance, ImageFilter, ImageStat

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CACHE = HERE / '.cache'
BUNDLE_ID = 'local.album.snapshot'
DEVICE_NAME = 'Album Snapshot Only'
# Deliberately exclude the status/navigation bars, download icons, and popup/tab bars.
REGIONS = {
    'artwork': (180, 320, 990, 1140),
    'title': (450, 1170, 720, 1265),
    'artists': (220, 1265, 950, 1348),
    'metadata': (390, 1348, 780, 1410),
    'button_backgrounds': (55, 1420, 1115, 1465),
    'play_text': (285, 1465, 470, 1560),
    'play_icon': (225, 1465, 285, 1560),
    'shuffle_text': (825, 1465, 1010, 1560),
    'shuffle_icon': (730, 1465, 825, 1560),
    'header_divider': (60, 1625, 1110, 1675),
    'disc': (60, 1695, 290, 1780),
    'song_number_1': (65, 1830, 115, 1925),
    'song_title_1': (135, 1830, 820, 1925),
    'row_divider': (160, 1945, 1110, 1975),
    'song_number_2': (65, 1990, 115, 2080),
    'song_title_2': (135, 1990, 820, 2080),
    'dots_1': (1020, 1830, 1110, 1925),
    'dots_2': (1020, 1990, 1110, 2080),
}
# Unique, explicit source literals, tuned in build copies, never by arbitrary source rewriting.
PARAMETERS = {
    'artist_font': ('.font(.system(size: 20))', 20.0, 19.0, 22.0),
    'artist_gap': ('.padding(.top, 14.0)', 14.0, 11.0, 15.0),
    'buttons_gap': ('.padding(.top, 19.96333)', 19.96333, 19.0, 23.0),
    'disc_font': ('.font(.system(size: 16, weight: .semibold))\n                .frame(height: 12.33', 16.0, 15.0, 18.0),
    'disc_gap': ('.padding(.top, 19.87333)', 19.87333, 17.0, 20.0),
    'song_font': ('.font(.system(size: 16))\n                    .frame(maxWidth:', 16.0, 15.5, 18.0),
    'number_font': ('.font(.system(size: 16)) // "17" box', 16.0, 15.0, 17.0),
    'song_top': ('.padding(.top, 15.21)', 15.21, 13.5, 16.5),
    'song_bottom': ('.padding(.bottom, 15.43667)', 15.43667, 14.0, 17.5),
    'song_left': ('.padding(.leading, 24)', 24.0, 22.0, 27.0),
    'song_column': ('.frame(width: 14, alignment: .center)', 14.0, 12.0, 17.0),
    'title_gap': ('HStack(spacing: 13) {', 13.0, 10.0, 16.0),
    'disc_left': ('.padding(.leading, 20)\n                // 23', 20.0, 19.0, 23.0),
    'metadata_font': ('.font(.system(size: 11, weight: .semibold))', 11.0, 10.0, 13.0),
    'metadata_gap': ('.padding(.top, 13.70667)', 13.70667, 12.0, 16.0),
    'button_font': ('.font(.system(size: 17, weight: .semibold)) // measured label', 17.0, 16.0, 19.0),
    'button_icon': ('.font(.system(size: 15, weight: .semibold))', 15.0, 13.0, 17.0),
    'disc_bottom': ('.padding(.bottom, 20.14)', 20.14, 19.0, 23.0),
}
# Insets that move glyph ink inside a box whose size is already fixed. The view
# no longer contains a single .offset() — these are the padding nudges that
# replaced them, so every tuner axis maps 1:1 onto a real layout value.
EXTRA_AXES = {'button_ink_y': 'y'}
PARAMETERS.update({
    'button_ink_y': ('.padding(.top, 2.0 / 3)', 2 / 3, -4.0, 4.0),
})


PARAMETERS.update({
    'play_spacing': ('HStack(spacing: icon == "shuffle" ? 2 : 6) {', 6.0, 0.0, 12.0),
    'shuffle_spacing': ('HStack(spacing: icon == "shuffle" ? 2 : 6) {', 2.0, 0.0, 12.0),
    'play_icon_y': ('.padding(.bottom, icon == "play.fill" ? 2.0 / 3 : 0)', 2 / 3, -3.0, 3.0),
    'dots_font': ('.font(.system(size: 16, weight: .medium))\n                .foregroundStyle(.white)', 16.0, 15.0, 18.0),
    'dots_y': ('.padding(.bottom, 4.0 / 3)', 4 / 3, -3.0, 3.0),
    'dots_weight': ('.font(.system(size: 16, weight: .medium))\n                .foregroundStyle(.white)', 1.0, 0.0, 3.0),
})
EXTRA_AXES.update({'play_icon_y': 'y', 'dots_y': 'y'})
WEIGHT_NAMES = {0: '.regular', 1: '.medium', 2: '.semibold', 3: '.bold'}
WEIGHT_LITERALS = {
    'disc_weight': 'weight: .semibold))\n                .frame(height: 12.33',
    'metadata_weight': 'weight: .semibold))\n                .foregroundStyle(Palette.secondaryText)',
    'button_weight': 'weight: .semibold)) // measured label',
}
PARAMETERS.update({name: (literal, 2.0, 0.0, 3.0)
                   for name, literal in WEIGHT_LITERALS.items()})


def replacement_for(name, literal, value):
    if name in WEIGHT_LITERALS:
        default = '.bold' if name == 'disc_weight' else '.semibold'
        weight = (f'AlbumSnapshotTuning.shared.weight("{name}", default: {default})'
                  if 'AlbumSnapshotTuning' in str(value) else WEIGHT_NAMES[round(float(value))])
        return literal.replace(default, weight, 1)
    if name in EXTRA_AXES:
        first, *rest = literal.split('\n', 1)
        return first + f'.offset({EXTRA_AXES[name]}: {value})' + ('\n' + rest[0] if rest else '')
    return re.sub(r'(?<![\w.])\d+(?:\.\d+)?', str(value), literal, count=1)


def edit_source(source, parameters, dynamic=False):
    edits = []
    if 'play_spacing' in parameters or 'shuffle_spacing' in parameters:
        literal = 'HStack(spacing: icon == "shuffle" ? 2 : 6) {'
        if source.count(literal) != 1:
            raise ValueError('Button stack changed or is ambiguous')
        play = parameters.get('play_spacing', 6)
        shuffle = parameters.get('shuffle_spacing', 2)
        if dynamic:
            play = 'AlbumSnapshotTuning.shared.value("play_spacing", default: 6)'
            shuffle = 'AlbumSnapshotTuning.shared.value("shuffle_spacing", default: 2)'
        elif not (0 <= play <= 12 and 0 <= shuffle <= 12):
            raise ValueError('Button spacing out of range')
        start = source.index(literal) + len('HStack(spacing: ')
        edits.append((start, start + len('icon == "shuffle" ? 2 : 6'), f'icon == "shuffle" ? {shuffle} : {play}'))
    for name, value in parameters.items():
        if name in ('play_spacing', 'shuffle_spacing'):
            continue
        literal, fallback, low, high = PARAMETERS[name]
        if source.count(literal) != 1:
            raise ValueError(f'{name}: source changed or literal is ambiguous')
        if not dynamic and (not isinstance(value, (int, float)) or not low <= value <= high):
            raise ValueError(f'{name} outside [{low}, {high}]')
        start = source.index(literal)
        if name in WEIGHT_LITERALS or name == 'dots_weight':
            token = re.search(r'weight: (\.\w+)', literal)[1]
            offset = literal.index(token)
            replacement = (f'AlbumSnapshotTuning.shared.weight("{name}", default: {token})'
                           if dynamic else WEIGHT_NAMES[round(value)])
            edits.append((start + offset, start + offset + len(token), replacement))
        elif name in EXTRA_AXES:
            match = re.search(r'-?\d+(?:\.\d+)?(?: / \d+)?', literal)
            replacement = (f'AlbumSnapshotTuning.shared.value("{name}", default: {fallback})'
                           if dynamic else f'{value:.5f}')
            edits.append((start + match.start(), start + match.end(), replacement))
        else:
            match = re.search(r'(?<![\w.])\d+(?:\.\d+)?', literal)
            replacement = (f'AlbumSnapshotTuning.shared.value("{name}", default: {fallback})'
                           if dynamic else f'{value:.5f}')
            edits.append((start + match.start(), start + match.end(), replacement))
    for start, end, replacement in sorted(edits, reverse=True):
        source = source[:start] + replacement + source[end:]
    return source


def dynamic_source(source):
    return edit_source(source, {name: entry[1] for name, entry in PARAMETERS.items()}, dynamic=True)


def run(*args, timeout=30):
    command = [str(a) for a in args]
    process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                               text=True, start_new_session=True)
    try:
        stdout, stderr = process.communicate(timeout=timeout)
    except (subprocess.TimeoutExpired, KeyboardInterrupt):
        os.killpg(process.pid, signal.SIGKILL)
        process.communicate(timeout=3)
        raise
    if process.returncode:
        raise RuntimeError(f"Command failed: {' '.join(command)}\n{stdout}\n{stderr}")
    return stdout.strip()


def read_json(path):
    return json.loads(Path(path).read_text())


def write_json(path, value):
    Path(path).write_text(json.dumps(value, indent=2, sort_keys=True) + '\n')


def parameterized_source(source, parameters):
    for name in parameters:
        if name not in PARAMETERS:
            raise ValueError(f'Unknown parameter: {name}')
    return edit_source(source, parameters)


def build(parameters, fixture):
    CACHE.mkdir(exist_ok=True)
    paths = [ROOT / 'AppleMusicReplica' / p for p in (
        'Models.swift', 'Theme.swift', 'Backend/Local/FavoritesStore.swift', 'Views/AlbumDetailView.swift')]
    sources = {p.name: p.read_text() for p in paths}
    parameterized_source(sources['AlbumDetailView.swift'], parameters)  # Validate inputs only.
    sources['AlbumDetailView.swift'] = dynamic_source(sources['AlbumDetailView.swift'])
    # Reuse the real artwork implementation, excluding unrelated playback/backend views.
    artwork = (ROOT / 'AppleMusicReplica/Views/MusicViews.swift').read_text()
    start = artwork.index('struct ArtworkView: View {')
    end = artwork.index('/// Loads a track', start)
    sources['ArtworkView.swift'] = 'import SwiftUI\nimport UIKit\n' + artwork[start:end]
    sources['Host.swift'] = (HERE / 'Host.swift').read_text()
    sdk = run('xcrun', '--sdk', 'iphonesimulator', '--show-sdk-path')
    compiler = run('xcrun', 'swiftc', '--version')
    cover_path = read_json(fixture).get('artworkPath')
    cover = (HERE / cover_path).resolve() if cover_path else ROOT / 'AppleMusicReplica/Assets.xcassets/CoverArt.imageset/cover.jpg'
    fingerprint = hashlib.sha256(b'album-host-v2-launchscreen')
    for value in [*sources.values(), sdk, compiler, fixture.read_text()]:
        fingerprint.update(value.encode())
    fingerprint.update(cover.read_bytes())
    destination = CACHE / fingerprint.hexdigest()[:20]
    app = destination / 'AlbumSnapshot.app'
    if (destination / 'complete').exists():
        return app, True
    destination.mkdir(exist_ok=True)
    app.mkdir(exist_ok=True)
    for name, content in sources.items():
        (destination / name).write_text(content)
    machine = run('uname', '-m')
    run('xcrun', 'swiftc', '-sdk', sdk, '-target', f'{machine}-apple-ios26.0-simulator',
        '-swift-version', '6', '-module-name', 'AlbumSnapshot', '-parse-as-library', '-Onone', '-g',
        '-module-cache-path', CACHE / 'modules',
        *[destination / name for name in sources], '-o', app / 'AlbumSnapshot', timeout=120)
    info = {
        'CFBundleIdentifier': BUNDLE_ID, 'CFBundleExecutable': 'AlbumSnapshot',
        'CFBundleName': 'AlbumSnapshot', 'CFBundlePackageType': 'APPL',
        'CFBundleVersion': '1', 'CFBundleShortVersionString': '1.0',
        'MinimumOSVersion': '26.0', 'UIDeviceFamily': [1], 'UILaunchScreen': {},
        'UISupportedInterfaceOrientations': ['UIInterfaceOrientationPortrait'],
        'UIApplicationSceneManifest': {'UIApplicationSupportsMultipleScenes': False,
            'UISceneConfigurations': {'UIWindowSceneSessionRoleApplication': [{
                'UISceneConfigurationName': 'Snapshot',
                'UISceneDelegateClassName': 'AlbumSnapshot.SnapshotSceneDelegate'}]}}
    }
    (app / 'Info.plist').write_bytes(plistlib.dumps(info))
    shutil.copyfile(fixture, app / 'fixture.json')
    shutil.copyfile(cover, app / 'cover.jpg')
    run('codesign', '--force', '--sign', '-', app)
    (destination / 'complete').touch()
    return app, False


def device():
    runtimes = json.loads(run('xcrun', 'simctl', 'list', 'runtimes', '-j'))['runtimes']
    ios = [r for r in runtimes if r.get('isAvailable') and r['identifier'].endswith('iOS-26-3')]
    if not ios:
        raise RuntimeError('Required iOS 26.3 runtime missing; no automatic downloads')
    runtime = ios[0]['identifier']
    devices = json.loads(run('xcrun', 'simctl', 'list', 'devices', '-j'))['devices'].get(runtime, [])
    matches = [d for d in devices if d['name'] == DEVICE_NAME and d.get('isAvailable')]
    if len(matches) > 1:
        raise RuntimeError('Multiple snapshot devices; refusing to pick arbitrarily')
    udid = matches[0]['udid'] if matches else run('xcrun', 'simctl', 'create', DEVICE_NAME,
        'com.apple.CoreSimulator.SimDeviceType.iPhone-13', runtime)
    if not matches or matches[0]['state'] != 'Booted':
        run('xcrun', 'simctl', 'boot', udid)
        run('xcrun', 'simctl', 'bootstatus', udid, '-b', timeout=120)
    # The host overrides appearance directly; avoid a SpringBoard IPC round-trip.
    return udid


class CaptureSession:
    """Reuse the runtime, installed app, and running view host across requests."""
    def __init__(self, fixture=None):
        CACHE.mkdir(exist_ok=True)
        self.lock = (CACHE / 'capture.lock').open('w')
        try:
            fcntl.flock(self.lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            self.lock.close()
            raise RuntimeError('Another album capture/tuning session is running')
        self.source = (ROOT / 'AppleMusicReplica/Views/AlbumDetailView.swift').read_text()
        self.started = time.monotonic()
        print('Building album-only host…', flush=True)
        self.app, self.cached = build({}, Path(fixture or HERE / 'fixture.json'))
        self.built = time.monotonic()
        print('Preparing reused iOS runtime…', flush=True)
        self.udid = device()
        self.ready = time.monotonic()
        marker = CACHE / f'installed-{self.udid}.json'
        installed = read_json(marker) if marker.exists() else {}
        if installed.get('app') != str(self.app) or not Path(installed.get('container', '/nonexistent')).is_dir():
            print('Installing snapshot host…', flush=True)
            try:
                run('xcrun', 'simctl', 'terminate', self.udid, BUNDLE_ID, timeout=10)
            except Exception:
                # Best-effort: the host may not have been launched yet, and
                # `simctl terminate` can blow past 10s while SpringBoard is
                # still coming up — run() re-raises TimeoutExpired, so catch
                # broadly or a cold boot aborts the whole session.
                pass
            run('xcrun', 'simctl', 'install', self.udid, self.app, timeout=90)
            self.container = Path(run('xcrun', 'simctl', 'get_app_container', self.udid, BUNDLE_ID, 'data'))
            write_json(marker, {'app': str(self.app), 'container': str(self.container)})
        else:
            self.container = Path(installed['container'])
        # Idempotent launch: if already running, do not terminate/recreate its scene.
        run('xcrun', 'simctl', 'launch', self.udid, BUNDLE_ID)

    def capture(self, out, parameters=None):
        parameters = parameters or {}
        source = (ROOT / 'AppleMusicReplica/Views/AlbumDetailView.swift').read_text()
        if source != self.source:
            raise RuntimeError('Album source changed during capture session; rebuild before continuing')
        parameterized_source(source, parameters)
        out = Path(out).resolve()
        out.mkdir(parents=True, exist_ok=True)
        started = time.monotonic()
        documents = self.container / 'Documents'
        documents.mkdir(exist_ok=True)
        request_id = str(uuid.uuid4())
        temporary = documents / f'request-{request_id}.tmp'
        write_json(temporary, {'id': request_id, 'parameters': parameters})
        temporary.replace(documents / 'request.json')
        deadline = started + 40
        while True:
            try:
                metadata = read_json(documents / 'capture.json')
            except (FileNotFoundError, json.JSONDecodeError):
                metadata = {}
            if metadata.get('requestID') == request_id:
                break
            if time.monotonic() > deadline:
                raise RuntimeError('No stable capture produced within 40s; inspect snapshot host crash logs')
            time.sleep(0.05)
        shutil.copyfile(documents / 'capture.png', out / 'capture.png')
        with Image.open(out / 'capture.png') as image:
            if image.size != (1170, 2532):
                raise ValueError(f'Unexpected size {image.size}; refusing to rescale')
        metadata.update({'deviceID': self.udid, 'compileCached': self.cached,
            'buildSeconds': self.built - self.started, 'bootSeconds': self.ready - self.built,
            'captureSeconds': time.monotonic() - started, 'parameters': parameters,
            'totalSessionSeconds': time.monotonic() - self.started})
        write_json(out / 'capture.json', metadata)
        print(f"Capture: {metadata['captureSeconds']:.2f}s, host PID {metadata['hostPID']}", flush=True)
        return out / 'capture.png'


def capture(out, parameters=None, fixture=None):
    return CaptureSession(fixture).capture(out, parameters)


def edge_mask(image):
    gray = image.convert('L')
    # Ignore the artificial edge added by FIND_EDGES at the crop perimeter.
    edges = gray.filter(ImageFilter.FIND_EDGES).point(lambda v: 255 if v >= 30 else 0)
    edges.paste(0, (0, 0, edges.width, 1))
    edges.paste(0, (0, edges.height - 1, edges.width, edges.height))
    edges.paste(0, (0, 0, 1, edges.height))
    edges.paste(0, (edges.width - 1, 0, edges.width, edges.height))
    return edges


def measure(reference, ours, regions):
    if reference.size != ours.size:
        raise ValueError(f'Image sizes differ: {reference.size} vs {ours.size}; resizing is forbidden')
    if not regions:
        raise ValueError('At least one comparison region is required')
    results = {}
    for name, box in regions.items():
        x1, y1, x2, y2 = box
        if not (0 <= x1 < x2 <= ours.width and 0 <= y1 < y2 <= ours.height):
            raise ValueError(f'Invalid region {name}: {box}')
        ref, got = reference.crop(box), ours.crop(box)
        diff = ImageChops.difference(ref, got)
        ref_edge, got_edge = edge_mask(ref), edge_mask(got)
        union = ImageChops.lighter(ref_edge, got_edge)
        pixels = sum(ImageStat.Stat(union).sum) / 255
        if pixels == 0:
            edge_error = 0.0
        else:
            edge_error = sum(ImageStat.Stat(ImageChops.difference(ref_edge, got_edge)).sum) / 255 / pixels
        threshold = 15 if 'divider' in name or 'background' in name else 60
        ref_ink = ref.convert('L').point(lambda v: 255 if v > threshold else 0)
        got_ink = got.convert('L').point(lambda v: 255 if v > threshold else 0)
        ink_union = ImageChops.lighter(ref_ink, got_ink)
        ink_pixels = ImageStat.Stat(ink_union).sum[0] / 255
        ink_error = (ImageStat.Stat(ImageChops.difference(ref_ink, got_ink)).sum[0] / 255 / ink_pixels
                     if ink_pixels else 0.0)
        ref_box, got_box = ref_ink.getbbox(), got_ink.getbbox()
        delta = None
        if ref_box and got_box:
            delta = {'xPixels': got_box[0] - ref_box[0], 'yPixels': got_box[1] - ref_box[1],
                'widthPixels': (got_box[2] - got_box[0]) - (ref_box[2] - ref_box[0]),
                'heightPixels': (got_box[3] - got_box[1]) - (ref_box[3] - ref_box[1])}
        # Normalize against drawn content, not huge black margins. Anti-aliasing remains in the score.
        pixel_error = (sum(ImageStat.Stat(ImageChops.multiply(diff, ink_union.convert('RGB'))).sum)
                       / (3 * 255 * ink_pixels) if ink_pixels else 0.0)
        results[name] = {'rgbMAE': sum(ImageStat.Stat(diff).mean) / 3,
                         'edgeError': edge_error, 'inkError': ink_error,
                         'pixelError': pixel_error, 'score': 0.5 * ink_error + 0.5 * pixel_error,
                         'inkDelta': delta, 'box': box}
    return results


def compare(reference_path, ours_path, out, regions=None, quiet=False):
    reference = Image.open(reference_path).convert('RGB')
    ours = Image.open(ours_path).convert('RGB')
    results = measure(reference, ours, REGIONS if regions is None else regions)
    out = Path(out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    ref_l, got_l = reference.convert('L'), ours.convert('L')
    zero = Image.new('L', reference.size)
    Image.merge('RGB', (got_l, zero, ref_l)).save(out / 'overlay.png')
    ImageEnhance.Brightness(ImageChops.difference(reference, ours)).enhance(3).save(out / 'diff.png')
    report = {'reference': str(Path(reference_path).resolve()), 'ours': str(Path(ours_path).resolve()),
              'regions': results,
              'score': sum(r['score'] for r in results.values()) / len(results),
              'note': 'Lower ink/pixel score is better; not proof of identical appearance. No scaling or registration.'}
    write_json(out / 'comparison.json', report)
    if not quiet:
        for name, result in results.items():
            print(f"{name:16s} MAE={result['rgbMAE']:7.3f} score={result['score']:.4f} delta={result['inkDelta']}")
    return report


def tune(reference, out, max_captures, names, regions, max_seconds=30):
    """Bounded coordinate descent on isolated source copies; never edits the app."""
    if max_captures < 1 or max_seconds <= 0:
        raise ValueError('Capture and time budgets must be positive')
    out = Path(out).resolve()
    initial_source = (ROOT / 'AppleMusicReplica/Views/AlbumDetailView.swift').read_bytes()
    best = {}
    history = []
    selected_regions = read_json(regions) if regions else {k: v for k, v in REGIONS.items() if k != 'artwork'}
    session = CaptureSession()
    memo = {}
    search_started = time.monotonic()
    def budget_exhausted():
        return len(history) >= max_captures or time.monotonic() - search_started >= max_seconds
    def evaluate(parameters):
        key = json.dumps(parameters, sort_keys=True)
        if key in memo:
            return memo[key]
        directory = out / f'{len(history):03d}'
        png = session.capture(directory, parameters)
        report = compare(reference, png, directory, selected_regions, quiet=True)
        history.append({'parameters': parameters.copy(), 'score': report['score'], 'directory': str(directory)})
        write_json(out / 'history.json', history)
        memo[key] = (report, directory)
        print(f"Trial {len(history):03d}: score {report['score']:.5f}", flush=True)
        return memo[key]
    report, best_directory = evaluate(best)
    baseline = report
    score = report['score']
    # Coupled moves preserve downstream positions while changing line-box metrics.
    pairs = [('artist_gap', 'metadata_gap', -1),
             ('metadata_gap', 'buttons_gap', -1),
             ('disc_gap', 'disc_bottom', -1),
             ('song_top', 'song_bottom', -1),
             ('song_left', 'song_column', -1)]
    moves = [((name, 1),) for name in names]
    moves += [((a, 1), (b, factor)) for a, b, factor in pairs if a in names and b in names]
    for step in (1.0, 1 / 3, 1 / 6):
        for sweep in range(3):
            previous = score
            for move in moves:
                center = best.copy()
                for sign in (-1, 1):
                    if budget_exhausted():
                        break
                    candidate = center.copy()
                    for name, factor in move:
                        _, default, low, high = PARAMETERS[name]
                        value = round(center.get(name, default) + sign * factor * step, 5)
                        if not low <= value <= high:
                            break
                        candidate[name] = value
                    else:
                        candidate_report, directory = evaluate(candidate)
                        # Never trade a large local regression for improvement elsewhere.
                        safe = all(candidate_report['regions'][name]['score'] <= item['score'] + 0.01
                                   for name, item in baseline['regions'].items())
                        if safe and candidate_report['score'] < score - 0.0001:
                            best, score, best_directory = candidate, candidate_report['score'], directory
                            print(f'  Accepted: {score:.5f}', flush=True)
                if budget_exhausted():
                    break
            if budget_exhausted() or previous - score < 0.0001:
                break
        if budget_exhausted():
            break
    if initial_source != (ROOT / 'AppleMusicReplica/Views/AlbumDetailView.swift').read_bytes():
        raise RuntimeError('App source changed concurrently; results must be revalidated')
    result = {'parameters': best, 'score': score, 'baselineScore': history[0]['score'],
              'bestCapture': str(best_directory), 'captures': len(history),
              'sourceSHA256': hashlib.sha256(initial_source).hexdigest(),
              'applied': False, 'searchSeconds': time.monotonic() - search_started,
              'stopReason': 'budget' if budget_exhausted() else 'search complete'}
    write_json(out / 'best.json', result)
    revised = parameterized_source(initial_source.decode(), best)
    patch = ''.join(difflib.unified_diff(initial_source.decode().splitlines(keepends=True),
        revised.splitlines(keepends=True), fromfile='a/AppleMusicReplica/Views/AlbumDetailView.swift',
        tofile='b/AppleMusicReplica/Views/AlbumDetailView.swift'))
    (out / 'best.patch').write_text(patch)
    print(json.dumps(result, indent=2))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subs = parser.add_subparsers(dest='command', required=True)
    cap = subs.add_parser('capture')
    cap.add_argument('--out', required=True)
    cap.add_argument('--fixture', type=Path)
    cap.add_argument('--parameters', type=Path)
    comp = subs.add_parser('compare')
    comp.add_argument('reference')
    comp.add_argument('ours')
    comp.add_argument('--out', required=True)
    comp.add_argument('--regions', type=Path)
    opt = subs.add_parser('tune')
    opt.add_argument('reference')
    opt.add_argument('--out', required=True)
    opt.add_argument('--max-captures', type=int, default=9)
    opt.add_argument('--max-seconds', type=float, default=30,
                     help='Search budget after host setup; an in-flight capture may finish after this limit')
    opt.add_argument('--parameters', nargs='+', choices=list(PARAMETERS), default=list(PARAMETERS))
    opt.add_argument('--regions', type=Path)
    check = subs.add_parser('check', help='Capture and compare in one command, without tuning')
    check.add_argument('reference')
    check.add_argument('--out', required=True)
    check.add_argument('--fixture', type=Path)
    check.add_argument('--regions', type=Path)
    subs.add_parser('shutdown', help='Stop only this harness simulator; do not delete it')
    args = parser.parse_args()
    if args.command == 'capture':
        capture(args.out, read_json(args.parameters) if args.parameters else {}, args.fixture)
    elif args.command == 'compare':
        compare(args.reference, args.ours, args.out, read_json(args.regions) if args.regions else None)
    elif args.command == 'tune':
        tune(args.reference, args.out, args.max_captures, args.parameters, args.regions, args.max_seconds)
    elif args.command == 'check':
        png = capture(args.out, fixture=args.fixture)
        compare(args.reference, png, args.out, read_json(args.regions) if args.regions else None)
    else:
        devices = json.loads(run('xcrun', 'simctl', 'list', 'devices', '-j'))['devices']
        for group in devices.values():
            for item in group:
                if item['name'] == DEVICE_NAME and item['state'] == 'Booted':
                    run('xcrun', 'simctl', 'shutdown', item['udid'])


if __name__ == '__main__':
    main()
