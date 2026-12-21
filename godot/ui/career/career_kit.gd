class_name CareerKit
extends RefCounted
## Small shared pieces of the Career screens: the dark chrome buttons and chips, the loading / health colour ramps and the bridge calls. Display only.

static func T(key: String) -> String: return TranslationServer.translate(key)

const INKBG := Color("#10162E")
const CARD := Color(1, 1, 1, 0.055)

## 1.9 "night shift" look: the drawer and the info panel are paper (cream sheets, ink text), not dark dashboard panels. While `paper` is on,
## cards are paper, label colours map to inks of the same meaning and buttons are paper buttons. career_screen turns it on around the builds.
static var paper := false
const INK_GOOD := Color("#2F6B2A"); const INK_WARN := Color("#9A5A08"); const INK_BAD := Color("#A8321F"); const INK_AMBER := Color("#8A5208")

## Glass (the 3D look, GridTheme.look2): the Career is dark glass with hairline edges and light text, the same as the jobs list and the work order.
static func glass() -> bool:
	if GridTheme.look2: return true
	var a = CbKit.app   # the same test the jobs list uses: the 3D look is in the game (the title and the menus too, not only while the province shows)
	return a != null and is_instance_valid(a) and a.get("grid_world") != null and a.grid_world.look3d != null

static func ink(col: Color) -> Color:
	if glass():   # light inks stay light; the paper TEXT tone becomes the glass text tone
		return Color(GridTheme.G_TEXT, col.a) if Color(col, 1.0).is_equal_approx(GridTheme.TEXT) else col
	if not paper: return col
	var a := col.a
	var base: Color
	if col.is_equal_approx(Color(GridTheme.GOOD, a)) or col.r < 0.5 and col.g > 0.6 and col.b < 0.7: base = INK_GOOD
	elif col.is_equal_approx(Color(GridTheme.BAD, a)) or col.r > 0.8 and col.g < 0.45: base = INK_BAD
	elif col.is_equal_approx(Color(GridTheme.WARN, a)): base = INK_WARN
	elif col.is_equal_approx(Color(GridTheme.SODIUM, a)) or col.r > 0.8 and col.g > 0.5 and col.b < 0.45: base = INK_AMBER
	else: base = GridTheme.PAPER_INK
	return Color(base, clampf(0.55 + a * 0.45, 0.0, 1.0))   # faint light text becomes a lighter ink, never invisible on cream

static func lbl(text: String, size := 16, col: Color = GridTheme.TEXT, kind := "sans", wrap := false) -> Label:
	var l := GridTheme.label(text, size, ink(col), kind)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func sb(bg: Color, edge: Color, bw := 1, r := 6, padx := 12.0, pady := 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = edge; s.set_border_width_all(bw); s.set_corner_radius_all(r)
	s.content_margin_left = padx; s.content_margin_right = padx; s.content_margin_top = pady; s.content_margin_bottom = pady
	return s

## A button on the dark chrome: `primary` = sodium fill (the one action), otherwise an outlined ghost.
static func btn(text: String, primary: bool, cb: Callable, size := 16) -> Button:
	if glass(): return _glass_btn(text, primary, cb, size)
	if paper:   # paper buttons on the paper drawer (PaperKit: sodium for the one action, ink outline otherwise)
		var pb := PaperKit.btn(text, primary, cb, maxi(size, 16)); pb.custom_minimum_size.y = maxf(36.0, CbLayout.tap()); return pb
	var b := Button.new(); b.text = text; b.focus_mode = Control.FOCUS_ALL; b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", GridTheme.font("semi")); b.add_theme_font_size_override("font_size", GridTheme.fs(size))
	var fc: Color = GridTheme.NIGHT if primary else GridTheme.TEXT
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, fc)
	b.add_theme_color_override("font_disabled_color", Color(GridTheme.TEXT, 0.4))
	var padx := 14.0 if size >= 16 else 9.0
	if primary:
		b.add_theme_stylebox_override("normal", sb(GridTheme.SODIUM, Color("#8A5F1E"), 2, 6, padx, 6.0))
		b.add_theme_stylebox_override("hover", sb(GridTheme.SODIUM.lightened(0.18), Color("#8A5F1E"), 2, 6, padx, 6.0))
		b.add_theme_stylebox_override("pressed", sb(GridTheme.SODIUM.darkened(0.1), Color("#8A5F1E"), 2, 6, padx, 6.0))
	else:
		b.add_theme_stylebox_override("normal", sb(Color(1, 1, 1, 0.04), Color(GridTheme.SODIUM_DIM, 0.7), 1, 6, padx, 6.0))
		b.add_theme_stylebox_override("hover", sb(Color(1, 1, 1, 0.1), GridTheme.SODIUM, 1, 6, padx, 6.0))
		b.add_theme_stylebox_override("pressed", sb(Color(GridTheme.SODIUM, 0.2), GridTheme.SODIUM, 1, 6, padx, 6.0))
	b.add_theme_stylebox_override("disabled", sb(Color(1, 1, 1, 0.02), Color(GridTheme.DIM, 0.3), 1, 6, padx, 6.0))
	b.custom_minimum_size = Vector2(0, maxf(34.0, CbLayout.tap()))
	b.pressed.connect(cb)
	return b

