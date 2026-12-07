class_name RetryQuietFlow
extends RefCounted
## Retry is quiet and fast (owner 12-06: "if i restart/reset a stage it takes a lot of time ... a bunch of button click noises repeatedly before the stage restarts").
## Retry keeps the player's design by replaying it action by action; every replayed action used to run the same refresh, radio line, toast and cue as a live one.
## Inside the full app (CB_RETRYFLOW=1, scripts/test-godot.mjs): jobs with long designs are lost, the report's Retry is pressed and the press is measured
## (wall time, cues asked of the audio, world refreshes, radio lines, toasts); then the pause menu's Restart job and the prologue's Watch again.
## Cues are counted by swapping the two audio nodes for subclasses that record the cue name (headless plays nothing, so a count is the only witness).
## Every path prints one "RQ" line with its numbers. The floors below were set from the measured fixed build (see the commit): Retry asks for at most one
## cue, raises no toast, refreshes the world once, and leaves the same design standing.

const MAX_CUES := 1
const MAX_REFRESHES := 1
const MAX_MS := 150.0   ## headless: fixed Retry measured 36-64 ms, the old one 255-481 ms on the same designs (see the commit)

static var cues: Array = []
static var fails := 0
static var checks := 0

class CountAudio extends CbAudio:
	func play(kind: String) -> void: RetryQuietFlow.cues.append(kind)
class CountGridAudio extends GridAudio:
	func play(kind: String) -> void: RetryQuietFlow.cues.append(kind)

static func _ck(cond: bool, msg: String) -> void:
	checks += 1
	if not cond: fails += 1; print("FAIL: ", msg)

static func _frames(app: CbApp, n := 3) -> void:
	for i in n: await app.get_tree().process_frame

static func _find(n: Node, pred: Callable, out: Array) -> void:
	if pred.call(n): out.append(n)
	for c in n.get_children(): _find(c, pred, out)

static func _button(root: Node, nm: String) -> Button:
	if root == null: return null
	var out: Array = []; _find(root, func(n): return n is Button and n.name == nm, out)
	return out[0] if not out.is_empty() else null

static func _snap(app: CbApp) -> Dictionary:
	var lines: Array = app.chrome.radio.lines
	return {"cues": cues.size(), "refreshes": int(app.grid_world.refreshes), "lines": lines.size(), "sys": lines.filter(func(l): return str(l.speaker) == "SYS").size(), "us": Time.get_ticks_usec()}

static func _delta(a: Dictionary, b: Dictionary) -> Dictionary:
	return {"ms": float(int(b.us) - int(a.us)) / 1000.0, "cues": int(b.cues) - int(a.cues), "refreshes": int(b.refreshes) - int(a.refreshes), "lines": int(b.lines) - int(a.lines), "toasts": int(b.sys) - int(a.sys)}

static func _say(tag: String, d: Dictionary, n_actions: int) -> void:
	print("RQ %s actions=%d ms=%.1f cues=%d refreshes=%d radio_lines=%d toasts=%d" % [tag, n_actions, d.ms, d.cues, d.refreshes, d.lines, d.toasts])

static func _open_job(app: CbApp, lid: String) -> void:
	GridLoading.start(app, lid); await _frames(app, 8)
	if PrimerCard.is_open(): PrimerCard.close_now()
	WorkOrder.close_now(); await _frames(app, 2)

static func _play_until_over(app: CbApp, max_ticks: int) -> void:
	for i in max_ticks:
		if str(app.b.g.get("status", "playing")) != "playing": break
		app.next_tick(); await _frames(app, 1)
		while app.get("ticker") != null and app.ticker.busy(): await _frames(app, 1)
	await _frames(app, 4)

static func _build(app: CbApp, tag: String, acts: Array) -> void:
	for a in acts:
		var r: Dictionary = app.b.act(str(a[0]), a[1])
		_ck(bool(r.get("ok", false)), "%s: %s accepted (%s)" % [tag, a[0], str(r.get("message", ""))])
	app.game_on_changed()

