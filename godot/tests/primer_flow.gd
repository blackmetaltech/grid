extends RefCounted
## Concept primers (owner 11-29), inside the full app (main.gd game_smoke runs it after the paper flow): on a fresh save every job that
## introduces an idea opens its primer card before the work order, once; Skip closes it and the work order follows; the same job again
## goes straight to the work order; the work order's button and the Codex replay it; the live demos print the engine's own numbers
## (the `primer` query) at every stop; the authored text keeps the rules (no digits, sentence case, no "real X", no exclamation marks,
## at most four steps); at 1280x800 and 1920x1080 the card fits the window, no text is under 16 px and no diagram label overlaps another.
## Pass 2 (11-30): Next walks one step at a time and the picture changes at every step (each sentence has its picture); every element in a
## picture is labelled; a card's first step has no formula and a formula's symbols were named in words first (this card or an earlier one);
## the layout is checked at every step; the chapter 2-8 demos read the engine at every stop.
## Pass 3 (11-30): one colour per role: every "col" in every picture and every demo stop names a role of PrimerDiagram.ROLES, and a label whose
## words name one quantity (voltage, current, power, reactive, frequency) carries that quantity's colour (or the failure / fine colour when it
## says so); each demo keeps the card's own drawing (every part of the step picture is still there, the keyed parts moved by the engine);
## the demo's labels stay apart and inside at every stop.

static func _frames(app: CbApp, n := 3) -> void:
	for i in n: await app.get_tree().process_frame

static func _find(n: Node, pred: Callable, out: Array) -> void:
	if pred.call(n): out.append(n)
	for c in n.get_children(): _find(c, pred, out)

static func _button(root: Node, nm: String) -> Button:
	if root == null: return null
	var out: Array = []; _find(root, func(n): return n is Button and n.name == nm, out)
	return out[0] if not out.is_empty() else null

static func _texts(root: Node) -> String:
	var out: Array = []; _find(root, func(n): return n is Label or n is Button, out)
	return " | ".join(out.map(func(l): return str(l.text)))

static func _n(x: float, d: int) -> String: return ("%." + str(d) + "f") % x

