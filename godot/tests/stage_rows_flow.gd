extends SceneTree
## The glass settings list of chapters 4, 7 and 8 (12-24), headless with the real engine bridge. On a phone (1200 x 540) every line and every choice is at least
## 44 px high, lies inside the panel and touches no other; a real finger (InputEventScreenTouch through the engine's input path) opens each line, takes a choice
## and the engine's design follows. On a desk (1600 x 900) the open line's choices fit its line, and a mouse click sets them.
var JOBS := {"L10": Ch4Street, "L11": Ch4Estate, "L12": Ch4Hydro, "L13": Ch4Exam, "L23": Ch7Board, "L24": Ch7Feeder, "L25": Ch7Swing, "L26": Ch7Merit, "L27": Ch7Exam,
	"L31": Ch8Long, "L32": Ch8Reliab, "L33": Ch8Tcc, "L34": Ch8Subst, "L35": Ch8Sun, "L36": Ch8Exam}

class Chrome extends Node:
	var radio := Control.new(); var breaker := Control.new(); var pin := Control.new(); var fold_btn := Button.new(); var instruments = null
	var slot := Rect2()
	func tray_rect() -> Rect2: return slot
class App extends CbApp:
	var chrome: Chrome = null
	func sfx(_k: String) -> void: pass
	func toast(_t: String, _l := "") -> void: pass

var T := Truth.new()
var app: App
var drags := 0

func _initialize() -> void: _run.call_deferred()

func send(e: InputEvent) -> void: Input.parse_input_event(e); Input.flush_buffered_events()
func tap(p: Vector2) -> void:   # a finger down and up; finger 0 also arrives as its emulated mouse copy, as on a phone
	for on in [true, false]:
		var e := InputEventScreenTouch.new(); e.index = 0; e.position = root.get_final_transform() * p; e.pressed = on; send(e)
func click(p: Vector2) -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = root.get_final_transform() * p; e.global_position = e.position; e.pressed = on; send(e)

func sync(s: Ch4Base) -> void:
	var c := "ch4Status" if s.scenario.begins_with("l1") else ("ch7Study" if s.scenario.begins_with("L2") else "ch8Study")
	s.refresh(T.b.q(c), T.b.q({"ch4Status": "ch4Kit", "ch7Study": "ch7Kit", "ch8Study": "ch8Kit"}[c]))

func rects_ok(s: Ch4Base, id: String, what: String, minh: float) -> void:
	var rs: Array = []
	for h in s.hits: if str(h.kind) in ["row", "chip", "slider"] and str(h.id) not in ["card", "givens"]: rs.append(h)
	var out := 0; var small := 0; var over := 0
	for i in rs.size():
		var r: Rect2 = rs[i].rect
		if not s.panel.grow(0.5).encloses(r): out += 1
		if r.size.y < minh or r.size.x < minh: small += 1
		for j in range(i + 1, rs.size()):
			if str(rs[i].kind) != "row" and str(rs[j].kind) != "row" and r.grow(-0.5).intersects(rs[j].rect): over += 1
	T.check(out == 0 and small == 0 and over == 0, "%s %s: %d targets inside the panel, none under %d px, none touching (%d out, %d small, %d over)" % [id, what, rs.size(), int(minh), out, small, over])

