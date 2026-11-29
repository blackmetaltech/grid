class_name PrimerDiagram
extends Control
## Draws a primer's picture from data (PrimerData): primitives placed in a 0..1 box (x right, y down) inside this control, in the glass
## language (light hairlines on dark glass, sodium for what matters). Labels are at least 16 px.
## One picture per step (owner 11-30, "a popup with diagrams or demonstrations"; manager: each sentence has its picture):
##   a primitive may carry "s" (the first step it shows, default 0), "e" (the step it is gone at) and "at" ({"2": {"glow": 0.2}}: from step 2 on
##   these fields replace its own). A primitive that appears at the current step is drawn with a soft sodium halo that pulses, so the eye goes to
##   what the sentence is about. "flow" primitives move dots along their path: charge going round the loop. "rock": true makes them swing back and
##   forth in place instead ("amp": how far, in path lengths, default 0.04; "speed": swings per second): AC.
##   "area" {pts, col} is a translucent filled polygon (a share of energy in a graph); "lp" and "label" name it. "coil" {r, loops} draws a wire wound
##   into loops inside the rectangle r.
## `prims` may be replaced live by a demo (set_prims): then no step logic applies.

var base: Array = []      ## the primer's authored primitives (with s / e / at)
var prims: Array = []     ## the primitives drawn now (resolved for `step`)
var step := 0
var fresh: Array = []     ## indexes into `prims` that appear at this step (drawn highlighted)
var t := 0.0
const PAD := 14.0
const ELEMENTS := ["source", "lamp", "house", "box", "bar", "gen", "transformer", "breaker", "plant", "tower", "resistor", "tank", "battery", "switch"]

## One colour per role on every card and demo (pass 3, 11-30). A primitive's "col" names its role, never a hue; tests/primer_flow.gd fails on
## any other name and on a label whose words name one role but whose colour is another. "dash": true draws a line dashed and "faint": true
## at half strength: the same quantity in a second case (one circuit out, the evening, the upstream relay).
const ROLES := {
	"volt": Color("#FFD25E"),      ## voltage, push, drop, per unit, voltage profiles
	"amp": Color("#5ED8D4"),       ## current, moving charge
	"power": Color("#FF8A3D"),     ## active power, energy, heat and loss
	"reactive": Color("#E070FF"),  ## reactive power and reactance (the game's Q colour family)
	"freq": Color("#7FB8FF"),      ## frequency and shaft speed
	"bad": Color("#FF5A64"),       ## a fault, a trip, an overload, a failure
	"ok": Color("#6CD99A"),        ## inside limits, a spare path, cleared in time
	"limit": GridTheme.G_DIM,      ## ratings, bands, nominal levels (drawn dashed)
	"struct": GridTheme.G_TEXT,    ## wires, names and plain words
	"off": Color("#6B7480"),       ## de-energised, not yet decided
	"water": Color("#4FA3E0"),     ## the water picture of voltage only
	"s1": Color("#C5E36A"), "s2": Color("#FF9EC8"), "s3": Color("#D9B48A"),   ## identities that are not quantities: phase a / b / c, near / upstream device
}
## The roles a legend names (the physical quantities); the legend chip shows when two or more meet in one picture.
const LEGEND := {"volt": "voltage", "amp": "current", "power": "power", "reactive": "reactive power", "freq": "frequency"}

static func col(name: String) -> Color:
	return ROLES.get(name, GridTheme.G_TEXT)

func _init(p: Array = [], k := 0) -> void:
	base = p
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	set_step(k)

## Resolve the authored primitives for step `k` (static: tests use it to compare steps).
static func resolve(src: Array, k: int) -> Dictionary:
	var out: Array = []; var nw: Array = []
	for p0 in src:
		var p: Dictionary = p0
		var s := int(p.get("s", 0)); var e := int(p.get("e", 999))
		if k < s or k >= e: continue
		var q := p.duplicate()
		var at: Dictionary = p.get("at", {})
		var keys: Array = at.keys(); keys.sort_custom(func(a, b): return int(a) < int(b))
		for key in keys:
			if int(key) <= k: q.merge(at[key], true)
		q.erase("at")
		if s == k and k > 0: nw.append(out.size())
		elif (p.get("hi", []) as Array).has(k): nw.append(out.size())
		out.append(q)
	return {"prims": out, "fresh": nw}

