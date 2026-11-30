# Hand play, audit 1128c third pass (11-29)

Played by the game lead with real input: mouse clicks, drags and the wheel, sent by xdotool to a desk window
(`cobanana-core/qa/desk.sh g`, 1600x900, a throwaway save per run, `CB_LEVEL=<job>`). No scripted actions or engine calls.
The desk renders on llvmpipe, so it looks rougher than the GPU build. It is fine for testing input, not for judging looks.
Shots are in this folder (50 % size).

| Ch | Job | What I did (by hand) | Result | Found |
|---|---|---|---|---|
| 2 | WO-05 The River Line | Survey tile, then powerhouse, a bend, village. Refused: "river 215 m wide, wood spans 70 m". Re-surveyed upstream: 110 m, refused again. Steel tile, re-surveyed: stands, $310.3K (red). 11 kV tile; 250 kVA pole transformer at each yard (the first village click opened the yard card instead); lever drag. Run stopped at 16:15 on budget. Retry kept the line. Span 60 m to 90 m: 42 poles, $204,238. Run. | Pass, 1 of 3 lamps, $228,576, 3.2 % loss, village 412 to 433 V | The step chip ("11 kV: the line joins...") and the miss chip sit over the spend/budget box. My first click on the village yard opened its card instead of placing the transformer. The second click placed it. |
| 3 | WO-09 The Hundred-Percent Trap | Bare run first (coach): fails 14:15, far end 0.928 pu. Retry; series cap 55 %; clicked the feeder. | Pass, 2 of 3 lamps, $506,097, far end 0.966 pu, fault 1.20 kA vs 1.40 kA breaker | **P2:** two clicks on the visible wire about 250 px east of the town (opening camera) missed: "Not there. It goes on one of the glowing pegs: T1 · line". No peg was visible on screen. After I rotated the camera, a click on the wire near the town took. |
| 4 | WO-12 Over the Hill | AVR 1.05 pu, re-dispatch 40 MW (panel: 54 deg, $480,000). Lever. | Pass, 3 of 3 lamps; lamps read "≤ 70 deg" and "≤ 60 deg". B27 confirmed in play | The panel's star line still said "peak under 70° (★)" after B27 moved lamp 3 to 60 deg. **Fixed** this pass: the panel now shows both checks. |
| 5 | WO-16 Loop Flow | Bare run: T7 110 % at 19:00. Retry. Remove tool, but I clicked a wire, not a peg, and took T1. Esc opened the pause menu (no undo); Restart job. Remove on the T7 peg; HTLS Zebra B4 to B1. | Pass, 1 of 3 lamps, $129,969,612, worst loading 56 %, 1.2 % loss | Pegs do name the lines once a tool is armed; my wrong removal was a misclick. There is no undo: a wrong Remove costs a restart. After Restart the coach log lists step 2 above step 1. |
| 6 | WO-20 Sun Goes Down | 4 gas units at B1 (four peg clicks), ordered each on in the control-room card, pumps to noon (ramp 3175 to 2043 MW/h), 4x, lever. | Pass, 3 of 3 lamps, $599,760,000, frequency in band 99.0 % | **P3 copy:** "At dusk the net load ... climbed 21 MW/min at 10:00". With the pumps at noon the steepest climb is at 10:00, not at dusk. |
| 7 | WO-24 Coordination | Pickup 150 %; TMS R1 0.45, R2 0.35, R3 0.25, R4 0.15 (+ buttons); lever. | Pass, 1 of 3 lamps, score 5.08 s | None. |
| 8 | WO-31 The Long Feeder | Tap +5 %; regulator at N3 1.02 pu: lowest 211.9 V at N2. Moved the regulator to N2: "every customer is inside the band". Lever. | Pass, 2 of 3 lamps, $90,000, 10.4 % loss | **Ask the domain engineer:** "the textbook sum is 12.7 % at the far end, the load flow says 1.8 %". The gap is likely the tap and regulator, but the sentence does not say so. |

Not played by hand this pass: chapter 1, the finale (WO-28), Career, pad and touch. Every run used the 1600x900 desk on llvmpipe; no
GPU hand play.

Ingrid Solheim, Game Lead
