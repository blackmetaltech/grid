class_name FailStage
extends RefCounted
## 11-29 (sweep 6, class 2): on a failed report the camera goes to the thing that failed and the scene shows it, driven by the engine's result.
## One mechanism for every 3D place:
##   facts(app)          what the engine says failed (its own state: units, loads, metrics, chapter studies), read once when the report opens;
##   the place's fail_focus(facts) picks its subject points and calls frame() and mark() (bay, province, bench, stage);
##   frame(place, pts)   puts the subject in the free part of the view (left of the report sheet), at the place's own angle or a given one;
##   mark(place, at, k)  adds what the failure looks like there: "burn" (smoke, sparks, ember), "trip" (a red beacon and a wisp of smoke),
##                       "hot" (a red-orange heat glow), "arc" (a blue-white flash). Every mark removes itself when the report closes.
## Presentation only: no engine number is read back or changed.

## What the engine says failed. Keys are present only when the engine reports them.
static func facts(app) -> Dictionary:
	var out := {}
	if app == null or app.get("b") == null: return out
	var e: Dictionary = app.end_data()
	out["won"] = bool(e.get("won", false)); out["level"] = str(e.get("level_id", "")); out["reason"] = str(e.get("reason", ""))
	var g: Dictionary = app.b.g
	var tr = g.get("metrics", {}).get("track", {}) if g.get("metrics") is Dictionary else {}
	if tr is Dictionary and float(tr.get("shedMW", 0.0)) > 0.0: out["shed_mw"] = float(tr.shedMW)
	var tripped: Array = []
	for u in g.get("units", []):
		if u is Dictionary and (str(u.get("lost", "")) != "" or (u.get("tripped") == true)): tripped.append(str(u.id))
	if not tripped.is_empty(): out["units_tripped"] = tripped
	var load_mw := 0.0
	for l in g.get("loads", []): if l is Dictionary: load_mw += float(l.get("P", 0.0))
	out["load_mw"] = load_mw
	return out

## Frame `pts` (world positions): their centre in the middle of the view (the report's own shift then slides it into the free part), the
## distance so their spread fills `fill` of the free half-width. yaw/pitch in degrees; yaw NAN keeps the player's heading.
static func frame(pl: Node3D, pts: Array, pitch_deg: float, yaw_deg := NAN, min_d := 30.0, max_d := 1.0e9, fill := 0.5) -> void:
	if pts.is_empty(): return
	var c := Vector3.ZERO
	for p in pts: c += p
	c /= float(pts.size())
	var spread := 0.0
	for p in pts: spread = maxf(spread, Vector2(p.x - c.x, p.z - c.z).length())
	if not is_nan(yaw_deg): pl._g_yaw = deg_to_rad(yaw_deg)
	pl._g_pitch = deg_to_rad(pitch_deg)
	var cam: Camera3D = pl.get("cam")
	var vs := pl.get_viewport().get_visible_rect().size if pl.get_viewport() != null else Vector2(1920, 1080)
	var aspect := vs.x / maxf(1.0, vs.y)
	var tanh := tan(deg_to_rad(cam.fov if cam != null else 50.0) * 0.5) * aspect
	var free := 0.66 if vs.x >= 1000.0 else 1.0   # the sheet takes about a third on the right
	pl._g_dist = clampf(spread / maxf(0.05, tanh * free * fill) + 0.0, min_d, max_d)
	pl._g_target = Vector3(c.x, pl.ground(c.x, c.z) if pl.has_method("ground") else c.y, c.z)
	if pl.has_method("_clamp_goal"): pl._clamp_goal()

## Yaw (degrees) for a camera that stands on the far side of `from` looking towards `to` (so `to` is behind the subject `from`).
static func yaw_towards(from: Vector3, to: Vector3) -> float:
	var d := Vector2(from.x - to.x, from.z - to.z)
	return rad_to_deg(atan2(d.x, d.y))