static func _via(x: float) -> Array: return [[(x + 0.5) * 50.0, (30.0 + 0.5) * 50.0], [(x + 0.5) * 50.0, (41.0 + 0.5) * 50.0]]

static func _scenarios() -> Array:
	return [
		{"tag": "ch1 bench L02", "lid": "L02", "acts": [["placeJunction", []], ["layCable", ["main", 10.0]], ["layCable", ["b", 10.0]]]},
		{"tag": "ch2 grid L29 routes", "lid": "L29", "acts": [
			["buildRoute", ["B3", "B5", "rabbit", "pcc-11", null, 90, _via(88.0), "pin", "pin"]],
			["buildRoute", ["B3", "B5", "weasel", "tubular-13", null, 70, _via(76.0), "disc2", "disc2"]],
			["buildRoute", ["B3", "B5", "rabbit", "pcc-11", null, 60, _via(88.0), "fog1", "fog1"]],
			["placeTransformer", ["B5", "B6", "dt-250"]]]},
		{"tag": "L10 seven phases", "lid": "L10", "acts": [["assignPhase", ["H1", "c"]], ["assignPhase", ["H3", "b"]], ["assignPhase", ["H5", "c"]], ["assignPhase", ["H7", "c"]], ["assignPhase", ["H11", "b"]], ["assignPhase", ["H13", "c"]], ["assignPhase", ["H16", "b"]]]},
		{"tag": "L31 ten settings", "lid": "L31", "acts": [
			["setConductor", ["N1", "Dog"]], ["setConductor", ["N2", "Dog"]], ["setConductor", ["N3", "Rabbit"]], ["setConductor", ["N4", "Rabbit"]], ["setConductor", ["N5", "Rabbit"]],
			["setDtTap", ["N1", 0]], ["setDtTap", ["N2", 2.5]], ["setDtTap", ["N3", 2.5]], ["setDtTap", ["N4", 5]], ["setDtTap", ["N5", 5]]]},
	]

## After Retry on WO-10 a click on a house moves its drop to the next phase, as on a fresh job: the street takes the press and the engine answers.
static func _house_click_after_retry(app: CbApp, tag: String) -> void:
	var st = app.chrome.ch4.stages.get("l10") if app.chrome.ch4 != null else null
	_ck(st != null and st.visible, "%s: the street stage is up after Retry" % tag)
	if st == null: return
	_ck(not st._locked(), "%s: the street is not locked after Retry (speed %d, status %s)" % [tag, app.speed, str(app.b.g.get("status", ""))])
	var before: String = str(app.b.q("ch4Status").houses[0].phase)
	var hit: Dictionary = {}
	for h in st.hits: if str(h.id) == "house" and int(h.arg) == 0: hit = h
	_ck(not hit.is_empty(), "%s: house 1 has a tap" % tag)
	if hit.is_empty(): return
	var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true
	ev.position = st.global_position + (hit.rect as Rect2).get_center() + st._off()
	st._gui_input(ev)
	var after: String = str(app.b.q("ch4Status").houses[0].phase)
	_ck(after != before, "%s: a click on house 1 moves its drop (%s -> %s)" % [tag, before, after])
	app.b.act("assignPhase", ["H1", before])   # put it back: the flow goes on with the design it had

