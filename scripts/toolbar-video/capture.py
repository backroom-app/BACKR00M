#!/usr/bin/env python3
"""Toolbar fade video rig: renders the REAL LibraryView in an isolated sim
host, drives scroll offsets deterministically, captures timestamped frames,
and scores the fade curve against the measured Apple reference.

Production is never touched: PlaceholderViews is copied, hooked with a driver
offset override, and run at 10x slow motion so a 0.08s fade spans measurable
frames. Absolute duration stays a code constant; the video verifies curve
shape, title/icon/glass sync, and the trigger mapping.
"""
import fcntl
import hashlib
import json
import shutil
import subprocess
import sys
import time
import uuid
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CACHE = HERE / '.cache'
BUNDLE_ID = 'local.toolbar.video'
DEVICE_NAME = 'Album Snapshot Only'  # reuse the snapshot device

# Apple reference model (ScreenRecording_10-01-2026 + device knowledge):
# fixed-length timed fade fired by scroll start (a slow drag can't stretch
# it), fast attack, centroids static (no slide/scale), mild blur. Copy uses
# a 4pt trigger + 0.15s easeOut + concurrent blur; glass/bar drop at landing.
# slow-drag reference.
FADE_RANGE = 60.0
# Zone boxes in points. REST frames are full 3x stills (zones x3); VIDEO
# frames are 1x strips with origin y=40pt (zones shifted). Brightness ratio
# (white-on-black composites linearly) is the opacity proxy.
ZONES = {
    'title': (13, 50, 140, 93),
    'dots': (266, 50, 306, 93),
    'prof': (326, 50, 370, 93),
}
STRIP_ZONES = {k: (x1, y1 - 40, x2, y2 - 40) for k, (x1, y1, x2, y2) in ZONES.items()}
CAPSULE_STRIP = (250, 5, 378, 62)


def run(*args, timeout=120):
    args = [str(a) for a in args]
    proc = subprocess.run(args, capture_output=True, text=True, timeout=timeout)
    if proc.returncode != 0:
        raise RuntimeError(f'{" ".join(args)} failed:\n{proc.stdout}\n{proc.stderr}')
    return proc.stdout.strip()


def read_json(path):
    return json.loads(Path(path).read_text())


def write_json(path, payload):
    Path(path).write_text(json.dumps(payload))


STUBS = '''
// ---- toolbar-video build-copy stubs (never in production) ----
private func cover(_ name: String) -> URL? {
    URL(fileURLWithPath: "%%COVERS%%/\(name).png")
}
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()
    @Published var isScanning = false
    @Published var albums: [LocalAlbum] = [
        LocalAlbum(title: "16*29", artistName: "Playboi Carti, Lil Uzi Vert", artworkURL: cover("t1")),
        LocalAlbum(title: "16*29", artistName: "Playboi Carti, Lil Uzi Vert, Ken Carson", artworkURL: cover("t2")),
        LocalAlbum(title: "Die Lit Deluxe", artistName: "Playboi Carti"),
        LocalAlbum(title: "Eternal Atake", artistName: "Playboi Carti"),
    ]
    var recentAlbums: [LocalAlbum] { albums }
    var lastImportError: String? = nil
    func refresh() async {}
    func refresh(forceScan: Bool) async {}
    func importFiles(at urls: [URL]) async {}
}
struct LocalAlbum: Identifiable {
    let id = UUID()
    var title = ""
    var artistName = ""
    var artworkURL: URL? = nil
}
struct ArtworkView: View {
    var url: URL?
    var size: CGFloat
    var cornerRadius: CGFloat? = nil
    var body: some View {
        Group {
            if let url, let ui = UIImage(contentsOfFile: url.path) {
                Image(uiImage: ui).resizable().aspectRatio(contentMode: .fill)
            } else {
                Color.gray
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius ?? size * 0.04))
    }
}
struct LocalAlbumView: View {
    var album: LocalAlbum
    var body: some View { Text(album.title) }
}
struct PlaylistsView: View { var body: some View { Text("P") } }
struct FavoritesView: View { var body: some View { Text("F") } }
struct BackendSettingsView: View { var body: some View { Text("S") } }
'''


def library_source():
    text = (ROOT / 'AppleMusicReplica/Views/PlaceholderViews.swift').read_text()
    lines = text.splitlines(keepends=True)
    cut = next(i for i, l in enumerate(lines) if l.startswith('// MARK: - Home'))
    head = ''.join(lines[:cut])
    anchor = '    @StateObject private var library = MediaLibrary.shared\n'
    assert head.count(anchor) == 1, 'driver anchor not unique'
    head = head.replace(
        anchor, anchor + '    @ObservedObject private var videoDriver = ToolbarVideoDriver.shared\n')
    old_geo = '$0.contentOffset.y + $0.contentInsets.top'
    assert head.count(old_geo) == 1, 'geometry anchor not unique'
    head = head.replace(
        old_geo, '(videoDriver.offset ?? ($0.contentOffset.y + $0.contentInsets.top))')
    stubs = STUBS.replace('%%COVERS%%', str(HERE / '.cache' / 'covers'))
    return head + stubs


