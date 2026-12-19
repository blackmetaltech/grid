extends SceneTree
## Phone and tablet truth (ui/grid_mobile.gd): the 3D tier and preset of a mobile GPU, the 48 dp floor, a finger's mouse events, Back passed on as
## Esc only when nothing else took it, and the background pause. No engine: GridMobile names no shell class, so this runs without the sidecar.
## The device itself (a real notch, a real Back gesture, frame times) is not covered here.
var fails := 0
var checks := 0
func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond: fails += 1; print("FAIL: ", msg)

class FakeApp extends Node:
	var started := true
	var speed := 2
	var cur := "home"
	var menu_ui: Node = null
	var saved := 0
	var esc := 0
	func modal(): return menu_ui
	func set_speed(v: int) -> void: speed = v
	func _autosave() -> void: saved += 1
	func _unhandled_key_input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE: esc += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	check(GridMobile.bm() != null, "the BM autoload is in the tree")
	var mobile := GridMobile.is_mobile()   # BM_FORCE_MOBILE=phone|tablet runs the mobile half on a desktop
	# 1. the tier: a phone or tablet is low whatever the driver and adapter say; a desktop keeps its own
	check(GridMobile.tier("high") == ("low" if mobile else "high"), "the tier of this run")
	var pp := GridMobile.render_preset("phone"); var pt := GridMobile.render_preset("tablet")
	check(float(pp.scale) < 1.0 and float(pp.scale) >= 0.5 and float(pt.scale) >= float(pp.scale) and float(pt.scale) < 1.0, "a phone renders 3D smaller than a tablet, both under 1")
	check(int(pp.msaa_max) <= Viewport.MSAA_2X and int(pt.msaa_max) <= Viewport.MSAA_2X, "MSAA 2x at most")
	check(int(pp.shadow_atlas) <= 2048, "a small shadow atlas")
	var vp := SubViewport.new(); root.add_child(vp)
	vp.msaa_3d = Viewport.MSAA_8X; vp.use_taa = true; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	var got := GridMobile.apply_render_preset(vp)
	if mobile:
		check(vp.msaa_3d <= Viewport.MSAA_2X and not vp.use_taa and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED, "mobile: the viewport loses 8x MSAA, TAA and FXAA")
		check(is_equal_approx(vp.scaling_3d_scale, float(GridMobile.render_preset(GridMobile.form()).scale)) and vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR, "mobile: bilinear 3D scale of the form")
	else:
		check(got.is_empty() and vp.msaa_3d == Viewport.MSAA_8X and vp.use_taa and is_equal_approx(vp.scaling_3d_scale, 1.0), "desktop: the viewport is not touched")
	vp.queue_free()
	# 2. targets: 0 on a desktop (callers keep their size), 48 dp on mobile, and a scaled UI root divides it
	var ui := Control.new(); root.add_child(ui)
	var half := Control.new(); half.scale = Vector2(2, 2); root.add_child(half)
	var inner := Control.new(); half.add_child(inner)
	if mobile:
		check(GridMobile.tap(ui) >= 48.0 * 0.25 and is_equal_approx(GridMobile.tap(ui), GridMobile.dp_in(ui, 48.0)), "mobile: tap is 48 dp")
		check(is_equal_approx(GridMobile.tap(inner) * 2.0, GridMobile.tap(ui)), "a UI root scaled 2x halves the figure in its own units")
	else:
		check(GridMobile.tap(ui) == 0.0, "desktop: no floor")
	var box := VBoxContainer.new(); root.add_child(box)
	var small := Button.new(); small.text = "×"; small.custom_minimum_size = Vector2(30, 30); box.add_child(small)
	var wide := Button.new(); wide.text = "Resume"; wide.custom_minimum_size = Vector2(0, 30); box.add_child(wide)  # lint-ok
	var free := Button.new(); free.text = "×"; free.custom_minimum_size = Vector2(30, 30); free.set_meta("tap_free", true); box.add_child(free)
	var placed := Button.new(); placed.custom_minimum_size = Vector2(80, 30); ui.add_child(placed)
	for c in [small, wide, free, placed]: GridMobile.floor_target(c)
	var t := GridMobile.tap(box)
	if mobile:
		check(small.custom_minimum_size.x >= t and small.custom_minimum_size.y >= t, "mobile: a glyph button is 48 dp both ways")
		check(wide.custom_minimum_size.y >= t and wide.custom_minimum_size.x == 0.0, "mobile: a text button is 48 dp high, its width its own")
	else:
		check(small.custom_minimum_size == Vector2(30, 30) and wide.custom_minimum_size == Vector2(0, 30), "desktop: sizes unchanged")
	check(free.custom_minimum_size == Vector2(30, 30), "tap_free opts out")
	check(placed.custom_minimum_size == Vector2(80, 30), "a hand-placed control keeps its size")
	# 3. a finger's mouse event
	var mb := InputEventMouseButton.new(); mb.button_index = MOUSE_BUTTON_LEFT; mb.pressed = true
	check(not GridMobile.from_touch(mb), "a mouse press is not a finger")
	mb.device = InputEvent.DEVICE_ID_EMULATION
	check(GridMobile.from_touch(mb), "an emulated press is a finger")
	check(not GridMobile.from_touch(InputEventKey.new()), "a key is not a finger")
	# 4. Back: Esc when nothing took it, nothing when something did
	var app := FakeApp.new(); root.add_child(app)
	await process_frame
	GridMobile.on_back(app)
	await process_frame; await process_frame; await process_frame
	check(app.esc == 1, "Back with nothing open becomes one Esc (got %d)" % app.esc)
	GridMobile.on_back(app)
	app.menu_ui = Node.new(); app.add_child(app.menu_ui)   # the shell opened (or closed) something for this Back in the same frame
	await process_frame; await process_frame; await process_frame
	check(app.esc == 1, "Back that the shell took is not sent again as Esc (got %d)" % app.esc)
	var s0 := GridMobile.back_sig(app); app.cur = "build"
	check(GridMobile.back_sig(app) != s0, "the signature sees a screen change")
	# 5. the background: the night stops and the job is saved on a phone; a desktop runs on
	var was_mute := AudioServer.is_bus_mute(0)
	GridMobile.on_focus_lost(app)
	if mobile:
		check(app.speed == 0, "mobile: the night stops in the background")
		check(AudioServer.is_bus_mute(0), "mobile: the sound is off in the background")
		GridMobile.on_focus_gained()
		check(AudioServer.is_bus_mute(0) == was_mute and app.speed == 0, "mobile: the sound returns, the night stays stopped")
	else:
		check(app.speed == 2 and app.saved == 0 and AudioServer.is_bus_mute(0) == was_mute, "desktop: losing focus changes nothing")
	AudioServer.set_bus_mute(0, true); GridMobile._muted = false
	GridMobile.on_focus_lost(app); GridMobile.on_focus_gained()
	check(AudioServer.is_bus_mute(0), "a bus the player muted stays muted")
	AudioServer.set_bus_mute(0, was_mute)
	print("MOBILE-TRUTH checks=%d" % checks)
	print("MOBILE-TRUTH OK" if fails == 0 else "MOBILE-TRUTH FAILED %d" % fails)
	quit(0 if fails == 0 else 1)