static func run(app: CbApp) -> void:
	var ck := CbSmoke._check
	var auto0 := WorkOrder.auto; var quiet0: bool = app.quiet; var win0 := app.get_window().size
	WorkOrder.auto = true; app.quiet = false
	GridSettings.reset_progress()
	_text_rules(app, ck)
	for id in PrimerData.PRIMERS:
		for st in PrimerCard.steps_of(str(id)): _roles(ck, PrimerDiagram.resolve(PrimerCard.pic_of(str(id)), st).prims, "%s step %d" % [id, st + 1])
	# ---- every job that introduces an idea: the card first, once ----
	for job in PrimerData.JOBS:
		var want: Array = PrimerData.for_job(str(job))
		GridLoading.start(app, str(job)); await _frames(app, 16)
		ck.call(PrimerCard.is_open() and app.modal() != null and app.modal().name == "primer", "primer flow %s: a fresh job opens its primer card on top" % job)
		ck.call(PrimerCard.ids == want, "primer flow %s: the card holds the job's primers %s (%s)" % [job, str(want), str(PrimerCard.ids)])
		ck.call(not WorkOrder.is_open(), "primer flow %s: the work order waits under the card" % job)
		if PrimerCard.is_open():
			var t := _texts(PrimerCard.host_node())
			ck.call(t.contains(str(PrimerData.get_primer(str(want[0])).title)), "primer flow %s: the first page shows its title" % job)
			var sk := _button(PrimerCard.host_node(), "PrimerSkip")
			ck.call(sk != null, "primer flow %s: the card has Skip" % job)
			if sk != null: sk.pressed.emit()
			await _frames(app, 4)
		ck.call(not PrimerCard.is_open() and WorkOrder.is_open(), "primer flow %s: Skip closes the card and the work order follows" % job)
		for id in want: ck.call(GridSettings.seen("primer:" + str(id)), "primer flow %s: %s is marked shown" % [job, id])
		WorkOrder.close_now()
		GridLoading.start(app, str(job)); await _frames(app, 16)
		ck.call(not PrimerCard.is_open() and WorkOrder.is_open(), "primer flow %s: the same job again goes straight to the work order" % job)
		# replay from the work order: every page, Back and Next, the last button closes back to the work order
		var rp := _button(WorkOrder.host_node(), "PrimerReplay")
		ck.call(rp != null, "primer flow %s: the work order has the primer button" % job)
		if rp != null:
			rp.pressed.emit(); await _frames(app, 4)
			ck.call(PrimerCard.is_open() and not WorkOrder.is_open() and PrimerCard.ids == want, "primer flow %s: the work order's button replays the card" % job)
			for k in want.size():
				var n := PrimerCard.steps_of(str(want[k]))
				for st in n:
					ck.call(PrimerCard.page == k and PrimerCard.step == st and _texts(PrimerCard.host_node()).contains(str(PrimerData.get_primer(str(want[k])).title)), "primer flow %s: page %d step %d is %s" % [job, k + 1, st + 1, want[k]])
					var bk := _button(PrimerCard.host_node(), "PrimerBack")
					ck.call(bk != null and bk.disabled == (k == 0 and st == 0), "primer flow %s: Back is live except on the very first step (page %d step %d)" % [job, k + 1, st + 1])
					if st == 1 and bk != null:   # Back returns one step, Next comes back
						bk.pressed.emit(); await _frames(app, 2)
						ck.call(PrimerCard.page == k and PrimerCard.step == 0, "primer flow %s: Back goes one step back" % job)
						var nx0 := _button(PrimerCard.host_node(), "PrimerNext")
						if nx0 != null: nx0.pressed.emit()
						await _frames(app, 2)
					var nx := _button(PrimerCard.host_node(), "PrimerNext")
					if nx != null: nx.pressed.emit()
					await _frames(app, 3)
			ck.call(not PrimerCard.is_open() and WorkOrder.is_open(), "primer flow %s: the last page closes back to the work order" % job)
		WorkOrder.close_now(); await _frames(app, 2)
	# ---- a job that introduces nothing new opens no card ----
	GridLoading.start(app, "L07"); await _frames(app, 16)
	ck.call(not PrimerCard.is_open() and WorkOrder.is_open(), "primer flow: a job with no new idea (L07) goes straight to the work order" if not PrimerData.JOBS.has("L07") else "primer flow: L07 card")
	WorkOrder.close_now(); await _frames(app, 2)
	# ---- the Codex lists every primer and replays it ----
	PrimerCodex.open(app); await _frames(app, 3)
	ck.call(PrimerCodex.is_open(), "primer flow: the Codex opens")
	for id in PrimerData.PRIMERS: ck.call(_button(PrimerCodex._d.host, "Codex_" + str(id)) != null, "primer flow: the Codex lists %s" % id)
	var first_id := str(PrimerData.PRIMERS.keys()[0])
	var cb := _button(PrimerCodex._d.host, "Codex_" + first_id)
	if cb != null:
		cb.pressed.emit(); await _frames(app, 4)
		ck.call(PrimerCard.is_open() and PrimerCard.ids == [first_id] and not PrimerCodex.is_open(), "primer flow: a Codex entry replays its primer")
		for st in PrimerCard.steps_of(first_id):
			var nx := _button(PrimerCard.host_node(), "PrimerNext")
			if nx != null: nx.pressed.emit()
			await _frames(app, 3)
		ck.call(not PrimerCard.is_open() and PrimerCodex.is_open(), "primer flow: closing the replay (after its last step) comes back to the Codex")
	PrimerCodex.close_now(); await _frames(app, 2)
	await _keys(app, ck)
	# ---- the demos print the engine's numbers at every stop; the layout holds at both sizes ----
	for res in [Vector2i(1920, 1080), Vector2i(1280, 800)]:
		app.get_window().size = res; await _frames(app, 4)
		for id in PrimerData.PRIMERS:
			PrimerCard.open(app, [str(id)], Callable(), true); await _frames(app, 4)
			for st in PrimerCard.steps_of(str(id)):
				if st > 0: PrimerCard.next(app); await _frames(app, 2)
				_layout(app, ck, "%s step %d at %dx%d" % [id, st + 1, res.x, res.y])
			var dk := str(PrimerData.get_primer(str(id)).get("demo", ""))
			ck.call(dk == "" or PrimerCard.demo != null, "primer demo %s: the live demo is on at its step" % id)
			if PrimerCard.demo != null: _demo(app, ck, PrimerCard.demo, "%s at %dx%d" % [id, res.x, res.y])
			PrimerCard.close(app); await _frames(app, 2)
	app.get_window().size = win0; await _frames(app, 2)
	WorkOrder.auto = auto0; app.quiet = quiet0
	GridSettings.reset_progress()

