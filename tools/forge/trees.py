"""GRID's trees, grown in Blender: python trees.py OUTDIR   (bpy 5.x). Writes <kind>_lod0.glb, <kind>_lod1.glb.
Boughs are bent, drooping, roof-folded cards of the painted sprays (sprays.py); the crown's normals point out of the crown's volume, so
light rolls over the whole tree instead of flashing card by card, and the shade inside the crown is in the vertex colours.
Surfaces: Bark_NormalTree, and Leaves_Pine or Leaves_NormalTree (Assets3D gives them their materials by name)."""
import bpy, sys, math, random
from mathutils import Vector, Matrix
OUT = sys.argv[-1]

class M:
    def __init__(s): s.v = []; s.n = []; s.uv = []; s.c = []; s.f = []; s.m = []
    def vert(s, p, n, uv, c): s.v.append(tuple(p)); s.n.append(tuple(n.normalized())); s.uv.append(uv); s.c.append(c); return len(s.v) - 1
    def tri(s, a, b, c, m):
        if m == 1:   # a card is drawn from both sides: its front is the side the crown's normals are on
            A, B, C = (Vector(s.v[i]) for i in (a, b, c)); n = Vector(s.n[a]) + Vector(s.n[b]) + Vector(s.n[c])
            if (B - A).cross(C - A).dot(n) < 0: b, c = c, b
        s.f.append((a, b, c)); s.m.append(m)
    def quad(s, a, b, c, d, m): s.tri(a, b, c, m); s.tri(a, c, d, m)

def tube(m, pts, rads, seg, shade=lambda p: .8, flare=0.0):
    rings = []; run = 0; ref = None
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        a = ref if ref is not None else (d.orthogonal() if abs(d.z) < .9 else Vector((1, 0, 0))); a = (a - d * a.dot(d)).normalized(); ref = a; b = d.cross(a)   # carried along the limb: no twist
        if i: run += (p - pts[i - 1]).length
        r = []
        for k in range(seg + 1):
            t = k / seg * math.tau; n = a * math.cos(t) + b * math.sin(t)
            rr = rads[i] * (1 + flare * (i == 0) * (.35 + .65 * max(0, math.cos(t * 2.5 + .6)) ** 2))
            g = shade(p); r.append(m.vert(p + n * rr, n, (k / seg * 2, run * .4), (g, g, g, 1)))
        rings.append(r)
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(seg): m.quad(r0[k], r0[k + 1], r1[k + 1], r1[k], 0)

def bough(m, base, yaw, pitch, L, W, droop, tone, half, segs, roll, centre, fold=.35, tipup=0.0):
    """one card: a spine that leaves the trunk at `pitch`, sags by `droop`, folded like a roof along the stem"""
    u0, u1 = (0.015, 0.485) if half == 0 else (0.515, 0.985); um = (u0 + u1) / 2
    h = Vector((math.cos(yaw), math.sin(yaw), 0)); side = Vector((-h.y, h.x, 0)); p = base.copy(); rows = []
    for i in range(segs + 1):
        t = i / segs; a = pitch - droop * t + tipup * t * t
        if i: p = p + (h * math.cos(a) + Vector((0, 0, math.sin(a)))) * (L / segs)
        up = Vector((0, 0, math.cos(a))) - h * math.sin(a); sd = (side * math.cos(roll) + up * math.sin(roll)); un = up * math.cos(roll) - side * math.sin(roll)
        row = []
        for q, u in ((-1, u0), (0, um), (1, u1)):
            v = p + sd * (q * W * .5) - un * (abs(q) * W * .5 * fold)
            n = (v - centre); n.z = n.z * .55 + .35 * n.length; n = n.normalized() * .7 + un * .55
            g = tone * (.52 + .48 * min(1, t * 1.5)); row.append(m.vert(v, n, (u, t), (g, g, g, 1)))   # glTF v: 0 at the top of the sheet; flipped on export
        rows.append(row)
    for r0, r1 in zip(rows, rows[1:]):
        m.quad(r0[0], r1[0], r1[1], r0[1], 1); m.quad(r0[1], r1[1], r1[2], r0[2], 1)

