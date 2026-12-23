class_name CareerSheets
extends RefCounted
## The Career's paper dockets, in the style of the shift report: incident cards, the quarter report, the annual review (three verdicts) and the ending sheet. Each one is a PaperKit sheet
## over the career screen. Text is the engine's (verdicts, results) or career_strings.gd; numbers come from the `career` query.

static func T(key: String) -> String: return TranslationServer.translate(key)
const PAPER_GREEN := Color("#2A7A52")
## glass: the verdict inks are the light tones of the same meaning
static func _gl() -> bool: return CareerKit.glass()
static func _green() -> Color: return GridTheme.GOOD if _gl() else PAPER_GREEN
static func _amber() -> Color: return GridTheme.WARN if _gl() else PaperKit.AMBER
static func _red() -> Color: return Color(1.0, 0.52, 0.45) if _gl() else PaperKit.RED
static func _ink() -> Color: return GridTheme.G_TEXT if _gl() else PaperKit.INK

static func _open(sc: CareerScreen, nm: String, w0: float, h0 := 820.0) -> Dictionary:
	var app: CbApp = sc.app
	var compact := PaperKit.compact(app)
	var h := minf(app.vs_h() - 14.0, h0)
	PaperKit.glass = _gl()   # LOOK2: the dockets are glass over the 3D look; _finish resets it
	var d := PaperKit.sheet(app, nm, minf(w0, app.vw() - 20.0), h, 0.45 if _gl() else 0.72, 14.0 if compact else 26.0)
	app.sfx("page")
	(d.vb as VBoxContainer).add_theme_constant_override("separation", 6 if compact else 10)
	return d

# ---- glass (12-24): one verdict, two figures, the warnings; the rest behind links ------------------------------------------------------
## A figure of a sheet: a dim label, the number, what it is held against.
static func _fig(row: Container, label: String, value: String, of: String, col: Color, compact: bool) -> void:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -2); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(v)
	v.add_child(GridTheme.label(label, 16, GridTheme.G_DIM, "sans")); v.add_child(GridTheme.label(value, 26 if compact else 32, col, "semi")); v.add_child(GridTheme.label(of, 16, GridTheme.G_DIM, "sans"))

## The sheet is as tall as what it shows (up to the height it was opened with); a fold calls this again.
static func _hug(d: Dictionary) -> void:
	if not _gl() or not is_instance_valid(d.get("panel")) or not d.has("body"): return
	var pn: Control = d.panel
	for i in 2:
		if not pn.is_inside_tree(): return
		await pn.get_tree().process_frame
		if not is_instance_valid(pn): return
	var sbx: Control = d.sbx; var full: float = d.full
	var h := clampf(pn.size.y - sbx.size.y + (d.body as Control).get_combined_minimum_size().y + 8.0, 160.0, full)
	pn.offset_top = -h * 0.5; pn.offset_bottom = h * 0.5

static func _fold(d: Dictionary, title: String, lines: Array, nm := "") -> Control:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for l in lines:
		var t := GridTheme.label(str(l[0]), 16, l[1] if l.size() > 1 else GridTheme.G_TEXT, "sans"); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(t)
	var f := GridTheme.fold(title, v, func(): _hug(d)); if nm != "": f.name = nm
	return f

static func _ghost(text: String, primary: bool, cb: Callable, size: int) -> Button:
	return CareerKit.btn(text, primary, cb, 16) if _gl() else PaperKit.btn(text, primary, cb, size)

## A secondary button: words on glass, the paper ghost otherwise.
static func _second(text: String, cb: Callable, compact: bool) -> Button:
	return GridTheme.link(text, cb, 17, GridTheme.G_TEXT) if _gl() else PaperKit.btn(text, false, cb, 19 if compact else 21)

## Title block: big paper title, a sub line, a dashed rule.
static func _head(vb: Control, title: String, sub: String, compact: bool, col: Color = PaperKit.INK) -> void:
	if _gl():   # a heading in sentence case, one dim line
		vb.add_child(PaperKit.lbl(title.left(1) + title.substr(1).to_lower(), 22 if compact else 26, "semi", col))
		if sub != "": vb.add_child(GridTheme.label(sub, 16, GridTheme.G_DIM, "sans"))
		return
	vb.add_child(PaperKit.lbl(title, 30 if compact else 42, "title", col))
	if sub != "": vb.add_child(PaperKit.lbl(sub, 15 if compact else 18, "mono", Color(_ink(), 0.72)))
	vb.add_child(PaperKit.rule())

## A body scroller and a button row; returns {body, row, host}.
static func _frame(d: Dictionary) -> Dictionary:
	var vb: VBoxContainer = d.vb
	var body := VBoxContainer.new(); body.add_theme_constant_override("separation", 6); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return {"body": body, "host": d.host}

static func _close(d: Dictionary, next: Callable) -> void:
	var host: Control = d.host
	if is_instance_valid(host): host.queue_free()
	if next.is_valid(): next.call()

