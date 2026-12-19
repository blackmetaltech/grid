extends SceneTree
## GRID's touch tests (docs/TOUCH.md): real InputEventScreenTouch / InputEventScreenDrag events through the engine's own input path (so finger 0
## also arrives as its emulated mouse copy, as on a phone) into the game's own input code. Run by scripts/touch-test.sh in a project where
## scripts/touch-stub stands in for core: no shell, no engine sidecar, no HUD layout. The 3D places are stand-ins that record what the view asks
## of them (pan_px / zoom_at / orbit_px / reset_camera), so this proves what a gesture asks for, not what the camera then shows.
## Prints "TOUCH-TEST OK n" or "TOUCH-TEST FAIL n/m". TOUCH_SHOTS=prefix (drawn runs) saves a picture of every first-run page.

var fails := 0
var checks := 0
func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok: fails += 1; print("  FAIL ", what)

## A 3D place as WorldView sees one: it only records.
class Place extends Node:
	var visible := true
	var field := RefCounted.new()
	var canvas_size := Vector2.ZERO
	var pan := Vector2.ZERO; var pans := 0
	var zoom := 1.0; var zooms := 0; var zoom_at_p := Vector2.ZERO
	var orbit := Vector2.ZERO; var orbits := 0
	var resets := 0
	func pan_px(rel: Vector2) -> void: pan += rel; pans += 1
	func zoom_at(sp: Vector2, f: float) -> void: zoom *= f; zooms += 1; zoom_at_p = sp
	func orbit_px(rel: Vector2) -> void: orbit += rel; orbits += 1
	func reset_camera() -> void: resets += 1
	func clear() -> void: pan = Vector2.ZERO; pans = 0; zoom = 1.0; zooms = 0; orbit = Vector2.ZERO; orbits = 0; resets = 0

## The game's WorldView with its input code as it is; drawing and the model are left out, and the site pegs are one rectangle.
class View extends WorldView:
	var peg := Rect2()
	var extras: Array = []
	func _process(_dt: float) -> void: gesture.poll()
	func _draw() -> void: pass
	func pick(sp: Vector2) -> Dictionary: return {"kind": "peg", "id": 0} if peg.has_point(sp) else {}
	func _tap_extras(pos: Vector2, button: int) -> void: extras.append([pos, button])

class App extends Node:
	var root: Control
	var inset := Vector4.ZERO
	var dialog = null
	func modal(): return dialog

var view: View
var place: Place
var app: App
var taps: Array = []
var longs: Array = []
var VS := Vector2.ZERO   # the visible rectangle (logical px)

func _initialize() -> void:
	_run.call_deferred()

# ---- fingers ---------------------------------------------------------------------------------------------------------------------------
func W(p: Vector2) -> Vector2: return root.get_final_transform() * p   # logical px -> window px, where the engine takes events
func send(e: InputEvent) -> void: Input.parse_input_event(e); Input.flush_buffered_events()
func down(i: int, p: Vector2) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = W(p); e.pressed = true; send(e)
func up(i: int, p: Vector2) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = W(p); e.pressed = false; send(e)
var _at := {}
func move(i: int, from: Vector2, to: Vector2) -> void:
	var e := InputEventScreenDrag.new(); e.index = i; e.position = W(to); e.relative = W(to) - W(from); send(e)
## One finger from a to b in `n` events.
func slide(i: int, a: Vector2, b: Vector2, n := 12) -> void:
	var last := a
	for k in range(1, n + 1):
		var p := a.lerp(b, float(k) / n); move(i, last, p); last = p
## Two fingers together, one event each in turn, as the engine reports them.
func slide2(a0: Vector2, a1: Vector2, b0: Vector2, b1: Vector2, n := 16) -> void:
	var la := a0; var lb := b0
	for k in range(1, n + 1):
		var pa := a0.lerp(a1, float(k) / n); var pb := b0.lerp(b1, float(k) / n)
		move(0, la, pa); move(1, lb, pb); la = pa; lb = pb
func tap(p: Vector2, i := 0) -> void: down(i, p); up(i, p)
func frames(n := 2) -> void:
	for k in n: await process_frame
func wait(s: float) -> void: await create_timer(s).timeout

func _run() -> void:
	await frames(3)
	VS = root.get_visible_rect().size
	print("== touch test: window %s, visible %s, %s" % [str(root.size), str(VS), DisplayServer.get_name()])
	GridGesture.dp_override = 1.0   # 1 dp = 1 logical px here: the slop is 8 px whatever the screen
	_gesture_unit()
	await _world_view()
	await _career_map()
	_ch3_fold()
	_safe_area()
	await _onboard()
	print("TOUCH-TEST OK %d" % checks if fails == 0 else "TOUCH-TEST FAIL %d/%d" % [fails, checks])
	quit(0 if fails == 0 else 1)