func one(id: String, phone: bool) -> void:
	T.level(id); CbLayout.kind = "phone" if phone else "desktop"
	root.size = Vector2i(1200, 540) if phone else Vector2i(1600, 900); await process_frame
	var vs := root.get_visible_rect().size
	app.chrome.slot = Rect2(Vector2(vs.x * 0.366, vs.y - 110.0), Vector2(vs.x * 0.474, 96.0)); app.chrome.radio.position = Vector2(14.0, vs.y - 150.0); app.chrome.radio.size = Vector2(400.0, 136.0)
	var s: Ch4Base = JOBS[id].new(); s.app = app; s.quiet = true; root.add_child(s); s.size = vs; sync(s); await process_frame; sync(s)
	if not s._rows3(): T.check(id == "L36" and not phone, "%s has a settings list" % id); s.queue_free(); await process_frame; return
	var tag := "phone" if phone else "desk"; var minh := 44.0 if phone else 28.0
	if s is Ch4Base and phone: T.check(s._open == -1 and s._cells.is_empty(), "%s %s opens with every line shut" % [id, tag])
	rects_ok(s, id, tag + " list", minh)
	T.check(s.panel.position.y > (120.0 if phone else 400.0), "%s %s: the panel leaves the place in sight (top %d)" % [id, tag, int(s.panel.position.y)])
	var n := s._set.size()
	for i in n:
		var st: Dictionary = s._set[i]; var nm := str(st.n)
		if not st.has("o") and not st.has("s"): continue
		if st.has("o") or phone:
			if s._open != i:
				var rr := Rect2()
				for h in s.hits: if str(h.kind) == "row" and int(h.arg) == i: rr = h.rect
				var at := Vector2(rr.position.x + 40.0, rr.get_center().y)
				if phone: tap(at)
				else: click(at)
				await process_frame
			T.check(s._open == i, "%s %s: a press on '%s' opens it (open %d)" % [id, tag, nm, s._open])
			if s._open != i: continue
			rects_ok(s, id, tag + " '" + nm + "'", minh)
		if st.has("s"):
			var f0 := float(st.s.f); var pr := Rect2()
			for h in s.hits: if str(h.kind) == "slider" and str(h.id) == str(st.s.id) and str(h.arg) == str(st.s.a): pr = s.stepper_parts(h.rect).plus
			if phone: tap(pr.get_center())
			else: click(pr.get_center())
			await process_frame; sync(s)
			T.check(float(s._settings()[i].s.f) > f0, "%s %s: + on '%s' steps it up (%.3f to %.3f)" % [id, tag, nm, f0, float(s._settings()[i].s.f)])
		else:
			var k := -1
			for j in (st.o as Array).size(): if not bool(st.o[j].on): k = j; break
			if k >= 0:
				var c: Rect2 = s._cells[k].r
				if phone: tap(c.get_center())
				else: click(c.get_center())
				await process_frame; sync(s)
				T.check(bool(s._settings()[i].o[k].on), "%s %s: '%s' set to '%s' (%s)" % [id, tag, nm, str(st.o[k].l), s.last_msg])
				if phone and not bool(st.get("multi", false)): T.check(s._open == -1, "%s %s: the choice shuts the line" % [id, tag])
		if phone and s._open >= 0:
			tap(s.panel.position + Vector2(60.0, 28.0)); await process_frame
			T.check(s._open == -1, "%s %s: the heading goes back to the list" % [id, tag])
		sync(s)
	if phone and s._has_key():
		var was: bool = s._rest; tap(s._key_link().get_center()); await process_frame
		T.check(s._rest != was, "%s phone: a tap on the card's link swaps the chart for the numbers" % id)
		await process_frame; await process_frame
		if s._rest and s._kscroll_max > 0.0:   # more numbers than the card holds: a finger drags them
			var c := s._crect(Rect2()).get_center(); var e := InputEventScreenTouch.new(); e.index = 0; e.position = root.get_final_transform() * c; e.pressed = true; send(e)
			for k in 6:
				var m := InputEventScreenDrag.new(); m.index = 0; m.position = root.get_final_transform() * (c - Vector2(0, 12.0 * (k + 1))); m.relative = root.get_final_transform().basis_xform(Vector2(0, -12.0)); send(m)
			var u := InputEventScreenTouch.new(); u.index = 0; u.position = root.get_final_transform() * (c - Vector2(0, 72.0)); send(u); await process_frame
			drags += 1; T.check(s._kscroll > 0.0, "%s phone: the numbers scroll under a finger (%.0f of %.0f)" % [id, s._kscroll, s._kscroll_max])
		T.check(not s._key_rect().intersects(s.panel) and s._key_rect().end.y <= app.chrome.radio.position.y, "%s phone: the card is clear of the radio and the panel" % id)
	s.queue_free(); await process_frame

func _run() -> void:
	if not T.start(root): print("STAGE-ROWS-FLOW FAILED engine"); quit(1); return
	CbRegion.refresh(T.b); GridUi.load_strings(); TrayStrings.load_strings()
	Input.emulate_mouse_from_touch = true
	app = App.new(); app.b = T.b; app.chrome = Chrome.new(); app.chrome.pin.visible = false; app.chrome.fold_btn.visible = false
	var look := GridTheme.look2; var kind := CbLayout.kind; GridTheme.look2 = true; Ch4Base.force3 = true; GridTheme.charts_folded = false
	for id in JOBS: for ph in [true, false]: await one(id, ph)
	T.check(drags > 0, "at least one job has more numbers than the card holds (%d)" % drags)
	GridTheme.look2 = look; Ch4Base.force3 = false; CbLayout.kind = kind
	T.finish("STAGE-ROWS-FLOW", self)
