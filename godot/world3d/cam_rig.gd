class_name CamRig
extends RefCounted
## The one camera rule of every 3D place (owner 11-29: "sometimes if i drag with mouse the angle changes").
## The player's camera is a goal (target, yaw, pitch, dist) that only pan_px / orbit_px / zoom_at write, one thing each. Its view angle is
## exactly the goal's yaw and pitch. When the ground or a building stands between the eye and the target, the eye comes IN along its own line
## (a spring arm) instead of tilting up: the old guard (Kit3D.clear_eye and the floor lift) tilted the view by 5 to 30 degrees in steps while a
## drag or a wheel turn moved the eye past a tree, a house or a hill, which read as the angle changing by itself.
## Framings the game sets itself (job openings, report cameras) keep the old guard: they were composed with it. The rig tells the two apart
## by the goal: the goal the player last wrote is "theirs" until code writes another.

var _mark := []          # [target, yaw, pitch, dist] the player last wrote
var arm := -1.0          # the eased share of the goal distance the eye stands at (1 = the whole way out); -1 = not yet placed
var _pend := 0.0         # seconds since the eye was last placed (tick() from the place's _process)
var _cache_in := []
var _cache_out := 0.0

## Whether the goal is still the one the player last wrote.
func is_user(t: Vector3, y: float, p: float, d: float) -> bool:
	return _mark.size() == 4 and (_mark[0] as Vector3).is_equal_approx(t) and is_equal_approx(float(_mark[1]), y) and is_equal_approx(float(_mark[2]), p) and is_equal_approx(float(_mark[3]), d)

func mark(t: Vector3, y: float, p: float, d: float) -> void:
	_mark = [t, y, p, d]

func clear() -> void:
	_mark = []; arm = -1.0

static func dir(y: float, p: float) -> Vector3:
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))

## The eye position for the player's camera: on the line from `t` along (y, p), at most `d` out, pulled in (never tilted) until it stands
## `clear` m over the floor (floor_fn(x, z) -> height) and nothing tall stands between it and the target. The arm eases out (no pop back) and
## comes in quickly.
func tick(dt: float) -> void: _pend += dt

func eye(world: World3D, t: Vector3, y: float, p: float, d: float, floor_fn: Callable, clear: float, min_d: float) -> Vector3:
	var u := dir(y, p)
	var want := clampf(_reach(world, t, u, d, floor_fn, clear, min_d) / maxf(d, 0.001), 0.0, 1.0)
	var dt := minf(_pend, 0.25); _pend = 0.0
	if arm < 0.0: arm = want
	elif want < arm: arm = lerpf(arm, want, 1.0 - exp(-dt * 18.0))
	else: arm = lerpf(arm, want, 1.0 - exp(-dt * 5.0))
	var r := d * arm   # never under the ground, not even for a frame of easing
	for k in 24:
		var e := t + u * r
		if e.y >= float(floor_fn.call(e.x, e.z)) + clear or r <= min_d: break
		r = maxf(min_d, r * 0.88)
	return t + u * r

func _reach(world: World3D, t: Vector3, u: Vector3, d: float, floor_fn: Callable, clear: float, min_d: float) -> float:
	var key := [t, u, d]
	if _cache_in.size() == 3 and (_cache_in[0] as Vector3).is_equal_approx(t) and (_cache_in[1] as Vector3).is_equal_approx(u) and is_equal_approx(float(_cache_in[2]), d): return _cache_out
	_cache_in = key
	var r := d
	var found := false
	for k in 24:
		var e := t + u * r
		var ok := e.y >= float(floor_fn.call(e.x, e.z)) + clear
		if ok and world != null and not Kit3D._no_eye: ok = not Kit3D._blocked(world, t, e)
		if ok: found = true; break
		if r <= min_d: break
		r = maxf(min_d, r * 0.88)
	# 11-30 GPU check (WO-17 town, pitch 8): when nothing is clear even at the shortest arm, the target sits in or behind a building; pulling
	# in to the minimum then put the eye INSIDE the next block (a black screen). Keep the goal distance instead: the view is blocked from
	# outside, the angle still holds, and the next pan or zoom finds a clear line. (The floor is still enforced in eye().)
	if not found and world != null and not Kit3D._no_eye: r = d
	_cache_out = r
	return r

## The goal that reproduces what the camera shows now (eye `e`, looking at `t`): the first touch of the player starts from the frame on the
## screen, so a view the old guard had lifted does not jump.
static func adopt(t: Vector3, e: Vector3) -> Array:
	var v := e - t; var r := maxf(v.length(), 0.001)
	return [atan2(v.x, v.z), asin(clampf(v.y / r, -1.0, 1.0)), r]
