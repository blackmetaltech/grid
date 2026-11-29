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

func setup(a: CbApp, kd: String, pic_h: float) -> void:
	app = a; kind = kd
	add_theme_constant_override("separation", 8)
	stops = app.b.q("primer", ["stops"])
	pic = PrimerDiagram.new(); pic.custom_minimum_size = Vector2(0, pic_h); pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; add_child(pic)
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
			chips = _chips("PrimerRpm", T("PRIMER_SPEED"), (stops.alternator.rpm as Array).map(func(v): return T("PRIMER_RPM") % _n(float(v), 0)), func(i: int): ia = i; refresh())
			chips_b = _chips("PrimerPoles", T("PRIMER_POLES"), (stops.alternator.poles as Array).map(func(v): return _n(float(v), 0)), func(i: int): ib = i; refresh())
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
	if kind in ["phasor", "capbank"]: pic.resized.connect(refresh)   # these pictures depend on the box's shape

static func T(key: String) -> String: return TranslationServer.translate(key)

static func _n(x: float, d: int) -> String:
	return ("%." + str(d) + "f") % x

## A row of chips; the chosen one is lit (refresh dims the others).
func _chips(nm: String, caption: String, labels: Array, cb: Callable) -> Array:
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8); add_child(row)
	var cap := PaperKit.lbl(caption, 17, "sans", PaperKit.INK); cap.custom_minimum_size.x = 210; row.add_child(cap)
	var out: Array = []
	for i in labels.size():
		var b := PaperKit.btn(str(labels[i]), false, func(): cb.call(i), 17)
		b.name = "%s%d" % [nm, i]; b.custom_minimum_size = Vector2(84, 44); row.add_child(b); out.append(b)
	return out

static func _lit(list: Array, at: int) -> void:
	for i in list.size(): (list[i] as Button).modulate = Color(1, 1, 1, 1.0 if i == at else 0.55)

func _slider(nm: String, n: int, at: int, cb: Callable) -> HSlider:
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); add_child(row)
	var cap := PaperKit.lbl("", 17, "sans", PaperKit.INK); cap.custom_minimum_size.x = 250; cap.name = nm + "Caption"; row.add_child(cap)
	var s := HSlider.new(); s.name = nm; s.min_value = 0; s.max_value = n - 1; s.step = 1; s.value = at; s.focus_mode = Control.FOCUS_ALL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.custom_minimum_size.y = 40; s.tick_count = n; s.ticks_on_borders = true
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

## The cable drawn at its length (share of the longest stop) and thickness (rank of its size), the lamp as bright as the engine says.
func _cable_pic() -> Array:
	var ls: Array = stops.cable.lengthsM; var ss: Array = stops.cable.sizesMm2
	var f := float(last.get("lengthM", ls[0])) / float(ls[ls.size() - 1])
	var x1 := 0.14 + 0.72 * f
	var w := 1.5 + 7.0 * float(si) / maxf(1.0, float(ss.size() - 1))
	var g := float(last.get("glow", 0.0)) if bool(last.get("ok", false)) else 0.0
	return [
		{"t": "wire", "pts": [[0.12, 0.38], [x1, 0.38]], "w": w, "col": "live"},
		{"t": "wire", "pts": [[0.12, 0.62], [x1, 0.62]], "w": w, "col": "dim"},
		{"t": "source", "p": [0.08, 0.5], "label": T("PRIMER_SOURCE")},
		{"t": "lamp", "p": [x1 + 0.04, 0.5], "glow": g, "label": T("PRIMER_LAMP")},
	]

