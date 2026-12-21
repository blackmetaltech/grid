class_name WorkOrder
extends RefCounted
## The work order (UI.md 6): a paper docket that slides in over a dimmed world when a job starts (and from the top-left pin). Place line, the story beat
## as a radio transcript, the goal, the pass conditions as check boxes, the three lamps to earn with their cost targets, the Learner / Engineer switch (first
## job only) and "Take the job". Built with app.dialog(), so Esc / B / Android Back close it; closing folds the docket into the pin.
## Reads only `levelInfo` (title, brief, place, story, thresholds, star3, frozen, horizonBlocks) and the snapshot's levelStart / mode / tick.

static var _d: Dictionary = {}
static var auto := not OS.has_environment("CB_SMOKE") and not OS.has_environment("CB_NOWORKORDER")   ## open on job start (smoke runs and CB_NOWORKORDER=1 skip it)
static var skip_once := false   ## Retry with the design kept: the job restarts without the docket sliding in again (the pin still opens it)
static var _force_short := false   ## the long dockets (L08: six pass conditions) reopen in the scrolling layout when they would not fit the screen
static var instant_next := false   ## the next open() snaps in (the mode chip restarts the job and must not replay the slide)

static func T(key: String) -> String: return TranslationServer.translate(key)

static func is_open() -> bool:
	return not _d.is_empty() and is_instance_valid(_d.host) and not (_d.host as Node).is_queued_for_deletion()

static func host_node() -> Control: return _d.host if is_open() else null

## Number without trailing zeros: 43.2, 5, 0.94.
static func num(x: float) -> String:
	var s := "%.3f" % x
	if "." in s: s = s.rstrip("0").rstrip(".")
	return s

static func _hm(minutes: float) -> String:
	var mm := int(round(minutes))
	if mm == 1440: return "24:00"
	mm = posmod(mm, 1440)
	return "%02d:%02d" % [mm / 60, mm % 60]

## "18:00–23:00" from the engine's level start and horizon ("" for jobs without a horizon).
static func window_text(app: CbApp, li: Dictionary) -> String:
	var ls = app.b.g.get("levelStart"); var hz = li.get("horizonBlocks")
	if ls == null or hz == null: return ""
	return T("WO_WINDOW") % [_hm(float(ls) * 15.0), _hm((float(ls) + float(hz)) * 15.0)]

static func _th_text(key: String, v: float) -> String:
	if key == "loadingMax" or key == "batteryMarginMin" or key == "n1Max": v *= 100.0
	var f := T("TH_" + key)
	return f % num(v) if f.contains("%s") else f   # a yes/no condition (L36's "why" card) has no number

## Pass conditions (everything the level checks except the third-star thresholds), as plain sentences.
static func conditions(app: CbApp, li: Dictionary) -> Array:
	var out: Array = []
	var th: Dictionary = li.get("thresholds", {}); var s3: Array = li.get("star3", [])
	var win := window_text(app, li)
	var keys := th.keys(); keys.sort()
	for k in keys:
		if k in s3 or not GridStrings.S.has("TH_" + str(k)): continue
		var t := _th_text(str(k), float(th[k]))
		if str(k) in ["vLoadMinV", "loadBusMinPu"] and win != "": t += ", " + win
		out.append(t)
	if th.has("marginStar3M"): out.append(T("WO_COND_CLEARANCE"))   # route jobs: a span that sags too low trips at the peak (the survey accepts it: 11-28b B35), so clearance is a build rule the player must know up front
	if li.get("fogBlock") != null: out.append(T("WO_COND_FOG") % str(li.get("fogTime", "")))   # L29: the fog rolls in at a set time and every insulator is tested
	var rules = app.b.g.get("rules", {})
	if rules is Dictionary and rules.get("cableCutBlock") != null:   # L30: the anchor cuts the cable at a set time and the island has to ride on its battery to the end of the run
		var ls = app.b.g.get("levelStart"); var hz = li.get("horizonBlocks")
		var end_min := (float(ls) + float(hz) + 1.0) * 15.0 if ls != null and hz != null else 1380.0   # the run ends with the last block: 23:00
		out.append(T("WO_COND_CUT") % [_hm(float(rules.cableCutBlock) * 15.0), _hm(end_min)])
	if rules is Dictionary and rules.get("ch3") is Dictionary:   # chapter 3: the drives start at a set time (L08), the fault comes at a set time (L09)
		var c3: Dictionary = rules.ch3
		if c3.get("harmonics") is Dictionary: out.append(T("C3_WO_DRIVES"))
		if c3.get("fault") is Dictionary: out.append(T("C3_WO_FAULT") % _hm(float((c3.fault as Dictionary).block) * 15.0))
	if rules is Dictionary and rules.get("finale") is Dictionary:   # the finale (L28): everything its win check uses, read from the level's own rules
		var fr: Dictionary = rules.finale; var vw = rules.get("vWatch")
		var isl := "Saltmarsh Island"
		for bb in app.b.g.buses: if str(bb.id) == str(fr.get("islandBus", "")): isl = str(bb.name)
		out.append(T("CF_WO_ISLAND") % isl)
		if vw is Dictionary: out.append(T("CF_WO_BAND") % [str(vw.lo), str(vw.hi), int(float(vw.graceBlocks) * 15.0)])
		if rules.get("maxEnsMWh") != null: out.append(T("CF_WO_ENS") % [int(round(float(rules.maxEnsMWh))), int(round(float(fr.get("energyMWh", 0.0))))])
		if bool(rules.get("blackoutLoses", false)): out.append(T("CF_WO_BLACKOUT"))
	if str(li.get("id", "")) == "L27":   # chapter 7 exam: the real pass conditions
		for k in ["C7_WO_L27_1", "C7_WO_L27_2", "C7_WO_L27_3"]: out.append(T(k))
	var fz = li.get("frozen")
	if fz is Dictionary and float(fz.budget) > 0.0: out.append(T("WO_COND_BUDGET") % CbRegion.money(float(fz.budget), false, 0))   # a level without a build budget (score levels L24/L26, the exam bridges) has no spend line
	return out

