class_name Breaker
extends Control
## The breaker (UI.md 5): a big knife-switch handle bottom-right, labelled "Run the night" / "Pause". Pull = app.set_speed(rate); pulling again
## pauses. Above it a row of three speed keys 1x / 2x / 4x (app speed levels 1 / 2 / 3; also + / -, D-pad up / down); 1.6 made them full-width keys,
## since the old knob's notches were a 16 px target. Glows sodium while the night runs. Always enabled: the engine decides.

signal toggled(running: bool)
const RATES := ["1×", "2×", "4×"]
var app: CbApp
var rate := 2                 ## 1..3 (1x / 2x / 4x), remembered while paused; a bench level's night starts at 2x
var _level := ""
var _speed_rect := Rect2()    ## the row of speed keys (1x 2x 4x): each key a third of it
var _pos := 0.0               ## lever position 0 (off) .. 1 (on), eased
var _hover := false
var _plate := Rect2()

func _init() -> void:
	TrayStrings.load_strings()
	custom_minimum_size = Vector2(210, 196); mouse_filter = Control.MOUSE_FILTER_STOP; focus_mode = CbKit.focus_mode()
	mouse_exited.connect(func(): _hover = false; queue_redraw())
	tooltip_text = TranslationServer.translate("BREAKER_KEYS")   # the keyboard is not shown anywhere else: Space runs, + / − change the speed, . steps once

func running() -> bool: return app != null and app.speed > 0
## After a lost job the handle restarts it (play-testers were stranded with a "Run the night" lever that did nothing).
func lost() -> bool: return app != null and app.b != null and str(app.b.g.get("status", "")) == "lost"
func label_text() -> String:
	if lost(): return TranslationServer.translate("BREAKER_RETRY")
	if running(): return TranslationServer.translate("BREAKER_PAUSE")
	if is_evening_shift(): return TranslationServer.translate("BREAKER_RUN_EVENING")
	return TranslationServer.translate("BREAKER_RUN_NIGHT" if is_night_shift() else "BREAKER_RUN_DAY")
## A job that opens between 15:00 and 18:00 (L05 at 16:00) runs into the evening peak.
func is_evening_shift() -> bool:
	if app == null or app.b == null: return false
	var ls = app.b.g.get("levelStart")
	if ls == null: return false
	var mins := fposmod(float(ls) * 15.0, 1440.0)
	return mins >= 900.0 and mins < 1080.0

## The level's verb: a shift that starts from 18:00 through the small hours is a night, anything else a day.
func is_night_shift() -> bool:
	if app == null or app.b == null: return true
	if _full_day: return false   # 1.12 a run of 20 h or more is a day whatever the hour it starts (L20 starts at 00:00)
	var ls = app.b.g.get("levelStart")
	if ls == null: return true
	var mins := fposmod(float(ls) * 15.0, 1440.0)
	return mins >= 1080.0 or mins < 300.0
func rate_text() -> String: return RATES[clampi(rate, 1, 3) - 1]

## Pull the handle: run at the chosen rate, or pause.
func toggle() -> void:
	if app == null or not app.started: return
	if lost():
		var lid := str((app.b.q("levelInfo") as Dictionary).get("id", ""))
		if lid != "": ShiftReport._retry(app, lid, "")   # same as the report's Retry: the design stays on the table
		return
	if running(): app.set_speed(0)
	else: app.set_speed(rate)
	app.sfx("breaker_close" if running() else "breaker_open")
	toggled.emit(running()); queue_redraw()

func cycle_rate() -> void: set_rate(rate % 3 + 1)

## Keyboard + / - and pad D-pad up / down.
func step_rate(d: int) -> void: set_rate(clampi(rate + d, 1, 3))

func set_rate(r: int) -> void:
	var was := rate
	rate = clampi(r, 1, 3)
	if rate != was and app != null: app.sfx("speed")   # 1.7: a detent click when the speed changes
	if running(): app.set_speed(rate)
	queue_redraw()

