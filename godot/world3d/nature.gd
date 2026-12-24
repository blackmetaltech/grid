class_name Nature3D
extends RefCounted
## The living part of every valley scene (Bench3D and its stages): forests that go on up the far slopes, broken boulders at the water and on the
## hillsides, meadow grass with seed heads and wildflowers, ferns under the trees. The reference is a Himalayan side valley in winter light:
## tall conifers, pale slabs in white water, a rippled sky. Everything is placed by what the land already says (ground(), _splat()), so a new
## job gets its nature without a line of code. Models and textures: tools/forge (made for GRID, nothing downloaded).

const ROCKS := ["rock_a", "rock_b", "rock_c", "rock_d", "rock_e"]
static var _mats: Array = []   ## weakrefs of materials that take `night` (Look3D.grade)

static func night(n: float) -> void:
	for w in _mats:
		var m = w.get_ref()
		if m != null: m.set_shader_parameter("night", n)

static func track(m: ShaderMaterial) -> ShaderMaterial:
	_mats = _mats.filter(func(w): return w.get_ref() != null); _mats.append(weakref(m)); return m

static func leaf_mat(t: String, tint := Vector3.ONE, tall := 20.0, sway := 1.0, cut := 0.42) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://world3d/shaders/foliage.gdshader")
	m.set_shader_parameter("leaf", Assets3D.tex(t)); m.set_shader_parameter("tint", tint); m.set_shader_parameter("tall", tall); m.set_shader_parameter("sway", sway); m.set_shader_parameter("cut", cut)
	return track(m)

static var _noise: NoiseTexture2D
static func noise() -> NoiseTexture2D:
	if _noise == null:
		_noise = NoiseTexture2D.new(); _noise.seamless = true; _noise.width = 256; _noise.height = 256; _noise.generate_mipmaps = true
		var fn := FastNoiseLite.new(); fn.frequency = 0.02; fn.fractal_octaves = 4; _noise.noise = fn
	return _noise

static func rock_mat(water_y := -1000.0, moss := 0.8, stone := Color(0.60, 0.61, 0.60)) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://world3d/shaders/rock.gdshader")
	m.set_shader_parameter("rock_a", Assets3D.tex("rock_albedo.jpg")); m.set_shader_parameter("rock_n", Assets3D.tex("rock_normal.jpg")); m.set_shader_parameter("moss_a", Assets3D.tex("grass_albedo.jpg"))
	m.set_shader_parameter("noise", noise()); m.set_shader_parameter("water_y", water_y); m.set_shader_parameter("moss", moss); m.set_shader_parameter("stone", stone)
	return track(m)

static func rock_mesh(kind: String, lod: int) -> Mesh:
	var l := Assets3D.meshes("rocks/%s_lod%d" % [kind, lod]); return l[0].mesh if not l.is_empty() else null

static func _mmi(root: Node3D, nm: String, mesh: Mesh, xf: Array, cols: Array, mat: Material, vmin: float, vmax: float, shadow: bool) -> void:
	if xf.is_empty() or mesh == null: return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not cols.is_empty(); mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		if not cols.is_empty(): mm.set_instance_color(i, cols[i])
	var mi := MultiMeshInstance3D.new(); mi.name = nm; mi.multimesh = mm; mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vmin > 0.0: mi.visibility_range_begin = vmin; mi.visibility_range_begin_margin = vmin * 0.1; mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	if vmax > 0.0: mi.visibility_range_end = vmax; mi.visibility_range_end_margin = vmax * 0.12; mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if nm != "Cover" else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	root.add_child(mi)

