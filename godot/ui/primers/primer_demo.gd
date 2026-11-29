class_name PrimerDemo
extends VBoxContainer
## A primer's live demonstration: a drawn picture that follows the engine, its controls (sliders and chips, pad and keyboard usable) and the
## engine's numbers as plain readouts. Every number comes from the engine's `primer` query (src/level/primer.ts); nothing is computed here
## except where to draw.
##   "cable": one lamp at the end of a two-core copper cable from the island's source; sliders for length and cross-section.
##   "volts": the same power down the same cable at several sending voltages; a chip per voltage.
## Pass 2 (11-30, BUGS P06), chapters 2-8, each a setup of its own in src/level/primer.ts:
##   "alternator" (chips: shaft speed, poles), "phasor" (chips: angle of I behind V), "capbank" (slider: capacitor steps), "tap" (slider: tap step),
##   "inertia" (chips: H), "fault" (chips: source impedance), "relay" (slider: fault current), "merit" (slider: demand).

var app: CbApp
var kind := ""
var pic: PrimerDiagram
var readout: Label
var stops: Dictionary = {}
var li := 3        ## cable: index into the length stops
var si := 2        ## cable: index into the size stops
var vi := 0        ## volts: index into the voltage stops
var ia := 1        ## alternator: speed stop; phasor: angle stop; inertia: H stop; fault: impedance stop
var ib := 1        ## alternator: poles stop
var k := 0         ## capbank / tap / relay / merit: the slider's stop
var chips_b: Array = []
var last: Dictionary = {}   ## the engine's answer now on screen (tests read it)
var sliders: Array = []
var chips: Array = []
signal refreshed   ## after every redraw from the engine (tests check each stop)
var pid := ""      ## the primer this demo belongs to: its picture at the demo step is the drawing the demo drives
var legend: HBoxContainer

func setup(a: CbApp, kd: String, pic_h: float) -> void:
	app = a; kind = kd
	add_theme_constant_override("separation", 8)
	stops = app.b.q("primer", ["stops"])
	if pid == "":
		for id in PrimerData.PRIMERS: if str(PrimerData.PRIMERS[id].get("demo", "")) == kind: pid = str(id); break
	pic = PrimerDiagram.new(); pic.custom_minimum_size = Vector2(0, pic_h); pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; add_child(pic)
	legend = PrimerDiagram.legend_row(); add_child(legend)
	match kind:
		"cable":
			li = mini(3, (stops.cable.lengthsM as Array).size() - 1); si = mini(2, (stops.cable.sizesMm2 as Array).size() - 1)
			sliders.append(_slider("PrimerLength", (stops.cable.lengthsM as Array).size(), li, func(v: int): li = v; refresh()))
			sliders.append(_slider("PrimerSize", (stops.cable.sizesMm2 as Array).size(), si, func(v: int): si = v; refresh()))
		"volts":
			var vs: Array = stops.volts.voltsV
			chips = _chips("PrimerVolt", T("PRIMER_SEND_V"), vs.map(func(v): return T("PRIMER_V") % _n(float(v), 0)), func(i: int): vi = i; refresh())
		"alternator":
			ia = 1; ib = 1
			chips = _chips("PrimerRpm", T("PRIMER_SPEED_RPM"), (stops.alternator.rpm as Array).map(func(v): return _n(float(v), 0)), func(i: int): ia = i; refresh())
			chips_b = _chips("PrimerPoles", T("PRIMER_POLES"), (stops.alternator.poles as Array).map(func(v): return _n(float(v), 0)), func(i: int): ib = i; refresh(), (chips[0] as Control).get_parent())   # one row with the speed chips: the card fits 1280x800
		"phasor":
			ia = 0
			chips = _chips("PrimerAngle", T("PRIMER_ANGLE"), (stops.phasor.anglesDeg as Array).map(func(v): return T("PRIMER_DEG") % _n(float(v), 0)), func(i: int): ia = i; refresh())
		"inertia":
			ia = 1
			chips = _chips("PrimerH", T("PRIMER_INERTIA"), (stops.inertia.hS as Array).map(func(v): return T("PRIMER_SEC") % _n(float(v), 1)), func(i: int): ia = i; refresh())
		"fault":
			ia = 2
			chips = _chips("PrimerZ", T("PRIMER_ZSRC"), (stops.fault.zOhm as Array).map(func(v): return T("PRIMER_OHM") % _n(float(v), 1)), func(i: int): ia = i; refresh())
		"capbank":
			k = 0; sliders.append(_slider("PrimerCaps", int(stops.capbank.steps) + 1, k, func(v: int): k = v; refresh()))
		"tap":
			k = 0
			for i in (stops.tap.taps as Array).size():
				if is_zero_approx(float(stops.tap.taps[i])): k = i
			sliders.append(_slider("PrimerTap", (stops.tap.taps as Array).size(), k, func(v: int): k = v; refresh()))
		"relay":
			k = 2; sliders.append(_slider("PrimerAmps", (stops.relay.ampsA as Array).size(), k, func(v: int): k = v; refresh()))
		"merit":
			k = 2; sliders.append(_slider("PrimerDemand", (stops.merit.demandMW as Array).size(), k, func(v: int): k = v; refresh()))
	readout = PaperKit.lbl("", 18, "sans", PaperKit.INK, true); readout.name = "PrimerReadout"; add_child(readout)
	refresh()
	if kind == "phasor": pic.resized.connect(refresh)   # this picture depends on the box's shape