## A button in glass: hairline ghost (sodium edge on hover and focus), the one action filled sodium.
static func _glass_btn(text: String, primary: bool, cb: Callable, size: int) -> Button:
	var b := Button.new(); b.text = text; b.focus_mode = Control.FOCUS_ALL; b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", GridTheme.font("semi")); b.add_theme_font_size_override("font_size", GridTheme.fs(size))
	var fc: Color = GridTheme.NIGHT if primary else GridTheme.G_TEXT
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, fc)
	b.add_theme_color_override("font_disabled_color", Color(GridTheme.G_TEXT, 0.4))
	var px := 14.0 if size >= 16 else 9.0
	var fills := [GridTheme.SODIUM, GridTheme.SODIUM.lightened(0.18), GridTheme.SODIUM.darkened(0.1)] if primary else [Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.1), Color(GridTheme.SODIUM, 0.2)]
	var edges := [GridTheme.SODIUM, GridTheme.SODIUM, GridTheme.SODIUM] if primary else [GridTheme.HAIR, GridTheme.SODIUM, GridTheme.SODIUM]
	for i in 3: b.add_theme_stylebox_override(["normal", "hover", "pressed"][i], sb(fills[i], edges[i], 1, 4, px, 6.0))
	b.add_theme_stylebox_override("focus", GridTheme.focus_sb())
	b.add_theme_stylebox_override("disabled", sb(Color(1, 1, 1, 0.02), Color(GridTheme.HAIR, 0.5), 1, 4, px, 6.0))
	b.custom_minimum_size = Vector2(0, maxf(34.0, CbLayout.tap()))
	b.pressed.connect(cb)
	return b

