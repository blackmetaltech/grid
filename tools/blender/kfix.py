# Blender headless: a Kenney kit model for the winding contract (tests/mesh_winding_truth.gd: Godot's clockwise front face must agree with
# the stored normal). The pack relies on double-sided materials and has faces wound inward and back-to-back planes with smoothed normals.
# Faces are turned to point outward (recalc_face_normals), the imported custom normals are dropped and the model is shaded flat, so the
# exporter writes each face's normal from its winding. UVs, materials and the node transform are kept; no images (materials are built in code).
# usage: blender -b -P kfix.py -- <in.glb> <out.glb>
import bpy,bmesh,sys
a=sys.argv[sys.argv.index("--")+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
for o in [o for o in bpy.context.scene.objects if o.type=="MESH"]:
    me=o.data
    bm=bmesh.new(); bm.from_mesh(me)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_area()<1e-5],context='FACES')   # zero-area slivers: no normal to agree with
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.to_mesh(me); bm.free()
    bpy.context.view_layer.objects.active=o
    for x in bpy.context.scene.objects: x.select_set(x==o)
    try: bpy.ops.mesh.customdata_custom_splitnormals_clear()
    except Exception as e: print("NOCLEAR",e)
    bpy.ops.object.shade_flat()
print("FIXED")
bpy.ops.export_scene.gltf(filepath=a[1],export_format="GLB",export_image_format="NONE")
