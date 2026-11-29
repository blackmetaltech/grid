extends SceneTree
## Camera flow (owner 11-29: "the zoom is wonky, like sometimes if i drag with mouse the angle changes"). One rule in every 3D place, driven
## through the same input path the player uses (WorldView._gui_input / key / pad_move; the Career map's own handler for the district):
##   the wheel, a trackpad pinch and a two-finger touch pinch zoom only: yaw and pitch never change (towards the cursor is allowed);
##   a left drag on open ground pans only; a right or middle drag orbits only (Shift + left from the press orbits, for one-button pads);
##   the gesture is chosen at the press and kept to the release: a second button or a modifier mid-drag does not switch it;
##   a click that wobbles a few px does not move the camera (dead zone, no jump on the first motion);
##   a drag that starts on a placeable (a site peg) never moves the camera; a release lost to a dialog does not leave a drag stuck on;
##   the camera never tilts by itself: over hills and close to the ground the view angle stays the angle the player set (the eye comes in
##   along its own line instead); keyboard and pad keys still pan, orbit and zoom, each one thing.
## For every gesture the flow records which of position / zoom / yaw / pitch changed, in the goal the gesture writes AND in the rendered camera.

class Fake extends CbApp:
	var grid_world = null
	func game_on_changed() -> void: pass
	func toast(_text: String, _level := "info") -> void: pass
	func sfx(_k: String) -> void: pass

const W := Vector2(1366, 768)
var T: Truth
var wv: WorldView
var place = null
var tag := ""

func _initialize() -> void:
	T = Truth.new()
	if not T.start(root): print("CAMERA-FLOW FAILED engine"); quit(1); return
	CbRegion.refresh(T.b); GridUi.load_strings(); TrayStrings.load_strings()
	root.size = Vector2i(int(W.x), int(W.y))
	await process_frame
	# ---- the island (chapter 1), the province (prologue, chapters 3, 5, 6, finale), the bench (chapter 2), the stages (4, 7, 8) ----
	for lid in ["L01", "L03"]:
		T.level(lid); var m := WorldModel.build(T.b)
		wv = WorldView.new(); root.add_child(wv); wv.size = W; wv.set_model(m)
		var bay := Bay3D.new(); root.add_child(bay); bay.set_model(m, wv._tiles, wv._zgrid, wv._objs); bay.visible = true
		_use(bay, "bay " + lid)
		_all_gestures()
		_peg_drag(m)
		_low_terrain()
		_done()
	for lid in ["P0", "L16"]:
		T.level(lid); var m := WorldModel.build(T.b)
		wv = WorldView.new(); root.add_child(wv); wv.size = W; wv.set_model(m)
		var pv := Province3D.new(); root.add_child(pv); pv.set_model(m); pv.visible = true
		_use(pv, "province " + lid)
		_all_gestures()
		_low_terrain()
		_done()
	T.level("L04")
	wv = WorldView.new(); root.add_child(wv); wv.size = W
	var bn := Bench3D.new(); root.add_child(bn); bn.set_bench(T.b.q("ch2Bench"), 1080.0); bn.visible = true
	_use(bn, "bench L04"); _all_gestures(); _low_terrain(); _done()
	for st in [["L10", "ch4Status"], ["L23", "ch7Study"], ["L31", "ch8Study"]]:
		T.level(st[0])
		wv = WorldView.new(); root.add_child(wv); wv.size = W
		var q: Dictionary = T.b.q(st[1])
		if st[1] == "ch8Study": q["kit"] = T.b.q("ch8Kit")
		var sg := Stage3D.new(); root.add_child(sg); sg.set_stage(q, 1110.0); sg.visible = true
		_use(sg, "stage " + st[0]); _all_gestures(); _low_terrain(); _done()
	await _career()
	T.finish("CAMERA-FLOW", self)

func _use(p, name: String) -> void:
	place = p; tag = name
	p.canvas_size = W
	wv.look3d = p
	T.check(wv._l3(), "%s: the world view drives the 3D place" % tag)
	_settle()

