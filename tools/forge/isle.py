"""GRID's island: python isle.py ASSETDIR (bpy). trees/palm_lod0|1.glb, props/fishing_boat.glb, props/battery_hut.glb, props/lighthouse.glb"""
import sys, os, math, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
AD = sys.argv[-1]; os.makedirs(AD + '/props', exist_ok=True)
import kit; from kit import *
from mathutils import Vector
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'trees.py')).read(); T = {'__name__': 't'}; exec(src[:src.index('def conifer')], T); exec('import bpy\n' + src[src.index('def write'):src.index('for lod in (0, 1):')], T); T['OUT'] = AD + '/trees'
def palm(lod):
    rnd = random.Random(5); m = T['M'](); H = 8.6; ax = lambda t: Vector((1.7 * t * t, .25 * math.sin(t * 3), H * t))
    n = 16 if lod == 0 else 5; pts = [ax(i / n) for i in range(n + 1)]; pts[0].z = -.5
    rad = [.27 * (1 - .52 * (i / n) ** .6) * (1.06 if i % 2 else .96) for i in range(n + 1)]; T['tube'](m, pts, rad, 9 if lod == 0 else 5, lambda p: .9, .8)
    top = ax(1); N = 19 if lod == 0 else 11
    for i in range(N):
        a = i * 2.39996; q = i / N; pit = 1.15 - 1.75 * q + rnd.uniform(-.1, .1); L = rnd.uniform(3.5, 4.3) * (1 - .15 * (q > .85))
        T['bough'](m, top + Vector((math.cos(a), math.sin(a), 0)) * .12, a, pit, L, 1.75, 1.5 + .4 * q, .98 - .35 * q, 1 if q > .82 else 0, 6 if lod == 0 else 3, rnd.uniform(-.25, .25), top - Vector((0, 0, 1.6)), fold=.35)
    if lod == 0:
        for i in range(8):
            a = i * .8; c = top + Vector((math.cos(a) * .32, math.sin(a) * .32, -.28 - .1 * (i % 2))); T['tube'](m, [c + Vector((0, 0, .17)), c + Vector((0, 0, .06)), c - Vector((0, 0, .1)), c - Vector((0, 0, .2))], [.03, .15, .14, .02], 7, lambda p: .7)
    return m
for l in (0, 1): T['write'](palm(l), f'palm_lod{l}', 'Leaves_Palm')

# --- an open fishing boat, clinker-built, bow to +X, 6 m; y = 0 is the keel
h = H(9); N = 18; planks = 6; cols = ['white', 'white', 'blue', 'white', 'white', 'red']
def sec(t):   # half beam, sheer height, keel height at t 0 (stern) .. 1 (bow)
    return 1.05 * (1 - max(0, (t - .45) / .55) ** 2.2) ** .8 * (.80 + .2 * min(1, t * 4)), .78 + .55 * max(0, t - .4) ** 2 * 2.2 + .10 * (1 - t) ** 3, .10 * (1 - t) ** 2 + .55 * max(0, t - .72) ** 2 * 6
def hp(t, s, side, off=0):   # s 0 keel .. 1 gunwale
    b, sh, kl = sec(t); a = s ** .62; y = kl + (sh - kl) * s ** 1.25; return (-3 + 6 * t + .25 * s * max(0, t - .8) * 5, y, side * (b * math.sin(a * math.pi / 2) + off))
for side in (-1, 1):
    for p in range(planks):
        for i in range(N):
            t0, t1 = i / N, (i + 1) / N; s0, s1 = p / planks, (p + 1) / planks; o0, o1 = .035, 0
            q = [hp(t0, s0, side, o0), hp(t1, s0, side, o0), hp(t1, s1, side, o1), hp(t0, s1, side, o1)]; q = q if side > 0 else q[::-1]; h.poly(q, 'trim', None, cols[p] if p else 'red')
            r = [hp(t0, s0, side, -.05), hp(t0, s1, side, -.05), hp(t1, s1, side, -.05), hp(t1, s0, side, -.05)]; h.poly(r if side > 0 else r[::-1], 'trim', None, 'wood')
    for i in range(N): a, b = hp(i / N, 1, side), hp((i + 1) / N, 1, side); h.box(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + .02, (a[2] + b[2]) / 2), (6.3 / N + .02, .07, .13), 'honey')
