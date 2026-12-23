class_name StoryCard
extends RefCounted
## 1.9 a letter or a call from one of the district's people: who, a title, what they say, two answers with what each costs or does,
## and what happens if you say nothing. Paper card, ink text, 16 px and up. Display only: the answer goes to the engine (careerStory).

static func T(key: String) -> String: return TranslationServer.translate(key)

static func _lapse() -> Label:
	var l := GridTheme.label(T("CAR_STORY_LAPSE"), 16, GridTheme.G_DIM, "sans"); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l

static func make(b: Dictionary, answer: Callable, compact: bool) -> PanelContainer:
	var pc := PanelContainer.new(); pc.name = "Story_" + str(b.id); pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gl := CareerKit.glass()
	var st := CareerKit.sb(Color("#F6EEDA"), Color("#6B4A2A"), 2, 3, 16.0, 12.0); st.shadow_color = Color(0, 0, 0, 0.35); st.shadow_size = 4; st.shadow_offset = Vector2(1, 3)
	if gl: st = CareerKit.glass_card_sb(true, 16.0, 12.0)
	pc.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); pc.add_child(v)
	if gl:   # 12-24: title, who, what they say in plain type; two answers of equal weight, each with its effect beside it
		v.add_child(GridTheme.label(str(b.title), 18 if compact else 20, GridTheme.G_TEXT, "semi")); v.add_child(GridTheme.label(str(b.whoName), 16, GridTheme.G_DIM, "sans"))
		var gb := GridTheme.label(str(b.body), 16 if compact else 17, GridTheme.G_TEXT, "sans"); gb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(gb)
		gb.name = "StoryBody"
		for opt in ["a", "b"]:
			var gv := VBoxContainer.new(); gv.add_theme_constant_override("separation", 0); v.add_child(gv)
			var ob := CareerKit.btn(str(b[opt]), false, answer.bind(opt), 16); ob.name = "Story_%s_%s" % [str(b.id), opt]; ob.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ob.alignment = HORIZONTAL_ALIGNMENT_LEFT; gv.add_child(ob)
			if str(b[opt + "Fx"]) != "":
				var ol := GridTheme.label(str(b[opt + "Fx"]), 16, GridTheme.G_DIM, "sans"); ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; gv.add_child(ol)
		v.add_child(GridTheme.fold(T("CAR_G_LAPSE_T"), _lapse(), Callable()))
		return pc
	var ink := GridTheme.G_TEXT if gl else GridTheme.PAPER_INK
	var who := GridTheme.label(str(b.whoName), 16, Color(ink, 0.7), "mono"); v.add_child(who)
	var ttl := GridTheme.label(str(b.title), 22 if not compact else 20, GridTheme.SODIUM if gl else Color("#8A3A1E"), "title"); ttl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(ttl)
	var body := GridTheme.label(str(b.body), 18 if not compact else 17, ink, "sans")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; body.name = "StoryBody"; v.add_child(body)
	for opt in ["a", "b"]:
		var row := VBoxContainer.new(); row.add_theme_constant_override("separation", 0); v.add_child(row)
		var bt := (CareerKit.btn(str(b[opt]), opt == "a", answer.bind(opt), 17 if not compact else 16) if gl else PaperKit.btn(str(b[opt]), opt == "a", answer.bind(opt), 17 if not compact else 16)); bt.name = "Story_%s_%s" % [str(b.id), opt]
		bt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bt.alignment = HORIZONTAL_ALIGNMENT_LEFT; row.add_child(bt)
		var fx := str(b[opt + "Fx"])
		if fx != "":
			var fl := GridTheme.label(fx, 16, Color(ink, 0.72), "mono"); fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; row.add_child(fl)
	var lp := GridTheme.label(T("CAR_STORY_LAPSE"), 16, Color(ink, 0.55), "sans"); lp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(lp)
	return pc
