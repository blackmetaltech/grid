class_name PrimerCodex
extends RefCounted
## The Codex: every concept primer, by chapter in play order, each one replayable (pause menu, "Codex"). Closing a replayed primer comes back here.

static var _d := {}

static func T(key: String) -> String: return TranslationServer.translate(key)

static func is_open() -> bool:
	return not _d.is_empty() and is_instance_valid(_d.host) and not (_d.host as Node).is_queued_for_deletion()

static func close_now() -> void:
	if is_open(): (_d.host as Node).queue_free()
	_d = {}

static func open(app: CbApp) -> void:
	if is_open(): return
	GridUi.load_strings()
	PaperKit.glass = GridTheme.look2
	var w := minf(760.0, app.vw() - 40.0)
	var d := PaperKit.sheet(app, "codex", w, minf(720.0, app.vs_h() - 24.0), 0.55 if PaperKit.glass else 0.8, 24.0)
	_d = d
	var host: PaperHost = d.host; host.closer = func(): close_now()
	var vb: VBoxContainer = d.vb
	vb.add_child(PaperKit.lbl(T("CODEX_TITLE"), 32, "title", PaperKit.INK))
	vb.add_child(PaperKit.lbl(T("CODEX_SUB"), 17, "sans", Color(PaperKit.INK, 0.75), true))
	var rows := VBoxContainer.new(); rows.add_theme_constant_override("separation", 6); rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := PaperKit.scroll_box(rows); box.size_flags_vertical = Control.SIZE_EXPAND_FILL; vb.add_child(box)
	var order: Array = Jobs.chain(app) if app.b != null else []
	var ch_shown := ""; var first: Button = null
	for id in PrimerData.ordered(order):
		var job := PrimerData.job_of(str(id)); var ch := Jobs.chapter_of(job) if job != "" else str(PrimerData.get_primer(str(id)).get("chapter", ""))
		if ch != ch_shown:
			ch_shown = ch
			rows.add_child(PaperKit.lbl(T("CODEX_FIN") if ch == "F" else T("CODEX_CH") % ch, 16, "mono", Color(PaperKit.INK, 0.65)))
		var pid := str(id)
		var b := PaperKit.btn(str(PrimerData.get_primer(pid).get("title", pid)), false, func():
			close_now()
			PrimerCard.open(app, [pid], func(): open(app), true), 18)
		b.name = "Codex_" + pid; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows.add_child(b)
		if first == null: first = b
	var close := PaperKit.btn(T("PRIMER_CLOSE"), true, func(): close_now(), 20); close.name = "CodexClose"; vb.add_child(close)
	(d.host as PaperHost).primary = close
	PaperKit.glass = false
	PaperKit.slide_in(d)
	app.focus_dialog()
	if CbKit.pad_mode and first != null: first.call_deferred("grab_focus")
