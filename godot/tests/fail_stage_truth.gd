extends SceneTree
## Failure staging truth (look audit D13: "the failure frame shows the failed thing looking healthy"). For each failure kind, a job that fails that way is lost
## with an empty design (the engine's own failure), the place is built from the engine's model, and the failed report's entry point (FailStage.focus) is run.
## Then, per kind, the failed element is in its failed visual state (read from the place's nodes and model, not from a screenshot) and inside the camera
## frustum of the frame the failed report takes (FailStage.in_goal_view, the goal pose of the camera). docs/look2/failure-staging.md lists kind, view and jobs.

## [kind, a job that fails that way]
const CASES := [["undervolt", "L14"], ["undervolt", "L09"], ["overvolt", "L15"], ["overload", "L18"], ["unit_trip", "L19"], ["dark", "L07"], ["trip", "P0"]]

func _lose(T: Truth, lid: String) -> bool:
	T.level(lid)
	for i in 400:
		if str(T.b.g.status) != "playing": break
		T.b.act("tick", [1])
	return str(T.b.g.status) != "playing"

func _initialize() -> void:
	var T := Truth.new()
	if not T.start(root): print("FAIL-STAGE-TRUTH FAILED engine"); quit(1); return
	CbRegion.refresh(T.b)
	OS.set_environment("CB_QUALITY", "high")   # the street pools of light exist on the high tier only
	for cs in CASES:
		var kind: String = cs[0]; var lid: String = cs[1]
		T.check(_lose(T, lid), "%s (%s): the empty design loses" % [lid, kind])
		var m := WorldModel.build(T.b)
		var p := Province3D.new(); root.add_child(p)   # high tier: the street pools of light exist
		await process_frame
		p.set_model(m)
		for vs in [Vector2(1920, 1080), Vector2(1280, 800)]:
			for c in p.get_children(): if c is FailStage.Mark: c.queue_free()
			FailStage.focus(p, {"won": false, "level": lid}, vs)
			var tag := "%s @%dx%d" % [lid, int(vs.x), int(vs.y)]
			var mine: Array = FailStage.staged.filter(func(s): return str(s.kind) == kind)
			T.check(not mine.is_empty(), "%s: the report staged a '%s' element (staged: %s)" % [tag, kind, str(FailStage.staged.map(func(s): return str(s.kind) + ":" + str(s.id)))])
			var pn := FailStage.panel(vs)
			var lo := -1.0; var hi := 1.0 - 2.0 * pn.x   # the free part of the screen, the sheet on the right
			for s in mine:
				if bool(s.ctx): continue
				var n := FailStage.goal_ndc(p, s.at, vs)
				T.check(FailStage.in_goal_view(p, s.at, vs), "%s: the %s element %s is inside the free part of the screen (x %.2f of %.2f..%.2f, y %.2f)" % [tag, kind, str(s.id), n.x, lo, hi, n.y])
				T.check(FailStage.label_colour(str(s.id), Color.WHITE, true) == Color("#E5484D"), "%s: the label of %s turns to the warning colour" % [tag, str(s.id)])
				T.check(FailStage.label_colour(str(s.id), Color.WHITE, false) == Color.WHITE, "%s: ... and only while the report is open" % tag)
			for s in FailStage.staged: if not bool(s.ctx): T.check(FailStage.in_goal_view(p, s.at, vs), "%s: every staged element (%s %s) is in the free part" % [tag, str(s.kind), str(s.id)])
			var sp := FailStage.subject_point()
			if sp != Vector3.INF:   # the subject is centred in the free part, not pushed to its edge
				var sn := FailStage.goal_ndc(p, sp, vs); var mid := (lo + hi) * 0.5
				T.check(absf(sn.x - mid) <= 0.25 * (hi - lo) and absf(sn.y) <= 0.5, "%s: the subject sits near the middle of the free part (x %.2f, middle %.2f, y %.2f)" % [tag, sn.x, mid, sn.y])
			if kind == "undervolt" or kind == "overvolt":   # the worst bus fills enough of the frame to read: the lit core (half the edge radius) at least a fifth of the free width
				var g: Dictionary = p._town_geo[p._volt_subject]
				var yw: float = p._g_yaw; var rt := Vector3(cos(yw), 0.0, -sin(yw)) * float(g.r) * 0.5
				var wdt := absf(FailStage.goal_ndc(p, sp + rt, vs).x - FailStage.goal_ndc(p, sp - rt, vs).x)
				T.check(wdt >= 0.2 * (hi - lo), "%s: the worst bus spans %.2f of a free width %.2f (at least a fifth)" % [tag, wdt, hi - lo])
		var mine: Array = FailStage.staged.filter(func(s): return str(s.kind) == kind)
		match kind:
			"undervolt":
				for s in mine:
					if bool(s.ctx): continue
					T.check(p._rep_dim.has(str(s.id)) and is_equal_approx(float(p._rep_dim[str(s.id)]), FailStage.DIM_UNDERVOLT), "%s: the district %s is dimmed to %.2f" % [lid, str(s.id), FailStage.DIM_UNDERVOLT])
				for s in mine:
					for t in p.model.towns:
						if str(t.id) != str(s.id): continue
						var mx := 0.0
						for e in t.energies: mx = maxf(mx, float(e))
						T.check(mx <= FailStage.DIM_UNDERVOLT + 0.001 and mx > 0.0, "%s: the windows of %s are at most DIM lit, not out (%.2f)" % [lid, str(s.id), mx])
				var ids := {}
				for s in mine: ids[str(s.id)] = true
				for t in m.towns: if not ids.has(str(t.id)) and float(t.v) >= 0.95: T.check(not p._rep_dim.has(str(t.id)), "%s: a healthy town %s is not dimmed" % [lid, str(t.id)])
			"overvolt":   # over-bright: the wave writes ic.b = -1 for every house of the district, the shaders read it, the street lamps run 60 % above healthy
				var sid := p._volt_subject
				p._t = 100.0; p._run_waves()
				var w: Dictionary = p._wave[sid]
				T.check(int(w.get("over_n", 0)) > 100 and int(w.over_n) == int(w.get("written", 0)), "%s: every house of %s is written over-bright (%d of %d)" % [lid, sid, int(w.get("over_n", 0)), int(w.get("written", 0))])
				for f in ["res://world3d/shaders/house.gdshader", "res://world3d/shaders/house_kit.gdshader"]:
					var src := FileAccess.get_file_as_string(f)
					T.check(src.contains("over = step(0.5, -ic.b)") and src.contains("(1.0 + 0.9 * over)") and src.contains("0.18 * over"), "%s lights more windows and brighter for an over-voltage district (headroom above the healthy level)" % f)
				var tv := 0.0
				for t in p.model.towns: if str(t.id) == sid: tv = float(t.v)
				var healthy := 2.2 * pow(clampf(tv, 0.0, 1.1), 2.0) * WorldMath.night(float(p.model.get("minute", 720.0)))
				var seen := 0
				for node in p._town_lamps.get(sid, []): if node is OmniLight3D: seen += 1; T.near(node.light_energy, healthy * Province3D.OVER_LAMP, 0.001, "%s: a street lamp of %s runs %.1f x healthy" % [lid, sid, Province3D.OVER_LAMP])
				T.check(seen > 0, "%s: %s has street lamps to check (%d)" % [lid, sid, seen])
			"dark":
				for s in mine:
					for t in m.towns: if str(t.id) == str(s.id): T.check(float(t.v) <= 0.0, "%s: the engine has %s without supply (v %.2f)" % [lid, str(s.id), float(t.v)])
			"trip":
				T.check(p.get_children().any(func(c): return str(c.name) == "Fail_trip"), "%s: the opened line carries its trip mark" % lid)
			"unit_trip":
				T.check(p.get_children().any(func(c): return c.name == "Fail_vent"), "%s: the tripped unit shows its steam mark" % lid)
			"overload":
				T.check(p.get_children().any(func(c): return str(c.name).begins_with("Fail_hot") or str(c.name).begins_with("Fail_trip")), "%s: the failed line carries its mark" % lid)
		if not mine.is_empty():   # control: the check can fail. The same element from a camera looking away is not in the frame
			var keep: Vector3 = p._g_target
			p._g_target = keep + Vector3(40000.0, 0.0, 40000.0)
			T.check(not FailStage.in_goal_view(p, mine[0].at), "%s: control, a camera aimed away does not see the %s element" % [lid, kind])
			p._g_target = keep
		for c in p.get_children(): if c is FailStage.Mark: c.queue_free()
		FailStage.staged = []
		p.queue_free(); await process_frame
	T.finish("FAIL-STAGE-TRUTH", self)
