class_name Ch4Base
extends Control
## Chapter 4's stages share this base: an opaque stage drawn by the subclass, the bottom panel in the tray slot (chips, steppers, the paper price tag), taps and
## drags on the panel and on stage items, and the lock while the clock runs. Display and input only: every number is the engine's `ch4Status`, every change is an
## engine action. Cute mode: the faces are happy exactly when the engine says the numbers are in band.
const M := 14.0
const PANEL_H := 184.0

var app: CbApp
var q: Dictionary = {}          ## ch4Status
var kit: Dictionary = {}        ## ch4Kit
var scenario := ""              ## "l10" .. "l13", set by the subclass
var panel := Rect2()
var hits: Array = []            ## {rect, kind: "chip"|"step"|"item"|"slider", id, arg ...}
var hover := ""
var drag_id := ""
var _t := 0.0
var _pan := Vector2.ZERO        ## phone: the stage is a 1366 x 768 canvas panned under the HUD and above the panel
var _collapsed := false          ## phone: the panel folded to its title bar
var _sc := 1.0                   ## phone: the panel is laid out 660 wide and drawn scaled to the slot
var _p0 := Vector2.ZERO          ## screen top-left of the panel
var _panning := false
var _pan_set := false
var _hold := {}                  ## a finger is down on a hit and has not acted yet: {h, p, t, at}. A tap acts at the release, a hold of GridMobile.HOLD_S as the right button
const PANEL_VW := 660.0
const HUD_BOTTOM := 70.0

static func T(key: String) -> String: return TranslationServer.translate(key)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GridUi.load_strings(); TrayStrings.load_strings()

## The classic flat stage on a phone (a panned canvas and a scaled panel). In glass a phone has the same card and settings as a desk, only bigger to the finger: _ph3().
func _phone() -> bool: return CbLayout.kind == "phone" and not _look3()
func _ph3() -> bool: return CbLayout.kind == "phone" and _look3()

## The 3D place (world3d/stage3d.gd) is showing: this stage keeps only its charts and its panel, in glass, and hangs chips on the place's anchors.
static var force3 := false      ## headless tests: the glass layout without the 3D place
func _look3() -> bool:
	if force3: return true
	var w = app.get("grid_world") if app != null else null
	return w != null and w.look3d != null and w.look3d.visible and w.look3d is Stage3D

## In 3D only the panel (and what the stage lists in _extra_hit_rects: the houses' taps) takes the mouse; drags elsewhere reach the world and turn the camera.
func _has_point(p: Vector2) -> bool:
	if not _look3(): return Rect2(Vector2.ZERO, size).has_point(p)
	if panel.grow(4.0).has_point(p) or _tag_rect().has_point(p) or _fold_rect().has_point(p): return true
	if GridTheme.charts_folded and not _exam_sheet(): return false
	if _key_live() and (_key_rect() if _ph3() else _key_link()).has_point(p): return true   # a phone scrolls the numbers with a finger
	for r in _stage_rects(): if (r as Rect2).has_point(p): return true
	return false

## An exam job (L27, L36) keeps its exam sheet when the charts fold: the sheet is the job (1128c, like WO-18's).
func _exam_sheet() -> bool: return false

## The rects of the stage that take the mouse in 3D (charts that are controls: none today; L10's houses).
func _stage_rects() -> Array: return []

func _fold_rect() -> Rect2: return Rect2()

# ---- glass charts (12-24): one figure, one chart ----------------------------------------------------------------------------------
## With the charts open a job shows its deciding chart at the left and, at the right, one card with the one figure that decides it. Everything else a job
## can tell (tables, formulas, second charts) is behind the card's link.
const KEY_W := 348.0
const KEY_H := 138.0
const PH_TOP := 90.0
var _kscroll := 0.0     ## a phone: how far the numbers are scrolled in the card
var _kscroll_max := 0.0
## Where the job's chart stands: `def` on a desk, inside the card on a phone (where the link swaps it for the numbers: _chart_on).
func _crect(def: Rect2) -> Rect2:
	if not _ph3(): return def
	var r := _key_rect(); return Rect2(r.position + Vector2(0.0, 96.0), Vector2(r.size.x, r.size.y - 96.0 - 38.0))
func _has_chart() -> bool: return true
func _chart_on() -> bool: return not (_ph3() and _rest)
var _rest := false      ## the card's link is open
func _has_key() -> bool: return false
func _key_rect() -> Rect2:
	if _ph3():   # a phone: the card stands at the left, between the job's title and the radio; the figure, its limit, the chart and the link are all in it
		var ch = app.get("chrome"); var bot := size.y - 150.0
		if ch != null and ch.radio != null and ch.radio.visible: bot = ch.radio.position.y - 8.0
		return Rect2(Vector2(M, PH_TOP), Vector2(minf(400.0, size.x * 0.36), clampf(bot - PH_TOP, 200.0, 360.0) if _has_chart() or _rest else 134.0))
	return Rect2(Vector2(_right() - KEY_W - M, TOP), Vector2(KEY_W, KEY_H))
func _key_link() -> Rect2:
	var r := _key_rect(); return Rect2(Vector2(r.position.x + 6.0, r.end.y - 38.0), Vector2(KEY_W - 12.0, 32.0))
func _key_live() -> bool: return _has_key() and _look3() and not _phone() and not GridTheme.charts_folded