func set_step(k: int) -> void:
	step = k
	var r := resolve(base, k)
	prims = r.prims; fresh = r.fresh; t = 0.0
	_animate()
	queue_redraw()

func set_prims(p: Array) -> void:
	base = p; prims = p; fresh = []; _animate(); queue_redraw()

func _animate() -> void:
	var moving := not fresh.is_empty()
	for p in prims: if str(p.get("t", "")) == "flow" and float(p.get("speed", 0.25)) != 0.0: moving = true
	set_process(moving)

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _box() -> Rect2: return Rect2(Vector2(PAD, PAD), size - Vector2(PAD, PAD) * 2.0)
func _pt(v) -> Vector2:
	var r := _box(); return r.position + Vector2(float(v[0]) * r.size.x, float(v[1]) * r.size.y)
func _u() -> float: return clampf(_box().size.y / 260.0, 0.7, 1.6)   # the drawing unit: symbols scale with the box height

func _font() -> Font: return GridTheme.font("sans")
func _fs() -> int: return GridTheme.fs(17)

func _text(at: Vector2, s: String, c: Color, centre := true) -> void:
	if s == "": return
	var f := _font(); var fs := _fs()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := at.x - w * 0.5 if centre else at.x
	x = clampf(x, 2.0, maxf(2.0, size.x - w - 2.0))
	var base_y := at.y + fs * 0.35
	draw_rect(Rect2(Vector2(x - 4.0, at.y - fs * 0.62), Vector2(w + 8.0, fs * 1.24)), Color(0.02, 0.035, 0.06, 0.82))   # art director 11-30: a plate, so a label never reads as sitting on a line
	draw_string_outline(f, Vector2(x, base_y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.02, 0.03, 0.05, 0.85))
	draw_string(f, Vector2(x, base_y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.035, 0.06, 0.86))   # pass 3: dense enough that nothing behind the card shows through the drawing
	draw_rect(Rect2(Vector2.ZERO, size), GridTheme.HAIR, false, 1.0)
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	for i in fresh: _halo(prims[i] as Dictionary, pulse)
	for p in prims: _prim(p as Dictionary)
	for p in prims:
		var lab := _label_of(p as Dictionary)
		if not lab.is_empty(): _text(lab.at, lab.text, lab.col)
		if str(p.get("t", "")) == "axes":
			var rr: Array = p.r; var u := _u()
			var xe := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])]); var ye := _pt([rr[0], rr[1]])
			_text(xe + Vector2(-30.0 * u, 18.0 * u), str(p.get("x", "")), GridTheme.G_DIM)
			_text(ye + Vector2(0, -14.0 * u), str(p.get("y", "")), GridTheme.G_DIM)

## A soft sodium glow behind a primitive that the current step introduces.
func _halo(p: Dictionary, pulse: float) -> void:
	var u := _u(); var c := Color(GridTheme.G_TICK, 0.08 + 0.12 * pulse)
	var pts := PackedVector2Array()
	match str(p.get("t", "")):
		"wire", "curve", "flow", "area":
			for v in p.get("pts", []): pts.append(_pt(v))
		"arrow": pts = PackedVector2Array([_pt(p.from), _pt(p.to)])
		"resistor": pts = PackedVector2Array([_pt(p.a), _pt(p.b)])
		"box", "tank", "axes", "sine", "coil":
			var rr: Array = p.r; var a := _pt([rr[0], rr[1]]); var b := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])])
			draw_rect(Rect2(a, b - a).grow(6.0 * u), Color(GridTheme.G_TICK, 0.3 + 0.4 * pulse), false, 2.0 * u); return   # an outline that pulses, not a slab
		"bar":
			var a := _pt(p.p); var r := _box(); var w := float(p.get("w", 0.06)) * r.size.x; var h := float(p.get("h", 0.5)) * r.size.y
			draw_rect(Rect2(a + Vector2(-w * 0.5, -h), Vector2(w, h)).grow(7.0 * u), c); return
		"phasor":
			var a := _pt(p.p); var L := float(p.get("len", 0.25)) * _box().size.y; var ang := deg_to_rad(float(p.get("deg", 0)))
			pts = PackedVector2Array([a, a + Vector2(cos(ang), -sin(ang)) * L])
		"label":
			var lab := _label_of(p)
			if not lab.is_empty():
				var w := _font().get_string_size(str(lab.text), HORIZONTAL_ALIGNMENT_LEFT, -1, _fs()).x
				draw_rect(Rect2(lab.at - Vector2(w * 0.5 + 8.0, _fs() * 0.8), Vector2(w + 16.0, _fs() * 1.6)), Color(GridTheme.G_TICK, 0.3 + 0.4 * pulse), false, 2.0 * u)
			return
		_:
			if p.has("p"): draw_circle(_pt(p.p), 34.0 * u, c)
			return
	if pts.size() >= 2: draw_polyline(pts, c, 18.0 * u, true)