class Mark extends Node3D:
	func _process(_dt: float) -> void:
		if not ShiftReport.is_open(): queue_free()

static func clear(pl: Node3D) -> void:
	for c in pl.get_children(): if c is Mark: c.queue_free()
	staged = []

## Failure kinds the failed report shows on the failed element itself (docs/look2/failure-staging.md). Every kind a place stages is noted here, so the camera
## can be told to keep it in the frame and a test can read what was staged without a screenshot.
const KINDS := ["undervolt", "overvolt", "dark", "overload", "trip", "unit_trip"]
const DIM_UNDERVOLT := 0.4   ## an under-voltage district shows 40 % of its window light (a presentation level: the engine's own energies are not changed)

## What the failed report staged: {kind, id, at (world position), ctx (context only: shown, but the camera need not hold it), state (a place's own note
## of the visual it applied)}. Reset by focus() and clear().
static var staged: Array = []
## The one element the frame is about (INF: the centre of the staged elements that are not context). Set by the place.
static var subject := Vector3.INF
## True when focus() has placed the subject in the free part of the screen, so the report's old sideways shift is not applied a second time.
static var composed := false

static func note(kind: String, id: String, at: Vector3, state := {}, ctx := false) -> void:
	staged.append({"kind": kind, "id": id, "at": at, "state": state, "ctx": ctx})

static func staged_ids(kind := "") -> Dictionary:
	var out := {}
	for s in staged: if kind == "" or str(s.kind) == kind: out[str(s.id)] = str(s.kind)
	return out

## The label colour of a failed element: the warning colour while the failed report is open, else `base`.
static func label_colour(id: String, base: Color, report_open := ShiftReport.is_open()) -> Color:
	if report_open and staged_ids().has(id): return Color("#E5484D")
	return base

## The share of the screen width the report sheet covers (the glass sheet: 29 % of the width, 560 to 600 px, and a margin; none on a phone), and
## the side it sits on: +1 right (the default), -1 left.
static func panel(vs: Vector2) -> Vector2:
	if panel_override != Vector2.ZERO: return panel_override
	var w := clampf(vs.x * 0.29, minf(560.0, vs.x - 32.0), 600.0)   # the glass report: a sheet on the right (ShiftReport.open), 16 px off the edge, and a margin
	return Vector2((w + 32.0) / vs.x if vs.x >= 1000.0 else 0.0, 1.0)

## Set by the report while it focuses: its real width share and side (the sheet is still sliding in then, so its rectangle is not read).
static var panel_override := Vector2.ZERO

static func _vs(pl: Node3D, vs: Vector2) -> Vector2:
	if vs != Vector2.ZERO: return vs
	return pl.get_viewport().get_visible_rect().size if pl.get_viewport() != null else Vector2(1920, 1080)

## Where world point `at` falls in the goal pose of the camera (_g_*; no frames needed): x and y in -1..1 over the screen, z the depth in front of the eye.
static func goal_ndc(pl: Node3D, at: Vector3, vs := Vector2.ZERO) -> Vector3:
	var cam: Camera3D = pl.get("cam")
	if cam == null or pl.get("_g_target") == null: return Vector3(0, 0, -1)
	var y: float = pl._g_yaw; var p: float = pl._g_pitch   # every place orbits the same way: the eye stands `dist` from the target at (yaw, pitch)
	var eye: Vector3 = pl._g_target + Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p)) * float(pl._g_dist)
	var xf := Transform3D(Basis(), eye).looking_at(pl._g_target, Vector3.UP)
	var local := xf.affine_inverse() * at
	if local.z >= -1.0: return Vector3(0, 0, -1)
	var v := _vs(pl, vs)
	var th := tan(deg_to_rad(cam.fov) * 0.5)
	return Vector3(local.x / (-local.z * th * (v.x / maxf(1.0, v.y))), local.y / (-local.z * th), -local.z)