## The cable with the current drawn as a band as wide as the engine's current (share of the largest), the cable as hot as its loss share.
func _volts_pic() -> Array:
	var vs: Array = stops.volts.voltsV
	var i0: Dictionary = app.b.q("primer", ["volts", float(vs[0])])
	var imax := maxf(0.001, float(i0.get("iA", 1.0)))
	var k := clampf(float(last.get("iA", 0.0)) / imax, 0.05, 1.0)
	var hot := clampf(float(last.get("lossPct", 0.0)) / 50.0, 0.0, 1.0)
	return [
		{"t": "source", "p": [0.08, 0.5], "label": T("PRIMER_SENDING")},
		{"t": "wire", "pts": [[0.12, 0.5], [0.84, 0.5]], "w": 4, "col": "hot" if hot > 0.2 else "live"},
		{"t": "arrow", "from": [0.22, 0.3], "to": [0.62, 0.3], "w": 1.5 + 8.5 * k, "label": T("PRIMER_CURRENT"), "col": "red" if hot > 0.2 else "teal"},
		{"t": "bar", "p": [0.72, 0.86], "h": 0.04 + 0.3 * hot, "w": 0.05, "label": T("PRIMER_HEAT"), "col": "red"},
		{"t": "box", "r": [0.85, 0.42, 0.09, 0.16], "label": T("PRIMER_LOAD")},
	]

## The generator and its wave over a fixed time window: more cycles for a higher frequency, taller for a higher peak; the rms line under the peak.
func _alt_pic() -> Array:
	var fmax := 0.0; var pmax := 0.0
	for r in stops.alternator.rpm: for p in stops.alternator.poles:
		var e: Dictionary = app.b.q("primer", ["alternator", float(r), float(p)]); fmax = maxf(fmax, float(e.fHz)); pmax = maxf(pmax, float(e.peakV))
	var cyc := 0.6 + 5.4 * float(last.get("fHz", 0.0)) / maxf(1.0, fmax)
	var amp := 0.15 + 0.85 * float(last.get("peakV", 0.0)) / maxf(1.0, pmax)
	var mid := 0.47; var half := 0.36 * amp
	return [
		{"t": "gen", "p": [0.1, 0.45], "label": T("PRIMER_GENERATOR")},
		{"t": "axes", "r": [0.24, 0.08, 0.72, 0.78], "x": T("PRIMER_TIME"), "y": ""},
		{"t": "sine", "r": [0.24, mid - 0.36, 0.72, 0.72], "cycles": cyc, "amp": amp, "col": "sodium"},
		{"t": "curve", "pts": [[0.24, mid - half], [0.96, mid - half]], "dash": true, "col": "sodium"},
		{"t": "curve", "pts": [[0.24, mid - half / sqrt(2.0)], [0.96, mid - half / sqrt(2.0)]], "col": "teal", "w": 2.0},
		{"t": "label", "p": [0.3, mid - half - 0.07], "text": T("PRIMER_PEAK"), "col": "sodium"},
		{"t": "label", "p": [0.9, mid - half / sqrt(2.0) + 0.07], "text": T("PRIMER_RMS"), "col": "teal"},
	]

## Voltage along the axis, current turned behind it by the angle and as long as the engine's line current; its useful part drawn under it.
func _phasor_pic() -> Array:
	var i0: Dictionary = app.b.q("primer", ["phasor", float(stops.phasor.anglesDeg[stops.phasor.anglesDeg.size() - 1])])
	var L := 0.75 * float(last.get("iA", 0.0)) / maxf(0.001, float(i0.get("iA", 1.0)))
	var ang := float(last.get("angleDeg", 0.0)); var o := [0.2, 0.3]
	return [
		{"t": "phasor", "p": o, "len": 0.6, "deg": 0, "label": T("PRIMER_VOLTAGE"), "col": "sodium", "lp": [0.2 + 0.6 * _box_ratio() + 0.08, 0.2]},
		{"t": "phasor", "p": o, "len": L, "deg": -ang, "label": T("PRIMER_CURRENT_I"), "col": "teal", "lp": [minf(0.9, 0.2 + L * cos(deg_to_rad(ang)) * _box_ratio() + 0.1), minf(0.9, 0.3 + L * sin(deg_to_rad(ang)) + 0.1)]},
		{"t": "curve", "pts": [[0.2, 0.3], [0.2 + L * cos(deg_to_rad(ang)) * (_box_ratio()), 0.3]], "col": "amber", "w": 6.0},
		{"t": "label", "p": [0.62, 0.12], "text": T("PRIMER_P"), "col": "amber"},
	]