## The three lamp captions: pass, cost star A, cost star B plus the extra third-star conditions. Empty when the job awards no stars.
## A star condition has a lamp sentence (TH_<threshold>) in the shared table or in chapter 8's (whose star thresholds are not pass conditions, so they stay out of GridStrings).
static func _lamp_th(k: String) -> bool: return GridStrings.S.has("TH_" + k) or Ch8Strings.S.has("TH_" + k)

static func lamp_texts(li: Dictionary) -> Array:
	if not bool(li.get("stars", false)): return []
	if str(li.get("id", "")) == "L27": return [T("LAMP_1"), T("C7_LAMP_L27_2"), T("C7_LAMP_L27_3")]   # chapter 7 exam: say what the stars mean
	if str(li.get("id", "")) == "L22": return [T("LAMP_1"), T("LAMP_L22_2"), T("LAMP_L22_3")]   # chapter 6 exam: lamps count the answers within 1 %
	var fz = li.get("frozen")
	var l2 := T("LAMP_NO_COST"); var l3 := T("LAMP_NO_COST")
	if fz is Dictionary:
		var th: Dictionary = li.get("thresholds", {}); var extra: Array = []
		for k in (li.get("star3", []) as Array):
			if not (th.has(k) and _lamp_th(str(k))): continue
			var tx := _th_text(str(k), float(th[k])); var lw := tx.substr(0, 1).to_lower() + tx.substr(1)
			if not extra.has(lw): extra.append(lw)   # two conditions can share a threshold (L28)
		var sec: bool = str(li.get("histogram", "")) == "score" and str(li.get("scoreUnit", "money")) == "s"
		var pct: bool = str(li.get("histogram", "")) == "score" and str(li.get("scoreUnit", "money")) == "pct"   # L36: the score is the worst prediction error in percent (11-28b: the lamp said mean; the engine takes the max)
		var scored: bool = str(li.get("histogram", "")) == "score"
		var fa := ("%s s" % WorkOrder.num(snappedf(float(fz.starA), 0.01))) if sec else (WorkOrder.num(snappedf(float(fz.starA), 0.01)) if pct else CbRegion.money(float(fz.starA), false, 0))
		var fb := ("%s s" % WorkOrder.num(snappedf(float(fz.starB), 0.01))) if sec else (WorkOrder.num(snappedf(float(fz.starB), 0.01)) if pct else CbRegion.money(float(fz.starB), false, 0))
		l2 = (T("C8_LAMP_PCT") if pct else (T("C7_LAMP_SCORE") if scored else T("LAMP_2"))) % fa
		var extra2: Array = []
		for k in (li.get("star2", []) as Array):
			if not (th.has(k) and _lamp_th(str(k))): continue
			var tx2 := _th_text(str(k), float(th[k])); var lw2 := tx2.substr(0, 1).to_lower() + tx2.substr(1)
			if not extra2.has(lw2): extra2.append(lw2)
		if not extra2.is_empty(): l2 += T("LAMP_AND") + ", ".join(extra2)   # L12: the spend lamp also asks for the swing
		l3 = (T("C8_LAMP_PCT3") if pct else (T("C7_LAMP_SCORE3") if scored else T("LAMP_3"))) % [fb, (T("LAMP_AND") + ", ".join(extra)) if not extra.is_empty() else ""]
		if not scored and float(fz.starA) <= 0.0:   # nothing to buy (the exam bridges): the lamps are not about spend
			var e2 := ", ".join(extra2); var e3 := ", ".join(extra)
			l2 = (e2.substr(0, 1).to_upper() + e2.substr(1)) if e2 != "" else T("LAMP_NO_COST")   # 1.1: the second lamp names what it asks (it read "Done well" twice)
			l3 = (e3.substr(0, 1).to_upper() + e3.substr(1)) if e3 != "" else T("LAMP_NO_COST")
	return [T("LAMP_1"), l2, l3]

