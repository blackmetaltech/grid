extends RefCounted
## Concept primers (owner 11-29), inside the full app (main.gd game_smoke runs it after the paper flow): on a fresh save every job that
## introduces an idea opens its primer card before the work order, once; Skip closes it and the work order follows; the same job again
## goes straight to the work order; the work order's button and the Codex replay it; the live demos print the engine's own numbers
## (the `primer` query) at every stop; the authored text keeps the rules (no digits, sentence case, no "real X", no exclamation marks,
## at most four steps); at 1280x800 and 1920x1080 the card fits the window, no text is under 16 px and no diagram label overlaps another.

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
	_text_rules(ck)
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
				ck.call(PrimerCard.page == k and _texts(PrimerCard.host_node()).contains(str(PrimerData.get_primer(str(want[k])).title)), "primer flow %s: page %d is %s" % [job, k + 1, want[k]])
				var nx := _button(PrimerCard.host_node(), "PrimerNext")
				if k > 0:
					var bk := _button(PrimerCard.host_node(), "PrimerBack")
					ck.call(bk != null and not bk.disabled, "primer flow %s: Back is live on page %d" % [job, k + 1])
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
		var nx := _button(PrimerCard.host_node(), "PrimerNext")
		if nx != null: nx.pressed.emit()
		await _frames(app, 4)
		ck.call(not PrimerCard.is_open() and PrimerCodex.is_open(), "primer flow: closing the replay comes back to the Codex")
	PrimerCodex.close_now(); await _frames(app, 2)
	# ---- the demos print the engine's numbers at every stop; the layout holds at both sizes ----
	for res in [Vector2i(1920, 1080), Vector2i(1280, 800)]:
		app.get_window().size = res; await _frames(app, 4)
		for id in PrimerData.PRIMERS:
			PrimerCard.open(app, [str(id)], Callable(), true); await _frames(app, 4)
			_layout(app, ck, "%s at %dx%d" % [id, res.x, res.y])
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
	var dg: Array = []; _find(host, func(n): return n is PrimerDiagram, dg)
	for d in dg:
		var rs: Array = (d as PrimerDiagram).label_rects()
		var box := Rect2(Vector2.ZERO, (d as Control).size)
		for i in rs.size():
			ck.call(box.grow(2.0).encloses(rs[i].rect), "primer layout %s: diagram label '%s' inside its box" % [tag, rs[i].text])
			for j in range(i + 1, rs.size()):
				ck.call(not (rs[i].rect as Rect2).intersects(rs[j].rect), "primer layout %s: diagram labels '%s' and '%s' do not overlap" % [tag, rs[i].text, rs[j].text])

## Each stop of the demo: the readout prints exactly the engine's numbers for that stop.
static func _demo(app: CbApp, ck: Callable, dm: PrimerDemo, tag: String) -> void:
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
				ck.call(bool(e.ok) and t.contains(_n(float(e.iA), 2) + " A") and t.contains(_n(float(e.lossW), 1) + " W") and t.contains(_n(float(e.vSendV), 0) + " V"), "primer demo %s: %s V reads the engine's current and loss (%s)" % [tag, str(vs[i]), t])
				if bool(e.ok): ck.call(float(e.lossW) < prev, "primer demo %s: more volts, less loss" % tag); prev = float(e.lossW)

## The authored text: titles short, two to four steps, sentence case, no digits (numbers come from the engine), no "real X", no "!".
static func _text_rules(ck: Callable) -> void:
	var digit := RegEx.create_from_string("[0-9]")
	var realx := RegEx.create_from_string("(?i)\\breal (world|engineer|engineers|life|grid|thing)")
	for id in PrimerData.PRIMERS:
		var p: Dictionary = PrimerData.PRIMERS[id]
		var texts: Array = [str(p.title)]
		texts.append_array(p.steps)
		for d in p.get("diagram", []):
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
		ck.call(p.has("diagram") and not (p.diagram as Array).is_empty(), "primer text %s: it has a diagram" % id)
	for job in PrimerData.JOBS: for id in PrimerData.JOBS[job]: ck.call(PrimerData.has(str(id)), "primer data: %s's primer %s exists" % [job, id])