## The card inside the window, every visible text at 16 px or more, the steps wrapped (not one long line off the card), the diagram's labels apart.
static func _layout(app: CbApp, ck: Callable, tag: String) -> void:
	var host := PrimerCard.host_node()
	if host == null: ck.call(false, "primer layout %s: no card" % tag); return
	var vp := Rect2(Vector2.ZERO, app.get_viewport().get_visible_rect().size)
	var pn: Control = PrimerCard._d.panel
	ck.call(vp.grow(1.0).encloses(pn.get_global_rect()), "primer layout %s: the card %s fits the window %s" % [tag, str(pn.get_global_rect()), str(vp.size)])
	var small: Array = []
	var labels: Array = []; _find(host, func(n): return (n is Label or n is Button) and (n as Control).is_visible_in_tree(), labels)
	for l in labels:
		var fs := 0
		if l is Label: fs = (l as Label).label_settings.font_size if (l as Label).label_settings != null else (l as Label).get_theme_font_size("font_size")
		else: fs = (l as Button).get_theme_font_size("font_size")
		if fs < 16 and str(l.text) != "": small.append("%s (%d px)" % [str(l.text).left(24), fs])
		if l is Label and str(l.text) != "": ck.call(pn.get_global_rect().grow(2.0).encloses((l as Control).get_global_rect()), "primer layout %s: '%s' stays on the card" % [tag, str(l.text).left(30)])
	ck.call(small.is_empty(), "primer layout %s: no text under 16 px %s" % [tag, str(small)])
	var dg: Array = []; _find(host, func(n): return n is PrimerDiagram and (n as Control).is_visible_in_tree(), dg)
	for d in dg: _labels_apart(ck, d as PrimerDiagram, tag)

static func _labels_apart(ck: Callable, d: PrimerDiagram, tag: String) -> void:
	var rs: Array = d.label_rects()
	var box := Rect2(Vector2.ZERO, d.size)
	for i in rs.size():
		ck.call(box.grow(2.0).encloses(rs[i].rect), "primer layout %s: diagram label '%s' inside its box" % [tag, rs[i].text])
		for j in range(i + 1, rs.size()):
			ck.call(not (rs[i].rect as Rect2).intersects(rs[j].rect), "primer layout %s: diagram labels '%s' and '%s' do not overlap" % [tag, rs[i].text, rs[j].text])

## The quantity a label's words name ("" for none or more than one): the role its colour must be.
static func _role_of_words(txt: String) -> String:
	var s := " " + txt.to_lower().replace("reactive power", "reactive").replace("power angle", "angle").replace("power factor", "factor").replace("power station", "station") + " "
	var pats := {"volt": "\\b(voltage|volts?|push)\\b|\\bdrop\\b(?! off)", "amp": "\\b(currents?|amps?|flows?)\\b", "power": "\\b(power|heat|watts?|energy|loss|lost)\\b",
		"reactive": "\\b(reactive|var|q)\\b", "freq": "\\b(frequency|hz|cycles?)\\b"}
	var hit: Array = []
	for r in pats: if RegEx.create_from_string(str(pats[r])).search(s) != null: hit.append(r)
	return str(hit[0]) if hit.size() == 1 else ""

## Every colour names a role, and a label naming one quantity wears its colour.
static func _roles(ck: Callable, prims: Array, tag: String) -> void:
	var fail := RegEx.create_from_string("(?i)\\b(sags?|falls?|collapse|too|over|trips?|dark|broken|fault|dips?|overloads?)\\b")
	var fine := RegEx.create_from_string("(?i)\\b(spare|held|balanced|inside|cleared)\\b")
	for p0 in prims:
		var p: Dictionary = p0
		if not p.has("col"): continue
		var c := str(p.col)
		var txt := str(p.get("text", p.get("label", "")))
		ck.call(PrimerDiagram.ROLES.has(c), "primer colour %s: '%s' (%s '%s') names a role" % [tag, c, str(p.get("t", "")), txt])
		var want := _role_of_words(txt)
		if want != "": ck.call(c == want or (c == "bad" and fail.search(txt) != null) or (c == "ok" and fine.search(txt) != null), "primer colour %s: '%s' is drawn in %s, the colour of %s" % [tag, txt, c, want])

