class_name PrimerDiagram
extends Control
## Draws a primer's diagram from data (PrimerData): primitives placed in a 0..1 box (x right, y down) inside this control, in the glass
## language (light hairlines on dark glass, sodium for what matters). Labels are at least 16 px. `prims` may be replaced live by a demo.

var prims: Array = []
const PAD := 14.0

static func col(name: String) -> Color:
	match name:
		"sodium": return GridTheme.SODIUM
		"teal", "live": return Color(0.40, 0.86, 0.84)
		"red": return Color(1.0, 0.52, 0.45)
		"hot": return Color(1.0, 0.50, 0.30)
		"amber": return GridTheme.WARN
		"blue": return Color(0.62, 0.78, 1.0)
		"dim": return GridTheme.G_DIM
	return GridTheme.G_TEXT

func _init(p: Array = []) -> void:
	prims = p
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func set_prims(p: Array) -> void: prims = p; queue_redraw()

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
	var base := at.y + fs * 0.35
	draw_string_outline(f, Vector2(x, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.02, 0.03, 0.05, 0.85))
	draw_string(f, Vector2(x, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.035, 0.06, 0.55))
	draw_rect(Rect2(Vector2.ZERO, size), GridTheme.HAIR, false, 1.0)
	for p in prims: _prim(p as Dictionary)

func _prim(p: Dictionary) -> void:
	var u := _u()
	var c := col(str(p.get("col", "text")))
	match str(p.get("t", "")):
		"wire":
			var pts := PackedVector2Array()
			for v in p.get("pts", []): pts.append(_pt(v))
			if pts.size() >= 2:
				var w := float(p.get("w", 3)) * u
				if str(p.get("col", "")) == "hot": draw_polyline(pts, Color(c, 0.25), w + 8.0 * u, true)
				draw_polyline(pts, Color(c, 0.9), w, true)
		"source":
			var a := _pt(p.p); var h := 30.0 * u
			draw_line(a + Vector2(-6 * u, -h * 0.5), a + Vector2(-6 * u, h * 0.5), GridTheme.G_TEXT, 3.0 * u)
			draw_line(a + Vector2(6 * u, -h * 0.3), a + Vector2(6 * u, h * 0.3), GridTheme.G_TEXT, 7.0 * u)
			_text(a + Vector2(-6 * u, -h * 0.5 - 12.0 * u), "+", GridTheme.SODIUM)
			_text(a + Vector2(0, h * 0.5 + 18.0 * u), str(p.get("label", "")), GridTheme.G_TEXT)
		"lamp":
			var a := _pt(p.p); var r := 15.0 * u; var g := clampf(float(p.get("glow", 0.0)), 0.0, 1.0)
			for k in 6: draw_circle(a, r * (1.0 + 0.55 * (6 - k)), Color(GridTheme.SODIUM, 0.06 * g))
			draw_circle(a, r, GridTheme.SODIUM.lerp(Color(0.25, 0.24, 0.22), 1.0 - g))
			draw_arc(a, r, 0.0, TAU, 32, GridTheme.G_TEXT, 1.5 * u, true)
			draw_line(a + Vector2(-r * 0.5, r * 0.2), a + Vector2(r * 0.5, r * 0.2), Color(0.1, 0.1, 0.1, 0.6), 1.5 * u)
			_text(a + Vector2(0, r + 18.0 * u), str(p.get("label", "")), GridTheme.G_TEXT)
		"house":
			var a := _pt(p.p); var s := 18.0 * u; var lit := bool(p.get("lit", true))
			var body := Rect2(a + Vector2(-s, -s * 0.6), Vector2(s * 2.0, s * 1.4))
			draw_rect(body, Color(0.30, 0.33, 0.38)); draw_rect(body, GridTheme.G_TEXT, false, 1.2 * u)
			draw_colored_polygon(PackedVector2Array([a + Vector2(-s * 1.2, -s * 0.6), a + Vector2(0, -s * 1.5), a + Vector2(s * 1.2, -s * 0.6)]), Color(0.55, 0.32, 0.26))
			var wc := GridTheme.SODIUM if lit else Color(0.12, 0.13, 0.16)
			draw_rect(Rect2(a + Vector2(-s * 0.7, -s * 0.2), Vector2(s * 0.5, s * 0.5)), wc); draw_rect(Rect2(a + Vector2(s * 0.2, -s * 0.2), Vector2(s * 0.5, s * 0.5)), wc)
		"arrow":
			var a := _pt(p.from); var b := _pt(p.to)
			var aw := float(p.get("w", 3.0)) * u
			_arrow(a, b, c, aw)
			_text((a + b) * 0.5 + Vector2(0, -12.0 * u - aw * 0.5 - 4.0), str(p.get("label", "")), c)
		"label":
			_text(_pt(p.p), str(p.get("text", "")), c)
		"bar":
			var a := _pt(p.p); var r := _box()
			var w := float(p.get("w", 0.06)) * r.size.x; var h := float(p.get("h", 0.5)) * r.size.y
			draw_rect(Rect2(a + Vector2(-w * 0.5, -h), Vector2(w, h)), Color(c, 0.85))
			_text(a + Vector2(0, 16.0 * u), str(p.get("label", "")), GridTheme.G_TEXT)
		"curve":
			var pts := PackedVector2Array()
			for v in p.get("pts", []): pts.append(_pt(v))
			if pts.size() >= 2: draw_polyline(pts, c, 3.0 * u, true)
		"axes":
			var rr: Array = p.r; var o := _pt([rr[0], float(rr[1]) + float(rr[3])]); var xe := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])]); var ye := _pt([rr[0], rr[1]])
			_arrow(o, xe, GridTheme.G_DIM, 1.5 * u); _arrow(o, ye, GridTheme.G_DIM, 1.5 * u)
			_text(xe + Vector2(-30.0 * u, 18.0 * u), str(p.get("x", "")), GridTheme.G_DIM)
			_text(ye + Vector2(0, -14.0 * u), str(p.get("y", "")), GridTheme.G_DIM)
		"sine":
			var rr: Array = p.r; var pts := PackedVector2Array(); var cyc := float(p.get("cycles", 2)); var ph := deg_to_rad(float(p.get("phase", 0)))
			for k in 97:
				var f := float(k) / 96.0
				pts.append(_pt([float(rr[0]) + f * float(rr[2]), float(rr[1]) + float(rr[3]) * 0.5 - 0.5 * float(rr[3]) * sin(TAU * cyc * f - ph)]))
			draw_polyline(pts, c, 2.5 * u, true)
		"phasor":
			var a := _pt(p.p); var L := float(p.get("len", 0.25)) * _box().size.y; var ang := deg_to_rad(float(p.get("deg", 0)))
			var b := a + Vector2(cos(ang), -sin(ang)) * L
			_arrow(a, b, c, 3.0 * u)
			_text(b + Vector2(cos(ang), -sin(ang)) * 18.0 * u, str(p.get("label", "")), c)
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
			draw_polyline(pts, GridTheme.SODIUM, 2.0 * u, true)
		"transformer":
			var a := _pt(p.p); var r := 14.0 * u
			draw_arc(a + Vector2(-r * 0.55, 0), r, 0.0, TAU, 32, GridTheme.G_TEXT, 2.0 * u, true); draw_arc(a + Vector2(r * 0.55, 0), r, 0.0, TAU, 32, GridTheme.G_TEXT, 2.0 * u, true)
		"breaker":
			var a := _pt(p.p); var s := 14.0 * u; var open := bool(p.get("open", false))
			draw_rect(Rect2(a - Vector2(s, s), Vector2(s, s) * 2.0), GridTheme.G_TEXT, false, 1.5 * u)
			if open: draw_line(a + Vector2(-s * 0.7, s * 0.4), a + Vector2(s * 0.6, -s * 0.6), col("red"), 2.5 * u)
			else: draw_line(a + Vector2(-s * 0.7, 0), a + Vector2(s * 0.7, 0), col("teal"), 2.5 * u)
		"box":
			var rr: Array = p.r; var a := _pt([rr[0], rr[1]]); var b := _pt([float(rr[0]) + float(rr[2]), float(rr[1]) + float(rr[3])])
			draw_rect(Rect2(a, b - a), Color(0.2, 0.24, 0.3, 0.9)); draw_rect(Rect2(a, b - a), GridTheme.G_TEXT, false, 1.2 * u)
			_text(Vector2((a.x + b.x) * 0.5, b.y + 16.0 * u), str(p.get("label", "")), GridTheme.G_TEXT)

