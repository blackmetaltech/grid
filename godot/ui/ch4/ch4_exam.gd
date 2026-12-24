class_name Ch4Exam
extends Ch4Base
## L13 Exam Bridge: Generator Phasors. Left, the rated case drawn from V and I (the closing side E and the angle stay hidden until the exam is marked). Middle, the night
## operation as the excitation slider moves it: E at its angle, the current it makes, Q. Right, the Q gauge against the -0.2 pu target and the 60 degree limit.
## The panel takes the three predictions (E, delta, P_max) and the excitation. Display and input only; the engine marks the exam.
const IDS := ["E", "delta", "pmax"]
const UNITS := {"E": "pu", "delta": "deg", "pmax": "pu"}
var edits := {}
var _lvl_seen := false

func _init() -> void:
	scenario = "l13"; name = "Ch4Exam"
	for k in IDS:
		var e := LineEdit.new(); e.placeholder_text = "?"; e.custom_minimum_size = Vector2(70, 30); e.alignment = HORIZONTAL_ALIGNMENT_RIGHT; e.visible = false
		e.text_submitted.connect(func(_s): _submit(k)); e.focus_exited.connect(func(): _submit(k)); add_child(e); edits[k] = e

func _submit(k: String) -> void:
	var e: LineEdit = edits[k]; var txt := e.text.strip_edges().replace(",", ".")
	if txt == "" or not txt.is_valid_float() or _locked(): return
	var cur = q.get("predictions", {}).get(k)
	if cur != null and is_equal_approx(float(cur), float(txt)): return
	_act("predict", [str(q.ids[k]), float(txt), UNITS[k]])

func refresh(st: Dictionary, k: Dictionary) -> void:
	super.refresh(st, k)
	for key in IDS:
		var e: LineEdit = edits[key]; e.visible = not _collapsed; e.editable = not _locked()
		var cur = st.get("predictions", {}).get(key)
		if not e.has_focus() and cur != null: e.text = WorkOrder.num(float(cur))

func _on_collapsed() -> void:
	for k in IDS: (edits[k] as LineEdit).visible = false

func _layout_panel() -> void:
	var inner := Rect2(panel.position + Vector2(12.0, 8.0), panel.size - Vector2(24.0, 16.0))
	for k in IDS.size():
		var e: LineEdit = edits[IDS[k]]; e.position = _scr(inner.position + Vector2(84.0 + _col() * k, 24.0)); e.size = Vector2(80 if _look3() else 88, 30) * _sc; e.add_theme_font_size_override("font_size", int(16.0 * _sc)); e.visible = not _collapsed
		if _look3() and not e.has_meta("framed"):   # 12-24: a box you can see is a box you can type in
			e.set_meta("framed", true); e.add_theme_stylebox_override("normal", GridTheme._sb(Color(0, 0, 0, 0.35), Color(GridTheme.G_TEXT, 0.45), 4, 1, 6.0)); e.add_theme_stylebox_override("focus", GridTheme._sb(Color(0, 0, 0, 0.45), GridTheme.SODIUM, 4, 2, 6.0))
	hits.append({"rect": Rect2(Vector2(inner.position.x, inner.position.y + 66.0), Vector2(330, 70)), "kind": "slider", "id": "exc", "arg": ""})

func _col() -> float: return 186.0 if _look3() and not _phone() else 170.0

func _has_rows() -> bool: return true
func _settings() -> Array:
	return [{"n": T("R_E"), "e": ["E"], "u": "pu"}, {"n": T("R_DELTAP"), "e": ["delta"], "u": "°"}, {"n": T("R_PMAX"), "e": ["pmax"], "u": "pu"},
		{"n": T("R_EXC"), "v": ("%s pu" % _f(_exc(), 3)) if q.night.excitation != null else T("C4_UNSET"), "s": {"id": "exc", "a": "", "f": (_exc() - 0.5) / 1.5}}]
