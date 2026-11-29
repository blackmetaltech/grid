extends Node
## Keyboard and pad on the primer card (pass 3, 11-30), added under the card's host by PrimerCard.open:
##   Right / Page Down / pad RB: Next (the next step, then the next card, then the job); Left / Page Up / pad LB: Back.
##   The arrows only reach here when no control has used them: a focused slider moves its stop, a focused button moves the focus.
##   Enter presses Next when nothing has focus; Up with nothing focused takes the focus to the demo's first control (then the arrows move a
##   slider, or walk the chips and Enter presses one). Esc / pad B skips (the shell's modal discipline).

var app: CbApp

func _unhandled_input(e: InputEvent) -> void:
	if app == null or not PrimerCard.is_open(): return
	var d := 0
	if e is InputEventKey and e.pressed and not e.echo:
		match (e as InputEventKey).keycode:
			KEY_RIGHT, KEY_PAGEDOWN: d = 1
			KEY_LEFT, KEY_PAGEUP: d = -1
			KEY_ENTER, KEY_KP_ENTER: if get_viewport().gui_get_focus_owner() == null: d = 1
			KEY_UP:
				if get_viewport().gui_get_focus_owner() == null and PrimerCard.demo != null:
					var dm := PrimerCard.demo
					var first: Control = dm.sliders[0] if not dm.sliders.is_empty() else (dm.chips[0] if not dm.chips.is_empty() else null)
					if first != null: get_viewport().set_input_as_handled(); first.grab_focus()
				return
	elif e is InputEventJoypadButton and e.pressed:
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_RIGHT_SHOULDER: d = 1
			JOY_BUTTON_LEFT_SHOULDER: d = -1
	if d == 0: return
	get_viewport().set_input_as_handled()
	if d > 0: PrimerCard.next(app)
	else: PrimerCard.back(app)