## Draws the card: a dim label, the figure (green or red once it is judged; `ok` null = plain), what it is held against, the link, and the lines behind it
## ([text, colour] pairs). Returns the card's rect, so a stage can stand its second chart under it.
func _key(label: String, value: String, of: String, ok = null, lines := []) -> Rect2:
	var r := _key_rect(); var f := GridTheme.font("sans"); var fz := GridTheme.fs(16); var wd := r.size.x - 28.0
	var room := panel.position.y - 12.0 - r.end.y; var shown: Array = []; var th := 0.0; var ph := _ph3()
	if ph and _rest:   # the numbers take the chart's place and scroll under the finger
		var cr := _crect(Rect2()); var y := cr.position.y - _kscroll; var tot := 0.0
		for ln in lines:
			var h1: float = f.get_multiline_string_size(str(ln[0]), HORIZONTAL_ALIGNMENT_LEFT, wd, fz).y
			if y >= cr.position.y - 1.0 and y + h1 <= cr.end.y + 1.0: GridText.dm(self, f, Vector2(r.position.x + 14.0, y + fz), str(ln[0]), HORIZONTAL_ALIGNMENT_LEFT, wd, fz, -1, ln[1])
			y += h1 + 6.0; tot += h1 + 6.0
		_kscroll_max = maxf(0.0, tot - 6.0 - cr.size.y); _kscroll = clampf(_kscroll, 0.0, _kscroll_max)
		if _kscroll_max > 0.0: GridText.ds(self, f, Vector2(r.position.x, r.end.y - 16.0), T("R_DRAG"), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 14.0, fz, GridTheme.G_DIM)
	elif _rest:
		for ln in lines:
			var h: float = f.get_multiline_string_size(str(ln[0]), HORIZONTAL_ALIGNMENT_LEFT, wd, fz).y
			if th + h + 7.0 > room - 8.0: break
			shown.append([str(ln[0]), ln[1], th]); th += h + 7.0
	var card := Rect2(r.position, Vector2(r.size.x, r.size.y + (th + 6.0 if th > 0.0 else 0.0)))
	if not ph: draw_style_box(_box_sb(0.82), card); _pins.append(card)
	GridText.ds(self, f, r.position + Vector2(14.0, 24.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
	var big := GridTheme.fs(32); var fb := GridTheme.font("semi")
	while big > fz and fb.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > wd: big -= 1
	GridText.ds(self, fb, r.position + Vector2(14.0, 60.0), value, HORIZONTAL_ALIGNMENT_LEFT, -1, big, GridTheme.G_TEXT if ok == null else _good(bool(ok)))
	GridText.ds(self, f, r.position + Vector2(14.0, 86.0), of, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
	var lk := _key_link(); var hv := hover == "rest/"
	GridText.ds(self, f, Vector2(r.position.x + 14.0, lk.position.y + 22.0), T("K_LESS") if _rest else T("K_MORE"), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.SODIUM if hv else GridTheme.G_TEXT)
	for s in shown: GridText.dm(self, f, Vector2(r.position.x + 14.0, r.end.y + float(s[2]) + fz), s[0], HORIZONTAL_ALIGNMENT_LEFT, wd, fz, -1, s[1])
	return card
func _tag_rect() -> Rect2:
	return Rect2(Vector2(panel.end.x - 260.0, panel.position.y - 56.0), Vector2(260.0, 56.0)) if _narrow() else Rect2()

## The fill behind a plot: a light tint over the glass in 3D (the world shows through), the stage's own navy otherwise. Charts in 3D are all one glass.
func _bg(c: Color) -> Color: return Color(0.0, 0.0, 0.0, 0.2) if _look3() else c

## A chart box: glass over the 3D place, the navy ink of the classic stage otherwise.
func _box_sb(a: float) -> StyleBoxFlat:
	if _ph3() and _key_live(): return _none_sb   # a phone: the chart is part of the card, not a box in it
	return GridTheme.glass_sb(0.78, 4, 0.0) if _look3() else GridTheme.ink_sb(a, 10, 0.0)
static var _none_sb := _clear_sb()
static func _clear_sb() -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = Color(0, 0, 0, 0); return s

## The stage's drawing size: the screen on desktop, a fixed canvas on phone.
func _vs() -> Vector2: return Vector2(maxf(size.x, 1366.0), 768.0) if _phone() else size

## Where the stage's boxes end: above the panel on desktop, above where the panel would stand on the canvas on phone.
func _stage_bottom() -> float: return 768.0 - PANEL_H if _phone() else panel.position.y

func _off() -> Vector2: return _pan if _phone() else Vector2.ZERO

## Panel space (the layout's) to screen space and back.
func _scr(v: Vector2) -> Vector2: return _p0 + (v - panel.position) * _sc
func _unscr(p: Vector2) -> Vector2: return panel.position + (p - _p0) / _sc

func _pan_limits() -> Rect2:
	var top := _p0.y if _phone() else size.y
	var lo := Vector2(minf(0.0, size.x - _vs().x), minf(0.0, top - 612.0))
	return Rect2(lo, -lo)

## Phone: open the stage panned to the bottom (its charts clear of the coach card and the panel) instead of the top.
func _start_low() -> bool: return false

func _clamp_pan() -> void:
	var r := _pan_limits(); _pan = Vector2(clampf(_pan.x, r.position.x, 0.0), clampf(_pan.y, r.position.y, 0.0))

func _locked() -> bool:
	return app == null or app.speed > 0 or str(app.b.g.get("status", "playing")) != "playing"

func refresh(st: Dictionary, k: Dictionary) -> void:
	q = st; kit = k; visible = true
	if size.x < 8.0 or size.y < 8.0: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # built before the chrome had a size: anchor again now that it has
	layout(); queue_redraw()

func layout() -> void:
	if app == null or not visible: return
	var ch = app.get("chrome")
	if ch != null and (ch.radio == null or ch.breaker == null): return   # the chrome is still being built
	var slot: Rect2 = ch.tray_rect() if ch != null else Rect2(Vector2(M, size.y - 96 - M), Vector2(size.x - 2 * M, 96))
	var w := maxf(slot.size.x, 320.0)
	if _phone():
		_sc = clampf(w / PANEL_VW, 0.5, 1.0)
		var ph := 26.0 if _collapsed else PANEL_H * _sc
		_p0 = Vector2(slot.position.x, slot.end.y - ph)
		panel = Rect2(_p0, Vector2(PANEL_VW, PANEL_H))
		if not _pan_set: _pan_set = true; _pan = Vector2(0.0, -10000.0 if scenario == "l10" or _start_low() else 0.0)
		_clamp_pan()
		hits.clear()
		if not _collapsed: _layout_panel()
		else: _on_collapsed()
		_layout_extra()
		hits.append({"rect": Rect2(Vector2(_p0.x + w - 40.0, _p0.y), Vector2(40.0, 26.0)), "kind": "fold", "id": "fold", "arg": "", "screen": true})
		return
	_sc = 1.0
	var r3 := _rows3(); if r3: _set = _settings(); _rows_open_init()
	var ph := _rows_h(w) if r3 else PANEL_H
	panel = Rect2(Vector2(slot.position.x, slot.end.y - ph), Vector2(w, ph))
	if panel.end.x > size.x - M: panel.position.x = size.x - M - panel.size.x
	_p0 = panel.position
	hits.clear()
	if r3: _layout_rows()
	else: _layout_panel()
	_layout_extra()

## A stage's own hits on the screen (the chip that opens the charts it keeps shut in 3D).
func _layout_extra() -> void:
	if _key_live(): hits.append({"rect": _key_link(), "kind": "tog", "id": "rest", "arg": "", "screen": true})
func _tog(id: String) -> void: if id == "rest": _rest = not _rest; _kscroll = 0.0
func _layout_panel() -> void: pass
func _on_collapsed() -> void: pass
func _draw_stage() -> void: pass
func _draw_panel_body() -> void: pass
func _press(_h: Dictionary, _p: Vector2) -> void: pass
func _drag(_h: Dictionary, _p: Vector2) -> void: pass
func _narrow() -> bool: return panel.size.x < 560.0 and not _rows3()

# ---- input ------------------------------------------------------------------------------------------------------------------------
func _gui_input(e: InputEvent) -> void:
	if not visible: return
	if e is InputEventMouseButton and (e.button_index == MOUSE_BUTTON_LEFT or e.button_index == MOUSE_BUTTON_RIGHT):
		if e.pressed:
			var h := hit_at(e.position)
			if h.is_empty():
				if _phone(): _panning = true; accept_event()
				return
			if str(h.kind) == "fold": _collapsed = not _collapsed; layout(); queue_redraw(); accept_event(); return
			if str(h.kind) == "row": _open = int(h.arg) if int(h.arg) != _open else -1; layout(); queue_redraw(); app.sfx("click"); accept_event(); return   # a setting opens its choices
			if str(h.kind) == "tog": _tog(str(h.id)); layout(); queue_redraw(); app.sfx("click"); accept_event(); return   # a view toggle works while the clock runs
			if _locked(): app.toast(T("C4_LOCKED"), "warn"); app.sfx("bad"); accept_event(); return
			h = h.duplicate(); h["right"] = e.button_index == MOUSE_BUTTON_RIGHT or e.shift_pressed or GridMobile.alt   # ALT: the HUD's switch for a finger
			drag_id = str(h.id) if str(h.kind) == "slider" and on_track(h.rect, _local(h, e.position)) else ""   # a press on − / + or the caption never starts a drag
			if GridMobile.from_touch(e) and drag_id == "" and not bool(h.right):   # a finger has no right button: wait for the release (a tap) or for the hold (the fine step)
				_hold = {"h": h, "p": _local(h, e.position), "t": 0.0, "at": e.position}; accept_event(); return
			_press_hit(h, _local(h, e.position)); accept_event()
		else:
			drag_id = ""; _panning = false
			if not _hold.is_empty():
				var hd := _hold; _hold = {}
				if not _locked(): _press_hit(hd.h, hd.p)
				accept_event()
	elif e is InputEventMouseMotion:
		var hv := hit_at(e.position)
		var hs := "%s/%s" % [str(hv.get("id", "")), str(hv.get("arg", ""))] if not hv.is_empty() else ""
		if hs != hover: hover = hs; queue_redraw()
		if not _hold.is_empty() and (e.position as Vector2).distance_to(_hold.at) > GridMobile.tap(self) * 0.5 + 8.0: _hold = {}   # the finger slid off: nothing happens
		if _panning and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_pan += (e as InputEventMouseMotion).relative; _clamp_pan(); layout(); queue_redraw(); accept_event(); return
		if drag_id == "" and _hold.is_empty() and _ph3() and _rest and _kscroll_max > 0.0 and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0 and _key_live() and _key_rect().has_point(e.position):
			_kscroll = clampf(_kscroll - (e as InputEventMouseMotion).relative.y, 0.0, _kscroll_max); queue_redraw(); accept_event(); return
		if drag_id != "" and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0 and not _locked():
			for h in hits: if str(h.id) == drag_id and str(h.kind) == "slider": _drag(h, _local(h, e.position))
			accept_event()

## A point of the screen in the space of a hit's rect: stage items live on the panned canvas, panel items in the scaled panel, folds on the screen.
func _local(h: Dictionary, p: Vector2) -> Vector2:
	if bool(h.get("screen", false)): return p
	if bool(h.get("stage", false)): return p - _off()
	return _unscr(p)

func hit_at(p: Vector2) -> Dictionary:
	for i in range(hits.size() - 1, -1, -1):
		var h: Dictionary = hits[i]
		if (h.rect as Rect2).has_point(_local(h, p)): return h
	return {}

var quiet := false              ## headless tests: no sound, toast or shell refresh (the engine still answers)
var last_msg := ""

func _act(act: String, args: Array) -> bool:
	var r: Dictionary = app.b.act(act, args)
	last_msg = str(r.get("message", ""))
	if not quiet:
		if r.get("ok", false): app.sfx("click")
		else: app.sfx("bad"); app.toast(last_msg, "bad")
		app.game_on_changed()
	return bool(r.get("ok", false))

func _process(dt: float) -> void:
	if not visible: _hold = {}; return
	_t += dt
	_hold_tick(dt)
	var l3 := _look3()
	if l3 != _was3: _was3 = l3; layout()   # the 3D place came up (or went) after this level's first layout
	if not CbSettings.reduced_motion: queue_redraw()

## A finger held on a hit for GridMobile.HOLD_S: the hit acts as under the right mouse button (the fine step of a stepper), with a short buzz.
func _hold_tick(dt: float) -> void:
	if _hold.is_empty(): return
	_hold.t = float(_hold.t) + dt
	if float(_hold.t) < GridMobile.HOLD_S: return
	var hd := _hold; _hold = {}
	if _locked(): return
	hd.h["right"] = true
	_press_hit(hd.h, hd.p)
	if GridMobile.is_mobile() and not quiet: Input.vibrate_handheld(25)

## How far a stepper's − and + reach past their 24 px squares: 6 px for a pointer, half of what a 48 dp finger lacks on a phone or tablet
## (the stepper's own cell clips it).
func _fat() -> float: return maxf(6.0, (GridMobile.tap(self) / maxf(_sc, 0.01) - 24.0) * 0.5)

# ---- the 3D place: glass chips hung on its anchors --------------------------------------------------------------------------------
const TOP := 92.0               ## below the work order pin
var _pins: Array = []           ## rects of the chips drawn this frame (a later chip steps clear of an earlier one)
var _top_y := TOP
var _was3 := false

func _right() -> float: return size.x - (66.0 if _ph3() else 0.0) - (app.world_cover() if app != null and app.has_method("world_cover") else 0.0)

## A glass chip hung over a place of the 3D scene (Stage3D.anchors), with a leader line down to it; off screen or behind the camera it is not drawn.
func _pin(key: String, lines: Array, cols: Array, lift := 34.0) -> void:
	var wv = app.get("grid_world")
	if wv == null or not (wv.look3d is Stage3D): return
	var l3 = wv.look3d
	var a = l3.anchors.get(key)
	if a == null: return
	_pin_at(l3.project(a), lines, cols, lift, wv)

## A point in the 3D world's screen space (what Stage3D.project returns) in this stage's own space.
func _to_local(wp: Vector2, wv = null) -> Vector2:
	if wv == null: wv = app.get("grid_world")
	return get_global_transform_with_canvas().affine_inverse() * ((wv as Control).get_global_transform_with_canvas() * wp)

## The instrument cluster (clock, gauges) is an obstacle for the chips: a chip anchored behind it steps aside (1128c C36: WO-23 'T1, T2: Z = ...' sat behind the clock).
func _pin_obstacles() -> void:
	var ch = app.get("chrome") if app != null else null
	_npin = 0
	if _ph3() and ch != null:
		for c in [ch.radio, ch.pin, ch.fold_btn]: if c != null and (c as Control).visible: _pins.append(Rect2((c as Control).position, (c as Control).size))
	var ins = ch.get("instruments") if ch != null else null
	if ins == null or not (ins as Control).visible or (ins as Control).size.x < 8.0: return
	var r: Rect2 = ins.cluster_rect()
	var to_local := get_global_transform_with_canvas().affine_inverse()
	_pins.append(Rect2(to_local * r.position, r.size).grow(2.0))

func _pins_hit(r: Rect2) -> bool:
	for c in _pins: if (c as Rect2).grow(4.0).intersects(r): return true
	return false

var _npin := 0
func _pin_at(wp: Vector2, lines: Array, cols: Array, lift: float, wv = null) -> void:
	if wp.x < -9000.0: return
	if _ph3():   # a phone shows a few short chips, the place stays in sight
		if _npin >= 4: return
		lines = lines.slice(0, 2)
	if wv == null: wv = app.get("grid_world")
	var sp := _to_local(wp, wv)
	if not Rect2(Vector2.ZERO, Vector2(_right(), size.y)).grow(-4.0).has_point(sp): return
	var hid := false   # 12-24: what the chip names is behind an open card: no line may cross the card to reach it
	if _look3(): for c in _pins: if (c as Rect2).size.x >= 200.0 and (c as Rect2).size.y >= 100.0 and (c as Rect2).has_point(sp): hid = true
	if hid and _ph3(): return
	var semi := _semi(); var fz := GridText.floor_size(self, GridTheme.fs(13)) if _look3() else GridTheme.fs(13)   # 11-28b: measured at the size drawn (the 16 px floor), or the text ran out of its chip
	var cw := 0.0
	for ln in lines: cw = maxf(cw, semi.get_string_size(str(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, fz).x)
	var lh := float(fz) + 6.0
	var r := Rect2(Vector2(sp.x - (cw + 24.0) * 0.5, sp.y - lift * size.y / 1080.0 - (lh * lines.size() + 12.0)), Vector2(cw + 24.0, lh * lines.size() + 12.0))
	r.position.x = clampf(r.position.x, M, _right() - M - r.size.x)
	r.position.y = clampf(r.position.y, _top_y, panel.position.y - 8.0 - r.size.y)
	if _pins_hit(r):   # step clear of the chips (and glass cards) already drawn: the nearest free place to the side on the same row, below them only if none is free
		var cands: Array = []
		for c in _pins:
			cands.append((c as Rect2).end.x + 10.0); cands.append((c as Rect2).position.x - 10.0 - r.size.x)
		cands.sort_custom(func(a: float, b: float) -> bool: return absf(a - r.position.x) < absf(b - r.position.x))
		var placed := false
		for cx in cands:
			if float(cx) < M or float(cx) + r.size.x > _right() - M: continue
			var tr := Rect2(Vector2(float(cx), r.position.y), r.size)
			if not _pins_hit(tr): r = tr; placed = true; break
		if not placed:
			var low := r.position.y
			for c in _pins: if (c as Rect2).grow(4.0).intersects(r): low = maxf(low, (c as Rect2).end.y + 8.0)
			r.position.y = low
	if r.end.y > panel.position.y - 8.0: return
	if hid and sp.y > r.end.y + 4.0: return
	if _ph3() and (r.size.x > 300.0 or sp.y < r.end.y): return
	_npin += 1
	if _pins_hit(r.grow(-4.0)): return   # 11-28b: no free place left (small windows): leave the chip out rather than print it over a chart (L32 at 1280x800)
	_pins.append(r)
	var foot := Vector2(clampf(sp.x, r.position.x + 8.0, r.end.x - 8.0), r.end.y)
	if sp.y > r.end.y + 4.0:
		draw_line(foot, sp, Color(GridTheme.G_TICK, 0.7), 1.0, true)
		draw_circle(sp, 3.0, GridTheme.G_TICK)
	draw_style_box(GridTheme.glass_sb(0.78, 4, 0.0), r)
	for i in lines.size():
		_text(semi, 13, Vector2(r.position.x + 12.0, r.position.y + 6.0 + lh * (i + 1) - 6.0), str(lines[i]), cols[mini(i, cols.size() - 1)])

# ---- drawing helpers --------------------------------------------------------------------------------------------------------------
func _text(font: Font, fsz: int, at: Vector2, s: String, col: Color, w := -1.0, align := 0) -> void:
	if font == _semi() and fsz <= 12: s = _calm(s)
	var l3 := _look3()   # the fixes below are for the 3D place; the classic stage keeps its drawing
	var f := GridText.floor_size(self, GridTheme.fs(fsz)) if l3 else GridTheme.fs(fsz); var tw := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x   # measured at the size that is drawn (the 16 px floor)
	if l3 and w > 0.0 and tw > w and "$" in s: s = _short_money(s); tw = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x   # "$900,000" in a narrow chip ran into its neighbour: "$0.9M"
	var x := at.x
	if w > 0.0: x = at.x + (maxf(w - tw, 0.0) if l3 else (w - tw)) * (0.5 if align == 1 else 1.0 if align == 2 else 0.0)   # too wide for its box: it starts at the box's edge, never spills left
	GridText.ds(self, font, Vector2(x, at.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, col)

## Text wrapped to the width w (the boxes of the estate are 220 px wide; a long gloss ran out of its box at 1080p).
func _wrap(font: Font, fsz: int, at: Vector2, s: String, col: Color, w: float) -> void:
	GridText.dm(self, font, at, s, HORIZONTAL_ALIGNMENT_LEFT, w, GridTheme.fs(fsz), -1, col)

static var _money_re: RegEx
## "$1,000,000" -> "$1.0M" for every full dollar amount in a string (CbRegion.money's short form).
static func _short_money(s: String) -> String:
	if _money_re == null: _money_re = RegEx.new(); _money_re.compile("\\$[0-9]{1,3}(,[0-9]{3})+")
	var out := s
	for m in _money_re.search_all(s):
		var digits := m.get_string().replace("$", "").replace(",", "")
		out = out.replace(m.get_string(), CbRegion.money(float(digits), true))
	return out

func _money(x: float) -> String: return CbRegion.money(x, false, 0)
func _f(x: float, d: int) -> String: return String.num(x, d)
func _good(ok: bool) -> Color: return GridTheme.GOOD if ok else GridTheme.BAD
func _mono() -> Font: return GridTheme.font("sans" if _look3() else "mono")   # 12-24: one calm face in the glass panels; the classic stage keeps its typewriter
func _calm(s: String) -> String: return GridTheme.calm(s) if _look3() else s
func _semi() -> Font: return GridTheme.font("semi")

func _cell_sb(fill: Color, lit: bool) -> StyleBoxFlat:
	if _look3(): return GridTheme.glass_cell_sb(fill, lit)
	var s := StyleBoxFlat.new(); s.bg_color = fill; s.set_corner_radius_all(7)
	s.border_color = GridTheme.SODIUM if lit else Color(GridTheme.SODIUM_DIM, 0.28); s.set_border_width_all(2 if lit else 1)
	return s

func _sky() -> void:
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, size.y), Vector2(0, size.y)]), PackedColorArray([Color("#0E1432"), Color("#0E1432"), Color("#2A3768"), Color("#2A3768")]))
	for i in 38:
		var sx := fposmod(float(i) * 197.31, size.x); var sy := fposmod(float(i) * 83.7, size.y * 0.42)
		draw_circle(Vector2(sx, sy), 1.0 + float(i % 3) * 0.4, Color(1, 1, 1, 0.25 + 0.2 * sin(_t * 1.3 + float(i))))

## A chip: label (and optional second line), lit when `on`, greyed when `off`.
func _chip(r: Rect2, label: String, sub := "", on := false, id := "", arg = "", enabled := true) -> void:
	var hv := hover == "%s/%s" % [id, str(arg)] and enabled
	var fill := Color(GridTheme.SODIUM, 0.22) if on else (Color(GridTheme.INK).lightened(0.12) if hv else Color(GridTheme.NIGHT, 0.55))
	draw_style_box(_cell_sb(fill, on or hv), r)
	var mono := _mono(); var col := GridTheme.SODIUM if on else (GridTheme.TEXT if enabled else GridTheme.DIM)
	if sub == "":
		_text(mono, 13, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 5.0), label, col, r.size.x, 1)
	else:
		var l3 := _look3()   # 3D: two lines at the 16 px floor need 18 px between baselines (the label and its price printed over each other)
		_text(mono, 13, Vector2(r.position.x, r.position.y + r.size.y * 0.5 - ((2.0 if r.size.y < 42.0 else 5.0) if l3 else 1.0)), label, col, r.size.x, 1)
		_text(mono, 10 if sub.length() < 10 else 9, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + ((15.0 if r.size.y < 42.0 else 13.0) if l3 else 12.0)), sub, Color(GridTheme.TEXT, 0.6), r.size.x, 1)