func _checks() -> Array:
	var p: Dictionary = q.predictions; var full: bool = p.E != null and p.delta != null and p.pmax != null
	var out: Array = [[T("C4_ENTER"), null]] if not full else ([[T("C4_CHK_PRED") % _pe(), float(q.predErrPct) <= 5.0]] if bool(q.running) else [[T("C4_ENTERED"), null]])
	out.append([T("C4_CHK_TASK"), bool(q.night.taskDone) if q.night.excitation != null else null]); return out
func _layout_rows() -> void:
	super._layout_rows()
	for e in edits.values():
		if not (e as LineEdit).has_meta("framed"):   # a box you can see is a box you can type in
			e.set_meta("framed", true); e.add_theme_stylebox_override("normal", GridTheme._sb(Color(0, 0, 0, 0.35), Color(GridTheme.G_TEXT, 0.45), 4, 1, 6.0)); e.add_theme_stylebox_override("focus", GridTheme._sb(Color(0, 0, 0, 0.45), GridTheme.SODIUM, 4, 2, 6.0))

func _pe() -> String:
	var p: Dictionary = q.predictions
	return "—" if not bool(q.running) or p.E == null or p.delta == null or p.pmax == null else _f(float(q.predErrPct), 1)

func _exc() -> float: return float(q.night.excitation) if q.night.excitation != null else 1.0

func _set_exc(v: float) -> void: _act("setExcitation", [snappedf(clampf(v, 0.5, 2.0), 0.001)])

func _press(h: Dictionary, p: Vector2) -> void:
	var pt := stepper_parts(h.rect)
	# − / + step 0.01 pu of E; right-click or Shift steps 0.001 for the last few thousandths of Q (1.6: + moved 0.001 and "barely moved it")
	if (pt.minus as Rect2).grow(_fat()).has_point(p): _set_exc(_exc() - (0.001 if bool(h.get("right", false)) else 0.01))
	elif (pt.plus as Rect2).grow(_fat()).has_point(p): _set_exc(_exc() + (0.001 if bool(h.get("right", false)) else 0.01))
	elif on_track(h.rect, p): _drag(h, p)

## Left / Right arrows step the excitation while the pointer is over its slider (Shift: fine steps); elsewhere the arrows keep their usual jobs.
func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or _locked() or not str(hover).begins_with("exc/") or not (e is InputEventKey) or not e.pressed: return
	var k := (e as InputEventKey).keycode
	if k == KEY_LEFT or k == KEY_RIGHT:
		_set_exc(_exc() + (1.0 if k == KEY_RIGHT else -1.0) * (0.001 if e.shift_pressed else 0.01)); get_viewport().set_input_as_handled()

func _drag(h: Dictionary, p: Vector2) -> void:
	var tr: Rect2 = stepper_parts(h.rect).track
	_set_exc(lerpf(0.5, 2.0, clampf((p.x - tr.position.x) / tr.size.x, 0.0, 1.0)))

# ---- stage ------------------------------------------------------------------------------------------------------------------------
func _draw_stage() -> void:
	if _look3(): _draw_stage3(); return
	var w := _vs().x; var top := 150.0; var bh := maxf(_stage_bottom() - top - 14.0, 200.0)
	_draw_rated(Rect2(Vector2(30.0, top), Vector2(380.0, bh)))
	_draw_night(Rect2(Vector2(426.0, top), Vector2(380.0, bh)))
	_draw_gauges(Rect2(Vector2(822.0, top), Vector2(maxf(w - 822.0 - 30.0, 300.0), bh)))