static func _finish(sc: CareerScreen, d: Dictionary, body: Control, buttons: Array, primary: Button) -> void:
	var vb: VBoxContainer = d.vb
	var sbx := PaperKit.scroll_box(body); vb.add_child(sbx)
	vb.add_child(PaperKit.rule())
	if _gl():
		d["body"] = body; d["sbx"] = sbx; d["full"] = (d.panel as Control).offset_bottom - (d.panel as Control).offset_top
		if PaperKit.animate(): sc.app.get_tree().create_timer(0.4).timeout.connect(func(): _hug(d))   # after the slide-in, which moves the same offsets
		else: _hug(d)
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 12); row.add_theme_constant_override("v_separation", 6); vb.add_child(row)
	for b in buttons: row.add_child(b)
	(d.host as PaperHost).primary = primary
	PaperKit.slide_in(d, 50.0)
	sc.app.focus_dialog()
	if primary != null: CareerKit.focus_later(primary)
	PaperKit.glass = false

static func _para(text: String, compact: bool, col: Color = PaperKit.INK) -> Label:
	return PaperKit.lbl(text, 15 if compact else 18, "sans", col, true)

# ---- chain -----------------------------------------------------------------------------------------------------------------------
## After a quarter settles: the quarter report, then each new annual review, then the ending.
static func after_quarter(sc: CareerScreen, reviews_before: int) -> void:
	var steps: Array = [func(nx): quarter(sc, nx)]
	var n := (sc.d.reviews as Array).size()
	for i in range(reviews_before, n): steps.append(func(nx): review(sc, i, nx))
	if sc.d.get("ending") != null: steps.append(func(nx): ending(sc))
	_run(steps, 0)

static func _run(steps: Array, i: int) -> void:
	if i >= steps.size(): return
	(steps[i] as Callable).call(func(): _run(steps, i + 1))

# ---- incidents -------------------------------------------------------------------------------------------------------------------
static func incidents(sc: CareerScreen) -> void:
	var compact := PaperKit.compact(sc.app)
	var d := _open(sc, "career_incidents", 760.0, 820.0 if _gl() else 700.0)
	var host: Control = d.host
	_head(d.vb, T("CAR_INC_TITLE"), T("CAR_INC_SUB"), compact, _red())
	var body := VBoxContainer.new(); body.add_theme_constant_override("separation", 8)
	var res := PaperKit.lbl("", 15 if compact else 17, "semi", _green(), true); res.name = "Result"
	var fh: Array = [Callable()]   # the lambda refers to itself through this holder (a lambda captures plain variables by value)
	var fill := func():
		for c in body.get_children():
			body.remove_child(c)
			if c != res: c.queue_free()
		for b in sc.d.get("story", []):   # 1.9: a call while it happens, from someone with a stake in it
			if str(b.on) != "incident": continue
			if not _gl(): body.add_child(PaperKit.lbl(T("CAR_INC_CALL"), 16, "mono", Color(_ink(), 0.7), true))
			body.add_child(StoryCard.make(b, func(opt: String):
				var r := sc.act("careerStory", [str(b.id), opt]); res.text = str(r.get("message", "")); GridTheme.tint(res, _green() if bool(r.get("ok", false)) else _red()); (fh[0] as Callable).call(), compact))
		for inc in sc.d.incidents:
			var iid := str(inc.id)
			var card := PanelContainer.new(); card.name = "Inc_" + iid
			var sbx := GridTheme._sb(Color(_ink(), 0.05), Color(_red(), 0.7), 4, 2, 10.0)
			if _gl(): sbx = CareerKit.glass_card_sb(true, 14.0, 8.0); sbx.border_color = _red(); sbx.bg_color = Color(0, 0, 0, 0)   # a red rule at the left, no box
			card.add_theme_stylebox_override("panel", sbx)
			var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); card.add_child(v); body.add_child(card)
			var where := str(inc.feederId) if inc.feederId != null else T("CAR_INC_NOFEEDER")
			if _gl():   # what and where, the minutes it cost at the right; one dim line; then the two answers
				var hl := HBoxContainer.new(); v.add_child(hl)
				var nl := GridTheme.label(T("CAR_INC_LINE") % [str(inc.kindName), where], 18 if compact else 20, GridTheme.G_TEXT, "semi"); nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hl.add_child(nl)
				hl.add_child(GridTheme.label(T("CAR_G_INC_MIN") % CareerKit.num(float(inc.saidiMin), 1), 18 if compact else 20, GridTheme.G_TEXT, "semi"))
				v.add_child(_para(T("CAR_G_INC_FACTS") % [int(inc.faults), CareerKit.num(float(inc.custInt), 0)], true, GridTheme.G_DIM))
			else: v.add_child(PaperKit.lbl(T("CAR_INC_LINE") % [str(inc.kindName), where], 20 if compact else 24, "title", _red()))
			if not _gl(): v.add_child(_para(T("CAR_INC_FACTS") % [int(inc.faults), CareerKit.num(float(inc.custInt), 0), CareerKit.num(float(inc.saidiMin), 1)], compact))
			if bool(inc.exceptional): v.add_child(PaperKit.lbl(T("CAR_G_INC_EXC" if _gl() else "CAR_INC_EXC"), 14 if compact else 16, "sans" if _gl() else "mono", _amber(), true))
			if float(inc.custInt) <= 0.0:   # nobody was interrupted (the twin carried the load): nothing to decide, say so instead of offering buttons
				v.add_child(_para(T("CAR_INC_NOONE"), compact, Color(_ink(), 0.7))); continue
			var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 10); v.add_child(row)
			var tie_txt := T("CAR_INC_TIED") if bool(inc.tied) else (T("CAR_INC_TIE") % int(sc.d.get("tieSavingPct", 35)) if bool(inc.hasTie) else T("CAR_INC_NOTIE"))
			if not bool(inc.hasTie):   # 1.7: a feeder without a tie gets a note, not a dead button (fun-critic tester)
				var nt := _para(tie_txt, compact, Color(_ink(), 0.6)); nt.name = "NoTie_" + iid; row.add_child(nt)
			else:
				var tb := _ghost(tie_txt, false, func():
					var r := sc.act("careerTie", [iid]); res.text = str(r.get("message", "")); GridTheme.tint(res, _green() if bool(r.get("ok", false)) else _red()); (fh[0] as Callable).call(), 17 if compact else 19)
				tb.name = "Tie_" + iid; tb.disabled = bool(inc.tied); row.add_child(tb)
			var cb := _ghost(T("CAR_INC_CREWED") if bool(inc.crewed) else T("CAR_INC_CREW") % [int(sc.d.get("crewSavingPct", 20)), str(sc.d.get("crewCostText", ""))], false, func():
				var r := sc.act("careerCrew", [iid]); res.text = str(r.get("message", "")); GridTheme.tint(res, _green() if bool(r.get("ok", false)) else _red()); (fh[0] as Callable).call(), 17 if compact else 19)
			cb.name = "Crew_" + iid; cb.disabled = bool(inc.crewed); row.add_child(cb)
		res.visible = res.text != "" or not _gl(); body.add_child(res); _hug(d)
	fh[0] = fill
	fill.call()
	var done := PaperKit.btn(T("CAR_INC_DONE"), true, func():
		_close(d, Callable()); sc.settle(), 19 if compact else 21)
	done.name = "Done"
	(host as PaperHost).closer = func(): pass   # an incident must be answered: Esc does not skip it
	_finish(sc, d, body, [done], done)

