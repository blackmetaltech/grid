class_name GridTheme
extends RefCounted
## GRID's own look (design/grid/UI.md "Palette" and "Type"): night-shift gear, not a SaaS dashboard. Tokens, fonts, StyleBox helpers and a Theme
## for every control under the GRID chrome. Nothing here knows the engine.

const NIGHT := Color("#0B1026")
const INK := Color("#141A33")
const SODIUM := Color("#FFC56B")
const SODIUM_DIM := Color("#B8894A")
const PAPER := Color("#EFE6CF")
const PAPER_INK := Color("#2A2418")
const METER_FACE := Color("#F3EEDF")
const COPPER := Color("#C8794A")
const LIVE := Color("#39E1FF")      ## physics only (power-flow ribbons); never chrome
const REACTIVE := Color("#FF4FD8")  ## physics only (Q overlay)
const WARN := Color("#FFB020")
const BAD := Color("#E5484D")
const GOOD := Color("#5BD69A")
const TEXT := Color("#ECE7DA")
const DIM := Color("#9C9A93")

const DIR := "res://ui/fonts/"
static var _files := {}
static var _fonts := {}

static func _file(n: String) -> Font:
	if _files.has(n): return _files[n]
	var f: Font = ThemeDB.fallback_font
	var p := DIR + n
	if ResourceLoader.exists(p):
		var r = load(p)
		if r is Font: f = r
	elif FileAccess.file_exists(p):   # fresh checkout, not imported yet: read the file directly
		var ff := FontFile.new()
		if ff.load_dynamic_font(p) == OK: f = ff
	_files[n] = f
	return f

static func _wght(base: Font, w: int) -> Font:
	var fv := FontVariation.new(); fv.base_font = base
	fv.variation_opentype = {((0x77 << 24) | (0x67 << 16) | (0x68 << 8) | 0x74): w}   # 'wght'
	return fv

## kind: "title" (Big Shoulders 800), "sans" (Plex Sans 400), "semi" (Plex Sans 600), "mono" (Plex Mono Medium)
static func font(kind: String) -> Font:
	if _fonts.has(kind): return _fonts[kind]
	var f: Font
	match kind:
		"title": f = _wght(_file("BigShouldersDisplay.ttf"), 800)
		"semi": f = _wght(_file("IBMPlexSans.ttf"), 600)
		"mono": f = _file("IBMPlexMono-Medium.ttf")
		_: f = _wght(_file("IBMPlexSans.ttf"), 400)
	_fonts[kind] = f
	return f

## Text size through the shell's own scaling rule (floor, content scale) so Settings > text size keeps working.
static func fs(n: int) -> int: return maxi(16, CbKit.fs(n))   # 1.9: the 16 px floor (the shell allows 13)

static var _ls := {}
static func settings(size: int, col: Color, kind := "sans") -> LabelSettings:
	size = fs(size)
	var k := "%s|%d|%s" % [kind, size, col.to_html()]
	if _ls.has(k): return _ls[k]
	var s := LabelSettings.new(); s.font = font(kind); s.font_size = size; s.font_color = col
	_ls[k] = s
	return s

## Recolours a label made by `label` (glass, 12-24). Its colour comes from its LabelSettings, which are shared, and a theme colour override does not reach them.
static func tint(l: Label, col: Color) -> void:
	if look2 and l.label_settings != null:
		if l.label_settings.font_color != col: l.label_settings = l.label_settings.duplicate(); l.label_settings.font_color = col
	else: l.add_theme_color_override("font_color", col)

static func label(text: String, size := 16, col: Color = TEXT, kind := "sans") -> Label:
	var l := Label.new(); l.text = text; l.label_settings = settings(size, col, kind)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# --- LOOK2: the engineer's instrument language (dark glass, hairline edges, thin luminous ticks). Set each refresh by GridChrome while the 3D view shows.