func _prim(p: Dictionary) -> void:
	var u := _u()
	var c := col(str(p.get("col", "struct")))
	if bool(p.get("faint", false)): c.a = 0.5
	match str(p.get("t", "")):
		"wire":
			var pts := PackedVector2Array()
			for v in p.get("pts", []): pts.append(_pt(v))
			if pts.size() >= 2:
				var w := float(p.get("w", 3)) * u
				if str(p.get("col", "")) == "power": draw_polyline(pts, Color(c, 0.25 * c.a), w + 8.0 * u, true)   # a hot wire glows
				if bool(p.get("dash", false)): _dashed(pts, Color(c, 0.9 * c.a), w, 9.0 * u)
				else: draw_polyline(pts, Color(c, 0.9 * c.a), w, true)
		"flow":
			# dots moving along the path: charge flowing (speed in path lengths per second; 0 draws them still, a minus sign runs backwards)
			var pts := PackedVector2Array()
			for v in p.get("pts", []): pts.append(_pt(v))
			if pts.size() < 2: return
			var lens: Array = [0.0]
			for i in range(1, pts.size()): lens.append(float(lens[i - 1]) + pts[i - 1].distance_to(pts[i]))
			var total: float = lens[lens.size() - 1]
			if total <= 0.0: return
			var n := int(p.get("n", 10)); var sp := float(p.get("speed", 0.25)); var r := float(p.get("r", 4.0)) * u
			var rock := bool(p.get("rock", false)); var amp := float(p.get("amp", 0.04))
			for k in n:
				var f := fposmod(float(k) / float(n) + t * sp, 1.0) * total
				if rock: f = clampf((float(k) + 0.5) / float(n) + amp * sin(t * sp * TAU), 0.0, 1.0) * total
				var j := 1
				while j < pts.size() - 1 and float(lens[j]) < f: j += 1
				var seg: float = float(lens[j]) - float(lens[j - 1])
				var at := pts[j - 1].lerp(pts[j], 0.0 if seg <= 0.0 else (f - float(lens[j - 1])) / seg)
				draw_circle(at, r, c)
		"source":
			var a := _pt(p.p); var h := 30.0 * u
			draw_line(a + Vector2(-6 * u, -h * 0.5), a + Vector2(-6 * u, h * 0.5), GridTheme.G_TEXT, 3.0 * u)
			draw_line(a + Vector2(6 * u, -h * 0.3), a + Vector2(6 * u, h * 0.3), GridTheme.G_TEXT, 7.0 * u)
		"battery":
			var a := _pt(p.p); var h := 30.0 * u
			for k in 2:
				var dx := float(k) * 16.0 * u - 8.0 * u
				draw_line(a + Vector2(dx - 4 * u, -h * 0.5), a + Vector2(dx - 4 * u, h * 0.5), GridTheme.G_TEXT, 3.0 * u)
				draw_line(a + Vector2(dx + 4 * u, -h * 0.3), a + Vector2(dx + 4 * u, h * 0.3), GridTheme.G_TEXT, 7.0 * u)
		"switch":
			var a := _pt(p.p); var s := 16.0 * u; var open := bool(p.get("open", false))
			draw_circle(a + Vector2(-s, 0), 3.0 * u, GridTheme.G_TEXT); draw_circle(a + Vector2(s, 0), 3.0 * u, GridTheme.G_TEXT)
			var tip := a + (Vector2(s * 0.8, -s * 0.9) if open else Vector2(s, 0))
			draw_line(a + Vector2(-s, 0), tip, col("bad") if open else col("ok"), 3.0 * u, true)
		"lamp":
			var a := _pt(p.p); var r := 15.0 * u; var g := clampf(float(p.get("glow", 0.0)), 0.0, 1.0)
			for k in 6: draw_circle(a, r * (1.0 + 0.55 * (6 - k)), Color(GridTheme.SODIUM, 0.06 * g))
			draw_circle(a, r, GridTheme.SODIUM.lerp(Color(0.25, 0.24, 0.22), 1.0 - g))
			draw_arc(a, r, 0.0, TAU, 32, GridTheme.G_TEXT, 1.5 * u, true)
			var k := r * 0.7 * 0.7071   # the lamp symbol: a circle with a cross (a dash read as a minus sign)
			draw_line(a + Vector2(-k, -k), a + Vector2(k, k), Color(0.1, 0.1, 0.1, 0.7), 1.5 * u); draw_line(a + Vector2(-k, k), a + Vector2(k, -k), Color(0.1, 0.1, 0.1, 0.7), 1.5 * u)
		"house":
			var a := _pt(p.p); var s := 18.0 * u; var lit := bool(p.get("lit", true))
			var body := Rect2(a + Vector2(-s, -s * 0.6), Vector2(s * 2.0, s * 1.4))
			draw_rect(body, Color(0.30, 0.33, 0.38)); draw_rect(body, GridTheme.G_TEXT, false, 1.2 * u)
			draw_colored_polygon(PackedVector2Array([a + Vector2(-s * 1.2, -s * 0.6), a + Vector2(0, -s * 1.5), a + Vector2(s * 1.2, -s * 0.6)]), Color(0.55, 0.32, 0.26))
			var wc := GridTheme.SODIUM if lit else Color(0.12, 0.13, 0.16)
			draw_rect(Rect2(a + Vector2(-s * 0.7, -s * 0.2), Vector2(s * 0.5, s * 0.5)), wc); draw_rect(Rect2(a + Vector2(s * 0.2, -s * 0.2), Vector2(s * 0.5, s * 0.5)), wc)
		"arrow":
			var a := _pt(p.from); var b := _pt(p.to)
			_arrow(a, b, c, float(p.get("w", 3.0)) * u)
		"label":
			pass   # drawn with the other labels, on top
		"bar":
			var a := _pt(p.p); var r := _box()
			var w := float(p.get("w", 0.06)) * r.size.x; var h := float(p.get("h", 0.5)) * r.size.y
			draw_rect(Rect2(a + Vector2(-w * 0.5, -h), Vector2(w, h)), Color(c, 0.85))
		"curve":
			var pts := PackedVector2Array()
			for v in p.get("pts", []): pts.append(_pt(v))
			if pts.size() >= 2:
				if bool(p.get("dash", false)): _dashed(pts, c, float(p.get("w", 2.5)) * u, 9.0 * u)
				else: draw_polyline(pts, c, float(p.get("w", 3.0)) * u, true)
		"axes":
			var rr: Array = p.r; var o := _pt([rr[0], float(rr[1]) + float(rr[3])]); var xe := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])]); var ye := _pt([rr[0], rr[1]])
			_arrow(o, xe, GridTheme.G_DIM, 1.5 * u); _arrow(o, ye, GridTheme.G_DIM, 1.5 * u)
		"sine":
			var rr: Array = p.r; var pts := PackedVector2Array(); var cyc := float(p.get("cycles", 2)); var ph := deg_to_rad(float(p.get("phase", 0)))
			var amp := float(p.get("amp", 1.0))
			for k in 97:
				var f := float(k) / 96.0
				pts.append(_pt([float(rr[0]) + f * float(rr[2]), float(rr[1]) + float(rr[3]) * 0.5 - 0.5 * amp * float(rr[3]) * sin(TAU * cyc * f - ph)]))
			draw_polyline(pts, c, 2.5 * u, true)
		"phasor":
			var a := _pt(p.p); var L := float(p.get("len", 0.25)) * _box().size.y; var ang := deg_to_rad(float(p.get("deg", 0)))
			_arrow(a, a + Vector2(cos(ang), -sin(ang)) * L, c, 3.0 * u)
		"area":
			var pts := PackedVector2Array()
			for v in p.get("pts", []): pts.append(_pt(v))
			if pts.size() >= 3 and not Geometry2D.triangulate_polygon(pts).is_empty():
				draw_colored_polygon(pts, Color(c, 0.38))
				pts.append(pts[0]); draw_polyline(pts, Color(c, 0.8), 1.5 * u, true)
		"coil":
			# a wire wound into loops (a prolate cycloid) across the rectangle r
			var rr: Array = p.r; var a := _pt([rr[0], rr[1]]); var b := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])])
			var n := maxi(1, int(p.get("loops", 5))); var rad := (b.y - a.y) * 0.5; var pitch := (b.x - a.x - 2.0 * rad) / (float(n) * TAU)
			var pts := PackedVector2Array()
			for k in n * 24 + 1:
				var th := TAU * float(k) / 24.0
				pts.append(Vector2(a.x + rad + pitch * th - rad * sin(th), a.y + rad - rad * cos(th)))
			draw_polyline(pts, c, 2.5 * u, true)
		"tower":
			var a := _pt(p.p); var h := 44.0 * u
			draw_polyline(PackedVector2Array([a + Vector2(-12 * u, 0), a + Vector2(0, -h), a + Vector2(12 * u, 0)]), GridTheme.G_TEXT, 2.0 * u)
			draw_line(a + Vector2(-14 * u, -h * 0.75), a + Vector2(14 * u, -h * 0.75), GridTheme.G_TEXT, 2.0 * u)
		"plant":
			var a := _pt(p.p); var s := 20.0 * u
			draw_rect(Rect2(a + Vector2(-s, -s), Vector2(s * 2.0, s)), Color(0.36, 0.38, 0.42)); draw_rect(Rect2(a + Vector2(s * 0.3, -s * 2.0), Vector2(s * 0.45, s)), Color(0.45, 0.46, 0.5))
			draw_rect(Rect2(a + Vector2(-s, -s), Vector2(s * 2.0, s)), GridTheme.G_TEXT, false, 1.2 * u)
		"gen":
			var a := _pt(p.p); var r := 18.0 * u
			draw_arc(a, r, 0.0, TAU, 32, GridTheme.G_TEXT, 2.0 * u, true)
			var pts := PackedVector2Array()
			for k in 21: var f := float(k) / 20.0; pts.append(a + Vector2((f - 0.5) * r * 1.2, -sin(f * TAU) * r * 0.35))
			draw_polyline(pts, col("volt"), 2.0 * u, true)
		"transformer":
			var a := _pt(p.p); var r := 19.0 * u
			draw_line(a + Vector2(0, -r * 1.25), a + Vector2(0, r * 1.25), GridTheme.G_DIM, 2.0 * u)   # the shared iron core
			draw_arc(a + Vector2(-r * 0.55, 0), r, 0.0, TAU, 32, GridTheme.G_TEXT, 2.0 * u, true); draw_arc(a + Vector2(r * 0.55, 0), r, 0.0, TAU, 32, GridTheme.G_TEXT, 2.0 * u, true)
		"breaker":
			var a := _pt(p.p); var s := 14.0 * u; var open := bool(p.get("open", false))
			draw_rect(Rect2(a - Vector2(s, s), Vector2(s, s) * 2.0), GridTheme.G_TEXT, false, 1.5 * u)
			if open: draw_line(a + Vector2(-s * 0.7, s * 0.4), a + Vector2(s * 0.6, -s * 0.6), col("bad"), 2.5 * u)
			else: draw_line(a + Vector2(-s * 0.7, 0), a + Vector2(s * 0.7, 0), col("ok"), 2.5 * u)
		"box":
			var rr: Array = p.r; var a := _pt([rr[0], rr[1]]); var b := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])])
			draw_rect(Rect2(a, b - a), Color(0.2, 0.24, 0.3, 0.9)); draw_rect(Rect2(a, b - a), GridTheme.G_TEXT, false, 1.2 * u)
		"tank":
			# a tank of water filled to `fill` (0..1): the water picture of voltage (height is push)
			var rr: Array = p.r; var a := _pt([rr[0], rr[1]]); var b := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])])
			var f := clampf(float(p.get("fill", 0.5)), 0.0, 1.0); var top := b.y - (b.y - a.y) * f
			draw_rect(Rect2(Vector2(a.x, top), Vector2(b.x - a.x, b.y - top)), Color(col("water"), 0.55))
			draw_polyline(PackedVector2Array([a, Vector2(a.x, b.y), b, Vector2(b.x, a.y)]), GridTheme.G_TEXT, 1.5 * u, true)
		"resistor":
			var a := _pt(p.a); var b := _pt(p.b); var d := b - a; var n := Vector2(-d.y, d.x).normalized() * 7.0 * u
			var pts := PackedVector2Array([a, a + d * 0.2])
			for k in 6: pts.append(a + d * (0.25 + 0.1 * k) + (n if k % 2 == 0 else -n))
			pts.append(a + d * 0.8); pts.append(b)
			draw_polyline(pts, c if p.has("col") else GridTheme.G_TEXT, 2.5 * u, true)

