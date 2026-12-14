"""Draws the demo's four ground textures (they repeat without seams): python tools/art/make_grounds.py [preview.png]
Made from noise only: nothing here comes from somebody else's pictures."""
import os, sys
import numpy as np
from PIL import Image

N = 512
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'grounds')
yy, xx = np.mgrid[0:N, 0:N]


def noise(rng, low, high, power=1.0, stretch=(1, 1)):
    """Noise that repeats: random waves with low..high waves across the picture"""
    f = np.fft.fft2(rng.standard_normal((N, N)))
    fy, fx = np.meshgrid(np.fft.fftfreq(N) * N * stretch[0], np.fft.fftfreq(N) * N * stretch[1], indexing='ij')
    r = np.hypot(fx, fy)
    r[0, 0] = 1
    f *= np.where((r >= low) & (r <= high), r ** -power, 0)
    v = np.fft.ifft2(f).real
    return v / v.std()


def cells(rng, count):
    """Distance to the nearest and to the second nearest of some points, and which one it is. Repeats"""
    p = rng.random((count, 2)) * N
    best = np.full((N, N), 1e9); second = best.copy(); which = np.zeros((N, N), int)
    for k, (py, px) in enumerate(p):
        dy = np.abs(yy - py); dx = np.abs(xx - px)
        d = np.hypot(np.minimum(dy, N - dy), np.minimum(dx, N - dx))
        near = d < best
        second = np.where(near, best, np.minimum(second, d)); which = np.where(near, k, which); best = np.where(near, d, best)
    return best, second, which


def light(h, k):
    """Light from the top left on a height picture"""
    gx = np.roll(h, -1, 1) - np.roll(h, 1, 1); gy = np.roll(h, -1, 0) - np.roll(h, 1, 0)
    return np.clip(1 - k * (gx + gy), 0.45, 1.6)


def mix(a, b, t):
    t = np.clip(t, 0, 1)[..., None]
    return np.array(a, float) * (1 - t) + np.array(b, float) * t


def save(name, rgb):
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).save(os.path.join(OUT, name + '.png'), optimize=True)


def grass():
    rng = np.random.default_rng(1)
    img = mix((66, 92, 34), (96, 122, 48), noise(rng, 2, 14, 1) * 0.22 + 0.5)
    h = np.zeros((N, N))
    for _ in range(15000):  # blades, the later ones on top
        x, y = rng.random(2) * N
        a = rng.normal(0, 0.9) - np.pi / 2; n = int(rng.integers(7, 18)); bend = rng.normal(0, 0.06)
        tone = rng.random(); c = np.array((52, 80, 26)) * (1 - tone) + np.array((138, 160, 72)) * tone
        if rng.random() < 0.05: c = np.array((165, 155, 92))
        for s in range(n):
            x += np.cos(a); y += np.sin(a); a += bend
            i, j = int(y) % N, int(x) % N
            t = 0.35 + 0.65 * s / n
            img[i, j] = img[i, j] * 0.25 + c * t * 0.75 + 10
    save('spr_tr_grass', img)


def rock():
    rng = np.random.default_rng(2)
    h = noise(rng, 2, 120, 1.5) * 10
    a, b, w = cells(rng, 46)
    crack = np.clip((b - a) / 7, 0, 1)
    plate = rng.random(46)[w]
    layers = np.sin((yy / N * 9 + noise(rng, 1, 6, 1.5) * 0.16) * 2 * np.pi)
    h = h + plate * 14 + crack * 8 + layers * 2.5
    img = mix((92, 86, 80), (142, 134, 122), noise(rng, 2, 60, 1.1) * 0.22 + 0.35 + plate * 0.3)
    img *= light(h, 0.055)[..., None] * (0.62 + 0.38 * crack)[..., None]
    img += noise(rng, 60, 250, 0)[..., None] * 4
    save('spr_tr_rock', img)


def sand():
    rng = np.random.default_rng(3)
    wave = np.sin((yy / N * 16 + noise(rng, 1, 7, 1.4) * 0.35) * 2 * np.pi)
    h = wave * 2.2 + noise(rng, 4, 60, 1) * 1.2
    img = mix((186, 160, 112), (216, 192, 142), noise(rng, 2, 40, 1) * 0.2 + 0.5) * light(h, 0.05)[..., None]
    img += noise(rng, 90, 256, 0)[..., None] * 7
    a, b, w = cells(rng, 260)
    size = rng.random(260)[w] ** 4 * 6
    stone = np.clip(size - a, 0, 1)
    img = img * (1 - stone[..., None]) + (np.array((150, 138, 120)) * (1.15 - a / 14)[..., None]) * stone[..., None]
    save('spr_tr_sand', img)


def snow():
    rng = np.random.default_rng(4)
    h = noise(rng, 2, 26, 1.6) * 7 + noise(rng, 26, 120, 1) * 0.7
    img = mix((206, 218, 234), (244, 248, 253), noise(rng, 2, 20, 1.2) * 0.25 + 0.6) * np.clip(light(h, 0.03), 0.8, 1.06)[..., None]
    img += (rng.random((N, N)) > 0.997)[..., None] * 14
    save('spr_tr_snow', img)


for f in (grass, rock, sand, snow):
    f()
if len(sys.argv) > 1:
    s = Image.new('RGB', (N * 4, N))
    for k, n in enumerate(('grass', 'rock', 'sand', 'snow')):
        s.paste(Image.open(os.path.join(OUT, f'spr_tr_{n}.png')), (k * N, 0))
    s.save(sys.argv[1])