const GLASS := Color(0.03, 0.05, 0.08, 0.72)
const HAIR := Color(0.72, 0.82, 0.92, 0.28)
const G_TEXT := Color(0.90, 0.93, 0.96)
const G_DIM := Color(0.60, 0.66, 0.72)
const G_TICK := Color(0.82, 0.90, 0.97, 0.85)
static var look2 := false
static var charts_folded := false   ## 11-28b audit: V (or the chip under the job title) folds every chart and text card away, so the place fills the screen

## Dark glass panel: 1 px hairline, radius 4, a soft shadow under it.
static func glass_sb(alpha := 0.72, r := 4, pad := 12.0) -> StyleBoxFlat:
	# a soft shadow under the pane lifts it off the place behind it (the hairline alone is lost over a bright scene)
	var s := _sb(Color(GLASS, alpha), HAIR, r, 1, pad); s.anti_aliasing = true
	s.shadow_color = Color(0, 0, 0, 0.38); s.shadow_size = 10; s.shadow_offset = Vector2(0, 3)
	return s

## A tray cell in glass: fill as the caller chose it, hairline edge, sodium when lit.
## 12-19 interface pass: a cell that is not lit has no edge of its own (the pane around it is the one box); it keeps a faint wash so it still reads
## as something to press. Only the lit cell (chosen, armed or under the pointer) carries the sodium hairline.
static func glass_cell_sb(fill: Color, lit: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = fill; s.set_corner_radius_all(4)
	if lit: s.border_color = SODIUM; s.set_border_width_all(1)
	else: s.bg_color = Color(1, 1, 1, 0.045) if fill.a > 0.0 and fill.v < 0.4 else fill
	return s

## The glass look of paper chits (pin, budget tag): same call sites, only glass when look2 is on.
static func chit_sb(r := 4, pad := 16.0) -> StyleBoxFlat:
	return glass_sb(0.72, 4, pad) if look2 else paper_sb(r, pad)

## Ink colour for dial scales and chit text: dark on paper, light on glass.
static func face_ink() -> Color: return G_TICK if look2 else PAPER_INK
static func chit_bg() -> Color: return Color(0.05, 0.08, 0.12, 0.9) if look2 else PAPER
static func chit_tilt() -> float: return 0.0 if look2 else -1.6
static func chit_ink() -> Color: return G_TEXT if look2 else PAPER_INK
## Font kind for small labels in the skin: no Big Shoulders in LOOK2.
static func skin_font(kind: String) -> String: return ("sans" if kind == "title" or kind == "semi" else kind) if look2 else kind

## A quiet text link on glass (dim words, sodium under the pointer): what is secondary on a screen is words, not another box (12-19 interface pass).
static func link(text: String, cb: Callable, size := 16, col: Color = G_DIM) -> Button:
	var b := Button.new(); b.text = text; b.flat = true; b.focus_mode = Control.FOCUS_ALL; b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font("sans")); b.add_theme_font_size_override("font_size", fs(size))
	for k in ["font_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, col)
	b.add_theme_color_override("font_hover_color", SODIUM); b.add_theme_color_override("font_hover_pressed_color", SODIUM)
	b.add_theme_stylebox_override("focus", focus_sb())
	var e := StyleBoxEmpty.new(); e.content_margin_left = 6; e.content_margin_right = 6; e.content_margin_top = 4; e.content_margin_bottom = 4
	for k in ["normal", "hover", "pressed", "hover_pressed"]: b.add_theme_stylebox_override(k, e)
	b.custom_minimum_size = Vector2(0, maxf(30.0, CbLayout.tap() * 0.8))
	if cb.is_valid(): b.pressed.connect(cb)
	return b

## A list row on glass (12-19): not a box. A line with a faint wash under the pointer and the sodium ring on focus; `rule` closes it with a hairline.
static func flat_row(b: Button, h: float, rule := true) -> void:
	var n := StyleBoxFlat.new(); n.bg_color = Color(0, 0, 0, 0); n.border_color = Color(HAIR, 0.16); n.border_width_bottom = 1 if rule else 0
	n.content_margin_left = 8; n.content_margin_right = 8; n.set_corner_radius_all(0 if rule else 4)
	var hv := n.duplicate() as StyleBoxFlat; hv.bg_color = Color(1, 1, 1, 0.07)
	for k in ["normal", "disabled"]: b.add_theme_stylebox_override(k, n)
	for k in ["hover", "pressed", "hover_pressed"]: b.add_theme_stylebox_override(k, hv)
	b.add_theme_stylebox_override("focus", focus_sb())
	b.custom_minimum_size.y = maxf(h, CbLayout.tap())

## A button as one row of a card (12-23): its name at the left, a figure or a status word at the right, an optional dim line under the name. The whole row
## is the button; `on` lights its figure in sodium. The button's own text is emptied, its tooltip carries the full wording.
static func fig_row(b: Button, title: String, sub: String, fig: String, on := false, w := 0.0) -> void:
	b.text = ""; flat_row(b, 34.0 if sub == "" else 50.0)
	if w > 0.0: b.custom_minimum_size.x = w
	var hb := HBoxContainer.new(); hb.mouse_filter = Control.MOUSE_FILTER_IGNORE; hb.add_theme_constant_override("separation", 10); hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 8; hb.offset_right = -8; b.add_child(hb)
	var v := VBoxContainer.new(); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", -2); hb.add_child(v)
	for it in [[title, G_TEXT], [sub, G_DIM]]:
		if str(it[0]) == "": continue
		var l := label(str(it[0]), 16, it[1], "sans"); l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(l)
	var fl := label(fig, 16, SODIUM if on else G_TEXT, "sans"); fl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hb.add_child(fl)
	if on:   # on or bought: a sodium rule at the left, a wash, and the word itself (never colour alone)
		for k in ["normal", "disabled", "hover", "pressed", "hover_pressed"]:
			var ob := (b.get_theme_stylebox(k) as StyleBoxFlat).duplicate() as StyleBoxFlat; ob.bg_color = Color(SODIUM, 0.16 if k.begins_with("hover") else 0.10); ob.border_color = SODIUM; ob.border_width_left = 3; ob.border_width_bottom = 0; b.add_theme_stylebox_override(k, ob)
	b.tooltip_text = title + ((", " + sub) if sub != "" else "")

const KEEP_CAPS := ["AC", "AVR", "BESS", "CAIDI", "CB", "CT", "DC", "DOL", "EFC", "EI", "ENS", "FFR", "FFR,", "HV", "HVDC", "IDMT", "KA", "KV", "KVA", "LV", "MV", "MVA", "MW", "OCGT", "PV", "Q", "P", "RAS", "SAIDI", "SAIFI", "SCADA", "SI", "SLG", "SVC", "TCC", "THD", "TMS", "UFLS", "V", "VI", "VT", "WLC", "X"]
## Glass: a caption written in capitals reads as a sentence ("CANS PER PHASE" -> "Cans per phase"); abbreviations and units keep their letters.
static func calm(s: String) -> String:
	if s.length() < 4 or s != s.to_upper() and s.get_slice(" ", 0) != s.get_slice(" ", 0).to_upper(): return s
	var out := []
	for w in s.split(" "):
		var bare: String = w.trim_suffix(":").trim_suffix(",").trim_prefix("(").trim_suffix(")")
		out.append(w.to_lower() if bare.length() > 1 and bare == bare.to_upper() and bare != bare.to_lower() and not bare in KEEP_CAPS and not bare.to_int() > 0 else w)
	var j := " ".join(out)
	return j.left(1).to_upper() + j.substr(1)

## A folded block (12-19): a link that reads "title ▸"; a press shows `body` under it and the link reads "title ▾". `on_toggle` runs after each press
## (a sheet re-fits itself there). Returns the column {link, body}.
static func fold(title: String, body: Control, on_toggle := Callable(), open := false) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b := link(title + ("  ▾" if open else "  ▸"), Callable()); b.name = "Fold"; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	(b.get_theme_stylebox("normal") as StyleBoxEmpty).content_margin_left = 0
	body.visible = open; v.add_child(b); v.add_child(body)
	b.pressed.connect(func():
		body.visible = not body.visible; b.text = title + ("  ▾" if body.visible else "  ▸")
		if on_toggle.is_valid(): on_toggle.call())
	return v

static func _sb(bg: Color, edge: Color, r: int, bw: int, pad: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = edge; s.set_border_width_all(bw); s.set_corner_radius_all(r)
	s.content_margin_left = pad; s.content_margin_right = pad; s.content_margin_top = pad * 0.7; s.content_margin_bottom = pad * 0.7
	return s

static func ink_sb(alpha := 0.94, r := 8, pad := 12.0) -> StyleBoxFlat:
	if look2: return glass_sb(0.72 if alpha < 0.97 else 0.9, 4, pad)
	return _sb(Color(INK, alpha), Color(SODIUM_DIM, 0.35), r, 1, pad)

static func paper_sb(r := 4, pad := 16.0) -> StyleBoxFlat:
	var s := _sb(PAPER, Color(PAPER_INK, 0.35), r, 1, pad)
	s.shadow_color = Color(0, 0, 0, 0.35); s.shadow_size = 6; s.shadow_offset = Vector2(2, 3)
	return s

static func meter_face_sb(r := 10) -> StyleBoxFlat:
	if look2: return glass_sb(0.72, 4, 0.0)
	return _sb(METER_FACE, Color(NIGHT, 0.9), r, 4, 0.0)

## Sodium focus: a 3 px ring, the one accent the interface owns.
static func focus_sb() -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.draw_center = false; s.border_color = SODIUM; s.set_border_width_all(3); s.set_corner_radius_all(6); s.set_expand_margin_all(2)
	return s

static var _theme: Theme
## Default look of Labels, Buttons and friends under the GRID chrome: Plex Sans, GRID colours, sodium focus.
static func theme() -> Theme:
	if _theme != null: return _theme
	var t := Theme.new(); t.default_font = font("sans"); t.default_font_size = fs(16)
	t.set_font("normal_font", "RichTextLabel", font("sans")); t.set_font("bold_font", "RichTextLabel", font("semi")); t.set_font("mono_font", "RichTextLabel", font("mono"))
	t.set_color("default_color", "RichTextLabel", TEXT)
	t.set_color("font_color", "Label", TEXT)
	for c in ["Button", "LinkButton", "CheckBox", "OptionButton"]:
		t.set_font("font", c, font("semi")); t.set_font_size("font_size", c, fs(16))
		t.set_color("font_color", c, TEXT); t.set_color("font_hover_color", c, SODIUM); t.set_color("font_pressed_color", c, SODIUM)
		t.set_color("font_focus_color", c, SODIUM); t.set_stylebox("focus", c, focus_sb())
	var n := _sb(Color(INK, 0.9), Color(SODIUM_DIM, 0.5), 6, 1, 12.0); var h := _sb(Color(INK, 1.0).lightened(0.08), SODIUM, 6, 1, 12.0)
	var p := _sb(Color(SODIUM, 0.2), SODIUM, 6, 1, 12.0)
	t.set_stylebox("normal", "Button", n); t.set_stylebox("hover", "Button", h); t.set_stylebox("pressed", "Button", p); t.set_stylebox("hover_pressed", "Button", p)
	t.set_stylebox("disabled", "Button", _sb(Color(INK, 0.5), Color(DIM, 0.25), 6, 1, 12.0))
	t.set_stylebox("panel", "PanelContainer", ink_sb())
	_theme = t
	return t

static func apply(c: Control) -> void: c.theme = theme()
