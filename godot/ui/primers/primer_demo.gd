class_name PrimerDemo
extends VBoxContainer
## A primer's live demonstration: a drawn picture that follows the engine, its controls (sliders and chips, pad and keyboard usable) and the
## engine's numbers as plain readouts. Every number comes from the engine's `primer` query (src/level/primer.ts); nothing is computed here
## except where to draw.
##   "cable": one lamp at the end of a two-core copper cable from the island's source; sliders for length and cross-section.
##   "volts": the same power down the same cable at several sending voltages; a chip per voltage.

var app: CbApp
var kind := ""
var pic: PrimerDiagram
var readout: Label
var stops: Dictionary = {}
var li := 3        ## cable: index into the length stops
var si := 2        ## cable: index into the size stops
var vi := 0        ## volts: index into the voltage stops
var last: Dictionary = {}   ## the engine's answer now on screen (tests read it)
var sliders: Array = []
var chips: Array = []

func setup(a: CbApp, k: String, pic_h: float) -> void:
	app = a; kind = k
	add_theme_constant_override("separation", 8)
	stops = app.b.q("primer", ["stops"])
	pic = PrimerDiagram.new(); pic.custom_minimum_size = Vector2(0, pic_h); pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; add_child(pic)
	match kind:
		"cable":
			li = mini(3, (stops.cable.lengthsM as Array).size() - 1); si = mini(2, (stops.cable.sizesMm2 as Array).size() - 1)
			sliders.append(_slider("PrimerLength", (stops.cable.lengthsM as Array).size(), li, func(v: int): li = v; refresh()))
			sliders.append(_slider("PrimerSize", (stops.cable.sizesMm2 as Array).size(), si, func(v: int): si = v; refresh()))
		"volts":
			var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8); add_child(row)
			row.add_child(PaperKit.lbl(T("PRIMER_SEND_V"), 17, "sans", PaperKit.INK))
			var vs: Array = stops.volts.voltsV
			for i in vs.size():
				var b := PaperKit.btn(T("PRIMER_V") % _n(float(vs[i]), 0), false, func(): vi = i; refresh(), 17)
				b.name = "PrimerVolt%d" % i; b.custom_minimum_size = Vector2(84, 44); row.add_child(b); chips.append(b)
	readout = PaperKit.lbl("", 18, "sans", PaperKit.INK, true); readout.name = "PrimerReadout"; add_child(readout)
	refresh()

static func T(key: String) -> String: return TranslationServer.translate(key)

static func _n(x: float, d: int) -> String:
	return ("%." + str(d) + "f") % x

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
			for i in chips.size(): (chips[i] as Button).modulate = Color(1, 1, 1, 1.0 if i == vi else 0.55)
			if bool(last.get("ok", false)):
				readout.text = T("PRIMER_VOLTS_OUT") % [_n(float(last.vSendV), 0), _n(float(last.iA), 2), _n(float(last.lossW), 1), _n(float(last.loadW), 0), _n(float(last.lossPct), 1)]
			else: readout.text = T("PRIMER_VOLTS_FAIL") % _n(v, 0)
			pic.set_prims(_volts_pic())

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