func _add_chip(r: Rect2, id: String, arg) -> void: hits.append({"rect": r, "kind": "chip", "id": id, "arg": arg})

## A [-] track [+] stepper cell with a caption, a value text and the fraction of the track filled.
func _stepper(r: Rect2, cap: String, vtxt: String, frac: float, id: String) -> void:
	var lock := _locked()
	draw_style_box(_cell_sb(Color(GridTheme.NIGHT, 0.55), drag_id == id), r)
	_text(_semi(), 11, r.position + Vector2(8, 15), cap, Color(GridTheme.TEXT, 0.7))
	if _look3():   # 12-19: the two keys are plain signs on a faint wash, not boxes in a box
		var pg: Dictionary = stepper_parts(r)
		for k in ["minus", "plus"]: draw_style_box(GridTheme.glass_cell_sb(Color(GridTheme.NIGHT, 0.55), false), pg[k])
	_text(_mono(), 16, Vector2(r.position.x, r.position.y + 33.0), vtxt, GridTheme.SODIUM if not lock else GridTheme.DIM, r.size.x - 8.0, 2)
	var pt := stepper_parts(r)
	for k in ["minus", "plus"]:
		var br: Rect2 = pt[k]
		if not _look3(): draw_rect(br, Color(GridTheme.INK)); draw_rect(br, Color(GridTheme.SODIUM_DIM, 0.5), false, 1.0)
		_text(_semi(), 16, br.position + Vector2(0, 18), "−" if k == "minus" else "+", GridTheme.TEXT, br.size.x, 1)
	var tr: Rect2 = pt.track
	draw_rect(Rect2(tr.position + Vector2(0, 6), Vector2(tr.size.x, 4)), Color(GridTheme.SODIUM_DIM, 0.35))
	draw_rect(Rect2(tr.position + Vector2(0, 6), Vector2(tr.size.x * clampf(frac, 0.0, 1.0), 4)), GridTheme.SODIUM if not lock else GridTheme.DIM)
	draw_circle(tr.position + Vector2(tr.size.x * clampf(frac, 0.0, 1.0), 8), 8.0, GridTheme.SODIUM if not lock else GridTheme.DIM); draw_circle(tr.position + Vector2(tr.size.x * clampf(frac, 0.0, 1.0), 8), 3.0, GridTheme.NIGHT)