## The 3D exam: the generator hall is Stage3D's; the rated case and the night's phasors stack on the left, the gauges stand on the right, in glass.
func _has_key() -> bool: return true
func _draw_stage3() -> void:
	var top := TOP; var bh := maxf(_stage_bottom() - top - 14.0, 220.0)
	var cw := minf(380.0, size.x * 0.28); var half := (bh - 12.0) * 0.5; var nn: Dictionary = q.night
	if not _ph3(): cw = clampf(size.x * 0.3, 340.0, 480.0); half = clampf((bh - 12.0) * 0.5, 200.0, 330.0)
	var rn := _crect(Rect2(Vector2(M, top), Vector2(cw, half)))
	if _chart_on(): _draw_night3(rn); _pins.append(rn)
	var ln: Array = [[T("C4_QRULE"), GridTheme.G_DIM]]
	if nn.deltaDeg != null: ln.push_front([T("C4_DELTA_LIM") % [_f(float(nn.deltaDeg), 1), int(nn.deltaMaxDeg)], _good(float(nn.deltaDeg) < float(nn.deltaMaxDeg))])
	if bool(q.done):
		if q.get("answers") is Dictionary: ln.append([T("C4_ANS_E") % _f(float(nn.answerE), 3), GridTheme.SODIUM])
		ln.append([T("C4_PRED_ERR") % _pe(), _good(float(q.predErrPct) <= 5.0)])
	var kc := _key(T("K_L13"), ("%s pu" % _f(float(nn.q), 3)) if nn.q != null else T("K_UNKNOWN"), T("K_L13_OF") % [WorkOrder.num(float(nn.qTarget)), WorkOrder.num(float(nn.qTolPu))], bool(nn.taskDone) if nn.q != null else null, ln)
	if _rest and not _ph3():   # the rated case (the phasors behind the three questions) and the power-angle curve
		var rr := Rect2(Vector2(M, top + half + 12.0), Vector2(cw, half)); _draw_rated(rr); _pins.append(rr)
		var pb := Rect2(Vector2(kc.position.x, kc.end.y + 10.0), Vector2(kc.size.x, 214.0))
		if pb.end.y < panel.position.y - 8.0: draw_style_box(_box_sb(0.82), pb); _pins.append(pb); _draw_pdelta(Rect2(pb.position + Vector2(14.0, 34.0), pb.size - Vector2(28.0, 66.0)))
	var n: Dictionary = q.night
	var has_e: bool = n.excitation != null
	var sg := GridTheme.G_TEXT
	_pin("gen", [T("C4_GEN_PIN")], [sg], 24.0)
	_pin("exciter", [T("C4_EXC_PIN") % _f(float(n.excitation), 3) if has_e else T("C4_UNSET")], [GridTheme.SODIUM if has_e else GridTheme.G_DIM], 70.0)