func _arrow(a: Vector2, b: Vector2, c: Color, w: float) -> void:
	draw_line(a, b, c, w, true)
	var d := (b - a).normalized(); var n := Vector2(-d.y, d.x); var h := 5.0 * w
	draw_colored_polygon(PackedVector2Array([b, b - d * h + n * h * 0.55, b - d * h - n * h * 0.55]), c)

## Every label's screen rectangle (tests: inside the box and not overlapping).
func label_rects() -> Array:
	var out: Array = []
	var f := _font(); var fs := _fs(); var u := _u()
	for p in prims:
		var s := ""; var at := Vector2.ZERO
		match str(p.get("t", "")):
			"label": s = str(p.get("text", "")); at = _pt(p.p)
			"arrow": s = str(p.get("label", "")); at = (_pt(p.from) + _pt(p.to)) * 0.5 + Vector2(0, -12.0 * u - float(p.get("w", 3.0)) * u * 0.5 - 4.0)
			"source": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 15.0 * u + 18.0 * u)
			"lamp": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 15.0 * u + 18.0 * u)
			"box": s = str(p.get("label", "")); var rr: Array = p.r; at = Vector2(_pt([float(rr[0]) + float(rr[2]) * 0.5, 0]).x, _pt([0, float(rr[1]) + float(rr[3])]).y + 16.0 * u)
			"bar": s = str(p.get("label", "")); at = _pt(p.p) + Vector2(0, 16.0 * u)
		if s == "": continue
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var x := clampf(at.x - w * 0.5, 2.0, maxf(2.0, size.x - w - 2.0))
		out.append({"text": s, "rect": Rect2(x, at.y - fs * 0.6, w, fs * 1.2)})
	return out