## Is `at` inside the free part of the screen (the part the report sheet leaves, less a margin) in the goal pose of the camera?
static func in_goal_view(pl: Node3D, at: Vector3, vs := Vector2.ZERO) -> bool:
	var n := goal_ndc(pl, at, vs)
	if n.z <= 0.0: return false
	var pn := panel(_vs(pl, vs))
	var lo := -1.0 if pn.y > 0.0 else -1.0 + 2.0 * pn.x
	var hi := 1.0 - 2.0 * pn.x if pn.y > 0.0 else 1.0
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5 * 0.92
	return absf(n.x - c) <= h and absf(n.y) <= 0.92

## Slide the goal so `at` sits in the middle of the free part of the screen (the sheet's half-width off the centre) and a little below the middle of the height.
static func centre_in_free(pl: Node3D, at: Vector3, vs := Vector2.ZERO) -> void:
	var cam: Camera3D = pl.get("cam")
	if cam == null or pl.get("_g_target") == null: return
	var v := _vs(pl, vs); var pn := panel(v)
	var want_x := -pn.x * pn.y; var want_y := -0.04
	var th := tan(deg_to_rad(cam.fov) * 0.5); var asp := v.x / maxf(1.0, v.y)
	for _i in 4:
		var n := goal_ndc(pl, at, v)
		if n.z <= 0.0: return
		var yw: float = pl._g_yaw
		var right := Vector3(cos(yw), 0.0, -sin(yw)); var fwd := Vector3(-sin(yw), 0.0, -cos(yw))
		pl._g_target += right * ((n.x - want_x) * n.z * th * asp)
		pl._g_target += fwd * ((n.y - want_y) * n.z * th / maxf(0.35, sin(float(pl._g_pitch))))
		if pl.has_method("_clamp_goal"): pl._clamp_goal()

## Frame a district of radius `r` at `c` so it spans `frac` of the free part of the screen (the camera stands that far back).
static func fit_radius(pl: Node3D, c: Vector3, r: float, frac: float, pitch_deg: float, min_d := 60.0, max_d := 1.0e9, vs := Vector2.ZERO) -> void:
	var cam: Camera3D = pl.get("cam")
	var v := _vs(pl, vs); var pn := panel(v)
	var th := tan(deg_to_rad(cam.fov if cam != null else 42.0) * 0.5)
	pl._g_pitch = deg_to_rad(pitch_deg)
	pl._g_dist = clampf(r / maxf(0.05, frac * (1.0 - pn.x) * th * (v.x / maxf(1.0, v.y))), min_d, max_d)
	pl._g_target = Vector3(c.x, pl.ground(c.x, c.z) if pl.has_method("ground") else c.y, c.z)
	if pl.has_method("_clamp_goal"): pl._clamp_goal()

## The point the frame is about: the place's `subject`, else the centre of the elements the camera must hold.
static func subject_point() -> Vector3:
	if subject != Vector3.INF: return subject
	var c := Vector3.ZERO; var n := 0
	for s in staged: if not bool(s.ctx): c += s.at; n += 1
	return c / float(n) if n > 0 else Vector3.INF

## The failed report's one entry point for a 3D place: the place stages what failed (fail_focus), or frames its own consequence (report_focus); then the
## subject is put in the middle of the free part of the screen and the camera is backed off until every staged element (context aside) is in the free part.
static func focus(pl: Node3D, f: Dictionary, vs := Vector2.ZERO) -> bool:
	staged = []; subject = Vector3.INF; composed = false
	var done := false
	if pl.has_method("fail_focus") and pl.fail_focus(f): done = true
	elif pl.has_method("report_focus") and pl.report_focus(): done = true
	compose(pl, vs)
	if OS.has_environment("CB_FAIL_LOG"):
		var sp := subject_point(); var n := goal_ndc(pl, sp, vs) if sp != Vector3.INF else Vector3.ZERO
		print("FAILFOCUS vs=%s panel=%s subject=%s ndc=%s dist=%.0f yaw=%.1f pitch=%.1f target=%s composed=%s staged=%d" % [str(_vs(pl, vs)), str(panel(_vs(pl, vs))), str(sp), str(n), float(pl._g_dist), rad_to_deg(pl._g_yaw), rad_to_deg(pl._g_pitch), str(pl._g_target), str(composed), staged.size()])
	return done