# ---- GridGesture by itself --------------------------------------------------------------------------------------------------------------
func _gesture_unit() -> void:
	var g := GridGesture.new(); g.twist = true
	var log := {"tap": 0, "dbl": 0, "drag": Vector2.ZERO, "zoom": 1.0, "pan": Vector2.ZERO, "twist": 0.0, "fin": 0}
	g.tapped.connect(func(_p): log.tap += 1); g.double_tapped.connect(func(_p): log.dbl += 1)
	g.dragged.connect(func(r, _p): log.drag += r); g.pinched.connect(func(f, _c, p): log.zoom *= f; log.pan += p)
	g.twisted.connect(func(a, _c): log.twist += a); g.finished.connect(func(): log.fin += 1)
	g.press(0, Vector2(100, 100)); g.move(0, Vector2(105, 103)); g.release(0, Vector2(105, 103))
	check(log.tap == 1 and log.drag == Vector2.ZERO, "gesture: a wobble inside the slop is a tap and moves nothing")
	g._tap_t = -100000
	g.press(0, Vector2(100, 100)); g.move(0, Vector2(104, 100)); g.move(0, Vector2(140, 100)); g.move(0, Vector2(160, 110)); g.release(0, Vector2(160, 110))
	check(log.tap == 1 and (log.drag as Vector2).is_equal_approx(Vector2(60, 10)), "gesture: a drag carries everything since the press (%s), and is not a tap" % str(log.drag))
	# pinch: both fingers move apart along x
	log.drag = Vector2.ZERO
	g.press(0, Vector2(400, 300)); g.press(1, Vector2(600, 300))
	for k in range(1, 11): g.move(0, Vector2(400 - 10 * k, 300)); g.move(1, Vector2(600 + 10 * k, 300))
	check(g.lock == "zoom" and absf(log.zoom - 2.0) < 0.02 and absf(log.twist) < 0.0001, "gesture: a pinch from 200 to 400 px is a zoom of 2 (%.3f) and no turn" % log.zoom)
	g.release(1, Vector2(700, 300))
	g.move(0, Vector2(302, 301)); g.release(0, Vector2(302, 301))
	check(log.tap == 1 and log.drag == Vector2.ZERO, "gesture: the finger left after a pinch neither taps nor nudges the view")
	# two fingers travelling together: a slide, never a turn
	log.zoom = 1.0; log.pan = Vector2.ZERO
	g.press(0, Vector2(400, 300)); g.press(1, Vector2(600, 320))
	for k in range(1, 11): g.move(0, Vector2(400, 300 + 12 * k)); g.move(1, Vector2(600, 320 + 12 * k))
	check(g.lock == "zoom" and absf(log.zoom - 1.0) < 0.02 and absf(log.pan.y - 120.0) < 14.0 and log.twist == 0.0, "gesture: two fingers moving down together slide (%s), zoom %.3f, no turn" % [str(log.pan), log.zoom])
	g.cancel()
	# twist: the fingers go round their midpoint
	log.zoom = 1.0; log.pan = Vector2.ZERO
	var c := Vector2(500, 300)
	g.press(0, c + Vector2(-100, 0)); g.press(1, c + Vector2(100, 0))
	for k in range(1, 16):
		var a := deg_to_rad(3.0 * k)
		g.move(0, c - Vector2(cos(a), sin(a)) * 100.0); g.move(1, c + Vector2(cos(a), sin(a)) * 100.0)
	check(g.lock == "twist" and log.twist > deg_to_rad(30.0) and log.twist <= deg_to_rad(45.01) and is_equal_approx(log.zoom, 1.0), "gesture: a 45 degree twist turns (%.1f deg, clockwise positive) and never zooms" % rad_to_deg(log.twist))
	g.cancel()
	g.twist = false
	g.press(0, c + Vector2(-100, 0)); g.press(1, c + Vector2(100, 0))
	for k in range(1, 16):
		var a := deg_to_rad(3.0 * k)
		g.move(0, c - Vector2(cos(a), sin(a)) * 100.0); g.move(1, c + Vector2(cos(a), sin(a)) * 100.0)
	check(g.lock != "twist", "gesture: with twist off two fingers never turn the view")
	g.cancel()
	# a slow finger: 1 px an event still drags once past the slop, and nothing is rounded away
	log.drag = Vector2.ZERO
	g.press(0, Vector2(100, 100))
	for k in range(1, 41): g.move(0, Vector2(100 + k, 100))
	g.release(0, Vector2(140, 100))
	check((log.drag as Vector2).is_equal_approx(Vector2(40, 0)), "gesture: forty 1 px events drag 40 px (%s)" % str(log.drag))
	# a press of a finger that is already down (its lift was lost) starts again
	g.press(0, Vector2(10, 10)); g.press(0, Vector2(300, 300))
	check(g.count() == 1 and g.state == GridGesture.PRESS, "gesture: a finger pressed twice without a lift is one finger")
	g.cancel()
	check(g.count() == 0 and g.state == GridGesture.IDLE, "gesture: cancel drops every finger")