## A dashed polyline (dashes follow the bends). The phase carries over the bends; a dash shorter than half a pixel ends the stretch, so float
## rounding can never stall the walk (pass 3: an early version looped for ever there and filled the memory).
func _dashed(pts: PackedVector2Array, c: Color, w: float, dash: float) -> void:
	var gap := dash * 0.7; var dsh := maxf(2.0, dash)
	var on := true; var left := dsh
	for i in range(1, pts.size()):
		var a := pts[i - 1]; var b := pts[i]; var L := a.distance_to(b)
		if L < 0.5: continue
		var d := 0.0; var guard := 0
		while d < L - 0.01 and guard < 4096:
			guard += 1
			var e := minf(L, d + maxf(0.5, left))
			if on: draw_line(a.lerp(b, d / L), a.lerp(b, e / L), c, w, true)
			left -= e - d; d = e
			if left <= 0.5: on = not on; left = dsh if on else maxf(2.0, gap)

func _arrow(a: Vector2, b: Vector2, c: Color, w: float) -> void:
	draw_line(a, b, c, w, true)
	var d := (b - a).normalized(); var n := Vector2(-d.y, d.x); var h := 5.0 * w
	draw_colored_polygon(PackedVector2Array([b, b - d * h + n * h * 0.55, b - d * h - n * h * 0.55]), c)