## Split an engine story line "TOBI: text" into [speaker, text].
static func split_line(line: String) -> Array:
	var i := line.find(": ")
	if i >= 2 and i <= 8 and line.substr(0, i) == line.substr(0, i).to_upper(): return [line.substr(0, i), line.substr(i + 2)]
	return ["", line]

static func _pin_center(app: CbApp) -> Vector2:
	var ch = app.get("chrome")
	if ch != null and ch.pin != null and ch.pin.visible: return ch.pin.get_global_rect().get_center()
	return Vector2(80, 40)

## Taller than the screen (title and "Take the job" cut off at 1080 p): open it again in the scrolling layout, at once.
static func _fit(app: CbApp, d: Dictionary) -> void:
	if not is_open() or _d != d: return
	var pn: Control = d.panel
	if pn.get_combined_minimum_size().y <= app.vs_h() - 16.0: return
	close_now(); _force_short = true; instant_next = true; open(app); _force_short = false

## Glass: a fold opened or shut on the open card; the card takes its new height round its middle.
static func _refit_glass(d: Dictionary) -> void:
	if not is_open() or _d != d: return
	var pn: Control = d.panel
	for i in 2: await pn.get_tree().process_frame
	if not is_open() or _d != d or not is_instance_valid(pn): return
	if pn.get_combined_minimum_size().y > (pn.get_parent() as Control).size.y - 16.0: return   # taller than the screen: it keeps its height (the scrolling sheet handles its own)
	pn.set_anchors_preset(Control.PRESET_CENTER); pn.grow_vertical = Control.GROW_DIRECTION_BOTH; pn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var w := pn.size.x
	pn.offset_left = -w * 0.5; pn.offset_right = w * 0.5; pn.offset_top = 0; pn.offset_bottom = 0

static func close_now() -> void:
	if is_open(): (_d.host as Node).queue_free()
	_d = {}

## Fold the docket into the pin (Esc, "Take the job"); the pin then gives a little nod.
static func close(app: CbApp) -> void:
	if not is_open(): return
	var d := _d
	PaperKit.fold(d, _pin_center(app), func():
		if _d == d: _d = {}
		_nod_pin(app))

static func _nod_pin(app: CbApp) -> void:
	var ch = app.get("chrome")
	if ch == null or ch.pin == null or not PaperKit.animate(): return
	var pin: Control = ch.pin
	pin.pivot_offset = pin.size * 0.5
	var tw := pin.create_tween(); tw.tween_property(pin, "scale", Vector2(1.12, 1.12), 0.12); tw.tween_property(pin, "scale", Vector2.ONE, 0.18)

## Job start: only a job that has not run yet gets its docket (a loaded game in progress goes straight to work).
static func open_fresh(app: CbApp) -> void:
	if skip_once: skip_once = false; return
	if int(app.b.g.get("tick", 0)) <= int(app.b.g.get("levelStart", 0)): open(app)