# ---- the world view ---------------------------------------------------------------------------------------------------------------------
func _world_view() -> void:
	app = App.new(); app.name = "App"; root.add_child(app)
	place = Place.new(); app.add_child(place)
	view = View.new(); view.app = app; view.look3d = place; app.add_child(view)
	view.tapped.connect(func(p): taps.append(p)); view.long_pressed.connect(func(p): longs.append(p))
	var hud := CanvasLayer.new(); hud.name = "Hud"; app.add_child(hud)
	var panel := Panel.new(); panel.name = "Card"; panel.mouse_filter = Control.MOUSE_FILTER_STOP   # a card of the HUD: it stops a press and does nothing with it
	panel.position = Vector2(VS.x - 360.0, VS.y * 0.3); panel.size = Vector2(340.0, VS.y * 0.4); hud.add_child(panel)
	var key := Button.new(); key.name = "Key"; key.position = Vector2(20, VS.y - 140.0); key.size = Vector2(160, 120); hud.add_child(key)
	var pressed := [0]; key.pressed.connect(func(): pressed[0] += 1)
	await frames(3)
	check(view.size.is_equal_approx(VS), "the view fills the screen (%s of %s)" % [str(view.size), str(VS)])
	var c := VS * 0.5 - Vector2(200, 0)   # open ground, clear of the card

	# 1. a tap is one tap: the finger's mouse copy is not read as well
	tap(c)
	check(taps.size() == 1 and view.extras.size() == 1 and int(view.extras[0][1]) == MOUSE_BUTTON_LEFT, "a tap is one left click (%d taps, %d ground presses)" % [taps.size(), view.extras.size()])
	check(taps.size() == 1 and (taps[0] as Vector2).distance_to(c) < 1.5, "the tap is where the finger was")
	check(place.pans == 0 and place.zooms == 0 and place.orbits == 0, "a tap does not move the view")
	await wait(0.4)   # (not a double tap with the next one)

	# 2. one finger slides the view by exactly its own travel (the mouse copy used to slide it a second time)
	place.clear(); taps.clear(); view.extras.clear()
	down(0, c); slide(0, c, c + Vector2(240, -90)); up(0, c + Vector2(240, -90))
	check(place.pan.is_equal_approx(Vector2(240, -90)), "one finger over 240, -90 px slides the view 240, -90 (got %s)" % str(place.pan))
	check(place.orbits == 0 and place.zooms == 0 and taps.is_empty(), "a slide never turns, zooms or taps")

	# 3. inside the slop nothing moves
	place.clear()
	down(0, c); slide(0, c, c + Vector2(5, 4), 3); up(0, c + Vector2(5, 4))
	check(place.pans == 0 and taps.size() == 1, "a finger that wobbles 6 px is a tap and moves nothing")
	await wait(0.4)

	# 4. a drag that starts on a placeable never moves the view
	place.clear(); taps.clear()
	view.peg = Rect2(c - Vector2(40, 40), Vector2(80, 80))
	down(0, c); slide(0, c, c + Vector2(200, 0)); up(0, c + Vector2(200, 0))
	check(place.pans == 0, "a drag from a site peg leaves the view where it is")
	tap(c)
	check(taps.size() == 1, "a tap on a site peg is a tap")
	view.peg = Rect2()
	await wait(0.4)

	# 5. pinch: zoom about the point between the fingers, no turn
	place.clear(); taps.clear()
	var a0 := c + Vector2(-80, 0); var b0 := c + Vector2(80, 0)
	down(0, a0); down(1, b0)
	slide2(a0, a0 + Vector2(-80, 0), b0, b0 + Vector2(80, 0))
	up(1, b0 + Vector2(80, 0)); up(0, a0 + Vector2(-80, 0))
	check(absf(place.zoom - 2.0) < 0.06, "a pinch from 160 to 320 px zooms by 2 (got %.3f)" % place.zoom)
	check(place.zoom_at_p.distance_to(c) < 12.0, "the zoom is about the point between the fingers (%s, fingers about %s)" % [str(place.zoom_at_p), str(c)])
	check(place.orbits == 0, "a pinch never turns the view (%d turns)" % place.orbits)
	check(place.pan.length() < 12.0 and taps.is_empty(), "a pinch about a fixed point barely slides (%s) and never taps" % str(place.pan))

	# 6. two fingers moving together slide the view; they used to turn it
	place.clear()
	down(0, a0); down(1, b0)
	slide2(a0, a0 + Vector2(30, 150), b0, b0 + Vector2(30, 150))
	up(0, a0 + Vector2(30, 150)); up(1, b0 + Vector2(30, 150))
	check(place.orbits == 0, "two fingers moving together never turn the view (%d turns)" % place.orbits)
	check(place.pan.distance_to(Vector2(30, 150)) < 14.0, "two fingers moving 30, 150 px slide the view with them (got %s)" % str(place.pan))
	check(absf(place.zoom - 1.0) < 0.02, "and do not zoom it (%.3f)" % place.zoom)

	# 7. a twist turns it, yaw only, and only a twist
	place.clear()
	down(0, a0); down(1, b0)
	var la := a0; var lb := b0
	for k in range(1, 16):
		var ang := deg_to_rad(3.0 * k); var pa := c - Vector2(cos(ang), sin(ang)) * 80.0; var pb := c + Vector2(cos(ang), sin(ang)) * 80.0
		move(0, la, pa); move(1, lb, pb); la = pa; lb = pb
	up(0, la); up(1, lb)
	var yaw := -place.orbit.x * WorldView.ORBIT_RAD_PX   # orbit_px: yaw -= x * 0.006
	check(place.orbits > 0 and yaw > deg_to_rad(28.0) and yaw <= deg_to_rad(45.5), "a 45 degree twist turns the view (%.1f deg of yaw)" % rad_to_deg(yaw))
	check(is_zero_approx(place.orbit.y), "a twist never tilts the view")
	check(place.zooms == 0, "a twist never zooms the view")
	view.twist_on = false; place.clear()
	down(0, a0); down(1, b0); la = a0; lb = b0
	for k in range(1, 16):
		var ang := deg_to_rad(3.0 * k); var pa := c - Vector2(cos(ang), sin(ang)) * 80.0; var pb := c + Vector2(cos(ang), sin(ang)) * 80.0
		move(0, la, pa); move(1, lb, pb); la = pa; lb = pb
	up(0, la); up(1, lb)
	check(place.orbits == 0, "with twist_on off nothing turns the view")
	view.twist_on = true

	# 8. a slide that crosses a card of the HUD goes on (the GUI used to hand the drag to the card)
	place.clear()
	var into := Vector2(panel.position.x + 170.0, panel.position.y + 60.0)
	var from := Vector2(panel.position.x - 220.0, into.y)
	down(0, from); slide(0, from, into, 20); up(0, into)
	check(place.pan.is_equal_approx(into - from), "a slide that ends over a HUD card moved the view all the way (%s of %s)" % [str(place.pan), str(into - from)])

	# 9. a pinch whose second finger lands on a HUD card is still a pinch
	place.clear()
	var f0 := Vector2(panel.position.x - 200.0, into.y)
	down(0, f0); down(1, into)
	check(view.gesture.count() == 2, "a second finger on a HUD card joins the first on the view (%d fingers)" % view.gesture.count())
	slide2(f0, f0 + Vector2(-100, 0), into, into + Vector2(100, 0))
	up(1, into + Vector2(100, 0)); up(0, f0 + Vector2(-100, 0))
	check(place.zoom > 1.3 and place.orbits == 0, "and the pair zooms (%.2f)" % place.zoom)

	# 10. but a second finger on a key is the key's, not the view's
	place.clear()
	down(0, c); down(1, key.position + key.size * 0.5)
	check(view.gesture.count() == 1, "a second finger on a key does not join the view's gesture")
	up(1, key.position + key.size * 0.5); up(0, c)
	print("== (a second finger on a key while one rests on the view pressed the key %d time(s))" % pressed[0])
	await wait(0.4)
	taps.clear(); pressed[0] = 0
	tap(key.position + key.size * 0.5)
	check(pressed[0] == 1 and taps.is_empty(), "a tap on a key presses it once and never reaches the view (%d presses, %d taps)" % [pressed[0], taps.size()])
	await wait(0.4)

	# 11. double tap on open ground puts the view back; not with a tool in hand, not on something, not with ALT
	place.clear(); taps.clear()
	tap(c); tap(c + Vector2(4, 3))
	check(place.resets == 1 and taps.size() == 2, "a double tap on open ground resets the view once (%d) and both taps still count (%d)" % [place.resets, taps.size()])
	await wait(0.4)
	place.clear(); view.tool_busy = func(): return true
	tap(c); tap(c)
	check(place.resets == 0, "with a tool in hand two quick taps are two taps, not a reset")
	view.tool_busy = Callable()
	await wait(0.4)
	view.peg = Rect2(c - Vector2(40, 40), Vector2(80, 80))
	tap(c); tap(c)
	check(place.resets == 0, "two quick taps on a site peg do not reset the view")
	view.peg = Rect2()
	await wait(0.4)
	tap(c); await wait(0.45); tap(c)
	check(place.resets == 0, "two taps 0.45 s apart are not a double tap")
	await wait(0.4)
	tap(c); tap(c + Vector2(120, 0))
	check(place.resets == 0, "two quick taps 120 px apart are not a double tap")
	await wait(0.4)

	# 12. ALT: a tap is the right button's click, once
	taps.clear(); view.extras.clear(); GridMobile.alt = true
	tap(c)
	check(taps.is_empty() and view.extras.size() == 1 and int(view.extras[0][1]) == MOUSE_BUTTON_RIGHT, "with ALT on a tap is one right click")
	GridMobile.alt = false
	await wait(0.4)

	# 13. the long press, once, and no tap after it
	taps.clear(); longs.clear(); place.clear()
	down(0, c); await wait(WorldView.LONG_S + 0.25); up(0, c)
	check(longs.size() == 1 and taps.is_empty(), "a finger resting %.2f s is one long press and no tap (%d, %d)" % [WorldView.LONG_S, longs.size(), taps.size()])
	longs.clear()
	down(0, c); slide(0, c, c + Vector2(90, 0)); await wait(WorldView.LONG_S + 0.2); up(0, c + Vector2(90, 0))
	check(longs.is_empty(), "a finger that slid is not a long press")

	# 14. a dialog over the game: nothing reaches the view, and a finger that was down is let go
	place.clear(); taps.clear()
	down(0, c); move(0, c, c + Vector2(40, 0))
	app.dialog = Node.new()
	move(0, c + Vector2(40, 0), c + Vector2(80, 0))
	check(view.gesture.count() == 0, "a dialog that opens lets go of the finger on the view")
	var had := place.pan
	move(0, c + Vector2(80, 0), c + Vector2(160, 0)); up(0, c + Vector2(160, 0))
	tap(c)
	check(place.pan == had and taps.is_empty(), "under a dialog the view takes no slide and no tap")
	app.dialog.free(); app.dialog = null
	await wait(0.4)

	# 15. the view keys: straight down, and back
	place.clear()
	view.view_top()
	check(view.view_is_top and place.orbit.y > 1000.0 and is_zero_approx(place.orbit.x), "Top tilts the view all the way down and does not turn it")
	view.view_reset()
	check(not view.view_is_top and place.resets == 1, "Reset gives the opening view back")

	# 16. a mouse is still a mouse: left-drag slides, right-drag turns, the wheel zooms, a click clicks
	place.clear(); taps.clear(); view.extras.clear()
	_mouse_drag(MOUSE_BUTTON_LEFT, c, c + Vector2(150, 0))
	check(place.pans > 0 and absf(place.pan.x - (150.0 - WorldView.TAP_PX)) < 2.0 and place.orbits == 0, "a mouse left-drag slides the view (%s)" % str(place.pan))
	place.clear()
	_mouse_drag(MOUSE_BUTTON_RIGHT, c, c + Vector2(150, 0))
	check(place.orbits > 0 and place.pans == 0, "a mouse right-drag turns the view")
	place.clear()
	var wh := InputEventMouseButton.new(); wh.button_index = MOUSE_BUTTON_WHEEL_UP; wh.pressed = true; wh.position = W(c); wh.global_position = W(c); wh.factor = 1.0; send(wh)
	check(place.zooms == 1 and place.zoom > 1.0, "the wheel zooms in")
	taps.clear()
	_mouse_drag(MOUSE_BUTTON_LEFT, c, c)
	check(taps.size() == 1, "a mouse click is one tap")
	# a mouse copy by itself (device -1) does nothing: the finger is what is read
	place.clear(); taps.clear()
	_mouse_drag(MOUSE_BUTTON_LEFT, c, c + Vector2(150, 0), InputEvent.DEVICE_ID_EMULATION)
	check(place.pans == 0 and taps.is_empty(), "the emulated mouse alone moves nothing and taps nothing")
	app.queue_free()
	await frames(2)

