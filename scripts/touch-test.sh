#!/usr/bin/env bash
# scripts/touch-test.sh [WxH ...]: GRID's touch tests (godot/tests/touch/touch_test.gd) without core/ and without the engine sidecar.
# Builds a throwaway project of links to godot/ with scripts/touch-stub in place of core's addon (the shell's class names with nothing
# behind them), then runs the tests headless and, where Xvfb is there, drawn at each size (default 2400x1080 and 1080x2400).
# Real InputEventScreenTouch / InputEventScreenDrag events go through the engine's own input path (emulated mouse included) into the
# game's own WorldView, CareerMap input code, GridGesture, the first-run card and the safe-area repair. It does not start the game
# (no shell, no engine, no HUD layout): the 3D places are stand-ins that record what the view asks of them. A phone has to settle the rest.
#   OUT=dir   also saves a picture of the first-run card's pages at each drawn size
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=${TOUCH_TMP:-$(mktemp -d)}
proj=$tmp/proj; rm -rf "$proj"; mkdir -p "$proj/addons"
for f in "$here"/godot/*; do [ "$(basename "$f")" = addons ] || ln -s "$f" "$proj/"; done
cp -r "$here/godot/addons/blackmetal" "$proj/addons/blackmetal"   # (a copy: the import writes .uid files beside scripts)
cp -r "$here/godot/addons/cobanana_scores" "$proj/addons/cobanana_scores"
mkdir "$proj/addons/cobanana"; cp "$here"/scripts/touch-stub/*.gd "$proj/addons/cobanana/"
export XDG_DATA_HOME=$tmp/data BM_NOSPLASH=1 BM_NOSAVE=1 BM_FORCE_MOBILE=phone GRID_ONBOARD=1
GODOT=${GODOT:-godot}
"$GODOT" --headless --path "$proj" --import >"$tmp/import.log" 2>&1
fail=0
filter() { grep -E "^  FAIL|^==|^TOUCH-TEST|SCRIPT ERROR|Parse Error|^ +at: "; }
echo "== headless"
timeout 300 "$GODOT" --headless --path "$proj" --resolution 2400x1080 -s res://tests/touch/touch_test.gd 2>&1 | tee "$tmp/headless.log" | filter
grep -q "^TOUCH-TEST OK" "$tmp/headless.log" || fail=1
if command -v xvfb-run >/dev/null; then
	for res in "${@:-2400x1080 1080x2400}"; do for r in $res; do
		echo "== drawn $r"
		TOUCH_SHOTS=${OUT:+$OUT/$r-} timeout 600 xvfb-run -a -s "-screen 0 2600x2600x24" "$GODOT" --path "$proj" --rendering-method gl_compatibility --rendering-driver opengl3 \
			--resolution "$r" -s res://tests/touch/touch_test.gd 2>&1 | tee "$tmp/$r.log" | filter
		grep -q "^TOUCH-TEST OK" "$tmp/$r.log" || fail=1
	done; done
fi
[ -n "${TOUCH_TMP:-}" ] || rm -rf "$tmp"
exit $fail