static func T(key: String) -> String: return TranslationServer.translate(key)

static func _n(x: float, d: int) -> String:
	return ("%." + str(d) + "f") % x

## A row of chips; the chosen one is lit (refresh dims the others).
func _chips(nm: String, caption: String, labels: Array, cb: Callable, into: HBoxContainer = null) -> Array:
	var row := into
	if row == null: row = HBoxContainer.new(); row.add_theme_constant_override("separation", 8); add_child(row)
	var cap := PaperKit.lbl(caption, 17, "sans", PaperKit.INK); cap.custom_minimum_size.x = 0 if kind == "alternator" else 210; row.add_child(cap)
	var out: Array = []
	for i in labels.size():
		var b := PaperKit.btn(str(labels[i]), false, func(): cb.call(i), 17)
		b.name = "%s%d" % [nm, i]; b.custom_minimum_size = Vector2(52 if kind == "alternator" else 84, 44); row.add_child(b); out.append(b)
		b.set_deferred("focus_mode", Control.FOCUS_ALL)   # pass 3: a chip takes the keyboard focus too (Up from the card reaches it), not only the pad's
	return out

static func _lit(list: Array, at: int) -> void:
	for i in list.size(): (list[i] as Button).modulate = Color(1, 1, 1, 1.0 if i == at else 0.55)

func _slider(nm: String, n: int, at: int, cb: Callable) -> HSlider:
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); add_child(row)
	var cap := PaperKit.lbl("", 17, "sans", PaperKit.INK); cap.custom_minimum_size.x = 250; cap.name = nm + "Caption"; row.add_child(cap)
	var s := HSlider.new(); s.name = nm; s.min_value = 0; s.max_value = n - 1; s.step = 1; s.value = at; s.focus_mode = Control.FOCUS_ALL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.custom_minimum_size.y = 40; s.tick_count = n; s.ticks_on_borders = true
	s.add_theme_stylebox_override("focus", GridTheme.focus_sb())   # the pad / keyboard focus is visible on a slider too
	s.value_changed.connect(func(v: float): cb.call(int(round(v))))
	row.add_child(s)
	s.set_meta("caption", cap)
	return s

