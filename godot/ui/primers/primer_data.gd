class_name PrimerData
extends RefCounted
## Concept primers (owner 11-29: "the chapters needed some theoretical understanding building before the stages introducing new concepts start,
## or maybe a popup with diagrams or demonstrations"). Data only: each primer is a title, a picture per step ("pic": PrimerDiagram primitives
## in a 0..1 box, with "s" / "e" / "at" per step), an optional live demo (PrimerDemo kind, numbers from the engine's `primer` query; it comes in
## at "demo_at", else the last step) and two to four short steps. Foundation cards ("found") carry the kicker "The basics".
## JOBS says which job first needs which primers; the card opens once before that job on a fresh save, and replays from the work order and the Codex.
## Text rules: sentence case, short and plain, no digits (every number shown comes from the engine), never the job's answer, no "=" in a first
## step, and a formula comes last, after each of its letters was named in words on this card or an earlier one.
##
## Pass 2 (Naledi, 11-30). The misconception each card is written against, in play order:
##   cascade            - "when a line trips its power just stops"; no: it moves onto the lines left in service.
##   current            - "the lamp uses up the current" / "one wire is enough"; no: charge goes round a closed loop and is never used up.
##   voltage            - "voltage is the stuff that flows"; no: it is the push. The water picture breaks: water drains, charge does not.
##   resistance         - "a thick wire has more in the way, so more resistance"; no: long and thin resists more, and resistance makes heat.
##   power              - "more volts means more power" / "power and energy are the same"; no: power is push times flow, a rate.
##   voltage_shared     - "the homes get the hut's voltage"; no: the cable takes its share of the push first.
##   cable_resistance   - "only the one-way length counts"; no: the current runs out and back, and resistance goes with length over area.
##   currents_add       - "a trunk carries what one branch carries" / "drops do not stack"; no: currents add at a junction, drops add in series.
##   heat_in_cable      - "twice the current, twice the loss"; no: four times, because the current is counted twice.
##   same_power_less_current - "higher voltage means more current"; no: for the same power a higher voltage needs less current.
##   ac                 - "AC carries charge from the plant to the home"; no: the charge rocks back and forth in place.
##   alternator         - "a bigger voltage means a higher frequency"; no: frequency is set by shaft speed and poles, the peak by turns and field.
##   transformer        - "a transformer makes power" / "it works on a battery"; no: power in is power out, and only on AC.
##   per_unit           - "a bus at so many kV is fine or not on its own"; no: judge a voltage as a share of its own nominal.
##   sag_clearance      - "a tight wire hangs straight" / "sag is linear in span"; no: it sags with the span squared, more when hot.
##   creepage           - "an insulator always insulates"; no: a wet salt film conducts along its surface.
##   capacitor          - "current flows straight through a capacitor"; no: charge piles up on its plates; on AC it fills and empties.
##   cable_charging     - "with nothing switched on, no current flows"; no: a cable charges and discharges every cycle.
##   energy_vs_power    - "lots of kWh can carry any load"; no: the inverter caps kW at once, the cells cap kWh in total.
##   phasor             - "current and voltage always rise and fall together"; no: a motor's current lags, and the angle costs current.
##   reactive_power     - "all current does useful work" / "power factor is efficiency"; no: part of it only builds the field.
##   reactance          - "a coil or a capacitor is just a resistor"; no: they hold back AC without heat, and change with frequency.
##   harmonic_resonance - "a capacitor bank can only help"; no: with the supply's reactance it can be tuned onto a harmonic.
##   fault              - "a short circuit stops the current"; no: it removes the load from the path, so the current becomes huge.
##   series_capacitor   - "cancelling reactance is free"; no: the same cut in impedance raises the fault current.
##   three_phases       - "three phases need three return wires"; no: balanced currents add to zero, so they need none.
##   three_phase        - "the neutral carries the plain sum of the currents"; no: they add as arrows at their angles.
##   star_delta         - "a load sees the same voltage however it is wired"; no: delta sees the full line voltage. Line and phase voltage drawn first.
##   motor_start        - "a motor draws its running current from the moment it is switched on"; no: at rest it draws several times that, and the
##                        supply's impedance turns it into a dip (pass 3: its own card, out of star_delta).
##   power_angle        - "a line can carry anything its heat rating allows"; no: the angle has a top, and losing a circuit lowers it.
##   excitation_q       - "the field sets the power a generator makes"; no: the turbine sets P, the field sets Q.
##   tap_changer        - "a fixed tap can fix any voltage problem"; no: it shifts night and peak together, it does not shrink the swing.
##   ferranti           - "the far end of a line is always lower"; no: a lightly loaded long line lifts its far end.
##   loop_flow          - "power goes where the planner sends it"; no: it splits by impedance.
##   n_minus_one        - "a grid that works with everything in is safe"; no: it must work with any one part out.
##   pv_nose            - "voltage just sags a little more as load grows"; no: past the nose it collapses.
##   load_flow          - "a solver reads bus voltages straight off"; no: every bus depends on every other, so it guesses and repeats.
##   q_limit            - "a generator bus always holds its voltage"; no: only until its reactive power hits the ceiling.
##   frequency_balance  - "frequency is set by a clock" / "it falls with voltage"; no: it is the balance of supply and demand.
##   inertia_rocof      - "the frequency drops the instant a unit trips, by a fixed amount"; no: spinning mass sets how fast and how far.
##   droop_reserve      - "one big spare unit is as good as many"; no: headroom spread over many units answers faster.
##   duck_curve         - "more sun is always easier"; no: the dusk ramp outruns slow units.
##   inverters_inertia  - "a watt of sun is a watt of coal to the frequency"; no: inverters add no spinning mass unless set up to.
##   fault_level        - "only the nearest source feeds a fault"; no: every source adds its share.
##   grading            - "the fastest relay is the best relay"; no: the nearest trips first and the others wait a margin.
##   critical_clearing  - "a fault cleared at all is cleared in time"; no: past the critical time the machine slips out of step.
##   merit_order        - "the price is the average cost"; no: the last plant needed sets it.
##   drop_adds_up       - "a tap can fix both peak and night at the far end"; no: it moves the spread, it does not shrink it.
##   reliability_indices - "every fault darkens everyone"; no: switches and fuses limit how many each fault reaches.
##   fuse_saving        - "every fault needs a fuse to blow"; no: most pass, and a recloser can save the fuse.
##   firm_capacity      - "two transformers mean double the capacity"; no: firm is what is left after the largest trips.
##   voltage_rise       - "solar only ever helps the voltage"; no: power flowing back lifts it at noon.