## Boulders given as [Transform3D] (basis scale = metres across), in 64 m cells, near and far LOD.
static func rocks(root: Node3D, xf: Array, mat: Material, quality: String) -> void:
	var g := {}
	for i in xf.size():
		var o: Vector3 = (xf[i] as Transform3D).origin; var k := "%s|%d|%d" % [ROCKS[i % 5], floori(o.x / 64.0), floori(o.z / 64.0)]
		if not g.has(k): g[k] = []
		(g[k] as Array).append(xf[i])
	for k in g:
		var kind := str(k).get_slice("|", 0)
		if quality != "low": _mmi(root, "Rocks_" + kind, rock_mesh(kind, 0), g[k], [], mat, 0.0, 130.0, true)
		_mmi(root, "RocksFar_" + kind, rock_mesh(kind, 1), g[k], [], mat, 110.0 if quality != "low" else 0.0, 700.0, false)

## Crossed cards `n` around, 1 m wide and high, from cell `c` of ground_cover.png; the normals point up so a tuft takes the light of its meadow.
static var _tufts := {}
static func tuft(c: int, n: int) -> ArrayMesh:
	var key := c * 10 + n
	if _tufts.has(key): return _tufts[key]
	var v := PackedVector3Array(); var nr := PackedVector3Array(); var uv := PackedVector2Array(); var col := PackedColorArray(); var ix := PackedInt32Array()
	for k in n:
		var a := PI * float(k) / float(n) + 0.3; var d := Vector3(cos(a), 0, sin(a)) * 0.5; var off := Vector3(-d.z, 0, d.x) * (0.25 if k % 2 == 0 else -0.25); var b := v.size()
		v.append_array([off - d, off + d, off + d + Vector3(0, 1, 0), off - d + Vector3(0, 1, 0)])
		for i in 4: nr.append((Vector3.UP + off * 0.6).normalized()); col.append(Color(0.62, 0.62, 0.62) if i < 2 else Color.WHITE)
		var u0 := (float(c) + 0.01) * 0.25; var u1 := (float(c) + 0.99) * 0.25; uv.append_array([Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0.01), Vector2(u0, 0.01)])
		ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nr; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); _tufts[key] = m; return m

## A far tree: two crossed cards 1 m high (cell `k` of tree_far.png, one per Assets3D.TREE_KINDS), normals rounded so a wood has a lit side.
static var _far := {}
static func far_tree(k: int) -> ArrayMesh:
	if _far.has(k): return _far[k]
	var v := PackedVector3Array(); var nr := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var col := PackedColorArray()
	for q in 2:
		var d := Vector3(1, 0, 0) if q == 0 else Vector3(0, 0, 1); var b := v.size()
		for e in [[-1.0, 0.0], [1.0, 0.0], [1.0, 1.0], [-1.0, 1.0]]:
			v.append(d * float(e[0]) * 0.25 + Vector3(0, float(e[1]), 0)); nr.append((d * float(e[0]) * 0.75 + Vector3(0, 0.55 + 0.3 * float(e[1]), 0)).normalized())
			uv.append(Vector2((float(k) + 0.5 + float(e[0]) * 0.495) / 5.0, 1.0 - float(e[1]) * 0.995)); col.append(Color(0.7, 0.7, 0.7) if float(e[1]) < 0.5 else Color.WHITE)
		ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nr; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); _far[k] = m; return m

static func _h(i: int, j: int, s: int) -> float: return WorldMath.hash2(i, j, s)