## Ask the engine and redraw.
func refresh() -> void:
	match kind:
		"cable":
			var L: float = float(stops.cable.lengthsM[li]); var a: float = float(stops.cable.sizesMm2[si])
			last = app.b.q("primer", ["cable", L, a])
			(sliders[0].get_meta("caption") as Label).text = T("PRIMER_LEN") % _n(float(last.lengthM), 0)
			(sliders[1].get_meta("caption") as Label).text = T("PRIMER_MM2") % _n(float(last.mm2), 1 if fmod(float(last.mm2), 1.0) != 0.0 else 0)
			if bool(last.get("ok", false)):
				readout.text = T("PRIMER_CABLE_OUT") % [_n(float(last.rOhm), 2), _n(float(last.iA), 2), _n(float(last.vLampV), 1), _n(float(last.vSourceV), 0), _n(float(last.lossW), 1)]
			else: readout.text = T("PRIMER_CABLE_FAIL")
			pic.set_prims(_cable_pic())
		"volts":
			var v: float = float(stops.volts.voltsV[vi])
			last = app.b.q("primer", ["volts", v])
			_lit(chips, vi)
			if bool(last.get("ok", false)):
				readout.text = T("PRIMER_VOLTS_OUT") % [_n(float(last.vSendV), 0), _n(float(last.iA), 2), _n(float(last.lossW), 1), _n(float(last.loadW), 0), _n(float(last.lossPctOfSent), 1)]
			else: readout.text = T("PRIMER_VOLTS_FAIL") % _n(v, 0)
			pic.set_prims(_volts_pic())
		"alternator":
			_lit(chips, ia); _lit(chips_b, ib)
			last = app.b.q("primer", ["alternator", float(stops.alternator.rpm[ia]), float(stops.alternator.poles[ib])])
			readout.text = T("PRIMER_ALT_OUT") % [_n(float(last.rpm), 0), _n(float(last.poles), 0), _n(float(last.fHz), 1), _n(float(last.peakV), 0), _n(float(last.rmsV), 0)] if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_alt_pic())
		"phasor":
			_lit(chips, ia)
			last = app.b.q("primer", ["phasor", float(stops.phasor.anglesDeg[ia])])
			readout.text = T("PRIMER_PHASOR_OUT") % [_n(float(last.angleDeg), 0), _n(float(last.pW), 0), _n(float(last.iA), 1)] if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_phasor_pic())
		"capbank":
			last = app.b.q("primer", ["capbank", float(k)])
			(sliders[0].get_meta("caption") as Label).text = T("PRIMER_CAPS") % str(k)
			readout.text = T("PRIMER_CAP_OUT") % [_n(float(last.capVar), 0), _n(float(last.qLineVar), 0), _n(float(last.iA), 1), _n(float(last.pfLine), 2)] if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_cap_pic())
		"tap":
			var tp: int = int(stops.tap.taps[k])
			last = app.b.q("primer", ["tap", float(tp)])
			(sliders[0].get_meta("caption") as Label).text = T("PRIMER_TAPN") % ("%+d" % tp if tp != 0 else "0")
			readout.text = T("PRIMER_TAP_OUT") % ["%+d" % tp if tp != 0 else "0", _n(float(last.vNightV), 0), _n(float(last.nightPu), 3), _n(float(last.vPeakV), 0), _n(float(last.peakPu), 3), _n(float(last.bandPu[0]), 2), _n(float(last.bandPu[1]), 2)] if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_tap_pic())
		"inertia":
			_lit(chips, ia)
			last = app.b.q("primer", ["inertia", float(stops.inertia.hS[ia])])
			readout.text = T("PRIMER_INERTIA_OUT") % [_n(float(last.hS), 1), _n(absf(float(last.rocofHzS)), 2), _n(float(last.nadirHz), 2), _n(float(last.tNadirS), 1)] if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_inertia_pic())
		"fault":
			_lit(chips, ia)
			last = app.b.q("primer", ["fault", float(stops.fault.zOhm[ia])])
			readout.text = (T("PRIMER_FAULT_OUT") % [_n(float(last.zOhm), 1), _n(float(last.faultKA), 1), _n(float(last.breakerKA), 1)] + " " + (T("PRIMER_FAULT_BIG") if bool(last.tooBig) else T("PRIMER_FAULT_OK"))) if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_fault_pic())
		"relay":
			var a: float = float(stops.relay.ampsA[k])
			last = app.b.q("primer", ["relay", a])
			(sliders[0].get_meta("caption") as Label).text = T("PRIMER_AMPS") % _n(a, 0)
			if last.get("upS") != null and last.get("nearS") != null: readout.text = T("PRIMER_RELAY_OUT") % [_n(a, 0), _n(float(last.nearS), 2), _n(float(last.upS), 2), _n(float(last.marginS), 2)]
			elif last.get("nearS") != null: readout.text = T("PRIMER_RELAY_NONE") % [_n(a, 0), _n(float(last.nearS), 2)]
			else: readout.text = T("PRIMER_FAIL")
			pic.set_prims(_relay_pic())
		"merit":
			var d: float = float(stops.merit.demandMW[k])
			last = app.b.q("primer", ["merit", d])
			(sliders[0].get_meta("caption") as Label).text = T("PRIMER_DEMAND") % _n(d, 0)
			readout.text = T("PRIMER_MERIT_OUT") % [_n(d, 0), _n(float(last.lambda), 1)] if bool(last.get("ok", false)) else T("PRIMER_FAIL")
			pic.set_prims(_merit_pic())
	PrimerDiagram.fill_legend(legend, pic.prims)
	refreshed.emit()