# ---- quarter report --------------------------------------------------------------------------------------------------------------
static func quarter(sc: CareerScreen, next: Callable) -> void:
	var compact := PaperKit.compact(sc.app)
	var hist: Array = sc.d.history
	if hist.is_empty(): if next.is_valid(): next.call(); return
	var h: Dictionary = hist[hist.size() - 1]
	var d := _open(sc, "career_quarter", 760.0, 760.0 if _gl() else 640.0)
	_head(d.vb, T("CAR_QR_TITLE"), T("CAR_QR_SUB") % [int(h.year), int(h.quarter)], compact)
	var body := VBoxContainer.new(); body.add_theme_constant_override("separation", 8)
	if _gl():
		_quarter_glass(sc, d, body, h, compact)
		var goq := PaperKit.btn(T("CAR_QR_CONT"), true, func(): _close(d, next), 19 if compact else 21); goq.name = "Continue"
		(d.host as PaperHost).closer = func(): _close(d, next)
		_finish(sc, d, body, [goq], goq); return
	var bars := HBoxContainer.new(); bars.add_theme_constant_override("separation", 24); body.add_child(bars)
	var bs := CareerBar.new(); bs.ink = _ink(); bs.compact = compact; bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bs.set_vals(T("CAR_SAIDI"), float(h.saidiYtd), float(sc.d.targets.saidi), float(sc.d.expected.saidi), 1); bars.add_child(bs)
	var bf := CareerBar.new(); bf.ink = _ink(); bf.compact = compact; bf.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bf.set_vals(T("CAR_SAIFI"), float(h.saifiYtd), float(sc.d.targets.saifi), float(sc.d.expected.saifi), 2); bars.add_child(bf)
	var n1 := CareerKit.num
	body.add_child(_para(T("CAR_QR_SAIDI") % [n1.call(float(h.saidiReal), 1), n1.call(float(h.saidiExp), 1), n1.call(float(h.saidiYtd), 1), n1.call(float(sc.d.targets.saidi), 1)], compact))
	body.add_child(_para(T("CAR_QR_SAIFI") % [n1.call(float(h.saifiReal), 2), n1.call(float(h.saifiExp), 2), n1.call(float(h.saifiYtd), 2), n1.call(float(sc.d.targets.saifi), 2)], compact))
	body.add_child(PaperKit.rule())
	body.add_child(_para(T("CAR_QR_MONEY") % [str(h.revenueText), str(h.capexText), str(h.opexText), str(h.incentiveText), str(h.cashText)], compact))
	if str(h.get("opexPartsText", "")) != "": body.add_child(_para(str(h.opexPartsText), compact, Color(_ink(), 0.8)))   # what the running costs are made of
	if str(h.get("ownersText", "")) != "": body.add_child(_para(str(h.ownersText), compact, Color(_ink(), 0.8)))   # 1.13: the dividend left at the review
	if str(h.get("emergencyText", "")) != "": body.add_child(_para(str(h.emergencyText), compact, _red()))   # why capex jumped after a plant failure
	if str(sc.d.get("rollingText", "")) != "": body.add_child(_para(str(sc.d.rollingText), compact, Color(_ink(), 0.8) if bool(sc.d.get("rollingOk", true)) else _amber()))   # the 3-year rule, before the review
	if str(sc.d.get("resetWarnText", "")) != "": body.add_child(_para(str(sc.d.resetWarnText), compact, _amber()))   # the period's last year: the reset is coming
	# 1.6 Storm Coast: what readiness is costing, an offer to stand it down after a settled forecast, and a nudge when cash sits idle while SAIDI heads for a strike
	if str(sc.d.get("readyRunText", "")) != "": body.add_child(_para(str(sc.d.readyRunText), compact, Color(_ink(), 0.8)))
	if str(sc.d.get("standDownText", "")) != "":
		var sdl := _para(str(sc.d.standDownText), compact, _green()); body.add_child(sdl)
		var held := [null]   # the button itself, for the lambda (a lambda captures locals as they are when it is made)
		var sdb := PaperKit.btn(T("CAR_QR_STANDDOWN"), false, func():
			var r := sc.act("careerReadiness", [0]); sdl.text = str(r.get("message", ""))
			if bool(r.get("ok", false)) and held[0] != null: (held[0] as Control).visible = false, 17 if compact else 18)   # 1.7: the button goes once it has done its job
		held[0] = sdb; sdb.name = "StandDown"; sdb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; body.add_child(sdb)
	if str(sc.d.get("stormNudgeText", "")) != "":
		var nl := _para(str(sc.d.stormNudgeText), compact, _amber()); nl.name = "StormNudge"; body.add_child(nl)
	for po in sc.d.get("plantOut", []): body.add_child(_para(str(po), compact, _amber()))
	for r in sc.d.get("plantRisk", []):   # substation plant likely to fail this year: warned before the emergency bill, not after (Old Iron tester)
		if float(r.pFail) >= 10.0: body.add_child(_para(T("CAR_RISK") % str(r.text), compact, _red()))
	body.add_child(_para(T("CAR_QR_HEALTH") % [n1.call(float(h.avgHealth), 1), n1.call(float(h.worstHealth), 1), n1.call(float(h.lossesMWh), 0)], compact))
	body.add_child(_para(T("CAR_QR_NET") % [int(h.faults), int(h.vViolations), n1.call(float(h.firmMarginPct), 0), n1.call(float(h.maxLoadingPct), 0)], compact))
	body.add_child(_para(T("CAR_QR_CONN") % [int(h.delivered), int(h.missed)], compact))
	body.add_child(PaperKit.lbl(T("CAR_QR_NOTE"), 13 if compact else 15, "sans", Color(_ink(), 0.6), true))
	var go := PaperKit.btn(T("CAR_QR_CONT"), true, func(): _close(d, next), 19 if compact else 21); go.name = "Continue"
	(d.host as PaperHost).closer = func(): _close(d, next)
	_finish(sc, d, body, [go], go)