## Dress a built bench or stage `b`: called once at the end of its _build. `water_y` is where its water lies (NAN = none).
static func dress(b: Node3D, water_y: float, tree_half: float) -> void:
	var q: String = b.quality; var root: Node3D = b._root; var c: Vector2 = b._play.get_center()
	# 1. the woods beyond the near trees, out to `far` m: cards, thinning to nothing above the treeline
	var far := 1700.0 if q == "high" else (1300.0 if q == "medium" else 800.0); var step := 15.0 if q == "high" else (18.0 if q == "medium" else 26.0)
	var fx := [[], [], [], [], []]; var fc := [[], [], [], [], []]; var n := int(far * 2.0 / step)
	var wy := water_y if not is_nan(water_y) else -1000.0
	for j in n:
		for i in n:
			var x := c.x - far + (float(i) + _h(i, j, 171)) * step; var z := c.y - far + (float(j) + _h(i, j, 172)) * step
			var dx := maxf(absf(x - c.x), absf(z - c.y))
			if dx < tree_half or Vector2(x - c.x, z - c.y).length() > far: continue
			var clump: float = b._nz.get_noise_2d(x * 0.45 + 300.0, z * 0.45) * 0.5 + 0.5
			var y: float = b.ground(x, z)
			if y < wy + 1.0 or b._pad(x, z, b._play.grow(30.0), 40.0) > 0.0: continue
			var dens := smoothstep(0.30, 0.52, clump + 0.0022 * y) * (1.0 - smoothstep(330.0, 460.0, y))
			if _h(i, j, 173) > dens: continue
			var v := _h(i, j, 174); var con := v < 0.35 + 0.4 * smoothstep(5.0, 90.0, y) + 0.5 * (clump - 0.5); var k := (0 if v * 7.0 - floorf(v * 7.0) < 0.35 else 1) if con else 2 + int(v * 91.0) % 3
			var s := (17.0 + 13.0 * _h(i, j, 175)) if con else (9.0 + 5.0 * _h(i, j, 175)); if not con: s *= 1.25
			var w := s * (0.9 + 0.35 * _h(i, j, 176))
			(fx[k] as Array).append(Transform3D(Basis(Vector3.UP, v * TAU).scaled(Vector3(w, s, w)), Vector3(x, y - 0.4, z)))
			var t := 0.95 + 0.55 * _h(i, j, 177) * (0.6 + 0.8 * clump); (fc[k] as Array).append(Color(t * 1.02, t, t * 0.92))
	var fm := leaf_mat("tree_far.png", Vector3.ONE, 1.0, 0.0, 0.3)
	for k in 5:   # in 400 m cells, so the view culls them
		var g := {}
		for i in (fx[k] as Array).size():
			var o: Vector3 = ((fx[k] as Array)[i] as Transform3D).origin; var key := Vector2i(floori(o.x / 400.0), floori(o.z / 400.0))
			if not g.has(key): g[key] = [[], []]
			(g[key][0] as Array).append((fx[k] as Array)[i]); (g[key][1] as Array).append((fc[k] as Array)[i])
		for key in g: _mmi(root, "FarWood%d" % k, far_tree(k), g[key][0], g[key][1], fm, 0.0, 0.0, false)
	# 2. boulders: thick along the waterline, a few on the slopes; 3. meadow and forest floor cover near the play area
	var r: Rect2 = b._play.grow(55.0); var rs := 4.0; var rx: Array = []
	for j in int(r.size.y / rs):
		for i in int(r.size.x / rs):
			var x := r.position.x + (float(i) + _h(i, j, 181)) * rs; var z := r.position.y + (float(j) + _h(i, j, 182)) * rs
			var y: float = b.ground(x, z); var sp: Array = b._splat(x, z, y)
			if float(sp[2]) > 0.05: continue
			var hw := y - wy; var u := _h(i, j, 183); var p := 0.006; var s := 0.5 + 1.8 * _h(i, j, 184) * _h(i, j, 185)
			if hw > -1.3 and hw < 1.5: p = 0.62; s = 0.6 + 3.4 * pow(_h(i, j, 184), 3.0)
			elif hw <= -1.3 and hw > -3.2: p = 0.30; s = 2.2 + 3.4 * pow(_h(i, j, 184), 2.0)   # the big ones stand in the current
			elif hw >= 1.5 and hw < 2.6: p = 0.14
			elif (sp[0] as Color).g > 0.5: p = 0.045
			if u > p: continue
			for e in (3 if hw < 1.5 and hw > -1.3 else 1):   # small ones gather round a big one
				var a := _h(i, j, 190 + e) * TAU; var es := s * (1.0 if e == 0 else 0.28 + 0.2 * _h(i, j, 194 + e)); var ox := x + (cos(a) * s * 0.95 if e > 0 else 0.0); var oz := z + (sin(a) * s * 0.95 if e > 0 else 0.0)
				rx.append(Transform3D(Basis.from_euler(Vector3((_h(i, j, 186 + e) - 0.5) * 0.5, a, (_h(i, j, 188 + e) - 0.5) * 0.5)).scaled(Vector3.ONE * es), Vector3(ox, b.ground(ox, oz) - 0.14 * es, oz)))
	var rm := rock_mat(wy)
	if not rx.is_empty(): rocks(root, rx, rm, q)
	if q != "low" and wy > -999.0:   # cobbles, knee-high and smaller, on the banks and through the shallows
		var cx := {}; var ce := 1.25 if q == "high" else 1.9; var cr: Rect2 = b._play.grow(10.0)
		for j in int(cr.size.y / ce):
			for i in int(cr.size.x / ce):
				var x := cr.position.x + (float(i) + _h(i, j, 221)) * ce; var z := cr.position.y + (float(j) + _h(i, j, 222)) * ce
				var y: float = b.ground(x, z); var hw := y - wy
				if hw < -2.2 or hw > 1.7 or _h(i, j, 223) > (0.75 if hw < 1.1 else 0.3): continue
				var s := 0.22 + 0.75 * pow(_h(i, j, 224), 2.2) + (0.9 * _h(i, j, 225) if hw < -0.6 else 0.0)
				var key := "%d|%d|%d" % [int(_h(i, j, 226) * 4.99), floori(x / 32.0), floori(z / 32.0)]
				if not cx.has(key): cx[key] = []
				(cx[key] as Array).append(Transform3D(Basis.from_euler(Vector3(_h(i, j, 227) - 0.5, _h(i, j, 228) * TAU, _h(i, j, 229) - 0.5)).scaled(Vector3(s, s * 0.8, s)), Vector3(x, y - 0.1 * s + (0.35 if hw < -1.4 else 0.0), z)))
		for key in cx: _mmi(root, "Cobbles", rock_mesh(ROCKS[int(str(key).get_slice("|", 0))], 1), cx[key], [], rm, 0.0, 140.0, false)
	# bushes: along the edges of the woods and on the banks
	var bx := {}; var bs := 6.0; var br: Rect2 = b._play.grow(90.0)
	for j in int(br.size.y / bs):
		for i in int(br.size.x / bs):
			var x := br.position.x + (float(i) + _h(i, j, 211)) * bs; var z := br.position.y + (float(j) + _h(i, j, 212)) * bs
			var cl: float = b._nz.get_noise_2d(x * 1.7 + 90.0, z * 1.7 - 40.0) * 0.5 + 0.5
			if _h(i, j, 213) > 0.42 * smoothstep(0.42, 0.62, cl): continue
			var y: float = b.ground(x, z); var sp: Array = b._splat(x, z, y)
			if y < wy + 1.0 or float(sp[2]) > 0.02 or (sp[0] as Color).b > 0.5: continue
			if (sp[0] as Color).g < 0.35 and _h(i, j, 214) > 0.35: continue
			var k := "broad_a" if _h(i, j, 215) < 0.5 else "broad_b"; var s := 1.1 + 1.7 * _h(i, j, 216)
			if not bx.has(k): bx[k] = [[], []]
			(bx[k][0] as Array).append(Transform3D(Basis(Vector3.UP, _h(i, j, 217) * TAU).scaled(Vector3(s * 1.5, s * 1.5, s * 1.5)), Vector3(x, y - s * 0.52, z)))   # the crown of a small tree, its stem under the ground
			var t := 0.75 + 0.4 * _h(i, j, 218); (bx[k][1] as Array).append(Color(t, t * 1.05, t * 0.95))
	for k in bx: Assets3D.forest_lod(root, k, bx[k][0], bx[k][1], 1, 96.0, 0.0, 420.0, false)
	if q == "low": return
	var cs := 0.9 if q == "high" else 1.7; var gr: Rect2 = b._play.grow(20.0); var cell := 32.0; var gs := {}
	for j in int(gr.size.y / cs):
		for i in int(gr.size.x / cs):
			var x := gr.position.x + (float(i) + _h(i, j, 201)) * cs; var z := gr.position.y + (float(j) + _h(i, j, 202)) * cs
			var pn: float = b._nz.get_noise_2d(x * 3.0 + 50.0, z * 3.0) * 0.5 + 0.5; var u := _h(i, j, 203)
			if u > 0.40 + 0.9 * pn: continue
			var y: float = b.ground(x, z)
			if y < wy + 0.7: continue
			var sp: Array = b._splat(x, z, y); var cc: Color = sp[0]
			if float(sp[2]) > 0.12 or float(sp[1]) > 0.4 or cc.a > 0.4 or cc.b > 0.4: continue
			var kind := 0; var v := _h(i, j, 204)
			if cc.g > 0.55: kind = 3 if v < 0.55 else 0
			elif v < 0.10 + 0.25 * smoothstep(0.5, 0.7, pn): kind = 2
			elif v < 0.22 + 0.16 * smoothstep(0.52, 0.72, pn): kind = 1
			var s := (0.30 + 0.36 * _h(i, j, 205)) * (1.25 if kind == 3 else (1.15 if kind == 1 else 1.0)); var key := "%d|%d|%d" % [kind, floori(x / cell), floori(z / cell)]
			if not gs.has(key): gs[key] = [[], []]
			(gs[key][0] as Array).append(Transform3D(Basis(Vector3.UP, v * 60.0).scaled(Vector3(s * 1.5, s, s * 1.5)), Vector3(x, y - 0.05, z)))
			var t := 0.8 + 0.35 * _h(i, j, 206); (gs[key][1] as Array).append(Color(t, t, t * 0.9) if kind != 1 else Color(t * 0.78, t * 0.82, t * 0.74))
	var gm := leaf_mat("ground_cover.png", Vector3(0.95, 1.0, 0.9), 1.0, 5.0, 0.4)
	gm.set_shader_parameter("fade_d", 185.0 if q == "high" else 100.0)
	for key in gs: _mmi(root, "Cover", tuft(int(str(key).get_slice("|", 0)), 3 if q == "high" else 2), gs[key][0], gs[key][1], gm, 0.0, 215.0 if q == "high" else 125.0, false)