func _done() -> void:
	wv.free(); place.free(); place = null

# ---------------------------------------------------------------------------------------------------------------- measuring
func _settle() -> void:
	for i in 120: place._process(1.0 / 30.0)

## The goal the input writes and the camera as rendered: forward direction -> yaw, pitch.
func _snap() -> Dictionary:
	var cam: Camera3D = place.cam
	var f := -cam.global_transform.basis.z
	return {"gt": place._g_target as Vector3, "gd": float(place._g_dist), "gy": float(place._g_yaw), "gp": float(place._g_pitch),
		"ay": atan2(-f.x, -f.z), "ap": asin(clampf(-f.y, -1.0, 1.0)), "pos": cam.global_position}

const YAW_EPS := 0.25    # degrees
const PITCH_EPS := 0.25

## What changed between two snaps: "P" position (the point looked at), "Z" zoom, "Y" yaw, "T" pitch (tilt); goal and rendered angles both count.
func _changed(a: Dictionary, b: Dictionary) -> String:
	var s := ""
	var gd: float = a.gd
	if ((a.gt as Vector3) - (b.gt as Vector3)).length() > maxf(0.002 * gd, 0.05): s += "P"
	if absf(float(b.gd) / gd - 1.0) > 0.01: s += "Z"
	if absf(rad_to_deg(angle_difference(float(a.gy), float(b.gy)))) > YAW_EPS or absf(rad_to_deg(angle_difference(float(a.ay), float(b.ay)))) > YAW_EPS: s += "Y"
	if absf(rad_to_deg(float(b.gp) - float(a.gp))) > PITCH_EPS or absf(rad_to_deg(float(b.ap) - float(a.ap))) > PITCH_EPS: s += "T"
	return s

## Run a gesture from a settled camera, settle, and check the set of things that changed. `must` must all change; nothing outside `may` may change.
func _expect(name: String, must: String, may: String, gesture: Callable) -> void:
	_settle()
	var a := _snap()
	gesture.call()
	_settle()
	var b := _snap()
	var ch := _changed(a, b)
	var ok := true
	for c in must: if not ch.contains(c): ok = false
	for c in ch: if not may.contains(c): ok = false
	T.check(ok, "%s: %s changes %s (must %s, may %s; yaw %.2f->%.2f pitch %.2f->%.2f rendered pitch %.2f->%.2f dist %.1f->%.1f)" % [tag, name, ch if ch != "" else "nothing", must, may,
		rad_to_deg(a.gy), rad_to_deg(b.gy), rad_to_deg(a.gp), rad_to_deg(b.gp), rad_to_deg(a.ap), rad_to_deg(b.ap), a.gd, b.gd])

# ---------------------------------------------------------------------------------------------------------------- events
func _btn(button: int, pressed: bool, pos: Vector2, mask: int, shift := false) -> void:
	var e := InputEventMouseButton.new(); e.button_index = button; e.pressed = pressed; e.position = pos; e.button_mask = mask; e.shift_pressed = shift
	if button in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: e.factor = 1.0
	wv._gui_input(e)

func _wheel(up: bool, pos: Vector2, factor := 1.0) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN; e.pressed = true; e.position = pos; e.factor = factor
	wv._gui_input(e)
	var r := e.duplicate() as InputEventMouseButton; r.pressed = false; wv._gui_input(r)

func _move(pos: Vector2, rel: Vector2, mask: int, shift := false) -> void:
	var e := InputEventMouseMotion.new(); e.position = pos; e.relative = rel; e.button_mask = mask; e.shift_pressed = shift
	wv._gui_input(e)

const ML := MOUSE_BUTTON_MASK_LEFT
const MR := MOUSE_BUTTON_MASK_RIGHT
const MM := MOUSE_BUTTON_MASK_MIDDLE

func _drag(button: int, mask: int, from: Vector2, step: Vector2, n: int, shift := false) -> void:
	_btn(button, true, from, mask, shift)
	var p := from
	for i in n: p += step; _move(p, step, mask, shift)
	_btn(button, false, p, 0, shift)