const PRIMERS := {
	# ---------------- prologue (after P0) ----------------
	"cascade": {
		"title": "One trip, then the next", "chapter": "1",
		"steps": [
			"Every line has a rating: the most it can carry. Carry more and the wire heats up, and a relay, which watches the current, starts a timer.",
			"When the timer runs out, a breaker opens the line. The town still wants its power, so it moves onto the lines left in service.",
			"If those lines were already near their rating, they overload too. One trip can pull down the next, and the next.",
			"So grids are planned so that losing any one part leaves everything else inside its rating.",
		],
		"pic": [
			{"t": "plant", "p": [0.1, 0.55], "label": "power station"},
			{"t": "house", "p": [0.9, 0.55], "label": "town", "at": {"2": {"lit": false, "label": "town dark"}, "3": {"lit": true, "label": "town"}}},
			{"t": "wire", "pts": [[0.14, 0.5], [0.25, 0.25], [0.75, 0.25], [0.86, 0.5]], "w": 5, "col": "power", "at": {"1": {"col": "off", "w": 2}}},
			{"t": "flow", "pts": [[0.14, 0.5], [0.25, 0.25], [0.75, 0.25], [0.86, 0.5]], "n": 12, "speed": 0.3, "col": "amp", "e": 1},
			{"t": "wire", "pts": [[0.14, 0.5], [0.25, 0.78], [0.75, 0.78], [0.86, 0.5]], "w": 3, "col": "struct", "at": {"1": {"col": "power", "w": 6}, "2": {"col": "off", "w": 2}, "3": {"col": "struct", "w": 3}}},
			{"t": "flow", "pts": [[0.14, 0.5], [0.25, 0.78], [0.75, 0.78], [0.86, 0.5]], "n": 8, "speed": 0.2, "col": "amp", "at": {"1": {"n": 16, "speed": 0.45}, "2": {"speed": 0.0, "n": 0}, "3": {"n": 8, "speed": 0.2}}},
			{"t": "label", "p": [0.5, 0.13], "text": "over its rating", "col": "bad", "e": 1},
			{"t": "breaker", "p": [0.5, 0.25], "open": true, "label": "breaker opens", "s": 1},
			{"t": "arrow", "from": [0.62, 0.36], "to": [0.62, 0.68], "label": "power moves over", "lp": [0.77, 0.52], "col": "power", "s": 1, "e": 2},
			{"t": "breaker", "p": [0.5, 0.78], "open": true, "label": "over rating, trips too", "s": 2, "e": 3},
			{"t": "wire", "pts": [[0.14, 0.53], [0.86, 0.53]], "w": 3, "col": "struct", "s": 3},
			{"t": "flow", "pts": [[0.14, 0.53], [0.86, 0.53]], "n": 8, "speed": 0.2, "col": "amp", "s": 3},
			{"t": "label", "p": [0.5, 0.64], "text": "a spare path, planned in", "col": "ok", "s": 3},
		],
	},
	# ---------------- chapter 1: the basics before the first job ----------------
	"current": {
		"title": "Current flows round a loop", "chapter": "1", "found": true,
		"steps": [
			"Wires are full of tiny charges. Push them and they all move along together. That flow is the current, written I, measured in amps.",
			"Current flows only round a closed loop: out from the battery, through the lamp and back. None of it is used up on the way.",
			"Open a switch and the loop is broken. The charge stops everywhere at once, and the lamp goes dark.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.12, 0.78], [0.12, 0.22], [0.6, 0.22], [0.6, 0.78], [0.12, 0.78]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.12, 0.78], [0.12, 0.22], [0.6, 0.22], [0.6, 0.78], [0.12, 0.78]], "n": 22, "speed": 0.08, "col": "amp", "at": {"2": {"speed": 0.0}}},
			{"t": "battery", "p": [0.32, 0.78], "label": "battery"},
			{"t": "lamp", "p": [0.6, 0.5], "glow": 0.85, "label": "lamp", "at": {"2": {"glow": 0.0}}},
			{"t": "switch", "p": [0.36, 0.22], "label": "switch", "at": {"2": {"open": true, "label": "switch open"}}},
			{"t": "label", "p": [0.81, 0.25], "text": "charge moving: current", "col": "amp"},
			{"t": "label", "p": [0.36, 0.08], "text": "out", "col": "amp", "s": 1},
			{"t": "label", "p": [0.48, 0.9], "text": "back", "col": "amp", "s": 1},
			{"t": "label", "p": [0.81, 0.45], "text": "none used up", "col": "amp", "s": 1},
			{"t": "label", "p": [0.81, 0.65], "text": "loop broken: no current", "col": "bad", "s": 2},
		],
	},
	"voltage": {
		"title": "Voltage is the push", "chapter": "1", "found": true,
		"steps": [
			"Charge needs a push to move. That push is the voltage, written V and measured in volts. Picture water between two tanks.",
			"The bigger the height difference, the harder the water is pushed through the pipe. A battery keeps one side high, like a pump.",
			"The picture has a limit. Water drains away until the tanks are level, but charge is never used up: the lamp spends the push.",
		],
		"pic": [
			{"t": "tank", "r": [0.06, 0.2, 0.12, 0.52], "fill": 0.6, "label": "high tank", "at": {"1": {"fill": 0.92}, "2": {"fill": 0.5}}},
			{"t": "tank", "r": [0.32, 0.2, 0.12, 0.52], "fill": 0.4, "label": "low tank", "at": {"1": {"fill": 0.18}, "2": {"fill": 0.5}}},
			{"t": "wire", "pts": [[0.18, 0.68], [0.32, 0.68]], "w": 6, "col": "water"},
			{"t": "flow", "pts": [[0.18, 0.68], [0.32, 0.68]], "n": 4, "speed": 0.4, "col": "water", "at": {"1": {"speed": 1.2}, "2": {"speed": 0.0}}},
			{"t": "label", "p": [0.25, 0.09], "text": "height pushes water", "col": "water", "s": 1},
			{"t": "label", "p": [0.25, 0.93], "text": "water runs out", "col": "bad", "s": 2},
			{"t": "wire", "pts": [[0.6, 0.72], [0.6, 0.25], [0.9, 0.25], [0.9, 0.72], [0.6, 0.72]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.6, 0.72], [0.6, 0.25], [0.9, 0.25], [0.9, 0.72], [0.6, 0.72]], "n": 16, "speed": 0.06, "col": "amp", "at": {"1": {"speed": 0.16}}},
			{"t": "battery", "p": [0.73, 0.72], "label": "battery"},
			{"t": "lamp", "p": [0.9, 0.48], "glow": 0.4, "label": "lamp", "at": {"1": {"glow": 0.95}}},
			{"t": "label", "p": [0.75, 0.11], "text": "push: voltage, V", "col": "volt", "at": {"1": {"text": "more push, more flow"}}},
			{"t": "label", "p": [0.73, 0.4], "text": "charge goes round", "col": "amp", "s": 2},
		],
	},
	"resistance": {
		"title": "Resistance slows the flow", "chapter": "1", "found": true,
		"steps": [
			"Anything that makes it hard for charge to move is resistance, written R and measured in ohms. Every wire has a little.",
			"A long wire resists more than a short one. A thin wire resists more than a thick one, as a narrow pipe holds back water.",
			"Pushing charge through resistance warms the wire. That heat is energy taken from the push, so less is left for the lamp.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.08, 0.72], [0.08, 0.3], [0.4, 0.3]], "w": 3, "col": "struct", "e": 1},
			{"t": "resistor", "a": [0.4, 0.3], "b": [0.6, 0.3], "label": "resistance, R", "e": 1},
			{"t": "wire", "pts": [[0.6, 0.3], [0.92, 0.3], [0.92, 0.72], [0.08, 0.72]], "w": 3, "col": "struct", "e": 1},
			{"t": "flow", "pts": [[0.08, 0.72], [0.08, 0.3], [0.92, 0.3], [0.92, 0.72], [0.08, 0.72]], "n": 14, "speed": 0.08, "col": "amp", "e": 1},
			{"t": "battery", "p": [0.5, 0.72], "label": "battery", "e": 1},
			{"t": "label", "p": [0.5, 0.5], "text": "less current round the whole loop", "col": "amp", "e": 1},
			{"t": "wire", "pts": [[0.08, 0.3], [0.92, 0.3]], "w": 2, "col": "struct", "s": 1, "at": {"2": {"col": "power", "w": 3}}},
			{"t": "flow", "pts": [[0.08, 0.3], [0.92, 0.3]], "n": 10, "speed": 0.05, "col": "amp", "s": 1},
			{"t": "label", "p": [0.5, 0.16], "text": "long and thin: more R", "col": "struct", "s": 1},
			{"t": "wire", "pts": [[0.08, 0.7], [0.42, 0.7]], "w": 9, "col": "struct", "s": 1},
			{"t": "flow", "pts": [[0.08, 0.7], [0.42, 0.7]], "n": 8, "speed": 0.5, "col": "amp", "s": 1},
			{"t": "label", "p": [0.25, 0.84], "text": "short and thick: less R", "col": "struct", "s": 1},
			{"t": "label", "p": [0.7, 0.44], "text": "warm wire: energy lost as heat", "col": "power", "s": 2},
		],
	},
	"power": {
		"title": "Power is push times flow", "chapter": "1", "found": true,
		"steps": [
			"How bright a lamp burns depends on two things: how hard the charge is pushed, and how much of it flows each second.",
			"Power is how fast energy is delivered, written P, in watts. A kilowatt, kW, is a thousand watts; a megawatt, MW, a million.",
			"Double the push or double the flow and the power doubles. So power is voltage times current: P = V × I.",
		],
		"pic": [
			{"t": "lamp", "p": [0.14, 0.42], "glow": 0.45, "label": "lamp", "at": {"2": {"glow": 1.0}}},
			{"t": "bar", "p": [0.36, 0.84], "h": 0.24, "w": 0.07, "label": "push, V", "col": "volt", "at": {"2": {"h": 0.48}}},
			{"t": "bar", "p": [0.5, 0.84], "h": 0.24, "w": 0.07, "label": "flow, I", "col": "amp"},
			{"t": "bar", "p": [0.76, 0.84], "h": 0.2, "w": 0.1, "label": "power, P", "col": "power", "s": 1, "at": {"2": {"h": 0.4}}},
			{"t": "label", "p": [0.76, 0.12], "text": "watts: energy each second", "col": "power", "s": 1},
			{"t": "label", "p": [0.4, 0.12], "text": "power: P = V × I", "col": "power", "s": 2},
		],
	},
	"voltage_shared": {
		"title": "The cable takes its share", "chapter": "1",
		"steps": [
			"The hut pushes current out along one core of the cable, through the lamps, and back along the other core. It is one loop.",
			"Every part of the loop takes a share of the push. The cable takes a little, and the lamps get what is left.",
			"Lamps left with too little push glow dim. That is a brownout. What counts is the voltage at the homes, not at the hut.",
			"The cable's share is its current times its resistance: V = I × R. More current or more resistance means dimmer homes.",
		],
		"pic": [
			{"t": "source", "p": [0.27, 0.36], "label": "hut"},
			{"t": "wire", "pts": [[0.3, 0.28], [0.72, 0.28]], "w": 3, "col": "struct"},
			{"t": "wire", "pts": [[0.3, 0.44], [0.72, 0.44]], "w": 3, "col": "struct"},
			{"t": "wire", "pts": [[0.72, 0.28], [0.74, 0.28], [0.74, 0.31]], "w": 3, "col": "struct"},
			{"t": "wire", "pts": [[0.74, 0.41], [0.74, 0.44], [0.72, 0.44]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.3, 0.28], [0.72, 0.28], [0.72, 0.44], [0.3, 0.44]], "n": 14, "speed": 0.1, "col": "amp", "at": {"3": {"speed": 0.22, "n": 20}}},
			{"t": "lamp", "p": [0.74, 0.36], "glow": 0.95, "label": "homes", "at": {"1": {"glow": 0.75}, "2": {"glow": 0.35}, "3": {"glow": 0.2}}},
			{"t": "label", "p": [0.5, 0.18], "text": "out", "col": "amp"},
			{"t": "label", "p": [0.5, 0.54], "text": "back", "col": "amp"},
			{"t": "bar", "p": [0.12, 0.82], "h": 0.5, "w": 0.06, "label": "voltage at hut", "col": "volt"},
			{"t": "bar", "p": [0.86, 0.82], "h": 0.5, "w": 0.06, "label": "voltage at homes", "col": "volt", "at": {"1": {"h": 0.44}, "2": {"h": 0.34, "col": "volt"}, "3": {"h": 0.28}}},
			{"t": "bar", "p": [0.5, 0.82], "h": 0.06, "w": 0.06, "label": "cable's share", "col": "volt", "s": 1, "at": {"2": {"h": 0.16}, "3": {"h": 0.22}}},
			{"t": "curve", "pts": [[0.8, 0.44], [0.93, 0.44]], "dash": true, "col": "limit", "label": "lowest for lamps", "lp": [0.87, 0.24], "s": 2},
			{"t": "label", "p": [0.5, 0.07], "text": "brownout: the homes are dim", "col": "bad", "s": 2, "at": {"3": {"text": "cable's share: V = I × R", "col": "volt"}}},
		],
	},
	"cable_resistance": {
		"title": "Long and thin resists more", "chapter": "1", "demo": "cable",
		"steps": [
			"A cable resists the current a little for every metre it runs. The current runs it twice: out on one core and back on the other.",
			"Twice the length gives twice the resistance. Twice the copper's cross-section, its area, gives half the resistance.",
			"Fat copper costs more per metre. Now try it: move the length and the thickness, and watch the voltage at the lamp and the heat lost.",
		],
		"pic": [
			{"t": "source", "p": [0.08, 0.3], "label": "hut"},
			{"t": "wire", "pts": [[0.11, 0.24], [0.86, 0.24]], "w": 2, "col": "struct", "k": "c1"},
			{"t": "wire", "pts": [[0.11, 0.36], [0.86, 0.36]], "w": 2, "col": "struct", "k": "c2"},
			{"t": "flow", "pts": [[0.11, 0.24], [0.86, 0.24], [0.86, 0.36], [0.11, 0.36]], "n": 16, "speed": 0.05, "col": "amp", "k": "cf"},
			{"t": "lamp", "p": [0.9, 0.3], "glow": 0.3, "label": "lamp", "k": "cl"},
			{"t": "label", "p": [0.5, 0.12], "text": "out on one core", "col": "amp", "k": "co", "at": {"1": {"text": "long and thin: more R", "col": "struct"}}, "demo": {"text": "out on one core", "col": "amp"}},
			{"t": "label", "p": [0.5, 0.48], "text": "back on the other", "col": "amp", "k": "cb"},
			{"t": "source", "p": [0.08, 0.72], "label": "hut", "s": 1, "nodemo": true},
			{"t": "wire", "pts": [[0.11, 0.67], [0.46, 0.67]], "w": 7, "col": "struct", "s": 1, "nodemo": true},
			{"t": "wire", "pts": [[0.11, 0.77], [0.46, 0.77]], "w": 7, "col": "struct", "s": 1, "nodemo": true},
			{"t": "flow", "pts": [[0.11, 0.67], [0.46, 0.67], [0.46, 0.77], [0.11, 0.77]], "n": 10, "speed": 0.14, "col": "amp", "s": 1, "nodemo": true},
			{"t": "lamp", "p": [0.5, 0.72], "glow": 0.9, "label": "lamp", "s": 1, "nodemo": true},
			{"t": "label", "p": [0.76, 0.64], "text": "short and thick: less R", "col": "struct", "s": 1, "nodemo": true},
			{"t": "label", "p": [0.76, 0.78], "text": "but it costs more per metre", "col": "struct", "s": 2, "nodemo": true},
		],
	},
	"currents_add": {
		"title": "Currents add at a junction", "chapter": "1",
		"steps": [
			"At a junction the current coming in equals the current going out, split between the branches. None is lost or made.",
			"So the shared trunk of a feeder carries the current of every home behind it. Each branch carries only its own hamlet's current.",
			"A far home sees two voltage drops in a row, the trunk's and its branch's. A voltage drop is the share of the push a stretch of cable takes.",
		],
		"pic": [
			{"t": "source", "p": [0.08, 0.5], "label": "hut"},
			{"t": "wire", "pts": [[0.11, 0.5], [0.42, 0.5]], "w": 5, "col": "struct", "at": {"1": {"w": 9, "col": "amp"}}},
			{"t": "flow", "pts": [[0.11, 0.5], [0.42, 0.5]], "n": 10, "speed": 0.5, "col": "amp"},
			{"t": "box", "r": [0.42, 0.44, 0.06, 0.12], "label": "junction"},
			{"t": "wire", "pts": [[0.48, 0.5], [0.58, 0.24], [0.84, 0.24]], "w": 4, "col": "struct"},
			{"t": "flow", "pts": [[0.48, 0.5], [0.58, 0.24], [0.84, 0.24]], "n": 5, "speed": 0.25, "col": "amp"},
			{"t": "wire", "pts": [[0.48, 0.5], [0.58, 0.76], [0.84, 0.76]], "w": 4, "col": "struct"},
			{"t": "flow", "pts": [[0.48, 0.5], [0.58, 0.76], [0.84, 0.76]], "n": 5, "speed": 0.25, "col": "amp"},
			{"t": "house", "p": [0.89, 0.24], "label": "near hamlet"},
			{"t": "house", "p": [0.89, 0.76], "label": "far hamlet"},
			{"t": "label", "p": [0.27, 0.38], "text": "current in", "col": "amp", "at": {"1": {"text": "trunk: both currents"}}},
			{"t": "label", "p": [0.69, 0.5], "text": "split two ways", "col": "amp"},
			{"t": "label", "p": [0.7, 0.13], "text": "its own current", "col": "amp", "s": 1},
			{"t": "label", "p": [0.7, 0.87], "text": "its own current", "col": "amp", "s": 1},
			{"t": "label", "p": [0.27, 0.62], "text": "first drop", "col": "volt", "s": 2},
			{"t": "label", "p": [0.66, 0.64], "text": "second drop", "col": "volt", "s": 2},
		],
	},
	"heat_in_cable": {
		"title": "Current squared makes heat", "chapter": "1",
		"steps": [
			"Current pushed through resistance warms the cable. That heat is power the far end never receives.",
			"Double the current and the heat is four times as much. Triple it and the heat is nine times as much.",
			"The current counts twice. The cable's share of the push is I × R, and power is push times flow, so the heat is I² × R.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.05, 0.36], [0.35, 0.36]], "w": 5, "col": "power"},
			{"t": "flow", "pts": [[0.05, 0.36], [0.35, 0.36]], "n": 8, "speed": 0.4, "col": "amp"},
			{"t": "label", "p": [0.2, 0.22], "text": "warm cable: power lost", "col": "power"},
			{"t": "axes", "r": [0.46, 0.14, 0.46, 0.7], "x": "current", "y": "heat in cable", "s": 1},
			{"t": "curve", "pts": [[0.46, 0.84], [0.494, 0.833], [0.528, 0.812], [0.562, 0.776], [0.596, 0.727], [0.63, 0.665], [0.664, 0.585], [0.698, 0.49], [0.732, 0.38], [0.766, 0.257], [0.79, 0.16]], "col": "power", "s": 1},
			{"t": "bar", "p": [0.6, 0.84], "h": 0.12, "w": 0.04, "label": "heat at I", "col": "power", "s": 1},
			{"t": "bar", "p": [0.74, 0.84], "h": 0.48, "w": 0.04, "label": "at twice I", "col": "power", "s": 1},
			{"t": "label", "p": [0.6, 0.3], "text": "four times the heat", "col": "power", "s": 1},
			{"t": "label", "p": [0.2, 0.62], "text": "heat: I² × R", "col": "power", "s": 2},
		],
	},
	"same_power_less_current": {
		"title": "Same power, less current", "chapter": "1", "demo": "volts",
		"steps": [
			"The same power can travel as a small push with a big flow, or a big push with a small flow. Power is push times flow.",
			"A converter raises the voltage onto the line, and a partner lowers it again for the load. Each wastes a little.",
			"Raise the voltage and the current falls by the same factor, so the cable's heat falls by that factor squared.",
			"Now try it: pick the voltage on the line and watch the current in the cable and the heat lost on the way.",
		],
		"pic": [
			{"t": "source", "p": [0.08, 0.26], "label": "hut"},
			{"t": "wire", "pts": [[0.11, 0.26], [0.86, 0.26]], "w": 5, "col": "struct", "at": {"2": {"col": "power", "w": 7}}},
			{"t": "flow", "pts": [[0.11, 0.26], [0.86, 0.26]], "n": 18, "speed": 0.35, "col": "amp"},
			{"t": "lamp", "p": [0.9, 0.26], "glow": 0.8, "label": "load"},
			{"t": "label", "p": [0.5, 0.12], "text": "small push, big flow", "col": "struct"},
			{"t": "source", "p": [0.08, 0.7], "label": "hut"},
			{"t": "wire", "pts": [[0.11, 0.7], [0.86, 0.7]], "w": 2, "col": "struct", "k": "vw"},
			{"t": "flow", "pts": [[0.11, 0.7], [0.86, 0.7]], "n": 5, "speed": 0.12, "col": "amp", "k": "vf", "at": {"3": {"speed": 0.2, "n": 6}}},
			{"t": "lamp", "p": [0.9, 0.7], "glow": 0.8, "label": "load"},
			{"t": "label", "p": [0.5, 0.56], "text": "big push, small flow", "col": "struct", "k": "vl"},
			{"t": "box", "r": [0.14, 0.64, 0.07, 0.12], "label": "raise", "s": 1},
			{"t": "box", "r": [0.77, 0.64, 0.07, 0.12], "label": "lower", "s": 1},
			{"t": "label", "p": [0.5, 0.4], "text": "hot cable", "col": "power", "s": 2},
			{"t": "label", "p": [0.5, 0.85], "text": "cool cable", "col": "ok", "k": "vh", "s": 2},
		],
	},
	# ---------------- chapter 2 ----------------
	"ac": {
		"title": "Alternating current, AC", "chapter": "2", "found": true,
		"steps": [
			"A battery always pushes the same way, so the current goes one way round the loop. That is direct current, DC.",
			"A spinning generator pushes one way, then the other, over and over. The charge just rocks back and forth: alternating current, AC.",
			"One full swing out and back is a cycle. The number of cycles each second is the frequency, written f, in hertz.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.06, 0.76], [0.06, 0.24], [0.34, 0.24], [0.34, 0.76], [0.06, 0.76]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.06, 0.76], [0.06, 0.24], [0.34, 0.24], [0.34, 0.76], [0.06, 0.76]], "n": 14, "speed": 0.1, "col": "amp", "at": {"1": {"speed": 0.0}}},
			{"t": "battery", "p": [0.2, 0.76], "label": "battery", "e": 1},
			{"t": "gen", "p": [0.2, 0.76], "label": "generator", "s": 1},
			{"t": "lamp", "p": [0.34, 0.5], "glow": 0.8, "label": "lamp"},
			{"t": "label", "p": [0.19, 0.42], "text": "one way", "col": "amp", "e": 1},
			{"t": "arrow", "from": [0.2, 0.11], "to": [0.32, 0.11], "label": "", "col": "amp", "s": 1},
			{"t": "arrow", "from": [0.2, 0.11], "to": [0.08, 0.11], "label": "", "col": "amp", "s": 1},
			{"t": "label", "p": [0.19, 0.42], "text": "back and forth", "col": "amp", "s": 1},
			{"t": "axes", "r": [0.46, 0.14, 0.46, 0.32], "x": "time", "y": "push"},
			{"t": "curve", "pts": [[0.46, 0.3], [0.92, 0.3]], "col": "volt", "e": 1},
			{"t": "label", "p": [0.69, 0.06], "text": "DC: a steady push", "col": "volt", "e": 1},
			{"t": "sine", "r": [0.46, 0.16, 0.46, 0.6], "cycles": 2, "phase": 0, "col": "volt", "s": 1},
			{"t": "label", "p": [0.69, 0.06], "text": "AC: it swings both ways", "col": "volt", "s": 1, "at": {"2": {"text": "frequency f: cycles each second", "col": "freq"}}},
			{"t": "arrow", "from": [0.46, 0.85], "to": [0.69, 0.85], "label": "one cycle", "lp": [0.8, 0.85], "col": "freq", "s": 2},
		],
	},
	"alternator": {
		"title": "How an alternator makes AC", "chapter": "2", "demo": "alternator",
		"steps": [
			"A magnet spins past a coil. Each time a north and a south pole sweep by, the coil's voltage swings up and down once: one cycle.",
			"More poles or a faster shaft give more cycles a second. The peak grows with the turns, the magnet's strength and how fast poles sweep past.",
			"Meters show the rms value: the steady voltage that would warm a lamp just as much. The peak is higher by the square root of two.",
			"Now try it: pick the shaft speed and the number of poles, and watch the frequency, the peak and the rms.",
		],
		"pic": [
			{"t": "gen", "p": [0.15, 0.45], "label": "spinning magnet", "at": {"3": {"label": "shaft speed, poles"}}},
			{"t": "arrow", "from": [0.26, 0.45], "to": [0.4, 0.45], "label": "coil voltage", "col": "volt"},
			{"t": "curve", "pts": [[0.44, 0.45], [0.94, 0.45]], "col": "limit"},
			{"t": "sine", "r": [0.44, 0.14, 0.5, 0.62], "cycles": 2, "phase": 0, "amp": 0.55, "col": "volt", "k": "as", "at": {"1": {"cycles": 4, "amp": 1.0}}},
			{"t": "label", "p": [0.69, 0.9], "text": "one swing per pole pair", "col": "freq", "k": "al", "at": {"1": {"text": "more poles or speed: more cycles"}}},
			{"t": "curve", "pts": [[0.44, 0.14], [0.94, 0.14]], "col": "volt", "faint": true, "label": "peak", "lp": [0.9, 0.07], "s": 2, "k": "ap"},
			{"t": "curve", "pts": [[0.44, 0.231], [0.94, 0.231]], "col": "volt", "faint": true, "label": "rms", "lp": [0.9, 0.3], "s": 2, "k": "ar"},
		],
	},
	"transformer": {
		"title": "A transformer trades V for I", "chapter": "2",
		"steps": [
			"Two coils share one iron core. Changing current in the first coil makes a changing magnetic field, and that pushes a voltage in the second.",
			"The voltage ratio is the turns ratio: more turns on the output side give a higher voltage there. A kilovolt, kV, is a thousand volts.",
			"Power in is about power out. So when the voltage goes up, the current goes down by the same ratio, and the line's heat by that ratio squared.",
			"Only a changing field drives the second coil, so it works on AC, not DC. It is rated in kVA: the volts times amps it can carry.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.06, 0.45], [0.46, 0.45]], "w": 3, "col": "struct", "at": {"2": {"col": "power", "w": 7}}},
			{"t": "transformer", "p": [0.5, 0.45], "label": "two coils, one core"},
			{"t": "wire", "pts": [[0.54, 0.45], [0.94, 0.45]], "w": 3, "col": "struct"},
			{"t": "label", "p": [0.32, 0.3], "text": "first coil", "col": "volt", "at": {"1": {"text": "few turns: low V"}}},
			{"t": "label", "p": [0.68, 0.3], "text": "second coil", "col": "volt", "at": {"1": {"text": "many turns: high V"}}},
			{"t": "flow", "pts": [[0.06, 0.45], [0.46, 0.45]], "n": 14, "speed": 0.35, "col": "amp", "s": 2},
			{"t": "flow", "pts": [[0.54, 0.45], [0.94, 0.45]], "n": 4, "speed": 0.1, "col": "amp", "s": 2},
			{"t": "label", "p": [0.2, 0.6], "text": "large current", "col": "amp", "s": 2},
			{"t": "label", "p": [0.8, 0.6], "text": "small current", "col": "amp", "s": 2},
			{"t": "label", "p": [0.5, 0.86], "text": "AC only, rated in kVA", "col": "limit", "s": 3},
		],
	},
	"per_unit": {
		"title": "Volts as a share of nominal", "chapter": "2",
		"steps": [
			"A bus is a point where lines and machines meet. Each bus is built for its own voltage, called its nominal, and the levels differ hugely.",
			"Per unit, pu, writes a voltage as a share of its nominal. One pu is exactly nominal on any level, whatever the kV.",
			"So one band, from a little under one pu to a little over, judges every bus at once. Below it lamps dim; above it things wear out.",
		],
		"pic": [
			{"t": "bar", "p": [0.25, 0.84], "h": 0.12, "w": 0.1, "label": "street bus", "col": "volt", "at": {"1": {"h": 0.45}}},
			{"t": "bar", "p": [0.5, 0.84], "h": 0.35, "w": 0.1, "label": "town bus", "col": "volt", "at": {"1": {"h": 0.45}, "2": {"h": 0.36, "col": "volt", "label": "town bus: low"}}},
			{"t": "bar", "p": [0.75, 0.84], "h": 0.66, "w": 0.1, "label": "long line bus", "col": "volt", "at": {"1": {"h": 0.45}}},
			{"t": "label", "p": [0.5, 0.07], "text": "in volts: hard to compare", "col": "volt", "at": {"1": {"text": "in pu: one pu on every level", "col": "volt"}}},
			{"t": "curve", "pts": [[0.14, 0.39], [0.86, 0.39]], "dash": true, "col": "limit", "label": "one pu", "lp": [0.07, 0.39], "s": 1},
			{"t": "curve", "pts": [[0.14, 0.33], [0.86, 0.33]], "dash": true, "col": "limit", "s": 2},
			{"t": "curve", "pts": [[0.14, 0.45], [0.86, 0.45]], "dash": true, "col": "limit", "label": "band", "lp": [0.93, 0.39], "s": 2},
		],
	},
	"sag_clearance": {
		"title": "Wires sag, and sag more hot", "chapter": "2",
		"steps": [
			"A wire strung between two supports hangs in a curve. How far its lowest point drops is the sag.",
			"Sag grows with the square of the span: half the span gives about a quarter of the sag. Pulling the wire tighter also reduces it.",
			"Current heats the wire, the metal stretches and it hangs lower. The worst hour is the hottest, most loaded one.",
			"Below the lowest point there must be a safe gap to the ground, a road or a river. That gap is the clearance.",
		],
		"pic": [
			{"t": "tower", "p": [0.14, 0.42], "label": "support"},
			{"t": "tower", "p": [0.86, 0.42], "label": "support"},
			{"t": "curve", "pts": [[0.14, 0.27], [0.86, 0.27]], "dash": true, "col": "limit"},
			{"t": "curve", "pts": [[0.14, 0.27], [0.32, 0.38], [0.5, 0.42], [0.68, 0.38], [0.86, 0.27]], "col": "struct", "at": {"2": {"col": "off"}}},
			{"t": "arrow", "from": [0.5, 0.27], "to": [0.5, 0.41], "label": "sag", "lp": [0.56, 0.335], "col": "struct", "e": 2},
			{"t": "tower", "p": [0.5, 0.42], "label": "extra support", "lp": [0.5, 0.5], "s": 1, "e": 2},
			{"t": "curve", "pts": [[0.14, 0.27], [0.32, 0.31], [0.5, 0.27]], "col": "struct", "s": 1, "e": 2},
			{"t": "curve", "pts": [[0.5, 0.27], [0.68, 0.31], [0.86, 0.27]], "col": "struct", "s": 1, "e": 2},
			{"t": "label", "p": [0.5, 0.1], "text": "half the span, a quarter of the sag", "col": "struct", "s": 1, "e": 2},
			{"t": "curve", "pts": [[0.14, 0.27], [0.32, 0.52], [0.5, 0.6], [0.68, 0.52], [0.86, 0.27]], "col": "power", "s": 2},
			{"t": "label", "p": [0.5, 0.1], "text": "hot wire stretches", "col": "power", "s": 2},
			{"t": "label", "p": [0.3, 0.68], "text": "hot: hangs lower", "col": "power", "s": 2},
			{"t": "wire", "pts": [[0.05, 0.88], [0.95, 0.88]], "w": 2, "col": "off", "label": "ground", "lp": [0.1, 0.8]},
			{"t": "arrow", "from": [0.5, 0.61], "to": [0.5, 0.87], "label": "clearance", "lp": [0.61, 0.76], "col": "limit", "s": 3},
		],
	},
	"creepage": {
		"title": "Salt makes a path for current", "chapter": "2",
		"steps": [
			"An insulator holds a live wire off its support, which is earthed: joined to the ground. Current could leak along its surface.",
			"Dry and clean, it blocks current. Sea salt and fog lay a wet film that conducts, and it can flash over: a spark races along it and the line trips.",
			"The defence is a longer surface path, called creepage. Dirtier air, such as beside the sea, needs more creepage per kV.",
			"A string of discs hangs the wire below the arm. A longer string gives more creepage but lowers the wire, eating into its clearance.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.06, 0.2], [0.5, 0.2]], "w": 4, "col": "struct", "label": "live wire", "lp": [0.12, 0.1]},
			{"t": "curve", "pts": [[0.28, 0.22], [0.24, 0.3], [0.32, 0.38], [0.24, 0.46], [0.32, 0.54], [0.24, 0.62], [0.28, 0.68]], "col": "struct", "label": "insulator", "lp": [0.42, 0.44],
				"at": {"1": {"col": "bad", "label": "wet film conducts"}, "2": {"col": "struct", "label": "creepage: surface path", "lp": [0.46, 0.44], "pts": [[0.28, 0.22], [0.23, 0.26], [0.33, 0.3], [0.23, 0.34], [0.33, 0.38], [0.23, 0.42], [0.33, 0.46], [0.23, 0.5], [0.33, 0.54], [0.23, 0.58], [0.33, 0.62], [0.28, 0.68]]}}},
			{"t": "wire", "pts": [[0.14, 0.7], [0.42, 0.7]], "w": 6, "col": "off", "label": "earthed arm", "lp": [0.28, 0.81]},
			{"t": "arrow", "from": [0.05, 0.44], "to": [0.2, 0.44], "label": "salt fog", "col": "bad", "s": 1},
			{"t": "wire", "pts": [[0.66, 0.18], [0.92, 0.18]], "w": 6, "col": "off", "label": "arm", "lp": [0.79, 0.08], "s": 3},
			{"t": "curve", "pts": [[0.79, 0.2], [0.75, 0.26], [0.83, 0.32], [0.75, 0.38], [0.83, 0.44], [0.79, 0.5]], "col": "struct", "label": "string", "lp": [0.9, 0.35], "s": 3},
			{"t": "wire", "pts": [[0.62, 0.52], [0.96, 0.52]], "w": 4, "col": "struct", "s": 3},
			{"t": "wire", "pts": [[0.62, 0.9], [0.96, 0.9]], "w": 2, "col": "off", "label": "ground", "lp": [0.7, 0.84], "s": 3},
			{"t": "arrow", "from": [0.88, 0.54], "to": [0.88, 0.88], "label": "less clearance", "lp": [0.74, 0.72], "col": "limit", "s": 3},
		],
	},
	"capacitor": {
		"title": "A capacitor stores charge", "chapter": "2", "found": true,
		"steps": [
			"Two metal plates close together, with insulation between them, make a capacitor. Charge cannot cross the gap.",
			"Push one way and charge piles up on one plate and leaves the other. Current flows only while the plates fill.",
			"On AC the push reverses every half cycle, so the plates fill one way, then the other. Current keeps flowing in and out.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.33, 0.25], [0.1, 0.25], [0.1, 0.8], [0.6, 0.8], [0.6, 0.25], [0.37, 0.25]], "w": 3, "col": "struct"},
			{"t": "wire", "pts": [[0.33, 0.13], [0.33, 0.37]], "w": 7, "col": "struct"},
			{"t": "wire", "pts": [[0.37, 0.13], [0.37, 0.37]], "w": 7, "col": "struct"},
			{"t": "label", "p": [0.35, 0.47], "text": "insulation gap", "col": "off"},
			{"t": "label", "p": [0.8, 0.25], "text": "two plates", "col": "struct"},
			{"t": "battery", "p": [0.35, 0.8], "label": "battery", "s": 1, "e": 2},
			{"t": "flow", "pts": [[0.35, 0.8], [0.1, 0.8], [0.1, 0.25], [0.32, 0.25]], "n": 6, "speed": 0.1, "col": "amp", "s": 1, "at": {"2": {"rock": true, "speed": 0.5, "amp": 0.05}}},
			{"t": "flow", "pts": [[0.38, 0.25], [0.6, 0.25], [0.6, 0.8], [0.35, 0.8]], "n": 6, "speed": 0.1, "col": "amp", "s": 1, "at": {"2": {"rock": true, "speed": 0.5, "amp": 0.05}}},
			{"t": "label", "p": [0.8, 0.45], "text": "plates filling", "col": "volt", "s": 1, "at": {"2": {"text": "one way, then back"}}},
			{"t": "gen", "p": [0.35, 0.8], "label": "AC generator", "s": 2},
			{"t": "arrow", "from": [0.8, 0.66], "to": [0.92, 0.66], "label": "", "col": "amp", "s": 2},
			{"t": "arrow", "from": [0.8, 0.66], "to": [0.68, 0.66], "label": "", "col": "amp", "s": 2},
			{"t": "label", "p": [0.8, 0.8], "text": "current in and out", "col": "amp", "s": 2},
		],
	},
	"cable_charging": {
		"title": "A cable is a long capacitor", "chapter": "2",
		"steps": [
			"In a cable the live core sits close to the earthed metal sleeve, the screen, all the way along. Together they make a capacitor as long as the cable.",
			"On AC that capacitor fills and empties every cycle, so current flows in the cable even with nothing switched on at the far end.",
			"The charging current grows with the length and with the voltage. It warms the cable and uses up part of its rating.",
			"An overhead line does the same far more weakly: its wires are metres apart in air. A cable also costs much more per kilometre.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.06, 0.26], [0.62, 0.26]], "w": 2, "col": "off", "label": "earthed screen", "lp": [0.34, 0.15]},
			{"t": "wire", "pts": [[0.06, 0.36], [0.62, 0.36]], "w": 4, "col": "struct", "label": "core", "lp": [0.04, 0.36]},
			{"t": "wire", "pts": [[0.06, 0.46], [0.62, 0.46]], "w": 2, "col": "off", "label": "screen, all round", "lp": [0.34, 0.55]},
			{"t": "breaker", "p": [0.67, 0.36], "open": true, "label": "far end open"},
			{"t": "arrow", "from": [0.2, 0.35], "to": [0.2, 0.28], "label": "", "col": "amp", "s": 1},
			{"t": "arrow", "from": [0.34, 0.35], "to": [0.34, 0.28], "label": "", "col": "amp", "s": 1},
			{"t": "arrow", "from": [0.48, 0.35], "to": [0.48, 0.28], "label": "", "col": "amp", "s": 1},
			{"t": "label", "p": [0.34, 0.67], "text": "charging current, no load", "col": "amp", "s": 1},
			{"t": "bar", "p": [0.86, 0.6], "h": 0.1, "w": 0.06, "label": "charging current", "col": "amp", "s": 1, "at": {"2": {"h": 0.36}}},
			{"t": "label", "p": [0.86, 0.14], "text": "longer, higher V", "col": "amp", "s": 2, "at": {"3": {"text": "cable: strong"}}},
			{"t": "tower", "p": [0.12, 0.84], "label": "pole", "s": 3},
			{"t": "tower", "p": [0.4, 0.84], "label": "pole", "s": 3},
			{"t": "curve", "pts": [[0.12, 0.68], [0.26, 0.72], [0.4, 0.68]], "col": "amp", "faint": true, "s": 3},
			{"t": "label", "p": [0.62, 0.78], "text": "overhead: weak", "col": "amp", "s": 3},
		],
	},
	"energy_vs_power": {
		"title": "Power is rate, energy is store", "chapter": "2",
		"steps": [
			"Power, in kW, is how fast energy flows right now. Energy, in kWh (kilowatt-hours), is how much is stored: power kept up for a time.",
			"A battery has two limits. Its inverter, which turns the cells' DC into AC, caps the power at once; its cells cap the total energy.",
			"Cells are kept away from completely empty and completely full, so only a middle window is usable, and a little is lost on the way.",
			"To ride out the loss of a supply, check both: enough kW for the peak, and enough kWh for every hour until help returns.",
		],
		"pic": [
			{"t": "tank", "r": [0.16, 0.16, 0.14, 0.62], "fill": 0.7, "label": "cells: energy, kWh"},
			{"t": "wire", "pts": [[0.3, 0.7], [0.74, 0.7]], "w": 5, "col": "water"},
			{"t": "flow", "pts": [[0.3, 0.7], [0.74, 0.7]], "n": 8, "speed": 0.4, "col": "water"},
			{"t": "house", "p": [0.82, 0.68], "label": "load"},
			{"t": "label", "p": [0.52, 0.54], "text": "flow now: power, kW", "col": "power"},
			{"t": "box", "r": [0.46, 0.64, 0.08, 0.12], "label": "inverter caps kW", "s": 1},
			{"t": "curve", "pts": [[0.13, 0.26], [0.33, 0.26]], "dash": true, "col": "limit", "s": 2},
			{"t": "curve", "pts": [[0.13, 0.68], [0.33, 0.68]], "dash": true, "col": "limit", "s": 2},
			{"t": "label", "p": [0.06, 0.47], "text": "usable", "col": "power", "s": 2},
			{"t": "label", "p": [0.52, 0.14], "text": "kW for the peak, kWh for the hours", "col": "power", "s": 3},
		],
	},
	# ---------------- chapter 3 ----------------
	"phasor": {
		"title": "Out of step: the phase angle", "chapter": "3", "found": true, "demo": "phasor",
		"steps": [
			"On AC the voltage and the current both swing. In a lamp they peak at the same moment: they are in phase.",
			"In a motor the current peaks a little after the voltage: it lags. The delay is an angle, where a whole cycle is a full turn.",
			"Draw each swing as an arrow that turns once a cycle: a phasor. The angle between the voltage and current arrows is the phase angle.",
			"Now try it: change the angle between current and voltage, and watch the line current needed for the same useful power.",
		],
		"pic": [
			{"t": "curve", "pts": [[0.38, 0.46], [0.94, 0.46]], "col": "limit"},
			{"t": "sine", "r": [0.38, 0.16, 0.56, 0.6], "cycles": 2, "phase": 0, "col": "volt"},
			{"t": "sine", "r": [0.38, 0.16, 0.56, 0.6], "cycles": 2, "phase": 0, "amp": 0.6, "col": "amp", "k": "ps", "at": {"1": {"phase": 50}}},
			{"t": "label", "p": [0.5, 0.07], "text": "voltage", "col": "volt"},
			{"t": "label", "p": [0.66, 0.07], "text": "current", "col": "amp"},
			{"t": "label", "p": [0.66, 0.9], "text": "in phase: they peak together", "col": "struct", "at": {"1": {"text": "the current peaks later: it lags", "col": "amp"}}},
			{"t": "phasor", "p": [0.06, 0.45], "len": 0.56, "deg": 0, "label": "", "col": "volt", "s": 2},
			{"t": "phasor", "p": [0.06, 0.45], "len": 0.42, "deg": -40, "label": "", "col": "amp", "s": 2, "k": "pi"},
			{"t": "label", "p": [0.2, 0.33], "text": "voltage", "col": "volt", "s": 2},
			{"t": "label", "p": [0.2, 0.88], "text": "current", "col": "amp", "s": 2, "k": "pl"},
			{"t": "label", "p": [0.2, 0.14], "text": "phase angle", "col": "struct", "s": 2, "at": {"3": {"text": "try the angle"}}},
		],
	},
	"reactive_power": {
		"title": "Current that does no work", "chapter": "3", "demo": "capbank",
		"steps": [
			"A motor needs a magnetic field. The energy that builds it flows in and back out each cycle, so it does no useful work.",
			"That part is reactive power, written Q, measured in var; the useful part is P, active power. They meet at a right angle; the long side, S, is what the line carries.",
			"Power factor is P divided by S: low means much current for little use. A capacitor beside the motor can supply its Q there.",
			"Now try it: add capacitor steps beside the motor and watch the line current and the power factor.",
		],
		"pic": [
			{"t": "source", "p": [0.04, 0.5], "label": "supply"},
			{"t": "wire", "pts": [[0.065, 0.5], [0.18, 0.5]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.07, 0.5], [0.18, 0.5]], "n": 4, "speed": 0.8, "rock": true, "amp": 0.1, "col": "amp"},
			{"t": "box", "r": [0.18, 0.34, 0.13, 0.32], "label": "motor"},
			{"t": "coil", "r": [0.195, 0.44, 0.1, 0.12], "loops": 4, "col": "reactive"},
			{"t": "label", "p": [0.25, 0.17], "text": "builds the field: no useful work", "col": "reactive", "at": {"1": {"text": "the field's share: Q"}}},
			{"t": "arrow", "from": [0.31, 0.5], "to": [0.43, 0.5], "label": "", "col": "power", "e": 1},
			{"t": "box", "r": [0.43, 0.4, 0.09, 0.2], "label": "pump", "e": 1},
			{"t": "label", "p": [0.74, 0.5], "text": "turns the pump: useful work", "col": "power", "e": 1},
			{"t": "arrow", "from": [0.42, 0.82], "to": [0.76, 0.82], "label": "P, useful", "lp": [0.59, 0.92], "col": "power", "s": 1, "k": "rp"},
			{"t": "arrow", "from": [0.76, 0.82], "to": [0.76, 0.22], "label": "Q", "lp": [0.8, 0.5], "col": "reactive", "s": 1, "k": "rq", "at": {"2": {"to": [0.76, 0.6], "lp": [0.8, 0.7]}}},
			{"t": "arrow", "from": [0.42, 0.82], "to": [0.76, 0.22], "label": "S, line carries", "lp": [0.48, 0.44], "col": "struct", "s": 1, "k": "rs", "at": {"2": {"to": [0.76, 0.6], "lp": [0.5, 0.6]}}},
			{"t": "wire", "pts": [[0.13, 0.5], [0.13, 0.68]], "w": 3, "col": "struct", "s": 2},
			{"t": "box", "r": [0.1, 0.68, 0.06, 0.14], "label": "capacitor", "s": 2},
			{"t": "label", "p": [0.3, 0.9], "text": "Q made here", "col": "reactive", "s": 2, "k": "rc", "at": {"3": {"text": "add steps"}}},
		],
	},
	"reactance": {
		"title": "Reactance: coils and capacitors", "chapter": "3", "found": true,
		"steps": [
			"On AC a coil fights every change of current, and a capacitor fills and empties. Both hold the current back without heating.",
			"That holding back is reactance, written X. A coil's grows with frequency; a capacitor's falls as the frequency rises.",
			"Resistance and reactance together are the impedance, written Z: everything that limits an AC current.",
			"At one frequency a coil's and a capacitor's reactance are equal and cancel: the pair rings. That frequency is their tuning.",
		],
		"pic": [
			{"t": "coil", "r": [0.05, 0.19, 0.2, 0.14], "loops": 5, "col": "struct"},
			{"t": "label", "p": [0.15, 0.36], "text": "coil", "col": "struct"},
			{"t": "wire", "pts": [[0.13, 0.52], [0.13, 0.68]], "w": 6, "col": "struct"},
			{"t": "wire", "pts": [[0.17, 0.52], [0.17, 0.68]], "w": 6, "col": "struct"},
			{"t": "label", "p": [0.15, 0.78], "text": "capacitor", "col": "struct"},
			{"t": "axes", "r": [0.42, 0.14, 0.5, 0.7], "x": "frequency", "y": "reactance, X", "s": 1},
			{"t": "curve", "pts": [[0.42, 0.84], [0.92, 0.22]], "col": "reactive", "label": "coil", "lp": [0.88, 0.14], "s": 1},
			{"t": "curve", "pts": [[0.46, 0.18], [0.5, 0.42], [0.56, 0.56], [0.64, 0.66], [0.74, 0.72], [0.92, 0.77]], "col": "reactive", "faint": true, "label": "capacitor", "lp": [0.6, 0.3], "s": 1},
			{"t": "label", "p": [0.15, 0.92], "text": "with R: impedance, Z", "col": "struct", "s": 2},
			{"t": "arrow", "from": [0.72, 0.42], "to": [0.61, 0.59], "label": "equal: tuning", "lp": [0.8, 0.36], "col": "freq", "s": 3},
		],
	},
	"harmonic_resonance": {
		"title": "When a bank rings like a bell", "chapter": "3",
		"steps": [
			"Drives draw current in chopped pulses. A chopped wave is the clean wave plus smaller waves at whole multiples of its frequency: harmonics.",
			"THD, total harmonic distortion, measures how much of the voltage those extra waves make up. Lower is cleaner.",
			"A capacitor bank and the supply's reactance make a tuned pair. If a harmonic lands on its tuning, that current swells into the bank.",
			"A small coil in series with the bank detunes it, moving the tuning below the harmonics the drives make.",
		],
		"pic": [
			{"t": "sine", "r": [0.04, 0.09, 0.3, 0.16], "cycles": 1, "phase": 0, "col": "volt"},
			{"t": "sine", "r": [0.04, 0.36, 0.3, 0.08], "cycles": 5, "phase": 0, "col": "volt", "dash": true},
			{"t": "curve", "pts": [[0.04, 0.72], [0.046, 0.685], [0.052, 0.661], [0.059, 0.652], [0.065, 0.66], [0.071, 0.677], [0.077, 0.692], [0.084, 0.696], [0.09, 0.685], [0.096, 0.661], [0.103, 0.632], [0.109, 0.609], [0.115, 0.6], [0.121, 0.609], [0.128, 0.632], [0.134, 0.661], [0.14, 0.685], [0.146, 0.696], [0.152, 0.692], [0.159, 0.677], [0.165, 0.66], [0.171, 0.652], [0.177, 0.661], [0.184, 0.685], [0.19, 0.72], [0.196, 0.755], [0.203, 0.779], [0.209, 0.788], [0.215, 0.78], [0.221, 0.763], [0.228, 0.748], [0.234, 0.744], [0.24, 0.755], [0.246, 0.779], [0.253, 0.808], [0.259, 0.831], [0.265, 0.84], [0.271, 0.831], [0.278, 0.808], [0.284, 0.779], [0.29, 0.755], [0.296, 0.744], [0.302, 0.748], [0.309, 0.763], [0.315, 0.78], [0.321, 0.788], [0.327, 0.779], [0.334, 0.755], [0.34, 0.72]], "col": "bad", "label": "chopped sum", "lp": [0.19, 0.93]},
			{"t": "label", "p": [0.19, 0.04], "text": "clean wave", "col": "volt"},
			{"t": "label", "p": [0.19, 0.52], "text": "harmonic", "col": "volt"},
			{"t": "label", "p": [0.7, 0.5], "text": "THD: share of extra waves", "col": "bad", "s": 1, "e": 2},
			{"t": "axes", "r": [0.44, 0.12, 0.48, 0.72], "x": "frequency", "y": "impedance", "s": 2},
			{"t": "curve", "pts": [[0.46, 0.8], [0.6, 0.74], [0.68, 0.6], [0.72, 0.2], [0.76, 0.6], [0.84, 0.74], [0.92, 0.78]], "col": "bad", "label": "plain bank", "lp": [0.83, 0.2], "s": 2},
			{"t": "arrow", "from": [0.72, 0.92], "to": [0.72, 0.8], "label": "harmonic", "lp": [0.62, 0.9], "col": "struct", "s": 2},
			{"t": "curve", "pts": [[0.46, 0.8], [0.5, 0.72], [0.53, 0.58], [0.56, 0.38], [0.59, 0.58], [0.64, 0.74], [0.92, 0.8]], "col": "ok", "label": "detuned", "lp": [0.5, 0.3], "s": 3},
		],
	},
	"fault": {
		"title": "A short circuit, or fault", "chapter": "3", "found": true,
		"steps": [
			"Normally the current must pass through the load, which limits it. A fault is a path that skips the load: a branch, a bird, a cracked insulator.",
			"With only the wires' own impedance left in the way, the current becomes huge, many times the normal load current.",
			"A breaker must open the circuit fast, before the heat and the forces wreck the wires. It must be able to break that much current.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.1, 0.78], [0.1, 0.24], [0.66, 0.24], [0.66, 0.78], [0.1, 0.78]], "w": 3, "col": "struct"},
			{"t": "source", "p": [0.1, 0.5], "label": "supply", "lp": [0.1, 0.92]},
			{"t": "lamp", "p": [0.66, 0.5], "glow": 0.8, "label": "load", "lp": [0.74, 0.5], "at": {"1": {"glow": 0.05}}},
			{"t": "flow", "pts": [[0.1, 0.78], [0.1, 0.24], [0.66, 0.24], [0.66, 0.78], [0.1, 0.78]], "n": 14, "speed": 0.06, "col": "amp", "e": 1},
			{"t": "label", "p": [0.85, 0.24], "text": "load limits it", "col": "amp", "e": 1},
			{"t": "wire", "pts": [[0.44, 0.24], [0.4, 0.42], [0.47, 0.58], [0.44, 0.78]], "w": 3, "col": "bad", "label": "fault path", "lp": [0.32, 0.5], "s": 1},
			{"t": "flow", "pts": [[0.1, 0.78], [0.1, 0.24], [0.44, 0.24], [0.4, 0.42], [0.47, 0.58], [0.44, 0.78], [0.1, 0.78]], "n": 24, "speed": 0.5, "col": "amp", "s": 1, "at": {"2": {"speed": 0.0, "n": 0}}},
			{"t": "label", "p": [0.85, 0.24], "text": "huge current", "col": "amp", "s": 1},
			{"t": "breaker", "p": [0.24, 0.24], "open": false, "label": "breaker", "lp": [0.24, 0.12], "s": 0, "at": {"2": {"open": true, "label": "breaker opens"}}},
		],
	},
	"series_capacitor": {
		"title": "Cancel reactance, raise faults", "chapter": "3",
		"steps": [
			"A long AC line has reactance X as well as resistance R. With a motor load, its reactance makes most of the voltage drop.",
			"A capacitor in series, series compensation, has the opposite reactance. It cancels part of the line's X, so the far end sags less.",
			"A fault current is limited only by the impedance between the source and the fault. Cancel reactance and that current grows.",
			"The breaker has to break whatever fault current is left. Cancel too much and it cannot.",
		],
		"pic": [
			{"t": "plant", "p": [0.07, 0.5], "label": "source"},
			{"t": "wire", "pts": [[0.11, 0.45], [0.4, 0.45]], "w": 4, "col": "struct"},
			{"t": "box", "r": [0.4, 0.37, 0.11, 0.16], "label": "line X"},
			{"t": "wire", "pts": [[0.51, 0.45], [0.88, 0.45]], "w": 4, "col": "struct"},
			{"t": "house", "p": [0.92, 0.45], "label": "far end"},
			{"t": "bar", "p": [0.86, 0.86], "h": 0.12, "w": 0.04, "label": "far-end voltage", "col": "volt", "at": {"1": {"h": 0.2, "col": "volt"}}},
			{"t": "box", "r": [0.6, 0.37, 0.11, 0.16], "label": "series C", "s": 1},
			{"t": "label", "p": [0.65, 0.22], "text": "cancels part of X", "col": "struct", "s": 1},
			{"t": "arrow", "from": [0.8, 0.2], "to": [0.8, 0.42], "label": "fault", "lp": [0.85, 0.12], "col": "bad", "s": 2},
			{"t": "breaker", "p": [0.24, 0.45], "open": false, "label": "breaker", "s": 3, "at": {"3": {"label": "must break it"}}},
			{"t": "label", "p": [0.4, 0.82], "text": "less X: more fault current", "col": "amp", "s": 2},
		],
	},
	# ---------------- chapter 4 ----------------
	"three_phases": {
		"title": "Three waves, a third apart", "chapter": "4", "found": true,
		"steps": [
			"A big generator has three sets of coils round its rotor, so it makes three AC voltages instead of one. Each is called a phase.",
			"The three waves are a third of a cycle apart: each peaks in turn, like three runners spaced evenly round a track.",
			"Balanced, the three currents add to zero at every moment, so they need no return wire. Three wires carry all three phases.",
		],
		"pic": [
			{"t": "gen", "p": [0.1, 0.5], "label": "generator"},
			{"t": "wire", "pts": [[0.14, 0.42], [0.22, 0.24], [0.34, 0.24]], "w": 3, "col": "s1"},
			{"t": "wire", "pts": [[0.16, 0.5], [0.34, 0.5]], "w": 3, "col": "s2"},
			{"t": "wire", "pts": [[0.14, 0.58], [0.22, 0.76], [0.34, 0.76]], "w": 3, "col": "s3"},
			{"t": "label", "p": [0.3, 0.14], "text": "phase a", "col": "s1"},
			{"t": "label", "p": [0.3, 0.42], "text": "phase b", "col": "s2"},
			{"t": "label", "p": [0.3, 0.88], "text": "phase c", "col": "s3"},
			{"t": "sine", "r": [0.42, 0.16, 0.34, 0.6], "cycles": 1.5, "phase": 0, "col": "s1", "s": 1},
			{"t": "sine", "r": [0.42, 0.16, 0.34, 0.6], "cycles": 1.5, "phase": 120, "col": "s2", "s": 1},
			{"t": "sine", "r": [0.42, 0.16, 0.34, 0.6], "cycles": 1.5, "phase": 240, "col": "s3", "s": 1},
			{"t": "label", "p": [0.59, 0.9], "text": "each peaks in turn", "col": "struct", "s": 1},
			{"t": "phasor", "p": [0.88, 0.5], "len": 0.28, "deg": 90, "label": "", "col": "s1", "s": 2},
			{"t": "phasor", "p": [0.88, 0.5], "len": 0.28, "deg": 210, "label": "", "col": "s2", "s": 2},
			{"t": "phasor", "p": [0.88, 0.5], "len": 0.28, "deg": 330, "label": "", "col": "s3", "s": 2},
			{"t": "label", "p": [0.88, 0.9], "text": "sum: zero", "col": "ok", "s": 2},
		],
	},
	"three_phase": {
		"title": "Three phases share a neutral", "chapter": "4",
		"steps": [
			"On a street, each house hangs on one phase, and all of them share a fourth wire, the neutral, to carry current back.",
			"The neutral carries what is left when the three currents are added as arrows at their angles, not as plain numbers.",
			"Equal currents a third of a turn apart cancel to nothing. Any imbalance is left over and flows in the neutral.",
			"A large neutral current shifts the shared centre point: some houses see too little voltage while others see too much.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.04, 0.14], [0.5, 0.14]], "w": 3, "col": "s1", "label": "a", "lp": [0.53, 0.14]},
			{"t": "wire", "pts": [[0.04, 0.28], [0.5, 0.28]], "w": 3, "col": "s2", "label": "b", "lp": [0.53, 0.28]},
			{"t": "wire", "pts": [[0.04, 0.42], [0.5, 0.42]], "w": 3, "col": "s3", "label": "c", "lp": [0.53, 0.42]},
			{"t": "wire", "pts": [[0.04, 0.56], [0.5, 0.56]], "w": 3, "col": "off", "label": "neutral", "lp": [0.57, 0.56]},
			{"t": "wire", "pts": [[0.125, 0.14], [0.125, 0.7]], "w": 2, "col": "s1"},
			{"t": "wire", "pts": [[0.155, 0.56], [0.155, 0.7]], "w": 2, "col": "off"},
			{"t": "wire", "pts": [[0.255, 0.28], [0.255, 0.7]], "w": 2, "col": "s2"},
			{"t": "wire", "pts": [[0.285, 0.56], [0.285, 0.7]], "w": 2, "col": "off"},
			{"t": "wire", "pts": [[0.385, 0.42], [0.385, 0.7]], "w": 2, "col": "s3"},
			{"t": "wire", "pts": [[0.415, 0.56], [0.415, 0.7]], "w": 2, "col": "off"},
			{"t": "house", "p": [0.14, 0.8], "label": "house"},
			{"t": "house", "p": [0.27, 0.8], "label": "house"},
			{"t": "house", "p": [0.4, 0.8], "label": "house"},
			{"t": "phasor", "p": [0.76, 0.5], "len": 0.3, "deg": 90, "label": "a", "col": "s1", "s": 1, "at": {"2": {"len": 0.25}, "3": {"len": 0.34}}},
			{"t": "phasor", "p": [0.76, 0.5], "len": 0.12, "deg": 210, "label": "b", "col": "s2", "s": 1, "at": {"2": {"len": 0.25}, "3": {"len": 0.1}}},
			{"t": "phasor", "p": [0.76, 0.5], "len": 0.12, "deg": 330, "label": "c", "col": "s3", "s": 1, "at": {"2": {"len": 0.25}, "3": {"len": 0.1}}},
			{"t": "phasor", "p": [0.92, 0.5], "len": 0.18, "deg": 90, "label": "neutral", "col": "amp", "s": 1, "e": 2},
			{"t": "phasor", "p": [0.92, 0.5], "len": 0.24, "deg": 90, "label": "neutral", "col": "amp", "s": 3},
			{"t": "label", "p": [0.8, 0.92], "text": "added as arrows", "col": "struct", "s": 1, "at": {"2": {"text": "balanced: nothing left", "col": "ok"}, "3": {"text": "unbalanced: centre shifts", "col": "bad"}}},
		],
	},
	"star_delta": {
		"title": "Star or delta: what each sees", "chapter": "4",
		"steps": [
			"Three lines carry the three phases. The voltage between two lines is the line voltage; the voltage across one load is its phase voltage.",
			"In star each load runs from one line to a shared centre. Its phase voltage is the line voltage divided by the square root of three.",
			"In delta each load sits between two lines, so its phase voltage is the full line voltage.",
			"A capacitor's Q grows with its voltage squared, so the same capacitor gives three times the Q in delta. It must be rated for that voltage.",
		],
		"pic": [
			{"t": "wire", "pts": [[0.06, 0.12], [0.96, 0.12]], "w": 3, "col": "s1", "label": "a", "lp": [0.03, 0.12]},
			{"t": "wire", "pts": [[0.06, 0.24], [0.96, 0.24]], "w": 3, "col": "s2", "label": "b", "lp": [0.03, 0.24]},
			{"t": "wire", "pts": [[0.06, 0.36], [0.96, 0.36]], "w": 3, "col": "s3", "label": "c", "lp": [0.03, 0.36]},
			{"t": "arrow", "from": [0.48, 0.235], "to": [0.48, 0.135], "w": 2.0, "label": "line voltage", "lp": [0.555, 0.18], "col": "volt"},
			{"t": "wire", "pts": [[0.22, 0.12], [0.22, 0.5]], "w": 2, "col": "s1"},
			{"t": "wire", "pts": [[0.3, 0.24], [0.3, 0.5]], "w": 2, "col": "s2"},
			{"t": "wire", "pts": [[0.38, 0.36], [0.38, 0.5]], "w": 2, "col": "s3"},
			{"t": "resistor", "a": [0.22, 0.5], "b": [0.3, 0.8], "named": true},
			{"t": "resistor", "a": [0.3, 0.5], "b": [0.3, 0.8], "named": true},
			{"t": "resistor", "a": [0.38, 0.5], "b": [0.3, 0.8], "named": true},
			{"t": "arrow", "from": [0.17, 0.7], "to": [0.17, 0.62], "w": 2.0, "label": "", "col": "volt"},
			{"t": "label", "p": [0.09, 0.66], "text": "phase voltage", "col": "volt", "at": {"1": {"text": "phase voltage: lower"}}},
			{"t": "label", "p": [0.44, 0.62], "text": "star", "col": "struct", "s": 1},
			{"t": "label", "p": [0.3, 0.9], "text": "shared centre", "col": "struct", "s": 1},
			{"t": "wire", "pts": [[0.62, 0.12], [0.62, 0.84]], "w": 2, "col": "s1", "s": 2},
			{"t": "wire", "pts": [[0.72, 0.24], [0.72, 0.5]], "w": 2, "col": "s2", "s": 2},
			{"t": "wire", "pts": [[0.82, 0.36], [0.82, 0.84]], "w": 2, "col": "s3", "s": 2},
			{"t": "resistor", "a": [0.62, 0.84], "b": [0.72, 0.5], "named": true, "s": 2},
			{"t": "resistor", "a": [0.82, 0.84], "b": [0.72, 0.5], "named": true, "s": 2},
			{"t": "resistor", "a": [0.62, 0.84], "b": [0.82, 0.84], "named": true, "s": 2},
			{"t": "label", "p": [0.91, 0.58], "text": "delta", "col": "struct", "s": 2},
			{"t": "label", "p": [0.91, 0.7], "text": "full line voltage", "col": "volt", "s": 2, "e": 3},
			{"t": "bar", "p": [0.47, 0.84], "h": 0.08, "w": 0.03, "label": "Q in star", "col": "reactive", "s": 3},
			{"t": "bar", "p": [0.93, 0.84], "h": 0.24, "w": 0.03, "label": "Q in delta", "col": "reactive", "s": 3},
		],
	},
	"motor_start": {
		"title": "A motor start dips the voltage", "chapter": "4",
		"steps": [
			"Switched straight on, direct on line, a motor at rest draws several times its running current: no spin yet holds it back.",
			"That large current flows through the supply's own impedance, so the voltage dips for the motor and every neighbour on the bus.",
			"Lower the voltage on the windings while the motor starts and its starting current falls with it, so the dip shrinks.",
		],
		"pic": [
			{"t": "source", "p": [0.05, 0.5], "label": "supply"},
			{"t": "wire", "pts": [[0.075, 0.5], [0.18, 0.5]], "w": 3, "col": "struct"},
			{"t": "box", "r": [0.18, 0.44, 0.08, 0.12], "label": "supply impedance"},
			{"t": "wire", "pts": [[0.26, 0.5], [0.5, 0.5]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.075, 0.5], [0.5, 0.5]], "n": 14, "speed": 0.8, "rock": true, "amp": 0.03, "col": "amp", "at": {"2": {"n": 8}}},
			{"t": "wire", "pts": [[0.4, 0.5], [0.4, 0.36]], "w": 2, "col": "struct"},
			{"t": "house", "p": [0.4, 0.28], "label": "neighbour", "at": {"1": {"lit": false, "label": "neighbour dims"}, "2": {"lit": true, "label": "neighbour"}}},
			{"t": "box", "r": [0.5, 0.4, 0.1, 0.2], "label": "motor starting"},
			{"t": "bar", "p": [0.69, 0.84], "h": 0.12, "w": 0.04, "label": "running", "col": "amp", "faint": true},
			{"t": "bar", "p": [0.78, 0.84], "h": 0.6, "w": 0.04, "label": "starting", "col": "amp", "at": {"2": {"h": 0.26}}},
			{"t": "label", "p": [0.735, 0.12], "text": "motor current", "col": "amp"},
			{"t": "bar", "p": [0.92, 0.84], "h": 0.5, "w": 0.04, "label": "bus voltage", "col": "volt", "s": 1, "at": {"1": {"h": 0.38}, "2": {"h": 0.46}}},
			{"t": "curve", "pts": [[0.88, 0.34], [0.96, 0.34]], "col": "volt", "faint": true, "label": "before the start", "lp": [0.92, 0.2], "s": 1},
			{"t": "label", "p": [0.86, 0.46], "text": "dip", "col": "volt", "s": 1, "e": 2},
			{"t": "label", "p": [0.84, 0.46], "text": "smaller dip", "col": "volt", "s": 2},
		],
	},
	"power_angle": {
		"title": "Power rides on an angle", "chapter": "4",
		"steps": [
			"A generator's rotor runs a little ahead of the grid. The angle between them is the power angle, δ (not delta wiring). It pushes power down the line.",
			"Power rises with the angle up to a quarter turn, then falls. Its top depends on the grid's V and the machine's inner voltage E, set by its field.",
			"Lose a circuit and the line's reactance X rises, so the whole curve drops. The rotor swings to a new angle, overshooting it first.",
			"Swing past the point the curve can hold and the machine slips out of step. The top is E × V ÷ X: more E or less X lifts it.",
		],
		"pic": [
			{"t": "phasor", "p": [0.06, 0.62], "len": 0.4, "deg": 0, "label": "", "col": "volt", "faint": true},
			{"t": "phasor", "p": [0.06, 0.62], "len": 0.4, "deg": 35, "label": "", "col": "volt"},
			{"t": "label", "p": [0.16, 0.72], "text": "grid", "col": "volt"},
			{"t": "label", "p": [0.2, 0.3], "text": "rotor", "col": "volt"},
			{"t": "label", "p": [0.27, 0.55], "text": "power angle, δ", "col": "struct"},
			{"t": "axes", "r": [0.4, 0.14, 0.52, 0.7], "x": "angle", "y": "power", "s": 1},
			{"t": "curve", "pts": [[0.4, 0.84], [0.443, 0.732], [0.487, 0.632], [0.53, 0.544], [0.573, 0.474], [0.617, 0.428], [0.66, 0.4], [0.703, 0.4], [0.747, 0.428], [0.79, 0.474], [0.833, 0.544], [0.877, 0.632], [0.92, 0.732]], "col": "power", "label": "both circuits", "lp": [0.66, 0.3], "s": 1},
			{"t": "curve", "pts": [[0.4, 0.84], [0.443, 0.78], [0.487, 0.722], [0.53, 0.672], [0.573, 0.632], [0.617, 0.606], [0.66, 0.59], [0.703, 0.59], [0.747, 0.606], [0.79, 0.632], [0.833, 0.672], [0.877, 0.722], [0.92, 0.78]], "col": "power", "faint": true, "label": "one circuit", "lp": [0.66, 0.5], "s": 2},
			{"t": "curve", "pts": [[0.4, 0.68], [0.92, 0.68]], "col": "power", "faint": true, "label": "turbine", "lp": [0.86, 0.6], "s": 3},
		],
	},
	"excitation_q": {
		"title": "The field sets reactive power", "chapter": "4",
		"steps": [
			"Inside the generator the field makes the inner voltage E. The terminal voltage V differs from it by a drop across the machine's reactance.",
			"Drawn as arrows, E is V plus that reactance drop, which stands at right angles to the current.",
			"Raise the field current, the excitation, and E grows: reactive power goes out. Lower it and the machine soaks reactive power up.",
			"The turbine sets active power; the field sets reactive power. A smaller E for the same power means a bigger angle and less margin.",
		],
		"pic": [
			{"t": "phasor", "p": [0.1, 0.8], "len": 0.4, "deg": 0, "label": "", "col": "volt", "faint": true},
			{"t": "label", "p": [0.24, 0.9], "text": "terminal, V", "col": "volt"},
			{"t": "phasor", "p": [0.1, 0.8], "len": 0.52, "deg": 32, "label": "", "col": "volt", "at": {"2": {"len": 0.6, "deg": 26}}},
			{"t": "label", "p": [0.34, 0.46], "text": "inner, E", "col": "volt", "at": {"2": {"text": "E high: sends Q out", "col": "reactive", "p": [0.42, 0.5]}}},
			{"t": "curve", "pts": [[0.225, 0.8], [0.238, 0.525]], "col": "volt", "label": "reactance drop", "lp": [0.4, 0.66], "s": 1, "e": 2},
			{"t": "phasor", "p": [0.1, 0.8], "len": 0.42, "deg": 40, "label": "", "col": "volt", "dash": true, "s": 2},
			{"t": "label", "p": [0.13, 0.38], "text": "E low: soaks Q up", "col": "reactive", "s": 2},
			{"t": "label", "p": [0.76, 0.14], "text": "same active power", "col": "power", "s": 3},
			{"t": "label", "p": [0.76, 0.8], "text": "lower E: bigger angle", "col": "struct", "s": 3},
		],
	},
	# ---------------- chapter 5 ----------------
	"tap_changer": {
		"title": "Taps nudge the ratio", "chapter": "5", "demo": "tap",
		"steps": [
			"A tap changer moves a transformer's turns ratio in small steps, raising or lowering the voltage on its far side.",
			"An automatic one steps when its bus stays out of band past a delay. Two in a row can chase each other back and forth: hunting.",
			"A fixed tap shifts the quiet night and the busy peak by the same amount. If the swing is wider than the band, no tap holds both.",
			"Now try it: step the tap and watch the far-end voltage at night and at the peak move together.",
		],
		"pic": [
			{"t": "transformer", "p": [0.16, 0.5], "label": "tap changer"},
			{"t": "arrow", "from": [0.07, 0.62], "to": [0.07, 0.38], "label": "", "col": "struct"},
			{"t": "axes", "r": [0.38, 0.14, 0.56, 0.7], "x": "time of day", "y": "voltage"},
			{"t": "curve", "pts": [[0.38, 0.34], [0.94, 0.34]], "dash": true, "col": "limit"},
			{"t": "curve", "pts": [[0.38, 0.62], [0.94, 0.62]], "dash": true, "col": "limit", "label": "band", "lp": [0.3, 0.48]},
			{"t": "curve", "pts": [[0.38, 0.44], [0.5, 0.45], [0.62, 0.52], [0.74, 0.58], [0.84, 0.52], [0.94, 0.46]], "col": "volt", "k": "tc", "at": {"1": {"pts": [[0.38, 0.44], [0.48, 0.46], [0.56, 0.6], [0.62, 0.48], [0.7, 0.6], [0.78, 0.48], [0.86, 0.58], [0.94, 0.48]]}, "2": {"pts": [[0.38, 0.26], [0.5, 0.28], [0.62, 0.48], [0.74, 0.72], [0.84, 0.5], [0.94, 0.3]]}, "3": {"pts": [[0.38, 0.22], [0.5, 0.24], [0.62, 0.44], [0.74, 0.68], [0.84, 0.46], [0.94, 0.26]]}}},
			{"t": "label", "p": [0.66, 0.92], "text": "one step at a time", "col": "struct", "k": "tl", "at": {"1": {"text": "two changers hunting", "col": "bad"}, "2": {"text": "night too high, peak too low", "col": "bad"}, "3": {"text": "a tap moves both", "col": "struct"}}},
		],
	},
	"ferranti": {
		"title": "Long lines lift their far end", "chapter": "5",
		"steps": [
			"A long high-voltage line is also a long capacitor. Its charging current flows even with no load, as in a cable but spread thinner.",
			"Lightly loaded, that current through the line's own reactance raises the voltage along the way. The far end can sit above the sending end.",
			"Heavily loaded, the line soaks up reactive power and the far end sags. At one load in between, the two balance.",
			"A shunt reactor, a big coil to earth, soaks up charging current when the line is quiet. A switched one can come out at heavy load.",
		],
		"pic": [
			{"t": "axes", "r": [0.1, 0.14, 0.82, 0.7], "x": "along the line", "y": "voltage"},
			{"t": "curve", "pts": [[0.1, 0.5], [0.92, 0.5]], "dash": true, "col": "limit", "label": "sending end", "lp": [0.8, 0.5]},
			{"t": "curve", "pts": [[0.1, 0.3], [0.92, 0.3]], "dash": true, "col": "limit", "label": "top of band", "lp": [0.22, 0.24], "s": 1},
			{"t": "label", "p": [0.5, 0.92], "text": "charging current all along", "col": "amp"},
			{"t": "curve", "pts": [[0.1, 0.5], [0.4, 0.44], [0.7, 0.34], [0.92, 0.24]], "col": "volt", "label": "light load", "lp": [0.76, 0.2], "s": 1, "at": {"3": {"pts": [[0.1, 0.5], [0.4, 0.48], [0.7, 0.45], [0.92, 0.42]], "label": "light load, reactor in", "lp": [0.72, 0.32]}}},
			{"t": "curve", "pts": [[0.1, 0.5], [0.4, 0.56], [0.7, 0.66], [0.92, 0.76]], "col": "volt", "label": "heavy load", "lp": [0.76, 0.8], "s": 2},
			{"t": "label", "p": [0.4, 0.6], "text": "balanced", "col": "ok", "s": 2, "e": 3},
		],
	},
	"loop_flow": {
		"title": "Power takes every path", "chapter": "5",
		"steps": [
			"Between two points joined by two paths, power does not pick one. It splits between them.",
			"The split goes by impedance: the path with less impedance takes the larger share, whatever the planner intended.",
			"Add a short, low-impedance line and it can draw far more than its rating while the long way round sits half empty.",
			"To change the split you have to change the paths, or change where the power is made.",
		],
		"pic": [
			{"t": "plant", "p": [0.08, 0.56], "label": "plant"},
			{"t": "house", "p": [0.92, 0.5], "label": "city"},
			{"t": "wire", "pts": [[0.12, 0.5], [0.16, 0.22], [0.84, 0.22], [0.88, 0.5]], "w": 3, "col": "struct", "at": {"1": {"pts": [[0.12, 0.5], [0.14, 0.08], [0.86, 0.08], [0.88, 0.5]]}}},
			{"t": "flow", "pts": [[0.12, 0.5], [0.16, 0.22], [0.84, 0.22], [0.88, 0.5]], "n": 8, "speed": 0.12, "col": "amp", "at": {"1": {"n": 6, "speed": 0.09, "pts": [[0.12, 0.5], [0.14, 0.08], [0.86, 0.08], [0.88, 0.5]]}, "2": {"n": 4, "speed": 0.06}}},
			{"t": "wire", "pts": [[0.12, 0.5], [0.24, 0.78], [0.76, 0.78], [0.88, 0.5]], "w": 3, "col": "struct"},
			{"t": "flow", "pts": [[0.12, 0.5], [0.24, 0.78], [0.76, 0.78], [0.88, 0.5]], "n": 8, "speed": 0.12, "col": "amp", "at": {"1": {"n": 10, "speed": 0.16}, "2": {"n": 5, "speed": 0.07}}},
			{"t": "label", "p": [0.5, 0.1], "text": "part of the power this way", "col": "power", "at": {"1": {"text": "longer: more impedance, smaller share", "p": [0.5, 0.18]}, "2": {"text": "long way round: half empty"}, "3": {"text": "change the paths, or the plants", "col": "struct"}}},
			{"t": "label", "p": [0.5, 0.9], "text": "part this way", "col": "power", "at": {"1": {"text": "shorter: less impedance, bigger share"}, "2": {"text": "half empty too"}}},
			{"t": "wire", "pts": [[0.12, 0.5], [0.88, 0.5]], "w": 7, "col": "power", "s": 2},
			{"t": "flow", "pts": [[0.12, 0.5], [0.88, 0.5]], "n": 18, "speed": 0.35, "col": "amp", "s": 2},
			{"t": "label", "p": [0.5, 0.6], "text": "new short line: over its rating", "col": "bad", "s": 2},
		],
	},
	"n_minus_one": {
		"title": "Plan for the loss of one", "chapter": "5",
		"steps": [
			"Any line, transformer or generator can fail without warning: a storm, a fault, an anchor on a cable.",
			"N minus one means the grid with any single part out. After that loss, everything left must stay inside its rating and band.",
			"So a design is checked many times: as built, and with each part removed in turn. The worst of those cases decides.",
		],
		"pic": [
			{"t": "plant", "p": [0.08, 0.56], "label": "plant"},
			{"t": "house", "p": [0.92, 0.56], "label": "city"},
			{"t": "wire", "pts": [[0.12, 0.5], [0.22, 0.22], [0.78, 0.22], [0.88, 0.5]], "w": 4, "col": "struct", "at": {"1": {"col": "off", "w": 2}, "2": {"col": "struct", "w": 4}}},
			{"t": "wire", "pts": [[0.12, 0.5], [0.88, 0.5]], "w": 4, "col": "struct", "at": {"2": {"col": "off", "w": 2}}},
			{"t": "wire", "pts": [[0.12, 0.5], [0.22, 0.78], [0.78, 0.78], [0.88, 0.5]], "w": 4, "col": "struct"},
			{"t": "label", "p": [0.5, 0.1], "text": "storm, fault, anchor", "col": "bad", "e": 1},
			{"t": "breaker", "p": [0.5, 0.22], "open": true, "label": "one out", "lp": [0.5, 0.1], "s": 1, "e": 2},
			{"t": "label", "p": [0.5, 0.9], "text": "the rest stay in rating", "col": "ok", "s": 1, "at": {"2": {"text": "each case in turn: the worst decides", "col": "struct"}}},
			{"t": "breaker", "p": [0.5, 0.5], "open": true, "label": "next case", "lp": [0.5, 0.38], "s": 2},
		],
	},
	"pv_nose": {
		"title": "The nose of the curve", "chapter": "5",
		"steps": [
			"Feed a growing load down a long line and the voltage at the load falls, slowly at first, then faster and faster.",
			"Past a certain load, the nose, no voltage can deliver the power asked for. The voltage collapses instead of sagging.",
			"Losing a circuit pulls the nose closer. Reactive support at the load pushes it further out.",
			"A capacitor's support falls with voltage squared, so it is weakest when needed most. A STATCOM, an inverter making Q, holds its current.",
		],
		"pic": [
			{"t": "axes", "r": [0.08, 0.14, 0.84, 0.7], "x": "load", "y": "voltage at load"},
			{"t": "curve", "pts": [[0.08, 0.22], [0.3, 0.25], [0.48, 0.32], [0.6, 0.42], [0.66, 0.54]], "col": "volt", "at": {"1": {"pts": [[0.08, 0.22], [0.3, 0.25], [0.48, 0.32], [0.6, 0.42], [0.66, 0.54], [0.62, 0.66], [0.52, 0.76]]}}},
			{"t": "label", "p": [0.8, 0.54], "text": "falls faster", "col": "bad", "at": {"1": {"text": "nose: collapse"}}},
			{"t": "curve", "pts": [[0.08, 0.22], [0.26, 0.3], [0.38, 0.42], [0.44, 0.54], [0.4, 0.64], [0.32, 0.72]], "col": "volt", "faint": true, "label": "one circuit", "lp": [0.22, 0.6], "s": 2},
			{"t": "curve", "pts": [[0.08, 0.22], [0.4, 0.23], [0.62, 0.28], [0.76, 0.38], [0.84, 0.52], [0.8, 0.64]], "col": "ok", "label": "with support", "lp": [0.86, 0.24], "s": 2},
			{"t": "label", "p": [0.5, 0.92], "text": "capacitor weakest at low voltage", "col": "volt", "s": 3},
		],
	},
	"load_flow": {
		"title": "Solving a grid: guess and check", "chapter": "5",
		"steps": [
			"Each bus has four quantities: voltage, angle, active and reactive power. At every bus two are known and two must be found.",
			"The power between two buses depends on the voltages at both ends, so every bus depends on every other.",
			"So a load flow solver guesses all the voltages, works out each bus from its neighbours, updates, and repeats until nothing changes.",
		],
		"pic": [
			{"t": "gen", "p": [0.1, 0.4], "label": "bus one"},
			{"t": "house", "p": [0.5, 0.42], "label": "bus two"},
			{"t": "house", "p": [0.3, 0.8], "label": "bus three", "lp": [0.42, 0.86]},
			{"t": "wire", "pts": [[0.15, 0.4], [0.45, 0.4]], "w": 3, "col": "struct"},
			{"t": "wire", "pts": [[0.12, 0.46], [0.26, 0.74]], "w": 3, "col": "struct"},
			{"t": "wire", "pts": [[0.48, 0.48], [0.34, 0.74]], "w": 3, "col": "struct"},
			{"t": "label", "p": [0.3, 0.14], "text": "two known, two to find", "col": "struct"},
			{"t": "arrow", "from": [0.17, 0.32], "to": [0.43, 0.32], "label": "", "col": "struct", "s": 1},
			{"t": "arrow", "from": [0.43, 0.24], "to": [0.17, 0.24], "label": "", "col": "struct", "s": 1},
			{"t": "label", "p": [0.82, 0.14], "text": "each depends on the others", "col": "struct", "s": 1, "at": {"2": {"text": "guess, update, repeat"}}},
			{"t": "bar", "p": [0.66, 0.84], "h": 0.44, "w": 0.04, "label": "guess", "col": "volt", "faint": true, "s": 2},
			{"t": "bar", "p": [0.74, 0.84], "h": 0.3, "w": 0.04, "label": "then", "col": "volt", "faint": true, "s": 2},
			{"t": "bar", "p": [0.82, 0.84], "h": 0.36, "w": 0.04, "label": "then", "col": "volt", "faint": true, "s": 2},
			{"t": "bar", "p": [0.9, 0.84], "h": 0.34, "w": 0.04, "label": "settled", "col": "volt", "s": 2},
		],
	},
	"q_limit": {
		"title": "A generator's voltage has limits", "chapter": "5",
		"steps": [
			"A generator can hold its bus at a set voltage by giving or taking reactive power as the load changes.",
			"Its reactive power has a ceiling. At the ceiling it can no longer hold the voltage, and the bus sags like any load bus.",
			"So when the load grows, watch the generator's reactive power as well as its voltage.",
		],
		"pic": [
			{"t": "gen", "p": [0.14, 0.42], "label": "generator"},
			{"t": "wire", "pts": [[0.2, 0.42], [0.84, 0.42]], "w": 4, "col": "struct", "at": {"1": {"col": "bad"}}},
			{"t": "house", "p": [0.88, 0.42], "label": "load", "at": {"2": {"label": "growing load"}}},
			{"t": "label", "p": [0.5, 0.3], "text": "voltage held", "col": "volt", "at": {"1": {"text": "voltage sags", "col": "bad"}}},
			{"t": "bar", "p": [0.5, 0.84], "h": 0.12, "w": 0.06, "label": "reactive power given", "col": "reactive", "at": {"1": {"h": 0.22, "col": "reactive"}}},
			{"t": "curve", "pts": [[0.44, 0.62], [0.56, 0.62]], "col": "limit", "label": "ceiling", "lp": [0.66, 0.62], "s": 1},
			{"t": "label", "p": [0.76, 0.86], "text": "watch both", "col": "struct", "s": 2},
		],
	},
	# ---------------- chapter 6 ----------------
	"frequency_balance": {
		"title": "Frequency shows the balance", "chapter": "6", "found": true,
		"steps": [
			"Every big generator on the grid spins in step with the others, so they all share one frequency.",
			"When demand is more than supply, the machines give up some of their speed and slow down together: the frequency falls.",
			"When supply is more than demand, they speed up and the frequency rises. Frequency is the grid's balance gauge.",
		],
		"pic": [
			{"t": "bar", "p": [0.1, 0.84], "h": 0.4, "w": 0.06, "label": "supply", "col": "power", "at": {"2": {"h": 0.5}}},
			{"t": "bar", "p": [0.22, 0.84], "h": 0.4, "w": 0.06, "label": "demand", "col": "power", "faint": true, "at": {"1": {"h": 0.5}, "2": {"h": 0.4}}},
			{"t": "axes", "r": [0.38, 0.14, 0.54, 0.7], "x": "time", "y": "frequency"},
			{"t": "curve", "pts": [[0.38, 0.49], [0.92, 0.49]], "dash": true, "col": "limit"},
			{"t": "curve", "pts": [[0.38, 0.49], [0.6, 0.49]], "col": "freq", "at": {"1": {"pts": [[0.38, 0.49], [0.5, 0.49], [0.62, 0.6], [0.74, 0.7], [0.86, 0.76]], "col": "freq"}, "2": {"pts": [[0.38, 0.49], [0.5, 0.49], [0.62, 0.38], [0.74, 0.3], [0.86, 0.26]], "col": "freq"}}},
			{"t": "label", "p": [0.66, 0.92], "text": "all in step: one frequency", "col": "freq", "at": {"1": {"text": "demand above supply: falls", "col": "bad"}, "2": {"text": "supply above demand: rises", "col": "bad"}}},
		],
	},
	"inertia_rocof": {
		"title": "Spinning mass slows the fall", "chapter": "6", "demo": "inertia",
		"steps": [
			"A spinning rotor stores energy and resists any change of speed. That inertia is written H, in seconds: how long the store could run it at full power.",
			"When a unit trips, the others cover the gap from that stored energy at first and slow down together: the frequency falls.",
			"The more mass spinning, the slower the fall: a lower rate of change of frequency, RoCoF. Fall too far and blocks of load are cut.",
			"Now try it: change how much mass is spinning and watch the frequency dip and its lowest point.",
		],
		"pic": [
			{"t": "gen", "p": [0.1, 0.4], "label": "spinning mass"},
			{"t": "axes", "r": [0.32, 0.14, 0.6, 0.7], "x": "time after trip", "y": "frequency"},
			{"t": "curve", "pts": [[0.32, 0.24], [0.92, 0.24]], "col": "freq", "label": "steady before the trip", "lp": [0.66, 0.34], "e": 1},
			{"t": "curve", "pts": [[0.32, 0.24], [0.44, 0.38], [0.52, 0.56], [0.58, 0.68]], "col": "freq", "faint": true, "label": "frequency falls", "lp": [0.64, 0.6], "s": 1, "at": {"2": {"label": "less mass"}}, "nodemo": true},
			{"t": "curve", "pts": [[0.32, 0.24], [0.5, 0.32], [0.66, 0.4], [0.8, 0.44], [0.92, 0.45]], "col": "freq", "label": "more mass", "lp": [0.8, 0.32], "s": 2, "k": "ic"},
			{"t": "curve", "pts": [[0.32, 0.7], [0.92, 0.7]], "dash": true, "col": "limit", "label": "load cut here", "lp": [0.8, 0.78], "s": 2, "nodemo": true},
					],
	},
	"droop_reserve": {
		"title": "Governors share the gap", "chapter": "6",
		"steps": [
			"Within seconds each running unit's governor, its speed control, opens the valves in proportion to how far the frequency fell: droop.",
			"A unit can only add what it has spare. Headroom spread over many running units, spinning reserve, answers faster than one unit's.",
			"Each unit's share of a step follows its size divided by its droop. A smaller droop takes a bigger share.",
			"Batteries can answer within a fraction of a second, before any governor moves: fast frequency response.",
		],
		"pic": [
			{"t": "axes", "r": [0.1, 0.14, 0.56, 0.7], "x": "frequency fall", "y": "extra output"},
			{"t": "curve", "pts": [[0.1, 0.84], [0.62, 0.44]], "col": "freq", "label": "governor", "lp": [0.52, 0.4]},
			{"t": "bar", "p": [0.8, 0.84], "h": 0.3, "w": 0.04, "label": "unit", "col": "power", "faint": true, "s": 1},
			{"t": "bar", "p": [0.86, 0.84], "h": 0.3, "w": 0.04, "label": "unit", "col": "power", "faint": true, "s": 1},
			{"t": "bar", "p": [0.92, 0.84], "h": 0.3, "w": 0.04, "label": "unit", "col": "power", "faint": true, "s": 1},
			{"t": "label", "p": [0.86, 0.46], "text": "spare on each", "col": "ok", "s": 1},
			{"t": "curve", "pts": [[0.1, 0.84], [0.36, 0.2]], "col": "freq", "faint": true, "label": "small droop", "lp": [0.26, 0.1], "s": 2},
			{"t": "label", "p": [0.86, 0.3], "text": "battery: first", "col": "struct", "s": 3},
		],
	},
	"duck_curve": {
		"title": "The sun leaves fast", "chapter": "6",
		"steps": [
			"Net load is demand minus the sun. Over a day it dips deep at noon and climbs steeply at dusk.",
			"Coal units cannot run below their minimum stable load, so at noon spare sun has to be thrown away: curtailment.",
			"At dusk the climb can be faster than slow units can ramp. Whatever they cannot follow shows up as a frequency excursion.",
			"Quick-starting units, stores filled at noon and loads moved into sunny hours all reshape the curve.",
		],
		"pic": [
			{"t": "axes", "r": [0.08, 0.14, 0.84, 0.7], "x": "time of day", "y": "power"},
			{"t": "curve", "pts": [[0.08, 0.4], [0.3, 0.36], [0.5, 0.34], [0.7, 0.3], [0.8, 0.22], [0.92, 0.3]], "col": "power", "faint": true, "label": "demand", "lp": [0.3, 0.26]},
			{"t": "curve", "pts": [[0.08, 0.4], [0.25, 0.45], [0.4, 0.72], [0.55, 0.76], [0.66, 0.6], [0.76, 0.28], [0.92, 0.32]], "col": "power", "label": "net load", "lp": [0.3, 0.6], "at": {"3": {"pts": [[0.08, 0.4], [0.25, 0.44], [0.4, 0.58], [0.55, 0.6], [0.66, 0.52], [0.76, 0.36], [0.92, 0.34]], "label": "reshaped"}}},
			{"t": "curve", "pts": [[0.3, 0.62], [0.64, 0.62]], "dash": true, "col": "limit", "label": "coal minimum", "lp": [0.2, 0.7], "s": 1},
			{"t": "arrow", "from": [0.64, 0.66], "to": [0.75, 0.32], "label": "dusk ramp", "lp": [0.84, 0.56], "col": "bad", "s": 2},
		],
	},
	"inverters_inertia": {
		"title": "Inverters do not spin", "chapter": "6",
		"steps": [
			"Solar panels and batteries connect through inverters. Unless set up to, they add no spinning mass to slow a frequency fall.",
			"With few machines spinning, the same trip makes the frequency fall much faster than on a grid full of turbines.",
			"Older inverters disconnect when the frequency falls too fast. Each one that drops off turns a small loss into a bigger one.",
			"Spinning mass can return without burning fuel: a synchronous condenser spins on the grid and makes no power.",
		],
		"pic": [
			{"t": "gen", "p": [0.12, 0.36], "label": "spinning mass"},
			{"t": "box", "r": [0.3, 0.26, 0.14, 0.2], "label": "inverter: no mass"},
			{"t": "axes", "r": [0.56, 0.14, 0.36, 0.62], "x": "time", "y": "frequency", "s": 1},
			{"t": "curve", "pts": [[0.56, 0.26], [0.68, 0.34], [0.8, 0.4], [0.92, 0.42]], "col": "freq", "label": "many spinning", "lp": [0.8, 0.32], "s": 1},
			{"t": "curve", "pts": [[0.56, 0.26], [0.62, 0.46], [0.68, 0.66]], "col": "freq", "faint": true, "label": "few spinning", "lp": [0.8, 0.6], "s": 1, "at": {"2": {"pts": [[0.56, 0.26], [0.6, 0.46], [0.64, 0.74]], "label": "inverters drop off"}}},
			{"t": "gen", "p": [0.12, 0.76], "label": "condenser: mass, no power", "lp": [0.24, 0.92], "s": 3},
		],
	},
	# ---------------- chapter 7 ----------------
	"fault_level": {
		"title": "Every source feeds a fault", "chapter": "7", "demo": "fault",
		"steps": [
			"At a fault the current is limited only by the impedance between the sources and the fault. Less impedance, more current.",
			"Every source adds its own share. A new generator nearby raises the fault current, the fault level, at every breaker on that bus.",
			"A breaker has a breaking capacity. A fault above it cannot be broken, and backup protection then cuts off much more.",
			"Now try it: change the impedance and watch the fault current, V ÷ Z, where V is one phase: the line voltage over the square root of three.",
		],
		"pic": [
			{"t": "tower", "p": [0.1, 0.36], "label": "grid"},
			{"t": "wire", "pts": [[0.14, 0.26], [0.45, 0.26], [0.45, 0.5]], "w": 4, "col": "struct"},
			{"t": "wire", "pts": [[0.45, 0.5], [0.84, 0.5]], "w": 4, "col": "struct", "k": "fw", "at": {"1": {"w": 7, "col": "amp"}}},
			{"t": "arrow", "from": [0.9, 0.26], "to": [0.86, 0.47], "label": "fault", "lp": [0.92, 0.16], "col": "bad"},
			{"t": "label", "p": [0.3, 0.14], "text": "grid share", "col": "amp"},
			{"t": "gen", "p": [0.1, 0.74], "label": "new generator", "s": 1},
			{"t": "wire", "pts": [[0.16, 0.74], [0.45, 0.74], [0.45, 0.5]], "w": 4, "col": "struct", "s": 1},
			{"t": "label", "p": [0.3, 0.64], "text": "its share", "col": "amp", "s": 1},
			{"t": "breaker", "p": [0.64, 0.5], "open": false, "label": "must break the sum", "lp": [0.64, 0.38], "s": 2},
			{"t": "box", "r": [0.24, 0.22, 0.1, 0.08], "label": "source impedance", "s": 3, "k": "fz"},
			{"t": "bar", "p": [0.9, 0.86], "h": 0.2, "w": 0.06, "label": "fault current", "col": "amp", "s": 3, "k": "fb"},
			{"t": "curve", "pts": [[0.83, 0.62], [0.97, 0.62]], "dash": true, "col": "limit", "label": "breaker limit", "lp": [0.73, 0.62], "s": 3, "k": "fl"},
		],
	},
	"grading": {
		"title": "Nearest relay trips first", "chapter": "7", "demo": "relay",
		"steps": [
			"A relay watches the current and tells its breaker to open. It waits longer for a small overcurrent and acts fast for a big one.",
			"Every relay above a fault sees its current. Only the nearest should trip, so only that part of the feeder goes dark.",
			"So each relay further up waits a set margin longer than the one below, at the fault current they share. None may trip on load.",
			"Now try it: slide the fault current and watch both relays' times and the margin between them.",
		],
		"pic": [
			{"t": "axes", "r": [0.1, 0.14, 0.56, 0.7], "x": "fault current", "y": "time to trip"},
			{"t": "curve", "pts": [[0.18, 0.3], [0.24, 0.5], [0.32, 0.6], [0.42, 0.66], [0.54, 0.7], [0.66, 0.72]], "col": "s1", "label": "nearest relay", "lp": [0.8, 0.72], "k": "r1"},
			{"t": "curve", "pts": [[0.2, 0.16], [0.24, 0.28], [0.32, 0.4], [0.42, 0.47], [0.54, 0.51], [0.66, 0.53]], "col": "s2", "label": "relay above", "lp": [0.8, 0.53], "s": 1, "k": "r2"},
			{"t": "arrow", "from": [0.42, 0.66], "to": [0.42, 0.48], "label": "margin", "lp": [0.5, 0.58], "col": "limit", "s": 2, "k": "rm"},
			{"t": "curve", "pts": [[0.14, 0.14], [0.14, 0.84]], "dash": true, "col": "limit", "label": "load", "lp": [0.2, 0.9], "s": 2},
						{"t": "curve", "pts": [[0.42, 0.14], [0.42, 0.84]], "dash": true, "col": "limit", "s": 3, "k": "rx"},
		],
	},
	"critical_clearing": {
		"title": "Clear the fault in time", "chapter": "7",
		"steps": [
			"During a nearby fault the generator can hardly send power out, but the turbine keeps pushing. The rotor speeds up and its angle grows.",
			"When the fault clears, the line takes power again and the rotor brakes. It must stop before the point where braking runs out.",
			"The energy gained during the fault must be matched by braking after it: the equal-area rule. A longer fault needs more braking.",
			"The longest fault the machine survives is the critical clearing time. Relay time plus breaker time must beat it.",
		],
		"pic": [
			{"t": "axes", "r": [0.08, 0.14, 0.84, 0.72], "x": "angle", "y": "power"},
			{"t": "curve", "pts": [[0.08, 0.56], [0.92, 0.56]], "col": "power", "faint": true, "label": "turbine", "lp": [0.86, 0.48]},
			{"t": "curve", "pts": [[0.08, 0.86], [0.2, 0.82], [0.32, 0.79], [0.44, 0.77], [0.56, 0.77], [0.68, 0.79], [0.8, 0.82], [0.92, 0.86]], "col": "power", "faint": true, "label": "during the fault", "lp": [0.3, 0.68]},
			{"t": "curve", "pts": [[0.08, 0.86], [0.15, 0.66], [0.22, 0.5], [0.3, 0.38], [0.4, 0.3], [0.5, 0.28], [0.6, 0.3], [0.7, 0.38], [0.78, 0.5], [0.85, 0.66], [0.92, 0.86]], "col": "power", "label": "after it clears", "lp": [0.5, 0.2], "s": 1},
			{"t": "label", "p": [0.62, 0.66], "text": "gain must equal braking", "col": "struct", "s": 2},
			{"t": "area", "pts": [[0.08, 0.56], [0.5, 0.56], [0.5, 0.77], [0.44, 0.77], [0.32, 0.79], [0.2, 0.82], [0.08, 0.86]], "col": "bad", "label": "gain", "lp": [0.15, 0.63], "s": 2},
			{"t": "area", "pts": [[0.5, 0.28], [0.6, 0.3], [0.7, 0.38], [0.78, 0.5], [0.806, 0.56], [0.5, 0.56]], "col": "ok", "label": "braking", "lp": [0.64, 0.46], "s": 2},
			{"t": "curve", "pts": [[0.5, 0.14], [0.5, 0.86]], "dash": true, "col": "limit", "label": "fault cleared", "lp": [0.5, 0.93], "s": 2},
			{"t": "label", "p": [0.8, 0.2], "text": "relay plus breaker: in time", "col": "struct", "s": 3},
		],
	},
	"merit_order": {
		"title": "Cheapest first, until a limit", "chapter": "7", "demo": "merit",
		"steps": [
			"Stack the plants by the cost of one more MWh. Run the cheapest first and add dearer ones as demand rises: the merit order.",
			"The last plant needed sets the price. Sharing load so every running plant has the same extra cost, called lambda, is cheapest.",
			"A corridor between areas has a limit. If cheap power cannot all cross it, dearer plant runs on the far side and the price splits.",
			"Now try it: slide the demand and watch which plants run and which one sets the price.",
		],
		"pic": [
			{"t": "bar", "p": [0.12, 0.84], "h": 0.12, "w": 0.1, "k": "m0", "label": "cheapest", "col": "power", "faint": true},
			{"t": "bar", "p": [0.24, 0.84], "h": 0.22, "w": 0.1, "k": "m1", "label": "cheap", "col": "power", "faint": true},
			{"t": "bar", "p": [0.36, 0.84], "h": 0.36, "w": 0.1, "k": "m2", "label": "dear", "col": "power", "faint": true, "at": {"1": {"col": "power", "faint": false}}},
			{"t": "bar", "p": [0.48, 0.84], "h": 0.54, "w": 0.1, "k": "m3", "label": "dearest", "col": "off"},
			{"t": "label", "p": [0.3, 0.1], "text": "cost of one more MWh", "col": "struct"},
			{"t": "curve", "pts": [[0.42, 0.18], [0.42, 0.84]], "col": "power", "faint": true, "label": "demand", "lp": [0.42, 0.26], "s": 1, "k": "md"},
			{"t": "label", "p": [0.36, 0.44], "text": "sets price", "col": "struct", "s": 1, "k": "mp"},
			{"t": "wire", "pts": [[0.6, 0.5], [0.94, 0.5]], "w": 4, "col": "power", "label": "corridor full", "lp": [0.77, 0.4], "s": 2, "nodemo": true},
			{"t": "label", "p": [0.77, 0.62], "text": "two prices", "col": "struct", "s": 2, "nodemo": true},
					],
	},
	# ---------------- chapter 8 ----------------
	"drop_adds_up": {
		"title": "Drops add up down a feeder", "chapter": "8",
		"steps": [
			"Along a feeder each section drops the voltage a little. The drops add up toward the far end.",
			"Customers near the source see little drop. The last ones see the sum of every section between them and the source.",
			"A tap shifts everyone up or down by the same amount, at peak and at night alike. It moves the spread; it does not shrink it.",
			"Each section drops about R × P plus X × Q, all over V. So compare the gap between peak and night at the far end with the band.",
		],
		"pic": [
			{"t": "bar", "p": [0.12, 0.86], "h": 0.6, "w": 0.07, "label": "source", "col": "volt", "at": {"2": {"h": 0.64}}},
			{"t": "bar", "p": [0.28, 0.86], "h": 0.55, "w": 0.07, "label": "first", "col": "volt", "at": {"2": {"h": 0.59}}},
			{"t": "bar", "p": [0.44, 0.86], "h": 0.49, "w": 0.07, "label": "second", "col": "volt", "at": {"2": {"h": 0.53}}},
			{"t": "bar", "p": [0.6, 0.86], "h": 0.44, "w": 0.07, "label": "third", "col": "volt", "at": {"2": {"h": 0.48}}},
			{"t": "bar", "p": [0.76, 0.86], "h": 0.4, "w": 0.07, "label": "far end", "col": "volt", "at": {"1": {"col": "volt"}, "2": {"h": 0.44}}},
			{"t": "label", "p": [0.44, 0.1], "text": "each section adds a drop", "col": "volt", "at": {"1": {"text": "the far end sees them all"}, "2": {"text": "a tap lifts every bar alike"}, "3": {"text": "peak and night, against the band"}}},
			{"t": "curve", "pts": [[0.06, 0.44], [0.86, 0.44]], "dash": true, "col": "limit", "label": "floor", "lp": [0.92, 0.44]},
			{"t": "bar", "p": [0.172, 0.86], "h": 0.64, "w": 0.025, "named": true, "col": "volt", "s": 2},
			{"t": "bar", "p": [0.332, 0.86], "h": 0.62, "w": 0.025, "named": true, "col": "volt", "s": 2},
			{"t": "bar", "p": [0.492, 0.86], "h": 0.6, "w": 0.025, "named": true, "col": "volt", "s": 2},
			{"t": "bar", "p": [0.652, 0.86], "h": 0.59, "w": 0.025, "named": true, "col": "volt", "s": 2},
			{"t": "bar", "p": [0.812, 0.86], "h": 0.58, "w": 0.025, "named": true, "col": "volt", "s": 2},
			{"t": "curve", "pts": [[0.06, 0.16], [0.86, 0.16]], "dash": true, "col": "limit", "label": "band", "lp": [0.92, 0.16], "s": 2},
			{"t": "label", "p": [0.92, 0.6], "text": "wide: peak", "col": "volt", "s": 2},
			{"t": "label", "p": [0.92, 0.72], "text": "thin: night", "col": "volt", "s": 2},
		],
	},
	"reliability_indices": {
		"title": "How often, and how long", "chapter": "8",
		"steps": [
			"A fault on an overhead line darkens every customer below the nearest fuse or switch upstream of it, until it is repaired or switched round.",
			"SAIFI is how many interruptions the average customer has in a year. SAIDI is how many minutes they spend in the dark.",
			"Switches and fuses shrink how many customers each fault reaches. A tie lets the healthy part be fed from the next feeder.",
			"Very short interruptions are not counted. A switch worked remotely can restore that quickly; a crew driving out cannot.",
		],
		"pic": [
			{"t": "plant", "p": [0.07, 0.42], "label": "substation"},
			{"t": "wire", "pts": [[0.11, 0.36], [0.94, 0.36]], "w": 4, "col": "struct"},
			{"t": "house", "p": [0.24, 0.62], "label": "dark", "lit": false, "at": {"2": {"lit": true, "label": "lit"}}},
			{"t": "house", "p": [0.38, 0.62], "label": "dark", "lit": false, "at": {"2": {"lit": true, "label": "lit"}}},
			{"t": "house", "p": [0.66, 0.62], "label": "dark", "lit": false},
			{"t": "house", "p": [0.8, 0.62], "label": "dark", "lit": false, "at": {"2": {"lit": true, "label": "lit"}}},
			{"t": "arrow", "from": [0.74, 0.12], "to": [0.74, 0.33], "label": "fault", "lp": [0.82, 0.16], "col": "bad", "at": {"2": {"lp": [0.67, 0.2]}}},
			{"t": "label", "p": [0.5, 0.9], "text": "all dark until repaired", "col": "bad", "at": {"1": {"text": "how often, how long"}, "2": {"text": "fewer dark, fed round"}}},
			{"t": "breaker", "p": [0.52, 0.36], "open": true, "label": "switch", "lp": [0.52, 0.2], "s": 2},
			{"t": "label", "p": [0.3, 0.16], "text": "remote: fast", "col": "ok", "s": 3},
			{"t": "breaker", "p": [0.77, 0.36], "open": true, "label": "fault cut off", "lp": [0.7, 0.5], "s": 2},
			{"t": "wire", "pts": [[0.94, 0.36], [0.94, 0.2]], "w": 4, "col": "ok", "label": "tie to next feeder", "lp": [0.88, 0.1], "s": 2},
		],
	},
	"fuse_saving": {
		"title": "Let temporary faults pass", "chapter": "8",
		"steps": [
			"Most overhead faults pass: a branch or a bird touches the line and is gone. Switch off briefly and the fault clears.",
			"A recloser is a breaker that trips, waits and closes again. Its fast curve opens before the fuse on a side branch, a spur, can melt.",
			"If the fault is still there, its slow curve waits so the spur's own fuse clears it, and only that spur goes dark.",
			"Both must hold over the spur's whole range of fault current, from the tap to the far end of the spur.",
		],
		"pic": [
			{"t": "axes", "r": [0.1, 0.14, 0.62, 0.72], "x": "fault current", "y": "time"},
			{"t": "label", "p": [0.86, 0.14], "text": "a bird, then gone", "col": "struct"},
			{"t": "curve", "pts": [[0.12, 0.68], [0.2, 0.78], [0.3, 0.82], [0.45, 0.84], [0.72, 0.85]], "col": "s1", "label": "recloser fast", "lp": [0.86, 0.85], "s": 1},
			{"t": "curve", "pts": [[0.12, 0.56], [0.2, 0.66], [0.3, 0.7], [0.45, 0.73], [0.72, 0.74]], "col": "s2", "label": "fuse melts", "lp": [0.86, 0.74], "s": 1},
			{"t": "curve", "pts": [[0.12, 0.44], [0.2, 0.54], [0.3, 0.58], [0.45, 0.6], [0.72, 0.62]], "col": "s2", "faint": true, "label": "fuse clears", "lp": [0.86, 0.62], "s": 2},
			{"t": "curve", "pts": [[0.12, 0.26], [0.2, 0.36], [0.3, 0.4], [0.45, 0.43], [0.72, 0.44]], "col": "s1", "faint": true, "label": "recloser slow", "lp": [0.86, 0.44], "s": 2},
			{"t": "curve", "pts": [[0.24, 0.14], [0.24, 0.86]], "dash": true, "col": "limit", "s": 3},
			{"t": "curve", "pts": [[0.6, 0.14], [0.6, 0.86]], "dash": true, "col": "limit", "label": "spur's range", "lp": [0.42, 0.22], "s": 3},
		],
	},
	"firm_capacity": {
		"title": "Firm capacity and hot spots", "chapter": "8",
		"steps": [
			"Firm capacity is what a substation can still carry after its largest unit trips: the total minus that one unit.",
			"If the peak is above firm capacity, a trip leaves the survivor overloaded until load is moved away or shed.",
			"A transformer can carry an overload for a while. Its winding hot spot climbs, and above a limit its own protection trips it.",
			"Paper insulation ages faster as it heats: every few degrees more doubles the rate. One hot evening can use days of its life.",
		],
		"pic": [
			{"t": "transformer", "p": [0.16, 0.3], "label": "unit one", "lp": [0.06, 0.3]},
			{"t": "breaker", "p": [0.3, 0.3], "open": false, "label": "breaker", "at": {"1": {"open": true, "label": "unit one trips"}}},
			{"t": "transformer", "p": [0.16, 0.7], "label": "unit two", "lp": [0.06, 0.7]},
			{"t": "wire", "pts": [[0.22, 0.7], [0.46, 0.7], [0.46, 0.5], [0.56, 0.5]], "w": 3, "col": "struct", "at": {"1": {"w": 7, "col": "power"}}},
			{"t": "wire", "pts": [[0.34, 0.3], [0.46, 0.3], [0.46, 0.5]], "w": 3, "col": "struct", "at": {"1": {"col": "off", "w": 2}}},
			{"t": "house", "p": [0.6, 0.5], "label": "town"},
			{"t": "label", "p": [0.36, 0.1], "text": "firm: what one unit carries", "col": "ok", "at": {"1": {"text": "one trips: the other overloads", "col": "bad"}}},
			{"t": "bar", "p": [0.86, 0.86], "h": 0.3, "w": 0.06, "label": "hot spot", "col": "power", "s": 2, "at": {"3": {"h": 0.4, "col": "power"}}},
			{"t": "curve", "pts": [[0.79, 0.4], [0.93, 0.4]], "col": "limit", "label": "trip limit", "lp": [0.86, 0.3], "s": 2},
			{"t": "label", "p": [0.6, 0.86], "text": "ageing doubles", "col": "bad", "s": 3},
		],
	},
	"voltage_rise": {
		"title": "Rooftop sun lifts the voltage", "chapter": "8",
		"steps": [
			"At noon on a quiet feeder, rooftop solar can make more than the street uses. The extra flows back toward the substation.",
			"Power flowing back raises the voltage toward the roofs, the mirror image of the evening sag.",
			"The same wire must keep everyone in band at both: high at noon, low at the evening peak. The most solar that fits is the hosting capacity.",
			"Anything that lowers the noon rise without deepening the evening sag lets more sun fit.",
		],
		"pic": [
			{"t": "axes", "r": [0.08, 0.14, 0.84, 0.7], "x": "along the feeder", "y": "voltage"},
			{"t": "curve", "pts": [[0.08, 0.26], [0.92, 0.26]], "dash": true, "col": "limit"},
			{"t": "curve", "pts": [[0.08, 0.72], [0.92, 0.72]], "dash": true, "col": "limit", "label": "band", "lp": [0.2, 0.8]},
			{"t": "label", "p": [0.1, 0.93], "text": "substation", "col": "struct"},
			{"t": "arrow", "from": [0.7, 0.56], "to": [0.3, 0.56], "label": "power flows back", "lp": [0.5, 0.64], "col": "power", "e": 1},
			{"t": "curve", "pts": [[0.08, 0.48], [0.4, 0.42], [0.7, 0.34], [0.92, 0.3]], "col": "volt", "label": "noon, sun", "lp": [0.62, 0.22], "s": 1, "at": {"3": {"pts": [[0.08, 0.48], [0.4, 0.45], [0.7, 0.4], [0.92, 0.37]]}}},
			{"t": "curve", "pts": [[0.08, 0.48], [0.4, 0.56], [0.7, 0.64], [0.92, 0.68]], "col": "volt", "faint": true, "label": "evening", "lp": [0.62, 0.8], "s": 2},
		],
	},
}

