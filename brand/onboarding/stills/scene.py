import argparse
import math
import os
import random
import sys

import bpy
import bmesh
from mathutils import Euler, Matrix, Vector, noise

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from wood import node, noise_node, ramp, wood

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
FONT = os.path.join(ROOT, "Backroom", "Resources", "Fonts", "IBMPlexMono-SemiBold.ttf")
SHOTS = ("highway", "exit", "ladder", "door")

args = argparse.ArgumentParser()
args.add_argument("shot", choices=SHOTS)
args.add_argument("--out", default="out")
args.add_argument("--samples", type=int, default=128)
args.add_argument("--scale", type=float, default=0.5)
args.add_argument("--font", default=FONT)
opts = args.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:])

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
random.seed(7)


def srgb(r, g, b):
    return tuple((c / 255) ** 2.2 for c in (r, g, b)) + (1,)


def link(obj):
    scene.collection.objects.link(obj)
    return obj


def mesh_object(name, verts, faces, material=None, smooth=False):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    if smooth:
        for poly in mesh.polygons:
            poly.use_smooth = True
    if material:
        mesh.materials.append(material)
    return link(bpy.data.objects.new(name, mesh))


def bm_object(name, bm, material=None, smooth=False):
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for poly in mesh.polygons:
            poly.use_smooth = True
    if material:
        mesh.materials.append(material)
    return link(bpy.data.objects.new(name, mesh))