## The box's height over its width: a phasor's length is measured in box heights, x in box widths.
func _box_ratio() -> float:
	if pic.size.x < 100.0 or pic.size.y < 60.0: return 0.33   # not laid out yet (the first refresh); resized redraws with the true ratio
	var s := pic.size - Vector2(PrimerDiagram.PAD, PrimerDiagram.PAD) * 2.0
	return s.y / maxf(1.0, s.x)

## The power triangle at the line: P along, Q up (falls with each step), S the slanted side; all scaled to the engine's numbers.
func _cap_pic() -> Array:
	var c0: Dictionary = app.b.q("primer", ["capbank", 0.0])
	var sc := 0.62 / maxf(1.0, float(c0.get("sLineVA", 1.0)))
	var p := float(last.get("pW", 0.0)) * sc; var q := float(last.get("qLineVar", 0.0)) * sc
	var r := _box_ratio(); var x0 := 0.12; var y0 := 0.8
	var out: Array = [
		{"t": "arrow", "from": [x0, y0], "to": [x0 + p * r, y0], "label": "", "col": "sodium"},
		{"t": "label", "p": [x0 + p * r * 0.5, y0 + 0.1], "text": T("PRIMER_P"), "col": "sodium"},
		{"t": "arrow", "from": [x0, y0], "to": [x0 + p * r, y0 - q], "label": "", "col": "teal"},
		{"t": "label", "p": [x0 + p * r * 0.3, y0 - q * 0.5 - 0.14], "text": T("PRIMER_S"), "col": "teal"},
		{"t": "bar", "p": [0.82, 0.86], "h": 0.06 + 0.66 * float(k) / maxf(1.0, float(stops.capbank.steps)), "w": 0.06, "label": T("PRIMER_CAPS") % str(k), "col": "amber"},
	]
	if absf(q) > 0.03: out.append({"t": "arrow", "from": [x0 + p * r, y0], "to": [x0 + p * r, y0 - q], "label": "", "col": "blue"})
	if absf(q) > 0.03: out.append({"t": "label", "p": [x0 + p * r + 0.08, y0 - q * 0.5], "text": T("PRIMER_Q"), "col": "blue"})
	return out

## A voltage scale: the band as two dashed lines, the night and the peak as two bars at their per-unit height.
func _tap_pic() -> Array:
	var lo := 0.8; var hi := 1.12
	var y := func(pu: float) -> float: return 0.86 - 0.76 * clampf((pu - lo) / (hi - lo), 0.0, 1.0)
	var b0 := float(last.bandPu[0]) if last.has("bandPu") else 0.94; var b1 := float(last.bandPu[1]) if last.has("bandPu") else 1.06
	var hn := 0.86 - float(y.call(float(last.get("nightPu", lo)))); var hp := 0.86 - float(y.call(float(last.get("peakPu", lo))))
	return [
		{"t": "curve", "pts": [[0.1, y.call(b1)], [0.75, y.call(b1)]], "dash": true, "col": "amber"},
		{"t": "curve", "pts": [[0.1, y.call(b0)], [0.75, y.call(b0)]], "dash": true, "col": "amber"},
		{"t": "label", "p": [0.86, (float(y.call(b0)) + float(y.call(b1))) * 0.5], "text": T("PRIMER_BAND"), "col": "amber"},
		{"t": "bar", "p": [0.3, 0.86], "h": hn, "w": 0.09, "label": T("PRIMER_NIGHT"), "col": "blue"},
		{"t": "bar", "p": [0.55, 0.86], "h": hp, "w": 0.09, "label": T("PRIMER_PEAKLOAD"), "col": "sodium"},
		{"t": "transformer", "p": [0.08, 0.5], "label": T("PRIMER_TAPN") % ("%+d" % int(last.get("tap", 0)) if int(last.get("tap", 0)) != 0 else "0"), "lp": [0.1, 0.7]},
	]