static func open(app: CbApp) -> void:
	var li = app.b.q("levelInfo")
	if not (li is Dictionary and li.get("active", false)): return
	if is_open(): return
	GridUi.load_strings()
	var fresh: bool = int(app.b.g.get("tick", 0)) <= int(app.b.g.get("levelStart", 0))
	var w := minf(880.0, app.vw() - 40.0)
	var compact := PaperKit.compact(app)   # landscape phone: Goal and "To pass" first, everything else scrolls under a "more" cue
	var short: bool = _force_short or (app.vs_h() < 840.0 and compact)   # 1.19: a short screen tries the card at its own height first (_fit switches to the scrolling sheet only if it does not fit); the prologue's card was a third empty at 720 px
	PaperKit.glass = GridTheme.look2   # LOOK2: the work order in the glass language over the 3D province (1.16); reset below
	var d := PaperKit.sheet(app, "workorder", w, (app.vs_h() - 24.0) if short else 0.0, 0.45 if PaperKit.glass else 0.8, (14.0 if compact else 24.0) if PaperKit.glass else (18.0 if compact else 30.0))
	_d = d
	app.sfx("page")
	var host: PaperHost = d.host; host.closer = func(): close(app)
	var vb: VBoxContainer = d.vb
	if compact: vb.add_theme_constant_override("separation", 6)
	var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 6 if compact else 12); col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if short: vb.add_child(PaperKit.scroll_box(col))
	else: vb.add_child(col)
	_content(app, col, li, short, compact)
	_footer(app, vb, li, fresh)
	PaperKit.glass = false
	if not short: app.get_tree().process_frame.connect(func(): _fit(app, d), CONNECT_ONE_SHOT)
	if instant_next: instant_next = false
	else: PaperKit.slide_in(d)
	app.focus_dialog()
	var host2: PaperHost = d.host   # a pad lands on the one action ("Take the job"), not on the first chip (whose selected option does nothing on A)
	if CbKit.pad_mode and host2.primary != null: host2.primary.call_deferred("grab_focus")

static func _story(col: VBoxContainer, li: Dictionary, compact: bool) -> void:
	var story: Array = li.get("story", [])
	if story.is_empty(): return
	if not PaperKit.glass: col.add_child(PaperKit.lbl(T("WO_RADIO"), 14, "mono", Color(PaperKit.INK, 0.6)))
	for line in story:
		var sp := split_line(str(line))
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); col.add_child(row)
		var sl := PaperKit.lbl(sp[0], 16, "mono", PaperKit.SPEAKER.get(sp[0], PaperKit.INK)); sl.custom_minimum_size.x = 64; sl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; row.add_child(sl)
		row.add_child(PaperKit.lbl(sp[1], 16 if compact else 18, "sans", PaperKit.INK, true))
		if sp[0] == "NIA" and GridSettings.cute and not compact: row.add_child(PaperKit.Tick.new())

static func _goal(app: CbApp, col: VBoxContainer, li: Dictionary, compact: bool) -> void:
	if not PaperKit.glass: col.add_child(PaperKit.lbl(T("WO_GOAL"), 14, "mono", Color(PaperKit.INK, 0.6)))
	col.add_child(PaperKit.lbl(str(li.brief), (17 if compact else 20) if PaperKit.glass else (18 if compact else 21), "sans" if PaperKit.glass else "semi", PaperKit.INK, true))
	var conds := conditions(app, li)
	if not conds.is_empty():
		col.add_child(GridTheme.label(T("WO_PASS"), 16, GridTheme.G_DIM, "sans") if PaperKit.glass else PaperKit.lbl(T("WO_PASS"), 14, "mono", Color(PaperKit.INK, 0.6)))
		for c in conds:
			var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); col.add_child(row)
			var ck := PaperKit.Check.new(); if compact: ck.custom_minimum_size = Vector2(24, 24)
			row.add_child(ck); row.add_child(PaperKit.lbl(str(c), 17 if compact else 19, "sans", PaperKit.INK, true))

static func _lamps(col: VBoxContainer, li: Dictionary, compact: bool) -> void:
	var lamps := lamp_texts(li)
	if lamps.is_empty(): return
	col.add_child(PaperKit.lbl(T("WO_STARS"), 14, "mono", Color(PaperKit.INK, 0.6)))
	var gr := HBoxContainer.new(); gr.add_theme_constant_override("separation", 14); col.add_child(gr)
	for i in 3:
		var cell := VBoxContainer.new(); cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cell.add_theme_constant_override("separation", 2); gr.add_child(cell)
		var lamp := PaperKit.Lamp.new(40.0 if compact else 54.0, false); lamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; cell.add_child(lamp)
		var cap := PaperKit.lbl(str(lamps[i]), 15 if compact else 16, "sans", PaperKit.INK, true); cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; cell.add_child(cap)