## Pass 3 (11-30): the demo continues the card's own drawing. _base() is the primer's picture at its demo step (PrimerDiagram.resolve), without
## the parts marked "nodemo" and with each part's "demo" fields merged; the functions below change only the values of the keyed parts ("k")
## from the engine's answer, and add at most a marker or two in the same layout.
func _base() -> Array:
	var out: Array = []
	for p0 in PrimerDiagram.resolve(PrimerCard.pic_of(pid), PrimerCard.demo_step(pid)).prims:
		var p: Dictionary = (p0 as Dictionary).duplicate(true)
		if bool(p.get("nodemo", false)): continue
		if p.has("demo"): p.merge(p.demo, true); p.erase("demo")
		out.append(p)
	return out

static func _put(list: Array, key: String, fields: Dictionary) -> void:
	for p in list: if str((p as Dictionary).get("k", "")) == key: (p as Dictionary).merge(fields, true)

## Cable: the card's top cable runs as long as the length stop and as thick as the size stop; the charge moves as fast as the current; the
## lamp glows as the engine says. Under it two bars: the voltage left at the lamp (share of the source's) and the heat lost (share of what was sent).
func _cable_pic() -> Array:
	var out := _base()
	var ls: Array = stops.cable.lengthsM; var ss: Array = stops.cable.sizesMm2
	var ok := bool(last.get("ok", false))
	var x1 := 0.3 + 0.56 * float(last.get("lengthM", ls[0])) / float(ls[ls.size() - 1])
	var w := 1.5 + 7.0 * float(si) / maxf(1.0, float(ss.size() - 1))
	var ref: Dictionary = app.b.q("primer", ["cable", float(ls[0]), float(ss[ss.size() - 1])])
	var kI := clampf(float(last.get("iA", 0.0)) / maxf(0.001, float(ref.get("iA", 1.0))), 0.0, 1.0) if ok else 0.0
	_put(out, "c1", {"pts": [[0.11, 0.24], [x1, 0.24]], "w": w})
	_put(out, "c2", {"pts": [[0.11, 0.36], [x1, 0.36]], "w": w})
	_put(out, "cf", {"pts": [[0.11, 0.24], [x1, 0.24], [x1, 0.36], [0.11, 0.36]], "speed": 0.01 + 0.09 * kI, "n": 16})
	_put(out, "cl", {"p": [x1 + 0.04, 0.3], "glow": float(last.get("glow", 0.0)) if ok else 0.0})
	var xm := (0.11 + x1) * 0.5   # the core labels stay over the cable as it shortens (the lamp's name never lands on them)
	_put(out, "co", {"p": [xm, 0.12]}); _put(out, "cb", {"p": [xm, 0.48]})
	var vs := float(last.get("vLampV", 0.0)) / maxf(0.001, float(last.get("vSourceV", 1.0))) if ok else 0.0
	var sent := float(last.get("vSourceV", 0.0)) * float(last.get("iA", 0.0))
	var lost := float(last.get("lossW", 0.0)) / maxf(0.001, sent) if ok else 0.0
	out.append({"t": "bar", "p": [0.36, 0.84], "h": 0.04 + 0.26 * vs, "w": 0.05, "label": T("PRIMER_V_LAMP"), "col": "volt"})
	out.append({"t": "bar", "p": [0.64, 0.84], "h": 0.04 + 0.26 * lost, "w": 0.05, "label": T("PRIMER_LOST"), "col": "power"})
	return out

## Volts: the card's top line stays as it was drawn (small push, big flow); the bottom line, between its raise and lower boxes, carries the
## chosen voltage: the charge moves as fast as the engine's current (share of the lowest voltage's) and the cable glows with its loss.
func _volts_pic() -> Array:
	var out := _base()
	var vs: Array = stops.volts.voltsV
	var i0: Dictionary = app.b.q("primer", ["volts", float(vs[0])])
	var k := clampf(float(last.get("iA", 0.0)) / maxf(0.001, float(i0.get("iA", 1.0))), 0.04, 1.0)
	var hot := clampf(float(last.get("lossPct", 0.0)) / 50.0, 0.0, 1.0)
	_put(out, "vw", {"col": "power" if hot > 0.2 else "struct", "w": 2.0 + 5.0 * k})
	_put(out, "vf", {"n": 4 + int(round(14.0 * k)), "speed": 0.06 + 0.3 * k})
	_put(out, "vl", {"text": T("PRIMER_PUSH_FLOW") if k > 0.5 else T("PRIMER_PUSH_FLOW_HI")})
	_put(out, "vh", {"text": T("PRIMER_HOT_CABLE") if hot > 0.2 else T("PRIMER_COOL_CABLE"), "col": "power" if hot > 0.2 else "ok"})
	return out