## Spray hanging over the foot of a fall: soft puffs that rise, drift and fade. `r` = half the width of the fall.
static func spray(root: Node3D, at: Vector3, r: float, quality: String) -> void:
	var p := CPUParticles3D.new(); p.name = "Spray"; p.amount = 14 if quality == "low" else 36; p.lifetime = 4.5; p.preprocess = 4.5; p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(1.6, 0.4, r); p.direction = Vector3(0.7, 1.0, 0.0); p.spread = 28.0; p.gravity = Vector3(0, -0.35, 0)
	p.initial_velocity_min = 0.7; p.initial_velocity_max = 2.2; p.scale_amount_min = 2.4; p.scale_amount_max = 6.0; p.angle_max = 360.0
	var sc := Curve.new(); sc.add_point(Vector2(0, 0.35)); sc.add_point(Vector2(1, 1.0)); p.scale_amount_curve = sc
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0.0)); g.set_color(1, Color(1, 1, 1, 0.0)); g.add_point(0.25, Color(1, 1, 1, 0.20)); p.color_ramp = g
	var rt := GradientTexture2D.new(); rt.fill = GradientTexture2D.FILL_RADIAL; rt.fill_from = Vector2(0.5, 0.5); rt.fill_to = Vector2(0.5, 0.0); rt.width = 64; rt.height = 64
	var rg := Gradient.new(); rg.set_color(0, Color(1, 1, 1, 1)); rg.set_color(1, Color(1, 1, 1, 0)); rt.gradient = rg
	var m := StandardMaterial3D.new(); m.albedo_texture = rt; m.vertex_color_use_as_albedo = true; m.albedo_color = Color(0.88, 0.93, 0.96); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.proximity_fade_enabled = true; m.proximity_fade_distance = 2.0; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_DISABLED
	var qm := QuadMesh.new(); qm.material = m; p.mesh = qm; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(p)

