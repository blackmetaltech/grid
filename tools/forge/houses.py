"""GRID's homes: python houses.py MODELDIR TEXDIR (bpy). Six mountain houses about 10 m wide, front to +Z (glTF), on y = 0.
Surfaces: trim (UVs into house_palette_albedo.png), wall (plaster, metre UVs), wall_wood (boards, metre UVs), roof (metre UVs), window, window_dark.
Also paints house_palette_albedo.png (4 x 4 flat paints) and planks_albedo/normal/rough.jpg."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import *
MD, TD = sys.argv[-2], sys.argv[-1]; kit.MD = MD

# --- a: a one-storey timber cottage, ridge along the road
h = H(1); x0, x1, z0, z1 = -4.5, 4.5, -3.0, 3.2; h.plinth(x0, x1, z0, z1); h.walls(x0, x1, z0, z1, .5, 3.0, 'wall_wood'); h.corner(x0, x1, z0, z1, .5, 3.0); h.roof(x0, x1, z0, z1, 3.0, 2.5, 'x', wall='wall_wood')
f = F(0, z1, 'f'); h.door(f, 0, 'red'); [h.window(f, x, 1.85, 1.15, 1.2, 'red', l, True) for x, l in ((-2.9, True), (2.9, True))]
b = F(0, z0, 'b'); [h.window(b, x, 1.85, 1.1, 1.1, None, l) for x, l in ((-2.6, True), (0, False), (2.6, False))]
for fc, x in (('r', x1), ('l', x0)): g = F(x, 0, fc); h.window(g, -1.2, 1.85, 1.0, 1.1, None, fc == 'r'); h.window(g, 0, 4.0, .8, .8, None, False); 
h.woodpile(F(x1, 0, 'r'), 1.6, 1.8); h.chimney(2.4, -.8, 4.3, 6.1); h.pipe(x0 + .15, z1 + .5, .1, 2.7); write(h, 'house_a')
# --- c: a storey and a half, plaster, with a timber cross gable over the door
h = H(2); x0, x1, z0, z1 = -4.5, 4.5, -3.0, 2.9; h.plinth(x0, x1, z0, z1); h.walls(x0, x1, z0, z1, .5, 3.3, 'wall'); h.roof(x0, x1, z0, z1, 3.3, 3.3, 'x', wall='wall_wood')
w0, w1 = -1.9, 1.9; h.walls(w0, w1, 0, z1 + .55, 2.9, 4.6, 'wall_wood'); h.box((0, 2.95, z1 + .3), (4.0, .16, .7), 'honey'); h.corner(w0, w1, z1 + .55, z1 + .55, 2.9, 4.6); h.roof(w0, w1, -.3, z1 + .55, 4.6, 1.75, 'z', .45, 'wall_wood', False)
f = F(0, z1, 'f'); h.door(f, 0, 'blue', canopy=False); [h.window(f, x, 1.95, 1.2, 1.35, 'blue', True, True) for x in (-3.1, 3.1)]; h.window(F(0, z1 + .55, 'f'), 0, 4.0, 1.5, 1.2, 'blue', True, True, 2)
for q in (-1, 1): h.box((q * 1.75, 1.6, z1 + .42), (.15, 2.6, .15), 'honey')
b = F(0, z0, 'b'); [h.window(b, x, 1.95, 1.1, 1.2, None, l) for x, l in ((-3, False), (0, True), (3, True))]
for fc, x in (('r', x1), ('l', x0)): g = F(x, 0, fc); [h.window(g, xx, 1.95, 1.0, 1.2, 'blue', fc == 'l') for xx in (-1.4, 1.4)]; h.window(g, 0, 4.6, 1.0, 1.0, None, True)
h.chimney(-2.9, -.7, 5.3, 7.5); write(h, 'house_c')
# --- e: a chalet, gable to the road: plaster below, boards and a balcony above
h = H(3); x0, x1, z0, z1 = -4.3, 4.3, -3.2, 2.9; h.plinth(x0, x1, z0, z1); h.walls(x0, x1, z0, z1, .5, 3.1, 'wall'); h.walls(x0 - .12, x1 + .12, z0 - .12, z1 + .12, 3.1, 5.3, 'wall_wood')
for z in (z1 + .12, z0 - .12): h.box((0, 3.1, z), (8.9, .2, .16), 'dark')
for x in (x0 - .12, x1 + .12): h.box((x, 3.1, -.15), (.16, .2, 6.4), 'dark')
h.roof(x0 - .12, x1 + .12, z0 - .12, z1 + .12, 5.3, 2.75, 'z', .85, 'wall_wood'); f = F(0, z1, 'f'); h.door(f, 0, 'green', canopy=False); [h.window(f, x, 1.9, 1.3, 1.3, 'green', True, False) for x in (-2.7, 2.7)]
u = F(0, z1 + .12, 'f'); h.balcony(u, 0, 3.2, 8.4, 1.15); h.window(u, -2.6, 4.45, 1.2, 1.3, 'green', True); h.window(u, 2.6, 4.45, 1.2, 1.3, 'green', False); h.window(u, 0, 4.3, 1.5, 1.9, None, True, False, 2); h.window(u, 0, 6.5, 1.1, .9, None, True)
for q in (-1, 1): h.box((q * 4.0, 1.65, z1 + 1.1), (.18, 3.0, .18), 'honey')
b = F(0, z0, 'b'); [h.window(b, x, 1.9, 1.1, 1.2, None, l) for x, l in ((-2.5, False), (2.5, True))]; [h.window(F(0, z0 - .12, 'b'), x, 4.4, 1.1, 1.2, 'green', l) for x, l in ((-2.5, True), (0, False), (2.5, False))]
for fc, x, q in (('r', x1, 1), ('l', x0, -1)): g = F(x, 0, fc); [h.window(g, xx, 1.9, 1.0, 1.2, 'green', xx > 0) for xx in (-1.6, 1.6)]; [h.window(F(x + q * .12, 0, fc), xx, 4.35, 1.0, 1.1, 'green', xx < 0) for xx in (-1.6, 1.6)]
h.woodpile(F(x1, 0, 'r'), 0, 1.6, 1.0); h.chimney(1.7, -1.4, 6.6, 8.7); write(h, 'house_e')
# --- g: a low long house with a veranda
h = H(4); x0, x1, z0, z1 = -4.6, 4.6, -3.3, 1.7; h.plinth(x0, x1, z0, z1, .4); h.walls(x0, x1, z0, z1, .4, 2.75, 'wall'); h.roof(x0, x1, z0, z1, 2.75, 2.0, 'x', .5, 'wall')
P = [(x0 - .5, 2.3, z1 + 2.15), (x1 + .5, 2.3, z1 + 2.15), (x1 + .5, 2.85, z1 + .2), (x0 - .5, 2.85, z1 + .2)]; h.poly(P, 'roof', [(0, 0), (5.1, 0), (5.1, 1), (0, 1)]); h.poly([(a, b - .1, c) for a, b, c in P[::-1]], 'trim', None, 'dark'); h.box((0, 2.24, z1 + 2.14), (10.2, .15, .08), 'honey')
h.box((0, .28, z1 + .95), (9.0, .16, 1.9), 'wood'); h.box((0, .1, z1 + .95), (9.0, .3, 1.8), 'stone2')
for i in range(6): h.box((-4.4 + i * 1.76, 1.3, z1 + 1.85), (.14, 1.95, .14), 'honey')
for i in range(5):
    if i in (1,): continue
    cx = -4.4 + (i + .5) * 1.76; h.box((cx, 1.15, z1 + 1.85), (1.7, .08, .09), 'honey'); [h.box((cx - .75 + k * .19, .75, z1 + 1.85), (.05, .8, .05), 'honey', skip='td') for k in range(9)]
f = F(0, z1, 'f'); h.door(f, -1.76, 'green', False, 0, .4); [h.window(f, x, 1.6, w, 1.2, 'green', l) for x, w, l in ((-3.6, .9, True), (.6, 1.2, True), (3.1, 1.2, False))]
b = F(0, z0, 'b'); [h.window(b, x, 1.6, 1.1, 1.0, None, l) for x, l in ((-3, True), (0, False), (3, True))]
for fc, x in (('r', x1), ('l', x0)): h.window(F(x, -.8, fc), 0, 1.6, 1.1, 1.1, 'green', fc == 'l')
h.chimney(3.0, -1.4, 3.7, 5.0, .7); write(h, 'house_g')
# --- k: a tall narrow town house, stone corners, two floors and an attic
h = H(5); x0, x1, z0, z1 = -3.9, 3.9, -4.2, 4.1; h.plinth(x0, x1, z0, z1, .7); h.walls(x0, x1, z0, z1, .6, 6.4, 'wall'); h.roof(x0, x1, z0, z1, 6.4, 3.4, 'z', .6, 'wall_wood')
for x in (x0, x1):
    for z in (z0, z1):
        for i in range(14): h.box((x, .9 + i * .41, z), (.62 if i % 2 else .42, .38, .42 if i % 2 else .62), ('stone', 'stone3', 'stone2')[i % 3], skip='td')
for z, q in ((z1, 1), (z0, -1)): h.box((0, 3.55, z + q * .05), (7.7, .16, .14), 'stone3'); h.box((0, 6.42, z + q * .05), (7.9, .2, .2), 'honey')
f = F(0, z1, 'f'); h.door(f, 1.76, 'red'); [h.window(f, x, 2.1, 1.15, 1.45, 'red', True, True) for x in (-2.1,)]; h.window(f, 0, 2.1, .8, 1.45, None, True); [h.window(f, x, 4.95, 1.05, 1.45, 'red', l, l) for x, l in ((-2.4, True), (0, False), (2.4, True))]; h.window(f, 0, 7.7, 1.2, 1.2, None, True, False, 2)
b = F(0, z0, 'b'); [h.window(b, x, y, 1.0, 1.35, None, l) for x, y, l in ((-2.3, 2.1, True), (2.3, 2.1, False), (-2.3, 4.95, False), (0, 4.95, True), (2.3, 4.95, True), (0, 7.6, False))]
for fc, x in (('r', x1), ('l', x0)): g = F(x, 0, fc); [h.window(g, xx, y, 1.0, 1.4, 'red', l) for xx, y, l in ((-2.3, 2.1, True), (0, 2.1, False), (2.3, 2.1, True), (-2.3, 4.95, True), (0, 4.95, True), (2.3, 4.95, False))]
h.chimney(1.9, -1.8, 7.6, 10.4, .9); write(h, 'house_k')
# --- t: an L: the house, a lower wing and a barn door
h = H(6); x0, x1, z0, z1 = -4.4, 1.3, -4.3, 3.0; h.plinth(x0, x1, z0, z1); h.walls(x0, x1, z0, z1, .5, 3.1, 'wall'); h.walls(x0 - .1, x1 + .1, z0 - .1, z1 + .1, 3.1, 4.7, 'wall_wood'); h.roof(x0 - .1, x1 + .1, z0 - .1, z1 + .1, 4.7, 2.7, 'z', .65, 'wall_wood')
h.box((-1.55, 3.1, z1 + .1), (5.95, .18, .16), 'dark'); f = F(-1.55, z1, 'f'); h.door(f, 1.55, 'green'); h.window(f, -1.2, 1.9, 1.5, 1.35, 'green', True, True, 2); [h.window(F(-1.55, z1 + .1, 'f'), x, 4.3, 1.0, 1.1, 'green', l) for x, l in ((-1.3, True), (1.3, False))]; h.window(F(-1.55, z1 + .1, 'f'), 0, 5.9, .9, .8, None, True)
a0, a1, c0, c1 = 1.3, 4.5, -3.8, 1.2; h.plinth(a0, a1, c0, c1); h.walls(a0, a1, c0, c1, .5, 2.7, 'wall_wood'); h.roof(a0 - .4, a1, c0, c1, 2.7, 1.9, 'x', .45, 'wall_wood', False); g = F(2.95, c1, 'f'); h.box((0, 1.45, .05), (2.3, 2.1, .08), 'wood', g, skip='b')
for q in (-.58, .58):
    for i in range(6): h.box((q - .46 + i * .185, 1.45, .10), (.17, 2.0, .03), 'honey' if i % 2 else 'wood', g, skip='b')
    h.box((q, 1.0, .13), (1.05, .12, .04), 'dark', g, skip='b'); h.box((q, 1.95, .13), (1.05, .12, .04), 'dark', g, skip='b')
b = F(-1.55, z0, 'b'); [h.window(b, x, 1.9, 1.0, 1.2, None, l) for x, l in ((-1.4, True), (1.4, False))]; g = F(x0, 0, 'l'); [h.window(g, x, 1.9, 1.1, 1.25, 'green', l) for x, l in ((-2.4, True), (0, False), (1.9, True))]
h.woodpile(F(a1, -1.3, 'r'), 0, 3.4, 1.4); h.chimney(-2.7, -2.4, 5.6, 7.9); write(h, 'house_t')

# --- paints and boards
im = np.zeros((512, 512, 3), np.float32); rng = np.random.default_rng(1)
for k, n in enumerate(NAMES):
    x, y = k % 4 * 128, k // 4 * 128; g = Image.fromarray(np.uint8(rng.random((16, 32)) * 255)).resize((128, 128), Image.BICUBIC); im[y:y + 128, x:x + 128] = np.array(PAL[n]) * (.90 + .20 * (np.array(g, np.float32)[..., None] / 255))
Image.fromarray(np.uint8(np.clip(im, 0, 255))).save(f'{TD}/house_palette_albedo.png')
N = 1024; B = 10; bw = N / B; xx = np.arange(N); al = np.zeros((N, N), np.float32); ht = np.zeros((N, N), np.float32); yy = np.arange(N)[:, None]
grain = np.array(Image.fromarray(np.uint8(rng.random((24, N)) * 255)).resize((N, N), Image.BICUBIC), np.float32) / 255; g2 = np.array(Image.fromarray(np.uint8(rng.random((8, N // 4)) * 255)).resize((N, N), Image.BICUBIC), np.float32) / 255
for b in range(B):
    m = (xx >= b * bw) & (xx < (b + 1) * bw); u = (xx[m] - b * bw) / bw; edge = np.minimum(u, 1 - u); tone = rng.uniform(.80, 1.10); gr = np.roll(grain, rng.integers(N), 0)[:, m] * .6 + np.roll(g2, rng.integers(N), 0)[:, m] * .4
    al[:, m] = tone * (.72 + .42 * gr) * np.clip(edge * 34, .25, 1); ht[:, m] = np.clip(edge * 26, 0, 1) * .9 + gr * .12 + (np.abs(u - .5) < -1)
    for _ in range(3):
        kx, ky = b * bw + rng.uniform(.25, .75) * bw, rng.uniform(0, N); d = np.hypot((xx[None, :] - kx), (yy - ky) * .6); al *= 1 - .45 * np.exp(-(d / 6) ** 2) + .10 * np.sin(d * .7) * np.exp(-(d / 22) ** 2)
c = al[..., None] * np.array([168, 128, 92], np.float32); Image.fromarray(np.uint8(np.clip(c, 0, 255))).save(f'{TD}/planks_albedo.jpg', quality=88)
gx = (np.roll(ht, -1, 1) - np.roll(ht, 1, 1)) * 2.2; gy = (np.roll(ht, -1, 0) - np.roll(ht, 1, 0)) * 2.2; n = np.dstack([-gx, gy, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True); Image.fromarray(np.uint8((n * .5 + .5) * 255)).save(f'{TD}/planks_normal.jpg', quality=90)
Image.fromarray(np.uint8(np.clip(215 - al * 30, 0, 255))).save(f'{TD}/planks_rough.jpg', quality=85)