for p in range(planks):   # the transom
    a, b = hp(0, p / planks, 1), hp(0, (p + 1) / planks, 1); q = [(a[0], a[1], -a[2]), (a[0], a[1], a[2]), (b[0], b[1], b[2]), (b[0], b[1], -b[2])]; h.poly(q, 'trim', None, 'blue'); h.poly(q[::-1], 'trim', None, 'blue')
for i in range(9): h.box((-2.6 + i * .5, .28, 0), (.44, .04, 1.15 - .05 * max(0, i - 5) ** 1.6), 'wood')
for x, w in ((-2.0, 1.75), (-.5, 2.0), (1.0, 1.75)): h.box((x, .60, 0), (.30, .05, w), 'honey'); h.box((x, .45, 0), (.06, .28, .06), 'wood')
h.box((-3.12, .75, 0), (.34, .5, .3), 'iron'); h.box((-3.1, 1.08, 0), (.42, .26, .36), 'red'); h.box((-3.16, .2, 0), (.1, .8, .1), 'iron')
for q in (-1, 1): h.box((.3, .72, q * .45), (3.4, .05, .05), 'honey'); h.box((2.15, .74, q * .45 - q * .02), (.55, .03, .16), 'honey')
h.box((-1.3, .45, .3), (.55, .3, .42), 'yellow' if 'yellow' in PAL else 'bloomw'); h.box((1.75, .5, 0), (.5, .22, .5), 'leaf'); write(h, 'fishing_boat', AD + '/props')

# --- the battery hut: a boarded shed on a stone footing, solar panels on its roof, the battery cabinet and the porch post outside
h = H(10); x0, x1, z0, z1 = -2.1, 2.1, -1.5, 1.5; h.plinth(x0, x1, z0, z1, .35); h.walls(x0, x1, z0, z1, .3, 2.35, 'wall_wood'); h.corner(x0, x1, z0, z1, .3, 2.35, 'white')
rise = .95; P = [(x0 - .35, 2.32, z1 + .45), (x1 + .35, 2.32, z1 + .45), (x1 + .35, 2.32 + rise, z0 - .3), (x0 - .35, 2.32 + rise, z0 - .3)]   # a single pitch, sloping to the front
up = lambda p, d: (p[0], p[1] + d, p[2]); h.poly([up(p, .1) for p in P], 'roof', [(0, 0), (2.4, 0), (2.4, 2), (0, 2)]); h.poly(P[::-1], 'trim', None, 'dark')
for a, b in ((0, 1), (1, 2), (2, 3), (3, 0)): h.poly([P[a], P[b], up(P[b], .1), up(P[a], .1)], 'trim', None, 'honey')
h.poly([(x0, 2.35, z0), (x1, 2.35, z0), (x1, 3.2, z0), (x0, 3.2, z0)][::-1], 'wall_wood', [(0, 0), (2, 0), (2, .4), (0, .4)])
for x, s in ((x1, 1), (x0, -1)): q = [(x, 2.35, z1), (x, 2.35, z0), (x, 3.2, z0)]; h.poly(q if s > 0 else q[::-1], 'wall_wood', [(0, 0), (1.5, 0), (1.5, .4)])
sl = math.atan2(rise, z1 - z0 + .75); cs, sn = math.cos(sl), math.sin(sl)
def rp(x, v, d): return (x, 2.32 + .1 + v * sn + d * cs, z1 + .45 - v * cs + d * sn)   # a point on the roof: v metres up the slope, d above it
def slab(xa, xb, va, vb, d0, d1, mat, col):
    A = [rp(xa, va, d1), rp(xb, va, d1), rp(xb, vb, d1), rp(xa, vb, d1)]; B = [rp(xa, va, d0), rp(xb, va, d0), rp(xb, vb, d0), rp(xa, vb, d0)]; h.poly(A, mat, None, col)
    for i in range(4): j = (i + 1) % 4; h.poly([B[i], B[j], A[j], A[i]], 'trim', None, 'zinc')