static func compose(pl: Node3D, vs := Vector2.ZERO) -> void:
	var sp := subject_point()
	if sp == Vector3.INF or pl.get("_g_dist") == null: return
	centre_in_free(pl, sp, vs)
	composed = true
	for _i in 18:
		var all_in := true
		for s in staged: if not bool(s.ctx) and not in_goal_view(pl, s.at, vs): all_in = false
		if all_in: return
		var before: float = pl._g_dist
		pl._g_dist = before * 1.18
		if pl.has_method("_clamp_goal"): pl._clamp_goal()
		if pl._g_dist <= before + 0.01:   # the place's own distance limit: a line longer than the frame can hold keeps its middle (the subject) and its ends become context
			for s in staged: if str(s.kind) == "line_end" and not in_goal_view(pl, s.at, vs): s["ctx"] = true
			return
		centre_in_free(pl, sp, vs)

static func mark(pl: Node3D, at: Vector3, kind: String, size := 1.0) -> Node3D:
	var m := Mark.new(); m.name = "Fail_" + kind; m.position = at; pl.add_child(m)
	note("mark_" + kind, "", at)
	var low: bool = str(pl.get("quality")) == "low"
	match kind:
		"burn":
			_smoke(m, size, Color(0.08, 0.08, 0.09, 0.55), 0.04)
			_ember(m, size, Color(1.0, 0.42, 0.1), 7.0, low)
			var sp := CPUParticles3D.new(); sp.amount = 50; sp.lifetime = 0.9; sp.explosiveness = 0.1
			sp.direction = Vector3.UP; sp.spread = 70.0; sp.initial_velocity_min = 3.0 * size; sp.initial_velocity_max = 8.0 * size; sp.gravity = Vector3(0, -12, 0)
			var sm := SphereMesh.new(); sm.radius = 0.06 * size; sm.height = 0.12 * size; sm.radial_segments = 4; sm.rings = 2; sp.mesh = sm
			sp.material_override = _unshaded(Color(1.0, 0.55, 0.15), 6.0); m.add_child(sp)
		"trip":   # a breaker that opened: a red lamp and its light, no smoke (nothing burns)
			var b := MeshInstance3D.new(); var bs := SphereMesh.new(); bs.radius = 0.9 * size; bs.height = 1.8 * size; b.mesh = bs
			b.material_override = _unshaded(Color(1.0, 0.12, 0.08), 8.0); b.position = Vector3(0, 1.0 * size, 0); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(b)
			var lt := OmniLight3D.new(); lt.light_color = Color(1.0, 0.2, 0.12); lt.light_energy = 10.0; lt.omni_range = 14.0 * size; lt.omni_attenuation = 1.0; lt.position = b.position; m.add_child(lt)
		"vent":   # a thermal unit that tripped: the boiler's safety valves lift and blow off steam (a white column), the trip lamp red
			_smoke(m, size * 1.3, Color(0.86, 0.88, 0.92, 0.55), 0.0)
			var b2 := MeshInstance3D.new(); var bs2 := SphereMesh.new(); bs2.radius = 0.9 * size; bs2.height = 1.8 * size; b2.mesh = bs2
			b2.material_override = _unshaded(Color(1.0, 0.12, 0.08), 8.0); b2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(b2)
		"ghost":   # what the job asked for and was never built: a pale outline where it would stand (WO-01's battery hut on its peg)
			var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.albedo_color = Color(0.75, 0.88, 1.0, 0.22); gm.emission_enabled = true; gm.emission = Color(0.6, 0.8, 1.0); gm.emission_energy_multiplier = 0.6; gm.cull_mode = BaseMaterial3D.CULL_DISABLED
			for spec in [[Vector3(4.2, 2.6, 3.0), Vector3(0, 1.3, 0)], [Vector3(4.6, 0.2, 3.4), Vector3(0, 2.7, 0)]]:
				var g := MeshInstance3D.new(); var gb := BoxMesh.new(); gb.size = (spec[0] as Vector3) * size; g.mesh = gb; g.material_override = gm
				g.position = (spec[1] as Vector3) * size; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(g)
			var peg := MeshInstance3D.new(); var pc := CylinderMesh.new(); pc.top_radius = 0.12 * size; pc.bottom_radius = 0.12 * size; pc.height = 4.5 * size; peg.mesh = pc
			peg.material_override = _unshaded(Color(1.0, 0.75, 0.3), 3.0); peg.position = Vector3(2.6 * size, 2.25 * size, 1.9 * size); m.add_child(peg)
		"hot":
			_ember(m, size, Color(1.0, 0.3, 0.08), 4.0, low)
			_smoke(m, size * 0.6, Color(0.12, 0.11, 0.11, 0.35), 0.03)
		"arc":
			var f := MeshInstance3D.new(); var fs := SphereMesh.new(); fs.radius = 0.8 * size; fs.height = 1.6 * size; f.mesh = fs
			var am := ShaderMaterial.new(); am.shader = load("res://world3d/shaders/arc.gdshader"); am.set_shader_parameter("power", 1.0); f.material_override = am; m.add_child(f)
			var lt := OmniLight3D.new(); lt.light_color = Color(0.8, 0.82, 1.0); lt.light_energy = 16.0; lt.omni_range = 12.0 * size; lt.omni_attenuation = 1.0; m.add_child(lt)
	return m