## True on a stepper's slider track (with a finger's margin).
func on_track(r: Rect2, p: Vector2) -> bool: return (stepper_parts(r).track as Rect2).grow_individual(10.0, 12.0, 10.0, 12.0).has_point(p)

func stepper_parts(r: Rect2) -> Dictionary:
	if r.size.y <= 50.0:   # a setting's row (glass): the two keys and the track on one line, as high as the row allows
		var k := minf(r.size.y, 44.0); var yk := r.position.y + (r.size.y - k) * 0.5
		return {"minus": Rect2(Vector2(r.position.x, yk), Vector2(k, k)), "plus": Rect2(Vector2(r.end.x - k, yk), Vector2(k, k)), "track": Rect2(Vector2(r.position.x + k + 16.0, r.get_center().y - 8.0), Vector2(r.size.x - 2.0 * k - 32.0, 16.0))}
	var by := r.position.y + 40.0
	return {"minus": Rect2(Vector2(r.position.x, by), Vector2(24, 24)), "plus": Rect2(Vector2(r.end.x - 24.0, by), Vector2(24, 24)), "track": Rect2(Vector2(r.position.x + 30.0, by + 4.0), Vector2(r.size.x - 60.0, 16.0))}

func _face(c: Vector2, r: float, happy: bool, a: float) -> void:
	draw_circle(c + Vector2(-r * 0.35, -r * 0.2), r * 0.12, Color(GridTheme.INK, a)); draw_circle(c + Vector2(r * 0.35, -r * 0.2), r * 0.12, Color(GridTheme.INK, a))
	var pts := PackedVector2Array()
	for i in 9:
		var t := float(i) / 8.0; var bow := 1.0 - (2.0 * t - 1.0) * (2.0 * t - 1.0)
		pts.append(c + Vector2(lerpf(-r * 0.4, r * 0.4, t), r * ((0.2 + 0.22 * bow) if happy else (0.5 - 0.22 * bow))))
	draw_polyline(pts, Color(GridTheme.INK, a), maxf(1.5, r * 0.1), true)

