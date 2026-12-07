# Failure staging by kind (look audit D13, cause 2)

Cause 2 of the sweep 8 audit: the camera finds what failed but the picture does not change (WO-02, 09, 14, 15, 17, 18, 19, 20, 21, 22, 26, 28, 29, 36).
The jobs fail in a small number of ways, so the staging is by kind of failure, not by job. The kind is what the engine reports (`naive.failKind` in
`src/level/levels/`, and the state of the towns, lines and units in the model at the end). One entry point does the work: `FailStage.focus` (the report calls
it), with the registry `FailStage.staged` (kind, element id, world position). The camera is backed off until every staged element is in the frame.
Presentation only: no engine number is changed or read back.

| Failure kind | What the player should see at the failed element | Jobs | Staged today |
|---|---|---|---|
| undervolt (district under 0.95 pu) | Window light at 40 %, night held, label with warning bar and a down arrow; the worst bus is framed close (a lit core spanning 45 % of the free screen), the others stay as context; WO-09 adds a red lamp at the far-end yard | WO-09, 14, 28 (WO-17 shows its lit and dark wedges instead) | yes (province places) |
| overvolt (bus over 1.05 pu) | Label with warning bar and an up arrow; more windows lit and brighter (shader headroom, `ic.b = -1`), street lamps 60 % above healthy; the worst bus is framed close | WO-15 | yes |
| dark (district without supply) | Lights off, label "dark" with warning bar | WO-07 (tested); any province job where a town ends without supply | yes where the night hold applies (WO-07's report keeps its 17:00 mill view, so the dark town is not seen in daylight) |
| overload (line over its rating) | Conductor glows red, thin; load label with warning bar; heat mark at mid-span | WO-16, 18, 28 | yes; no extra sag (see below) |
| trip (line out of service) | Dashed grey line, red trip mark at mid-span | P0, WO-16 ties, 28 | yes |
| unit trip (plant) | Steam column and red lamp on the hall; shed districts dark | WO-19, 20, 21 | yes |
| frequency shed (relays open feeders) | Whole wedges of towns dark | WO-19, 20, 21 | yes (existing) |
| share (droop) | Heat glow on the unit that took the wrong share | WO-22 | mark only |
| capacitor fuse (cans) | Burn mark on the bank | WO-08, 11 | mark only |
| machine, relay, fault (chapters 4, 7, 8 stages) | Burn, arc, trip lamp at the element: neutral (WO-10), motors (11), line and plant (12), kiosks and fault (24), breaker and unit (25), corridor (26), board (27), recloser and fuses (33), transformer (34) | WO-10 to 13, 23 to 27, 31 to 36 | marks (existing); not part of `fail_stage_truth` yet, and not yet in the frustum guarantee beyond the marks' own framing |
| salt flashover, island dark (WO-29, WO-30) | Insulator string flashed, island dark | WO-29, 30 | no: the report stages nothing (probe: no element noted) |
| bench and bay brownouts (WO-01 to 06) | Homes dark or dim, label "dark" | WO-01 to 06 | yes (existing, `home_brightness`) |

## Test
`godot/tests/fail_stage_truth.gd` (`make flows`, floor in `flow-min.txt`): one job per kind that the province stages (WO-14 undervolt, WO-15 overvolt, WO-18
overload, WO-19 unit trip, WO-07 dark, P0 trip) is lost with an empty design, the place is built from the engine's model, `FailStage.focus` runs, and the test
asserts the element is staged, in its failed state (dim level on the model's energies, label colour, mark nodes), and inside the camera frustum of the failure
frame. A control checks a camera aimed away does not see the element.

## Not done (needs art beyond material and light, or time)
- Overload sag: the spans are meshes built from the engine's route sag; a heavier sag in the failed frame means rebuilding them. Not done.
- Heat shimmer or red-hot tint on transformers (WO-22, WO-34, WO-08): they have the heat mark and glow, not a tint on the mesh.
- WO-29 (salt flashover) and WO-30 (island dark): their kinds are not covered by any staged kind, so nothing was added (round 2, item 5 skipped).
- The stage, bay and bench places keep their own marks and frames; only the province places stage elements by kind.
- Frustum guarantee for places that keep `report_focus` frames: it runs (the camera backs off), but only the province case is tested.

## Round 2 (camera)
- Every failed report ends in `FailStage.compose`: the subject (the worst bus, the burning incomer, or the centre of the staged elements) is centred in the free part of the screen (the glass sheet is 29 % of the width, 560 to 600 px, on the right) and the camera backs off until every staged element, context aside, is inside that part. The report's old sideways shift is skipped when this ran.
- `fail_stage_truth` checks, at 1920x1080 and 1280x800, that each element is inside the free region, the subject is near its middle, and the worst bus spans at least a fifth of it.
- WO-07 reports at dusk (18:30) and stands close to the incomer. The dark mill town is context there.