static func _unshaded(c: Color, e: float) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = c; mt.emission_enabled = true; mt.emission = c; mt.emission_energy_multiplier = e
	return mt

static func _smoke(m: Node3D, size: float, col: Color, glow: float) -> void:
	var sk := CPUParticles3D.new(); sk.name = "Smoke"; sk.amount = 36; sk.lifetime = 7.0; sk.preprocess = 7.0
	sk.direction = Vector3(0.2, 1, 0); sk.spread = 12.0; sk.initial_velocity_min = 1.5 * size; sk.initial_velocity_max = 2.5 * size; sk.gravity = Vector3(0.4, 0.3, 0) * size
	sk.scale_amount_min = 2.0 * size; sk.scale_amount_max = 4.0 * size
	var cv := Curve.new(); cv.add_point(Vector2(0, 0.4)); cv.add_point(Vector2(1, 2.2)); sk.scale_amount_curve = cv
	var km := SphereMesh.new(); km.radius = 1.0; km.height = 2.0; km.radial_segments = 8; km.rings = 4; sk.mesh = km
	var kmat := StandardMaterial3D.new(); kmat.albedo_color = col; kmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; kmat.roughness = 1.0
	if glow > 0.0: kmat.emission_enabled = true; kmat.emission = Color(0.9, 0.35, 0.1); kmat.emission_energy_multiplier = glow
	sk.material_override = kmat; sk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(sk)

static func _ember(m: Node3D, size: float, col: Color, e: float, low: bool) -> void:
	var es := SphereMesh.new(); es.radius = 1.2 * size; es.height = 2.4 * size; es.radial_segments = 10; es.rings = 5
	var emi := MeshInstance3D.new(); emi.mesh = es; emi.material_override = _unshaded(col, e); emi.position = Vector3(0, 0.3 * size, 0); emi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(emi)
	if not low:
		var el := OmniLight3D.new(); el.light_color = col; el.light_energy = 12.0; el.omni_range = 16.0 * size; el.omni_attenuation = 1.0; el.position = Vector3(0, 0.5 * size, 0); m.add_child(el)