func _draw_rated(r: Rect2) -> void:
	draw_style_box(_box_sb(0.82), r)
	_tw(_semi(), 11, r.position + Vector2(12.0, 17.0), T("C4_G_RATED") if _look3() else T("C4_RATED_CASE"), Color(GridTheme.TEXT, 0.7), r.size.x - 24.0)
	var s := 112.0; var o := r.position + Vector2(48.0, r.size.y * 0.55)
	var V := Vector2(s, 0.0); var a := deg_to_rad(36.87); var I := Vector2(cos(a), sin(a)) * s * 0.9   # screen y down: I lags V, so it points below the axis
	_arrow(o, o + V, Color.WHITE, 3.0); _text(_mono(), 12, o + V * 0.5 + Vector2(-20, 18), "V = 1", Color.WHITE)
	_arrow(o, o + I, Color(GridTheme.SODIUM), 3.0); _text(_mono(), 12, o + I + Vector2(10, 20), "I = 1, pf 0.8 lag", GridTheme.SODIUM)
	var ans = q.get("answers")
	if ans is Dictionary:
		var jx := Vector2(cos(-deg_to_rad(53.13)), sin(-deg_to_rad(53.13))) * s * 1.2
		_arrow(o + V, o + V + jx, Color("#FF9A3E"), 3.0); _text(_mono(), 12, o + V + jx * 0.5 + Vector2(14, 8), "jX_s I", Color("#FF9A3E"))
		var E := V + jx; _arrow(o, o + E, Color(GridTheme.GOOD), 4.0); _text(_mono(), 13, o + E * 0.5 + Vector2(-60, -8), "E = %s" % _f(float(ans.E), 3), GridTheme.GOOD)
		draw_arc(o, 40.0, -deg_to_rad(float(ans.delta)), 0.0, 16, GridTheme.GOOD, 2.0); _text(_mono(), 12, o + Vector2(46, -10), "δ = %s°" % _f(float(ans.delta), 2), GridTheme.GOOD)
		_text(_mono(), 12, r.position + Vector2(12.0, r.size.y - 14.0), "P_max = %s pu" % _f(float(ans.pmax), 3), GridTheme.GOOD)
	else:
		var jx2 := Vector2(cos(-deg_to_rad(53.13)), sin(-deg_to_rad(53.13))) * s * 1.2
		_arrow(o + V, o + V + jx2, Color("#FF9A3E", 0.8), 3.0); _text(_mono(), 12, o + V + jx2 * 0.5 + Vector2(14, 8), "jX_s I", Color("#FF9A3E"))
		draw_arc(o + V, 22.0, -deg_to_rad(53.13), deg_to_rad(36.87) if false else 0.0, 12, Color("#FF9A3E", 0.6), 1.5)
		_text(_mono(), 11, o + V + Vector2(-110.0, -34.0), T("C4_J_HINT"), Color("#FF9A3E", 0.85))
		if not _look3(): _text(_semi(), 14, o + Vector2(0.0, -r.size.y * 0.32), T("C4_E_HIDDEN"), Color(GridTheme.TEXT, 0.7))
		if _look3(): _tw(_mono(), 11, r.position + Vector2(12.0, r.size.y - 12.0), T("C4_E_HIDDEN"), GridTheme.G_TEXT, r.size.x - 24.0, true)   # 3D: one block, wrapped inside the card
		else:
			_text(_mono(), 11, r.position + Vector2(12.0, r.size.y - 52.0), T("C4_GLOSS_PU"), Color(GridTheme.TEXT, 0.6)); _text(_mono(), 11, r.position + Vector2(12.0, r.size.y - 34.0), T("C4_GLOSS_XS"), Color(GridTheme.TEXT, 0.6))
			_text(_mono(), 12, r.position + Vector2(12.0, r.size.y - 14.0), T("C4_RATED_NOTE"), Color(GridTheme.TEXT, 0.7))