## Each stop of the demo: the readout prints exactly the engine's numbers for that stop.
static func _demo(app: CbApp, ck: Callable, dm: PrimerDemo, tag: String) -> void:
	# the demo continues the card's drawing: every unkeyed part of the step picture is there unchanged, every keyed part is there (moved)
	var now := str(dm.pic.prims)
	for p in dm._base():
		var k := str((p as Dictionary).get("k", ""))
		if k == "": ck.call(dm.pic.prims.has(p), "primer demo %s: the card's %s '%s' is still drawn" % [tag, str(p.get("t", "")), str(p.get("text", p.get("label", "")))])
		else: ck.call(dm.pic.prims.any(func(q): return str(q.get("k", "")) == k and str(q.get("t", "")) == str(p.get("t", ""))), "primer demo %s: the card's keyed part %s is driven" % [tag, k])
	ck.call(dm.pic.custom_minimum_size.y >= clampf(app.vs_h() * 0.26, 170.0, 300.0) - 0.5, "primer demo %s: the picture is as tall as the steps' (%.0f)" % [tag, dm.pic.custom_minimum_size.y])
	_roles(ck, dm.pic.prims, "demo " + tag)
	ck.call(now != "", "primer demo %s: it draws" % tag)
	var each := func(): _roles(ck, dm.pic.prims, "demo " + tag); _labels_apart(ck, dm.pic, "demo " + tag)   # every stop: colours by role, labels apart and inside
	dm.refreshed.connect(each)
	_demo_stops(app, ck, dm, tag)
	dm.refreshed.disconnect(each)