## Desktop: title, radio transcript, goal, pass list, lamps. Short screens (`short`): the goal and the pass list come right after the title, the transcript and
## the lamps follow (they are the part that may scroll).
static func _content(app: CbApp, col: VBoxContainer, li: Dictionary, short := false, compact := false) -> void:
	var num_s := str(li.id).trim_prefix("L")
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 12); col.add_child(head)
	var hv := VBoxContainer.new(); hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hv.add_theme_constant_override("separation", 2); head.add_child(hv)
	if PaperKit.glass:   # 12-19 interface pass: the job's name at reading weight, its number and place as one dim line. Then the goal and the pass list;
		# the radio talk and the lamps are behind a tap each, so the card is what to do and one key.
		hv.add_child(PaperKit.lbl(str(li.title), 24 if compact else 30, "semi", PaperKit.INK, true))
		var sub := T("JOBS_NUM") % num_s + ((" · " + str(li.place)) if str(li.get("place", "")) != "" else "")
		var sl := GridTheme.label(sub, 16, GridTheme.G_DIM, "sans"); sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; hv.add_child(sl)
		_goal(app, col, li, compact)
		var d0 := _d
		var refit := func(): _refit_glass(d0)
		var sv := VBoxContainer.new(); sv.add_theme_constant_override("separation", 6); _story(sv, li, compact)
		if sv.get_child_count() > 0: var sf := GridTheme.fold(T("WO_RADIO"), sv, refit); sf.name = "StoryFold"; col.add_child(sf)
		var lv := VBoxContainer.new(); lv.add_theme_constant_override("separation", 2)
		var lt := lamp_texts(li)
		for i in lt.size(): lv.add_child(PaperKit.lbl("%d   %s" % [i + 1, str(lt[i])], 16, "sans", PaperKit.INK, true))
		if not lt.is_empty(): var lf := GridTheme.fold(T("WO_STARS"), lv, refit); lf.name = "LampFold"; col.add_child(lf)
		return
	var t := PaperKit.lbl(T("WO_TITLE") % [num_s, str(li.title).to_upper()], (26 if compact else 34) if PaperKit.glass else (36 if compact else 54), "title", PaperKit.INK, true); hv.add_child(t)
	if str(li.get("place", "")) != "": hv.add_child(PaperKit.lbl(str(li.place), 15 if compact else 18, "semi", Color(PaperKit.INK, 0.75), true))
	if GridSettings.cute and not compact: head.add_child(PaperKit.Doodle.new())
	col.add_child(PaperKit.rule())
	if short:
		_goal(app, col, li, compact); _story(col, li, compact); _lamps(col, li, compact)
	else:
		_story(col, li, compact); _goal(app, col, li, compact); _lamps(col, li, compact)

static func _footer(app: CbApp, vb: VBoxContainer, li: Dictionary, fresh: bool) -> void:
	vb.add_child(PaperKit.rule())
	var foot := HFlowContainer.new(); foot.add_theme_constant_override("h_separation", 16); foot.add_theme_constant_override("v_separation", 8); vb.add_child(foot)
	var left := HBoxContainer.new(); left.add_theme_constant_override("separation", 10); left.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(left)
	var first_job: bool = str(li.id) == "L01"
	if first_job and fresh and app.cfg.modes.size() >= 2:
		left.add_child(PaperKit.lbl(T("WO_MODE"), 15, "mono", Color(PaperKit.INK, 0.6)))
		var cur := str(app.b.g.get("mode", "learner"))
		var opts: Array = [["learner", T("MODE_CHIP_LEARNER")], ["engineer", T("MODE_CHIP_ENGINEER")]]
		left.add_child(PaperKit.chip(opts, cur, func(id: String):
			CbSettings.last_mode = id; CbSettings.save_all()
			instant_next = true
			GridLoading.start(app, str(li.id))))
	var prs := PrimerData.for_job(str(li.id))
	if not prs.is_empty():   # the job's concept primers again (owner 11-29): the work order steps aside while they show, then comes back
		var pcb := func():
			close_now()
			PrimerCard.open(app, prs, func(): open(app), true)
		var pb := GridTheme.link(T("PRIMER_WO_BTN") + "  ▸", pcb, 17, GridTheme.G_TEXT) if PaperKit.glass else PaperKit.btn(T("PRIMER_WO_BTN"), false, pcb, 18)
		pb.name = "PrimerReplay"; left.add_child(pb)
	var go := PaperKit.btn(T("WO_TAKE") if fresh else T("WO_BACK"), true, func(): close(app), 22)
	go.name = "Take"; go.custom_minimum_size.x = 220; foot.add_child(go)
	var chips: Array = left.find_children("Chip_*", "Button", true, false)
	if not chips.is_empty():   # explicit pad neighbours along the footer: chips <-> Take the job
		var last: Button = chips[chips.size() - 1]
		last.focus_neighbor_right = last.get_path_to(go); go.focus_neighbor_left = go.get_path_to(last)
	(vb.get_parent().get_parent() as PaperHost).primary = go
