extends SceneTree
## The far trees: each kind drawn once from the side, unlit, into a 256 x 512 cell of tex/tree_far.png (5 cells). Run in the game's project with a
## renderer:  godot --path godot -s ../tools/forge/bake_far.gd -- OUT.png
func _init() -> void: _go()
func _go() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; var sheet := Image.create(1280, 512, false, Image.FORMAT_RGBA8)
	var vp := SubViewport.new(); vp.size = Vector2i(1024, 2048); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam); var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; cam.environment = e
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, cull_disabled; uniform sampler2D leaf : source_color, filter_linear_mipmap; uniform bool bark; void fragment() { vec4 t = texture(leaf, UV); if (bark) { ALBEDO = vec3(0.10, 0.075, 0.055) * COLOR.rgb; } else { if (t.a < 0.42) discard; ALBEDO = t.rgb * COLOR.rgb; } }"
	await process_frame
	for k in 5:
		var kind: String = Assets3D.TREE_KINDS[k]; var mi := MeshInstance3D.new(); mi.mesh = Assets3D.tree_mesh(kind, 0); vp.add_child(mi); var bb: AABB = mi.mesh.get_aabb()
		for si in mi.mesh.get_surface_count():
			var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("bark", mi.mesh.surface_get_material(si) is StandardMaterial3D); m.set_shader_parameter("leaf", Assets3D.tex("tree_pine_spray.png" if kind.begins_with("fir") else "tree_birch_spray.png")); mi.set_surface_override_material(si, m)
		var h := (bb.size.y + bb.position.y) * (1.0 if k < 2 else 1.25); cam.size = h;   # the broad crowns need more width: drawn at 0.8, scaled back in Nature3D
		cam.near = 0.1; cam.far = 200; cam.position = Vector3(0, h * 0.5, 60)
		for i in 4: await process_frame
		var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(256, 512, Image.INTERPOLATE_LANCZOS); sheet.blit_rect(im, Rect2i(0, 0, 256, 512), Vector2i(k * 256, 0)); mi.free()
	sheet.save_png(out); quit()