## The frequency after the trip from the engine's trace; the lowest point marked; the nominal as a dashed line.
func _inertia_pic() -> Array:
	var f0 := float(stops.inertia.f0)
	var lowest := f0
	for h in stops.inertia.hS: lowest = minf(lowest, float(app.b.q("primer", ["inertia", float(h)]).nadirHz))
	var span := maxf(0.05, f0 - lowest) * 1.15
	var tr: Dictionary = last.get("trace", {"t": [], "f": []}); var ts: Array = tr.t; var fs: Array = tr.f
	var tmax := float(ts[ts.size() - 1]) if ts.size() > 0 else 1.0
	var x0 := 0.1; var w := 0.82; var ytop := 0.18; var ybot := 0.8
	var fy := func(f: float) -> float: return ytop + (ybot - ytop) * clampf((f0 - f) / span, 0.0, 1.0)
	var pts: Array = []
	for i in ts.size(): pts.append([x0 + w * float(ts[i]) / tmax, fy.call(float(fs[i]))])
	var tn := float(last.get("tNadirS", 0.0)); var nd := float(last.get("nadirHz", f0))
	return [
		{"t": "axes", "r": [x0, 0.08, w, 0.78], "x": T("PRIMER_AFTER"), "y": T("PRIMER_FREQ")},
		{"t": "curve", "pts": [[x0, ytop], [x0 + w, ytop]], "dash": true, "col": "dim"},
		{"t": "label", "p": [0.85, ytop - 0.07], "text": T("PRIMER_NOMINAL"), "col": "dim"},
		{"t": "curve", "pts": pts, "col": "teal"},
		{"t": "arrow", "from": [x0 + w * tn / tmax + 0.06, fy.call(nd) + 0.12], "to": [x0 + w * tn / tmax + 0.005, fy.call(nd) + 0.02], "label": "", "col": "red"},
		{"t": "label", "p": [minf(0.85, x0 + w * tn / tmax + 0.12), fy.call(nd) + 0.15], "text": T("PRIMER_LOWEST"), "col": "red"},
	]

## Source, its impedance, the bus and the fault; a bar of the fault current against the breaker's limit.
func _fault_pic() -> Array:
	var kmax := 0.0
	for z in stops.fault.zOhm: kmax = maxf(kmax, float(app.b.q("primer", ["fault", float(z)]).faultKA))
	var h := 0.7 * float(last.get("faultKA", 0.0)) / maxf(0.001, kmax); var hb := 0.7 * float(last.get("breakerKA", 0.0)) / maxf(0.001, kmax)
	var big := bool(last.get("tooBig", false))
	return [
		{"t": "source", "p": [0.07, 0.42], "label": T("PRIMER_SOURCE")},
		{"t": "wire", "pts": [[0.1, 0.42], [0.2, 0.42]], "w": 3, "col": "live"},
		{"t": "box", "r": [0.2, 0.36, 0.12, 0.12], "label": T("PRIMER_ZSRC")},
		{"t": "wire", "pts": [[0.32, 0.42], [0.56, 0.42]], "w": 3 + 6.0 * h, "col": "hot"},
		{"t": "breaker", "p": [0.44, 0.42], "open": false, "label": T("PRIMER_BUS"), "lp": [0.44, 0.24]},
		{"t": "arrow", "from": [0.6, 0.2], "to": [0.57, 0.4], "label": "", "col": "red"},
		{"t": "label", "p": [0.6, 0.12], "text": T("PRIMER_FAULTPT"), "col": "red"},
		{"t": "bar", "p": [0.78, 0.86], "h": h, "w": 0.07, "label": T("PRIMER_FAULT_I"), "col": "red" if big else "teal"},
		{"t": "curve", "pts": [[0.72, 0.86 - hb], [0.95, 0.86 - hb]], "dash": true, "col": "amber"},
		{"t": "label", "p": [0.89, 0.86 - hb - 0.07], "text": T("PRIMER_BREAKER_MAX"), "col": "amber"},
	]