func _key(code: Key) -> void:
	var e := InputEventKey.new(); e.keycode = code; e.pressed = true
	T.check(wv.key(e), "%s: key %s is a camera key" % [tag, OS.get_keycode_string(code)])

# ---------------------------------------------------------------------------------------------------------------- the gestures
func _all_gestures() -> void:
	var c := W * 0.5
	var off := Vector2(W.x * 0.66, W.y * 0.4)
	_expect("wheel in at the cursor", "Z", "PZ", func(): for i in 3: _wheel(true, off))
	_expect("wheel out at the cursor", "Z", "PZ", func(): for i in 3: _wheel(false, off))
	_expect("wheel in at the centre", "Z", "PZ", func(): for i in 3: _wheel(true, c))
	_expect("wheel out at the edge", "Z", "PZ", func(): for i in 2: _wheel(false, Vector2(30, W.y - 30)))
	_expect("fine wheel (trackpad, factor 0.2) is a fifth of a notch", "Z", "PZ", func(): _wheel(true, c, 0.2))
	var a0 := _snap(); _wheel(true, c, 0.2); _settle(); var a1 := _snap()
	T.check(float(a0.gd) / float(a1.gd) < 1.06, "%s: a 0.2 wheel step zooms less than a full notch (ratio %.3f)" % [tag, float(a0.gd) / float(a1.gd)])
	_expect("left drag on open ground", "P", "P", func(): _drag(MOUSE_BUTTON_LEFT, ML, c, Vector2(14, 9), 8))
	_expect("right drag", "Y", "YT", func(): _drag(MOUSE_BUTTON_RIGHT, MR, c, Vector2(16, 6), 8))
	_expect("middle drag", "Y", "YT", func(): _drag(MOUSE_BUTTON_MIDDLE, MM, c, Vector2(-16, -6), 8))
	_expect("right drag up and down tilts", "T", "YT", func(): _drag(MOUSE_BUTTON_RIGHT, MR, c, Vector2(0, 12), 6))
	_expect("shift + left drag from the press orbits", "Y", "YT", func(): _drag(MOUSE_BUTTON_LEFT, ML, c, Vector2(16, 0), 8, true))
	_expect("left drag after a zoom", "P", "PZ", func():
		_wheel(true, off); _settle(); _drag(MOUSE_BUTTON_LEFT, ML, c, Vector2(-12, 10), 8))
	_expect("left drag while the wheel turns: pan and zoom, no turn", "PZ", "PZ", func():
		_btn(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 8:
			p += Vector2(10, 4); _move(p, Vector2(10, 4), ML)
			if i % 2 == 0: _wheel(true, p)
		_btn(MOUSE_BUTTON_LEFT, false, p, 0))
	_expect("left drag with the right button pressed mid-drag stays a pan", "P", "P", func():
		_btn(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 4: p += Vector2(12, 6); _move(p, Vector2(12, 6), ML)
		_btn(MOUSE_BUTTON_RIGHT, true, p, ML | MR)
		for i in 4: p += Vector2(12, 6); _move(p, Vector2(12, 6), ML | MR)
		_btn(MOUSE_BUTTON_RIGHT, false, p, ML)
		for i in 3: p += Vector2(12, 6); _move(p, Vector2(12, 6), ML)
		_btn(MOUSE_BUTTON_LEFT, false, p, 0))
	_expect("left drag with Shift pressed mid-drag stays a pan", "P", "P", func():
		_btn(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 4: p += Vector2(-12, 6); _move(p, Vector2(-12, 6), ML)
		for i in 4: p += Vector2(-12, 6); _move(p, Vector2(-12, 6), ML, true)
		_btn(MOUSE_BUTTON_LEFT, false, p, 0, true))
	_expect("right drag with the left button pressed mid-drag stays an orbit", "Y", "YT", func():
		_btn(MOUSE_BUTTON_RIGHT, true, c, MR); var p := c
		for i in 4: p += Vector2(12, 0); _move(p, Vector2(12, 0), MR)
		_btn(MOUSE_BUTTON_LEFT, true, p, ML | MR)
		for i in 4: p += Vector2(12, 0); _move(p, Vector2(12, 0), ML | MR)
		_btn(MOUSE_BUTTON_LEFT, false, p, MR); _btn(MOUSE_BUTTON_RIGHT, false, p, 0))
	_expect("a click that wobbles 3 px does not move the camera", "", "", func():
		_btn(MOUSE_BUTTON_LEFT, true, c, ML); _move(c + Vector2(2, 1), Vector2(2, 1), ML); _move(c + Vector2(3, 0), Vector2(1, -1), ML); _btn(MOUSE_BUTTON_LEFT, false, c + Vector2(3, 0), 0))
	_expect("a right click that wobbles 3 px does not turn the camera", "", "", func():
		_btn(MOUSE_BUTTON_RIGHT, true, c, MR); _move(c + Vector2(3, 0), Vector2(3, 0), MR); _btn(MOUSE_BUTTON_RIGHT, false, c + Vector2(3, 0), 0))
	_expect("a release lost to a dialog leaves no drag stuck on", "", "", func():
		_btn(MOUSE_BUTTON_RIGHT, true, c, MR)
		wv.blocked = true; _btn(MOUSE_BUTTON_RIGHT, false, c, 0); wv.blocked = false
		var p := c
		for i in 6: p += Vector2(15, 5); _move(p, Vector2(15, 5), 0))
	_expect("a drag whose button went up outside the window stops", "P", "P", func():
		_btn(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 4: p += Vector2(12, 0); _move(p, Vector2(12, 0), ML)
		var s := _snap()
		for i in 4: p += Vector2(12, 0); _move(p, Vector2(12, 0), 0)   # the mouse came back with no button held: no release was seen
		T.check(((s.gt as Vector3) - (place._g_target as Vector3)).length() < 0.001, "%s: motion with no button held after a lost release does not pan" % tag))
	_expect("trackpad pinch zooms only", "Z", "PZ", func():
		var e := InputEventMagnifyGesture.new(); e.position = off; e.factor = 1.25; wv._gui_input(e))
	_expect("trackpad two-finger scroll pans only", "P", "P", func():
		var e := InputEventPanGesture.new(); e.position = c; e.delta = Vector2(3, 2); wv._gui_input(e))
	_expect("touch pinch with one finger still zooms only", "Z", "PZ", func():
		var a := c - Vector2(120, 0); var b := c + Vector2(120, 0)
		var t0 := InputEventScreenTouch.new(); t0.index = 0; t0.pressed = true; t0.position = a; wv._gui_input(t0)
		var t1 := InputEventScreenTouch.new(); t1.index = 1; t1.pressed = true; t1.position = b; wv._gui_input(t1)
		for i in 6:
			b += Vector2(20, 0)
			var d := InputEventScreenDrag.new(); d.index = 1; d.position = b; d.relative = Vector2(20, 0); wv._gui_input(d)
		t1.pressed = false; wv._gui_input(t1); t0.pressed = false; wv._gui_input(t0))
	_expect("keyboard Q / E orbit", "Y", "Y", func(): _key(KEY_Q); _key(KEY_Q))
	_expect("keyboard arrows pan", "P", "P", func(): _key(KEY_LEFT); _key(KEY_UP))
	_expect("keyboard + zooms", "Z", "PZ", func(): _key(KEY_EQUAL))
	_expect("keyboard - zooms", "Z", "PZ", func(): _key(KEY_MINUS))
	_expect("keyboard Home zooms in", "Z", "PZ", func(): _key(KEY_HOME))
	_expect("keyboard End zooms out", "Z", "PZ", func(): _key(KEY_END))
	_expect("keyboard Page Up tilts", "T", "T", func(): _key(KEY_PAGEUP))
	_expect("pad left stick pans", "P", "P", func(): for i in 10: wv.pad_move(Vector2(0.8, 0.3), Vector2.ZERO, 0.0, 0.05))
	_expect("pad right stick sideways orbits", "Y", "Y", func(): for i in 10: wv.pad_move(Vector2.ZERO, Vector2(0.9, 0.0), 0.0, 0.05))
	_expect("pad right stick up zooms", "Z", "PZ", func(): for i in 10: wv.pad_move(Vector2.ZERO, Vector2(0.0, -0.9), 0.0, 0.05))
	# limits: far past the zoom-out limit the camera stops there, easing (no step), with the angle it had
	_settle()
	var s0 := _snap()
	for i in 40: _wheel(false, c)
	var last: float = (place.cam.global_position as Vector3).distance_to(place.target); var back := 0.0
	for i in 120:   # the eye eases out to the limit: it never comes back in on the way (no bounce off the limit)
		place._process(1.0 / 30.0)
		var r: float = (place.cam.global_position as Vector3).distance_to(place.target); back = maxf(back, (last - r) / maxf(last, 1.0)); last = r
	var s1 := _snap()
	T.check(absf(rad_to_deg(float(s1.ap) - float(s0.ap))) <= PITCH_EPS and absf(rad_to_deg(angle_difference(float(s1.ay), float(s0.ay)))) <= YAW_EPS, "%s: zooming out to the limit keeps the angle (pitch %.2f -> %.2f)" % [tag, rad_to_deg(s0.ap), rad_to_deg(s1.ap)])
	T.check(back <= 0.005, "%s: the zoom-out limit is reached smoothly, no bounce (largest step back %.2f %%)" % [tag, back * 100.0])
	_expect("more wheel at the zoom-out limit", "", "P", func(): for i in 5: _wheel(false, c))
	for i in 60: _wheel(true, c)
	_settle()
	var s2 := _snap()
	T.check(absf(rad_to_deg(float(s2.ap) - float(s0.ap))) <= PITCH_EPS, "%s: zooming in to the limit keeps the angle (pitch %.2f -> %.2f)" % [tag, rad_to_deg(s0.ap), rad_to_deg(s2.ap)])
	_key(KEY_0); _settle()

## A drag that starts on a site peg (a placeable) never moves the camera; the same drag a peg's width away pans.
func _peg_drag(m: Dictionary) -> void:
	var tile := Vector2.ZERO
	for tw in m.get("towns", []): tile = tw.pos; break
	wv.set_site_pegs([{"tile": tile, "label": "A"}])
	_settle()
	var sp := wv.world_to_screen(tile)
	T.check(str(wv.pick(sp).get("kind", "")) == "peg", "%s: the peg is under the press (%s)" % [tag, str(wv.pick(sp))])
	_expect("a drag that starts on a peg", "", "", func(): _drag(MOUSE_BUTTON_LEFT, ML, sp, Vector2(14, 6), 8))
	wv.set_site_pegs([])

## Low over the land: pan and zoom across the whole place at the lowest pitch and in close; the rendered pitch stays the pitch the player set
## (no tilt from the ground or the buildings), and the first move from a framed view does not jump.
func _low_terrain() -> void:
	var c := W * 0.5
	_key(KEY_0); _settle()
	for i in 12: _key(KEY_PAGEDOWN)   # down to the lowest pitch
	for i in 3: _wheel(true, c)
	_settle()
	var s0 := _snap()
	var worst := 0.0; var n := 0
	for dir in [Vector2(30, 0), Vector2(0, 30), Vector2(-30, 0), Vector2(0, -30), Vector2(25, 25)]:
		_btn(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 14:
			p += dir; _move(p, dir, ML)
			for k in 3: place._process(1.0 / 30.0)
			var s := _snap(); worst = maxf(worst, absf(rad_to_deg(float(s.ap) - float(s0.ap)))); n += 1
		_btn(MOUSE_BUTTON_LEFT, false, p, 0)
		_wheel(dir.x > 0.0, c)
		for k in 6: place._process(1.0 / 30.0)
		var s := _snap(); worst = maxf(worst, absf(rad_to_deg(float(s.ap) - float(s0.ap)))); n += 1
	T.check(worst <= 0.5, "%s: low over the land the rendered pitch holds while panning and zooming (%d frames, worst %.2f deg off %.1f)" % [tag, n, worst, rad_to_deg(s0.ap)])
	_key(KEY_0); _settle()

# ---------------------------------------------------------------------------------------------------------------- the Career district
func _career() -> void:
	var r := T.b.act("careerStart", [7, "standard"])
	T.check(bool(r.get("ok", true)), "careerStart")
	var d: Dictionary = T.b.q("career")
	var dn := District3D.new(); root.add_child(dn); dn.canvas_size = W
	dn.set_district(d)
	var m := CareerMap.new(); m.d3 = dn; dn.visible = true
	root.add_child(m); m.position = Vector2.ZERO; m.size = W
	m.mode = "load"; m.set_data(d)
	await process_frame; await process_frame
	place = dn; tag = "career district"
	T.check(m._d3_mode(), "the Career map drives the district")
	var c := W * 0.5
	var send := func(e: InputEvent): m._gui_input(e)
	var btn := func(button: int, pressed: bool, pos: Vector2, mask: int, shift := false):
		var e := InputEventMouseButton.new(); e.button_index = button; e.pressed = pressed; e.position = pos; e.button_mask = mask; e.shift_pressed = shift; e.factor = 1.0; send.call(e)
	var mv := func(pos: Vector2, rel: Vector2, mask: int, shift := false):
		var e := InputEventMouseMotion.new(); e.position = pos; e.relative = rel; e.button_mask = mask; e.shift_pressed = shift; send.call(e)
	var drag := func(button: int, mask: int, step: Vector2, n: int, shift := false):
		btn.call(button, true, c, mask, shift); var p := c
		for i in n: p += step; mv.call(p, step, mask, shift)
		btn.call(button, false, p, 0, shift)
	_expect("wheel in", "Z", "PZ", func(): for i in 3: btn.call(MOUSE_BUTTON_WHEEL_UP, true, c + Vector2(200, -80), 0))
	_expect("wheel out", "Z", "PZ", func(): for i in 2: btn.call(MOUSE_BUTTON_WHEEL_DOWN, true, c + Vector2(-200, 80), 0))
	_expect("left drag", "P", "P", func(): drag.call(MOUSE_BUTTON_LEFT, ML, Vector2(14, 8), 8))
	_expect("right drag", "Y", "YT", func(): drag.call(MOUSE_BUTTON_RIGHT, MR, Vector2(16, 4), 8))
	_expect("middle drag", "Y", "YT", func(): drag.call(MOUSE_BUTTON_MIDDLE, MM, Vector2(-16, 4), 8))
	_expect("left drag with Shift pressed mid-drag stays a pan", "P", "P", func():
		btn.call(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 4: p += Vector2(12, 6); mv.call(p, Vector2(12, 6), ML)
		for i in 4: p += Vector2(12, 6); mv.call(p, Vector2(12, 6), ML, true)
		btn.call(MOUSE_BUTTON_LEFT, false, p, 0, true))
	_expect("left drag with the right button pressed mid-drag stays a pan", "P", "P", func():
		btn.call(MOUSE_BUTTON_LEFT, true, c, ML); var p := c
		for i in 4: p += Vector2(12, 6); mv.call(p, Vector2(12, 6), ML)
		btn.call(MOUSE_BUTTON_RIGHT, true, p, ML | MR)
		for i in 4: p += Vector2(12, 6); mv.call(p, Vector2(12, 6), ML | MR)
		btn.call(MOUSE_BUTTON_RIGHT, false, p, ML); btn.call(MOUSE_BUTTON_LEFT, false, p, 0))
	_expect("trackpad pinch zooms only", "Z", "PZ", func():
		var e := InputEventMagnifyGesture.new(); e.position = c; e.factor = 1.25; send.call(e))
	m.free(); dn.free(); place = null
