"""GRID's ground cover, painted: python ground.py OUTDIR -> ground_cover.png, 2048x512 RGBA, four 512 px cells left to right:
0 meadow grass, 1 dry seed-head grass, 2 wildflowers in grass, 3 fern. The root is at the bottom edge."""
import sys, math, random
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
OUT = sys.argv[1]; SS = 3; C = 512 * SS
sh = lambda c, k: tuple(int(max(0, min(255, x * k))) for x in c) + (255,)
def blade(d, x, h, lean, w, c, rnd, y0=C):
    pts = []; n = 9
    for i in range(n + 1): t = i / n; pts.append((x + lean * t ** 1.9 * h, y0 - h * (t - .12 * abs(lean) * t ** 3)))
    for i in range(n):
        t = i / n; a, b = pts[i], pts[i + 1]; ww = max(1, w * (1 - t) ** .75); d.line(a + b, fill=sh(c, .50 + .62 * t), width=int(ww) + 1)
        d.line((a[0] + ww * .3, a[1], b[0] + ww * .3, b[1]), fill=sh(c, .62 + .74 * t), width=max(1, int(ww * .4)))
    return pts[-1]
def cell(kind, seed):
    rnd = random.Random(seed); im = Image.new('RGBA', (C, C), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    greens = [(96, 122, 52), (84, 112, 50), (112, 130, 58), (128, 136, 66)]; dry = [(166, 148, 88), (150, 138, 78), (128, 130, 70)]
    if kind == 3:
        for k in range(9):   # fronds arch from one root
            a = (k - 4) / 4 * 1.15 + rnd.uniform(-.1, .1); L = C * rnd.uniform(.66, .86); x, y = C / 2, C; ang = -math.pi / 2 + a * .55; N = 34
            for i in range(N):
                t = i / N; ang += a * .030; nx = x + math.cos(ang) * L / N; ny = y + math.sin(ang) * L / N; d.line((x, y, nx, ny), fill=(92, 96, 46, 255), width=3 * SS)
                if t > .12:
                    ll = L * .20 * math.sin(min(1, (1 - t) * 1.25) * math.pi * .5) + 4
                    for s in (-1, 1):
                        aa = ang + s * 1.15; c = sh((86, 120, 50), (.78 if s < 0 else 1.05) * rnd.uniform(.85, 1.15) * (.7 + .4 * t)); ex, ey = nx + math.cos(aa) * ll, ny + math.sin(aa) * ll
                        px, py = -math.sin(aa) * ll * .13, math.cos(aa) * ll * .13; d.polygon([(nx, ny), (nx + (ex - nx) * .4 + px, ny + (ey - ny) * .4 + py), (ex, ey), (nx + (ex - nx) * .4 - px, ny + (ey - ny) * .4 - py)], fill=c)
                x, y = nx, ny
        return im
    for i in range(170 if kind != 1 else 120):
        x = C * (.5 + rnd.gauss(0, .17)); e = 1 - min(1, abs(x / C - .5) * 1.9); h = C * rnd.uniform(.28, .82 if kind != 2 else .6) * (.45 + .55 * e)
        blade(d, x, h, (x / C - .5) * 1.3 + rnd.uniform(-.28, .28), rnd.uniform(5, 9) * SS, rnd.choice(dry if kind == 1 and rnd.random() < .7 else greens), rnd)
    if kind == 1:
        for i in range(26):
            x = C * (.5 + rnd.gauss(0, .15)); tx, ty = blade(d, x, C * rnd.uniform(.6, .95), (x / C - .5) * .9 + rnd.uniform(-.15, .15), 3 * SS, (176, 156, 98), rnd)
            for q in range(22): a = rnd.uniform(-2.5, -.6); r = rnd.uniform(4, 13) * SS; yy = ty + q * 3.6 * SS; d.line((tx, yy, tx + math.cos(a) * r, yy + math.sin(a) * r), fill=sh((190, 168, 112), rnd.uniform(.7, 1.15)), width=2 * SS)
    if kind == 2:
        for i in range(24):
            x = C * (.5 + rnd.gauss(0, .19)); tx, ty = blade(d, x, C * rnd.uniform(.34, .82), (x / C - .5) * 1.1 + rnd.uniform(-.15, .15), 3 * SS, (92, 118, 54), rnd); r = rnd.uniform(12, 20) * SS
            col, mid = rnd.choice([((240, 240, 232), (228, 186, 58)), ((240, 240, 232), (228, 186, 58)), ((150, 118, 196), (96, 66, 140)), ((236, 196, 66), (190, 130, 36))])
            for p in range(9): a = p / 9 * math.tau; ex, ey = tx + math.cos(a) * r, ty + math.sin(a) * r * .62; d.line((tx, ty, ex, ey), fill=sh(col, .82 + .2 * (math.sin(a) < 0)), width=int(r * .42))
            d.ellipse((tx - r * .3, ty - r * .22, tx + r * .3, ty + r * .22), fill=sh(mid, 1))
    return im
W = Image.new('RGBA', (C * 4, C))
for k in range(4): W.paste(cell(k, 30 + k), (C * k, 0))
W = W.resize((2048, 512), Image.LANCZOS); A = np.array(W).astype(np.float32)
al = A[..., 3:] / 255; acc = Image.fromarray(np.uint8(np.concatenate([A[..., :3] * al, al * 255], 2))); out = A[..., :3].copy(); done = al[..., 0] > .5
for r in (3, 10, 30, 90):
    b = np.array(acc.filter(ImageFilter.GaussianBlur(r))).astype(np.float32); k = b[..., 3:] / 255; c = b[..., :3] / np.maximum(k, 1e-3); m = (~done) & (k[..., 0] > .03); out[m] = c[m]; done |= m
out[~done] = (96, 112, 58)
Image.fromarray(np.uint8(np.clip(np.concatenate([out, A[..., 3:]], 2), 0, 255))).save(f'{OUT}/ground_cover.png', optimize=True)
