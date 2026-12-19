class_name GridOnboard
extends RefCounted
## The first-run explainer (docs/ONBOARDING.md). The owner's first phone build of a sister game: "the game begins too abruptly ... give context on what
## is going on and how to play, so the player can build a model in their head, and only then can they play". GRID opened a new save straight on the
## prologue's work order: a job, before anyone had said what the game is. Six short pages now come first: what GRID is, what a job is, what the hands
## do, how to read the screen, how to move the view (the touch words on a touch screen), and where help is. Once per save (GridSettings "intro"),
## before the first job loads; again any time from "How to play" on the title and in the pause menu. Every page has Skip; Esc and Android's Back skip.
## The per-job context stays where it was: the work order of each job and the idea cards (ui/primers).
## The card names no shell class: tests/touch/touch_test.gd runs it without core.

const KEY := "intro"
static var card: Card = null

static func T(k: String) -> String: return TranslationServer.translate(k)

## Off by itself in test and capture runs (they see the screens they always saw); GRID_ONBOARD=1 forces it on, =0 off.
static func auto() -> bool:
	var v := OS.get_environment("GRID_ONBOARD")
	if v != "": return v != "0"
	if DisplayServer.get_name() == "headless": return false
	for k in ["CB_SMOKE", "CB_SHOT", "CB_SHOT_DIR", "CB_LEVEL", "CB_SEQ", "CB_CAM", "CB_CAREER", "CB_LOAD_TIME", "CB_PRIMERFLOW", "CB_TEXTAUDIT", "CB_AUTOSTART"]:
		if OS.has_environment(k): return false
	return true

static func is_touch() -> bool: return GridMobile.is_mobile() or DisplayServer.is_touchscreen_available()

## The pages: [{k: kicker, t: title, b: body}]. No page over 75 words.
static func pages(touch: bool) -> Array:
	GridUi.load_strings()
	var out: Array = []
	for i in range(1, 7):
		var body := "ONB_%d_B" % i
		if i == 5 and touch: body = "ONB_5_B_TOUCH"
		out.append({"k": T("ONB_KICKER"), "t": T("ONB_%d_T" % i), "b": T(body)})
	return out

static func is_open() -> bool: return card != null and is_instance_valid(card) and not card.done

## Before the first job of a save: the introduction, then `go`. True when the card was shown (`go` runs when it closes).
static func gate(app: Node, go: Callable) -> bool:
	if not auto() or GridSettings.seen(KEY): go.call(); return false
	open(app, func(_skipped: bool): GridSettings.mark_seen(KEY); go.call())
	return true

static func open(app: Node, on_done := Callable()) -> Card:
	if is_open(): return card
	card = Card.new()
	card.pages = pages(is_touch())
	card.safe_fn = func() -> Rect2: return safe_rect(app)
	if on_done.is_valid(): card.finished.connect(on_done)
	app.get_tree().root.add_child(card)
	return card

## Where the card may be: the shell's UI root (inset by the safe area, repaired by GridSafe) or, without one, the kit's safe rectangle.
static func safe_rect(app: Node) -> Rect2:
	var r = app.get("root") if app != null else null
	if r is Control and (r as Control).is_inside_tree() and (r as Control).size.x > 8.0: return (r as Control).get_global_rect()
	var b := GridMobile.bm()
	if b != null and b.is_inside_tree(): return b.safe_rect()
	return (Engine.get_main_loop() as SceneTree).root.get_visible_rect()

