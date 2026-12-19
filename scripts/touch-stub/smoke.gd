class_name CbSmoke
extends RefCounted
static var fails := 0
static func _check(ok: bool, what := "") -> void:
	if not ok: fails += 1; print("  FAIL ", what)