## Glass: the year's minutes and the cash, then only what needs a decision or is a warning; the money and the network open on a tap.
static func _quarter_glass(sc: CareerScreen, d: Dictionary, body: VBoxContainer, h: Dictionary, compact: bool) -> void:
	var n1 := CareerKit.num; var sd := sc.d
	var figs := HBoxContainer.new(); figs.add_theme_constant_override("separation", 24); body.add_child(figs)
	_fig(figs, T("CAR_G_QR_MIN"), n1.call(float(h.saidiYtd), 1), T("CAR_G_QR_MIN_OF") % [n1.call(float(sd.targets.saidi), 0), n1.call(float(h.saidiReal), 1)], GridTheme.G_TEXT if float(h.saidiYtd) <= float(sd.targets.saidi) else GridTheme.BAD, compact)
	_fig(figs, T("CAR_G_QR_CASH"), str(h.cashText), T("CAR_G_QR_CASH_OF") % str(h.revenueText), GridTheme.G_TEXT if not str(h.cashText).begins_with("-") else GridTheme.BAD, compact)
	var warn: Array = []
	if str(h.get("emergencyText", "")) != "": warn.append([str(h.emergencyText), _red()])
	if not bool(sd.get("rollingOk", true)) and str(sd.get("rollingText", "")) != "": warn.append([str(sd.rollingText), _amber()])
	if str(sd.get("resetWarnText", "")) != "": warn.append([str(sd.resetWarnText), _amber()])
	if str(sd.get("stormNudgeText", "")) != "": warn.append([str(sd.stormNudgeText), _amber(), "StormNudge"])
	for po in sd.get("plantOut", []): warn.append([str(po), _amber()])
	for r in sd.get("plantRisk", []): if float(r.pFail) >= 10.0: warn.append([T("CAR_RISK") % str(r.text), _red()])
	for w in warn:
		var wl := _para(str(w[0]), true, w[1]); if w.size() > 2: wl.name = str(w[2])
		body.add_child(wl)
	if str(sd.get("standDownText", "")) != "":
		var sdl := _para(str(sd.standDownText), true, _green()); body.add_child(sdl); var held := [null]
		var sdb := CareerKit.btn(T("CAR_QR_STANDDOWN"), false, func():
			var r := sc.act("careerReadiness", [0]); sdl.text = str(r.get("message", ""))
			if bool(r.get("ok", false)) and held[0] != null: (held[0] as Control).visible = false, 16)
		held[0] = sdb; sdb.name = "StandDown"; sdb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; body.add_child(sdb)
	var money: Array = [[T("CAR_QR_MONEY") % [str(h.revenueText), str(h.capexText), str(h.opexText), str(h.incentiveText), str(h.cashText)]]]
	for k in ["opexPartsText", "ownersText"]: if str(h.get(k, "")) != "": money.append([str(h[k]), GridTheme.G_DIM])
	if str(sd.get("readyRunText", "")) != "": money.append([str(sd.readyRunText), GridTheme.G_DIM])
	body.add_child(_fold(d, T("CAR_G_QR_MONEY"), money, "MoneyFold"))
	var net: Array = [[T("CAR_QR_SAIDI") % [n1.call(float(h.saidiReal), 1), n1.call(float(h.saidiExp), 1), n1.call(float(h.saidiYtd), 1), n1.call(float(sd.targets.saidi), 1)]],
		[T("CAR_QR_SAIFI") % [n1.call(float(h.saifiReal), 2), n1.call(float(h.saifiExp), 2), n1.call(float(h.saifiYtd), 2), n1.call(float(sd.targets.saifi), 2)]],
		[T("CAR_QR_HEALTH") % [n1.call(float(h.avgHealth), 1), n1.call(float(h.worstHealth), 1), n1.call(float(h.lossesMWh), 0)]],
		[T("CAR_QR_NET") % [int(h.faults), int(h.vViolations), n1.call(float(h.firmMarginPct), 0), n1.call(float(h.maxLoadingPct), 0)]], [T("CAR_QR_CONN") % [int(h.delivered), int(h.missed)]]]
	if bool(sd.get("rollingOk", true)) and str(sd.get("rollingText", "")) != "": net.append([str(sd.rollingText), GridTheme.G_DIM])
	net.append([T("CAR_QR_NOTE"), GridTheme.G_DIM])
	body.add_child(_fold(d, T("CAR_G_QR_NET"), net, "NetFold"))