## A new level resets the knob to the default: 2x on a bench level or any run of <= 10 h (L05's evening), 1x on full days.
func sync() -> void:
	if app != null and app.started and app.b != null:
		var li = app.b.q("levelInfo"); var id: String = str(li.get("id", "")) if li is Dictionary and li.get("active", false) else ""
		if id != _level:
			_level = id
			_full_day = li is Dictionary and li.get("horizonBlocks") != null and int(li.get("horizonBlocks")) >= 80
			if id != "": rate = 2 if str(li.get("kind", "")) == "bench" or (li.get("horizonBlocks") != null and int(li.get("horizonBlocks")) <= 60) else 1   # short runs (bench nights, L05 evening, L29 night) start at 2x
	if app != null and app.speed > 0: rate = clampi(app.speed, 1, 3)
	queue_redraw()

var _pad_seen := false
var _full_day := false
func _process(dt: float) -> void:
	if CbKit.pad_mode != _pad_seen: _pad_seen = CbKit.pad_mode; queue_redraw()
	var goal := 1.0 if running() else 0.0
	if _pos != goal:
		_pos = move_toward(_pos, goal, dt * (1.0 / 0.18 if not CbSettings.reduced_motion else 100.0)); queue_redraw()
	elif running() and not CbSettings.reduced_motion: queue_redraw()   # glow breathes

## The control's size: the glass look has no lever to make room for, so it is a third lower (GridChrome.layout sets `size` from this).
const SIZE_CLASSIC := Vector2(210, 196)
const SIZE_GLASS := Vector2(210, 150)
func fit() -> void:
	var want := SIZE_GLASS if GridTheme.look2 else SIZE_CLASSIC
	if custom_minimum_size != want: custom_minimum_size = want; queue_redraw()

func _layout_rects() -> void:
	var w := size.x; var h := size.y
	_plate = Rect2(Vector2(6, 4), Vector2(w - 12, h - 8))
	_speed_rect = Rect2(Vector2(14.0, 10.0), Vector2(w - 28.0, 60.0))
	if GridTheme.look2: _speed_rect = Rect2(Vector2(10.0, 4.0), Vector2(w - 20.0, 60.0))   # glass: a quiet row of three words; the target keeps its 60 px (48 on a phone, where the control is drawn at 0.8)

## The speed key under a point (0..2), or -1.
func _key_at(p: Vector2) -> int:
	if not _speed_rect.has_point(p): return -1
	return clampi(int((p.x - _speed_rect.position.x) / (_speed_rect.size.x / 3.0)), 0, 2)

func _key_rect(k: int) -> Rect2:
	var kw := _speed_rect.size.x / 3.0
	return Rect2(_speed_rect.position + Vector2(kw * k + 3.0, 0.0), Vector2(kw - 6.0, _speed_rect.size.y))

func _gui_input(e: InputEvent) -> void:
	_layout_rects()
	if e is InputEventMouseMotion:
		var hv: bool = _plate.has_point((e as InputEventMouseMotion).position)
		if hv != _hover: _hover = hv; queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = (e as InputEventMouseButton).position
		var key := _key_at(p)
		if key >= 0: set_rate(key + 1)   # a click on a speed key picks that speed
		else: toggle()
		accept_event()
	elif has_focus() and e.is_action_pressed("ui_accept"): toggle(); accept_event()
	elif has_focus() and e.is_action_pressed("ui_up"): step_rate(1); accept_event()
	elif has_focus() and e.is_action_pressed("ui_down"): step_rate(-1); accept_event()

func _pt(c: Vector2, r: float, deg: float) -> Vector2: return c + Vector2(sin(deg_to_rad(deg)), -cos(deg_to_rad(deg))) * r

