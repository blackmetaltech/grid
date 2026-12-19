class_name GridMobile
extends RefCounted
## Phones and tablets: what GRID adds on top of the shell's own phone layout (CbLayout, the safe-area inset of the UI root) with the BLACKMETAL
## kit (the BM autoload, addons/blackmetal). Nothing here names a shell class, so tests/mobile_truth.gd runs without the engine.
##   - targets: 48 dp at least for every button and text field (`tap`, `floor_target`), measured through whatever scale the UI root has
##   - a finger for the right mouse button: a hold of HOLD_S (the stages' fine steps, ui/ch4/ch4_base.gd) and the ALT switch of the HUD (`alt`)
##   - Android's Back: BM.back_requested, passed on as Esc when the shell did not act on it itself (`setup`)
##   - the app in the background: the night stops, the job is saved, the sound is off until it is back
##   - the 3D look: the low tier and a smaller picture (`render_preset`)
const TARGET_DP := 48.0
const HOLD_S := 0.55             ## the world's long press (WorldView.LONG_S)

static var alt := false          ## the HUD's ALT switch is on: a tap counts as a right click until it is switched off
static var _muted := false       ## the master bus was muted here (never unmute what the player muted)
static var _floor_on := false

## The BM autoload, or null in a run without it. Read from the tree, never by name: a script run with -s is compiled before the autoloads exist.
static func bm() -> Node:
	var ml := Engine.get_main_loop()
	return (ml as SceneTree).root.get_node_or_null("BM") if ml is SceneTree else null

## A phone or tablet (BM.is_mobile(): Android, iOS, or BM_FORCE_MOBILE on a desktop).
static func is_mobile() -> bool:
	var b := bm()
	if b != null: return bool(b.is_mobile())
	return OS.has_feature("android") or OS.has_feature("ios") or OS.get_environment("BM_FORCE_MOBILE") not in ["", "0"]

## "phone", "tablet" or "desktop" (BM.form()).
static func form() -> String:
	var b := bm()
	if b != null: return str(b.form())
	return "phone" if is_mobile() else "desktop"

## A mouse event that a finger made (the engine's emulation), not a mouse: a tablet with a mouse keeps its right button.
static func from_touch(e: InputEvent) -> bool:
	return e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION

## A length in dp as `ui` measures it: BM.dp() gives viewport pixels, and the shell may scale its UI root on top of the window's stretch.
static func dp_in(ui: Control, dp: float) -> float:
	var b := bm()
	var px: float = dp * (float(b.dp()) if b != null else 1.0)
	if ui != null and ui.is_inside_tree():
		var sc := ui.get_global_transform().get_scale()
		px /= maxf(0.05, minf(absf(sc.x), absf(sc.y)))
	return px

## The least side of a touch target in the units of `ui`: 48 dp on a phone or tablet, 0 on a desktop (callers keep their own size with maxf).
static func tap(ui: Control = null) -> float:
	return dp_in(ui, TARGET_DP) if is_mobile() else 0.0

## A button or a text field never smaller than a finger: its height, and its width too when it is a glyph ("×", "☰").
## Only inside containers. A control with the meta "tap_free" is left alone; so is anything of the kit (BmSavesPanel sizes its own).
static func floor_target(c: Control) -> void:
	if not is_mobile() or c == null or not c.is_inside_tree() or c.has_meta("tap_free"): return
	if not (c is BaseButton or c is LineEdit): return
	var p := c.get_parent()
	if not (p is Container) or p is SpinBox or p is ColorPicker: return   # a container makes the room; a hand-placed control keeps the size its panel drew for it
	var n: Node = c
	while n != null:
		var s = n.get_script()
		if s is Script and str((s as Script).resource_path).begins_with("res://addons/blackmetal/"): return
		n = n.get_parent()
	var t := tap(c)
	if c.custom_minimum_size.y < t: c.custom_minimum_size.y = t
	if c is Button and (c as Button).text.strip_edges().length() <= 2 and (c as Button).icon == null and c.custom_minimum_size.x < t: c.custom_minimum_size.x = t

## Every button and text field that enters the tree from now on gets `floor_target` (after its builder has set its own size).
static func floor_all(tree: SceneTree) -> void:
	if _floor_on or not is_mobile(): return
	_floor_on = true
	tree.node_added.connect(func(n: Node):
		if n is BaseButton or n is LineEdit:
			(func(id: int): var c = instance_from_id(id); if c is Control: floor_target(c)).call_deferred(n.get_instance_id()))

# ---- the 3D look ------------------------------------------------------------------------------------------------------------------
## The 3D tier of a phone or tablet: "low" (no shadows, no glow, no SSAO, no dynamic town lights, a quarter of the lamps; see world3d/). Not measured
## on a device yet: the debug build prints CB_FPS and FRAMETIME lines for that.
static func tier(desktop_tier: String) -> String: return "low" if is_mobile() else desktop_tier