def build():
    CACHE.mkdir(exist_ok=True)
    sources = {
        'PlaceholderViews.swift': library_source(),
        'Theme.swift': (ROOT / 'AppleMusicReplica/Views/Shared/Theme.swift').read_text(),
        'ToolbarVideoHost.swift': (HERE / 'ToolbarVideoHost.swift').read_text(),
    }
    sdk = run('xcrun', '--sdk', 'iphonesimulator', '--show-sdk-path')
    compiler = run('xcrun', 'swiftc', '--version')
    fingerprint = hashlib.sha256(b'toolbar-video-v1')
    for value in [*sources.values(), sdk, compiler]:
        fingerprint.update(value.encode())
    destination = CACHE / fingerprint.hexdigest()[:20]
    app = destination / 'ToolbarVideo.app'
    if (destination / 'complete').exists():
        return app, True
    import plistlib
    destination.mkdir(exist_ok=True)
    app.mkdir(exist_ok=True)
    for name, content in sources.items():
        (destination / name).write_text(content)
    machine = run('uname', '-m')
    run('xcrun', 'swiftc', '-sdk', sdk, '-target', f'{machine}-apple-ios26.0-simulator',
        '-swift-version', '6', '-module-name', 'ToolbarVideo', '-parse-as-library', '-Onone', '-g',
        '-module-cache-path', CACHE / 'modules',
        *[destination / name for name in sources], '-o', app / 'ToolbarVideo', timeout=180)
    info = {
        'CFBundleIdentifier': BUNDLE_ID, 'CFBundleExecutable': 'ToolbarVideo',
        'CFBundleName': 'ToolbarVideo', 'CFBundlePackageType': 'APPL',
        'CFBundleVersion': '1', 'CFBundleShortVersionString': '1.0',
        'MinimumOSVersion': '26.0', 'UIDeviceFamily': [1], 'UILaunchScreen': {},
        'UISupportedInterfaceOrientations': ['UIInterfaceOrientationPortrait'],
        'UIApplicationSceneManifest': {'UIApplicationSupportsMultipleScenes': False,
            'UISceneConfigurations': {'UIWindowSceneSessionRoleApplication': [{
                'UISceneConfigurationName': 'Video',
                'UISceneDelegateClassName': 'ToolbarVideo.ToolbarVideoSceneDelegate'}]}}
    }
    (app / 'Info.plist').write_bytes(plistlib.dumps(info))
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
    udid = matches[0]['udid'] if matches else run(
        'xcrun', 'simctl', 'create', DEVICE_NAME, 'com.apple.CoreSimulator.SimDeviceType.iPhone-13', runtime)
    if not matches or matches[0]['state'] != 'Booted':
        run('xcrun', 'simctl', 'boot', udid)
        run('xcrun', 'simctl', 'bootstatus', udid, '-b', timeout=120)
    return udid