## Glass (LOOK2, 12-19 interface pass): one pane, one action. The speed is three plain words, the chosen one sodium with a short rule under it;
## Run is the screen's one filled key (sodium, dark text). While the job runs it turns into a quiet outline that reads Pause, so the fill always
## means "this is the next thing to press". No lever, no green field, no boxed keys: same rects, same clicks.
func _draw_glass() -> void:
	var on := running(); var w := size.x; var h := size.y
	var pane := GridTheme.glass_sb(0.72, 4, 0.0)
	if has_focus(): pane.border_color = GridTheme.SODIUM; pane.set_border_width_all(2)
	draw_style_box(pane, _plate)
	var mf := GridTheme.font("mono"); var msz := GridTheme.fs(17)
	for k in 3:
		var kr := _key_rect(k); var sel := k == rate - 1
		var tl: String = RATES[k]; var kw := mf.get_string_size(tl, HORIZONTAL_ALIGNMENT_LEFT, -1, msz)
		var base := Vector2(kr.get_center().x - kw.x * 0.5, kr.get_center().y + msz * 0.35)
		GridText.ds(self, mf, base, tl, HORIZONTAL_ALIGNMENT_LEFT, -1, msz, GridTheme.SODIUM if sel else GridTheme.G_DIM)
		if sel: draw_line(Vector2(base.x - 2.0, base.y + 7.0), Vector2(base.x + kw.x + 2.0, base.y + 7.0), GridTheme.SODIUM, 2.0)
	var run_r := Rect2(Vector2(14.0, _speed_rect.end.y + 6.0), Vector2(w - 28.0, h - _speed_rect.end.y - 20.0))
	var rsb := StyleBoxFlat.new(); rsb.set_corner_radius_all(4); rsb.anti_aliasing = true
	var primary := not on
	if primary: rsb.bg_color = GridTheme.SODIUM.lightened(0.12) if _hover else GridTheme.SODIUM
	else: rsb.bg_color = Color(GridTheme.SODIUM, 0.10 if _hover else 0.04); rsb.border_color = Color(GridTheme.SODIUM, 0.8); rsb.set_border_width_all(1)
	draw_style_box(rsb, run_r)
	var ink := GridTheme.NIGHT if primary else GridTheme.SODIUM
	var f := GridTheme.font("semi"); var fsz := GridTheme.fs(19); var lt := label_text()
	var lw := f.get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	while lw > run_r.size.x - 44.0 and fsz > GridTheme.fs(16): fsz -= 1; lw = f.get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var gx := run_r.get_center().x - (lw + 22.0) * 0.5; var cy := run_r.get_center().y
	if CbKit.pad_mode: _pad_glyph(Vector2(gx + 6.0, cy), "X")
	elif on: draw_rect(Rect2(gx, cy - 7.0, 4.5, 14.0), ink); draw_rect(Rect2(gx + 8.0, cy - 7.0, 4.5, 14.0), ink)
	elif lost(): draw_arc(Vector2(gx + 6.0, cy), 6.5, deg_to_rad(40.0), deg_to_rad(330.0), 16, ink, 2.2, true)
	else: draw_colored_polygon(PackedVector2Array([Vector2(gx, cy - 8.0), Vector2(gx + 13.0, cy), Vector2(gx, cy + 8.0)]), ink)
	GridText.ds(self, f, Vector2(gx + 22.0, cy + fsz * 0.35), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, ink)

