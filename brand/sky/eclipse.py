import math
import os
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
source = open(os.path.join(HERE, "real.py")).read()
source = source[:source.index("sky_light = environment(")]
source = source.replace("    color = color + disc * np.array([2200.0, 2100.0, 1900.0])\n", "")
__file__ = os.path.join(HERE, "real.py")
exec(source)

flare = lambda a, *unused: a
render(environment(1.0, 0.58, 33), "base", 0, 0, 0)


def load(path):
    im = bpy.data.images.load(path, check_existing=False)
    a = np.empty(S * S * 4, np.float32)
    im.pixels.foreach_get(a)
    return a.reshape(S, S, 4)[::-1].copy()


base = load(os.path.join(OUT, "base.png"))
gray = np.clip((base[..., 1] - 0.03) / 0.94, 0, 1) ** (1 / 0.78)

LUT = np.array([(0, 0, 0), (14, 5, 34), (46, 19, 98), (122, 32, 120), (201, 60, 112), (255, 122, 102), (255, 241, 234)]) / 255
STOPS = (np.arange(7) + 0.5) / 7


def blur_spectrum(sigma, fy, fx):
    return np.exp(-2 * (math.pi * sigma) ** 2 * (fx ** 2 + fy ** 2))


def convolve(light, spectrum):
    padded = np.zeros((2 * S, 2 * S))
    padded[:S, :S] = light
    return np.fft.irfft2(np.fft.rfft2(padded) * spectrum, s=padded.shape)[:S, :S]


def ray_kernel():
    n = 2 * S
    yy, xx = np.mgrid[0:n, 0:n]
    dx = (xx + n // 2) % n - n // 2
    dy = (yy + n // 2) % n - n // 2
    r = np.hypot(dx, dy)
    theta = np.arctan2(dy, dx)
    kernel = np.zeros((n, n))
    for angle, score, run in RAYS:
        if score < 15:
            continue
        delta = np.angle(np.exp(1j * (theta - math.radians(angle))))
        across = np.abs(r * np.sin(delta))
        line = np.where(np.abs(delta) < math.pi / 2, np.exp(-(across / 1.4) ** 2), 0)
        reach = 150 if run >= 200 else max(run, 90)
        kernel += line * score * np.exp(-r / (0.7 * reach)) * smooth(10, 40, r) / (1 + r / 40)
    return np.fft.rfft2(kernel / kernel.sum())


fy = np.fft.fftfreq(2 * S)[:, None]
fx = np.fft.rfftfreq(2 * S)[None, :]
RAY_SPECTRUM = ray_kernel()


def eclipse(name, size, place, bend, corona, rays, spill_on, shade):
    over = 3
    g = (np.arange(S * over) + 0.5) / (S * over / 2) - 1
    x = g[None, :] - SUN[0]
    y = -g[:, None] * np.ones((1, S * over))
    x = x * np.ones((S * over, 1))
    r = np.hypot(x, y)
    theta = np.arctan2(x, y)
    flat_v = y - place
    wrapped_u = theta * place
    wrapped_v = (np.arcsin(np.clip(r, 0, 0.999)) - math.asin(place)) * math.cos(math.asin(place))
    u = x * (1 - bend) + wrapped_u * bend
    v = flat_v * (1 - bend) + wrapped_v * bend
    a, b = 0.5 * size, 0.33 * size
    edge = np.sqrt((u / a) ** 2 + (v / b) ** 2)
    c, s = math.cos(0.9), math.sin(0.9)
    qx, qy = u * c + v * s, u * s - v * c
    inner = np.sqrt((qx / (0.2 * size)) ** 2 + (qy / (0.3 * size)) ** 2)
    body = ((edge <= 1) & (inner > 1)).astype(float)
    hole = (inner <= 1).astype(float)
    away = np.clip(edge - 1, 0, None) * math.sqrt(a * b) * S / 2
    around = np.arctan2(v / b, u / a)
    streaks = 1 + 0.22 * np.sin(around * 13 + 1.3) * np.sin(around * 7) + 0.12 * np.sin(around * 29)
    outer = np.where(edge > 1, 1.25 * np.exp(-away / (6 * corona)) + 0.55 * np.exp(-away / (30 * corona * streaks)) + 0.16 * np.exp(-away / (95 * corona)), 0)
    light = outer + hole * (1.35 - 0.45 * np.clip(inner, 0, 1) ** 3)
    def down(m):
        return m.reshape(S, over, S, over).mean((1, 3))
    light, body = down(light), down(body)
    light = convolve(light, blur_spectrum(0.8, fy, fx))
    body = np.clip(convolve(body, blur_spectrum(0.7, fy, fx)), 0, 1)
    hot = np.clip(light - 0.55, 0, None)
    bloom = (0.22 * convolve(light, blur_spectrum(4, fy, fx)) + 0.16 * convolve(light, blur_spectrum(18, fy, fx)) + 0.16 * convolve(light, blur_spectrum(60, fy, fx)))
    spikes = convolve(hot, RAY_SPECTRUM) * rays
    sky = gray * (1 - shade * body)
    total = np.clip(light, 0, 1)
    spill = np.clip(bloom * (1 - (1 - spill_on) * body) + spikes * (1 - (1 - spill_on) * body), 0, 1)
    value = 1 - (1 - sky) * (1 - total) * (1 - spill)
    yy, xx = np.mgrid[0:S, 0:S] + 0.5
    ux, uy = xx * 1076 / S + 162, yy * 1076 / S + 162
    for px, py, rx, ry, color, amount in SPOTS[1:]:
        q = np.hypot((ux - px) / rx, (uy - py) / ry)
        value = 1 - (1 - value) * (1 - 0.7 * amount * (1 - smooth(0.55, 1.25, q)))
    value = np.clip(value + (np.random.default_rng(4).random((S, S)) - 0.5) * 0.035, 0, 1)
    colored = np.stack([np.interp(value, STOPS, LUT[:, n]) for n in range(3)], -1)
    out = np.dstack([colored, base[..., 3]])
    image = bpy.data.images.new(name, S, S, alpha=True)
    image.pixels.foreach_set(out[::-1].astype(np.float32).ravel())
    image.filepath_raw = os.path.join(OUT, name + ".png")
    image.file_format = "PNG"
    image.save()
    print("done", name, flush=True)


eclipse("e1", 0.38, 0.52, 0.8, 1.0, 3.0, 0.30, 0.96)
eclipse("e2", 0.38, 0.52, 0.8, 1.0, 3.0, 0.20, 0.975)
eclipse("e3", 0.33, 0.52, 0.8, 1.0, 3.0, 0.30, 0.96)