## An arrow from a to b with a head.
func _arrow(a: Vector2, b: Vector2, col: Color, wd := 3.0) -> void:
	draw_line(a, b, col, wd, true)
	var d := (b - a); if d.length() < 3.0: return
	var u := d.normalized(); var n := Vector2(-u.y, u.x); var hl := minf(12.0, d.length() * 0.5)
	draw_colored_polygon(PackedVector2Array([b, b - u * hl + n * hl * 0.45, b - u * hl - n * hl * 0.45]), col)

func _draw() -> void:
	if not visible or q.is_empty(): return
	if panel.size.x < 1.0: layout()   # the first layout came before the chrome was built
	if _look3():   # the 3D place is the stage: charts and the panel stay, in glass
		_pins.clear(); _top_y = TOP
		if _ph3(): _top_y = PH_TOP
		_pin_obstacles()
		if _ph3() and _key_live(): draw_style_box(GridTheme.glass_sb(0.86, 4, 0.0), _key_rect()); _pins.append(_key_rect())
		if not GridTheme.charts_folded or _exam_sheet(): _draw_stage()   # 11-28b: V folds the charts away
		_draw_panel()
		return
	draw_rect(Rect2(Vector2.ZERO, size), GridTheme.NIGHT, true)   # an opaque stage: the world underneath is not this level's place
	_sky()
	if _phone():
		draw_set_transform(_pan, 0.0, Vector2.ONE); _draw_stage()
		draw_set_transform(_p0 - panel.position * _sc, 0.0, Vector2(_sc, _sc))
		if not _collapsed: _draw_panel()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_fold()
	else:
		_draw_stage()
		_draw_panel()