## What the viewport gets on top of the low tier: a smaller 3D picture scaled up bilinearly (a phone has more pixels than its GPU can shade),
## MSAA 2x at most, small shadow atlases for the few lights that still cast.
static func render_preset(form_: String) -> Dictionary:
	return {"scale": 0.7 if form_ == "phone" else 0.8, "msaa_max": Viewport.MSAA_2X, "shadow_atlas": 1024}

## Applied once at start. A value the launcher's profile gave (BM.settings: render_scale, shadows) is kept.
static func apply_render_preset(vp: Viewport) -> Dictionary:
	if not is_mobile() or vp == null: return {}
	var b := bm(); var given: Dictionary = b.settings if b != null else {}
	var p := render_preset(form())
	if not given.has("render_scale"):
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = float(p.scale)
	vp.msaa_3d = mini(vp.msaa_3d, int(p.msaa_max)) as Viewport.MSAA
	vp.msaa_2d = mini(vp.msaa_2d, int(p.msaa_max)) as Viewport.MSAA
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_taa = false
	vp.use_debanding = false
	vp.positional_shadow_atlas_size = mini(vp.positional_shadow_atlas_size, int(p.shadow_atlas)) if vp.positional_shadow_atlas_size > 0 else 0
	if not given.has("shadows") and DisplayServer.get_name() != "headless": RenderingServer.directional_shadow_atlas_set_size(int(p.shadow_atlas), true)
	return p

# ---- Back, and the app in the background ------------------------------------------------------------------------------------------
## Wires the kit's signals to the game. `app` is the shell's app node (main.gd); read through get() and has_method(), never by type.
static func setup(app: Node) -> void:
	var b := bm()
	if b == null or app == null: return
	b.back_requested.connect(func(): if is_instance_valid(app): on_back(app))
	b.focus_lost.connect(func(): if is_instance_valid(app): on_focus_lost(app))
	b.focus_gained.connect(func(): on_focus_gained())
	floor_all(app.get_tree())
	var p := apply_render_preset(app.get_viewport())
	if is_mobile(): print("GRID mobile form=%s dp=%.2f tap=%.0f preset=%s" % [form(), float(b.dp()), tap(), str(p)])

## Everything Back can change, as one value: an open dialog, the menu, the screen, a tool in hand, an open tag, the focus.
static func back_sig(app: Node) -> Array:
	var sig: Array = []
	var m = app.call("modal") if app.has_method("modal") else null
	sig.append(m.get_instance_id() if is_instance_valid(m) else 0)
	var mu = app.get("menu_ui")
	sig.append(mu.get_instance_id() if is_instance_valid(mu) else 0)
	sig.append(str(app.get("cur"))); sig.append(str(app.get("started")))
	var r = app.get("root")
	sig.append(r.get_child_count() if is_instance_valid(r) and r is Node else 0)
	var ch = app.get("chrome")
	if is_instance_valid(ch):
		for k in ["tray", "rtray", "gtray"]:
			var t = ch.get(k)
			sig.append(str(t.get("mode")) if is_instance_valid(t) else "")
		var tg = ch.get("tags")
		sig.append(tg.is_open() if is_instance_valid(tg) and tg.has_method("is_open") else false)
	var fo: Control = app.get_viewport().gui_get_focus_owner() if app.is_inside_tree() else null
	sig.append(fo.get_instance_id() if fo != null else 0)
	return sig

## Android's Back with no kit panel open. The shell hears the same notification after the kit (autoloads come first in the tree) and closes its
## own dialogs and menus for it. So wait one frame: when nothing has changed by then, Back becomes Esc, which the shell and GRID already
## understand everywhere (close the dialog, put the tool down, close the tag, open the pause menu). Back never quits the game.
static func on_back(app: Node) -> void:
	var before := back_sig(app)
	await app.get_tree().process_frame
	if not is_instance_valid(app) or not app.is_inside_tree(): return
	if back_sig(app) != before: return
	press_escape()

static func press_escape() -> void:
	for down in [true, false]:
		var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = down
		Input.parse_input_event(e)

## The app left the foreground (another app, the home screen, a call). A phone may kill it there: the night stops, the job is written before the kit
## snapshots the saves (ui/grid_settings.gd writes progress whenever it changes), and the sound is off. A desktop keeps running behind another window, as before.
static func on_focus_lost(app: Node) -> void:
	if not is_mobile(): return
	var b := bm()
	if app.get("started") == true:
		if int(app.get("speed")) > 0 and app.has_method("set_speed"):
			app.call("set_speed", 0)
			var ch = app.get("chrome")
			if is_instance_valid(ch) and ch.has_method("refresh"): ch.call("refresh")
		if (b == null or not b.quiet) and app.has_method("_autosave"): app.call("_autosave")
	if not AudioServer.is_bus_mute(0): AudioServer.set_bus_mute(0, true); _muted = true

## Back in the foreground: the sound returns; the night stays stopped (the breaker shows it) until the player runs it again.
static func on_focus_gained() -> void:
	if _muted: AudioServer.set_bus_mute(0, false); _muted = false