## The card: pages with Skip, Back and Next inside the safe rectangle. Nothing under it can be touched. The keys never scroll: only the text does,
## and only where a page is taller than the screen.
class Card extends CanvasLayer:
	signal finished(skipped: bool)
	const PAD := 12.0
	var pages: Array = []
	var index := 0
	var done := false
	var safe_fn := Callable()
	var host: Control
	var panel: PanelContainer
	var kicker: Label
	var title: Label
	var scroll: ScrollContainer
	var body: Label
	var count: Label
	var skip_btn: Button
	var back_btn: Button
	var next_btn: Button
	var _t := 0.0
	var _last := Rect2()

	func _init() -> void: layer = 100; name = "GridOnboard"

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		add_to_group("bm_back_modal")   # BM.GROUP_BACK: Android's Back comes here first (bm_back below)
		host = Control.new(); host.name = "Host"; host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); host.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(host)
		var dim := ColorRect.new(); dim.name = "Scrim"; dim.color = Color(GridTheme.NIGHT, 0.82); dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; host.add_child(dim)
		panel = PanelContainer.new(); panel.name = "Panel"; panel.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.add_theme_stylebox_override("panel", GridTheme._sb(Color(GridTheme.INK, 0.98), Color(GridTheme.SODIUM_DIM, 0.8), 10, 1, 18.0)); host.add_child(panel)
		var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 8); panel.add_child(vb)
		kicker = GridTheme.label("", 16, GridTheme.SODIUM, "semi"); kicker.name = "Kicker"; vb.add_child(kicker)  # lint-ok
		title = GridTheme.label("", 30, GridTheme.TEXT, "title"); title.name = "Title"; title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(title)  # lint-ok
		scroll = ScrollContainer.new(); scroll.name = "Scroll"; scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; vb.add_child(scroll)
		body = GridTheme.label("", 20, GridTheme.TEXT, "sans"); body.name = "Body"; body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(body)  # lint-ok
		var row := HBoxContainer.new(); row.name = "Keys"; row.add_theme_constant_override("separation", 10); vb.add_child(row)
		skip_btn = _key("ONB_SKIP", false, func(): close(true)); skip_btn.name = "Skip"; row.add_child(skip_btn)
		count = GridTheme.label("", 16, GridTheme.DIM, "sans"); count.name = "Count"; count.size_flags_horizontal = Control.SIZE_EXPAND_FILL; count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; row.add_child(count)  # lint-ok
		back_btn = _key("ONB_BACK", false, func(): go(index - 1)); back_btn.name = "Back"; row.add_child(back_btn)
		next_btn = _key("ONB_NEXT", true, func(): go(index + 1)); next_btn.name = "Next"; row.add_child(next_btn)
		go(0)

	func key_h() -> float: return maxf(48.0, GridMobile.tap(host))   # 48 dp on a phone or tablet, never under 48 px

	func _key(k: String, main: bool, cb: Callable) -> Button:
		var b := Button.new(); b.text = GridOnboard.T(k); b.focus_mode = Control.FOCUS_ALL; b.set_meta("tap_free", true)   # sized here, in dp
		b.add_theme_font_override("font", GridTheme.font("semi")); b.add_theme_font_size_override("font_size", GridTheme.fs(18))
		var sb := GridTheme._sb(Color(GridTheme.SODIUM, 0.95) if main else Color(GridTheme.NIGHT, 0.9), GridTheme.SODIUM if main else Color(GridTheme.SODIUM_DIM, 0.7), 8, 1, 10.0)
		for st in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, sb)
		b.add_theme_stylebox_override("focus", GridTheme._sb(Color(0, 0, 0, 0), GridTheme.TEXT, 8, 2, 10.0))
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, GridTheme.NIGHT if main else GridTheme.TEXT)
		b.pressed.connect(cb)
		return b

	func go(i: int) -> void:
		if done: return
		if i >= pages.size(): close(false); return
		index = clampi(i, 0, pages.size() - 1)
		var p: Dictionary = pages[index]
		kicker.text = str(p.k); title.text = str(p.t); body.text = str(p.b)
		count.text = GridOnboard.T("ONB_PAGE") % [index + 1, pages.size()]
		back_btn.disabled = index == 0; back_btn.modulate.a = 0.4 if index == 0 else 1.0
		next_btn.text = GridOnboard.T("ONB_GO") if index == pages.size() - 1 else GridOnboard.T("ONB_NEXT")
		scroll.scroll_vertical = 0
		_last = Rect2(); place()
		if next_btn.is_inside_tree(): next_btn.grab_focus.call_deferred()

	## Inside the safe rectangle, centred, as tall as the page needs and no taller than the room. Read again while the card is up: a late inset or a
	## turned phone moves it.
	func place() -> void:
		var view := host.get_viewport_rect()
		var safe: Rect2 = safe_fn.call() if safe_fn.is_valid() else view
		safe = safe.intersection(view) if safe.intersects(view) else view
		var room := safe.grow(-PAD)
		var kh := key_h()
		for b in [skip_btn, back_btn, next_btn]: b.custom_minimum_size = Vector2(kh * 1.4, kh)
		# text for a hand as well: 16 sp body at least, whatever the shell's scale makes of a pixel (the kit's dp says)
		var sp := GridMobile.dp_in(host, 1.0) if GridMobile.is_mobile() else 0.0
		for it in [[kicker, 16, 13.0], [title, 30, 22.0], [body, 20, 16.0], [count, 16, 13.0]]:
			var want := maxi(GridTheme.fs(int(it[1])), int(round(float(it[2]) * sp)))
			var ls := (it[0] as Label).label_settings
			if ls != null and ls.font_size != want: ls = ls.duplicate(); ls.font_size = want; (it[0] as Label).label_settings = ls   # (GridTheme shares its settings: a copy)
		for b in [skip_btn, back_btn, next_btn]: b.add_theme_font_size_override("font_size", maxi(GridTheme.fs(18), int(round(15.0 * sp))))
		var w := minf(room.size.x, maxf(760.0, kh * 9.0))   # a card for a hand: about nine keys wide where a dp is many pixels
		body.custom_minimum_size.x = 0.0
		var inner := w - 36.0
		var text_h := body.get_theme_font("font").get_multiline_string_size(body.text, HORIZONTAL_ALIGNMENT_LEFT, inner, body.label_settings.font_size if body.label_settings != null else 20).y + 8.0
		var fixed := 36.0 + 24.0 + kh + kicker.get_minimum_size().y + maxf(title.get_minimum_size().y, title.get_line_height() * title.get_line_count())
		scroll.custom_minimum_size.y = clampf(text_h, 40.0, maxf(40.0, room.size.y - fixed))
		panel.size = Vector2(w, 0.0)
		panel.reset_size()
		var sz := Vector2(w, minf(panel.get_combined_minimum_size().y, room.size.y))
		panel.size = sz
		panel.position = (room.position + (room.size - sz) * 0.5).round()
		_last = safe

	func _process(dt: float) -> void:
		_t += dt
		if _t < 0.25: return
		_t = 0.0
		var safe: Rect2 = safe_fn.call() if safe_fn.is_valid() else host.get_viewport_rect()
		if safe != _last or not panel.size.is_equal_approx(Vector2(panel.size.x, minf(panel.get_combined_minimum_size().y, safe.grow(-PAD).size.y))): place()

	func _unhandled_key_input(e: InputEvent) -> void:
		if done or not (e is InputEventKey) or not e.pressed: return
		match (e as InputEventKey).keycode:
			KEY_ESCAPE: close(true)
			KEY_RIGHT, KEY_PAGEDOWN: go(index + 1)
			KEY_LEFT, KEY_PAGEUP: go(index - 1)
			_: return
		get_viewport().set_input_as_handled()

	func bm_back() -> bool:
		close(true); return true

	func close(skipped: bool) -> void:
		if done: return
		done = true
		finished.emit(skipped)
		queue_free()