static func _demo_stops(app: CbApp, ck: Callable, dm: PrimerDemo, tag: String) -> void:
	match dm.kind:
		"cable":
			var ls: Array = dm.stops.cable.lengthsM; var ss: Array = dm.stops.cable.sizesMm2
			for si in [0, ss.size() - 1, 2]:
				for li in ls.size():
					(dm.sliders[1] as HSlider).value = si; (dm.sliders[0] as HSlider).value = li
					var e: Dictionary = app.b.q("primer", ["cable", float(ls[li]), float(ss[si])])
					var t := dm.readout.text
					if bool(e.ok): ck.call(t.contains(_n(float(e.rOhm), 2) + " Ω") and t.contains(_n(float(e.iA), 2) + " A") and t.contains(_n(float(e.vLampV), 1) + " V") and t.contains(_n(float(e.lossW), 1) + " W"), "primer demo %s: %s m of %s mm² reads the engine's R, I, V, loss (%s)" % [tag, str(ls[li]), str(ss[si]), t])
					else: ck.call(t == TranslationServer.translate("PRIMER_CABLE_FAIL"), "primer demo %s: no solution reads as such" % tag)
					ck.call(is_equal_approx(float(dm.last.get("glow", -1.0)), float(e.get("glow", -2.0))), "primer demo %s: the lamp glows as the engine says" % tag)
		"volts":
			var vs: Array = dm.stops.volts.voltsV
			var prev := INF
			for i in vs.size():
				(dm.chips[i] as Button).pressed.emit()
				var e: Dictionary = app.b.q("primer", ["volts", float(vs[i])])
				var t := dm.readout.text
				ck.call(bool(e.ok) and t.contains(_n(float(e.iA), 2) + " A") and t.contains(_n(float(e.lossW), 1) + " W") and t.contains(_n(float(e.vSendV), 0) + " V") and t.contains(_n(float(e.lossPctOfSent), 1) + " % of what was sent"), "primer demo %s: %s V reads the engine's current and loss (%s)" % [tag, str(vs[i]), t])
				if bool(e.ok): ck.call(float(e.lossW) < prev, "primer demo %s: more volts, less loss" % tag); prev = float(e.lossW)
		"alternator":
			for i in dm.chips.size():
				for j in dm.chips_b.size():
					(dm.chips[i] as Button).pressed.emit(); (dm.chips_b[j] as Button).pressed.emit()
					var e: Dictionary = app.b.q("primer", ["alternator", float(dm.stops.alternator.rpm[i]), float(dm.stops.alternator.poles[j])])
					var t := dm.readout.text
					ck.call(t.contains(_n(float(e.fHz), 1) + " Hz") and t.contains("Peak " + _n(float(e.peakV), 0) + " V") and t.contains("rms " + _n(float(e.rmsV), 0) + " V"), "primer demo %s: speed %d poles %d reads the engine (%s)" % [tag, i, j, t])
		"phasor":
			var prev := 0.0
			for i in dm.chips.size():
				(dm.chips[i] as Button).pressed.emit()
				var e: Dictionary = app.b.q("primer", ["phasor", float(dm.stops.phasor.anglesDeg[i])])
				var t := dm.readout.text
				ck.call(t.contains(_n(float(e.iA), 1) + " A") and t.contains(_n(float(e.pW), 0) + " W") and not t.contains("factor"), "primer demo %s: angle %d reads the engine, power factor is left to the next card (%s)" % [tag, i, t])
				ck.call(float(e.iA) > prev, "primer demo %s: a wider angle, more current" % tag); prev = float(e.iA)
		"capbank", "tap", "relay", "merit":
			var sl := dm.sliders[0] as HSlider
			for v in int(sl.max_value) + 1:
				sl.value = v
				var t := dm.readout.text; var ok := false; var e: Dictionary = {}
				match dm.kind:
					"capbank":
						e = app.b.q("primer", ["capbank", float(v)])
						ok = t.contains(_n(float(e.iA), 1) + " A") and t.contains(_n(float(e.qLineVar), 0) + " var") and t.contains("factor " + _n(float(e.pfLine), 2))
					"tap":
						e = app.b.q("primer", ["tap", float(dm.stops.tap.taps[v])])
						ok = t.contains(_n(float(e.vNightV), 0) + " V (" + _n(float(e.nightPu), 3)) and t.contains(_n(float(e.vPeakV), 0) + " V (" + _n(float(e.peakPu), 3))
					"relay":
						e = app.b.q("primer", ["relay", float(dm.stops.relay.ampsA[v])])
						ok = t.contains(_n(float(e.nearS), 2) + " s") and (e.get("upS") == null or (t.contains(_n(float(e.upS), 2) + " s") and t.contains(_n(float(e.marginS), 2) + " s apart")))
					"merit":
						e = app.b.q("primer", ["merit", float(dm.stops.merit.demandMW[v])])
						ok = t.contains("Price " + _n(float(e.lambda), 1))
				ck.call(ok, "primer demo %s: stop %d reads the engine (%s)" % [tag, v, t])
		"inertia", "fault":
			for i in dm.chips.size():
				(dm.chips[i] as Button).pressed.emit()
				var t := dm.readout.text
				if dm.kind == "inertia":
					var e: Dictionary = app.b.q("primer", ["inertia", float(dm.stops.inertia.hS[i])])
					ck.call(t.contains(_n(float(e.nadirHz), 2) + " Hz") and t.contains(_n(absf(float(e.rocofHzS)), 2) + " Hz per second"), "primer demo %s: H stop %d reads the engine (%s)" % [tag, i, t])
				else:
					var e: Dictionary = app.b.q("primer", ["fault", float(dm.stops.fault.zOhm[i])])
					ck.call(t.contains(_n(float(e.faultKA), 1) + " kA") and t.contains(TranslationServer.translate("PRIMER_FAULT_BIG") if bool(e.tooBig) else TranslationServer.translate("PRIMER_FAULT_OK")), "primer demo %s: impedance stop %d reads the engine (%s)" % [tag, i, t])