## Where a primitive's label goes and in which colour ({} when it has none). "lp" ([x, y] in the box) moves any label.
func _label_of(p: Dictionary) -> Dictionary:
	var u := _u(); var s := ""; var at := Vector2.ZERO; var c := GridTheme.G_TEXT
	var pc := col(str(p.get("col", "struct")))
	if bool(p.get("faint", false)): pc = pc.lerp(GridTheme.G_DIM, 0.35)
	match str(p.get("t", "")):
		"label": s = str(p.get("text", "")); at = _pt(p.p); c = pc
		"arrow": s = str(p.get("label", "")); at = (_pt(p.from) + _pt(p.to)) * 0.5 + Vector2(0, -12.0 * u - float(p.get("w", 3.0)) * u * 0.5 - 4.0); c = pc
		"source", "battery", "lamp": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 33.0 * u)
		"switch": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 24.0 * u)
		"house": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 30.0 * u)
		"gen": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 34.0 * u)
		"transformer": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 36.0 * u)
		"breaker": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 30.0 * u)
		"plant": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 16.0 * u)
		"tower": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 16.0 * u)
		"resistor": s = str(p.get("label", "")); at = (_pt(p.a) + _pt(p.b)) * 0.5 + Vector2(0, -22.0 * u)
		"box", "tank": s = str(p.get("label", "")); var rr: Array = p.r; at = Vector2(_pt([float(rr[0]) + float(rr[2]) * 0.5, 0]).x, _pt([0, float(rr[1]) + float(rr[3])]).y + 16.0 * u)
		"bar": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 16.0 * u)
		"phasor":
			s = str(p.get("label", "")); var ang := deg_to_rad(float(p.get("deg", 0))); var L := float(p.get("len", 0.25)) * _box().size.y
			at = _pt(p.p) + Vector2(cos(ang), -sin(ang)) * (L + 18.0 * u); c = pc
		"flow", "wire", "curve", "area": s = str(p.get("label", "")); c = pc
		"axes":
			return {}   # axis names: see axis_labels()
	if s == "": return {}
	if p.has("lp"): at = _pt(p.lp)
	elif str(p.get("t", "")) in ["flow", "wire", "curve", "area"]: return {}   # a line's label needs an explicit place
	return {"text": s, "at": at, "col": c}