## The job that first needs each primer, in play order. A job not listed introduces nothing new (an exam, or a repeat in a new place).
const JOBS := {
	"L01": ["current", "voltage", "resistance", "power", "voltage_shared", "cable_resistance"],
	"L02": ["currents_add"],
	"L03": ["heat_in_cable", "same_power_less_current"],
	"L04": ["ac", "alternator"],
	"L05": ["transformer", "per_unit", "sag_clearance"],
	"L29": ["creepage"],
	"L30": ["capacitor", "cable_charging", "energy_vs_power"],
	"L07": ["phasor", "reactive_power"],
	"L08": ["reactance", "harmonic_resonance"],
	"L09": ["fault", "series_capacitor"],
	"L10": ["three_phases", "three_phase"],
	"L11": ["star_delta", "motor_start"],
	"L12": ["power_angle"],
	"L13": ["excitation_q"],
	"L14": ["tap_changer"],
	"L15": ["ferranti"],
	"L16": ["loop_flow", "n_minus_one"],
	"L17": ["pv_nose"],
	"L18": ["load_flow", "q_limit"],
	"L19": ["frequency_balance", "inertia_rocof", "droop_reserve"],
	"L20": ["duck_curve"],
	"L21": ["inverters_inertia"],
	"L23": ["fault_level"],
	"L24": ["grading"],
	"L25": ["critical_clearing"],
	"L26": ["merit_order"],
	"L31": ["drop_adds_up"],
	"L32": ["reliability_indices"],
	"L33": ["fuse_saving"],
	"L34": ["firm_capacity"],
	"L35": ["voltage_rise"],
}

## Primers that follow a job instead of preceding it: the prologue keeps its surprise, the cascade card comes after its blackout.
const AFTER := {
	"P0": ["cascade"],
}

static func for_job(job: String) -> Array: return (JOBS.get(job, []) as Array).duplicate()

static func job_of(id: String) -> String:
	for j in JOBS: if (JOBS[j] as Array).has(id): return str(j)
	for j in AFTER: if (AFTER[j] as Array).has(id): return str(j)
	return ""

static func after_job(job: String) -> Array: return (AFTER.get(job, []) as Array).duplicate()

static func has(id: String) -> bool: return PRIMERS.has(id)
static func get_primer(id: String) -> Dictionary: return PRIMERS.get(id, {})

## Every primer in play order of the jobs that open them (the Codex lists them so).
static func ordered(order: Array) -> Array:
	var out: Array = []
	for j in order:
		for id in for_job(str(j)) + after_job(str(j)): if not out.has(id): out.append(id)
	for id in PRIMERS: if not out.has(id): out.append(id)
	return out