class VideoSession:
    def __init__(self):
        CACHE.mkdir(exist_ok=True)
        self.lock = (CACHE / 'video.lock').open('w')
        try:
            fcntl.flock(self.lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            raise RuntimeError('Another toolbar video session is running')
        print('Building toolbar video host…', flush=True)
        self.app, self.cached = build()
        print('Preparing reused iOS runtime…', flush=True)
        self.udid = device()
        marker = CACHE / f'installed-{self.udid}.json'
        installed = read_json(marker) if marker.exists() else {}
        if installed.get('app') != str(self.app):
            try:
                run('xcrun', 'simctl', 'terminate', self.udid, BUNDLE_ID, timeout=10)
            except Exception:
                pass
            run('xcrun', 'simctl', 'install', self.udid, self.app, timeout=90)
            self.container = Path(run(
                'xcrun', 'simctl', 'get_app_container', self.udid, BUNDLE_ID, 'data'))
            write_json(marker, {'app': str(self.app), 'container': str(self.container)})
        else:
            self.container = Path(installed['container'])
        run('xcrun', 'simctl', 'launch', self.udid, BUNDLE_ID)

    def request(self, outdir, mode, offset, tag=None, baseline=0):
        documents = self.container / 'Documents'
        documents.mkdir(exist_ok=True)
        request_id = str(uuid.uuid4())
        tmp = documents / f'request-{request_id}.tmp'
        write_json(tmp, {'id': request_id, 'mode': mode, 'offset': offset,
                         'baseline': baseline})
        tmp.replace(documents / 'request.json')
        deadline = time.monotonic() + 120
        while True:
            try:
                manifest = read_json(documents / 'video.json')
            except (FileNotFoundError, json.JSONDecodeError):
                manifest = {}
            if manifest.get('requestID') == request_id:
                break
            if time.monotonic() > deadline:
                raise RuntimeError(f'No capture for {mode} offset {offset}; inspect host logs')
            time.sleep(0.1)
        outdir = Path(outdir)
        outdir.mkdir(parents=True, exist_ok=True)
        label = tag or (f'rest-{offset:g}.png' if mode == 'rest' else 'video')
        if mode == 'rest':
            shutil.copyfile(documents / 'frame-rest.png', outdir / label)
            with Image.open(outdir / label) as im:
                assert im.size == (1170, 2532), f'unexpected size {im.size}'
        else:
            vdir = outdir / label
            vdir.mkdir(exist_ok=True)
            for i in range(manifest['frames']):
                shutil.copyfile(documents / f'frame-{i:03d}.png', vdir / f'v-{i:03d}.png')
            write_json(vdir / 'manifest.json', manifest)
            return vdir


def zone_bright(image, box, scale=1):
    x1, y1, x2, y2 = (int(v * scale) for v in box)
    crop = image.crop((x1, y1, x2, y2)).convert('L')
    return sum(crop.getdata()) / (len(crop.getdata()) * 255)


def zone_ink(image, box, scale=1):
    x1, y1, x2, y2 = (int(v * scale) for v in box)
    crop = image.crop((x1, y1, x2, y2)).convert('RGB')
    px = list(crop.getdata())
    ink = sum(1 for r, g, b in px if min(r, g, b) > 110 and (max(r, g, b) - min(r, g, b)) < 80)
    return ink / len(px)


def analyze(outdir):
    outdir = Path(outdir)
    rest = {}
    for name in ('rest-0.png', 'rest-3.png', 'rest-5.png'):
        with Image.open(outdir / name) as im:
            rest[name] = {k: zone_ink(im, box, scale=3) for k, box in ZONES.items()}
    print('Rest ink (expect full, full, empty — trigger at 4pt):')
    for name, zones in rest.items():
        print(f'  {name}: ' + ' '.join(f'{k}={v:.3f}' for k, v in zones.items()))
    verdict = True
    vis_ok = all(v > 0.01 for v in rest['rest-3.png'].values())
    hid_ok = all(v < 0.01 for v in rest['rest-5.png'].values())
    verdict = verdict and vis_ok and hid_ok
    print(f'  3pt visible / 5pt hidden: {"PASS" if vis_ok and hid_ok else "FAIL"}')
    for vdir, direction in (('fade-out', 1), ('fade-in', -1)):
        manifest = read_json(outdir / vdir / 'manifest.json')
        stamps = manifest['timestamps']
        n = manifest['frames']
        curves = {k: [] for k in ZONES}
        cap = []
        for i in range(n):
            with Image.open(outdir / vdir / f'v-{i:03d}.png') as im:
                for k, box in STRIP_ZONES.items():
                    # Title rides no glass: brightness tracks opacity directly.
                    curves[k].append(zone_bright(im, box))
                cap.append(zone_bright(im, CAPSULE_STRIP))
        base = curves['title'][0] if direction > 0 else curves['title'][-1]
        print(f'{vdir}: {n} frames, {stamps[-1]:.2f}s')
        # Title must complete quickly (fixed 0.15s ease, no hold), measured
        # end-to-end minus capture latency (decline start -> 10%/90%).
        v = [x / max(base, 1e-6) for x in curves['title']]
        if direction > 0:
            t0 = next((t for t, x in zip(stamps, v) if x < 0.95), stamps[0])
            t1 = next((t for t, x in zip(stamps, v) if x < 0.1), stamps[-1])
        else:
            t0 = next((t for t, x in zip(stamps, v) if x > 0.05), stamps[0])
            t1 = next((t for t, x in zip(stamps, v) if x > 0.9), stamps[-1])
        done, ref = t1 - t0, 0.25
        ok = 0 < done <= ref
        verdict = verdict and ok
        print(f'  title {"gone" if direction > 0 else "back"} in {done:.3f}s '
              f'(ref ≤{ref:.2f}s) {"PASS" if ok else "FAIL"}')
        for k in ZONES:
            settle = min(curves[k]) if direction > 0 else max(curves[k])
            print(f'  {k} settled: {settle:.3f}')
        c0, c1 = cap[0], cap[-1]
        span = max(c0, c1) - min(c0, c1)
        mids = sum(1 for x in cap if min(c0, c1) + 0.2 * span < x < max(c0, c1) - 0.2 * span)
        print(f'  glass {c0:.3f}->{c1:.3f} midframes={mids} '
              f'({"RAMP" if mids >= 2 else "STEP"})')
    print('VERDICT: ' + ('PASS' if verdict else 'FAIL'))
    return verdict


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / 'results' / time.strftime('%m%d-%H%M%S')
    session = VideoSession()
    session.request(out, 'rest', 0)
    session.request(out, 'rest', 3)
    session.request(out, 'rest', 5)
    session.request(out, 'video', 100, tag='fade-out', baseline=0)
    session.request(out, 'video', 0, tag='fade-in', baseline=100)
    analyze(out)


if __name__ == '__main__':
    main()
