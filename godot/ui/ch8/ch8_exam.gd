class_name Ch8Exam
extends Ch8Base
## L36 Exam Bridge: the givens of a small 11 kV feeder (wire, three sections with loads and devices, fault and repair rates), three prediction boxes (far-end voltage drop, SAIFI, SAIDI)
## and the "why" card (which equation governs the drop). After the run the engine's answers appear beside each prediction with a tick or a cross. Display and input only: the engine marks the exam.
const IDS := ["dropPct", "saifi", "saidi"]
const UNITS := {"dropPct": "%", "saifi": "/yr", "saidi": "min"}

func _init() -> void:
	super._init(); scenario = "L36"; name = "Ch8Exam"
	for k in IDS: _edit(k, 92.0)

func _submit(key: String) -> void: _predict_submit(key, key, str(UNITS[key]))

func _after_refresh() -> void:
	for k in IDS: _sync_predict(k, k)

## 1.9: the "why" rows are one line each and as wide as the panel allows (450 px with two wrapped lines ran out of their boxes at the 16 px floor)
func _why_w(ip: Rect2) -> float: return clampf(ip.size.x - (0.0 if _look3() and not _revealed() else 260.0), 450.0, 820.0)   # 12-24: until the verdict needs the room at the right, the answers use it (the first one was cut)

## In 3D the three boxes sit on the exam sheet (1128c, like WO-18's) and the panel keeps only the "why" card, one row higher.
func _sheet3() -> bool: return _look3() and not _phone()
func _wy() -> float: return -54.0 if _sheet3() else 0.0
func _exam_sheet() -> bool: return true
var _givens := false   ## 12-23: the givens are unfolded above the three questions
func _sheet_closed_h() -> float: return 0.0 if _givens or not _sheet3() else 38.0 + (40.0 + (18.0 if _revealed() and not _ph3() else 0.0)) * IDS.size() + 46.0
func _givens_rect() -> Rect2:
	var r := _sheet_rect(); return Rect2(Vector2(r.end.x - 12.0 - 140.0, r.end.y - 38.0), Vector2(140, 30))
func _stage_rects() -> Array: return [_sheet_rect()] if _sheet3() else []

func _build_panel(ip: Rect2) -> void:
	if not _sheet3():
		for k in IDS.size():
			var e: LineEdit = edits[IDS[k]]; e.position = ip.position + Vector2(214.0 * k, 20.0); e.size = Vector2(92, 30)
			_cap(ip, 214.0 * k, 12, T("C8_QS_" + IDS[k]))
	if _sheet3(): _add_chip(_givens_rect(), "givens", "")
	_cap(ip, 0, 66 + _wy(), T("C8_WHY_CAP"))
	var ch: Array = q.why.choices
	for k in ch.size(): _c(ip, 0, 72.0 + _wy() + 36.0 * k, _why_w(ip), 32, "", "why", str(ch[k].id), str(q.why.chosen) == str(ch[k].id))

func _has_rows() -> bool: return _ph3()   # a desk has room for the three answers as they are
func _settings() -> Array:
	var cur := T("C4_UNSET"); var o: Array = []
	for c in q.why.choices:
		var on := str(q.why.chosen) == str(c.id); if on: cur = str(c.text)
		o.append(_o(str(c.text), "why", str(c.id), on))
	return [{"n": T("R_WHY"), "v": cur, "o": o}]
func _checks() -> Array: return [] if not _revealed() else [[T("C8_WHY_RIGHT") if bool(q.get("whyOk", false)) else T("C8_WHY_WRONG"), bool(q.get("whyOk", false))]]
func _layout_rows() -> void:
	super._layout_rows(); _add_chip(_givens_rect(), "givens", ""); cw.clear(); caps.clear()
	cw.append({"r": _givens_rect(), "label": "", "sub": "", "on": false, "id": "givens", "arg": ""})

func _pressed(h: Dictionary, _p: Vector2) -> void:
	if str(h.id) == "why": _act("answerWhy", [str(h.arg)])
	if str(h.id) == "givens": _givens = not _givens; _gs = 0.0; layout(); queue_redraw()

