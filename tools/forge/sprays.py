"""Leaf sheets for GRID's trees, painted needle by needle (no photo, no licence): python sprays.py OUTDIR
pine_spray.png   1024x1024 RGBA, two conifer boughs side by side (u 0..0.5, 0.5..1), the stem runs from v=1 (base) to v=0 (tip)
birch_spray.png  1024x1024 RGBA, two leafy boughs the same way
"""
import sys, math, random
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
OUT = sys.argv[1]; SS = 3

def shade(c, k): return tuple(int(max(0, min(255, x * k))) for x in c)

def needle_twig(d, x, y, a, L, rnd, base, light, w):
    """a twig with needles both sides, tip finer"""
    n = int(L / (3.3 * SS)); px, py = x, y; bend = rnd.uniform(-.25, .25)
    ex = x; ey = y
    for i in range(n):
        t = i / n; aa = a + bend * t; ex = px + math.cos(aa) * L / n; ey = py + math.sin(aa) * L / n
        d.line((px, py, ex, ey), fill=(74, 58, 42, 255), width=max(1, int(w * (1 - t * .6))))
        nl = (21 + 9 * math.sin(t * math.pi)) * SS * rnd.uniform(.75, 1.15) * (1 - .35 * t)
        for s in (-1, 1):
            for _ in range(2):
                na = aa + s * rnd.uniform(.45, 1.05)
                k = light * rnd.uniform(.72, 1.25) * (1.12 if s < 0 else .92)
                c = shade(base, k)
                if rnd.random() < .05: c = shade((122, 104, 58), light)   # a dry needle
                d.line((ex, ey, ex + math.cos(na) * nl, ey + math.sin(na) * nl), fill=c + (255,), width=max(1, int(1.15 * SS)))
        px, py = ex, ey

def pine(seed, W, H, open_=0.0):   # open_: 0 = a dense spruce bough, 1 = a feathery cedar bough with sky between the twigs
    rnd = random.Random(seed); im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    greens = [(62, 84, 58), (70, 92, 60), (56, 80, 62)]
    for layer, light in ((0, .52), (1, .78), (2, 1.06), (3, 1.28)):   # dark underneath, lit on top
        n = int((25 - layer * 2) * (1 - .45 * open_))
        for i in range(n):
            t = (i + rnd.random()) / n
            y = H * (0.985 - .93 * t); x = W / 2 + math.sin(t * 5 + seed) * W * .018
            env = math.sin(min(1, (t + .10) * 1.25) * math.pi * .5) * (1 - t) ** .62   # widest near the base third, a pointed tip
            for s in (-1, 1):
                L = W * (.60 + .06 * open_) * env * rnd.uniform(.62, 1.05) * (1 - .1 * layer) + 14 * SS
                a = -math.pi / 2 + s * (rnd.uniform(.85, 1.12) - .35 * t)
                needle_twig(d, x, y, a, L, rnd, rnd.choice(greens), light, 3 * SS)
                for q in (.35, .62):   # side twigs
                    if L > 60 * SS and rnd.random() < .8:
                        sx = x + math.cos(a) * L * q; sy = y + math.sin(a) * L * q
                        needle_twig(d, sx, sy, a + rnd.choice((-1, 1)) * rnd.uniform(.5, .8), L * .42, rnd, rnd.choice(greens), light, 2 * SS)
        px, py = W / 2, H
        for i in range(60):
            t = i / 60; nx = W / 2 + math.sin(t * 5 + seed) * W * .018; ny = H * (1 - .95 * t)
            if layer < 3: d.line((px, py, nx, ny), fill=(78, 60, 44, 255), width=max(2, int((9 - 7 * t) * SS)))
            px, py = nx, ny
    return im

