extends SceneTree
## Failure staging truth (look audit D13: "the failure frame shows the failed thing looking healthy"). For each failure kind, a job that fails that way is lost
## with an empty design (the engine's own failure), the place is built from the engine's model, and the failed report's entry point (FailStage.focus) is run.
## Then, per kind, the failed element is in its failed visual state (read from the place's nodes and model, not from a screenshot) and inside the camera
## frustum of the frame the failed report takes (FailStage.in_goal_view, the goal pose of the camera). docs/look2/failure-staging.md lists kind, view and jobs.

## kind -> a job that fails that way
const CASES := {"undervolt": "L14", "overvolt": "L15", "overload": "L18", "unit_trip": "L19", "dark": "L07", "trip": "P0"}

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
	for kind in CASES:
		var lid: String = CASES[kind]
		T.check(_lose(T, lid), "%s (%s): the empty design loses" % [lid, kind])
		var m := WorldModel.build(T.b)
		var p := Province3D.new(); root.add_child(p)
		await process_frame
		p.set_model(m)
		FailStage.focus(p, {"won": false, "level": lid})
		var mine: Array = FailStage.staged.filter(func(s): return str(s.kind) == kind)
		T.check(not mine.is_empty(), "%s: the report staged a '%s' element (staged: %s)" % [lid, kind, str(FailStage.staged.map(func(s): return str(s.kind) + ":" + str(s.id)))])
		for s in mine:
			T.check(FailStage.in_goal_view(p, s.at), "%s: the %s element %s is inside the camera frustum of the failure frame" % [lid, kind, str(s.id)])
			T.check(FailStage.label_colour(str(s.id), Color.WHITE, true) == Color("#E5484D"), "%s: the label of %s turns to the warning colour" % [lid, str(s.id)])
			T.check(FailStage.label_colour(str(s.id), Color.WHITE, false) == Color.WHITE, "%s: ... and only while the report is open" % lid)
		for s in FailStage.staged: if not str(s.kind).begins_with("mark_"): T.check(FailStage.in_goal_view(p, s.at), "%s: every staged element (%s %s) is in the frame" % [lid, str(s.kind), str(s.id)])
		match kind:
			"undervolt":
				for s in mine:
					T.check(p._rep_dim.has(str(s.id)) and is_equal_approx(float(p._rep_dim[str(s.id)]), FailStage.DIM_UNDERVOLT), "%s: the district %s is dimmed to %.2f" % [lid, str(s.id), FailStage.DIM_UNDERVOLT])
					for t in p.model.towns:
						if str(t.id) != str(s.id): continue
						var mx := 0.0
						for e in t.energies: mx = maxf(mx, float(e))
						T.check(mx <= FailStage.DIM_UNDERVOLT + 0.001 and mx > 0.0, "%s: the windows of %s are at most DIM lit, not out (%.2f)" % [lid, str(s.id), mx])
				var ids := {}
				for s in mine: ids[str(s.id)] = true
				for t in m.towns: if not ids.has(str(t.id)) and float(t.v) >= 0.95: T.check(not p._rep_dim.has(str(t.id)), "%s: a healthy town %s is not dimmed" % [lid, str(t.id)])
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