## Glass: the verdict in words, the average against the target and the money it brings; each judge is one line with a grade, the reasons on a tap.
static func _review_glass(sc: CareerScreen, d: Dictionary, body: VBoxContainer, rv: Dictionary, compact: bool) -> void:
	var n1 := CareerKit.num; var met := bool(rv.met)
	var st := PanelContainer.new(); st.name = "Stamp"; st.add_theme_stylebox_override("panel", StyleBoxEmpty.new()); body.add_child(st)
	var vt := T("CAR_RV_MET") if met else T("CAR_RV_MISSED"); st.add_child(PaperKit.lbl(vt.left(1) + vt.substr(1).to_lower(), 26 if compact else 32, "semi", _green() if met else _red()))
	var figs := HBoxContainer.new(); figs.add_theme_constant_override("separation", 24); body.add_child(figs)
	var roll := float(rv.get("saidiRolling", rv.saidi))
	_fig(figs, T("CAR_G_RV_MIN"), n1.call(roll, 1), T("CAR_G_RV_MIN_OF") % n1.call(float(rv.saidiTarget), 0), GridTheme.G_TEXT if roll <= float(rv.saidiTarget) else GridTheme.BAD, compact)
	_fig(figs, T("CAR_G_RV_INC"), str(rv.incentiveText), T("CAR_G_RV_INC_OF"), _green() if float(rv.incentive) >= 0.0 else _red(), compact)
	if float(rv.incentive) > 0.0: sc.app.sfx("coin")
	if str(rv.get("resetText", "")) != "": body.add_child(_para(str(rv.resetText), true, _amber()))
	elif str(rv.get("nextText", "")) != "": body.add_child(_para(str(rv.nextText), true))
	var ov := int(rv.get("overloaded", 0)); var fs := int(rv.get("firmShort", 0))
	if ov + fs > 0: body.add_child(_para(T("CAR_G_RV_LOAD") % [ov, fs], true, _red()))
	for v in rv.verdicts:
		var grade := str(v.grade); var gcol := _green() if grade == "good" else (_amber() if grade == "ok" else _red()); var gw := T("CAR_GRADE_" + grade)
		var card := VBoxContainer.new(); card.name = "Verdict_" + str(v.axis); card.add_theme_constant_override("separation", 2); body.add_child(card)
		var tx := GridTheme.label(str(v.text), 16, GridTheme.G_DIM, "sans"); tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tx.visible = false
		var b := Button.new(); b.name = "Row"; b.focus_mode = Control.FOCUS_ALL; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		GridTheme.fig_row(b, str(v.who), "", gw.left(1) + gw.substr(1).to_lower() + "  ▸")
		var gl := (b.get_child(0) as Control).get_child(1) as Label; gl.label_settings = GridTheme.settings(16, gcol, "semi"); gl.name = "Grade"
		b.pressed.connect(func(): tx.visible = not tx.visible; gl.text = gl.text.left(-1) + ("▾" if tx.visible else "▸"); _hug(d)); card.add_child(b); card.add_child(tx)
	body.add_child(_fold(d, T("CAR_G_RV_BOOKS"), [[T("CAR_RV_NUMS") % [n1.call(roll, 1), n1.call(float(rv.saidiTarget), 1), n1.call(float(rv.get("saifiRolling", rv.saifi)), 2), n1.call(float(rv.saifiTarget), 2), n1.call(float(rv.saidi), 1)]],
		[T("CAR_RV_STATE") % [str(rv.cashText), str(rv.rabText), n1.call(float(rv.avgHealth), 1)]], [T("CAR_RV_LOAD") % [ov, fs] if ov + fs > 0 else T("CAR_RV_LOAD_OK"), GridTheme.G_DIM], [T("CAR_RV_NOTE"), GridTheme.G_DIM]], "BooksFold"))

