"""Units, towers and scenery of Wall Protocol 1.5, made from art/defense_atlas.png (no new paintings).

* every atlas sprite is exported at twice its size in the game (GML draws it at scale .5, see wp_spr), so it stays
  sharp when the window is larger than 1366x768;
* enemies get an eight-frame walk cycle: the two painted poses, bent by a small mesh warp (legs, lean, bob) - the poses
  are never cross-faded, so there are no ghost limbs;
* new enemies (shieldbearer, chanter, wraith) and the storm obelisk are recoloured / recomposed atlas parts;
* towers have five frames: levels 1-3 and the two specialisations;
* spr_cobble: shaded paving stones for the road.

    python tools/build_unit_art.py [--sheet out.png]      deterministic, idempotent; needs numpy, scipy, Pillow
"""
from pathlib import Path
import colorsys, math, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import map_coordinates, gaussian_filter
sys.path.insert(0, str(Path(__file__).resolve().parent))
from gm_sprite import ROOT, write_sprite, register
from concurrent.futures import ThreadPoolExecutor

ATLAS = Image.open(ROOT / 'art/defense_atlas.png').convert('RGBA')
# sprite: size in the game, atlas rectangles
STATIC = {
    'spr_core': (144, (804, 4, 1001, 273)), 'spr_portal': (144, (1035, 1, 1267, 276)), 'spr_pad': (76, (1297, 89, 1535, 275)),
    'spr_tree': (136, (1062, 270, 1275, 531)), 'spr_rocks': (100, (1290, 301, 1534, 532)), 'spr_brazier': (72, (1081, 537, 1253, 779)),
    'spr_wall': (120, (1300, 540, 1534, 780)), 'spr_arrow': (28, (273, 793, 507, 1003)), 'spr_orb': (32, (536, 786, 751, 1017)),
    'spr_shard': (28, (799, 784, 989, 1017)), 'spr_aether': (64, (1062, 790, 1247, 1018)), 'spr_grave': (64, (1300, 794, 1518, 1023)),
}
TOWERS = {'spr_archer': (14, 27, 245, 274), 'spr_rune': (281, 6, 498, 273), 'spr_frost': (542, 4, 722, 275)}
WALKERS = {
    'spr_skeleton': (58, (13, 294, 224, 530), (16, 544, 223, 777)), 'spr_brute': (76, (253, 283, 515, 531), (250, 539, 516, 781)),
    'spr_runner': (58, (535, 297, 747, 532), (535, 546, 748, 779)), 'spr_boss': (106, (768, 272, 1048, 533), (749, 533, 1019, 783)),
}


