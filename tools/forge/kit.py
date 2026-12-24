"""The box-by-box builder behind GRID's houses, huts and boats: walls, stone footings, windows with shutters, doors, gable roofs, balconies, chimneys."""
import bpy, sys, math, random
import numpy as np
from PIL import Image, ImageFilter
MD = '.'
MATS = ['trim', 'wall', 'wall_wood', 'roof', 'window', 'window_dark']
PAL = dict(white=(226, 222, 210), dark=(74, 54, 40), wood=(122, 88, 60), stone=(138, 134, 126), stone2=(112, 110, 106), red=(140, 44, 34), green=(52, 88, 66), blue=(54, 86, 118),
           zinc=(118, 124, 128), iron=(38, 40, 43), clay=(150, 84, 58), stone3=(158, 150, 136), leaf=(66, 98, 44), bloom=(196, 48, 58), bloomw=(232, 226, 220), honey=(158, 112, 66))
NAMES = list(PAL)

class H:
    def __init__(s, seed): s.v = []; s.uv = []; s.f = []; s.m = []; s.r = random.Random(seed)
    def poly(s, pts, mat, uvs=None, col=None):
        b = len(s.v); s.v += [tuple(p) for p in pts]
        if mat == 'trim':
            k = NAMES.index(col); cx, cy = (k % 4 + .5) / 4, (k // 4 + .5) / 4; j = s.r.uniform(-.07, .07); uvs = [(cx + j + (i % 2) * .02, 1 - cy + s.r.uniform(-.01, .01)) for i in range(len(pts))]
        s.uv += uvs or [(0, 0)] * len(pts)
        for i in range(1, len(pts) - 1): s.f.append((b, b + i, b + i + 1)); s.m.append(MATS.index(mat))
    def box(s, c, z, col, fr=None, mat='trim', skip=''):
        """centre, size; fr = (origin, ux, uz) puts it in a face's frame"""
        hx, hy, hz = z[0] / 2, z[1] / 2, z[2] / 2; q = lambda a, b, d: s.xf((c[0] + a * hx, c[1] + b * hy, c[2] + d * hz), fr)
        F = {'f': [(-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)], 'b': [(1, -1, -1), (-1, -1, -1), (-1, 1, -1), (1, 1, -1)], 'r': [(1, -1, 1), (1, -1, -1), (1, 1, -1), (1, 1, 1)],
             'l': [(-1, -1, -1), (-1, -1, 1), (-1, 1, 1), (-1, 1, -1)], 't': [(-1, 1, 1), (1, 1, 1), (1, 1, -1), (-1, 1, -1)], 'd': [(-1, -1, -1), (1, -1, -1), (1, -1, 1), (-1, -1, 1)]}
        for k, f in F.items():
            if k not in skip:
                P = [q(*p) for p in f]; s.poly(P, mat, None if mat == 'trim' else s.muv(P, k), col)
    @staticmethod
    def xf(p, fr):
        if fr is None: return p
        o, ux, uz = fr; return (o[0] + ux[0] * p[0] + uz[0] * p[2], o[1] + p[1], o[2] + ux[1] * p[0] + uz[1] * p[2])
    @staticmethod
    def muv(P, k): return [((p[2] if k in 'rl' else p[0]) * .5, (p[2] if k in 'td' else p[1]) * .5) for p in P]
    # ---- parts
    def walls(s, x0, x1, z0, z1, y0, y1, mat):
        for a, b in (((x0, z1), (x1, z1)), ((x1, z1), (x1, z0)), ((x1, z0), (x0, z0)), ((x0, z0), (x0, z1))):
            L = math.dist(a, b); s.poly([(a[0], y0, a[1]), (b[0], y0, b[1]), (b[0], y1, b[1]), (a[0], y1, a[1])], mat, [(0, y0 * .5), (L * .5, y0 * .5), (L * .5, y1 * .5), (0, y1 * .5)])
    def plinth(s, x0, x1, z0, z1, h=.55):
        for a, b, n in (((x0, z1), (x1, z1), (0, 1)), ((x1, z1), (x1, z0), (1, 0)), ((x1, z0), (x0, z0), (0, -1)), ((x0, z0), (x0, z1), (-1, 0))):
            L = math.dist(a, b); u = ((b[0] - a[0]) / L, (b[1] - a[1]) / L); y = -.25
            while y < h - .05:
                hh = s.r.uniform(.24, .34); hh = min(hh, h - y) if h - y - hh > .12 else h - y; x = 0
                while x < L - .01:
                    w = s.r.uniform(.45, 1.0); w = L - x if L - x - w < .3 else w
                    s.box((x + w / 2, y + hh / 2, 0), (w - .035, hh - .03, .16 + s.r.uniform(0, .07)), s.r.choice(['stone', 'stone2', 'stone3', 'stone']), ((a[0], 0, a[1]), u, n), skip='b' + 'd'); x += w
                y += hh
    def window(s, fr, x, y, w, h, shut='green', lit=True, box=False, mul=1):
        s.box((x, y, .03), (w, h, .04), None, fr, 'window' if lit else 'window_dark', skip='brltd')
        t = .09
        for bx in (((x, y + h / 2 + t / 2, .07), (w + 2 * t, t, .14)), ((x - w / 2 - t / 2, y, .07), (t, h, .14)), ((x + w / 2 + t / 2, y, .07), (t, h, .14))): s.box(bx[0], bx[1], 'white', fr, skip='b')
        s.box((x, y - h / 2 - .05, .11), (w + .34, .09, .24), 'stone3', fr, skip='b')
        for i in range(1, mul + 1): s.box((x - w / 2 + w * i / (mul + 1), y, .06), (.05, h, .05), 'white', fr, skip='btd')
        s.box((x, y + h * .12, .06), (w, .05, .05), 'white', fr, skip='blr')
        if shut:
            for q in (-1, 1):
                sx = x + q * (w / 2 + t + w * .26); s.box((sx, y, .05), (w * .48, h + .06, .06), shut, fr, skip='b')
                for yy in (-.3, 0, .3): s.box((sx, y + yy * h, .095), (w * .42, .07, .035), shut, fr, skip='b')
        if box:
            s.box((x, y - h / 2 - .20, .24), (w + .2, .2, .22), 'dark', fr, skip='b')
            for i in range(int(w / .16)): s.box((x - w / 2 + .1 + i * .16, y - h / 2 - .04 + s.r.uniform(-.03, .05), .25 + s.r.uniform(-.05, .05)), (.17, s.r.uniform(.12, .22), .18), s.r.choice(['leaf', 'leaf', 'bloom', 'bloomw', 'bloom']), fr, skip='bd')
    def door(s, fr, x, col, canopy=True, steps=2, y=.5):
        s.box((x, y + 1.05, .04), (1.0, 2.1, .08), col, fr, skip='b')
        for yy, hh in ((.45, .55), (1.12, .5), (1.72, .42)):
            for q in (-.23, .23): s.box((x + q, y + yy, .09), (.34, hh, .03), col, fr, skip='b')
        s.box((x + .4, y + 1.0, .13), (.05, .14, .06), 'iron', fr)
        for q in (-1, 1): s.box((x + q * .57, y + 1.08, .08), (.14, 2.2, .16), 'white', fr, skip='b')
        s.box((x, y + 2.24, .08), (1.28, .16, .16), 'white', fr, skip='b')
        for i in range(steps + 1): s.box((x, y - .11 - i * .2 - .09, .45 + i * .34), (1.7 + i * .25, .2, .9 + (0 if i else .1)), 'stone3' if i % 2 else 'stone', fr, skip='bd')
        if canopy:
            for q in (-1, 1):
                s.box((x + q * .95, y + 1.25, .95), (.11, 2.5, .11), 'honey', fr); s.box((x + q * .95, y + 2.5, .5), (.1, .12, 1.0), 'honey', fr)
            s.gable(fr, x, y + 2.55, 2.5, 1.35, .75, .0)
    def gable(s, fr, x, y, w, d, rise, z0, ridge='dark'):
        """a small roof whose ridge runs out of the face"""
        for q in (-1, 1):
            a = (x + q * w / 2, y, z0); b = (x, y + rise, z0); n = math.hypot(w / 2, rise); P = [(a[0], a[1], z0), (a[0], a[1], z0 + d), (b[0], b[1], z0 + d), (b[0], b[1], z0)]
            P = P if q > 0 else P[::-1]; uv = [(0, 0), (d * .5, 0), (d * .5, n * .5), (0, n * .5)]; uv = uv if q > 0 else uv[::-1]
            s.poly([s.xf(p, fr) for p in P], 'roof', uv); Q = [(p[0], p[1] - .1, p[2]) for p in P[::-1]]; s.poly([s.xf(p, fr) for p in Q], 'trim', None, 'dark')
            m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - .06); s.slope((a[0], a[1]), (b[0], b[1]), z0 + d, .16, .06, 'honey', fr)
        s.box((x, y + rise + .02, z0 + d / 2), (.2, .09, d + .06), ridge, fr)
    def slope(s, a, b, z, h, t, col, fr):
        """a board along the sloping line a-b (x, y) at depth z"""
        P = [(a[0], a[1] - h, z), (b[0], b[1] - h, z), (b[0], b[1] + .03, z), (a[0], a[1] + .03, z)]; flip = b[0] < a[0]
        F = P[::-1] if flip else P; s.poly([s.xf((p[0], p[1], p[2] + t), fr) for p in F], 'trim', None, col); s.poly([s.xf(p, fr) for p in F[::-1]], 'trim', None, col)
        s.poly([s.xf(p, fr) for p in ([(a[0], a[1] - h, z), (a[0], a[1] - h, z + t), (b[0], b[1] - h, z + t), (b[0], b[1] - h, z)] if not flip else [(b[0], b[1] - h, z), (b[0], b[1] - h, z + t), (a[0], a[1] - h, z + t), (a[0], a[1] - h, z)])], 'trim', None, col)
    def roof(s, x0, x1, z0, z1, y, rise, axis='x', ov=.6, wall='wall', gutter=True):
        """a gable roof over the rectangle; axis = the ridge's direction. Slab, bargeboards, rafter tails, gutters, ridge tiles, the gable walls."""
        if axis == 'x': o = ((x0 + x1) / 2, y, (z0 + z1) / 2); L, D = x1 - x0, z1 - z0; fr = (o, (0, -1), (1, 0))   # local x across the slope, local z along the ridge
        else: o = ((x0 + x1) / 2, y, (z0 + z1) / 2); L, D = z1 - z0, x1 - x0; fr = (o, (1, 0), (0, 1))
        sl = rise / (D / 2); half = D / 2 + ov; ye = -ov * sl; T = .2; ln = math.hypot(half, rise - ye); l2 = L / 2 + ov
        for q in (-1, 1):
            P = [(q * half, ye + T, -l2), (q * half, ye + T, l2), (0, rise + T, l2), (0, rise + T, -l2)]; uv = [(0, 0), (l2, 0), (l2, ln * .5), (0, ln * .5)]
            if q < 0: P = P[::-1]; uv = uv[::-1]
            s.poly([s.xf(p, fr) for p in P], 'roof', uv); s.poly([s.xf((p[0], p[1] - T, p[2]), fr) for p in P[::-1]], 'trim', None, 'dark')
            e = [(q * half, ye, -l2), (q * half, ye, l2), (q * half, ye + T, l2), (q * half, ye + T, -l2)]; s.poly([s.xf(p, fr) for p in (e if q > 0 else e[::-1])], 'trim', None, 'dark')
            for zz in (-l2 - .05, l2 - .01): s.slope((q * half, ye + T), (0, rise + T), zz, .30, .06, 'honey', fr)
            if gutter: s.box((q * (half + .07), ye + .08, 0), (.14, .11, L + 2 * ov - .1), 'zinc', fr)   # the gutter
            n = int(L / .85)
            for i in range(n + 1): zz = -L / 2 + L * i / n; s.box((q * (half - ov * .45), ye + ov * .45 * sl - .1, zz), (ov * .9, .13, .09), 'dark', fr, skip='t')
        n = int(2 * l2 / .42)
        for i in range(n): s.box((0, rise + T + .02, -l2 + (i + .5) * 2 * l2 / n), (.3, .1, 2 * l2 / n - .02), 'clay' if i % 3 else 'dark', fr, skip='d')
        for q in (-1, 1):
            P = [(-D / 2, 0, q * L / 2), (D / 2, 0, q * L / 2), (0, rise, q * L / 2)]; P = P if q > 0 else [P[1], P[0], P[2]]; s.poly([s.xf(p, fr) for p in P], wall, [((p[0]) * .5, (y + p[1]) * .5) for p in P])
        return fr
    def pipe(s, x, z, y0, y1): s.box((x, (y0 + y1) / 2, z), (.09, y1 - y0, .09), 'zinc', skip='td')
    def chimney(s, x, z, y0, y1, w=.8):
        y = y0
        while y < y1:
            h = .24
            for q, r in ((-1, -1), (1, -1), (-1, 1), (1, 1)): s.box((x + q * w * .25, y + h / 2, z + r * w * .22), (w * .5 - .015 + s.r.uniform(0, .03), h - .02, w * .44 + s.r.uniform(0, .03)), s.r.choice(['stone', 'stone2', 'stone3']), skip='d')
            y += h
        s.box((x, y + .06, z), (w + .22, .12, w + .1), 'stone3'); s.box((x, y + .3, z), (.3, .36, .3), 'clay'); s.box((x, y + .5, z), (.4, .06, .4), 'iron')
    def corner(s, x0, x1, z0, z1, y0, y1, col='honey'):
        for x in (x0, x1):
            for z in (z0, z1): s.box((x, (y0 + y1) / 2, z), (.2, y1 - y0, .2), col, skip='td')
    def balcony(s, fr, x, y, w, d, col='honey'):
        s.box((x, y, d / 2), (w, .12, d), 'dark', fr, skip='b')
        n = int(w / 1.4)
        for i in range(n + 1): xx = x - w / 2 + .1 + (w - .2) * i / n; s.box((xx, y - .22, d * .42), (.12, .16, d * .84), col, fr, skip='b')
        s.box((x, y + .98, d - .06), (w, .09, .12), col, fr); s.box((x, y + .16, d - .06), (w, .07, .08), col, fr)
        n = int(w / .19)
        for i in range(n): s.box((x - w / 2 + (i + .5) * w / n, y + .56, d - .06), (.115, .74, .04), col, fr, skip='td')
        for q in (-1, 1):
            s.box((x + q * (w / 2 - .06), y + .98, d / 2), (.1, .09, d), col, fr)
            for i in range(int(d / .2)): s.box((x + q * (w / 2 - .06), y + .56, .1 + i * .2), (.04, .74, .115), col, fr, skip='td')
    def woodpile(s, fr, x, w, h=1.1):
        y = .1
        while y < h:
            xx = x - w / 2
            while xx < x + w / 2: r = s.r.uniform(.13, .2); s.box((xx + r / 2, y + .08, .28), (r - .015, .15, .5), s.r.choice(['wood', 'honey', 'dark']), fr, skip='bd'); xx += r
            y += .16

def F(x, z, face, y=0):   # a frame on a wall: origin, local x to the right as seen from outside, outward normal
    return {'f': ((x, y, z), (1, 0), (0, 1)), 'b': ((x, y, z), (-1, 0), (0, -1)), 'r': ((x, y, z), (0, -1), (1, 0)), 'l': ((x, y, z), (0, 1), (-1, 0))}[face]

def write(h, name, md=None):
    bpy.ops.wm.read_factory_settings(use_empty=True); used = sorted(set(h.m)); me = bpy.data.meshes.new(name)
    me.from_pydata([(x, -z, y) for x, y, z in h.v], [], h.f)
    for k in used: me.materials.append(bpy.data.materials.new(MATS[k]))
    me.polygons.foreach_set('material_index', [used.index(k) for k in h.m]); uv = me.uv_layers.new(name='UVMap')
    for l in me.loops: uv.data[l.index].uv = h.uv[l.vertex_index]
    me.update(); o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'{md or MD}/{name}.glb', export_format='GLB', use_selection=True, export_yup=True); print(name, len(h.f), 'tris', round(max(v[1] for v in h.v), 2), 'm')