## Both relays' times at every stop (from the engine), on a time-current plot; the chosen fault current marked with its two times.
func _relay_pic() -> Array:
	var amps: Array = stops.relay.ampsA; var tmax := 0.0; var near_pts: Array = []; var up_pts: Array = []
	var rows: Array = []
	for a in amps: var e: Dictionary = app.b.q("primer", ["relay", float(a)]); rows.append(e); if e.get("upS") != null: tmax = maxf(tmax, float(e.upS))
	var x0 := 0.1; var w := 0.82; var ytop := 0.14; var ybot := 0.82
	var tx := func(i: int) -> float: return x0 + w * float(i) / float(amps.size() - 1)
	var ty := func(t: float) -> float: return ybot - (ybot - ytop) * clampf(t / maxf(0.01, tmax), 0.0, 1.0)
	for i in rows.size():
		if rows[i].get("nearS") != null: near_pts.append([tx.call(i), ty.call(float(rows[i].nearS))])
		if rows[i].get("upS") != null: up_pts.append([tx.call(i), ty.call(float(rows[i].upS))])
	var out: Array = [
		{"t": "axes", "r": [x0, 0.06, w, 0.76], "x": T("PRIMER_FAULT_I"), "y": T("PRIMER_TTRIP")},
		{"t": "curve", "pts": near_pts, "col": "teal"},
		{"t": "curve", "pts": up_pts, "col": "sodium"},
		{"t": "curve", "pts": [[tx.call(k), ytop], [tx.call(k), ybot]], "dash": true, "col": "dim"},
		{"t": "label", "p": [tx.call(3) + 0.06, ty.call(float(rows[3].get("nearS", 0.0))) + 0.08], "text": T("PRIMER_NEAR"), "col": "teal"},
		{"t": "label", "p": [tx.call(3) + 0.06, ty.call(float(rows[3].get("upS", 0.0))) - 0.08], "text": T("PRIMER_UP"), "col": "sodium"},
	]
	if last.get("nearS") != null and last.get("upS") != null:
		out.append({"t": "arrow", "from": [tx.call(k), ty.call(float(last.nearS))], "to": [tx.call(k), ty.call(float(last.upS))], "label": "", "col": "amber", "w": 2.0})
	return out

## The stair-step stack: each plant a block as wide as its size (MW) and as high as its cost of one more MWh at what it runs (the engine's
## costPerMWh); the filled part of the width is what it runs; demand a vertical line and the price a dashed level. One height scale for every demand.
func _merit_pic() -> Array:
	var pl: Array = last.get("plants", []); var total := 0.0
	for p in pl: total += float(p.pMax)
	var dem: Array = stops.merit.demandMW; var top := 0.001
	for p in app.b.q("primer", ["merit", float(dem[dem.size() - 1])]).get("plants", []): top = maxf(top, float(p.costPerMWh))
	top = maxf(top, float(last.get("lambda", 0.0)))
	var out: Array = []; var x := 0.08; var span := 0.84; var base := 0.78; var hmax := 0.56
	var rem := float(last.get("demandMW", 0.0)); var dx := -1.0   # the demand line stands where the running total of sizes reaches the demand
	for i in pl.size():
		var p: Dictionary = pl[i]; var wd := span * float(p.pMax) / maxf(1.0, total) - 0.01
		var h := hmax * float(p.costPerMWh) / top
		var run := float(p.mw) / maxf(1.0, float(p.pMax))
		out.append({"t": "box", "r": [x, base - h, wd, h], "label": T("PRIMER_PLANT_" + str(p.id))})
		if run > 0.001: out.append({"t": "bar", "p": [x + wd * run * 0.5, base], "h": h, "w": wd * run, "label": "", "named": true, "col": "sodium" if bool(p.marginal) else "teal"})
		if dx < 0.0:
			if rem <= float(p.pMax) + 0.000001: dx = x + wd * rem / maxf(1.0, float(p.pMax))
			else: rem -= float(p.pMax)
		x += wd + 0.01
	if dx < 0.0: dx = x - 0.01
	var py := base - hmax * float(last.get("lambda", 0.0)) / top
	out.append({"t": "curve", "pts": [[0.08, py], [0.92, py]], "dash": true, "col": "sodium"})
	out.append({"t": "label", "p": [0.06, py - 0.06], "text": T("PRIMER_PRICEL"), "col": "sodium"})
	out.append({"t": "curve", "pts": [[dx, 0.12], [dx, base + 0.02]], "col": "amber", "w": 3.0})
	out.append({"t": "label", "p": [clampf(dx, 0.12, 0.88), 0.08], "text": T("PRIMER_DEMANDL"), "col": "amber"})
	return out