def fit(im, size, canvas=None):
    """Scale the picture to the same size the game always used (x2) and centre it."""
    size *= 2; canvas = canvas or size
    k = min((size - 8) / im.width, (size - 8) / im.height)
    im = im.convert('RGBa').resize((round(im.width * k), round(im.height * k)), Image.Resampling.LANCZOS).convert('RGBA')
    out = Image.new('RGBA', (canvas, canvas)); out.paste(im, ((canvas - im.width) // 2, (canvas - im.height) // 2))
    return out


def recolour(im, hue=None, sat=1.0, val=1.0, only=None, shift=None):
    """HSV edit. only=(h0, h1, min_sat) limits it to a hue range (0..1)."""
    a = np.asarray(im).astype(float); rgb = a[..., :3] / 255
    mx = rgb.max(-1); mn = rgb.min(-1); d = mx - mn + 1e-9
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) / 6
    s = np.where(mx > 0, d / (mx + 1e-9), 0); v = mx
    m = np.ones_like(h) if only is None else (((h >= only[0]) & (h <= only[1]) if only[0] <= only[1] else ((h >= only[0]) | (h <= only[1]))) & (s >= only[2])).astype(float)
    if only is not None: m = np.clip(gaussian_filter(m, 1.0), 0, 1)
    h2 = h if hue is None else np.full_like(h, hue)
    if shift is not None: h2 = (h + shift) % 1
    s2 = np.clip(s * sat, 0, 1); v2 = np.clip(v * val, 0, 1)
    i = np.floor(h2 * 6).astype(int) % 6; f = h2 * 6 - np.floor(h2 * 6)
    p, q, t = v2 * (1 - s2), v2 * (1 - f * s2), v2 * (1 - (1 - f) * s2)
    out = np.stack([np.choose(i, [v2, q, p, p, t, v2]), np.choose(i, [t, v2, v2, q, p, p]), np.choose(i, [p, p, t, v2, v2, q])], -1)
    a[..., :3] = (rgb * (1 - m[..., None]) + out * m[..., None]) * 255
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')


def warp(im, fn):
    """fn(x, y) -> source coordinates; premultiplied, so edges stay clean."""
    a = np.asarray(im).astype(float) / 255; a[..., :3] *= a[..., 3:]
    y, x = np.mgrid[0:im.height, 0:im.width].astype(float); sx, sy = fn(x, y)
    out = np.stack([map_coordinates(a[..., c], [sy, sx], order=1, mode='constant') for c in range(4)], -1)
    out[..., :3] /= np.maximum(out[..., 3:], 1e-6)
    return Image.fromarray(np.round(np.clip(out, 0, 1) * 255).astype(np.uint8), 'RGBA')


def walk(poses, stride=.055, lift=.05, lean=.03, bob=.018):
    """Eight frames: pose A bent one way, then pose B bent the other way; the bend is zero where the poses change."""
    out = []
    for i in range(8):
        im = poses[i // 4]; x0, y0, x1, y1 = im.getbbox(); H = y1 - y0; cx = (x0 + x1) / 2; hip = y0 + H * .60
        s = math.sin(2 * math.pi * (i + .5) / 8)

        def fn(x, y):
            t = np.clip((y - hip) / (y1 - hip), 0, 1); side = np.tanh((x - cx) / (H * .10)); up = np.clip((hip - y) / (hip - y0), 0, 1)
            dx = stride * H * s * t * side + lean * H * s * up
            dy = -lift * H * np.maximum(0, s * side) * t - bob * H * abs(s) * (1 - t)
            return x - dx, y - dy
        out.append(warp(im, fn))
    return out


def paste(base, part, cx, cy, w, alpha=1.0, angle=0):
    k = w / part.width; p = part.convert('RGBa').resize((max(1, round(w)), max(1, round(part.height * k))), Image.Resampling.LANCZOS).convert('RGBA')
    if angle: p = p.rotate(angle, Image.Resampling.BICUBIC, expand=True)
    if alpha < 1: p.putalpha(p.getchannel('A').point(lambda v: round(v * alpha)))
    layer = Image.new('RGBA', base.size); layer.paste(p, (round(cx - p.width / 2), round(cy - p.height / 2)))
    return Image.alpha_composite(base, layer)


def glow_behind(im, colour, radius=5, power=.9):
    a = np.asarray(im.getchannel('A')).astype(float) / 255; g = gaussian_filter(a, radius) * power
    layer = np.zeros(a.shape + (4,), np.uint8); layer[..., :3] = colour; layer[..., 3] = np.round(np.clip(g, 0, 1) * 255)
    return Image.alpha_composite(Image.fromarray(layer, 'RGBA'), im)


SHARD = ATLAS.crop((799, 784, 989, 1017)); EMBLEM = ATLAS.crop((17, 779, 237, 1016)); ORB = ATLAS.crop((536, 786, 751, 1017))
SHIELD = ATLAS.crop((150, 368, 206, 460))


def shield_part():
    s = ATLAS.crop((146, 364, 210, 466)); im = Image.new('L', (s.width * 4, s.height * 4), 0)
    ImageDraw.Draw(im).ellipse((36, 28, s.width * 4 - 36, s.height * 4 - 28), fill=255)
    s.putalpha(Image.fromarray(np.minimum(np.asarray(im.resize(s.size, Image.Resampling.LANCZOS)), np.asarray(s.getchannel('A')))))
    return s.crop(s.getbbox())


def crystals(im, hue, big=False):
    """A pair of small crystals on the plinth, tinted to the tower's element."""
    s = recolour(SHARD, hue=hue, sat=1.0, val=1.05); s = s.crop(s.getbbox()).rotate(24, Image.Resampling.BICUBIC, expand=True); s = s.crop(s.getbbox())
    w, h = im.size; k = .105 if not big else .135
    for side in (-1, 1):
        part = s if side < 0 else s.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        im = paste(im, part, w / 2 + side * w * .345, h * .69, w * k)
    return im


def tower_frames(base, hue, spec_hues):
    """Levels 1-3: plain, crest, crest and crystals. Specialisations: large crystals and a recoloured element."""
    w, h = base.size
    crest = lambda im, k: paste(im, EMBLEM, w / 2, h * .80, w * k)
    l1 = base
    l2 = crest(recolour(base, sat=1.12, val=1.06), .17)
    l3 = crystals(crest(recolour(base, sat=1.2, val=1.12), .21), hue)
    out = [l1, l2, l3]
    for sh, rng in spec_hues:
        im = recolour(l3, hue=sh, sat=1.05, val=1.08, only=rng) if rng else l3
        im = crystals(crest(im, .23), sh, True)
        out.append(glow_behind(im, tuple(round(c * 255) for c in colorsys.hsv_to_rgb(sh, .75, 1)), 5, .55))
    return out


def ghost_tail(im):
    """Wraith: the legs dissolve into a wavering tail."""
    a = np.asarray(im).astype(float); x0, y0, x1, y1 = im.getbbox(); y, x = np.mgrid[0:im.height, 0:im.width]
    t = np.clip((y - (y0 + (y1 - y0) * .52)) / ((y1 - y0) * .46), 0, 1)
    a[..., 3] *= (1 - t) ** 1.2 * .92 + .0
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


def cobbles(n=6, S=48):
    """Shaded grey paving stones; GML tints them with the colours of the map."""
    out = []
    for i in range(n):
        r = np.random.default_rng(1500 + i); y, x = np.mgrid[0:S, 0:S].astype(float); u = (x - S / 2 + .5) / (S / 2); v = (y - S / 2 + .5) / (S / 2)
        ang = np.arctan2(v, u); p = 3.4; rad = (np.abs(u / (.84 + .06 * r.random())) ** p + np.abs(v / (.76 + .1 * r.random())) ** p) ** (1 / p)
        for k in range(2, 6): rad += .035 * r.random() * np.cos(k * ang + r.random() * 6.28)
        alpha = np.clip((1 - rad) * S * .28, 0, 1); height = np.clip((1 - rad) * 3.2, 0, 1) ** .6
        noise = gaussian_filter(r.standard_normal((S, S)), 1.4); noise /= np.abs(noise).max()
        height = height + noise * .16; gy, gx = np.gradient(gaussian_filter(height, .8))
        light = np.clip(.74 - gx * 1.5 - gy * 2.2 + noise * .07, .25, 1.15)
        img = np.zeros((S, S, 4), np.uint8); img[..., :3] = np.clip(light * 215, 0, 255)[..., None]; img[..., 3] = np.round(alpha * 255)
        out.append(Image.fromarray(img, 'RGBA'))
    return out


def build():
    sprites = {}
    for name, (size, box) in STATIC.items(): sprites[name] = [fit(ATLAS.crop(box), size)]
    for name, (size, a, b) in WALKERS.items():
        canvas = round(size * 2 * 1.16 / 2) * 2
        sprites[name] = walk([fit(ATLAS.crop(a), size, canvas), fit(ATLAS.crop(b), size, canvas)], **({'stride': .035, 'lift': .03, 'lean': .02} if name in ('spr_boss', 'spr_brute') else {}))
    # --- new enemies
    sk = [fit(ATLAS.crop(b), 64, 150) for b in WALKERS['spr_skeleton'][1:]]; shield = recolour(shield_part(), hue=.10, sat=.9, val=1.18)
    bearers = []
    for im in sk:
        im = recolour(im, sat=.8, val=.92); x0, y0, x1, y1 = im.getbbox()
        bearers.append(paste(im, shield, x0 + (x1 - x0) * .70, y0 + (y1 - y0) * .56, (x1 - x0) * .50))
    sprites['spr_shieldbearer'] = walk(bearers)
    rn = [ATLAS.crop(b) for b in WALKERS['spr_runner'][1:]]
    chant = [recolour(recolour(fit(im, 62, 150), val=1.25, sat=1.1), hue=.33, sat=1.15, val=1.15, only=(.40, .60, .22)) for im in rn]
    green = recolour(ORB, hue=.36, sat=.95, val=1.1); green = green.crop(green.getbbox())
    chant = [glow_behind(paste(im, green, im.getbbox()[0] + 12, im.getbbox()[1] + 34, 34), (70, 220, 120), 6, .35) for im in chant]
    sprites['spr_chanter'] = walk(chant, stride=.03, lift=.02, lean=.045)
    wr = [glow_behind(ghost_tail(recolour(fit(im, 64, 150), hue=.62, sat=.55, val=1.9)), (130, 160, 255), 5, .5) for im in rn]
    sprites['spr_wraith'] = walk(wr, stride=.09, lift=0, lean=.05, bob=.03)
    # --- towers
    purple = (.68, .90, .25); cyan = (.45, .66, .22)
    base = {n: fit(ATLAS.crop(b), 96) for n, b in TOWERS.items()}
    sprites['spr_archer'] = tower_frames(base['spr_archer'], .12, [(.02, None), (.33, None)])
    sprites['spr_rune'] = tower_frames(base['spr_rune'], .77, [(.045, purple), (.92, purple)])
    sprites['spr_frost'] = tower_frames(base['spr_frost'], .55, [(.63, cyan), (.49, cyan)])
    storm = recolour(base['spr_rune'], hue=.145, sat=.95, val=1.25, only=purple)
    sprites['spr_storm'] = tower_frames(storm, .145, [(.115, None), (.56, (.09, .20, .25))])
    sprites['spr_cobble'] = cobbles()
    return sprites


if __name__ == '__main__':
    sprites = build()
    if '--sheet' in sys.argv:
        rows = [n for n in sprites if len(sprites[n]) > 1]; cell = 200
        sheet = Image.new('RGBA', (cell * 8, cell * len(rows)), (52, 60, 58, 255))
        for r, n in enumerate(rows):
            for c, f in enumerate(sprites[n]):
                f = f if f.width <= cell else f.resize((cell, cell)); sheet.alpha_composite(f, (c * cell + (cell - f.width) // 2, r * cell + (cell - f.height) // 2))
        sheet.save(sys.argv[sys.argv.index('--sheet') + 1])
    if '--dry' not in sys.argv:
        with ThreadPoolExecutor(6) as pool: list(pool.map(lambda kv: write_sprite(*kv), sprites.items()))
        register(list(sprites)); print('wrote', len(sprites), 'sprites')