## The skyline of a province: a ring of ranges standing outside its land, `r_in` to `r_out` m from `c`, forested below, rock and snow above, open
## where the sea is (`h_at(x, z)` = the land's own height out there).
static func skyline(root: Node3D, c: Vector2, r_in: float, r_out: float, h_at: Callable, terrain: ShaderMaterial, quality: String) -> void:
	var na := 420 if quality != "low" else 220; var nr := 22 if quality != "low" else 12; var top := clampf(r_out * 0.062, 1500.0, 4200.0)
	var land := PackedFloat32Array(); land.resize(na)
	for i in na:
		var a := TAU * float(i) / float(na); var ok := 1.0
		for f in [0.55, 0.8, 1.0]: if float(h_at.call(c.x + cos(a) * r_in * f, c.y + sin(a) * r_in * f)) < 0.5: ok = 0.0
		land[i] = ok
	var sm := PackedFloat32Array(); sm.resize(na); var win := na / 24
	for i in na:
		var s := 1.0
		for k in range(-win, win + 1): s = minf(s, land[posmod(i + k, na)] + absf(float(k)) / float(win) * 0.9)   # a range sinks to the coast, it is not cut off
		sm[i] = clampf(s, 0.0, 1.0)
	var rd := FastNoiseLite.new(); rd.seed = 77; rd.frequency = 1.0 / (r_out * 0.20); rd.fractal_type = FastNoiseLite.FRACTAL_RIDGED; rd.fractal_octaves = 5
	var v := PackedVector3Array(); var col := PackedColorArray(); var uv2 := PackedVector2Array(); var ix := PackedInt32Array(); var w := na + 1
	for j in nr + 1:
		var t := float(j) / float(nr); var r := lerpf(r_in, r_out, t)
		for i in w:
			var a := TAU * float(i % na) / float(na); var x := c.x + cos(a) * r; var z := c.y + sin(a) * r; var n := rd.get_noise_2d(x, z) * 0.5 + 0.5
			var h := top * smoothstep(0.0, 0.62, t) * (0.16 + 0.95 * n * n) * sm[i % na]
			v.append(Vector3(x, h - 60.0 * (1.0 - smoothstep(0.0, 0.10, t)) - 80.0 * (1.0 - sm[i % na]), z)); col.append(Color(0, 1, 0, 0)); uv2.append(Vector2.ZERO)
	for j in nr:
		for i in na:
			var a := j * w + i; ix.append_array([a, a + w, a + 1, a + 1, a + w, a + w + 1])
	var nrm := PackedVector3Array(); nrm.resize(v.size())
	for t in ix.size() / 3:
		var fnm := (v[ix[t * 3 + 2]] - v[ix[t * 3]]).cross(v[ix[t * 3 + 1]] - v[ix[t * 3]])
		if fnm.y < 0.0: fnm = -fnm
		for k in 3: nrm[ix[t * 3 + k]] += fnm
	for j in nr + 1: var e := j * w; var s2 := nrm[e] + nrm[e + na]; nrm[e] = s2; nrm[e + na] = s2
	for i in nrm.size(): nrm[i] = nrm[i].normalized()
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nrm; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_TEX_UV2] = uv2; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var tm: ShaderMaterial = terrain.duplicate(); tm.set_shader_parameter("alpine", 1.0); tm.set_shader_parameter("alp_s", 1650.0 / top); tm.set_shader_parameter("clouds", 0.0); track(tm)
	var mi := MeshInstance3D.new(); mi.name = "Skyline"; mi.mesh = m; mi.material_override = tm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mi)