# ---- annual review ---------------------------------------------------------------------------------------------------------------
static func review(sc: CareerScreen, i: int, next: Callable) -> void:
	var compact := PaperKit.compact(sc.app)
	var rv: Dictionary = sc.d.reviews[i]
	var d := _open(sc, "career_review", 800.0)
	var met := bool(rv.met)
	_head(d.vb, T("CAR_RV_TITLE"), T("CAR_RV_YEAR") % int(rv.year), compact)
	var body := VBoxContainer.new(); body.add_theme_constant_override("separation", 8)
	if _gl():
		_review_glass(sc, d, body, rv, compact)
		var gor := PaperKit.btn(T("CAR_RV_CONT"), true, func(): _close(d, next), 19 if compact else 21); gor.name = "Continue"
		(d.host as PaperHost).closer = func(): _close(d, next)
		_finish(sc, d, body, [gor], gor); return
	var top := HBoxContainer.new(); top.add_theme_constant_override("separation", 14); body.add_child(top)
	var st := PanelContainer.new(); st.name = "Stamp"; st.add_theme_stylebox_override("panel", GridTheme._sb(Color(0, 0, 0, 0), _green() if met else _red(), 6, 4, 8.0)); st.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	st.add_child(PaperKit.lbl(T("CAR_RV_MET") if met else T("CAR_RV_MISSED"), 22 if compact else 30, "title", _green() if met else _red())); top.add_child(st)
	var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", 2); tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(tv)
	var n1 := CareerKit.num
	tv.add_child(_para(T("CAR_RV_NUMS") % [n1.call(float(rv.get("saidiRolling", rv.saidi)), 1), n1.call(float(rv.saidiTarget), 1), n1.call(float(rv.get("saifiRolling", rv.saifi)), 2), n1.call(float(rv.saifiTarget), 2), n1.call(float(rv.saidi), 1)], compact))
	tv.add_child(PaperKit.lbl(T("CAR_RV_INCENTIVE") % str(rv.incentiveText), 17 if compact else 22, "semi", _green() if float(rv.incentive) >= 0.0 else _red()))
	if float(rv.incentive) > 0.0: sc.app.sfx("coin")   # 1.7: the regulator pays: coins
	# next year's targets, at the top where they are seen (a tester found the five-year reset below the fold): the reset in amber, the yearly step plainly
	if str(rv.get("resetText", "")) != "": tv.add_child(_para(str(rv.resetText), compact, _amber()))
	elif str(rv.get("nextText", "")) != "": tv.add_child(_para(str(rv.nextText), compact, Color(_ink(), 0.8)))
	body.add_child(PaperKit.rule())
	var k := 0
	for v in rv.verdicts:
		k += 1
		var card := PanelContainer.new(); card.name = "Verdict_" + str(v.axis)
		var grade := str(v.grade); var gcol := _green() if grade == "good" else (_amber() if grade == "ok" else _red())
		card.add_theme_stylebox_override("panel", GridTheme._sb(Color(_ink(), 0.04), Color(gcol, 0.8), 4, 2, 10.0)); body.add_child(card)
		var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 12); card.add_child(hb)
		var vv := VBoxContainer.new(); vv.add_theme_constant_override("separation", 2); vv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hb.add_child(vv)
		vv.add_child(PaperKit.lbl(str(v.who), 17 if compact else 20, "semi", PaperKit.INK))
		vv.add_child(_para(str(v.text), compact))
		var gp := PanelContainer.new(); gp.name = "Grade"; gp.add_theme_stylebox_override("panel", GridTheme._sb(Color(0, 0, 0, 0), gcol, 5, 3, 6.0)); gp.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		gp.add_child(PaperKit.lbl(T("CAR_GRADE_" + grade), 18 if compact else 22, "title", gcol)); hb.add_child(gp)
	body.add_child(_para(T("CAR_RV_STATE") % [str(rv.cashText), str(rv.rabText), n1.call(float(rv.avgHealth), 1)], compact, Color(_ink(), 0.8)))
	var ov := int(rv.get("overloaded", 0)); var fs := int(rv.get("firmShort", 0))   # the load index: feeders over their rating at peak, primaries short of firm capacity
	body.add_child(_para(T("CAR_RV_LOAD") % [ov, fs] if ov + fs > 0 else T("CAR_RV_LOAD_OK"), compact, _red() if ov + fs > 0 else Color(_ink(), 0.8)))
	body.add_child(PaperKit.lbl(T("CAR_RV_NOTE"), 13 if compact else 15, "sans", Color(_ink(), 0.6), true))
	var go := PaperKit.btn(T("CAR_RV_CONT"), true, func(): _close(d, next), 19 if compact else 21); go.name = "Continue"
	(d.host as PaperHost).closer = func(): _close(d, next)
	_finish(sc, d, body, [go], go)