def conifer(seed, H, base_r, spread, crown0, tiers, per, droop, half, lod, taper=.85, lean=0.0, dead=6, gap=.0):
    rnd = random.Random(seed); m = M(); segs = 3 if lod == 0 else 2
    bend = [rnd.uniform(-1, 1) for _ in range(2)]
    def axis(z): t = z / H; return Vector((lean * t * t * H + bend[0] * .012 * H * math.sin(t * 4), bend[1] * .012 * H * math.sin(t * 3.1), z))
    n = 9 if lod == 0 else 4
    pts = [axis(H * .97 * (i / n)) for i in range(n + 1)]; rad = [max(.02, base_r * (1 - .95 * (i / n) ** .8)) for i in range(n + 1)]
    pts[0].z = -.6; tube(m, pts, rad, 9 if lod == 0 else 5, lambda p: .95 - .45 * max(0, min(1, (p.z / H - crown0) * 5)), .7)
    for i in range(dead if lod == 0 else 0):   # bare broken limbs under the crown
        z = H * rnd.uniform(crown0 * .35, crown0 * 1.1); a = rnd.uniform(0, math.tau); L = rnd.uniform(.5, 1.7) * spread * .28
        b = axis(z); t = b + Vector((math.cos(a) * L, math.sin(a) * L, rnd.uniform(-.25, .1) * L)); tube(m, [b, (b + t) / 2 + Vector((0, 0, .06 * L)), t], [.05, .035, .01], 4, lambda p: .7)
    yaw = 0
    for i in range(tiers):
        t = i / (tiers - 1); z = H * (crown0 + (.985 - crown0) * t ** .92)
        R = spread * ((1 - t) ** taper) * (.55 + .45 * min(1, (t + .06) * 5)) + .28   # a skirt that is not the widest at its very foot
        k = max(3, round(per * (1 - .55 * t)))
        if rnd.random() < gap: k = max(2, k // 2)
        yaw += 2.4
        for j in range(k):
            a = yaw + j / k * math.tau + rnd.uniform(-.28, .28); L = R * rnd.uniform(.72, 1.12); zz = z + rnd.uniform(-.5, .5) * H / tiers
            pit = .75 * t ** 2 + rnd.uniform(-.1, .12) + .12; b = axis(min(zz, H * .985))
            W = L * rnd.uniform(.5, .64) + .3; dr = droop * (1 - .55 * t) * rnd.uniform(.8, 1.2); tone = rnd.uniform(.84, 1.06) * (.76 + .24 * t); hf = half if rnd.random() < .8 else 1 - half; ce = axis(z - R * .35)
            bough(m, b, a, pit, L * 1.06, W, dr, tone, hf, segs, rnd.uniform(-.35, .35), ce, fold=.75, tipup=.35 * dr)
            if lod == 0 or j % 2 == 0:   # the twigs that hang under the limb: without them a tier is a line from the side
                bough(m, b - Vector((0, 0, W * .14)), a + rnd.uniform(-.1, .1), pit - .10, L * .98, W * .74, dr * 1.1, tone * .82, hf, max(1, segs - 1), 1.571 + rnd.uniform(-.35, .35), ce, fold=.15, tipup=.3 * dr)
    # the leader
    for j in range(3): bough(m, axis(H * .9), j * 1.05, 1.42, H * .115, H * .045, .05, 1.05, half, 2, 0, axis(H * .85), fold=.05)
    return m

def broad(seed, H, base_r, lod, crown=.36, spread=.30, half=0, stems=1, cards=150):
    rnd = random.Random(seed); m = M(); tips = []
    rx = spread * H; rz = H * (1 - crown) * .52; c = Vector((0, 0, H * crown + rz * .95))
    e = lambda p: Vector(((p.x - c.x) / rx, (p.y - c.y) / rx, (p.z - c.z) / rz)).length
    def grow(p, d, L, r, depth):
        n = 4 if lod == 0 else 2; pts = [p]; rad = [r]
        for i in range(n):
            d = (d + Vector((rnd.uniform(-.16, .16), rnd.uniform(-.16, .16), rnd.uniform(0, .10)))).normalized(); q = p + d * L / n
            if q.z > H * crown and e(q) > (1.05 if depth == 3 else .92): break
            p = q; pts.append(p); rad.append(r * (1 - .55 * (i + 1) / n))
            if depth and (i > 0 or depth < 3):
                for _ in range(2 if depth > 1 else 1):
                    a = rnd.uniform(0, math.tau); o = d.orthogonal().normalized(); o = Matrix.Rotation(a, 3, d) @ o
                    grow(p.copy(), (d * rnd.uniform(.55, .9) + o * rnd.uniform(.5, .85)).normalized(), L * rnd.uniform(.42, .62), rad[-1] * .62, depth - 1)
            if depth <= 1: tips.append((p.copy(), d.copy()))
        if len(pts) > 1 and depth > (0 if lod == 0 else 1): tube(m, pts, rad, (9, 6, 4)[min(2, 3 - depth)] if lod == 0 else 4, lambda q: .95 - .4 * max(0, min(1, q.z / H - crown)), .5 if depth == 3 else 0)
    for s in range(stems):
        a = s / max(1, stems) * math.tau; d = Vector((math.cos(a) * .22 * (stems > 1), math.sin(a) * .22 * (stems > 1), 1)).normalized()
        grow(Vector((0, 0, -.4)), d, H * .74, base_r, 3)
    # leaf masses: lumps on and in the crown's ellipsoid, plus the ends of the twigs
    tips = [t[0] for t in tips if e(t[0]) < 1.12 and t[0].z > H * crown]; rnd.shuffle(tips)
    lumps = []
    for k in range(17):   # golden-angle lumps: a crown is several rounded masses with gaps between
        zz = 1 - 2 * (k + .5) / 17; a = k * 2.399 + seed; q = math.sqrt(1 - zz * zz); lumps.append((c + Vector((math.cos(a) * q * rx, math.sin(a) * q * rx, zz * rz)) * .66, rnd.uniform(.34, .5) * rx))
    n = cards if lod == 0 else int(cards * .36); big = 1.0 if lod == 0 else 1.6
    for i in range(n):
        if i % 4 == 0 and tips: p = tips[i % len(tips)].copy(); lc = c
        else:
            lc, lr = lumps[i % len(lumps)]; d = Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(.35, 1))).normalized(); p = lc + d * lr * rnd.uniform(.6, 1.05)
        o = (p - lc).normalized() * .6 + (p - c).normalized() * .6; q = min(1, e(p)); L = H * rnd.uniform(.14, .20) * big
        yaw = math.atan2(o.y, o.x) + rnd.uniform(-.7, .7); pit = math.asin(max(-1, min(1, o.normalized().z))) * .7 + rnd.uniform(-.5, .4)
        g = (.50 + .52 * q) * (.72 + .30 * max(0, min(1, (p.z - c.z) / rz * .5 + .5))) * rnd.uniform(.9, 1.08)
        bough(m, p - Vector((math.cos(yaw) * math.cos(pit), math.sin(yaw) * math.cos(pit), math.sin(pit))) * L * .5, yaw, pit, L, L * rnd.uniform(.7, .9), rnd.uniform(.4, 1.0), g, half if rnd.random() < .85 else 1 - half, 2 if lod == 0 else 1, rnd.uniform(-1.3, 1.3), c, fold=.3)
    return m