## Alternator: the card's wave over the same window: more cycles for a higher frequency, taller for a higher peak; the peak and rms lines move with it.
func _alt_pic() -> Array:
	var out := _base()
	var fmax := 0.0; var pmax := 0.0
	for r in stops.alternator.rpm: for p in stops.alternator.poles:
		var e: Dictionary = app.b.q("primer", ["alternator", float(r), float(p)]); fmax = maxf(fmax, float(e.fHz)); pmax = maxf(pmax, float(e.peakV))
	var cyc := 0.6 + 5.4 * float(last.get("fHz", 0.0)) / maxf(1.0, fmax)
	var amp := 0.15 + 0.85 * float(last.get("peakV", 0.0)) / maxf(1.0, pmax)
	var mid := 0.45; var half := 0.31 * amp
	var yp := mid - half; var yr := mid - half / sqrt(2.0)
	_put(out, "as", {"cycles": cyc, "amp": amp})
	_put(out, "ap", {"pts": [[0.44, yp], [0.94, yp]], "lp": [0.9, yp - 0.07]})
	_put(out, "ar", {"pts": [[0.44, yr], [0.94, yr]], "lp": [0.9, yr + 0.08]})
	return out

## Phasor: the card's arrows; the current arrow turns behind the voltage by the chosen angle and is as long as the engine's line current
## (share of the widest angle's); the current wave shifts and grows the same way. The useful part (the current along the voltage) is drawn
## under the voltage arrow in the power colour, with a dashed drop from the current's tip: it stays the same length while the current grows.
func _phasor_pic() -> Array:
	var out := _base()
	var an: Array = stops.phasor.anglesDeg
	var i1: Dictionary = app.b.q("primer", ["phasor", float(an[an.size() - 1])])
	var kI := float(last.get("iA", 0.0)) / maxf(0.001, float(i1.get("iA", 1.0)))
	var L := 0.42 * kI; var ang := float(last.get("angleDeg", 0.0)); var r := _box_ratio()
	var o := [0.08, 0.58]
	var tip := [float(o[0]) + L * cos(deg_to_rad(ang)) * r, float(o[1]) + L * sin(deg_to_rad(ang))]
	_put(out, "pi", {"len": L, "deg": -ang})
	_put(out, "ps", {"phase": ang, "amp": 0.3 + 0.6 * kI})
	_put(out, "pl", {"p": [minf(0.33, float(tip[0]) + 0.05), minf(0.93, float(tip[1]) + 0.1)]})
	out.append({"t": "curve", "pts": [tip, [tip[0], float(o[1]) + 0.035]], "dash": true, "col": "limit", "w": 1.5})
	out.append({"t": "curve", "pts": [[o[0], float(o[1]) + 0.035], [tip[0], float(o[1]) + 0.035]], "col": "power", "w": 5.0})
	return out

## The box's height over its width: a phasor's length is measured in box heights, x in box widths.
func _box_ratio() -> float:
	if pic.size.x < 100.0 or pic.size.y < 60.0: return 0.33   # not laid out yet (the first refresh); resized redraws with the true ratio
	var s := pic.size - Vector2(PrimerDiagram.PAD, PrimerDiagram.PAD) * 2.0
	return s.y / maxf(1.0, s.x)

## Capacitor bank: the card's triangle; P stays, Q (what the line still carries) shrinks with each step, S follows; scaled to the engine's numbers.
func _cap_pic() -> Array:
	var out := _base()
	var c0: Dictionary = app.b.q("primer", ["capbank", 0.0])
	var q0 := maxf(1.0, absf(float(c0.get("qLineVar", 1.0))))
	var hq := clampf(0.6 * float(last.get("qLineVar", 0.0)) / q0, -0.08, 0.6)
	var y := 0.82 - hq
	_put(out, "rq", {"to": [0.76, y], "lp": [0.8, (0.82 + y) * 0.5], "label": "Q" if absf(hq) > 0.06 else ""})
	_put(out, "rs", {"to": [0.76, y], "lp": [0.52, minf(0.7, (0.82 + y) * 0.5 - 0.1)]})
	_put(out, "rc", {"text": T("PRIMER_Q_HERE")})
	return out