## Glass: the title you earned and the score, where people ended up; the answers given, the score's parts, the books and the code open on a tap.
static func _ending_glass(sc: CareerScreen, d: Dictionary, body: VBoxContainer, c: Dictionary, compact: bool) -> void:
	var n1 := CareerKit.num
	var ys := _para(T("CAR_ED_YEARS") % [int(c.yearsMet), (c.reviews as Array).size()], true); body.add_child(ys)
	if str(c.get("weekly", "")) != "":
		body.add_child(_para(T("CAR_ED_WEEKLY") % [str(c.weekly), Career.weekly_record(str(c.weekly), int(c.boardScore))], true))
		var bl := _para("", true, GridTheme.G_DIM); bl.name = "BoardLine"; body.add_child(bl); Career.board_submit(sc.app, c, bl)
	var sf: Array = c.get("shortfalls", [])
	if str(c.ending) != "chiefEngineer" and not sf.is_empty(): body.add_child(_fold(d, T("CAR_G_ED_SHORT"), sf.map(func(x): return [str(x)]), "ShortFold"))
	var ep: Array = c.get("epilogue", [])
	if not ep.is_empty():
		var eh := GridTheme.label(T("CAR_ED_AFTER"), 16, GridTheme.G_DIM, "sans"); body.add_child(eh)
		eh.name = "After"
		for line in ep: body.add_child(_para(str(line), true))
	var rc: Array = c.get("recap", [])
	if not rc.is_empty(): body.add_child(_fold(d, T("CAR_ED_RECAP"), rc.map(func(x): return [str(x)]), "Recap"))
	var pt: Array = []
	for sp in c.get("scoreParts", []): if int(sp.points) != 0: pt.append([str(sp.text), _red() if int(sp.points) < 0 else GridTheme.G_TEXT])
	if not pt.is_empty(): body.add_child(_fold(d, T("CAR_G_ED_PARTS"), pt, "ScoreParts"))
	var bk: Array = [[T("CAR_ED_CHARTER") % str(c.get("charterName", ""))]]; var missed: Array = []
	for rv in c.reviews: if not bool(rv.met): missed.append(str(int(rv.year)))
	if not missed.is_empty(): bk.append([T("CAR_ED_MISSED") % ", ".join(missed)])
	bk.append([T("CAR_ED_HEALTH") % [n1.call(float(c.health), 1), n1.call(float(c.startHealth), 1)]]); bk.append([T("CAR_ED_CASH") % [str(c.cashText), str(c.netIncentiveText)]])
	body.add_child(_fold(d, T("CAR_G_RV_BOOKS"), bk, "BooksFold"))
	var again := PaperKit.btn(T("CAR_ED_AGAIN"), true, func(): _close(d, Callable()); sc.close(); Career.start(sc.app), 19 if compact else 21); again.name = "Again"
	var cp := _second(T("CAR_ED_COPY"), func(): DisplayServer.clipboard_set(str(c.code)), compact); cp.name = "Copy"; cp.tooltip_text = str(c.code)
	var look := _second(T("CAR_ED_LOOK"), func(): _close(d, Callable()), compact); look.name = "Look"
	var leave := _second(T("CAR_ED_LEAVE"), func(): _close(d, Callable()); sc.close(), compact); leave.name = "Leave"
	(d.host as PaperHost).closer = func(): _close(d, Callable())
	_finish(sc, d, body, [again, look, cp, leave], again)