def leaf(d, x, y, a, s, c, rnd):
    """a small pointed oval with a lit half and a midrib"""
    ca, sa = math.cos(a), math.sin(a); f = rnd.uniform(.5, 1)   # foreshortened
    prof = [(0, 0), (.22, .30), (.5, .36), (.78, .2), (1, 0)]
    up = [(p, q * f) for p, q in prof]; dn = [(p, -q * f) for p, q in prof]
    pt = lambda p, q: (x + (p * ca - q * sa) * s, y + (p * sa + q * ca) * s)
    d.polygon([pt(*u) for u in up] + [pt(*u) for u in reversed(dn)], fill=shade(c, 1.07) + (255,))
    d.polygon([pt(*u) for u in dn], fill=shade(c, .84) + (255,))
    d.line((pt(0, 0) + pt(.95, 0)), fill=shade(c, 1.28) + (255,), width=max(1, SS // 2))

def birch(seed, W, H, cols):
    rnd = random.Random(seed); im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    twigs = []
    def grow(x, y, a, L, w, depth):
        n = max(3, int(L / (16 * SS))); px, py = x, y
        for i in range(n):
            t = i / n; a += rnd.uniform(-.16, .16); nx = px + math.cos(a) * L / n; ny = py + math.sin(a) * L / n
            twigs.append((px, py, nx, ny, w * (1 - .6 * t), a))
            if depth and i and rnd.random() < .85: grow(nx, ny, a + rnd.choice((-1, 1)) * rnd.uniform(.5, .95), min(W * .52, L * rnd.uniform(.24, .4)) * (1 - .45 * t), w * .55, depth - 1)
            px, py = nx, ny
    grow(W / 2, H, -math.pi / 2, H * .88, 7 * SS, 2)
    for light, p in ((.6, .62), (.84, .7), (1.04, .6), (1.24, .34)):
        for (x0, y0, x1, y1, w, a) in twigs:
            if light < .9: d.line((x0, y0, x1, y1), fill=(88, 72, 58, 255), width=max(1, int(w)))
            if y0 > H * .9: continue
            for _ in range(int(p) + (rnd.random() < p % 1)):
                t = rnd.random(); s = rnd.uniform(17, 29) * SS
                lx = x0 + (x1 - x0) * t + rnd.uniform(-9, 9) * SS
                if lx < s or lx > W - s: continue
                leaf(d, lx, y0 + (y1 - y0) * t + rnd.uniform(-9, 9) * SS, a + rnd.uniform(-1.5, 1.5), s, shade(rnd.choice(cols), light * rnd.uniform(.86, 1.14)), rnd)
    return im

def sheet(name, a, b):
    W = a.size[0]; im = Image.new('RGBA', (W * 2, a.size[1])); im.paste(a, (0, 0)); im.paste(b, (W, 0))
    im = im.resize((1024, 1024), Image.LANCZOS); A = np.array(im).astype(np.float32)
    al = A[..., 3:] / 255
    # bleed colour under the clear parts so mips keep their green
    rgb = A[..., :3] * al; w = al.copy()
    acc = Image.fromarray(np.uint8(np.clip(np.concatenate([rgb, w * 255], 2), 0, 255)))
    out = A[..., :3].copy(); done = al[..., 0] > .5
    for r in (4, 12, 40, 120):
        bl = np.array(acc.filter(ImageFilter.GaussianBlur(r))).astype(np.float32); k = bl[..., 3:] / 255
        c = bl[..., :3] / np.maximum(k, 1e-3); m = (~done) & (k[..., 0] > .03); out[m] = c[m]; done |= m
    out[~done] = out[done].mean(0)
    A = np.concatenate([out, A[..., 3:]], 2); Image.fromarray(np.uint8(np.clip(A, 0, 255))).save(f'{OUT}/{name}', optimize=True)

W, H = 512 * SS, 1024 * SS
sheet('tree_pine_spray.png', pine(3, W, H), pine(8, W, H, 1.0))
sheet('tree_birch_spray.png', birch(5, W, H, [(92, 116, 48), (104, 126, 52), (80, 106, 46)]), birch(11, W, H, [(104, 120, 48), (134, 134, 50), (92, 112, 46)]))

def frond(seed, W, H, dry=0.0):   # a coconut frond: a stout rib, leaflets in two ranks, long in the middle, torn and drooping at the ends
    rnd = random.Random(seed); im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im); n = 92
    for light in (.62, 1.0):
        for i in range(n):
            t = i / n; y = H * (.97 - .93 * t); L = W * .50 * math.sin(min(1, .16 + t * 1.5) * math.pi * .5) * (1 - t ** 5) ** .5 * rnd.uniform(.82, 1.0)
            if t < .10: continue
            for s in (-1, 1):
                if rnd.random() < .05: continue
                a = -math.pi / 2 + s * (1.18 - .55 * t + rnd.uniform(-.08, .08)); c = (98, 122, 44) if rnd.random() > dry + .06 else (150, 124, 62); c = shade(c, light * rnd.uniform(.8, 1.15) * (1.1 if s < 0 else .88)); w = 6.4 * SS * rnd.uniform(.8, 1.1)
                x0 = W / 2; x1 = x0 + math.cos(a) * L; y1 = y + math.sin(a) * L + abs(L) * .16; mx, my = (x0 + x1) / 2, (y + y1) / 2 - L * .05; nx, ny = -math.sin(a) * w / 2, math.cos(a) * w / 2
                d.polygon([(x0, y), (mx + nx, my + ny), (x1, y1), (mx - nx, my - ny)], fill=c + (255,)); d.line((x0, y, mx, my, x1, y1), fill=shade(c, 1.22) + (255,), width=max(1, SS // 2))
    d.line((W / 2, H, W / 2, H * .05), fill=(150, 146, 84, 255), width=6 * SS); return im
sheet('palm_frond.png', frond(2, W, H), frond(6, W, H, .3))