for i in range(4):
    xa = -2.2 + i * 1.12; slab(xa, xa + 1.04, .45, 2.5, .12, .17, 'trim', 'zinc')
    for c in range(4):
        for r in range(7): slab(xa + .05 + c * .24, xa + .05 + c * .24 + .22, .5 + r * .285, .5 + r * .285 + .265, .17, .175, 'window_dark', None)
f = F(0, z1, 'f'); h.door(f, -.8, 'green', False, 1, .3); h.window(f, .95, 1.5, .9, .8, None, True)
g = F(x1, 0, 'r'); h.box((0, 1.05, .3), (1.5, 1.5, .55), 'zinc', g, skip='b')
for q in (-.37, .37): h.box((q, 1.05, .59), (.68, 1.36, .03), 'white', g, skip='b'); h.box((q + .24, 1.05, .62), (.04, .22, .04), 'iron', g)
for i in range(5): h.box((-.37, .55 + i * .07, .61), (.45, .025, .02), 'iron', g, skip='b')
h.box((.95, 1.35, 1.95), (.1, 2.7, .1), 'honey'); h.box((.95, 2.72, 1.72), (.08, .08, .55), 'honey'); h.box((.95, 2.87, 1.9), (.5, .05, .5), 'zinc'); write(h, 'battery_hut', AD + '/props')

# --- the lighthouse: a tapering tower in white and red bands, gallery, lantern; 18 m
h = H(11); S = 32
def ring(y0, r0, y1, r1, col, mat='trim', n=S):
    for i in range(n):
        a, b = i / n * math.tau, (i + 1) / n * math.tau; h.poly([(math.sin(a) * r0, y0, math.cos(a) * r0), (math.sin(b) * r0, y0, math.cos(b) * r0), (math.sin(b) * r1, y1, math.cos(b) * r1), (math.sin(a) * r1, y1, math.cos(a) * r1)], mat, None, col)
def disc(y, r, col, up=1, n=S): P = [(math.sin(i / n * math.tau) * r, y, math.cos(i / n * math.tau) * r) for i in range(n)]; h.poly(P if up > 0 else P[::-1], 'trim', None, col)
R = lambda y: 2.35 - 1.0 * (y / 14.2) ** .8
ring(-.6, 3.1, .7, 3.0, 'stone'); disc(.7, 3.0, 'stone3')
bands = [(.7, 3.6, 'white'), (3.6, 6.3, 'red'), (6.3, 9.0, 'white'), (9.0, 11.6, 'red'), (11.6, 14.2, 'white')]
for a, b, c in bands: ring(a, R(a), (a + b) / 2, R((a + b) / 2), c); ring((a + b) / 2, R((a + b) / 2), b, R(b), c)
ring(14.0, 1.4, 14.35, 2.15, 'white'); ring(14.35, 2.15, 14.5, 2.15, 'iron'); disc(14.5, 2.15, 'iron')
for i in range(16): a = i / 16 * math.tau; h.box((math.sin(a) * 2.05, 15.0, math.cos(a) * 2.05), (.05, 1.0, .05), 'iron')
for y in (15.0, 15.5): ring(y, 2.08, y + .05, 2.08, 'iron'); ring(y + .05, 2.02, y, 2.02, 'iron')
ring(14.5, 1.15, 15.3, 1.15, 'white'); ring(17.4, 1.45, 18.5, .12, 'red'); ring(17.3, 1.2, 17.4, 1.45, 'iron'); ring(18.5, .12, 18.9, .16, 'iron')
for i in range(8): a = i / 8 * math.tau; h.box((math.sin(a) * 1.13, 16.35, math.cos(a) * 1.13), (.07, 2.1, .07), 'iron')
f = F(0, R(1) - .02, 'f'); h.door(f, 0, 'green', False, 1, .7)
for y, fc in ((5.0, 'f'), (7.8, 'r'), (10.3, 'f'), (12.6, 'l')):
    r = R(y); P = {'f': (0, r + .03), 'r': (r + .03, 0), 'l': (-r - .03, 0)}[fc]; h.window(F(P[0], P[1], fc), 0, y, .55, .9, None, True)
write(h, 'lighthouse', AD + '/props')