def write(m, name, leaves):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new(name); me.from_pydata(m.v, [], m.f); me.update()
    for nm in ('Bark_NormalTree', leaves):
        mt = bpy.data.materials.new(nm); mt.use_nodes = True; me.materials.append(mt)
    me.polygons.foreach_set('material_index', m.m); me.polygons.foreach_set('use_smooth', [True] * len(m.f))
    uv = me.uv_layers.new(name='UVMap'); col = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for l in me.loops: u, v = m.uv[l.vertex_index]; uv.data[l.index].uv = (u, v)
    for i, c in enumerate(m.c): col.data[i].color = c
    me.color_attributes.active_color = col; me.color_attributes.render_color_index = 0
    me.normals_split_custom_set_from_vertices(m.n)
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/{name}.glb', export_format='GLB', use_selection=True, export_yup=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_image_format='NONE')
    print(name, len(m.f), 'tris', round(max(v[2] for v in m.v), 1), 'm')

for lod in (0, 1):
    write(conifer(21, 27, .42, 4.3, .20, 27 if lod == 0 else 14, 9 if lod == 0 else 5, .62, 1, lod, taper=.80, lean=.02, gap=.25), f'fir_a_lod{lod}', 'Leaves_Pine')      # a tall, open cedar in tiers
    write(conifer(34, 21, .30, 3.4, .07, 30 if lod == 0 else 14, 9 if lod == 0 else 6, .85, 0, lod, taper=.92, dead=2), f'fir_b_lod{lod}', 'Leaves_Pine')                   # a dense spruce to the ground
    write(broad(4, 12, .17, lod, crown=.30, spread=.24, half=0, cards=210), f'broad_a_lod{lod}', 'Leaves_NormalTree')              # birch
    write(broad(9, 9.5, .15, lod, crown=.24, spread=.32, half=1, stems=2, cards=220), f'broad_b_lod{lod}', 'Leaves_NormalTree')      # a two-stemmed rowan turning yellow
    write(broad(17, 13.5, .24, lod, crown=.28, spread=.30, half=0, cards=260), f'broad_c_lod{lod}', 'Leaves_NormalTree')            # a big one
