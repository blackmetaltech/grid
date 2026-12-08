# GRID status (2026-12-08, version 1.19.0 "Night Shift")

Release notes: CHANGELOG.md. Review of the release: docs/CRITIQUE-1.19.md. Decisions: docs/DECISIONS.md. Plan: docs/BUILD-PLAN.md.
Verify: `pnpm typecheck && ./node_modules/.bin/vitest run`, then `make flows`. Tests run locally only; GitHub Actions only builds releases.

## Milestone: the whole campaign is playable and released as 1.19.0.
The campaign is a prologue, 36 jobs in eight chapters and a finale: 37 jobs (37 level files in src/level/levels). Every job is drawn in the 3D look. The owner played the build and asked for the release.

### Done (evidence in the named places)
- Engine (src/sim): AC load flow, swing equation, harmonics, relays, thermal, dispatch, weather. 71 of 71 oracle rows have engine tests. Unchanged in 1.19.
- 37 jobs as 3D places, a night palette, failure reports that frame what failed, new places (mill, waterworks, PV farm, plant yards). Credits in docs/ASSETS.md.
- 52 idea cards with live demos, once per save, and a codex entry for each. One camera rule in every place (camera_flow).
- Gate for 1.19 (CRITIQUE-1.19): 1705 of 1705 unit tests; 40 flow and truth tests, the smoke and the text audit pass (text_flow 8938, floor 8854); privacy scan done.
- Site, wiki, README and the blackmetal.tech card are updated for 1.19.

### Partial
- The look: the art director's sweep of all 37 jobs gives a mean of 5.04 of 10. One job (WO-23) is at 7. The target is 7 for every job.
- Render faults listed in CRITIQUE-1.19: blown hotspot on the cooling towers at night (WO-19, WO-20), a black disc by the WO-19 plant, slabs over roads, thick tubes for the WO-33 conductors, floating figures on the WO-23 report, a glowing block of flats at the mill, a flat solar farm.

### Not started
- Playing the finale and the Career in the new look by hand.
- Gamepad and touch re-check on the idea cards and the new places; a physical pad.
- Windows and macOS builds played by a person. Sound listened to by a person.
- Bringing every job to 7 of 10.

## Open issues
- Open medium bugs in docs/look2/audit-1128c/BUGS.md: D06 (a click on a wire far from the pegs misses, WO-09), D11 (WO-19 about 46 fps on the integrated GPU), D13 (report frames that show a failure that looks healthy). B18 was not reproduced. Low rows remain in the same file.
- UI: the "Shift over" banner covers the clock's time; the Career colour legend is clipped; a QA hook that jumps a card to a late step logs a freed-node error (`_inert`).
- A few labels are under 16 px at 1080p.

## In flight
None recorded in this file.