func _draw() -> void:
	_layout_rects()
	if GridTheme.look2: _draw_glass(); return
	var on := running(); var w := size.x; var h := size.y; var l2 := GridTheme.look2
	var breathe := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.004) if on else 0.0
	if on and not l2:
		for i in 5: draw_rect(_plate.grow(8.0 - i * 1.5), Color(GridTheme.SODIUM, (0.05 + 0.04 * breathe) * (i + 1) * 0.5), false, 3.0)
	draw_style_box(GridTheme.ink_sb(0.96, 10, 0.0), _plate)
	var edge := StyleBoxFlat.new(); edge.draw_center = false; edge.border_color = GridTheme.SODIUM if (on or has_focus()) else (Color(GridTheme.HAIR, 0.5) if l2 and _hover else (GridTheme.HAIR if l2 else Color(GridTheme.SODIUM_DIM, 0.55 if _hover else 0.35))); edge.set_border_width_all(2 if has_focus() else 1); edge.set_corner_radius_all(4 if l2 else 10)
	draw_style_box(edge, _plate)
	var screws := [Vector2(18, 16), Vector2(w - 18, 16), Vector2(w - 18, h - 16)]
	if not CbKit.pad_mode: screws.append(Vector2(18, h - 16))
	for s in ([] if l2 else screws):   # screws
		draw_circle(s, 4.0, GridTheme.NIGHT); draw_line(s + Vector2(-2.5, 1.5), s + Vector2(2.5, -1.5), GridTheme.SODIUM_DIM, 1.2)
	# 1.12 the run panel: its own green-edged field under a rule, so a click meant for Run does not land on a speed key (a tester's did)
	var run_r := Rect2(Vector2(12.0, _speed_rect.end.y + 12.0), Vector2(w - 24.0, h - _speed_rect.end.y - 20.0))
	draw_line(Vector2(16.0, _speed_rect.end.y + 6.0), Vector2(w - 16.0, _speed_rect.end.y + 6.0), GridTheme.HAIR if l2 else Color(GridTheme.SODIUM_DIM, 0.5), 1.0)
	var rsb := StyleBoxFlat.new(); rsb.set_corner_radius_all(4 if l2 else 8); rsb.bg_color = Color(GridTheme.GOOD, 0.10 if not on else 0.04)
	rsb.border_color = Color(GridTheme.GOOD, 0.85 if not on else 0.35); rsb.set_border_width_all(1 if l2 else 2)
	draw_style_box(rsb, run_r)
	# knife switch: slot, pivot at the bottom, blade swings between OFF (leaning left) and ON (leaning right)
	var pv := Vector2(w * 0.29, h - 56.0)
	draw_rect(Rect2(pv + Vector2(-34, -4), Vector2(68, 10)), GridTheme.NIGHT, true)
	draw_rect(Rect2(pv + Vector2(-34, -4), Vector2(68, 10)), Color(GridTheme.SODIUM_DIM, 0.4), false, 1.0)
	var ang := lerpf(-34.0, 34.0, _pos); var tip := _pt(pv, 66.0, ang)
	for t in [Vector2(-30, -2), Vector2(30, -2)]: draw_circle(pv + t, 5.0, GridTheme.COPPER)
	draw_line(pv + Vector2(1.5, 1.5), tip + Vector2(1.5, 1.5), Color(0, 0, 0, 0.35), 8.0, true)
	draw_line(pv, tip, GridTheme.COPPER.lightened(0.15) if on else GridTheme.COPPER.darkened(0.2), 7.0, true)
	var grip := GridTheme.SODIUM if on else GridTheme.SODIUM_DIM
	draw_circle(tip, 13.0, GridTheme.NIGHT); draw_circle(tip, 10.0, grip)
	draw_circle(tip + Vector2(-3, -3), 3.0, Color(1, 1, 1, 0.35))
	draw_circle(pv, 7.0, GridTheme.NIGHT); draw_circle(pv, 3.0, GridTheme.SODIUM_DIM)
	# speed keys (top): 1× 2× 4×, the chosen one lit; each is a third of the plate's width and 60 px tall
	var mf := GridTheme.font("mono"); var msz := GridTheme.fs(18)
	for k in 3:
		var kr := _key_rect(k); var sel := k == rate - 1
		var sb := StyleBoxFlat.new(); sb.set_corner_radius_all(4 if l2 else 8); sb.bg_color = Color(GridTheme.SODIUM, 0.22) if sel else Color(GridTheme.NIGHT, 0.55)
		sb.border_color = GridTheme.SODIUM if sel else (GridTheme.HAIR if l2 else Color(GridTheme.SODIUM_DIM, 0.55 if _hover else 0.35)); sb.set_border_width_all(2 if sel and not l2 else 1)
		draw_style_box(sb, kr)
		var tl: String = RATES[k]; var kw := mf.get_string_size(tl, HORIZONTAL_ALIGNMENT_LEFT, -1, msz)
		GridText.ds(self, mf, Vector2(kr.get_center().x - kw.x * 0.5, kr.get_center().y + msz * 0.35), tl, HORIZONTAL_ALIGNMENT_LEFT, -1, msz, GridTheme.SODIUM if sel else Color(GridTheme.TEXT, 0.75))
	# label
	var f := GridTheme.font(GridTheme.skin_font("title")); var fsz := GridTheme.fs(22); var lt := label_text()
	var lw := f.get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
	var lx := (w - lw.x) * 0.5 + (12.0 if CbKit.pad_mode else 0.0)
	GridText.ds(self, f, Vector2(lx, h - 12.0), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, GridTheme.SODIUM if on else GridTheme.GOOD.lightened(0.25))
	if CbKit.pad_mode: _pad_glyph(Vector2(lx - 17.0, h - 18.0), "X")

## A round controller button glyph ("X"): shown while the last input was a pad.
func _pad_glyph(c: Vector2, t: String) -> void:
	draw_circle(c, 10.0, Color("#2E5FD0")); draw_arc(c, 10.0, 0.0, TAU, 20, Color(1, 1, 1, 0.7), 1.4)
	var f := GridTheme.font("semi"); var z := GridTheme.fs(13); var tw := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z)
	GridText.ds(self, f, c + Vector2(-tw.x * 0.5, z * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color.WHITE)
