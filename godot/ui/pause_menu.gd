class_name PauseMenu
extends RefCounted
## The pause menu (cfg game_menu -> true): a small paper card. Resume, Restart job, Work order, Settings, Jobs, Title, plus the Cute mode switch (the shell's
## Settings has no game hook, so GRID's own preference lives here and on the title). Esc toggles it; Esc / B / Android Back close it through the shell
## (menu_ui is the dialog host).

static func T(key: String) -> String: return TranslationServer.translate(key)

## Called by CbApp.game_menu(): toggle. Returns true (the kit menu is never shown).
static func toggle(app: CbApp) -> bool:
	if app.menu_ui != null and is_instance_valid(app.menu_ui): app.menus.close_menu(); return true
	GridUi.load_strings()
	app.get_viewport().gui_release_focus()
	var compact := PaperKit.compact(app)   # landscape phone: the card must fit the safe area, so the entries sit in two columns under a small title
	PaperKit.glass = GridTheme.look2   # 11-28 audit: the pause card was cream paper over the 3D scene (the old look)
	var d := PaperKit.sheet(app, "menu", 640.0 if compact else 440.0, 0.0, 0.6, 16.0 if compact else 28.0)
	app.menu_ui = d.host
	var vb: VBoxContainer = d.vb; vb.add_theme_constant_override("separation", 6 if compact else 10)
	var gl := PaperKit.glass   # 12-19 interface pass: one filled key (Resume); everything else is a plain row of the list, in three short groups
	if gl: vb.add_theme_constant_override("separation", 2 if compact else 4); vb.add_child(PaperKit.lbl(T("PAUSE_TITLE"), 20 if compact else 24, "semi", Color(PaperKit.INK, 0.75)))
	else:
		vb.add_child(PaperKit.lbl(T("PAUSE_TITLE").to_upper(), 36 if compact else 52, "title", PaperKit.INK))
		vb.add_child(PaperKit.rule())
	var in_level: bool = app.started and app.b.q("levelInfo") is Dictionary and bool((app.b.q("levelInfo") as Dictionary).get("active", false))
	var first: Button = null
	var entries: Array = [["PAUSE_RESUME", true, func(): app.menus.close_menu()]]
	entries.append(["PAUSE_RESTART", false, func(): _restart(app)])
	if in_level: entries.append(["PAUSE_WO", false, func(): app.menus.close_menu(); WorkOrder.open(app)])
	entries.append(["PAUSE_SETTINGS", false, func(): app.menus.close_menu(); app.open_settings()])
	entries.append(["PAUSE_SAVES", false, func(): app.menus.close_menu(); BmSavesPanel.open(app)])   # export / import / snapshots (BLACKMETAL kit)
	entries.append(["PAUSE_JOBS", false, func(): app.menus.close_menu(); Jobs.open(app)])
	entries.append(["PAUSE_CODEX", false, func(): app.menus.close_menu(); PrimerCodex.open(app)])
	if not compact: entries.append(["PAUSE_HOWTO", false, func(): app.menus.close_menu(); GridOnboard.open(app)])   # (a landscape phone's card holds four rows: there it is on the title)
	entries.append(["PAUSE_TITLE_BTN", false, func(): app.menus.close_menu(); app.to_title()])
	if OS.has_feature("pc") and not OS.has_feature("web"): entries.append(["PAUSE_SAVE_QUIT", false, func(): app.quit_game()])   # 11-28b (B30): only Ctrl+Q did it; a new player never found it
	var holder: Container = vb
	if compact:
		var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 10); gr.add_theme_constant_override("v_separation", 6); gr.size_flags_horizontal = Control.SIZE_EXPAND_FILL; vb.add_child(gr); holder = gr
	for en in entries:
		var b := PaperKit.btn(T(str(en[0])), bool(en[1]), en[2], 20 if compact else 22)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if compact: b.custom_minimum_size.y = maxf(44.0, GridMobile.tap(app.root))   # 48 dp at least (four rows of it fit the shortest phone)
		if gl and not bool(en[1]):
			GridTheme.flat_row(b, 44.0 if compact else 42.0, false); b.add_theme_font_override("font", GridTheme.font("sans")); b.add_theme_font_size_override("font_size", GridTheme.fs(19 if compact else 20))
			if not compact and str(en[0]) in ["PAUSE_SETTINGS", "PAUSE_TITLE_BTN"]:   # a little air before the second and third group
				var sp := Control.new(); sp.custom_minimum_size.y = 10; sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; holder.add_child(sp)
		elif gl and not compact:
			holder.add_child(b); var sp0 := Control.new(); sp0.custom_minimum_size.y = 6; sp0.mouse_filter = Control.MOUSE_FILTER_IGNORE; holder.add_child(sp0); if first == null: first = b
			continue
		holder.add_child(b)
		if first == null: first = b
	vb.add_child(PaperKit.rule())
	var ct := cute_toggle(app)
	if compact: ct.custom_minimum_size.y = maxf(40.0, GridMobile.tap(app.root))
	if gl:
		GridTheme.flat_row(ct, 36.0, false); ct.add_theme_font_override("font", GridTheme.font("sans")); ct.add_theme_font_size_override("font_size", GridTheme.fs(16))
		for k in ["font_color", "font_pressed_color", "font_focus_color"]: ct.add_theme_color_override(k, GridTheme.G_DIM)
	vb.add_child(ct)
	PaperKit.slide_in(d, 40.0)
	app.audio.play("open")
	(d.host as PaperHost).primary = first
	app.focus_dialog()
	PaperKit.glass = false
	return true

static func _restart(app: CbApp) -> void:
	app.menus.close_menu()
	var li = app.b.q("levelInfo")
	if app.started and li is Dictionary and li.get("active", false): app.start_level(str(li.id), true)
	else: app.new_game(app._mode_pref())

## The Cute mode row: a ghost button that reads "Cute mode: on / off" (the hint is its tooltip). Shared with the title screen.
static func cute_toggle(app: CbApp) -> Button:
	var b := PaperKit.btn(T("CUTE_ON") if GridSettings.cute else T("CUTE_OFF"), false, func(): pass, 18)
	b.name = "Cute"; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.tooltip_text = T("CUTE_HINT")
	b.pressed.connect(func():
		GridSettings.set_cute(app, not GridSettings.cute)
		b.text = T("CUTE_ON") if GridSettings.cute else T("CUTE_OFF"))
	return b