func _mouse_drag(btn: int, a: Vector2, b: Vector2, device := 0) -> void:
	var mask := MOUSE_BUTTON_MASK_LEFT if btn == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT
	var e := InputEventMouseButton.new(); e.device = device; e.button_index = btn; e.pressed = true; e.position = W(a); e.global_position = W(a); e.button_mask = mask; send(e)
	var last := a
	if a != b:
		for k in range(1, 11):
			var p := a.lerp(b, k / 10.0)
			var m := InputEventMouseMotion.new(); m.device = device; m.position = W(p); m.global_position = W(p); m.relative = W(p) - W(last); m.button_mask = mask; send(m); last = p
	var r := InputEventMouseButton.new(); r.device = device; r.button_index = btn; r.pressed = false; r.position = W(b); r.global_position = W(b); send(r)

# ---- the Career's district map ----------------------------------------------------------------------------------------------------------
class District extends District3D:
	var pan := Vector2.ZERO; var zoom := 1.0; var orbit := Vector2.ZERO; var resets := 0
	func pan_px(rel: Vector2) -> void: pan += rel
	func zoom_at(_sp: Vector2, f: float) -> void: zoom *= f
	func orbit_px(rel: Vector2) -> void: orbit += rel
	func reset_camera() -> void: resets += 1