## Every label's screen rectangle (tests: inside the box and not overlapping), axis names included.
func label_rects() -> Array:
	var out: Array = []
	var f := _font(); var fs := _fs(); var u := _u()
	var items: Array = []
	for p in prims:
		var lab := _label_of(p as Dictionary)
		if not lab.is_empty(): items.append(lab)
		if str(p.get("t", "")) == "axes":
			var rr: Array = p.r
			var xe := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])]); var ye := _pt([rr[0], rr[1]])
			items.append({"text": str(p.get("x", "")), "at": xe + Vector2(-30.0 * u, 18.0 * u)})
			items.append({"text": str(p.get("y", "")), "at": ye + Vector2(0, -14.0 * u)})
	for it in items:
		var s := str(it.text)
		if s == "": continue
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var x := clampf(float(it.at.x) - w * 0.5, 2.0, maxf(2.0, size.x - w - 2.0))
		out.append({"text": s, "rect": Rect2(x, float(it.at.y) - fs * 0.6, w, fs * 1.2)})
	return out

## Every element in the picture (source, lamp, house, box...) that has no name (tests: label every element).
static func unlabelled(src: Array) -> Array:
	var out: Array = []
	for p in src:
		if str(p.get("t", "")) in ELEMENTS and str(p.get("label", "")) == "" and not bool(p.get("named", false)): out.append(str(p.get("t", "")))
	return out