## The authored text: titles short, two to four steps, sentence case, no digits (numbers come from the engine), no "real X", no "!".
static func _text_rules(app: CbApp, ck: Callable) -> void:
	var digit := RegEx.create_from_string("[0-9]")
	var realx := RegEx.create_from_string("(?i)\\breal (world|engineer|engineers|life|grid|thing)")
	for id in PrimerData.PRIMERS:
		var p: Dictionary = PrimerData.PRIMERS[id]
		var texts: Array = [str(p.title)]
		texts.append_array(p.steps)
		for d in PrimerCard.pic_of(str(id)):
			for k in ["label", "text", "x", "y"]: if (d as Dictionary).has(k) and str(d[k]) != "": texts.append(str(d[k]))
		ck.call(str(p.title).length() <= 32, "primer text %s: the title is short (%d)" % [id, str(p.title).length()])
		ck.call((p.steps as Array).size() >= 2 and (p.steps as Array).size() <= 4, "primer text %s: two to four steps" % id)
		for s in p.steps: ck.call(str(s).length() <= 150, "primer text %s: a step is short (%d)" % [id, str(s).length()])
		for s in texts:
			var st := str(s)
			ck.call(digit.search(st) == null, "primer text %s: no digits ('%s')" % [id, st])
			ck.call(realx.search(st) == null and not st.contains("!"), "primer text %s: no 'real X', no exclamation ('%s')" % [id, st])
			ck.call(st != st.to_upper() or st.length() <= 3, "primer text %s: not in capitals ('%s')" % [id, st])
		var words: PackedStringArray = str(p.title).split(" ", false); var title_case := 0
		for w in words.slice(1): if w.length() > 1 and w.left(1) == w.left(1).to_upper() and w.substr(1) != w.substr(1).to_upper(): title_case += 1   # a capitalised word (symbols and acronyms such as V, AC, N are fine)
		ck.call(words.size() > 0 and words[0].left(1) == words[0].left(1).to_upper() and title_case == 0, "primer text %s: the title is in sentence case ('%s')" % [id, p.title])
		var pic: Array = PrimerCard.pic_of(str(id))
		ck.call(not pic.is_empty(), "primer text %s: it has a picture" % id)
		ck.call(PrimerDiagram.unlabelled(pic).is_empty(), "primer text %s: every element in the picture is labelled %s" % [id, str(PrimerDiagram.unlabelled(pic))])
		ck.call(not str(p.steps[0]).contains("="), "primer text %s: no formula in the first step ('%s')" % [id, str(p.steps[0]).left(40)])
		var last_pic := PrimerCard.demo_step(str(id)) if str(p.get("demo", "")) != "" else (p.steps as Array).size()
		for st in range(1, mini(last_pic, (p.steps as Array).size())):
			ck.call(str(PrimerDiagram.resolve(pic, st).prims) != str(PrimerDiagram.resolve(pic, st - 1).prims), "primer text %s: the picture changes at step %d" % [id, st + 1])
	for job in PrimerData.JOBS: for id in PrimerData.JOBS[job]: ck.call(PrimerData.has(str(id)), "primer data: %s's primer %s exists" % [job, id])
	# a formula's symbols are named in words first (in a sentence without "=", on this card or an earlier one in play order)
	var named := {}
	var sym := RegEx.create_from_string("(?<![A-Za-z])(V|I|R|P|Q|S|X|Z|E|f|H)(?![A-Za-z])")
	for id in PrimerData.ordered(Jobs.chain(app) if app.b != null else PrimerData.JOBS.keys()):
		var p: Dictionary = PrimerData.get_primer(str(id))
		for s0 in p.get("steps", []):
			var st := str(s0)
			if st.contains("="):
				for m in sym.search_all(st): ck.call(named.has(m.get_string(1)), "primer text %s: the symbol %s is named in words before its formula ('%s')" % [id, m.get_string(1), st.left(50)])
			else:
				for m in sym.search_all(st): named[m.get_string(1)] = true

static func _press(app: CbApp, e: InputEvent) -> void:
	Input.parse_input_event(e); await _frames(app, 2)
	var up: InputEvent = e.duplicate(); up.set("pressed", false); Input.parse_input_event(up); await _frames(app, 3)

static func _k(app: CbApp, k: Key) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true
	await _press(app, e)

static func _j(app: CbApp, b: JoyButton) -> void:
	var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = true; e.device = 0
	await _press(app, e)

static func _focus_name(app: CbApp) -> String:
	var f := app.get_viewport().gui_get_focus_owner()
	return str(f.name) if f != null else ""