func _draw_fold() -> void:
	var w := panel.size.x * _sc
	if _collapsed: draw_style_box(_panel_sb(8), Rect2(_p0, Vector2(w, 26.0)))
	_text(_semi(), 12, _p0 + Vector2(10.0, 18.0), T("C4_PANEL_TITLE") if _collapsed else "", Color(GridTheme.TEXT, 0.75))
	_text(_mono(), 16, _p0 + Vector2(w - 34.0, 19.0), "▸" if _collapsed else "▾", GridTheme.SODIUM)

func _panel_sb(r: int) -> StyleBoxFlat:
	return GridTheme.glass_sb(0.86, 4, 0.0) if _look3() else GridTheme.ink_sb(0.94, r, 0.0)

func _draw_panel() -> void:
	draw_style_box(_panel_sb(10), panel)
	if _rows3(): _draw_rows(); return
	if not _look3(): draw_line(panel.position + Vector2(10, 2), panel.position + Vector2(panel.size.x - 10, 2), Color(GridTheme.SODIUM_DIM, 0.35), 1.0)
	_draw_panel_body()
	_draw_price_tag(panel)

func _draw_price_tag(pn: Rect2) -> void:
	var spent := float(q.get("cost", 0.0)); var budget := float(q.get("budget", 0.0))
	if budget <= 0.0 and spent <= 0.0: return   # nothing to buy on this level (the L13 exam): no "$0" tag
	var over := budget > 0.0 and spent > budget + 0.0001
	var txt := T("C4_SPENT") % [_money(spent), _money(budget)] if budget > 0.0 else _money(spent)
	var mono := _mono(); var semi := _semi()
	var w := 176.0; var h := 44.0
	var fz16 := GridText.floor_size(self, 13)   # 1.9: the tag grows to its words at the 16 px floor (it clipped "build incl. starting kit")
	w = maxf(w, maxf(semi.get_string_size(tr("TRAY_BUDGET_CAP"), HORIZONTAL_ALIGNMENT_LEFT, -1, fz16).x + 34.0, mono.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fz16).x + 20.0)); h = maxf(h, fz16 * 2.0 + 16.0)
	var org := Vector2(pn.end.x - 12.0 - w, pn.end.y - 12.0 - h) if not _narrow() else Vector2(pn.end.x - 12.0 - w, pn.position.y - h - 6.0)
	var g3 := _look3()
	draw_set_transform(_scr(org + Vector2(w, h) * 0.5), 0.0 if g3 else deg_to_rad(-1.4), Vector2(_sc, _sc))
	var rect := Rect2(Vector2(-w * 0.5, -h * 0.5), Vector2(w, h))
	if not g3: draw_style_box(GridTheme.paper_sb(3, 0.0), rect)   # 12-19: in glass the tag is a caption and a figure in the panel's corner, not a box inside the panel
	if not g3: draw_circle(Vector2(-w * 0.5 + 11.0, -h * 0.5 + 11.0), 3.5, GridTheme.INK)
	var fsz := GridTheme.fs(13); var tw2 := mono.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	while tw2 > w - 16.0 and fsz > 9: fsz -= 1; tw2 = mono.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var ink := GridTheme.G_TEXT if g3 else GridTheme.PAPER_INK
	if g3:   # 12-23: glass: caption and figure share one right edge
		var gf := GridTheme.font("sans"); var gz := GridTheme.fs(16); var cw := gf.get_string_size(tr("TRAY_BUDGET_CAP"), HORIZONTAL_ALIGNMENT_LEFT, -1, gz).x
		GridText.ds(self, gf, Vector2(w * 0.5 - cw, -h * 0.5 + 15.0), tr("TRAY_BUDGET_CAP"), HORIZONTAL_ALIGNMENT_LEFT, -1, gz, GridTheme.G_DIM)
		GridText.ds(self, semi, Vector2(w * 0.5 - semi.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x, h * 0.5 - 6.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, GridTheme.BAD if over else GridTheme.G_TEXT)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE); return
	GridText.ds(self, semi, Vector2(-w * 0.5 + (12.0 if g3 else 22.0), -h * 0.5 + 15.0), tr("TRAY_BUDGET_CAP"), HORIZONTAL_ALIGNMENT_LEFT, -1, GridTheme.fs(10), Color(GridTheme.G_DIM if g3 else ink, 1.0 if g3 else 0.7))
	GridText.ds(self, mono, Vector2(-tw2 * 0.5, h * 0.5 - 8.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, (GridTheme.BAD if g3 else GridTheme.BAD.darkened(0.15)) if over else ink)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---- the settings list (glass, 12-24) ----------------------------------------------------------------------------------------------
## In glass a job's controls are a list, one line a setting: its name, its value, what that costs or does. On a desk one line at a time shows its choices, side by side,
## and a stepper is always on its line. On a phone a line opens its choices in the whole panel, each as big as a finger, and closes when one is taken.
## A setting: {n: name, v: value, t: price or effect, col: a swatch, o: [{l: label, t: note, id, a: arg, on}], multi: true when the choices are switches,
## s: {id, a, f: fraction} for a stepper, e: [keys of answer boxes], u: unit}. A choice acts through the stage's own _press({id, arg}).
var _open := 0                  ## the line whose choices show, -1 none
var _open_key := ""
var _set: Array = []            ## this layout's settings
var _cells: Array = []          ## the choices laid out: {r, o}
var _rwr: Array = []            ## the lines laid out: {r, i}
var _vx := 200.0                ## where the values start (desk)
const RH := 36.0                ## a line on a desk
const RH_PH := 46.0             ## and under a finger
const FOOT := 34.0

func _has_rows() -> bool: return false
func _rows3() -> bool: return _has_rows() and _look3()
func _settings() -> Array: return []
## What passes and what does not: [text, true | false | null, true when the card's figure already says it].
func _checks() -> Array: return []

func _rows_open_init() -> void:
	var k := "%s %s" % [scenario, CbLayout.kind]
	if k == _open_key: return
	_open_key = k; _open = -1
	if not _ph3(): for i in range(_set.size() - 1, -1, -1): if _set[i].has("o"): _open = i   # a desk opens on the first setting with choices, so what a line does is seen

func _rcols() -> int: return 2 if _ph3() and _set.size() >= 4 else 1
func _picking() -> bool: return _ph3() and _open >= 0 and _open < _set.size() and (_set[_open].has("o") or _set[_open].has("s"))

func _rows_h(w: float) -> float:
	if _picking():
		if _set[_open].has("s"): return 12.0 + RH_PH + 60.0 + FOOT
		return 12.0 + RH_PH + _grid_h(w - 24.0) + FOOT
	return 12.0 + (RH_PH if _ph3() else RH) * ceilf(float(_set.size()) / float(_rcols())) + FOOT

func _sfz(px := 16) -> int: return GridText.floor_size(self, GridTheme.fs(px))
func _tw3(f: Font, s: String) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, _sfz()).x