class Map extends CareerMap:
	var hit := Rect2()
	func _process(_dt: float) -> void: pass
	func _draw() -> void: pass
	func _d3_mode() -> bool: return d3 != null
	func pick_at(p: Vector2) -> Dictionary: return {"type": "section", "id": "s1"} if hit.has_point(p) else {}

func _career_map() -> void:
	var d := District.new()   # never in the tree: nothing of the real place is built, the map only talks to it
	var m := Map.new(); m.d3 = d; m.position = Vector2(60, 80); m.size = Vector2(minf(900.0, VS.x - 120.0), minf(700.0, VS.y - 160.0)); root.add_child(m)
	var picks: Array = []; m.picked.connect(func(s): picks.append(s))
	await frames(2)
	var c := m.position + m.size * 0.5
	down(0, c); slide(0, c, c + Vector2(120, 60)); up(0, c + Vector2(120, 60))
	check(d.pan.is_equal_approx(Vector2(120, 60)) and d.orbit == Vector2.ZERO, "career map: one finger slides the district by its own travel, once (%s)" % str(d.pan))
	d.pan = Vector2.ZERO
	var a0 := c + Vector2(-70, 0); var b0 := c + Vector2(70, 0)
	down(0, a0); down(1, b0); slide2(a0, a0 + Vector2(-70, 0), b0, b0 + Vector2(70, 0)); up(0, a0 + Vector2(-70, 0)); up(1, b0 + Vector2(70, 0))
	check(absf(d.zoom - 2.0) < 0.06 and d.orbit == Vector2.ZERO, "career map: a pinch zooms (%.2f) and never turns" % d.zoom)
	d.zoom = 1.0; d.pan = Vector2.ZERO
	down(0, a0); down(1, b0); slide2(a0, a0 + Vector2(0, 120), b0, b0 + Vector2(0, 120)); up(0, a0 + Vector2(0, 120)); up(1, b0 + Vector2(0, 120))
	check(d.orbit == Vector2.ZERO and d.pan.distance_to(Vector2(0, 120)) < 14.0, "career map: two fingers together slide the district and never turn it (%s, turn %s)" % [str(d.pan), str(d.orbit)])
	await wait(0.4)
	m.hit = Rect2(m.size * 0.5 - Vector2(30, 30), Vector2(60, 60))
	tap(c)
	check(picks.size() == 1, "career map: a tap picks once (%d)" % picks.size())
	m.hit = Rect2()
	await wait(0.4)
	tap(c); tap(c)
	check(d.resets == 1, "career map: a double tap on nothing puts the view back")
	m.queue_free(); d.free()
	await frames(2)

