import json
import math
import os
import bpy
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "out")
os.makedirs(OUT, exist_ok=True)
S, W, H = 1024, 4096, 2048
SUN = (-0.0056, 0.517)
POINTS = np.array(json.load(open(os.path.join(HERE, "sky_points.json"))), np.float64)


def smooth(a, b, t):
    t = np.clip((t - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def linear(c):
    return np.where(c <= 0.04045, c / 12.92, ((np.clip(c, 0, None) + 0.055) / 1.055) ** 2.4)


def noise(p, table):
    i = np.floor(p).astype(np.int64)
    f = p - i
    f = f * f * (3 - 2 * f)
    out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = ((f[..., 0] if dx else 1 - f[..., 0]) * (f[..., 1] if dy else 1 - f[..., 1]) * (f[..., 2] if dz else 1 - f[..., 2]))
                out = out + w * table[(i[..., 0] + dx) % 64, (i[..., 1] + dy) % 64, (i[..., 2] + dz) % 64]
    return out


def fbm(p, seed, gain, octaves):
    total, amp, norm = 0, 1.0, 0
    for o in range(octaves):
        table = np.random.default_rng(seed + o).random((64, 64, 64)).astype(np.float32)
        total = total + amp * noise(p * 2.07 ** o + o * 5.3, table)
        norm += amp
        amp *= gain
    return total / norm


def environment(cover, puff, seed):
    el = (np.pi / 2 - (np.arange(H) + 0.5) / H * np.pi)[:, None] * np.ones((1, W))
    phi = (-(((np.arange(W) + 0.5) / W) - 0.5) * 2 * np.pi)[None, :] * np.ones((H, 1))
    rows = int((el[:, 0] > -0.06).sum())
    el, phi = el[:rows], phi[:rows]
    d = np.stack([np.cos(el) * np.cos(phi), np.cos(el) * np.sin(phi), np.sin(el)], -1)
    rot = np.array(((1, 0, 0), (0, -1, 0), (0, 0, -1)), np.float64)
    local = d @ rot
    zenith = np.clip(np.pi / 2 - el, 0, np.pi) / (np.pi / 2)
    flat = np.hypot(local[..., 0], local[..., 1]) + 1e-9
    x = zenith * local[..., 0] / flat
    y = zenith * local[..., 1] / flat
    centers = POINTS[:, :2]
    def kernel(r):
        return r * r * np.log(r + 1e-9)
    gaps = np.linalg.norm(centers[:, None] - centers[None], axis=-1)
    n = len(centers)
    poly = np.column_stack([np.ones(n), centers])
    system = np.block([[kernel(gaps) + np.eye(n) * 0.035, poly], [poly.T, np.zeros((3, 3))]])
    answer = np.linalg.solve(system, np.vstack([POINTS[:, 2:] / 255, np.zeros((3, 3))]))
    g = np.linspace(-1.08, 1.08, 361)
    gx, gy = np.meshgrid(g, g)
    cells = np.stack([gx, gy], -1).reshape(-1, 2)
    table = kernel(np.linalg.norm(cells[:, None] - centers[None], axis=-1)) @ answer[:n] + np.column_stack([np.ones(len(cells)), cells]) @ answer[n:]
    table = np.clip(table, 0, 1).reshape(361, 361, 3)
    cx = np.clip((x + 1.08) / 2.16 * 360, 0, 359.999)
    cy = np.clip((y + 1.08) / 2.16 * 360, 0, 359.999)
    ix, iy = cx.astype(int), cy.astype(int)
    fx, fy = (cx - ix)[..., None], (cy - iy)[..., None]
    value = (table[iy, ix] * (1 - fx) * (1 - fy) + table[iy, ix + 1] * fx * (1 - fy) + table[iy + 1, ix] * (1 - fx) * fy + table[iy + 1, ix + 1] * fx * fy)
    sky = linear(value)
    near = np.hypot(x - SUN[0], y - SUN[1])
    sky = sky + (np.exp(-(near / 0.16) ** 2)[..., None] * np.array([0.10, 0.28, 0.30]))
    place = 0
    for sx, sy, rx, ry, turn, gain in [
        (-0.47, -0.42, 0.055, 0.030, -0.7, 0.95), (-0.465, -0.525, 0.080, 0.042, -0.25, 1.1), (-0.355, -0.585, 0.115, 0.058, -0.6, 1.15),
        (-0.27, -0.50, 0.075, 0.035, -0.2, 0.8), (-0.17, -0.49, 0.070, 0.028, -0.3, 0.7), (-0.40, -0.35, 0.040, 0.018, -0.9, 0.7),
        (-0.17, 0.50, 0.090, 0.060, 0.0, 0.95), (-0.28, 0.74, 0.140, 0.028, 0.12, 1.0), (-0.04, 0.78, 0.110, 0.024, 0.0, 0.95),
        (0.31, 0.70, 0.095, 0.034, -0.45, 1.0), (0.59, 0.59, 0.140, 0.028, -0.85, 0.95), (0.80, 0.30, 0.085, 0.020, -1.2, 0.85),
        (0.79, -0.37, 0.115, 0.020, 1.1, 0.85), (0.58, -0.68, 0.085, 0.026, 0.72, 0.95), (0.12, -0.88, 0.120, 0.018, 0.12, 0.75),
        (-0.55, -0.74, 0.110, 0.018, -0.68, 0.7), (-0.85, 0.08, 0.050, 0.022, 1.5, 0.75)]:
        u = (x - sx) * math.cos(turn) + (y - sy) * math.sin(turn)
        v = -(x - sx) * math.sin(turn) + (y - sy) * math.cos(turn)
        place = np.maximum(place, gain * np.exp(-((u / rx) ** 2 + (v / ry) ** 2) ** 1.4))
    squash = np.stack([x, y], -1)
    radial = np.hypot(x, y)[..., None]
    stretch = 1 + 0.9 * smooth(0.8, 0.98, radial)
    direction = squash / (radial + 1e-9)
    across = np.stack([-direction[..., 1], direction[..., 0]], -1)
    angle = np.arctan2(y, x)[..., None]
    polar = np.concatenate([radial * stretch, angle * 0.9], -1)
    blend = smooth(0.82, 0.92, radial)
    coords = squash * (1 - blend) + polar * blend
    mask = place > 0.01
    p = np.concatenate([coords * 19.0, np.zeros_like(radial)], -1)[mask] + 11.7
    warp = np.stack([fbm(p * 0.7 + 3.1 * k, seed + 30 + k * 9, 0.55, 3) for k in range(3)], -1) - 0.5
    p = p + warp * 0.8
    sun_step = np.stack([SUN[0] - x, SUN[1] - y, np.zeros_like(x)], -1)[mask]
    sun_step = sun_step / (np.linalg.norm(sun_step, axis=-1)[..., None] + 1e-9)
    def mass(q):
        body = fbm(q, seed, puff, 6)
        billow = 1 - np.abs(fbm(q * 1.9, seed + 70, 0.6, 4) * 2 - 1)
        return body * 0.78 + billow * 0.22
    base = mass(p)
    toward = mass(p + sun_step * 0.3)
    density, lit = np.zeros_like(x), np.zeros_like(x)
    density[mask] = smooth(-0.09, 0.19, place[mask] * 0.85 + (base - 0.56) * 2.3 - 0.42) * np.clip(place[mask] * 2.0, 0, 1) * cover
    lit[mask] = np.clip(0.5 + (base - toward) * 3.6, 0, 1)
    lit = lit[..., None]
    shade = linear(np.array([70, 150, 220]) / 255)
    white = linear(np.array([225, 244, 252]) / 255)
    body = shade * (1 - lit) + white * lit
    alpha = (density * 0.95)[..., None]
    color = sky * (1 - alpha) + body * alpha
    disc = smooth(0.0085, 0.0055, near)[..., None]
    color = color + disc * np.array([2200.0, 2100.0, 1900.0])
    full = np.zeros((H, W, 3), np.float32)
    full[:rows] = color
    return full


RAYS = json.load(open(os.path.join(HERE, "sun_rays.json")))
SPOTS = [(698, 358, 6, 6, (255, 245, 240), 0.8), (699, 535, 4, 4, (220, 245, 255), 0.7), (699, 550, 3, 3, (220, 245, 255), 0.6),
         (699, 606, 3, 3, (210, 235, 255), 0.75), (698, 624, 2.5, 2.5, (210, 235, 255), 0.65), (698, 636, 3, 3, (210, 235, 255), 0.65),
         (697, 806, 8, 8, (70, 130, 220), 0.45), (697, 835, 5, 5, (170, 200, 255), 0.75), (699, 894, 11, 18, (150, 170, 235), 0.65),
         (696, 882, 5, 5, (255, 235, 215), 1.0), (687, 873, 4, 4, (200, 110, 200), 0.5)]


def flare(a, strength, length, wide):
    gy, gx = np.mgrid[0:S, 0:S] + 0.5
    scale = S / 1076
    dx, dy = gx - S / 2 * (1 + SUN[0]), gy - S / 2 * (1 - SUN[1])
    r = np.hypot(dx, dy) / scale
    theta = np.arctan2(dy, dx)
    rays = np.zeros((S, S, 3))
    for angle, score, run in RAYS:
        if score < 15:
            continue
        reach = min(run, 150) if run < 200 else 120 + score
        reach = max(reach, 80) * length
        delta = np.angle(np.exp(1j * (theta - math.radians(angle))))
        across = np.abs(r * np.sin(delta))
        line = np.where(np.abs(delta) < math.pi / 2, np.exp(-(across / (wide + r * 0.006)) ** 2), 0)
        for c, spread in enumerate((1.05, 1.0, 0.95)):
            far = reach * spread
            fall = 1.7 * np.exp(-r / (0.72 * far)) * (1 - smooth(far * 0.75, far * 1.3, r)) * smooth(8, 20, r)
            rays[..., c] += line * fall * score / 255 * strength
    glow = np.interp(r, [0, 10, 18, 24, 30, 40, 50, 60, 75, 95, 130], [1, 1, 0.95, 0.86, 0.74, 0.46, 0.23, 0.12, 0.05, 0.012, 0])
    k = np.clip(rays * 1.08, 0, 1)
    rgb = a + (np.array([1.0, 0.985, 0.95]) - a) * k
    rgb = 1 - (1 - rgb) * (1 - glow[..., None] * np.array([1.0, 0.99, 0.945]))
    ux, uy = gx / scale + 162, gy / scale + 162
    for x, y, rx, ry, color, amount in SPOTS:
        q = np.hypot((ux - x) / rx, (uy - y) / ry)
        k = (amount * (1 - smooth(0.55, 1.25, q)))[..., None]
        rgb = rgb * (1 - k) + np.array(color) / 255 * k
    q = np.hypot((ux - 703) / 22, (uy - 1060) / 11.5)
    t = np.clip((uy - 1060) / 11.5, -1, 1)
    hue = np.stack([np.interp(t, [-1, -0.2, 0.4, 1], [c0, c1, c2, c3]) for c0, c1, c2, c3 in ((60, 120, 235, 235), (130, 150, 120, 170), (235, 220, 150, 90))], -1) / 255
    k = (0.75 * (1 - smooth(0.65, 1.2, q)))[..., None]
    rgb = rgb * (1 - k) + hue * k
    streak = 0.10 * np.exp(-(dx / 1.6) ** 2) * smooth(40, 90, dy / scale) * (1 - smooth(180, 330, dy / scale))
    return np.clip(rgb + streak[..., None], 0, 1)


def render(env, name, strength, length, wide):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    cam.type = "PANO"
    for owner in (cam, getattr(cam, "cycles", None)):
        if owner is not None and hasattr(owner, "panorama_type"):
            owner.panorama_type = "FISHEYE_EQUIDISTANT"
            owner.fisheye_fov = math.pi
    obj = bpy.data.objects.new("c", cam)
    obj.rotation_euler = (math.pi, 0, 0)
    scene.collection.objects.link(obj)
    scene.camera = obj
    image = bpy.data.images.new("env", W, H, alpha=True, float_buffer=True)
    image.pixels.foreach_set(np.dstack([env, np.ones((H, W))])[::-1].astype(np.float32).ravel())
    image.pack()
    world = bpy.data.worlds.new("w")
    scene.world = world
    world.use_nodes = True
    tex = world.node_tree.nodes.new("ShaderNodeTexEnvironment")
    tex.image = image
    world.node_tree.links.new(tex.outputs["Color"], world.node_tree.nodes["Background"].inputs["Color"])
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 64
    scene.cycles.use_denoising = False
    scene.cycles.filter_width = 1.5
    scene.view_settings.view_transform = "Standard"
    scene.render.resolution_x = scene.render.resolution_y = S
    scene.use_nodes = True
    tree = scene.node_tree
    tree.nodes.clear()
    last = tree.nodes.new("CompositorNodeRLayers").outputs["Image"]
    def glare(kind, values):
        nonlocal last
        node = tree.nodes.new("CompositorNodeGlare")
        node.glare_type = kind
        node.quality = "HIGH"
        for key, value in values.items():
            node.inputs[key].default_value = value
        tree.links.new(last, node.inputs["Image"])
        last = node.outputs["Image"]
    out = tree.nodes.new("CompositorNodeComposite")
    tree.links.new(last, out.inputs["Image"])
    path = os.path.join(OUT, name + ".png")
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    done = bpy.data.images.load(path, check_existing=False)
    a = np.empty(S * S * 4, np.float32)
    done.pixels.foreach_get(a)
    a = a.reshape(S, S, 4)[::-1].copy()
    yy, xx = np.mgrid[0:S, 0:S]
    r = np.hypot(xx + 0.5 - S / 2, yy + 0.5 - S / 2)
    grain = (np.random.default_rng(8).random((S, S)) - 0.5)[..., None] * 0.035
    a[..., :3] = np.clip(flare(a[..., :3], strength, length, wide) + grain, 0, 1)
    a[..., 3] = np.clip(S / 2 - r, 0, 1)
    final = bpy.data.images.new(name + "_done", S, S, alpha=True)
    final.pixels.foreach_set(a[::-1].astype(np.float32).ravel())
    final.filepath_raw = path
    final.file_format = "PNG"
    final.save()


sky_light = environment(1.0, 0.58, 33)
for name, strength, length, wide in [("q1", 1.0, 1.0, 1.5), ("q2", 1.15, 1.12, 1.2), ("q3", 0.85, 0.9, 1.9)]:
    render(sky_light, name, strength, length, wide)
    print("done", name, flush=True)