## The quantity roles in `list` (prims), in legend order: the legend chip names them when two or more meet.
static func legend_roles(list: Array) -> Array:
	var seen := {}
	for p in list: seen[str((p as Dictionary).get("col", ""))] = true
	var out: Array = []
	for r in LEGEND: if seen.has(r): out.append(r)
	return out

## Fill `row` with the legend chip for `list` (a swatch and the role's name per quantity); empty when fewer than two quantities meet.
static func fill_legend(row: HBoxContainer, list: Array) -> void:
	for c in row.get_children(): row.remove_child(c); c.queue_free()
	var rs := legend_roles(list)
	if rs.size() < 2: return
	for r in rs:
		var sw := ColorRect.new(); sw.color = col(r); sw.custom_minimum_size = Vector2(14, 14); sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER; sw.name = "Swatch_" + r; row.add_child(sw)
		var l := Label.new(); l.text = str(LEGEND[r]); l.name = "Legend_" + r
		l.add_theme_font_override("font", GridTheme.font("sans")); l.add_theme_font_size_override("font_size", 16); l.add_theme_color_override("font_color", col(r))
		row.add_child(l)

## A legend row (fixed height, so the card does not jump when the chip comes and goes).
static func legend_row() -> HBoxContainer:
	var row := HBoxContainer.new(); row.name = "PrimerLegend"; row.add_theme_constant_override("separation", 6); row.custom_minimum_size.y = 22
	row.alignment = BoxContainer.ALIGNMENT_END; row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row