# ---- ending ----------------------------------------------------------------------------------------------------------------------
static func ending(sc: CareerScreen) -> void:
	var compact := PaperKit.compact(sc.app)
	var c: Dictionary = sc.d
	var d := _open(sc, "career_ending", 800.0)
	var good := str(c.ending) == "chiefEngineer" or str(c.ending) == "steady"
	if _gl(): _head(d.vb, str(c.endingText), T("CAR_ED_TITLE").left(1) + T("CAR_ED_TITLE").substr(1).to_lower(), compact, _green() if good else _red())
	else: _head(d.vb, T("CAR_ED_TITLE"), "", compact, _green() if good else _red())
	var body := VBoxContainer.new(); body.add_theme_constant_override("separation", 8)
	if not _gl(): body.add_child(PaperKit.lbl(str(c.endingText), 34 if compact else 52, "title", _green() if good else _red(), true))
	body.add_child(PaperKit.lbl(T("CAR_ED_SCORE") % roundi(float(c.score)), 28 if compact else 40, "semi", PaperKit.INK))
	if _gl(): _ending_glass(sc, d, body, c, compact); return
	# 1.9: the run told as a story first: where each person ended up, then the ten years in the answers given; the numbers follow
	var ep: Array = c.get("epilogue", [])
	if not ep.is_empty():
		var eh := PaperKit.lbl(T("CAR_ED_AFTER"), 20 if compact else 24, "title", PaperKit.INK, true); eh.name = "After"; body.add_child(eh)
		for line in ep: body.add_child(_para(str(line), compact, Color(_ink(), 0.9)))
	var rc: Array = c.get("recap", [])
	if not rc.is_empty():
		var rh := PaperKit.lbl(T("CAR_ED_RECAP"), 20 if compact else 24, "title", PaperKit.INK, true); rh.name = "Recap"; body.add_child(rh)
		for line in rc: body.add_child(_para("· " + str(line), compact))
	if not (ep.is_empty() and rc.is_empty()): body.add_child(PaperKit.rule())
	var parts := VBoxContainer.new(); parts.name = "ScoreParts"; parts.add_theme_constant_override("separation", 0); body.add_child(parts)   # where the score came from (both 1.4 testers asked)
	for sp in c.get("scoreParts", []):
		if int(sp.points) != 0: parts.add_child(PaperKit.lbl(str(sp.text), 13 if compact else 15, "mono", _red() if int(sp.points) < 0 else Color(_ink(), 0.75), true))
	body.add_child(_para(T("CAR_ED_CHARTER") % str(c.get("charterName", "")), compact))
	if str(c.get("weekly", "")) != "":   # the weekly district: keep this device's best for the week
		body.add_child(_para(T("CAR_ED_WEEKLY") % [str(c.weekly), Career.weekly_record(str(c.weekly), int(c.boardScore))], compact))
		var bl := _para("", compact, Color(_ink(), 0.8)); bl.name = "BoardLine"; body.add_child(bl)
		Career.board_submit(sc.app, c, bl)
	var n1 := CareerKit.num
	body.add_child(_para(T("CAR_ED_YEARS") % [int(c.yearsMet), (c.reviews as Array).size()], compact))
	var missed: Array = []
	for rv in c.reviews:
		if not bool(rv.met): missed.append(str(int(rv.year)))
	if not missed.is_empty(): body.add_child(_para(T("CAR_ED_MISSED") % ", ".join(missed), compact, Color(_ink(), 0.8)))   # which years, not only how many (Old Iron tester)
	body.add_child(_para(T("CAR_ED_HEALTH") % [n1.call(float(c.health), 1), n1.call(float(c.startHealth), 1)], compact))
	body.add_child(_para(T("CAR_ED_CASH") % [str(c.cashText), str(c.netIncentiveText)], compact))
	var sf: Array = c.get("shortfalls", [])
	if str(c.ending) != "chiefEngineer" and not sf.is_empty():   # what kept this career from Chief Engineer, in the engine's words
		body.add_child(PaperKit.lbl(T("CAR_ED_SHORT"), 15 if compact else 17, "semi", _red(), true))
		for line in sf: body.add_child(_para("· " + str(line), compact, _red()))
	body.add_child(PaperKit.rule())
	body.add_child(PaperKit.lbl(T("CAR_ED_CODE"), 14 if compact else 16, "mono", Color(_ink(), 0.72), true))
	var le := LineEdit.new(); le.name = "Code"; le.text = str(c.code); le.editable = false; le.select_all_on_focus = true; le.add_theme_font_override("font", GridTheme.font("mono")); le.add_theme_font_size_override("font_size", GridTheme.fs(14))
	le.add_theme_color_override("font_uneditable_color", _ink()); le.add_theme_color_override("font_color", _ink())
	le.add_theme_stylebox_override("normal", GridTheme._sb(Color(_ink(), 0.06), Color(_ink(), 0.5), 4, 1, 8.0)); le.add_theme_stylebox_override("read_only", GridTheme._sb(Color(_ink(), 0.06), Color(_ink(), 0.5), 4, 1, 8.0)); body.add_child(le)
	var again := PaperKit.btn(T("CAR_ED_AGAIN"), true, func(): _close(d, Callable()); sc.close(); Career.start(sc.app), 19 if compact else 21); again.name = "Again"
	var cp := PaperKit.btn(T("CAR_ED_COPY"), false, func(): DisplayServer.clipboard_set(str(c.code)), 19 if compact else 21); cp.name = "Copy"
	var look := PaperKit.btn(T("CAR_ED_LOOK"), false, func(): _close(d, Callable()), 19 if compact else 21); look.name = "Look"
	var leave := PaperKit.btn(T("CAR_ED_LEAVE"), false, func(): _close(d, Callable()); sc.close(), 19 if compact else 21); leave.name = "Leave"
	(d.host as PaperHost).closer = func(): _close(d, Callable())
	_finish(sc, d, body, [again, cp, look, leave], again)