# ---- chapter 3's card on a phone: its title row folds it --------------------------------------------------------------------------------
func _ch3_fold() -> void:
	var p := Ch3Panel.new()
	var was := CbLayout.kind; CbLayout.kind = "phone"
	var pos := Vector2(40, 10)
	var mb := InputEventMouseButton.new(); mb.device = InputEvent.DEVICE_ID_EMULATION; mb.button_index = MOUSE_BUTTON_LEFT; mb.pressed = true; mb.position = pos
	var st := InputEventScreenTouch.new(); st.index = 0; st.pressed = true; st.position = pos
	p._gui_input(mb); p._gui_input(st)   # what one finger sends a control: its mouse copy, then the touch
	check(p.collapsed, "chapter 3's card: one tap on its title row folds it (the mouse copy and the touch used to fold and unfold it)")
	p._gui_input(mb); p._gui_input(st)
	check(not p.collapsed, "and the next tap unfolds it")
	CbLayout.kind = was
	p.free()

# ---- the safe area ----------------------------------------------------------------------------------------------------------------------
class SafeApp extends Node:
	var root: Control
	var inset := Vector4.ZERO

func _safe_area() -> void:
	var S := GridSafe; S.quiet = true
	var C := S.CORNER
	var devices := [
		["2424x1080, hole left", Vector2(2424, 1080), 2.0, Vector4(152, 0, 0, 0)],
		["2424x1080 turned over, hole right", Vector2(2424, 1080), 2.0, Vector4(0, 0, 152, 0)],
		["2400x1080, hole left, bar right", Vector2(2400, 1080), 2.0, Vector4(120, 0, 126, 0)],
		["portrait 1080x2400, status and gesture bars", Vector2(1080, 2400), 2.0, Vector4(0, 96, 0, 48)],
		["tablet 2560x1600", Vector2(2560, 1600), 1.6, Vector4(0, 48, 0, 48)],
	]
	for d in devices:
		var win: Vector2 = d[1]; var k: float = d[2]; var ins: Vector4 = d[3]; var vw := win / k
		var safe := Rect2(ins.x, ins.y, win.x - ins.x - ins.z, win.y - ins.y - ins.w)
		var m := S.margins(win, vw, safe, C)
		var want := Vector4(maxf(ins.x / k, C.x), maxf(ins.y / k, C.y), maxf(ins.z / k, C.z), maxf(ins.w / k, C.w))
		check(m.is_equal_approx(want), "safe area, %s: margins %s, expected %s" % [d[0], str(m), str(want)])
		check(S.margins(win, vw, Rect2(), C) == C, "safe area, %s: (0,0,0,0) before the insets arrive is 'not known', not a full-width inset" % d[0])
		var turned := Rect2(ins.y, ins.x, win.y - ins.y - ins.w, win.x - ins.x - ins.z)
		check(S.margins(win, vw, turned, C) == C, "safe area, %s: the other orientation's rectangle is not used" % d[0])
		check(S.margins(win, vw, Rect2(0, 0, win.x * 3.0, win.y), C) == C, "safe area, %s: a rectangle larger than the window is not used" % d[0])
	# the shell's root, as a shell that trusted (0,0,0,0) would have put it: shifted right by the whole width. fit_with puts it back.
	var sa := SafeApp.new(); root.add_child(sa)
	sa.root = Control.new(); sa.root.set_anchors_preset(Control.PRESET_FULL_RECT); sa.add_child(sa.root)
	var win2 := Vector2(root.size)
	var k2 := win2.x / VS.x
	var bad := Vector4(0, 0, VS.x, VS.y)   # right = window width - 0, bottom = window height - 0
	sa.inset = bad; sa.root.offset_left = 0; sa.root.offset_top = 0; sa.root.offset_right = -bad.z; sa.root.offset_bottom = -bad.w
	var changed := S.fit_with(sa, win2, Rect2(), true)
	var rr := sa.root.get_global_rect()
	check(changed and rr.size.x > VS.x * 0.9 and rr.size.y > VS.y * 0.9 and rr.position.x <= C.x + 0.5, "safe area: a root squeezed off the screen by a zero rectangle is put back (%s)" % str(rr))
	check(S.sane(sa.inset, VS), "safe area: the repaired inset is one a screen can have (%s)" % str(sa.inset))
	# then the real answer arrives: a hole on the left, 6 % of the window wide
	var hole := roundf(win2.x * 0.06)
	changed = S.fit_with(sa, win2, Rect2(hole, 0, win2.x - hole, win2.y), true)
	rr = sa.root.get_global_rect()
	check(changed and absf(rr.position.x - maxf(hole / k2, C.x)) < 1.0 and absf(rr.end.x - (VS.x - C.z)) < 1.0, "safe area: the late inset moves the root clear of the hole (%s)" % str(rr))
	check(not S.fit_with(sa, win2, Rect2(hole, 0, win2.x - hole, win2.y), true), "safe area: a root that is right is left alone")
	sa.queue_free()

