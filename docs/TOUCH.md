# Touch (phones and tablets)

Status: the first APKs of the sister games were played on a phone; their owner found touch bad (double-firing taps, a pinch that turned the view, a camera
that was "not canonical"). GRID had the same faults in its own code. This page is what was changed. **It is checked from source on a desktop (headless and
Xvfb, stand-ins for the shell and the 3D places). It has not been on a phone.** The lessons and the engine facts behind each rule are in EQUILIBRIUM's
`docs/TOUCH-LESSONS.md`.

Code: `godot/ui/grid_gesture.gd` (`GridGesture`, the one- and two-finger state machine; no game or shell names), the "fingers" section of
`godot/world/world_view.gd`, the same in `godot/ui/career/career_map.gd`, the View key in `godot/ui/grid_chrome.gd`, `godot/ui/grid_safe.gd`,
`godot/ui/grid_onboard.gd`. Tests: `scripts/touch-test.sh` (no `core/` needed).

## The view (every 3D place, the classic 2D look, the Career's district)
| Fingers | |
|---|---|
| one, from open ground | slides the view by the finger's own travel. From a site peg: nothing moves (the press is a placement) |
| two | **one** thing until a finger lifts. Apart, together, or moving together: zoom about the point between them and slide with it. Round each other: turn (yaw only, never a tilt). Named once both fingers have moved past the 8 dp slop, from what they did most; a twist has to turn 1.6 times more than it spreads or travels |
| tap | the left click, once. With **ALT** on: the right click |
| rest 0.55 s | the long press (a tag) |
| double tap on open ground, no tool in hand | the view the job opened with |
| **Top** key (under the menu key, touch screens, 3D places) | straight down; the key then reads **Reset** and gives the opening view back |

Nothing eases between a finger and the camera's goal. A finger that went down on the view stays the view's wherever it goes (over a HUD card too), and a
second finger joins it wherever it lands unless it lands on a key, a tray or a stage. A dialog, a hidden view or the app leaving the foreground lets go of
every finger. The mouse, the wheel, the keys and the pad are as before.

## What was wrong (each is a check in the test, and fails when the fix is taken out)
| Fault | Where |
|---|---|
| A finger was read twice, as its emulated mouse copy and as the touch: one drag slid a 3D place twice as far | `WorldView._gui_input` |
| Two fingers moving together turned and tilted the view while a pinch zoomed it, both at once | `WorldView`, `CareerMap` |
| A pinch whose second finger landed on a HUD card was a one-finger slide | `WorldView._input` now takes it |
| One tap on chapter 3's card title folded and unfolded it (mouse copy, then touch) | `ui/ch3/ch3_panel.gd` |
| A thumb resting on a chapter 2 slider's thumb moved the value to the press point | `ui/ch2/ch2_bench.gd` (holds the thumb where it is; a press elsewhere on the track still sets it) |
| No way to tilt or to get the view back without a right button or a keyboard | the View key, the double tap |

## Safe area
`GridSafe` (EQUILIBRIUM's `EqSafe`): Android answers (0, 0, 0, 0) for the safe area until the window has its insets, the other orientation's rectangle
while the phone turns, and sends no resize when a landscape phone is turned over. `main.gd` reads the answer four times a second, passes a new one to the
shell, and repairs a root the shell put off the screen (one `GRID_SAFE` line per change in the log).

## Not done, not verified
- **No phone has run this.** Slop, twist bias, double-tap timing and the Top tilt are desk numbers.
- The twist's direction (fingers clockwise turn the ground clockwise) is worked out from `orbit_px`, not seen.
- `main.gd` and the shell are not compiled in the test (they need `core/`): the safe-area watch, the first-run gate on the title and the View key's
  place on the HUD are read, not run. The trays, tags and chapter stages still read the finger's mouse copy only (one reading, so no double taps, but
  dead under a second finger). Lists scroll through the shell's `CbTouchScroll`, which is in `core/` and was not looked at.
- The chapter 4, 7 and 8 sliders still jump to a press on their track.