## Pass 3 (11-30): keyboard and pad on the card. Right / Page Down / RB step on, Left / Page Up / LB step back, Enter presses Next when no
## button has focus; with a button focused the arrows walk the focus and Enter presses that button, and the focus stays on it across the
## step; Up from the footer reaches the demo's controls (a slider moves with the arrows, a chip answers A); the focus is visible; Esc and B skip.
static func _keys(app: CbApp, ck: Callable) -> void:
	var pad0 := CbKit.pad_mode; var padon0 := CbPad.enabled
	CbKit.pad_mode = false; CbPad.enabled = true; CbPad.setup_input_map()   # controllers reach the game only with the pad on (CB_PAD=1 / Settings)
	PrimerCard.open(app, ["cable_resistance"], Callable(), true); await _frames(app, 4)
	app.get_viewport().gui_release_focus(); await _frames(app, 1)
	await _k(app, KEY_RIGHT); ck.call(PrimerCard.step == 1, "primer keys: Right steps on (%d)" % PrimerCard.step)
	await _k(app, KEY_LEFT); ck.call(PrimerCard.step == 0, "primer keys: Left steps back (%d)" % PrimerCard.step)
	await _k(app, KEY_PAGEDOWN); ck.call(PrimerCard.step == 1, "primer keys: Page Down steps on (%d)" % PrimerCard.step)
	await _j(app, JOY_BUTTON_RIGHT_SHOULDER); ck.call(PrimerCard.step == 2 and PrimerCard.demo != null, "primer keys: pad RB steps on, to the demo (%d)" % PrimerCard.step)
	await _j(app, JOY_BUTTON_LEFT_SHOULDER); ck.call(PrimerCard.step == 1, "primer keys: pad LB steps back (%d)" % PrimerCard.step)
	app.get_viewport().gui_release_focus()
	await _k(app, KEY_ENTER); ck.call(PrimerCard.step == 2, "primer keys: Enter with nothing focused presses Next (%d, focus %s)" % [PrimerCard.step, _focus_name(app)])
	# keyboard mode has no button focus (the shell's rule); Up takes the focus to the demo's slider, the arrows move its stop
	await _k(app, KEY_UP)
	var sl: HSlider = app.get_viewport().gui_get_focus_owner() as HSlider
	ck.call(sl != null, "primer keys: Up with nothing focused reaches the demo's slider (%s)" % _focus_name(app))
	if sl != null:
		ck.call(sl.get_theme_stylebox("focus") is StyleBoxFlat, "primer keys: the focused slider shows a focus frame")
		var v0 := sl.value; var t0 := PrimerCard.demo.readout.text
		await _k(app, KEY_LEFT if sl.value >= sl.max_value else KEY_RIGHT)
		ck.call(sl.value != v0 and PrimerCard.demo.readout.text != t0 and PrimerCard.step == 2, "primer keys: an arrow on the slider moves its stop and the readout follows, the card stays (%s -> %s)" % [str(v0), str(sl.value)])
		await _k(app, KEY_DOWN)
		ck.call(app.get_viewport().gui_get_focus_owner() is HSlider and PrimerCard.step == 2, "primer keys: Down walks to the next slider, the card stays (%s)" % _focus_name(app))
	await _k(app, KEY_ESCAPE); ck.call(not PrimerCard.is_open(), "primer keys: Esc skips the card")
	# pad: a chip demo answers the D-pad and A; B skips
	CbKit.pad_mode = true
	PrimerCard.open(app, ["phasor"], Callable(), true); await _frames(app, 4)
	for st in PrimerCard.steps_of("phasor") - 1: await _j(app, JOY_BUTTON_RIGHT_SHOULDER)
	await _frames(app, 2)
	ck.call(PrimerCard.demo != null and _focus_name(app) == "PrimerNext", "primer pad: at the demo the focus is on Next (%s)" % _focus_name(app))
	var fo := app.get_viewport().gui_get_focus_owner()
	ck.call(fo != null and fo.get_theme_stylebox("focus") is StyleBoxFlat, "primer pad: the focused button shows a focus frame")
	var chip := ""
	for i in 8:
		await _j(app, JOY_BUTTON_DPAD_UP)
		if _focus_name(app).begins_with("PrimerAngle"): chip = _focus_name(app); break
	ck.call(chip != "", "primer pad: D-pad up reaches the demo's chips (%s)" % _focus_name(app))
	if chip != "":
		await _j(app, JOY_BUTTON_DPAD_RIGHT)
		var want := int(_focus_name(app).trim_prefix("PrimerAngle"))
		await _j(app, JOY_BUTTON_A)
		ck.call(PrimerCard.demo != null and PrimerCard.demo.ia == want, "primer pad: A on a chip sets the demo (%d, wanted %d)" % [PrimerCard.demo.ia if PrimerCard.demo != null else -1, want])
	await _j(app, JOY_BUTTON_B); ck.call(not PrimerCard.is_open(), "primer pad: B skips the card")
	CbKit.pad_mode = pad0; CbPad.enabled = padon0; CbPad.setup_input_map()
	if PrimerCard.is_open(): PrimerCard.close_now()
	await _frames(app, 2)