func _body(ip: Rect2) -> void:
	if not _sheet3():
		for k in IDS.size():
			var e: LineEdit = edits[IDS[k]]; _text(_mono(), 11, e.position + Vector2(98.0, 20.0), T("C8_U_" + IDS[k]), Color(GridTheme.TEXT, 0.7))
	if _revealed(): _text(_semi(), 11, ip.position + Vector2(_why_w(ip) + 20.0, 92.0 + _wy()), T("C8_WHY_RIGHT") if bool(q.get("whyOk", false)) else T("C8_WHY_WRONG"), _good(bool(q.get("whyOk", false))))

func _over(ip: Rect2) -> void:
	var ch: Array = q.why.choices
	for k in ch.size():
		var r := Rect2(ip.position + Vector2(0, 72.0 + _wy() + 36.0 * k), Vector2(_why_w(ip), 32)); var on := str(q.why.chosen) == str(ch[k].id)
		var fz := GridText.floor_size(self, GridTheme.fs(10))
		var txt := str(ch[k].text); var f := _semi()
		while txt.length() > 4 and f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fz).x > r.size.x - 20.0: txt = txt.left(txt.length() - 2).strip_edges() + "…"
		GridText.ds(self, f, r.position + Vector2(10.0, r.size.y * 0.5 + fz * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, GridTheme.SODIUM if on else Color(GridTheme.TEXT, 0.85))

func _draw_stage() -> void:
	if _look3(): _draw_stage3(); return
	var sb := _sbox(380.0); var w := sb.size.x + 60.0; var top := sb.position.y; var bh := sb.size.y
	var g: Dictionary = q.givens; var secs: Array = g.sections
	var gr := Rect2(Vector2(30.0, top), Vector2(minf(w * 0.46, 860.0), bh))
	var lines := [[T("C8_G_LINE") % [int(g.kV), str(g.conductor), WorkOrder.num(float(g.rOhmKm)), WorkOrder.num(float(g.xOhmKm))], Color(GridTheme.TEXT, 0.9)]]
	for s in secs:
		lines.append([T("C8_G_SEC") % [str(s.id), WorkOrder.num(float(s.km)), int(s.customers), WorkOrder.num(float(s.kw)), WorkOrder.num(float(s.kvar)), T("C8_DEV_" + str(s.device))], Color(GridTheme.TEXT, 0.85)])
	lines.append([T("C8_G_FAULTS") % [WorkOrder.num(float(g.lambdaPerKm)), WorkOrder.num(float(g.repairH)), WorkOrder.num(float(g.manualH))], Color(GridTheme.TEXT, 0.85)])
	lines.append([T("C8_G_TASK"), GridTheme.SODIUM]); lines.append([T("C8_G_THINK"), Color(GridTheme.TEXT, 0.6)])
	_lines(gr, T("C8_GIV_CAP"), lines, 12, 8.0)
	# right: the three sections as a line, then the answers
	var rr := Rect2(Vector2(gr.end.x + 12.0, top), Vector2(maxf(w - 30.0 - gr.end.x - 12.0, 300.0), bh)); _card(rr)
	_text(_semi(), 11, rr.position + Vector2(12.0, 20.0), T("C8_DIAG_CAP"), GridTheme.SODIUM)
	var km := 0.0
	for s in secs: km += float(s.km)
	var x0 := rr.position.x + 70.0; var span := rr.size.x - 70.0 - 40.0; var ly := rr.position.y + 90.0; var x := x0
	draw_rect(Rect2(Vector2(rr.position.x + 16.0, ly - 14.0), Vector2(28, 28)), Color(GridTheme.INK).lightened(0.15)); draw_rect(Rect2(Vector2(rr.position.x + 16.0, ly - 14.0), Vector2(28, 28)), GridTheme.SODIUM_DIM, false, 1.5)
	draw_line(Vector2(rr.position.x + 44.0, ly), Vector2(x0, ly), GridTheme.LIVE, 4.0)
	for s in secs:
		var l := span * float(s.km) / km; var a := Vector2(x, ly); var b := Vector2(x + l, ly)
		draw_line(a, b, GridTheme.LIVE, 4.0); draw_circle(b, 6.0, GridTheme.SODIUM)
		_text(_semi(), 11, (a + b) * 0.5 + Vector2(-50.0, -22.0), "%s  %s" % [str(s.id), T("C8_KM") % WorkOrder.num(float(s.km))], GridTheme.TEXT, 100.0, 1)
		_houses((a + b) * 0.5 + Vector2(-30.0, 14.0), int(s.customers), Color(GridTheme.TEXT, 0.55))
		_text(_mono(), 10, (a + b) * 0.5 + Vector2(-60.0, 52.0), T("C8_G_LOAD") % [WorkOrder.num(float(s.kw)), WorkOrder.num(float(s.kvar))], Color(GridTheme.TEXT, 0.7), 120.0, 1)
		var dev := str(s.device)
		if dev != "none":
			var col := GridTheme.COPPER if dev == "manual" else GridTheme.GOOD
			draw_rect(Rect2(a - Vector2(8, 8), Vector2(16, 16)), Color(GridTheme.INK)); draw_rect(Rect2(a - Vector2(8, 8), Vector2(16, 16)), col, false, 2.5); draw_rect(Rect2(a - Vector2(4, 4), Vector2(8, 8)), col)
			_text(_mono(), 10, a + Vector2(-30.0, -14.0), T("C8_DEV_SHORT_" + dev), col, 60.0, 1)
		x += l
	_answers(rr, rr.position.y + 190.0)

## The three predictions beside the engine's answers (after the run), from y down.
func _answers(rr: Rect2, y0: float) -> void:
	var y := y0
	_text(_semi(), 11, Vector2(rr.position.x + 12.0, y), T("C8_ANS_CAP"), GridTheme.SODIUM); y += 12.0
	for qq in q.questions:
		var id := str(qq.id); y += 34.0
		_text(_mono(), 12, Vector2(rr.position.x + 14.0, y), T("C8_QS_" + id), GridTheme.TEXT)
		var mine = qq.get("predicted")
		_text(_mono(), 12, Vector2(rr.position.x + 14.0, y + 16.0), (T("C8_YOURS") % (WorkOrder.num(float(mine)) + " " + T("C8_U_" + id))) if mine != null else T("C8_NO_GUESS"), Color(GridTheme.TEXT, 0.7))
		if _revealed() and qq.get("actual") != null:
			var ok := bool(qq.get("within5", false)); var err = qq.get("errPct")
			if _ph3(): _text(_semi(), 12, Vector2(r.end.x - 270.0, y + 23.0), ("✓ " if ok else "✗ ") + WorkOrder.num(float(qq.actual)), _good(ok), 86.0, 2); y += rh; continue
			_text(_mono(), 13, Vector2(rr.position.x + 14.0, y + 33.0), (T("C8_ANSWER") % WorkOrder.num(float(qq.actual))) + ("  ✓" if ok else "  ✗") + ((("  " + T("C8_OFF_BY") % WorkOrder.num(float(err)))) if err != null else ""), _good(ok), rr.size.x - 28.0, 2)
		y += 18.0
	var made := 0
	for qq in q.questions: if qq.get("predicted") != null: made += 1
	_text(_mono(), 11, Vector2(rr.position.x + 14.0, rr.end.y - 16.0), T("C8_MADE") % made, _good(made == 3))

## The 3D feeder: the givens and the answers stay as glass cards over the sky (the prediction boxes and the why card are in the panel); each section's village says its load and device.
func _draw_stage3() -> void:
	_draw_sheet3()
	if GridTheme.charts_folded: return
	var secs3: Array = q.givens.sections
	_pin("sub", [T("C8_SUB_PIN")], [GridTheme.G_TEXT], 22.0)
	for s in secs3:
		var ln := ["%s  %s" % [str(s.id), T("C8_KM") % WorkOrder.num(float(s.km))], T("C8_HOMES_PIN") % int(s.customers), T("C8_G_LOAD") % [WorkOrder.num(float(s.kw)), WorkOrder.num(float(s.kvar))]]; var cl := [GridTheme.G_TEXT, GridTheme.G_DIM, GridTheme.G_DIM]
		if str(s.device) != "none": ln.append(T("C8_DEV_SHORT_" + str(s.device))); cl.append(GridTheme.COPPER if str(s.device) == "manual" else GridTheme.GOOD)
		_pin(str(s.id), ln, cl, 20.0)

## The exam sheet (1128c, like WO-18's): docked at the right edge and kept when the charts fold. Givens on top (the wheel scrolls them), the three
## predictions with their boxes at the foot, the engine's answer under each after the run.
func _draw_sheet3() -> void:
	var r := _sheet_rect(); _sheet_frame(r, T("C7_SHEET")); var rv := _revealed()
	_pins.append(r)
	var g: Dictionary = q.givens; var secs: Array = g.sections
	var lines := [[T("C8_G_LINE") % [int(g.kV), str(g.conductor), WorkOrder.num(float(g.rOhmKm)), WorkOrder.num(float(g.xOhmKm))], Color(GridTheme.TEXT, 0.9)]]
	for s in secs:
		lines.append([T("C8_G_SEC") % [str(s.id), WorkOrder.num(float(s.km)), int(s.customers), WorkOrder.num(float(s.kw)), WorkOrder.num(float(s.kvar)), T("C8_DEV_" + str(s.device))], Color(GridTheme.TEXT, 0.85)])
	lines.append([T("C8_G_FAULTS") % [WorkOrder.num(float(g.lambdaPerKm)), WorkOrder.num(float(g.repairH)), WorkOrder.num(float(g.manualH))], Color(GridTheme.TEXT, 0.85)])
	lines.append([T("C8_G_TASK"), GridTheme.SODIUM]); lines.append([T("C8_G_THINK"), Color(GridTheme.TEXT, 0.6)])
	var rh := 40.0 + (18.0 if rv and not _ph3() else 0.0); var solo := _givens and _ph3()   # a phone: the givens take the whole sheet, the questions come back when they shut
	var qy := r.end.y - 46.0 - 30.0 - rh * IDS.size() if _givens else r.position.y + 8.0
	if _givens:
		_text(_semi(), 11, r.position + Vector2(12.0, 54.0), T("C8_GIV_CAP"), GridTheme.G_DIM)
		_sheet_lines(r, r.position.y + 64.0, (qy - 8.0) if not solo else r.end.y - 50.0, lines)
		if not solo: draw_line(Vector2(r.position.x + 12.0, qy), Vector2(r.end.x - 12.0, qy), Color(GridTheme.TEXT, 0.18), 1.0)
		if not solo: _text(_semi(), 11, Vector2(r.position.x + 12.0, qy + 22.0), T("C8_SHEET_Q"), GridTheme.G_DIM)
	_chip(_givens_rect(), T("C8_G_FOLD") + ("  ▾" if _givens else "  ▸"), "", false, "givens")
	var y := qy + 30.0; var made := 0
	for qq in q.questions:
		var id := str(qq.id)
		if not edits.has(id): continue
		if qq.get("predicted") != null: made += 1
		if solo: (edits[id] as LineEdit).visible = false; continue
		_text(_mono(), 12, Vector2(r.position.x + 12.0, y + 23.0), T("C8_QS_" + id), GridTheme.TEXT)
		var e: LineEdit = edits[id]; e.position = Vector2(r.end.x - 12.0 - 92.0 - 70.0, y + 4.0); e.size = Vector2(92, 30); e.visible = true
		_text(_mono(), 11, Vector2(r.end.x - 12.0 - 64.0, y + 23.0), T("C8_U_" + id), Color(GridTheme.TEXT, 0.7))
		if rv and qq.get("actual") != null:
			var ok := bool(qq.get("within5", false)); var err = qq.get("errPct")
			if _ph3(): _text(_semi(), 12, Vector2(r.end.x - 270.0, y + 23.0), ("✓ " if ok else "✗ ") + WorkOrder.num(float(qq.actual)), _good(ok), 86.0, 2); y += rh; continue
			_text(_mono(), 12, Vector2(r.position.x + 24.0, y + 46.0), (T("C8_ANSWER") % WorkOrder.num(float(qq.actual))) + ("  ✓" if ok else "  ✗") + ((("  " + T("C8_OFF_BY") % WorkOrder.num(float(err)))) if err != null else ""), _good(ok))
		y += rh
	_text(_mono(), 11, Vector2(r.position.x + 12.0, r.end.y - 18.0), T("C8_MADE") % made, GridTheme.GOOD if made == 3 else GridTheme.G_DIM)