## Tap changer: the card's day curve, raised or lowered by the tap; night and peak at the engine's far-end per unit, against the band.
func _tap_pic() -> Array:
	var out := _base()
	var b0 := float(last.bandPu[0]) if last.has("bandPu") else 0.94; var b1 := float(last.bandPu[1]) if last.has("bandPu") else 1.06
	var y := func(pu: float) -> float: return clampf(0.62 - 0.28 * (pu - b0) / maxf(0.001, b1 - b0), 0.16, 0.82)
	var n := float(y.call(float(last.get("nightPu", 1.0)))); var p := float(y.call(float(last.get("peakPu", 1.0)))); var m := (n + p) * 0.5
	_put(out, "tc", {"pts": [[0.38, n], [0.5, n], [0.62, m], [0.74, p], [0.84, m], [0.94, n]]})
	out.append({"t": "label", "p": [0.44, n - 0.08], "text": T("PRIMER_NIGHT"), "col": "volt"})
	out.append({"t": "label", "p": [0.74, minf(0.8, p + 0.08)], "text": T("PRIMER_PEAKLOAD"), "col": "volt"})
	return out

## Inertia: the engine's frequency trace after the trip on the card's axes; the nominal dashed at the top, the lowest point marked.
func _inertia_pic() -> Array:
	var out := _base()
	var f0 := float(stops.inertia.f0); var lowest := f0
	for h in stops.inertia.hS: lowest = minf(lowest, float(app.b.q("primer", ["inertia", float(h)]).nadirHz))
	var span := maxf(0.05, f0 - lowest) * 1.15
	var tr: Dictionary = last.get("trace", {"t": [], "f": []}); var ts: Array = tr.t; var fs: Array = tr.f
	var tmax := float(ts[ts.size() - 1]) if ts.size() > 0 else 1.0
	var x0 := 0.32; var w := 0.6; var ytop := 0.24; var ybot := 0.78
	var fy := func(f: float) -> float: return ytop + (ybot - ytop) * clampf((f0 - f) / span, 0.0, 1.0)
	var pts: Array = []
	for i in ts.size(): pts.append([x0 + w * float(ts[i]) / tmax, fy.call(float(fs[i]))])
	var tn := float(last.get("tNadirS", 0.0)); var nd := float(last.get("nadirHz", f0))
	var xn := x0 + w * tn / tmax
	_put(out, "ic", {"pts": pts, "label": T("PRIMER_FREQ"), "lp": [0.86, ytop + 0.1]})
	out.append({"t": "curve", "pts": [[x0, ytop], [x0 + w, ytop]], "dash": true, "col": "limit"})
	out.append({"t": "label", "p": [0.5, ytop - 0.08], "text": T("PRIMER_NOMINAL"), "col": "limit"})
	out.append({"t": "arrow", "from": [xn + 0.05, float(fy.call(nd)) + 0.1], "to": [xn + 0.005, float(fy.call(nd)) + 0.015], "label": "", "col": "bad"})
	out.append({"t": "label", "p": [minf(0.84, xn + 0.1), float(fy.call(nd)) + 0.13], "text": T("PRIMER_LOWEST"), "col": "bad"})
	return out

## Fault: the card's grid, generator, bus and fault; the source impedance box as wide as the chosen impedance; the bus-to-fault wire as thick
## as the engine's fault current (share of the largest); the fault current bar against the breaker's limit (dashed), red when it is above.
func _fault_pic() -> Array:
	var out := _base()
	var kmax := 0.0
	for z in stops.fault.zOhm: kmax = maxf(kmax, float(app.b.q("primer", ["fault", float(z)]).faultKA))
	var h := 0.3 * float(last.get("faultKA", 0.0)) / maxf(0.001, kmax); var hb := 0.3 * float(last.get("breakerKA", 0.0)) / maxf(0.001, kmax)
	var big := bool(last.get("tooBig", false))
	var zmax := 0.0
	for z in stops.fault.zOhm: zmax = maxf(zmax, float(z))
	_put(out, "fz", {"r": [0.22, 0.22, 0.04 + 0.1 * float(last.get("zOhm", 0.0)) / maxf(0.001, zmax), 0.08]})
	_put(out, "fw", {"w": 3.0 + 9.0 * h / 0.3, "col": "power"})
	_put(out, "fb", {"h": maxf(0.02, h), "col": "bad" if big else "amp"})
	_put(out, "fl", {"pts": [[0.83, 0.86 - hb], [0.97, 0.86 - hb]], "lp": [0.73, 0.86 - hb]})
	return out

