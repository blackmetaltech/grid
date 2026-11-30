class_name PrimerCard
extends RefCounted
## The concept primer card: before a job that introduces an idea (PrimerData.JOBS) it opens once on a fresh save, ahead of the work order.
## One page per primer, one step at a time (pass 2, 11-30): a kicker and the title, the picture for this step (PrimerDiagram resolves the
## primer's "pic" per step) or, from the primer's demo step on, the live demo; the steps listed with the current one lit; Skip, Back, Next / To the job.
## Next walks the steps, then the next primer. Foundation cards ("found") carry the kicker "The basics".
## Esc or pad B skips. Replays from the work order's Primer button and from the Codex (pause menu). Glass in the 3D look, paper in classic.

static var _d := {}
static var ids: Array = []
static var page := 0
static var step := 0    ## the step of the page now shown
static var pic: PrimerDiagram = null
static var _done: Callable
static var _replay := false
static var body: VBoxContainer
static var demo: PrimerDemo = null
const KEYS := preload("res://ui/primers/primer_keys.gd")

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
	ids = list.duplicate(); page = 0; step = 0; _done = on_done; _replay = replay
	for id in ids: GridSettings.mark_seen("primer:" + str(id))
	var w := minf(960.0, app.vw() - 40.0)
	PaperKit.glass = GridTheme.look2
	var d := PaperKit.sheet(app, "primer", w, 0.0, 0.55 if PaperKit.glass else 0.8, 20.0 if PaperKit.compact(app) else 26.0)
	_d = d
	var host: PaperHost = d.host; host.closer = func(): close(app)
	var keys: Node = KEYS.new(); keys.name = "PrimerKeys"; keys.set("app", app); host.add_child(keys)   # arrows, Page Up / Down, pad LB / RB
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

static func go(app: CbApp, k: int, at_step := 0) -> void:
	if not is_open(): return
	page = clampi(k, 0, ids.size() - 1)
	step = clampi(at_step, 0, maxi(0, steps_of(str(ids[page])) - 1)) if at_step >= 0 else maxi(0, steps_of(str(ids[page])) - 1)
	_page(app)

static func steps_of(id: String) -> int: return (PrimerData.get_primer(id).get("steps", []) as Array).size()

## The step the live demo comes in at (the last step unless the primer says otherwise).
static func demo_step(id: String) -> int:
	var pr := PrimerData.get_primer(id)
	return int(pr.get("demo_at", steps_of(id) - 1))

static func is_last() -> bool: return page == ids.size() - 1 and step >= steps_of(str(ids[page])) - 1

## Next: the next step, then the next primer, then close.
static func next(app: CbApp) -> void:
	if not is_open(): return
	if step < steps_of(str(ids[page])) - 1: step += 1; _page(app)
	elif page < ids.size() - 1: go(app, page + 1, 0)
	else: close(app)

## Back: the step before, or the last step of the primer before.
static func back(app: CbApp) -> void:
	if not is_open(): return
	if step > 0: step -= 1; _page(app)
	elif page > 0: go(app, page - 1, -1)