static func run(app: CbApp) -> void:
	var quiet0: bool = app.quiet; app.quiet = false
	GridSettings.reset_progress()
	app.audio.set_script(CountAudio); app.sound.audio.set_script(CountGridAudio)
	for sc in _scenarios():
		var tag: String = sc.tag; var lid: String = sc.lid
		await _open_job(app, lid)
		_build(app, tag, sc.acts)
		await _play_until_over(app, 200)
		var rep: Control = ShiftReport.host_node()
		_ck(rep != null and ShiftReport.is_open(), "%s: the job ended and its report is up (%s)" % [tag, str(app.b.g.get("status", ""))])
		print("RQ %s ended %s" % [tag, str(app.b.g.get("status", ""))])
		var design_before: Array = ShiftReport.design_of(app)
		_ck(design_before.size() >= sc.acts.size(), "%s: the design record holds the %d moves (%d)" % [tag, sc.acts.size(), design_before.size()])
		var retry := _button(rep, "Retry")
		_ck(retry != null, "%s: the report has Retry" % tag)
		if retry == null: continue
		var s0 := _snap(app)
		retry.pressed.emit()
		var s1 := _snap(app)
		await _frames(app, 4)
		var d := _delta(s0, s1); _say(tag + " | Retry", d, design_before.size())
		_ck(str(app.b.g.get("status", "")) == "playing" and app.end_ui == null and ShiftReport.host_node() == null, "%s: Retry starts the job again, the report is gone" % tag)
		_ck(JSON.stringify(ShiftReport.design_of(app)) == JSON.stringify(design_before), "%s: the same design stands after Retry (%d moves)" % [tag, design_before.size()])
		if lid == "L10": await _house_click_after_retry(app, tag)   # G4 (hand play 12-08): clicks on the houses did nothing after Retry
		var last: String = str(app.chrome.radio.lines.back().text) if not app.chrome.radio.lines.is_empty() else ""
		_ck(last == TranslationServer.translate("REP_RETRY_KEPT_GRID") or last == TranslationServer.translate("REP_RETRY_KEPT") or last == TranslationServer.translate("REP_RETRY_KEPT_BUILD"), "%s: Tobi's one line says the build is still standing (%s)" % [tag, last.left(40)])
		var asked: Array = cues.slice(int(s0.cues), int(s1.cues))
		if asked.has("click"): asked.erase("click")   # the player's own press of the Retry button (the shell's button click), not something Retry does
		_ck(asked.size() <= MAX_CUES, "%s: Retry asks for at most %d cue besides the button's own click (%s)" % [tag, MAX_CUES, str(asked)])
		_ck(d.toasts == 0, "%s: Retry raises no toast (%d)" % [tag, d.toasts])
		_ck(d.refreshes <= MAX_REFRESHES, "%s: Retry refreshes the world at most %d time (%d)" % [tag, MAX_REFRESHES, d.refreshes])
		_ck(d.lines <= 1, "%s: Retry adds one radio line at most (%d)" % [tag, d.lines])
		_ck(d.ms <= MAX_MS, "%s: Retry takes under %.0f ms (%.1f)" % [tag, MAX_MS, d.ms])
		# the pause menu's Restart job: the job is bare again, one refresh, no clicks
		var s2 := _snap(app)
		PauseMenu._restart(app)
		var s3 := _snap(app); await _frames(app, 4)
		var dr := _delta(s2, s3); _say(tag + " | Restart job", dr, 0)
		_ck(str(app.b.g.get("status", "")) == "playing" and ShiftReport.design_of(app).size() < design_before.size(), "%s: Restart job starts the job again without the player's design (%d moves left of %d)" % [tag, ShiftReport.design_of(app).size(), design_before.size()])
		_ck(dr.cues <= 2 and dr.toasts == 0 and dr.refreshes <= 3, "%s: Restart job stays at its measured floor, no replay (%d cues, %d toasts, %d refreshes; limits 2, 0, 3)" % [tag, dr.cues, dr.toasts, dr.refreshes])
	# the prologue's Watch again
	await _open_job(app, "P0")
	await _play_until_over(app, 120)
	var prep: Control = ShiftReport.host_node()
	var again := _button(prep, "Retry")
	_ck(again != null, "P0: the report has Watch again")
	if again != null:
		var p0 := _snap(app); again.pressed.emit(); var p1 := _snap(app); await _frames(app, 4)
		var dp := _delta(p0, p1); _say("P0 | Watch again", dp, 0)
		_ck(dp.cues <= 2 and dp.toasts == 0 and dp.refreshes <= 3, "P0: Watch again stays at its measured floor (%d cues, %d toasts, %d refreshes; limits 2, 0, 3)" % [dp.cues, dp.toasts, dp.refreshes])
	app.quiet = quiet0
	print("RETRY-QUIET-FLOW checks=%d" % checks)