## Relay: both relays' times from the engine at every stop on the card's axes; the chosen fault current dashed, the margin between the two times.
func _relay_pic() -> Array:
	var out := _base()
	var amps: Array = stops.relay.ampsA; var tmax := 0.0; var near_pts: Array = []; var up_pts: Array = []; var rows: Array = []
	for a in amps:
		var e: Dictionary = app.b.q("primer", ["relay", float(a)]); rows.append(e)
		if e.get("upS") != null: tmax = maxf(tmax, float(e.upS))
	var tx := func(i: int) -> float: return 0.18 + 0.48 * float(i) / float(amps.size() - 1)
	var ty := func(t: float) -> float: return 0.84 - 0.66 * clampf(t / maxf(0.01, tmax), 0.0, 1.0)
	for i in rows.size():
		if rows[i].get("nearS") != null: near_pts.append([tx.call(i), ty.call(float(rows[i].nearS))])
		if rows[i].get("upS") != null: up_pts.append([tx.call(i), ty.call(float(rows[i].upS))])
	var j := mini(3, rows.size() - 1)
	_put(out, "r1", {"pts": near_pts, "lp": [float(tx.call(j)) + 0.07, float(ty.call(float(rows[j].get("nearS", 0.0)))) + 0.08]})
	_put(out, "r2", {"pts": up_pts, "lp": [float(tx.call(j)) + 0.07, float(ty.call(float(rows[j].get("upS", 0.0)))) - 0.08]})
	var x := float(tx.call(k))
	_put(out, "rx", {"pts": [[x, 0.14], [x, 0.84]]})
	if last.get("nearS") != null and last.get("upS") != null:
		var y1 := float(ty.call(float(last.nearS))); var y2 := float(ty.call(float(last.upS)))
		_put(out, "rm", {"from": [x, y1], "to": [x, y2], "lp": [maxf(0.16, x - 0.08), minf(y1, y2) + 0.02], "label": T("PRIMER_MARGIN") if absf(y1 - y2) > 0.04 else ""})
	else:
		out = out.filter(func(p): return str(p.get("k", "")) != "rm")
	return out

## Merit order: the card's four bars, as high as each plant's cost of one more MWh at what it runs (engine), as wide as its size; a running plant
## lit, the one that sets the price at full strength, an idle one off; demand where the running total of sizes reaches it; the price dashed.
func _merit_pic() -> Array:
	var out := _base()
	var pl: Array = last.get("plants", []); var total := 0.0
	for p in pl: total += float(p.pMax)
	var dem: Array = stops.merit.demandMW; var top := 0.001
	for p in app.b.q("primer", ["merit", float(dem[dem.size() - 1])]).get("plants", []): top = maxf(top, float(p.costPerMWh))
	top = maxf(top, float(last.get("lambda", 0.0)))
	var x := 0.07; var span := 0.48; var base := 0.84; var hmax := 0.6
	var rem := float(last.get("demandMW", 0.0)); var dx := -1.0
	for i in mini(4, pl.size()):
		var p: Dictionary = pl[i]; var wd := span * float(p.pMax) / maxf(1.0, total) - 0.01
		var run := float(p.mw) > 0.001
		_put(out, "m%d" % i, {"p": [x + wd * 0.5, base], "w": wd, "h": hmax * float(p.costPerMWh) / top, "col": "power" if run else "off", "faint": run and not bool(p.marginal), "label": T("PRIMER_PLANT_" + str(p.id))})
		if dx < 0.0:
			if rem <= float(p.pMax) + 0.000001: dx = x + wd * rem / maxf(1.0, float(p.pMax))
			else: rem -= float(p.pMax)
		x += wd + 0.01
	if dx < 0.0: dx = x - 0.01
	var py := base - hmax * float(last.get("lambda", 0.0)) / top
	_put(out, "md", {"pts": [[dx, 0.18], [dx, base]], "lp": [clampf(dx, 0.1, 0.5), 0.26]})
	_put(out, "mp", {"text": T("PRIMER_PRICEL"), "p": [0.68, py]})
	out.append({"t": "curve", "pts": [[0.07, py], [0.6, py]], "dash": true, "col": "struct", "w": 2.0})
	return out