## A phone's choices: as many a row as fit at the widest label, at most five.
func _grid_cols(w: float) -> int:
	var mw := 72.0
	for o in _set[_open].o: mw = maxf(mw, maxf(_tw3(_semi(), str(o.l)), _tw3(GridTheme.font("sans"), str(o.get("t", "")))) + 24.0)
	return clampi(int((w + 8.0) / (mw + 8.0)), 1, 5)
func _grid_ch(w: float) -> float:
	var cw := (w + 8.0) / _grid_cols(w) - 8.0
	for o in _set[_open].o: if str(o.get("t", "")) != "" or _tw3(_semi(), str(o.l)) > cw - 20.0: return 52.0
	return 46.0
func _grid_h(w: float) -> float: return ceilf(float((_set[_open].o as Array).size()) / float(_grid_cols(w))) * (_grid_ch(w) + 8.0)

func _layout_rows() -> void:
	_cells.clear(); _rwr.clear()
	var ip := Rect2(panel.position + Vector2(12.0, 6.0), panel.size - Vector2(24.0, 12.0)); var ph := _ph3(); var eds: Dictionary = get("edits") if get("edits") is Dictionary else {}
	for s in _set: for k in s.get("e", []): (eds[k] as LineEdit).visible = false
	if _picking():
		hits.append({"rect": Rect2(ip.position, Vector2(ip.size.x, RH_PH)), "kind": "row", "id": "row", "arg": -1})
		var y0 := ip.position.y + RH_PH; var s: Dictionary = _set[_open]
		if s.has("s"): hits.append({"rect": Rect2(Vector2(ip.position.x, y0 + 4.0), Vector2(ip.size.x, 48.0)), "kind": "slider", "id": s.s.id, "arg": s.s.a}); return
		var nc := _grid_cols(ip.size.x); var cw := (ip.size.x + 8.0) / nc - 8.0; var ch := _grid_ch(ip.size.x)
		for i in (s.o as Array).size(): _cell(Rect2(Vector2(ip.position.x + (cw + 8.0) * (i % nc), y0 + (ch + 8.0) * (i / nc)), Vector2(cw, ch)), s.o[i], bool(s.get("multi", false)))
		return
	var cols := _rcols(); var rh := RH_PH if ph else RH; var per := int(ceilf(float(_set.size()) / cols)); var colw := (ip.size.x + 20.0) / cols - 20.0
	_vx = 0.0
	for s in _set: _vx = maxf(_vx, _tw3(GridTheme.font("sans"), str(s.n)) + (18.0 if s.has("col") else 0.0))
	_vx = clampf(_vx + 24.0, 120.0, 260.0)
	var uw := 0.0
	for s in _set: if s.has("e"): uw = maxf(uw, _tw3(GridTheme.font("sans"), str(s.get("u", ""))))   # the boxes of a panel stand in one column
	for i in _set.size():
		var s: Dictionary = _set[i]; var r := Rect2(Vector2(ip.position.x + (colw + 20.0) * (i / per), ip.position.y + rh * (i % per)), Vector2(colw, rh)); _rwr.append({"r": r, "i": i})
		if s.has("e"):
			var ew := 78.0 if ph else 84.0; var n: int = (s.e as Array).size(); var ux := uw + 10.0
			for k in n:
				var e: LineEdit = eds[s.e[k]]; e.visible = true; e.scale = Vector2.ONE; e.add_theme_font_size_override("font_size", _sfz())
				var eh := 40.0 if ph else 30.0; var ex := (r.end.x - ux - (ew + 8.0) * (n - k)) if ph else (r.position.x + _vx + (ew + 8.0) * k)
				e.position = Vector2(ex, r.position.y + (rh - eh) * 0.5); e.size = Vector2(ew, eh)
		elif s.has("s") and not ph: hits.append({"rect": Rect2(Vector2(r.position.x + _vx, r.position.y + 2.0), Vector2(300.0, rh - 4.0)), "kind": "slider", "id": s.s.id, "arg": s.s.a})
		elif s.has("o") or s.has("s"):
			hits.append({"rect": r, "kind": "row", "id": "row", "arg": i})
			if not ph and i == _open: _strip(s, r)

## A desk: the open line's choices side by side; each says its price while there is room, else the line's right end does.
func _strip(s: Dictionary, r: Rect2) -> void:
	var room := r.size.x - _vx - 24.0; var ws: Array = []; var notes := true
	for pass_ in 2:
		ws.clear(); var tot := 0.0
		for o in s.o:
			var w := maxf(48.0, _tw3(_semi(), str(o.l)) + 24.0 + ((_tw3(GridTheme.font("sans"), str(o.get("t", ""))) + 8.0) if notes and str(o.get("t", "")) != "" else 0.0)); ws.append(w); tot += w + 8.0
		if tot - 8.0 <= room or not notes: break
		notes = false
	var x := r.position.x + _vx
	for i in (s.o as Array).size():
		_cell(Rect2(Vector2(x, r.position.y + 3.0), Vector2(ws[i], r.size.y - 6.0)), s.o[i], bool(s.get("multi", false)), notes); x += float(ws[i]) + 8.0

func _cell(r: Rect2, o: Dictionary, multi: bool, notes := true) -> void:
	_cells.append({"r": r, "o": o, "notes": notes})
	hits.append({"rect": r, "kind": "chip", "id": str(o.id), "arg": o.a, "had": bool(o.on) and not multi, "single": not multi})

func _press_hit(h: Dictionary, p: Vector2) -> void:
	if not bool(h.get("had", false)): _press(h, p)   # the choice that is already set stays set (some of the stages' actions are switches)
	if _ph3() and bool(h.get("single", false)): _open = -1; layout(); queue_redraw()

