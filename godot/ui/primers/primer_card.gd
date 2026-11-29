class_name PrimerCard
extends RefCounted
## The concept primer card: before a job that introduces an idea (PrimerData.JOBS) it opens once on a fresh save, ahead of the work order.
## One page per primer: a kicker and the title, the drawn diagram or the live demo, two to four short steps; Skip, Back, Next / To the job.
## Esc or pad B skips. Replays from the work order's Primer button and from the Codex (pause menu). Glass in the 3D look, paper in classic.

static var _d := {}
static var ids: Array = []
static var page := 0
static var _done: Callable
static var _replay := false
static var body: VBoxContainer
static var demo: PrimerDemo = null

static func T(key: String) -> String: return TranslationServer.translate(key)

static func is_open() -> bool:
	return not _d.is_empty() and is_instance_valid(_d.host) and not (_d.host as Node).is_queued_for_deletion()

## The primers a job start should show: the job introduces them, the job has not run yet, and this save has not shown them.
static func due(app: CbApp) -> Array:
	if app == null or app.b == null: return []
	var job := str(app.b.g.get("level", ""))
	if int(app.b.g.get("tick", 0)) > int(app.b.g.get("levelStart", 0)): return []
	var out: Array = []
	for id in PrimerData.for_job(job): if not GridSettings.seen("primer:" + str(id)): out.append(id)
	return out

## Open the card on `list` (primer ids); `on_done` runs when it closes (skipped or finished). Shown primers are marked seen at once.
static func open(app: CbApp, list: Array, on_done: Callable = Callable(), replay := false) -> void:
	if list.is_empty():
		if on_done.is_valid(): on_done.call()
		return
	if is_open(): return
	GridUi.load_strings()
	ids = list.duplicate(); page = 0; _done = on_done; _replay = replay
	for id in ids: GridSettings.mark_seen("primer:" + str(id))
	var w := minf(960.0, app.vw() - 40.0)
	PaperKit.glass = GridTheme.look2
	var d := PaperKit.sheet(app, "primer", w, 0.0, 0.55 if PaperKit.glass else 0.8, 20.0 if PaperKit.compact(app) else 26.0)
	_d = d
	var host: PaperHost = d.host; host.closer = func(): close(app)
	var vb: VBoxContainer = d.vb; vb.add_theme_constant_override("separation", 8)
	body = VBoxContainer.new(); body.add_theme_constant_override("separation", 8); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; vb.add_child(body)
	_page(app)
	PaperKit.glass = false
	PaperKit.slide_in(d)
	app.sfx("page")
	app.focus_dialog()

static func close(app: CbApp) -> void:
	if not is_open(): return
	(_d.host as Node).queue_free(); _d = {}; demo = null
	var cb := _done; _done = Callable()
	if cb.is_valid(): cb.call()

## Drop the card without running its follow-up (a new job started under it: that job decides what opens).
static func close_now() -> void:
	if is_open(): (_d.host as Node).queue_free()
	_d = {}; demo = null; _done = Callable()

static func go(app: CbApp, k: int) -> void:
	if not is_open(): return
	page = clampi(k, 0, ids.size() - 1); _page(app)

## Build the page `page` into the card's body.
static func _page(app: CbApp) -> void:
	var glass_was := PaperKit.glass
	PaperKit.glass = GridTheme.look2
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	demo = null
	var id := str(ids[page]); var pr: Dictionary = PrimerData.get_primer(id)
	var compact := PaperKit.compact(app)
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 12); body.add_child(head)
	var kick := PaperKit.lbl(T("PRIMER_KICKER") if not _replay else T("PRIMER_KICKER_AGAIN"), 16, "mono", Color(PaperKit.INK, 0.65)); kick.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(kick)
	if ids.size() > 1: head.add_child(PaperKit.lbl(T("PRIMER_PAGE") % [page + 1, ids.size()], 16, "mono", Color(PaperKit.INK, 0.65)))
	var title := PaperKit.lbl(str(pr.get("title", id)), 26 if compact else 32, "title", PaperKit.INK, true); title.name = "PrimerTitle"; body.add_child(title)
	var pic_h := clampf(app.vs_h() * 0.3, 170.0, 300.0)
	if str(pr.get("demo", "")) != "":
		demo = PrimerDemo.new(); demo.name = "PrimerDemo"; demo.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_child(demo)
		demo.setup(app, str(pr.demo), pic_h)
	else:
		var dg := PrimerDiagram.new(pr.get("diagram", [])); dg.name = "PrimerDiagram"; dg.custom_minimum_size = Vector2(0, pic_h); dg.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_child(dg)
	var steps: Array = pr.get("steps", [])
	for i in steps.size():
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); body.add_child(row)
		var n := PaperKit.lbl("%d" % (i + 1), 18, "mono", GridTheme.SODIUM if PaperKit.glass else PaperKit.INK); n.custom_minimum_size.x = 22; n.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; row.add_child(n)
		var st := PaperKit.lbl(str(steps[i]), 18 if compact else 19, "sans", PaperKit.INK, true); st.name = "PrimerStep%d" % i; row.add_child(st)
	body.add_child(PaperKit.rule())
	var foot := HBoxContainer.new(); foot.add_theme_constant_override("separation", 12); body.add_child(foot)
	var last := page == ids.size() - 1
	var skip := PaperKit.btn(T("PRIMER_CLOSE") if _replay else T("PRIMER_SKIP"), false, func(): close(app), 18); skip.name = "PrimerSkip"; foot.add_child(skip)
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp)
	if ids.size() > 1:
		var back := PaperKit.btn(T("PRIMER_BACK"), false, func(): go(app, page - 1), 18); back.name = "PrimerBack"; back.disabled = page == 0; foot.add_child(back)
	var nxt := PaperKit.btn((T("PRIMER_CLOSE") if _replay else T("PRIMER_GO")) if last else T("PRIMER_NEXT"), true, func(): (close(app) if last else go(app, page + 1)), 20)
	nxt.name = "PrimerNext"; nxt.custom_minimum_size.x = 180; foot.add_child(nxt)
	(_d.host as PaperHost).primary = nxt
	if CbKit.pad_mode: nxt.call_deferred("grab_focus")
	PaperKit.glass = glass_was

static func host_node() -> Control: return _d.host if is_open() else null
