"""GRID's boulders: python rocks.py OUTDIR (bpy). Slabs split off a mountain: a ball cut by random planes (flat broken faces), bent by noise, edges
worn by a bevel of voxels, then thinned. rock_a..e, each _lod0 (about 700 triangles) and _lod1 (about 90). 1 m across, sitting on z=0; vertex colour = baked occlusion."""
import bpy, sys, math, random
from mathutils import Vector, noise
OUT = sys.argv[-1]
def make(name, seed, squash, cuts, rough):
    rnd = random.Random(seed); bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, radius=.5); ob = bpy.context.object; me = ob.data
    planes = []
    for _ in range(cuts):
        n = Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, .8))).normalized(); planes.append((n, rnd.uniform(.24, .42)))
    tilt = Vector((rnd.uniform(-.5, .5), rnd.uniform(-.5, .5), 1)).normalized()
    for v in me.vertices:
        p = v.co.copy()
        for n, d in planes:
            k = p.dot(n) - d
            if k > 0: p -= n * k * .94
        p += p.normalized() * (noise.fractal(p * 3.2 + Vector((seed,) * 3), 1, 2, 4) * .045 * rough)
        lay = math.sin(p.dot(tilt) * 46 + noise.noise(p * 5) * 3); p += p.normalized() * lay * .006 * rough   # the grain of the slab
        v.co = Vector((p.x * squash[0], p.y * squash[1], p.z * squash[2]))
    lo = min(v.co.z for v in me.vertices); hi = max(v.co.z for v in me.vertices)
    for v in me.vertices: v.co.z -= lo + (hi - lo) * .18   # bedded in the ground
    for lod, n in ((0, 700), (1, 90)):
        o2 = ob.copy(); o2.data = me.copy(); bpy.context.collection.objects.link(o2); md = o2.modifiers.new('d', 'DECIMATE'); md.ratio = n / len(me.polygons)
        dg = bpy.context.evaluated_depsgraph_get(); m2 = bpy.data.meshes.new_from_object(o2.evaluated_get(dg)); m2.polygons.foreach_set('use_smooth', [True] * len(m2.polygons))
        m2.set_sharp_from_angle(angle=math.radians(38 if lod == 0 else 60))
        col = m2.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); top = max(v.co.z for v in m2.vertices)
        for i, v in enumerate(m2.vertices): g = .55 + .45 * min(1, max(0, v.co.z / top) * 1.8); g *= .8 + .2 * max(0, v.normal.z * .5 + .5); col.data[i].color = (g, g, g, 1)
        mt = bpy.data.materials.new('Rock'); m2.materials.clear(); m2.materials.append(mt); m2.color_attributes.active_color = col
        o3 = bpy.data.objects.new(name, m2); bpy.context.collection.objects.link(o3); bpy.ops.object.select_all(action='DESELECT'); o3.select_set(True); bpy.context.view_layer.objects.active = o3
        bpy.ops.export_scene.gltf(filepath=f'{OUT}/{name}_lod{lod}.glb', export_format='GLB', use_selection=True, export_yup=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False)
        print(name, lod, len(m2.polygons), 'tris'); bpy.data.objects.remove(o3); bpy.data.objects.remove(o2)
make('rock_a', 3, (1.25, .85, .95), 9, 1); make('rock_b', 7, (1.0, .7, 1.25), 7, 1.1); make('rock_c', 12, (1.2, 1.05, .62), 8, .9)
make('rock_d', 19, (.95, .95, .75), 5, .7); make('rock_e', 26, (1.45, .8, .7), 10, 1.2)