func _draw_rows() -> void:
	var sans := GridTheme.font("sans"); var semi := _semi(); var fz := _sfz(); var ph := _ph3(); var ip := Rect2(panel.position + Vector2(12.0, 6.0), panel.size - Vector2(24.0, 12.0))
	var by := func(r: Rect2) -> float: return r.get_center().y + fz * 0.36
	if _picking():
		var s: Dictionary = _set[_open]; var hr := Rect2(ip.position, Vector2(ip.size.x, RH_PH))
		GridText.ds(self, semi, Vector2(ip.position.x, by.call(hr)), "‹  " + str(s.n), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_TEXT)
		if s.has("s") or bool(s.get("multi", false)):
			var t0 := str(s.get("t", "")); var x1 := ip.end.x - _tw3(sans, t0); GridText.ds(self, sans, Vector2(x1, by.call(hr)), t0, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
			GridText.ds(self, semi, Vector2(x1 - _tw3(semi, str(s.v)) - (16.0 if t0 != "" else 0.0), by.call(hr)), str(s.v), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.SODIUM)
		if s.has("s"): _draw_step(Rect2(Vector2(ip.position.x, ip.position.y + RH_PH + 4.0), Vector2(ip.size.x, 48.0)), float(s.s.f))
	else:
		for rw in _rwr:
			var s: Dictionary = _set[rw.i]; var r: Rect2 = rw.r; var y: float = by.call(r); var x := r.position.x; var can: bool = s.has("o") or (s.has("s") and ph); var op: bool = not ph and int(rw.i) == _open and s.has("o")
			if can and hover == "row/%d" % int(rw.i) and not op: draw_rect(r.grow_individual(6.0, 0.0, 6.0, 0.0), Color(1, 1, 1, 0.05))
			if s.has("col"): draw_rect(Rect2(Vector2(x, r.get_center().y - 5.0), Vector2(10, 10)), s.col); x += 18.0
			GridText.ds(self, sans, Vector2(x, y), str(s.n), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
			var right := r.end.x
			if can: GridText.ds(self, sans, Vector2(right - 12.0, y), "▾" if op else "▸", HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM); right -= 22.0
			var v := str(s.get("v", ""))
			if s.has("e"):
				var eds: Dictionary = get("edits"); var le: LineEdit = eds[s.e[(s.e as Array).size() - 1]]
				GridText.ds(self, sans, Vector2(le.position.x + le.size.x + 8.0, y), str(s.get("u", "")) + (("     " + str(s.t)) if not ph and str(s.get("t", "")) != "" else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
			elif ph:
				var vw := _tw3(semi, v); var roomv := right - x - _tw3(sans, str(s.n)) - 12.0
				while vw > roomv and v.length() > 3: v = v.left(-2) + "…"; vw = _tw3(semi, v)
				GridText.ds(self, semi, Vector2(right - vw, y), v, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_TEXT)
			elif not op:
				var vx := r.position.x + _vx
				if s.has("s"): _draw_step(Rect2(Vector2(vx, r.position.y + 2.0), Vector2(300.0, r.size.y - 4.0)), float(s.s.f)); vx += 316.0
				GridText.ds(self, semi, Vector2(vx, y), v, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_TEXT)
				var t := str(s.get("t", "")); var tw := _tw3(sans, t)
				if t != "" and right - tw > vx + _tw3(semi, v) + 16.0: GridText.ds(self, sans, Vector2(right - tw, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
			if r.end.y < panel.end.y - FOOT - 8.0: draw_line(Vector2(r.position.x, r.end.y), r.end, Color(GridTheme.G_TICK, 0.10), 1.0)
	var lock := _locked()
	for c in _cells:
		var r: Rect2 = c.r; var o: Dictionary = c.o; var on := bool(o.on); var hv: bool = hover == "%s/%s" % [str(o.id), str(o.a)] and not lock
		draw_style_box(GridTheme.glass_cell_sb(Color(GridTheme.SODIUM, 0.20) if on else Color(1, 1, 1, 0.12 if hv else 0.06), on), r)
		var col := GridTheme.SODIUM if on else (GridTheme.G_DIM if lock else GridTheme.G_TEXT); var l := str(o.l); var t := str(o.get("t", "")) if bool(c.notes) else ""; var lw := _tw3(semi, l); var tw := _tw3(sans, t)
		if ph and t != "":
			GridText.ds(self, semi, Vector2(r.get_center().x - lw * 0.5, r.position.y + 21.0), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, col); GridText.ds(self, sans, Vector2(r.get_center().x - tw * 0.5, r.end.y - 9.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
		elif lw > r.size.x - 16.0: GridText.dm(self, sans, r.position + Vector2(10.0, 20.0), l, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 20.0, fz, 2, col)
		else:
			var x := r.get_center().x - (lw + ((tw + 8.0) if t != "" else 0.0)) * 0.5
			if ph and r.size.x > panel.size.x * 0.7: x = r.position.x + 10.0   # sentences share one left edge
			GridText.ds(self, semi, Vector2(x, by.call(r)), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, col)
			if t != "": GridText.ds(self, sans, Vector2(x + lw + 8.0, by.call(r)), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
	_draw_foot(ip)

## The last line: a mark and a word for each thing the job checks, and the money at the right.
func _draw_foot(ip: Rect2) -> void:
	var sans := GridTheme.font("sans"); var semi := _semi(); var fz := _sfz(); var y := panel.end.y - 13.0; var right := ip.end.x
	var spent := float(q.get("cost", 0.0)); var budget := float(q.get("budget", 0.0))
	if spent > 0.0 or budget > 0.0:
		var m := (T("C4_SPENT") % [_money(spent), _money(budget)]) if budget > 0.0 else _money(spent); right -= _tw3(semi, m)
		GridText.ds(self, semi, Vector2(right, y), m, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.BAD if budget > 0.0 and spent > budget + 0.0001 else GridTheme.G_TEXT); right -= 20.0
	var x := ip.position.x
	for c in _checks():
		if c.size() > 2 and bool(c[2]) and _key_live(): continue
		var s := str(c[0]); var w := _tw3(sans, s) + (0.0 if c[1] == null else 20.0)
		if x + w > right: break
		if c[1] != null: GridText.ds(self, semi, Vector2(x, y), "✓" if bool(c[1]) else "✗", HORIZONTAL_ALIGNMENT_LEFT, -1, fz, _good(bool(c[1]))); x += 20.0
		GridText.ds(self, sans, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM); x += _tw3(sans, s) + 24.0

func _draw_step(r: Rect2, f: float) -> void:
	var pt := stepper_parts(r); var lock := _locked(); var c := GridTheme.SODIUM if not lock else GridTheme.DIM
	for k in ["minus", "plus"]:
		draw_style_box(GridTheme.glass_cell_sb(Color(1, 1, 1, 0.08), false), pt[k]); var kr: Rect2 = pt[k]; var s := "−" if k == "minus" else "+"
		GridText.ds(self, _semi(), Vector2(kr.get_center().x - _semi().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x * 0.5, kr.get_center().y + 7.0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GridTheme.G_TEXT if not lock else GridTheme.DIM)
	var tr: Rect2 = pt.track; f = clampf(f, 0.0, 1.0)
	draw_rect(Rect2(tr.position + Vector2(0, 6), Vector2(tr.size.x, 4)), Color(GridTheme.G_TICK, 0.18)); draw_rect(Rect2(tr.position + Vector2(0, 6), Vector2(tr.size.x * f, 4)), c)
	draw_circle(tr.position + Vector2(tr.size.x * f, 8), 9.0, c)

func _o(l: String, id: String, a, on: bool, t := "") -> Dictionary: return {"l": l, "id": id, "a": a, "on": on, "t": t}
## An off / on setting whose stage action is a switch.
func _onoff(n: String, id: String, a, on: bool, price := "") -> Dictionary:
	return {"n": n, "v": T("C8_ON") if on else T("C8_OFF"), "t": price if on else "", "o": [_o(T("C8_OFF"), id, a, not on), _o(T("C8_ON"), id, a, on, price)]}