## Build the page `page` into the card's body.
static func _page(app: CbApp) -> void:
	var glass_was := PaperKit.glass
	PaperKit.glass = GridTheme.look2
	var fo := app.get_viewport().gui_get_focus_owner()
	var had := str(fo.name) if fo != null and body.is_ancestor_of(fo) else ""   # keep the keyboard / pad focus on the same button across the rebuild
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	demo = null; pic = null
	var id := str(ids[page]); var pr: Dictionary = PrimerData.get_primer(id)
	var compact := PaperKit.compact(app)
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 12); body.add_child(head)
	var kick := PaperKit.lbl(T("PRIMER_KICKER_AGAIN") if _replay else (T("PRIMER_KICKER_BASICS") if bool(pr.get("found", false)) else T("PRIMER_KICKER")), 16, "mono", Color(PaperKit.INK, 0.65)); kick.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(kick)
	if ids.size() > 1: head.add_child(PaperKit.lbl(T("PRIMER_PAGE") % [page + 1, ids.size()], 16, "mono", Color(PaperKit.INK, 0.65)))
	var title := PaperKit.lbl(str(pr.get("title", id)), 26 if compact else 32, "title", PaperKit.INK, true); title.name = "PrimerTitle"; body.add_child(title)
	var pic_h := clampf(app.vs_h() * (0.26 if str(pr.get("demo", "")) != "" else 0.3), 170.0, 300.0)   # pass 3: a demo card a little lower, so it fits 1280x800 with its legend and controls
	if str(pr.get("demo", "")) != "" and step >= demo_step(id):
		demo = PrimerDemo.new(); demo.name = "PrimerDemo"; demo.size_flags_horizontal = Control.SIZE_EXPAND_FILL; demo.pid = id; body.add_child(demo)
		demo.setup(app, str(pr.demo), pic_h)   # pass 3: the demo's picture is the steps' picture, at the same size
		pic = demo.pic
	else:
		pic = PrimerDiagram.new(pic_of(id), step); pic.name = "PrimerDiagram"; pic.custom_minimum_size = Vector2(0, pic_h); pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_child(pic)
		var lg := PrimerDiagram.legend_row(); body.add_child(lg); PrimerDiagram.fill_legend(lg, pic.prims)   # names the colours when two quantities meet
		var dk := str(pr.get("demo", ""))
		if dk != "":   # art director 11-30: keep the card the same height on the steps before its demo; pass 3 (art director): not an empty band
			# but the demo's own controls, dimmed and inert, so the player sees the knob that is coming (its picture and numbers stay hidden)
			var pv := PrimerDemo.new(); pv.name = "PrimerDemoRoom"; pv.pid = id; pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_child(pv)
			pv.setup(app, dk, 1.0)
			pv.pic.visible = false; pv.legend.visible = false; pv.readout.modulate.a = 0.0; pv.modulate.a = 0.35
			_inert.call_deferred(pv)
	var steps: Array = pr.get("steps", [])
	for i in steps.size():
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); body.add_child(row)
		var now := i == step
		row.modulate = Color(1, 1, 1, 1.0 if now else (0.62 if i < step else 0.34))
		var n := PaperKit.lbl("%d" % (i + 1), 18, "mono", GridTheme.SODIUM if (PaperKit.glass and now) else PaperKit.INK); n.custom_minimum_size.x = 22; n.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; row.add_child(n)
		var st := PaperKit.lbl(str(steps[i]), 18 if compact else 19, "sans", PaperKit.INK, true); st.name = "PrimerStep%d" % i; row.add_child(st)
	body.add_child(PaperKit.rule())
	var foot := HBoxContainer.new(); foot.add_theme_constant_override("separation", 12); body.add_child(foot)
	var last := is_last()
	var skip := PaperKit.btn(T("PRIMER_CLOSE") if _replay else T("PRIMER_SKIP"), false, func(): close(app), 18); skip.name = "PrimerSkip"; foot.add_child(skip)
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp)
	var bk := PaperKit.btn(T("PRIMER_BACK"), false, func(): back(app), 18); bk.name = "PrimerBack"; bk.disabled = page == 0 and step == 0; foot.add_child(bk)
	var nxt := PaperKit.btn((T("PRIMER_CLOSE") if _replay else T("PRIMER_GO")) if last else T("PRIMER_NEXT"), true, func(): next(app), 20)
	nxt.name = "PrimerNext"; nxt.custom_minimum_size.x = 180; foot.add_child(nxt)
	(_d.host as PaperHost).primary = nxt
	if had == "PrimerBack" and not bk.disabled: bk.call_deferred("grab_focus")
	elif CbKit.pad_mode or had != "": nxt.call_deferred("grab_focus")
	PaperKit.glass = glass_was

static func host_node() -> Control: return _d.host if is_open() else null

## A preview control row: no mouse, no focus, no edits (deferred, after the pad's own focus pass on new buttons).
static func _inert(n: Node) -> void:
	if not is_instance_valid(n): return
	if n is Control: (n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE; (n as Control).focus_mode = Control.FOCUS_NONE
	if n is Slider: (n as Slider).editable = false
	for c in n.get_children(): _inert(c)

## A primer's authored picture ("pic"; older data said "diagram").
static func pic_of(id: String) -> Array:
	var pr := PrimerData.get_primer(id)
	return pr.get("pic", pr.get("diagram", []))