# ---- the first-run card -----------------------------------------------------------------------------------------------------------------
func _onboard() -> void:
	for touch in [true, false]:
		var pages := GridOnboard.pages(touch)
		check(pages.size() == 6, "first run: six pages")
		for p in pages:
			var n := str(p.b).split(" ", false).size()
			check(n <= 75 and n >= 12 and not str(p.b).begins_with("ONB_") and not str(p.t).begins_with("ONB_"), "first run: the page '%s' has its words, 75 at most (%d)" % [str(p.t), n])
	check(str(GridOnboard.pages(true)[4].b) != str(GridOnboard.pages(false)[4].b), "first run: a touch screen gets the finger words for the view")
	# a game under the card, to show that nothing reaches it
	app = App.new(); root.add_child(app)
	place = Place.new(); app.add_child(place)
	view = View.new(); view.app = app; view.look3d = place; app.add_child(view)
	taps.clear(); view.tapped.connect(func(p): taps.append(p))
	# the shell's root, inset as on a phone with a hole on the left and a gesture bar below
	var notch := Vector4(76.0, 6.0, 14.0, 30.0)
	app.root = Control.new(); app.root.set_anchors_preset(Control.PRESET_FULL_RECT); app.root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	app.root.offset_left = notch.x; app.root.offset_top = notch.y; app.root.offset_right = -notch.z; app.root.offset_bottom = -notch.w; app.add_child(app.root)
	await frames(2)
	var safe := app.root.get_global_rect()
	GridSettings._loaded = true; GridSettings._seen = {}
	var went := [0]
	check(GridOnboard.gate(app, func(): went[0] += 1), "first run: a new save gets the introduction before its first job")
	var card := GridOnboard.card
	await frames(3)
	check(went[0] == 0 and GridOnboard.is_open(), "first run: the job waits while the card is up")
	var tap_min := maxf(48.0, GridMobile.tap(card.host))
	var shots := OS.get_environment("TOUCH_SHOTS")
	for i in 6:
		await wait(0.3)
		var r := card.panel.get_global_rect()
		check(card.index == i, "first run: page %d is up (%d)" % [i + 1, card.index + 1])
		check(safe.grow(0.5).encloses(r), "first run, page %d: the card %s is inside the safe area %s" % [i + 1, str(r), str(safe)])
		for b in [card.skip_btn, card.back_btn, card.next_btn]:
			var br: Rect2 = b.get_global_rect()
			check(br.size.y >= tap_min - 0.5 and br.size.x >= tap_min - 0.5 and r.grow(0.5).encloses(br), "first run, page %d: the %s key is a finger's size (%s, at least %.0f) and on the card" % [i + 1, b.name, str(br.size), tap_min])
		check(card.next_btn.get_global_rect().end.y <= safe.end.y + 0.5, "first run, page %d: the keys do not scroll out of reach" % (i + 1))
		check(card.body.label_settings.font_size >= 16 and card.title.text != "" and card.body.text != "", "first run, page %d: has a title and text at 16 px or more" % (i + 1))
		if shots != "" and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%sonboard-%d.png" % [shots, i + 1])
		if i == 1:   # Back, by a finger, goes one page back
			tap(card.back_btn.get_global_rect().get_center()); await frames(2)
			check(card.index == 0, "first run: Back goes one page back")
			tap(card.next_btn.get_global_rect().get_center()); await frames(2)
			check(card.index == 1, "first run: Next goes one page on, not two (the tap is read once)")
		if i == 0:   # a finger on the game beside or under the card reaches nothing
			place.clear(); taps.clear()
			var beside := Vector2(safe.position.x + 20.0, safe.position.y + 20.0)
			tap(beside); down(0, beside); slide(0, beside, beside + Vector2(150, 80)); up(0, beside + Vector2(150, 80))
			check(taps.is_empty() and place.pans == 0, "first run: a finger beside the card reaches nothing of the game")
			check(card.index == 0 and GridOnboard.is_open(), "first run: and does not close or turn the card")
		tap(card.next_btn.get_global_rect().get_center())
		await frames(2)
	check(went[0] == 1 and not GridOnboard.is_open(), "first run: Start on the last page closes the card and the job begins, once (%d)" % went[0])
	check(GridSettings.seen(GridOnboard.KEY), "first run: the save remembers it")
	check(not GridOnboard.gate(app, func(): went[0] += 1) and went[0] == 2, "first run: the next new shift goes straight to the job")
	# Skip, Esc and Back close it; "How to play" opens it again without touching what is remembered
	var c2 := GridOnboard.open(app); var done := [0]; c2.finished.connect(func(sk): done[0] += 1 if sk else 100)
	await frames(3)
	tap(c2.skip_btn.get_global_rect().get_center()); await frames(2)
	check(done[0] == 1 and not GridOnboard.is_open(), "first run: Skip closes the card")
	var c3 := GridOnboard.open(app); await frames(2)
	check(c3.is_in_group("bm_back_modal") and c3.bm_back() and not GridOnboard.is_open(), "first run: Android's Back closes the card")
	app.queue_free()
	await frames(2)