def plain(name, color, rough=0.5, metal=0.0, coat=0.0, emit=None, strength=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Coat Weight"].default_value = coat
    if emit:
        bsdf.inputs["Emission Color"].default_value = emit
        bsdf.inputs["Emission Strength"].default_value = strength
    return m


def textured(name, stops, scale, rough=0.8, bump=0.3, detail=8, coords="Object"):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    bsdf = t.nodes["Principled BSDF"]
    p = node(t, "ShaderNodeTexCoord").outputs[coords]
    fine = noise_node(t, p, scale, detail, 0.7)
    coarse = noise_node(t, p, tuple(s * 0.07 for s in scale), 6, 0.6)
    mix = node(t, "ShaderNodeMixRGB", blend_type="OVERLAY")
    mix.inputs[0].default_value = 0.6
    t.links.new(ramp(t, coarse, stops), mix.inputs[1])
    t.links.new(fine, mix.inputs[2])
    t.links.new(mix.outputs[0], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = rough
    b = node(t, "ShaderNodeBump")
    b.inputs["Strength"].default_value = bump
    t.links.new(fine, b.inputs["Height"])
    t.links.new(b.outputs["Normal"], bsdf.inputs["Normal"])
    return m


def leaf(name, color, translucent=0.35):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    bsdf = t.nodes["Principled BSDF"]
    p = node(t, "ShaderNodeTexCoord").outputs["Object"]
    vary = noise_node(t, p, (3, 3, 3), 4, 0.6)
    t.links.new(ramp(t, vary, [(0.35, tuple(c * 0.6 for c in color[:3])), (0.65, color)]), bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.6
    bsdf.inputs["Subsurface Weight"].default_value = 0.0
    bsdf.inputs["Transmission Weight"].default_value = translucent * 0.3
    return m


def strip(name, points, width, z, material, left=None):
    bm = bmesh.new()
    rows = []
    for i, p in enumerate(points):
        a = points[max(i - 1, 0)]
        b = points[min(i + 1, len(points) - 1)]
        d = (Vector(b) - Vector(a)).normalized()
        side = Vector((d.y, -d.x))
        w0 = -width / 2 if left is None else left
        w1 = width / 2 if left is None else left + width
        rows.append((bm.verts.new((p[0] + side.x * w0, p[1] + side.y * w0, z)), bm.verts.new((p[0] + side.x * w1, p[1] + side.y * w1, z))))
    for (a0, a1), (b0, b1) in zip(rows, rows[1:]):
        bm.faces.new((a0, a1, b1, b0))
    return bm_object(name, bm, material)


def sky(sun_elevation, sun_heading, strength=1.0, altitude=0.0, air=1.0, dust=1.0):
    world = bpy.data.worlds.new("sky")
    scene.world = world
    world.use_nodes = True
    t = world.node_tree
    s = node(t, "ShaderNodeTexSky", sky_type="MULTIPLE_SCATTERING")
    s.sun_elevation = math.radians(sun_elevation)
    s.sun_rotation = math.radians(sun_heading)
    s.altitude = altitude
    s.air_density = air
    s.aerosol_density = dust
    t.links.new(s.outputs[0], t.nodes["Background"].inputs["Color"])
    t.nodes["Background"].inputs["Strength"].default_value = strength
    sun = bpy.data.lights.new("sun", "SUN")
    sun.angle = math.radians(0.6)
    obj = link(bpy.data.objects.new("sun", sun))
    e, h = math.radians(sun_elevation), math.radians(sun_heading)
    toward = Vector((math.sin(h) * math.cos(e), math.cos(h) * math.cos(e), math.sin(e)))
    obj.rotation_euler = (-toward).to_track_quat("-Z", "Y").to_euler()
    return sun


def camera(location, look, lens, roll=0.0):
    cam = bpy.data.cameras.new("cam")
    cam.lens = lens
    cam.sensor_width = 36
    cam.sensor_fit = "VERTICAL"
    cam.sensor_height = 36
    cam.clip_start = 0.05
    cam.clip_end = 20000
    obj = link(bpy.data.objects.new("cam", cam))
    obj.location = location
    direction = Vector(look) - Vector(location)
    q = direction.to_track_quat("-Z", "Y")
    obj.rotation_euler = (q @ Euler((0, 0, roll)).to_quaternion()).to_euler()
    scene.camera = obj
    return obj


def text(body, size, material, location, rotation=(math.pi / 2, 0, 0), align="CENTER", depth=0.01, font=None):
    curve = bpy.data.curves.new(body, "FONT")
    curve.body = body
    curve.size = size
    curve.align_x = align
    curve.align_y = "CENTER"
    curve.extrude = depth
    if font:
        curve.font = font
    obj = link(bpy.data.objects.new(body, curve))
    obj.location = location
    obj.rotation_euler = rotation
    obj.data.materials.append(material)
    return obj


def box(name, size, location, material, rotation=(0, 0, 0), bevel=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    obj = bm_object(name, bm, material)
    obj.location = location
    obj.rotation_euler = rotation
    if bevel:
        mod = obj.modifiers.new("bevel", "BEVEL")
        mod.width = bevel
        mod.segments = 3
    return obj


def blob(name, radius, material, seed, rough=0.35, squash=1.0, detail=3):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=radius)
    shift = Vector((seed * 3.7, seed * 1.3, seed * 2.1))
    for v in bm.verts:
        n = v.co.normalized()
        lump = noise.noise(n * 2.2 + shift) * 0.8 + noise.noise(n * 5.0 + shift) * 0.35
        v.co = n * radius * (1 + rough * lump)
        v.co.z *= squash
    return bm_object(name, bm, material, smooth=True)


def florida():
    asphalt = textured("asphalt", [(0.3, (38, 38, 40)), (0.6, (58, 57, 58)), (0.8, (70, 68, 66))], (60, 60, 60), rough=0.78, bump=0.15, coords="Generated")
    shoulder = textured("shoulder", [(0.3, (66, 64, 62)), (0.7, (92, 88, 82))], (60, 60, 60), rough=0.85, bump=0.2, coords="Generated")
    paint = plain("paint", srgb(236, 236, 230), rough=0.55)
    yellow = plain("yellow", srgb(240, 190, 40), rough=0.55)
    grass = textured("grass", [(0.25, (70, 86, 34)), (0.5, (104, 112, 48)), (0.7, (150, 140, 78)), (0.85, (120, 120, 60))], (0.9, 0.9, 0.9), rough=0.95, bump=0.4)
    sand = textured("sand", [(0.3, (176, 160, 128)), (0.8, (214, 200, 168))], (400, 400, 400), rough=0.95, coords="Generated")
    water = plain("water", srgb(14, 22, 26), rough=0.04)

    ground = mesh_object("ground", [(-40000, -40000, -0.06), (40000, -40000, -0.06), (40000, 40000, -0.06), (-40000, 40000, -0.06)], [(0, 1, 2, 3)], grass)
    ground.modifiers.new("sub", "SUBSURF").levels = 0

    far = 3500
    mesh_object("road", [(-3.7, -200, 0), (3.7, -200, 0), (3.7, far, 0), (-3.7, far, 0)], [(0, 1, 2, 3)], asphalt)
    mesh_object("shoulder-r", [(3.7, -200, 0), (6.7, -200, 0), (6.7, far, 0), (3.7, far, 0)], [(0, 1, 2, 3)], shoulder)
    mesh_object("shoulder-l", [(-5.0, -200, 0), (-3.7, -200, 0), (-3.7, far, 0), (-5.0, far, 0)], [(0, 1, 2, 3)], shoulder)
    mesh_object("road-2", [(-30, -200, 0), (-17.6, -200, 0), (-17.6, far, 0), (-30, far, 0)], [(0, 1, 2, 3)], asphalt)
    for x0, x1, mat in ((3.55, 3.7, paint), (-3.7, -3.55, yellow), (-17.75, -17.6, yellow), (-30, -29.85, paint)):
        mesh_object("line", [(x0, -200, 0.004), (x1, -200, 0.004), (x1, far, 0.004), (x0, far, 0.004)], [(0, 1, 2, 3)], mat)
    verts, faces = [], []
    for x in (0.0, -23.8):
        y = -200.0
        while y < far:
            k = len(verts)
            verts += [(x - 0.075, y, 0.004), (x + 0.075, y, 0.004), (x + 0.075, y + 3, 0.004), (x - 0.075, y + 3, 0.004)]
            faces.append((k, k + 1, k + 2, k + 3))
            y += 12
    mesh_object("dashes", verts, faces, paint)

    ramp_points = []
    for i in range(61):
        f = i / 60
        y = 160 + f * 520
        x = 8.4 + 120 * f ** 2.2
        ramp_points.append((x, y))
    for i in range(1, 30):
        a = math.radians(-i * 6)
        ramp_points.append((128.4 + 36 * (1 - math.cos(a)), 680 + 36 * math.sin(-a) + i * 2.0))
    strip("ramp", ramp_points, 4.8, 0.002, asphalt)
    strip("ramp-edge", ramp_points, 0.15, 0.006, paint, left=2.25)
    strip("gore", [(4.2, 60), (6.2, 160)], 0.15, 0.006, paint)

    pond = []
    for i in range(48):
        a = i / 48 * math.tau
        r = 55 * (1 + 0.18 * noise.noise(Vector((math.cos(a), math.sin(a), 0.3)) * 2))
        pond.append((80 + math.cos(a) * r * 1.4, 470 + math.sin(a) * r, 0.01))
    mesh_object("pond", pond, [tuple(range(48))], water)
    bank = []
    for i in range(48):
        x, y, _ = pond[i]
        bank.append((80 + (x - 80) * 1.08, 470 + (y - 470) * 1.08, -0.02))
    mesh_object("bank", bank, [tuple(range(48))], sand)

    sign()
    trees()
    poles()


def sign():
    green = plain("sign-green", srgb(0, 100, 60), rough=0.35)
    white = plain("sign-white", srgb(240, 242, 238), rough=0.3, emit=srgb(240, 242, 238), strength=0.08)
    steel = plain("steel", srgb(140, 142, 145), rough=0.4, metal=1.0)
    back = plain("sign-back", srgb(120, 122, 125), rough=0.5, metal=0.8)
    font = bpy.data.fonts.load(opts.font) if os.path.exists(opts.font) else None
    x, y, z = 12.0, 120.0, 4.6
    w, h = 9.0, 4.0
    box("panel", (w, 0.08, h), (x, y, z + h / 2), green)
    box("panel-back", (w + 0.02, 0.02, h + 0.02), (x, y + 0.06, z + h / 2), back)
    for dx, dz, sw, sh in ((0, h / 2 - 0.12, w - 0.24, 0.06), (0, -h / 2 + 0.12, w - 0.24, 0.06), (w / 2 - 0.12, 0, 0.06, h - 0.24), (-w / 2 + 0.12, 0, 0.06, h - 0.24)):
        box("border", (sw, 0.02, sh), (x + dx, y - 0.05, z + h / 2 + dz), white)
    tab_w, tab_h = 3.6, 1.1
    box("tab", (tab_w, 0.08, tab_h), (x + w / 2 - tab_w / 2, y, z + h + tab_h / 2 - 0.02), green)
    for dx, dz, sw, sh in ((0, tab_h / 2 - 0.1, tab_w - 0.2, 0.05), (tab_w / 2 - 0.1, -0.05, 0.05, tab_h - 0.1), (-tab_w / 2 + 0.1, -0.05, 0.05, tab_h - 0.1)):
        box("tab-border", (sw, 0.02, sh), (x + w / 2 - tab_w / 2 + dx, y - 0.05, z + h + tab_h / 2 + dz), white)
    text("EXIT 1", 0.62, white, (x + w / 2 - tab_w / 2, y - 0.06, z + h + tab_h / 2 - 0.04), font=font)
    text("Backroom", 1.25, white, (x, y - 0.06, z + h * 0.62), font=font)
    text("1/2 MILE", 0.62, white, (x, y - 0.06, z + h * 0.22), font=font)
    for dx in (-w / 2 + 1.4, w / 2 - 1.4):
        box("post", (0.22, 0.22, z + h), (x + dx, y + 0.2, (z + h) / 2), steel)
        box("brace", (0.12, 0.12, h - 0.4), (x + dx, y + 0.12, z + h / 2), steel)


def palm_proto(material_trunk, material_leaf):
    bm = bmesh.new()
    height, segments, rings = 9.0, 10, 30
    rings_v = []
    lean = Vector((random.uniform(-0.6, 0.6), random.uniform(-0.6, 0.6), 0))
    for i in range(rings + 1):
        f = i / rings
        r = 0.24 * (1.15 - 0.25 * f) * (1 + 0.04 * math.sin(f * 60))
        centre = lean * f * f + Vector((0, 0, f * height))
        rings_v.append([bm.verts.new(centre + Vector((math.cos(a) * r, math.sin(a) * r, 0))) for a in (k / segments * math.tau for k in range(segments))])
    for a, b in zip(rings_v, rings_v[1:]):
        for k in range(segments):
            bm.faces.new((a[k], a[(k + 1) % segments], b[(k + 1) % segments], b[k]))
    trunk = bm_object("palm-trunk", bm, material_trunk, smooth=True)
    top = lean + Vector((0, 0, height))
    bm = bmesh.new()
    for n in range(26):
        yaw = n * 2.399
        pitch = math.radians(random.uniform(-35, 55))
        length = random.uniform(1.6, 2.2)
        d = Vector((math.cos(yaw) * math.cos(pitch), math.sin(yaw) * math.cos(pitch), math.sin(pitch)))
        stem_end = top + d * 1.0
        side = d.cross(Vector((0, 0, 1))).normalized()
        if side.length < 0.5:
            side = Vector((1, 0, 0))
        up = side.cross(d).normalized()
        centre = bm.verts.new(stem_end)
        leaflets = 22
        for j in range(leaflets):
            g = (j / (leaflets - 1) - 0.5) * math.radians(230)
            ray = (d * math.cos(g) + side * math.sin(g)).normalized()
            tip = stem_end + ray * length - Vector((0, 0, 0.35 * length * (abs(g) + 0.4)))
            mid = stem_end + ray * length * 0.55 + up * (0.05 if j % 2 else -0.05)
            spread = side * 0.07 if abs(g) < 1 else up * 0.07
            a = bm.verts.new(mid - spread)
            b = bm.verts.new(mid + spread)
            t = bm.verts.new(tip)
            bm.faces.new((centre, a, b))
            bm.faces.new((a, t, b))
        s0 = bm.verts.new(top + side * 0.03)
        s1 = bm.verts.new(top - side * 0.03)
        bm.faces.new((s0, s1, centre))
    crown = bm_object("palm-crown", bm, material_leaf)
    return [trunk, crown]


def pine_proto(material_trunk, material_leaf, seed):
    bm = bmesh.new()
    height = random.uniform(13, 18)
    bmesh.ops.create_cone(bm, cap_ends=False, segments=8, radius1=0.2, radius2=0.14, depth=height)
    bmesh.ops.translate(bm, vec=(0, 0, height / 2), verts=bm.verts)
    parts = [bm_object("pine-trunk", bm, material_trunk, smooth=True)]
    for k in range(random.randint(4, 7)):
        clump = blob("pine-clump", random.uniform(0.9, 1.8), material_leaf, seed * 13 + k, rough=0.45, squash=0.5)
        clump.location = (random.uniform(-1.6, 1.6), random.uniform(-1.6, 1.6), height - random.uniform(0, 3.5))
        parts.append(clump)
    return parts


def place(parts, location, yaw, scale):
    for p in parts:
        copy = p.copy()
        copy.hide_render = False
        copy.hide_viewport = False
        link(copy)
        copy.matrix_world = Matrix.Translation(location) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Scale(scale, 4) @ p.matrix_world


def hidden(parts):
    for p in parts:
        p.hide_render = True
        p.hide_viewport = True


def trees():
    bark = textured("bark", [(0.3, (70, 62, 52)), (0.7, (118, 106, 90))], (6, 6, 30), rough=0.9, bump=0.8)
    pine_bark = textured("pine-bark", [(0.3, (60, 44, 36)), (0.7, (98, 76, 60))], (5, 5, 20), rough=0.9, bump=0.9)
    frond = leaf("frond", (62, 84, 40))
    needles = leaf("needles", (34, 54, 28))
    oak = leaf("oak", (40, 58, 30))
    palms = [palm_proto(bark, frond) for _ in range(4)]
    pines = [pine_proto(pine_bark, needles, s) for s in range(4)]
    oaks = []
    for s in range(4):
        group = []
        for k in range(9):
            puff = blob("oak", random.uniform(0.35, 0.6), oak, 40 + s * 10 + k, rough=0.5, squash=0.8, detail=2)
            puff.location = (random.uniform(-0.6, 0.6), random.uniform(-0.6, 0.6), random.uniform(-0.3, 0.35))
            group.append(puff)
        oaks.append(group)
    for group in palms + pines + oaks:
        hidden(group)
    bpy.context.view_layer.update()

    def clear(x, y):
        if -36 < x < 14 and y > -300:
            return False
        for px_, py_ in (((8.4 + 120 * f ** 2.2), 160 + f * 520) for f in (i / 40 for i in range(41))):
            if abs(x - px_) < 14 and abs(y - py_) < 14:
                return False
        if ((x - 80) / 1.4) ** 2 + (y - 470) ** 2 < 68 ** 2:
            return False
        return True

    for _ in range(2600):
        side = random.choice((-1, 1))
        x = side * (18 + random.expovariate(1 / 70)) + (-30 if side < 0 else 0)
        y = random.uniform(-40, 2200)
        if not clear(x, y) or abs(x) > 600:
            continue
        kind = random.random()
        group = random.choice(palms) if kind < 0.35 else random.choice(pines) if kind < 0.75 else random.choice(oaks)
        scale = random.uniform(0.8, 1.25) if group not in oaks else random.uniform(2.5, 5.0)
        place(group, Vector((x, y, -0.06 if group not in oaks else 0.8 * scale)), random.uniform(0, math.tau), scale)
    for _ in range(900):
        side = random.choice((-1, 1))
        x = side * random.uniform(260, 1500)
        y = random.uniform(200, 6000)
        group = random.choice(oaks + pines)
        scale = random.uniform(3.0, 6.0) if group in oaks else random.uniform(0.9, 1.3)
        place(group, Vector((x, y, 1.0 * scale if group in oaks else -0.06)), random.uniform(0, math.tau), scale)
    for _ in range(260):
        x = random.uniform(-3000, 3000)
        y = random.uniform(2200, 7000)
        if abs(x) < 60:
            continue
        group = random.choice(oaks)
        s = random.uniform(8, 16)
        place(group, Vector((x, y, s * 0.5)), random.uniform(0, math.tau), s)


def poles():
    pole = plain("pole", srgb(84, 68, 52), rough=0.9)
    wire = plain("wire", srgb(20, 20, 20), rough=0.6)
    tops = []
    for i in range(30):
        y = -60 + i * 60
        loc = Vector((-44, y, 0))
        box("pole", (0.28, 0.28, 11), loc + Vector((0, 0, 5.5)), pole)
        box("arm", (2.4, 0.14, 0.14), loc + Vector((0, 0, 10.4)), pole)
        tops.append(loc + Vector((0, 0, 10.5)))
    for dx in (-1.0, 1.0):
        for a, b in zip(tops, tops[1:]):
            pts = []
            for k in range(9):
                f = k / 8
                p = a.lerp(b, f) + Vector((dx, 0, -1.2 * 4 * f * (1 - f)))
                pts.append(p)
            curve = bpy.data.curves.new("wire", "CURVE")
            curve.dimensions = "3D"
            curve.bevel_depth = 0.012
            spline = curve.splines.new("POLY")
            spline.points.add(len(pts) - 1)
            for sp, p in zip(spline.points, pts):
                sp.co = (p.x, p.y, p.z, 1)
            obj = link(bpy.data.objects.new("wire", curve))
            obj.data.materials.append(wire)


def car(transform):
    parts = []
    leather = textured("leather", [(0.3, (14, 14, 15)), (0.7, (26, 25, 25))], (240, 240, 240), rough=0.62, bump=0.12)
    suede = plain("suede", srgb(16, 16, 17), rough=0.92)
    paint = plain("car-paint", srgb(6, 6, 7), rough=0.18, coat=1.0)
    trim = plain("trim", srgb(30, 30, 32), rough=0.35, metal=0.6)
    mirror_glass = plain("mirror", srgb(230, 230, 230), rough=0.02, metal=1.0)

    def loft(name, profile, xs, material, subsurf=2):
        bm = bmesh.new()
        rows = [[bm.verts.new((x, y, z)) for y, z in profile] for x in xs]
        n = len(profile)
        for a, b in zip(rows, rows[1:]):
            for k in range(n):
                bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
        bm.faces.new(rows[0])
        bm.faces.new(list(reversed(rows[-1])))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        obj = bm_object(name, bm, material, smooth=True)
        if subsurf:
            obj.modifiers.new("sub", "SUBSURF").levels = subsurf
        parts.append(obj)
        return obj

    dash = [(0.42, 0.50), (0.46, 0.70), (0.56, 0.80), (0.72, 0.85), (1.02, 0.86), (1.14, 0.84), (1.14, 0.55), (0.80, 0.40)]
    loft("dash", dash, [-0.95, -0.5, 0.0, 0.5, 0.95], suede)
    hood = [(1.12, 0.84), (1.6, 0.82), (2.2, 0.76), (2.55, 0.66), (2.55, 0.55), (1.12, 0.55)]
    loft("hood", hood, [-0.92, -0.6, 0.0, 0.6, 0.92], paint)
    loft("header", [(0.30, 1.34), (0.50, 1.31), (0.50, 1.26), (0.30, 1.25)], [-0.78, 0.0, 0.78], suede, subsurf=1)
    loft("roof", [(-1.4, 1.38), (0.32, 1.36), (0.32, 1.32), (-1.4, 1.32)], [-0.8, 0.0, 0.8], suede, subsurf=1)

    def beam(name, a, b, thick, material):
        a, b = Vector(a), Vector(b)
        d = b - a
        obj = box(name, (thick, thick * 1.4, d.length), (a + b) / 2, material, bevel=0.015)
        obj.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
        parts.append(obj)
        return obj

    for side in (-1, 1):
        beam("pillar", (side * 0.74, 1.12, 0.85), (side * 0.66, 0.46, 1.30), 0.07, suede)
        door = [(-0.6, 0.08), (1.0, 0.08), (1.0, 0.86), (0.5, 0.90), (-0.6, 0.90)]
        bm = bmesh.new()
        inner = [bm.verts.new((side * 0.80, y, z)) for y, z in door]
        outer = [bm.verts.new((side * 0.92, y, z)) for y, z in door]
        bm.faces.new(inner)
        bm.faces.new(list(reversed(outer)))
        for k in range(len(door)):
            bm.faces.new((inner[k], inner[(k + 1) % len(door)], outer[(k + 1) % len(door)], outer[k]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        parts.append(bm_object("door", bm, leather))
        housing = blob("mirror-housing", 0.12, paint, 3 + side, rough=0.05, squash=0.7)
        housing.scale = (1.4, 0.8, 1.0)
        housing.location = (side * 1.02, 0.95, 0.96)
        parts.append(housing)
        glass = box("mirror-glass", (0.26, 0.005, 0.14), (side * 1.02, 0.88, 0.96), mirror_glass, bevel=0.02)
        parts.append(glass)
        beam("mirror-arm", (side * 0.88, 1.0, 0.9), (side * 0.98, 0.96, 0.95), 0.03, paint)
    parts.append(box("floor", (1.84, 2.2, 0.05), (0.0, 0.3, 0.08), leather))
    parts.append(box("tunnel", (0.3, 1.6, 0.36), (0.0, 0.2, 0.26), leather, bevel=0.05))
    rear = box("rear-mirror", (0.26, 0.03, 0.07), (0.0, 0.52, 1.18), trim, bevel=0.02)
    parts.append(rear)
    beam("rear-stem", (0, 0.50, 1.30), (0, 0.52, 1.20), 0.02, trim)
    torus = bpy.data.meshes.new("rim")
    bmr = bmesh.new()
    rings, segs = 48, 12
    vs = []
    for i in range(rings):
        a = i / rings * math.tau
        ring = []
        for j in range(segs):
            b = j / segs * math.tau
            r = 0.185 + 0.022 * math.cos(b)
            ring.append(bmr.verts.new((r * math.cos(a), 0.022 * math.sin(b), r * math.sin(a))))
        vs.append(ring)
    for i in range(rings):
        for j in range(segs):
            bmr.faces.new((vs[i][j], vs[i][(j + 1) % segs], vs[(i + 1) % rings][(j + 1) % segs], vs[(i + 1) % rings][j]))
    bmr.to_mesh(torus)
    bmr.free()
    for poly in torus.polygons:
        poly.use_smooth = True
    torus.materials.append(leather)
    rim = link(bpy.data.objects.new("rim", torus))
    rim.location = (-0.38, 0.40, 0.80)
    rim.rotation_euler = (math.radians(-22), 0, 0)
    parts.append(rim)
    glass = bpy.data.materials.new("windshield")
    glass.use_nodes = True
    t = glass.node_tree
    out = t.nodes["Material Output"]
    mix = node(t, "ShaderNodeMixShader")
    fres = node(t, "ShaderNodeFresnel")
    fres.inputs["IOR"].default_value = 1.5
    clear_ = node(t, "ShaderNodeBsdfTransparent")
    gloss = node(t, "ShaderNodeBsdfGlossy")
    gloss.inputs["Roughness"].default_value = 0.02
    t.links.new(fres.outputs[0], mix.inputs[0])
    t.links.new(clear_.outputs[0], mix.inputs[1])
    t.links.new(gloss.outputs[0], mix.inputs[2])
    t.links.new(mix.outputs[0], out.inputs["Surface"])
    parts.append(mesh_object("windshield", [(-0.74, 1.12, 0.855), (0.74, 1.12, 0.855), (0.66, 0.48, 1.29), (-0.66, 0.48, 1.29)], [(0, 1, 2, 3)], glass))
    rig = link(bpy.data.objects.new("car", None))
    for p in parts:
        p.parent = rig
    rig.matrix_world = transform
    return rig


def clouds(top, thickness, density, coverage, scale, extent=4000):
    m = bpy.data.materials.new("cloud")
    m.use_nodes = True
    t = m.node_tree
    out = t.nodes["Material Output"]
    t.nodes.remove(t.nodes["Principled BSDF"])
    vol = node(t, "ShaderNodeVolumePrincipled")
    vol.inputs["Color"].default_value = (1, 1, 1, 1)
    vol.inputs["Anisotropy"].default_value = 0.35
    p = node(t, "ShaderNodeTexCoord").outputs["Object"]
    base = noise_node(t, p, (scale, scale, scale * 2.2), 6, 0.62)
    detail = noise_node(t, p, (scale * 6, scale * 6, scale * 10), 4, 0.7)
    sep = node(t, "ShaderNodeSeparateXYZ")
    t.links.new(node(t, "ShaderNodeTexCoord").outputs["Generated"], sep.inputs[0])
    shape = node(t, "ShaderNodeMath", operation="MULTIPLY_ADD")
    t.links.new(detail, shape.inputs[0])
    shape.inputs[1].default_value = 0.28
    t.links.new(base, shape.inputs[2])
    fall = node(t, "ShaderNodeMath", operation="MULTIPLY")
    fall.inputs[1].default_value = 0.42
    t.links.new(sep.outputs["Z"], fall.inputs[0])
    total = node(t, "ShaderNodeMath", operation="SUBTRACT")
    t.links.new(shape.outputs[0], total.inputs[0])
    t.links.new(fall.outputs[0], total.inputs[1])
    gate = node(t, "ShaderNodeMapRange")
    gate.inputs["From Min"].default_value = 1 - coverage
    gate.inputs["From Max"].default_value = 1 - coverage + 0.12
    gate.inputs["To Max"].default_value = density
    t.links.new(total.outputs[0], gate.inputs["Value"])
    t.links.new(gate.outputs[0], vol.inputs["Density"])
    t.links.new(vol.outputs[0], out.inputs["Volume"])
    obj = box("clouds", (extent, extent, thickness), (0, 0, top - thickness / 2), m)
    return obj


def stars_world(moon_dir):
    world = bpy.data.worlds.new("night")
    scene.world = world
    world.use_nodes = True
    t = world.node_tree
    bg = t.nodes["Background"]
    view = node(t, "ShaderNodeTexCoord").outputs["Generated"]
    sep = node(t, "ShaderNodeSeparateXYZ")
    t.links.new(view, sep.inputs[0])
    up = node(t, "ShaderNodeMapRange")
    up.inputs["From Min"].default_value = -0.1
    up.inputs["From Max"].default_value = 1.0
    t.links.new(sep.outputs["Z"], up.inputs["Value"])
    base = ramp(t, up.outputs[0], [(0.0, (34, 44, 78)), (0.12, (22, 32, 66)), (0.5, (8, 14, 36)), (1.0, (3, 5, 16))])
    vor = node(t, "ShaderNodeTexVoronoi", feature="F1")
    vor.inputs["Scale"].default_value = 420
    vor.inputs["Randomness"].default_value = 1.0
    t.links.new(view, vor.inputs["Vector"])
    sharp = node(t, "ShaderNodeMapRange")
    sharp.inputs["From Min"].default_value = 0.06
    sharp.inputs["From Max"].default_value = 0.0
    t.links.new(vor.outputs["Distance"], sharp.inputs["Value"])
    pick = node(t, "ShaderNodeMath", operation="GREATER_THAN")
    pick.inputs[1].default_value = 0.82
    t.links.new(vor.outputs["Color"], pick.inputs[0])
    star = node(t, "ShaderNodeMath", operation="MULTIPLY")
    t.links.new(sharp.outputs[0], star.inputs[0])
    t.links.new(pick.outputs[0], star.inputs[1])
    bright = node(t, "ShaderNodeMath", operation="MULTIPLY")
    bright.inputs[1].default_value = 6.0
    t.links.new(star.outputs[0], bright.inputs[0])
    add = node(t, "ShaderNodeMixRGB", blend_type="ADD")
    add.inputs[0].default_value = 1
    t.links.new(base, add.inputs[1])
    t.links.new(bright.outputs[0], add.inputs[2])
    t.links.new(add.outputs[0], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 0.6
    moon = bpy.data.lights.new("moon", "SUN")
    moon.energy = 0.35
    moon.color = (0.62, 0.72, 1.0)
    moon.angle = math.radians(0.5)
    obj = link(bpy.data.objects.new("moon", moon))
    obj.rotation_euler = (-Vector(moon_dir).normalized()).to_track_quat("-Z", "Y").to_euler()
    disc = bpy.data.materials.new("moon-disc")
    disc.use_nodes = True
    dt = disc.node_tree
    dt.nodes.remove(dt.nodes["Principled BSDF"])
    em = node(dt, "ShaderNodeEmission")
    em.inputs["Color"].default_value = (0.9, 0.93, 1.0, 1)
    em.inputs["Strength"].default_value = 6.0
    dt.links.new(em.outputs[0], dt.nodes["Material Output"].inputs["Surface"])
    ball = blob("moon-disc", 45, disc, 1, rough=0.0, detail=3)
    ball.location = Vector(moon_dir).normalized() * 9000
    ball.visible_shadow = False


def ladder(base, top, width=0.55, rungs=14):
    base, top = Vector(base), Vector(top)
    axis = (top - base)
    length = axis.length
    up = axis.normalized()
    side = up.cross(Vector((0, 1, 0))).normalized()
    front = side.cross(up).normalized()
    char_at = length - 1.6
    for n, s in enumerate((-1, 1)):
        bm = bmesh.new()
        rings, steps = 120, 10
        loops = []
        for i in range(rings + 1):
            f = i / rings
            c = base + axis * f + side * s * width / 2 + side * s * 0.02 * math.sin(f * 7 + n)
            loop = []
            for k in range(steps):
                a = k / steps * math.tau
                corner = Vector((math.copysign(abs(math.cos(a)) ** 0.4, math.cos(a)) * 0.045, math.copysign(abs(math.sin(a)) ** 0.4, math.sin(a)) * 0.032, 0))
                p = c + side * corner.x + front * corner.y
                out = (side * corner.x + front * corner.y).normalized()
                rough = noise.noise(p * 9.0) * 0.008 + noise.noise(p * 27.0) * 0.004
                chip = max(0.0, noise.noise(p * 3.5 + Vector((n * 5, 3, 1))) - 0.3) * 0.02
                loop.append(p + out * (rough - chip))
            loops.append(loop)
        rows = [[bm.verts.new(p) for p in loop] for loop in loops]
        for a, b in zip(rows, rows[1:]):
            for k in range(steps):
                bm.faces.new((a[k], a[(k + 1) % steps], b[(k + 1) % steps], b[k]))
        bm.faces.new(rows[0])
        bm.faces.new(list(reversed(rows[-1])))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        obj = bm_object("rail", bm, wood("rail%d" % n, 1 + n, char_from=char_at, tint=0.82), smooth=True)
        mesh = obj.data
        frame = Matrix((side, front, up)).transposed().to_4x4()
        frame.translation = base
        inverse = frame.inverted()
        for v in mesh.vertices:
            v.co = inverse @ v.co
        obj.matrix_world = frame
    for r in range(rungs):
        f = (r + 0.6) / (rungs + 0.4)
        c = base + axis * f
        tilt = random.uniform(-0.04, 0.04)
        bm = bmesh.new()
        segs = 10
        loops = []
        for i in range(25):
            g = i / 24 - 0.5
            centre = c + side * g * (width + 0.16) + up * tilt * g
            loop = []
            for k in range(segs):
                a = k / segs * math.tau
                p = centre + up * math.cos(a) * 0.026 + front * math.sin(a) * 0.022
                p += (up * math.cos(a) + front * math.sin(a)) * noise.noise(p * 18.0) * 0.006
                loop.append(p)
            loops.append(loop)
        rows = [[bm.verts.new(p) for p in loop] for loop in loops]
        for a, b in zip(rows, rows[1:]):
            for k in range(segs):
                bm.faces.new((a[k], a[(k + 1) % segs], b[(k + 1) % segs], b[k]))
        bm.faces.new(rows[0])
        bm.faces.new(list(reversed(rows[-1])))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        rung = bm_object("rung", bm, wood("rung%d" % r, 3 + r, tint=1.2), smooth=True)
        local = Matrix.Translation(-c)
        for v in rung.data.vertices:
            v.co = local @ v.co
        rung.location = c


def back_door(hinge, facing, open_angle, light):
    paint = textured("door-paint", [(0.3, (178, 172, 160)), (0.6, (206, 200, 188)), (0.8, (150, 140, 126))], (30, 30, 30), rough=0.55, bump=0.08)
    frame_wood = wood("frame", 21, tint=1.0)
    brass = plain("knob", srgb(196, 160, 90), rough=0.25, metal=1.0)
    glow = bpy.data.materials.new("doorway")
    glow.use_nodes = True
    gt = glow.node_tree
    gt.nodes.remove(gt.nodes["Principled BSDF"])
    em = node(gt, "ShaderNodeEmission")
    em.inputs["Color"].default_value = (1.0, 0.72, 0.42, 1)
    em.inputs["Strength"].default_value = light
    gt.links.new(em.outputs[0], gt.nodes["Material Output"].inputs["Surface"])
    w, h = 0.92, 2.04
    rig = link(bpy.data.objects.new("doorway", None))
    pieces = [
        box("jamb-l", (0.1, 0.16, h + 0.1), (-0.05, 0, h / 2 + 0.05), frame_wood, bevel=0.01),
        box("jamb-r", (0.1, 0.16, h + 0.1), (w + 0.05, 0, h / 2 + 0.05), frame_wood, bevel=0.01),
        box("head", (w + 0.2, 0.16, 0.12), (w / 2, 0, h + 0.06), frame_wood, bevel=0.01),
        box("sill", (w + 0.3, 0.26, 0.06), (w / 2, -0.03, -0.03), frame_wood, bevel=0.01),
    ]
    wall = plain("room-wall", srgb(214, 196, 150), rough=0.85)
    carpet = textured("room-floor", [(0.3, (150, 126, 84)), (0.7, (176, 152, 104))], (80, 80, 80), rough=0.95, bump=0.2)
    depth, span, tall = 4.0, 3.2, 2.7
    away = 1000.0
    room = [
        box("room-floor", (span, depth, 0.05), (w / 2, depth / 2, -0.025), carpet),
        box("room-ceiling", (span, depth, 0.05), (w / 2, depth / 2, tall), wall),
        box("room-back", (span, 0.05, tall), (w / 2, depth, tall / 2), wall),
        box("room-left", (0.05, depth, tall), (w / 2 - span / 2, depth / 2, tall / 2), wall),
        box("room-right", (0.05, depth, tall), (w / 2 + span / 2, depth / 2, tall / 2), wall),
        box("room-front-l", ((span - w) / 2, 0.05, tall), (-(span - w) / 4, -0.03, tall / 2), wall),
        box("room-front-r", ((span - w) / 2, 0.05, tall), (w + (span - w) / 4, -0.03, tall / 2), wall),
        box("room-front-top", (w, 0.05, tall - h), (w / 2, -0.03, h + (tall - h) / 2), wall),
    ]
    for k in range(2):
        room.append(box("room-lamp", (0.6, 1.2, 0.02), (w / 2, 1.2 + k * 2.0, tall - 0.04), glow))
    for r in room:
        r.location.x += away
    pieces += room
    portal = bpy.data.materials.new("doorway-portal")
    portal.use_nodes = True
    pt = portal.node_tree
    pt.nodes.remove(pt.nodes["Principled BSDF"])
    geo = node(pt, "ShaderNodeNewGeometry")
    shift = node(pt, "ShaderNodeVectorMath", operation="ADD")
    shift.inputs[1].default_value = (away, 0, 0)
    pt.links.new(geo.outputs["Position"], shift.inputs[0])
    gate_ = node(pt, "ShaderNodeBsdfRayPortal")
    pt.links.new(shift.outputs[0], gate_.inputs["Position"])
    pt.links.new(geo.outputs["Incoming"], gate_.inputs["Direction"])
    flip = node(pt, "ShaderNodeVectorMath", operation="SCALE")
    flip.inputs["Scale"].default_value = -1
    pt.links.new(geo.outputs["Incoming"], flip.inputs[0])
    pt.links.new(flip.outputs[0], gate_.inputs["Direction"])
    pt.links.new(gate_.outputs[0], pt.nodes["Material Output"].inputs["Surface"])
    pieces.append(box("portal", (w, 0.002, h), (w / 2, 0.0, h / 2), portal))
    for p in pieces:
        p.parent = rig
    leaf_ = link(bpy.data.objects.new("leaf", None))
    leaf_.parent = rig
    slab = box("slab", (w - 0.02, 0.044, h - 0.02), (w / 2 - 0.01, 0, h / 2), paint, bevel=0.004)
    slab.parent = leaf_
    for i, (cx, cz, pw, ph) in enumerate(((0.25, 1.52, 0.3, 0.7), (0.65, 1.52, 0.3, 0.7), (0.25, 0.52, 0.3, 0.8), (0.65, 0.52, 0.3, 0.8))):
        panel = box("panel%d" % i, (pw, 0.012, ph), (cx - 0.01, -0.026, cz), paint, bevel=0.01)
        panel.parent = leaf_
    knob = blob("knob", 0.032, brass, 9, rough=0.0)
    knob.location = (w - 0.1, -0.06, 0.98)
    knob.parent = leaf_
    leaf_.rotation_euler = (0, 0, math.radians(open_angle))
    rig.location = hinge
    rig.rotation_euler = (0, 0, facing)
    spill = bpy.data.lights.new("spill", "AREA")
    spill.shape = "RECTANGLE"
    spill.size = w
    spill.size_y = h
    spill.energy = light * 40 * min(1.0, open_angle / -40 if open_angle < 0 else 0.02)
    spill.color = (1.0, 0.74, 0.46)
    lamp = link(bpy.data.objects.new("spill", spill))
    lamp.parent = rig
    lamp.location = (w / 2, 0.05, h / 2)
    lamp.rotation_euler = (math.radians(-90), 0, 0)
    return rig


def render(name, samples, scale, volumes=False):
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 8
    scene.cycles.volume_bounces = 2 if volumes else 0
    scene.cycles.volume_step_rate = 1.0
    scene.cycles.volume_max_steps = 256
    scene.render.resolution_x = round(1179 * scale)
    scene.render.resolution_y = round(2556 * scale)
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.image_settings.file_format = "PNG"
    os.makedirs(opts.out, exist_ok=True)
    scene.render.filepath = os.path.join(os.path.abspath(opts.out), name + ".png")
    bpy.ops.render.render(write_still=True)
    print("done", name, flush=True)


if opts.shot in ("highway", "exit"):
    florida()
    sun = sky(sun_elevation=1.2, sun_heading=-7, strength=1.0, dust=4.0, air=1.4)
    sun.energy = 3.2
    sun.color = (1.0, 0.72, 0.48)
    if opts.shot == "highway":
        here = Matrix.Translation((1.85, 52, 0))
        car(here)
        camera((2.24, 51.95, 1.02), (4.6, 100, 2.6), lens=30)
    else:
        f = 0.05
        p = Vector((8.4 + 120 * f ** 2.2, 160 + f * 520, 0))
        q = Vector((8.4 + 120 * (f + 0.01) ** 2.2, 160 + (f + 0.01) * 520, 0))
        heading = math.atan2(q.x - p.x, q.y - p.y)
        lift = 30.0
        transform = Matrix.Translation(p + Vector((0, 0, lift))) @ Matrix.Rotation(-heading, 4, "Z") @ Matrix.Rotation(math.radians(-9), 4, "X") @ Matrix.Rotation(math.radians(-5), 4, "Y")
        car(transform)
        eye = transform @ Vector((0.38, -0.05, 1.02))
        look = transform @ Vector((0.6, 10.0, 0.2))
        camera(tuple(eye), tuple(look), lens=26, roll=math.radians(-5))
    render(opts.shot, opts.samples, opts.scale)
else:
    stars_world((-0.6, 1.0, 0.5))
    clouds(top=0.0, thickness=60, density=0.25, coverage=0.55, scale=0.02)
    ladder((0.0, 26.0, -2.0), (0.25, 26.6, 9.4))
    door = back_door((-0.33, 26.6, 9.4), math.radians(0), -18 if opts.shot == "ladder" else -78, 14.0 if opts.shot == "ladder" else 6.0)
    ember = bpy.data.lights.new("ember", "POINT")
    ember.color = (1.0, 0.45, 0.14)
    ember.energy = 60
    ember.shadow_soft_size = 0.3
    link(bpy.data.objects.new("ember", ember)).location = (0.25, 26.2, 8.6)
    if opts.shot == "ladder":
        camera((3.4, 15.5, 1.6), (0.1, 26.4, 6.2), lens=30, roll=math.radians(1.5))
    else:
        camera((0.6, 22.9, 9.9), (0.12, 26.6, 10.4), lens=24)
    render(opts.shot, opts.samples, opts.scale, volumes=True)