## Glass: tonight's phasors as large as the box allows. The scale and the origin follow from what is drawn, the letters stand off the arrow tips and the two numbers
## are a line at the foot, so nothing is written on an arrow.
func _draw_night3(r: Rect2) -> void:
	draw_style_box(_box_sb(0.82), r)
	var n: Dictionary = q.night; var sans := GridTheme.font("sans"); var semi := _semi(); var fz := _sfz(); var set_: bool = n.excitation != null and n.deltaDeg != null
	if not _ph3(): GridText.ds(self, sans, r.position + Vector2(14.0, 22.0), T("C4_G_NIGHT") % WorkOrder.num(float(n.p)), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_DIM)
	var e := float(n.excitation) if set_ else 1.05; var d := deg_to_rad(float(n.deltaDeg)) if set_ else deg_to_rad(40.0)
	var vV := Vector2(1.0, 0.0); var vE := Vector2(cos(d), -sin(d)) * e; var xs := float(q.xs); var vI := Vector2(e * sin(d) / xs, (e * cos(d) - 1.0) / xs) if set_ else Vector2.ZERO
	var lo := Vector2.ZERO; var hi := Vector2.ZERO
	for v in [vV, vE, vI]: lo = lo.min(v); hi = hi.max(v)
	var body := Rect2(r.position + Vector2(34.0, 44.0), r.size - Vector2(80.0, 44.0 + 48.0)) if not _ph3() else Rect2(r.position + Vector2(34.0, 20.0), r.size - Vector2(80.0, 20.0 + 40.0)); var ext := (hi - lo).max(Vector2(1.0, 0.3))
	var s := minf(body.size.x / ext.x, body.size.y / ext.y); var o := Vector2(body.get_center().x - (lo.x + hi.x) * 0.5 * s, body.get_center().y - (lo.y + hi.y) * 0.5 * s)
	var tip := func(v: Vector2, l: String, col: Color, side: float) -> void:   # the letter past the tip, turned to the arrow's free side
		var u := v.normalized(); var at := o + v * s + u * 14.0 + Vector2(-u.y, u.x) * side; GridText.ds(self, semi, at + Vector2(-semi.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fz).x * 0.5, fz * 0.36), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, col)
	_arrow(o, o + vV * s, Color.WHITE, 3.0); tip.call(vV, "V", Color.WHITE, 0.0)
	if not set_:
		for k in 14: draw_line(o + vE * s * (float(k) / 14.0), o + vE * s * ((float(k) + 0.5) / 14.0), Color(GridTheme.SODIUM, 0.5), 2.0)
		tip.call(vE, "E ?", GridTheme.SODIUM, 0.0)
		GridText.ds(self, sans, Vector2(r.position.x + 14.0, r.end.y - 14.0), T("C4_SET_EXC") if n.excitation == null else T("C4_NO_STEADY"), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.G_TEXT)
		return
	var ec := GridTheme.GOOD if bool(n.taskDone) else GridTheme.SODIUM; var ic := Color("#7CC4FF")
	var ar := minf(0.26 * s, 56.0); draw_arc(o, ar, -d, 0.0, 24, Color(GridTheme.SODIUM, 0.8), 2.0)
	if vI.length() > 0.05: _arrow(o, o + vI * s, ic, 3.0); tip.call(vI, "I", ic, 0.0 if absf(vI.angle_to(vE)) > 0.2 else 14.0)
	_arrow(o, o + vE * s, ec, 4.0); tip.call(vE, "E", ec, 0.0)
	var x := r.position.x + 14.0; var y := r.end.y - 14.0
	for it in [["E  %s pu" % _f(e, 3), ec], ["δ  %s°" % _f(float(n.deltaDeg), 1), GridTheme.SODIUM], ["I  %s pu" % _f(vI.length(), 2), ic]]:
		GridText.ds(self, semi, Vector2(x, y), str(it[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fz, it[1]); x += _tw3(semi, str(it[0])) + 22.0

func _draw_night(r: Rect2) -> void:
	draw_style_box(_box_sb(0.82), r)
	_tw(_semi(), 11, r.position + Vector2(12.0, 17.0), T("C4_G_NIGHT" if _look3() else "C4_NIGHT") % WorkOrder.num(float(q.night.p)), Color(GridTheme.TEXT, 0.7), r.size.x - 24.0)
	var s := 150.0 if not _look3() else 118.0; var o := r.position + Vector2(48.0, r.size.y * 0.55); var n: Dictionary = q.night
	var V := Vector2(s, 0.0); _arrow(o, o + V, Color.WHITE, 3.0); _text(_mono(), 12, o + V + Vector2(6, 4), "V", Color.WHITE)
	if n.excitation == null or n.deltaDeg == null:
		var ghost := Vector2(cos(-deg_to_rad(40.0)), sin(-deg_to_rad(40.0))) * 1.05 * s
		for k in 10: draw_line(o + ghost * (float(k) / 10.0), o + ghost * ((float(k) + 0.5) / 10.0), Color(GridTheme.SODIUM, 0.45), 2.0)
		_text(_mono(), 12, o + ghost + Vector2(4, -6), "E ?", Color(GridTheme.SODIUM, 0.6))
		_text(_semi(), 14, o + ghost + Vector2(-60, -34), T("C4_SET_EXC") if n.excitation == null else T("C4_NO_STEADY"), Color(GridTheme.TEXT, 0.7))
		if _look3(): pass   # the figure card holds the rule, the slider says "not set"
		else: _text(_mono(), 11, r.position + Vector2(12.0, r.size.y - 30.0), T("C4_NIGHT_HINT1"), Color(GridTheme.TEXT, 0.6)); _text(_mono(), 11, r.position + Vector2(12.0, r.size.y - 12.0), T("C4_QRULE"), Color(GridTheme.TEXT, 0.6))
		return
	var e := float(n.excitation); var d := deg_to_rad(float(n.deltaDeg))
	var E := Vector2(cos(-d), sin(-d)) * e * s; _arrow(o, o + E, Color(GridTheme.GOOD) if bool(n.taskDone) else Color(GridTheme.SODIUM), 4.0); _text(_mono(), 12, o + E + Vector2(4, -6), "E = %s" % _f(e, 3), GridTheme.SODIUM)
	draw_arc(o, 44.0, -d, 0.0, 16, GridTheme.SODIUM, 2.0); _text(_mono(), 12, o + Vector2(50, -12), "δ = %s°" % _f(float(n.deltaDeg), 1), GridTheme.SODIUM)
	# I = (E - V) / (j X_s) = -j (E - V) / X_s, drawn at the same scale (pu of current)
	var ec := Vector2(e * cos(d) - 1.0, e * sin(d)); var xs := float(q.xs); var Ic := Vector2(ec.y / xs, -ec.x / xs)
	var iv := Vector2(Ic.x, -Ic.y) * s * 0.9; _arrow(o, o + iv, Color("#7CC4FF"), 3.0); _text(_mono(), 12, o + iv + Vector2(4, 14), "I", Color("#7CC4FF"))
	if _look3(): return   # Q is the card's figure
	_text(_mono(), 12, r.position + Vector2(12.0, r.size.y - 30.0), T("C4_P_Q") % [WorkOrder.num(float(n.p)), _f(float(n.q), 3)], _good(bool(n.taskDone)))
	_text(_mono(), 11, r.position + Vector2(12.0, r.size.y - 12.0), T("C4_QRULE"), Color(GridTheme.TEXT, 0.6))

## 3D: text that is wider than its card wraps inside it (upward from `at` when `up`: the lines anchored at the card's foot); the classic stage draws it as before.
func _tw(font: Font, fsz: int, at: Vector2, s: String, col: Color, w: float, up := false) -> void:
	if not _look3(): _text(font, fsz, at, s, col); return
	var fs := GridText.floor_size(self, GridTheme.fs(fsz)); var h := font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
	_wrap(font, fsz, at - Vector2(0.0, (h - fs * 1.2) if up else 0.0), s, col, w)

func _draw_gauges(r: Rect2) -> void:
	draw_style_box(_box_sb(0.82), r)
	var n: Dictionary = q.night; var x := r.position.x + 20.0; var wd := r.size.x - 40.0
	_text(_semi(), 11, r.position + Vector2(12.0, 17.0), T("C4_QGAUGE"), Color(GridTheme.TEXT, 0.7))
	var qlo := -0.6; var qhi := 0.4
	var X := func(v: float) -> float: return x + wd * (clampf(v, qlo, qhi) - qlo) / (qhi - qlo)
	var gy := r.position.y + 70.0; draw_rect(Rect2(Vector2(x, gy), Vector2(wd, 22.0)), _bg(Color("#0B1026")))
	var tol := float(n.qTolPu); var tg := float(n.qTarget)
	draw_rect(Rect2(Vector2(X.call(tg - tol), gy), Vector2(X.call(tg + tol) - X.call(tg - tol), 22.0)), Color(GridTheme.GOOD, 0.45))
	draw_line(Vector2(X.call(0.0), gy - 4.0), Vector2(X.call(0.0), gy + 26.0), Color(1, 1, 1, 0.4), 1.0)
	for k in [-0.6, -0.4, -0.2, 0.0, 0.2, 0.4]: _text(_mono(), 10, Vector2(X.call(k) - 16.0, gy + 40.0), _f(k, 1), Color(GridTheme.TEXT, 0.55), 32.0, 1)
	_text(_mono(), 10, Vector2(x, gy - 8.0), T("C4_ABSORBS"), Color(GridTheme.TEXT, 0.6)); _text(_mono(), 10, Vector2(x, gy - 8.0), T("C4_SUPPLIES"), Color(GridTheme.TEXT, 0.6), wd, 2)
	if n.q != null:
		var xx: float = X.call(float(n.q)); draw_colored_polygon(PackedVector2Array([Vector2(xx, gy + 22.0), Vector2(xx - 8, gy + 36.0), Vector2(xx + 8, gy + 36.0)]), _good(bool(n.taskDone)))
		_text(_mono(), 14, Vector2(x, gy + 68.0), "Q = %s pu" % _f(float(n.q), 3), _good(bool(n.taskDone)))
		var dy := gy + 110.0; var dm := 90.0
		draw_rect(Rect2(Vector2(x, dy), Vector2(wd, 16.0)), _bg(Color("#0B1026")))
		draw_rect(Rect2(Vector2(x, dy), Vector2(wd * float(n.deltaDeg) / dm, 16.0)), _good(float(n.deltaDeg) < float(n.deltaMaxDeg)))
		draw_line(Vector2(x + wd * float(n.deltaMaxDeg) / dm, dy - 4.0), Vector2(x + wd * float(n.deltaMaxDeg) / dm, dy + 20.0), Color.WHITE, 2.0)
		_text(_mono(), 12, Vector2(x, dy + 38.0), T("C4_DELTA_LIM") % [_f(float(n.deltaDeg), 1), int(n.deltaMaxDeg)], _good(float(n.deltaDeg) < float(n.deltaMaxDeg)))
	_draw_pdelta(Rect2(Vector2(x, gy + 184.0), Vector2(wd, maxf(r.end.y - gy - 184.0 - 62.0, 80.0))))
	if n.q == null:
		_tw(_mono(), 12, Vector2(x, gy + 74.0), T("C4_GAUGE_HINT1"), Color(GridTheme.TEXT, 0.65), wd); _tw(_mono(), 12, Vector2(x, gy + (114.0 if _look3() else 94.0)), T("C4_GAUGE_HINT2"), Color(GridTheme.TEXT, 0.65), wd)
	if bool(q.done):
		var ans = q.get("answers"); var y := r.position.y + r.size.y - 54.0
		if ans is Dictionary: _text(_mono(), 12, Vector2(x, y), T("C4_ANS_E") % _f(float(n.answerE), 3), Color(GridTheme.SODIUM))
		_text(_mono(), 12, Vector2(x, y + 18.0), T("C4_PRED_ERR") % _pe(), _good(float(q.predErrPct) <= 5.0))

## P = E V sin δ / X_s at the current excitation (V = 1): the night P, the 60° limit and the operating point, so δ and P_max have a picture.
func _draw_pdelta(r: Rect2) -> void:
	var n: Dictionary = q.night; var e := float(n.excitation) if n.excitation != null else 1.0
	var xs := float(q.xs); var pmax := e / xs; var ymax := maxf(pmax, float(n.p) * 1.4) * 1.12
	_text(_semi(), 11, r.position + Vector2(0, -6.0), T("C4_G_PD") % _f(e, 3) if _look3() else T("C4_PD_TITLE") % [_f(e, 3), _f(pmax, 3)], Color(GridTheme.TEXT, 0.7) if n.excitation != null else Color(GridTheme.TEXT, 0.45))
	draw_rect(r, _bg(Color("#0B1026")))
	var X := func(d: float) -> float: return r.position.x + r.size.x * d / 180.0
	var Y := func(p: float) -> float: return r.end.y - r.size.y * clampf(p, 0.0, ymax) / ymax
	draw_rect(Rect2(Vector2(X.call(float(n.deltaMaxDeg)), r.position.y), Vector2(X.call(180.0) - X.call(float(n.deltaMaxDeg)), r.size.y)), Color(GridTheme.BAD, 0.12))
	var pts := PackedVector2Array()
	for k in 91: var d := float(k) * 2.0; pts.append(Vector2(X.call(d), Y.call(pmax * sin(deg_to_rad(d)))))
	draw_polyline(pts, Color(GridTheme.SODIUM, 0.9 if n.excitation != null else 0.4), 2.5, true)
	draw_line(Vector2(r.position.x, Y.call(float(n.p))), Vector2(r.end.x, Y.call(float(n.p))), Color.WHITE, 1.5)
	_text(_mono(), 10, Vector2(r.end.x - 70.0, Y.call(float(n.p)) - 4.0), "P = %s" % WorkOrder.num(float(n.p)), Color.WHITE)
	_text(_mono(), 10, Vector2(X.call(float(n.deltaMaxDeg)) + 4.0, r.end.y - 5.0), T("C4_PD_LIMIT") % int(n.deltaMaxDeg), Color(GridTheme.BAD, 0.9))
	if n.deltaDeg != null: draw_circle(Vector2(X.call(float(n.deltaDeg)), Y.call(float(n.p))), 5.0, _good(bool(n.taskDone)))
	_text(_mono(), 10, Vector2(X.call(90.0) - 40.0, Y.call(pmax) - 4.0 if Y.call(pmax) > r.position.y + 12.0 else r.position.y + 11.0), "P_max", Color(GridTheme.SODIUM, 0.8))
	for k in [0, 90, 180]: _text(_mono(), 10, Vector2(X.call(float(k)) - 10.0, r.end.y + 12.0), "%d°" % k, Color(GridTheme.TEXT, 0.5))

func _draw_panel_body() -> void:
	var inner := Rect2(panel.position + Vector2(12.0, 8.0), panel.size - Vector2(24.0, 16.0)); var mono := _mono()
	_text(_semi(), 11, inner.position + Vector2(0, 14.0), T("C4_PRED_CAP"), Color(GridTheme.TEXT, 0.7))
	var lab := ["E (pu)", "δ (deg)", "P_max (pu)"]
	for k in IDS.size():
		var e: LineEdit = edits[IDS[k]]; e.editable = not _locked()
		_text(mono, 11, inner.position + Vector2(84.0 + _col() * k - 80.0, 43.0), lab[k], Color(GridTheme.TEXT, 0.7))
	for h in hits:
		if str(h.id) == "exc":
			var tkr: Rect2 = stepper_parts(h.rect).track
			for tv in [0.5, 1.0, 1.5, 2.0]:
				var tx2: float = tkr.position.x + tkr.size.x * (tv - 0.5) / 1.5
				draw_line(Vector2(tx2, tkr.end.y + 2.0), Vector2(tx2, tkr.end.y + 7.0), Color(GridTheme.TEXT, 0.6), 1.0); _text(_mono(), 9, Vector2(tx2 - 12.0, tkr.end.y + 17.0), _f(tv, 1), Color(GridTheme.TEXT, 0.55), 24.0, 1)
			var v := _exc(); _stepper(h.rect, T("C4_EXC_CAP"), "E = %s pu" % _f(v, 3) if q.night.excitation != null else T("C4_UNSET"), (v - 0.5) / 1.5, "exc")
	var pp: Dictionary = q.predictions
	var pred_txt := T("C4_ENTER") if pp.E == null or pp.delta == null or pp.pmax == null else (T("C4_CHK_PRED") % _pe() if bool(q.running) else T("C4_ENTERED"))
	var checks := [[pred_txt, float(q.predErrPct) <= 5.0 and int(q.predictions.size()) == 3 and q.predictions.E != null and q.predictions.delta != null and q.predictions.pmax != null], [T("C4_CHK_TASK"), bool(q.night.taskDone)]]
	var x := inner.position.x
	for c in checks:   # each check starts after the previous one's text (1.6: a fixed 210 px step overlapped "press Run to score" with the night task)
		var ct := ("✓ " if c[1] else "· ") + str(c[0])
		_text(mono, 11, Vector2(x, inner.position.y + 168.0), ct, _good(bool(c[1])) if bool(c[1]) else Color(GridTheme.TEXT, 0.6))
		x += mono.get_string_size(ct, HORIZONTAL_ALIGNMENT_LEFT, -1, GridTheme.fs(11)).x + 28.0