## A segmented chip: the chosen one is filled sodium. `cb` runs when an unchosen chip is pressed.
static func chip(text: String, on: bool, cb: Callable, size := 15) -> Button:
	var b := btn(text, on, cb, size)
	b.set_meta("selected", on)
	if glass():   # 12-19: the sodium fill is kept for the screen's one action; a chosen chip is sodium words in a hairline, the others plain dim words
		for k in ["font_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, GridTheme.SODIUM if on else GridTheme.G_DIM)
		b.add_theme_color_override("font_hover_color", GridTheme.SODIUM if on else GridTheme.G_TEXT)
		var on_sb := sb(Color(GridTheme.SODIUM, 0.10), Color(GridTheme.SODIUM, 0.85), 1, 4, 12.0, 3.0)
		b.add_theme_stylebox_override("normal", on_sb if on else sb(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 1, 4, 12.0, 3.0))
		b.add_theme_stylebox_override("hover", on_sb if on else sb(Color(1, 1, 1, 0.07), Color(0, 0, 0, 0), 1, 4, 12.0, 3.0))
		b.add_theme_stylebox_override("pressed", sb(Color(GridTheme.SODIUM, 0.18), Color(GridTheme.SODIUM, 0.85), 1, 4, 12.0, 3.0))
		b.custom_minimum_size.y = maxf(32.0, CbLayout.tap() * 0.8)
		return b
	b.add_theme_stylebox_override("normal", sb(GridTheme.SODIUM if on else Color(1, 1, 1, 0.04), GridTheme.SODIUM if on else (GridTheme.HAIR if glass() else Color(GridTheme.SODIUM_DIM, 0.6)), 1, 15, 14.0, 3.0))
	b.custom_minimum_size.y = maxf(32.0, CbLayout.tap() * 0.8)
	return b

## A card on glass: a faint fill, hairline edge, sodium when it is the live one.
## 12-19: a card inside the drawer is not a second box. It is a row closed by a hairline; the live one carries a sodium rule at its left and a faint wash.
static func glass_card_sb(lit: bool, padx := 12.0, pady := 8.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = Color(GridTheme.SODIUM, 0.06) if lit else Color(0, 0, 0, 0)
	s.border_color = GridTheme.SODIUM if lit else Color(GridTheme.HAIR, 0.16)
	if lit: s.border_width_left = 3
	else: s.border_width_bottom = 1
	s.content_margin_left = padx; s.content_margin_right = padx; s.content_margin_top = pady; s.content_margin_bottom = pady
	return s

static func card(parent: Control, edge := Color(0, 0, 0, 0)) -> VBoxContainer:
	var pc := PanelContainer.new()
	if glass(): pc.add_theme_stylebox_override("panel", glass_card_sb(edge.a > 0.0))
	elif paper: pc.add_theme_stylebox_override("panel", sb(GridTheme.PAPER, INK_AMBER if edge.a > 0.0 else Color(GridTheme.PAPER_INK, 0.3), 2 if edge.a > 0.0 else 1, 4, 14.0, 10.0))
	else: pc.add_theme_stylebox_override("panel", sb(CARD, edge if edge.a > 0.0 else Color(GridTheme.SODIUM_DIM, 0.35), 1, 8, 12.0, 8.0))
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; parent.add_child(pc)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); pc.add_child(v)
	return v

## Loading of a feeder, percent of rating: green under 70, amber to 100, red above.
## A quiet text link on glass (GridTheme.link): for what is secondary on a screen.
static func link(text: String, cb: Callable, size := 16, col: Color = GridTheme.G_DIM) -> Button: return GridTheme.link(text, cb, size, col)

static func load_col(pct: float) -> Color:
	if pct <= 70.0: return GridTheme.GOOD.lerp(Color("#C8E36A"), clampf(pct / 70.0, 0.0, 1.0) * 0.5)
	if pct <= 100.0: return Color("#C8E36A").lerp(GridTheme.WARN, clampf((pct - 70.0) / 30.0, 0.0, 1.0))
	return GridTheme.WARN.lerp(GridTheme.BAD, clampf((pct - 100.0) / 25.0, 0.0, 1.0))

## Health 1 (worn out) to 10 (new): red, amber, green.
static func health_col(h: float) -> Color:
	if h <= 4.0: return GridTheme.BAD.lerp(GridTheme.WARN, clampf((h - 1.0) / 3.0, 0.0, 1.0))
	return GridTheme.WARN.lerp(GridTheme.GOOD, clampf((h - 4.0) / 4.0, 0.0, 1.0))

static func num(x: float, d := 0) -> String: return CbKit.num(x, d)

## Index of a primary / feeder in the career dictionary, -1 when missing.
static func find_id(arr: Array, id: String) -> int:
	for i in arr.size():
		if str((arr[i] as Dictionary).get("id", "")) == id: return i
	return -1

## Focus a button on the next idle frame, unless its sheet is already gone.
static func focus_later(b: Control) -> void: _focus.bind(b).call_deferred()
static func _focus(b) -> void:
	if is_instance_valid(b) and (b as Control).is_inside_tree(): (b as Control).grab_focus()
