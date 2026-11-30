// Concept primers (owner 11-29): the live demonstrations a primer card shows before a job that introduces an idea. Read-only: every number a
// primer prints comes from here, and here only calls the engine's own solvers and tables (no new physics, no engine number changes).
// A demo is deliberately NOT the job's own setup (one lamp, not the job's homes; a smaller load on a longer loop), so it never shows a job's answer.
import { abs, cx, dmath } from '@core/numerics';
import { COPPER } from '../data/conductors';
import { cableLoopR, GROUND, solveMna, type Elem } from '../sim/bench/mna';
import { emfPeak, emfRms, frequencyHz } from '../sim/bench/machine';
import { solveL01, solveL03 } from '../sim/bench/scenarios';
import { runFrequencyWindow, type FreqInput } from '../sim/dynamics/frequency';
import { economicDispatch, type EdUnit } from '../sim/dispatch/ed';
import { idmtTime } from '../sim/protection/relays';
import { HOME_V, HOME_W, SOURCE_V } from './bench';

/** "cable": one lamp at the end of a two-core copper cable from the island's source. The sliders' stops. */
export const PRIMER_CABLE = { lengthsM: [50, 100, 200, 300, 400, 600, 800], sizesMm2: COPPER.map((c) => c.areaMm2), homes: 1 } as const;
/** "volts": the same power sent down the same cable at several sending voltages (a load and loop unlike any job's). */
export const PRIMER_VOLTS = { voltsV: [SOURCE_V, 2 * SOURCE_V, 3 * SOURCE_V, 4 * SOURCE_V], loadW: 150, mm2: 16, loopKm: 3 } as const;

export interface PrimerCable { ok: boolean; lengthM: number; mm2: number; rOhm: number; vSourceV: number; vLampV: number; iA: number; lossW: number; lampW: number; lampRatedW: number; glow: number; reason?: string }
export interface PrimerVolts { ok: boolean; vSendV: number; loadW: number; mm2: number; loopKm: number; rOhm: number; iA: number; lossW: number; lossPct: number; lossPctOfSent: number; vFarV: number; reason?: string }

const copper = (mm2: number) => COPPER.find((c) => c.areaMm2 === mm2) ?? null;

/** One lamp (the homes' own rating) at the end of `lengthM` of two-core copper of `mm2`: solveL01 with one home. */
export function primerCable(lengthM: number, mm2: number): PrimerCable {
  const c = copper(mm2), L = Number(lengthM);
  const base = { lengthM: L, mm2, vSourceV: SOURCE_V, lampRatedW: HOME_W };
  if (!c || !Number.isFinite(L) || L <= 0) return { ok: false, rOhm: 0, vLampV: 0, iA: 0, lossW: 0, lampW: 0, glow: 0, reason: 'primer.badInput', ...base };
  const rOhm = cableLoopR(c.r20OhmPerKm, L, 2);
  const r = solveL01({ vSource: SOURCE_V, loopROhm: rOhm, homes: PRIMER_CABLE.homes, homeW: HOME_W, homeV: HOME_V });
  if (!r.ok) return { ok: false, rOhm, vLampV: 0, iA: 0, lossW: 0, lampW: 0, glow: 0, reason: r.error.key, ...base };
  return { ok: true, rOhm, vLampV: r.vLoad, iA: r.iA, lossW: r.cableLossW, lampW: r.loadW, glow: Math.max(0, Math.min(1, r.loadW / HOME_W)), ...base };
}

/** PRIMER_VOLTS.loadW delivered through PRIMER_VOLTS.loopKm of mm2 copper with the sending end held at `vSendV`: solveL03. */
export function primerVolts(vSendV: number): PrimerVolts {
  const { loadW, mm2, loopKm } = PRIMER_VOLTS, c = copper(mm2)!;
  const rOhm = cableLoopR(c.r20OhmPerKm, loopKm * 1000 / 2, 2);
  const base = { vSendV, loadW, mm2, loopKm, rOhm };
  const r = solveL03({ rOhmPerKm20C: c.r20OhmPerKm, loopKm, vSend: vSendV, pLoadW: loadW });
  if (!r.ok) return { ok: false, iA: 0, lossW: 0, lossPct: 0, lossPctOfSent: 0, vFarV: 0, reason: r.error.key, ...base };
  // lossPct is the loss over what is delivered; lossPctOfSent is the loss over what was sent (delivered + lost), which is what "lost on the way" means.
  return { ok: true, iA: r.iA, lossW: r.lossW, lossPct: r.lossPctExact, lossPctOfSent: (100 * r.lossW) / (r.lossW + loadW), vFarV: r.vFar, ...base };
}

// ---- pass 2 (11-30): demos for chapters 2-8 (BUGS P06). Each is a small setup of its own, solved by the engine's own solver. ----

/** "alternator": a small set with fixed coil and field; shaft speed and poles are the chips (WO-04 turns at 10 rpm per hertz of the region, 500 or 600 rpm: never offered). */
export const PRIMER_ALT = { rpm: [750, 1000, 1500, 3000], poles: [2, 4, 6, 8], turns: 120, fieldT: 0.4, areaM2: 0.03 } as const;
/** "phasor" and "capbank": one load on a short supply line, single phase. The angle chips and the capacitor steps. */
export const PRIMER_AC = { vSourceV: 230, lineOhm: { re: 0.25, im: 0.15 }, loadW: 3000, anglesDeg: [0, 20, 35, 45, 60], motorQvar: 3000, capStepVar: 500, capSteps: 8, f0: 50 } as const;
/** "tap": a distribution transformer whose turns ratio moves in steps; the street sees it at a quiet night and a busy peak. */
export const PRIMER_TAP = { vHvV: 11000, nominal: 230 / 11000, stepPct: 2.5, taps: [-4, -3, -2, -1, 0, 1, 2, 3, 4], lineOhm: { re: 0.35, im: 0.2 }, nightW: 2000, peakW: 9000, pf: 0.95, bandPu: [0.94, 1.06] } as const;
/** "inertia": four alike steam units cover a step loss; the chips set each unit's inertia constant H. No load shedding, so the dip is bare. */
export const PRIMER_INERTIA = { hS: [1.5, 3, 6, 9], units: 4, unitMVA: 300, unitP0MW: 180, unitPmaxMW: 260, droopPu: 0.05, loadMW: 720, stepMW: 90, f0: 50 } as const;
/** "fault": an 11 kV bus fed through a source impedance; the chips set that impedance. A breaker rated for a set current stands on the bus. */
export const PRIMER_FAULT = { kv: 11, zSourceOhm: [0.4, 0.8, 1.6, 3.2], rFaultOhm: 0.001, breakerKA: 12.5 } as const;
/** "relay": two IEC standard-inverse relays in series, the near one set fast, the one above slower; the slider is the fault current. */
export const PRIMER_RELAY = { ampsA: [400, 600, 900, 1400, 2000, 3000, 4500], near: { is: 150, tms: 0.1 }, up: { is: 250, tms: 0.25 } } as const;
/** "merit": four plants with rising costs; the slider is the demand. */
export const PRIMER_MERIT = { demandMW: [150, 300, 450, 600, 750, 900], plants: [
  { id: 'hydro', a: 0, b: 8, c: 0.001, pMin: 0, pMax: 200 },
  { id: 'coal', a: 0, b: 30, c: 0.004, pMin: 0, pMax: 300 },
  { id: 'gas', a: 0, b: 55, c: 0.006, pMin: 0, pMax: 250 },
  { id: 'peaker', a: 0, b: 110, c: 0.02, pMin: 0, pMax: 200 },
] } as const;

export interface PrimerAlt { ok: boolean; rpm: number; poles: number; fHz: number; peakV: number; rmsV: number }
export interface PrimerAc { ok: boolean; angleDeg: number; capVar: number; pW: number; qLoadVar: number; qLineVar: number; sLineVA: number; iA: number; pfLine: number; vLoadV: number; lossW: number; reason?: string }
export interface PrimerTap { ok: boolean; tap: number; ratio: number; vNightV: number; vPeakV: number; nightPu: number; peakPu: number; bandPu: [number, number]; reason?: string }
export interface PrimerInertia { ok: boolean; hS: number; nadirHz: number; tNadirS: number; rocofHzS: number; fEndHz: number; trace: { t: number[]; f: number[] }; reason?: string }
export interface PrimerFault { ok: boolean; zOhm: number; faultKA: number; breakerKA: number; tooBig: boolean; reason?: string }
export interface PrimerRelay { ok: boolean; amps: number; nearS: number | null; upS: number | null; marginS: number | null }
export interface PrimerMerit { ok: boolean; demandMW: number; lambda: number; plants: { id: string; mw: number; pMax: number; marginal: boolean; costPerMWh: number }[]; reason?: string }

/** Frequency, peak and rms of the primer's set: f = poles x rpm / 120 and e0 = N B A w, by the engine's own machine formulas. */
export function primerAlternator(rpm: number, poles: number): PrimerAlt {
  const f = frequencyHz(poles, rpm), e0 = emfPeak(PRIMER_ALT.turns, PRIMER_ALT.fieldT, PRIMER_ALT.areaM2, 2 * Math.PI * f);
  return { ok: Number.isFinite(f) && f > 0, rpm, poles, fHz: f, peakV: e0, rmsV: emfRms(e0) };
}

/** Source, line, load (P and the load's own Q) and an optional shunt capacitor bank at the load: solved by MNA at f0. */
function acCircuit(qLoad: number, capVar: number): PrimerAc & { ok: boolean } {
  const { vSourceV, lineOhm, loadW, f0 } = PRIMER_AC, w = 2 * Math.PI * f0;
  const el: Elem[] = [
    { kind: 'V', id: 'src', a: 's', b: GROUND, e: cx(vSourceV) },
    { kind: 'Z', id: 'line', a: 's', b: 'l', z: cx(lineOhm.re, lineOhm.im) },
    { kind: 'LOAD', id: 'load', a: 'l', b: GROUND, p: loadW, q: qLoad, vnom: vSourceV },
  ];
  if (capVar > 0) el.push({ kind: 'C', id: 'cap', a: 'l', b: GROUND, f: capVar / (w * vSourceV * vSourceV) });
  const r = solveMna(el, w);
  const base = { angleDeg: 0, capVar, qLoadVar: qLoad };
  if (!r.ok) return { ok: false, pW: 0, qLineVar: 0, sLineVA: 0, iA: 0, pfLine: 0, vLoadV: 0, lossW: 0, reason: r.error.key, ...base };
  const sSrc = r.S['src']!, sLoad = r.S['load']!, sLine = r.S['line']!;
  const pIn = -sSrc.re, qIn = -sSrc.im, sIn = dmath.hypot(pIn, qIn);
  return { ok: true, pW: sLoad.re, qLineVar: qIn, sLineVA: sIn, iA: abs(r.I['line']!), pfLine: sIn > 0 ? pIn / sIn : 1, vLoadV: abs(r.V['l']!), lossW: sLine.re, ...base };
}

/** "phasor": the same useful power with the current lagging the voltage by `angleDeg` (the load's Q = P tan(angle)). */
export function primerPhasor(angleDeg: number): PrimerAc {
  const q = PRIMER_AC.loadW * dmath.tan((angleDeg * Math.PI) / 180);
  return { ...acCircuit(q, 0), angleDeg };
}

/** "capbank": a motor load (PRIMER_AC.loadW, motorQvar) with `steps` capacitor steps of capStepVar (rated at the source voltage) beside it. */
export function primerCapbank(steps: number): PrimerAc {
  const r = acCircuit(PRIMER_AC.motorQvar, Math.max(0, steps) * PRIMER_AC.capStepVar);
  return { ...r, angleDeg: (dmath.atan2(PRIMER_AC.motorQvar, PRIMER_AC.loadW) * 180) / Math.PI };
}

/** "tap": the street voltage at night and at peak with the transformer on tap step `tap` (ratio = nominal x (1 + tap x stepPct %)). */
export function primerTap(tap: number): PrimerTap {
  const c = PRIMER_TAP, n = c.nominal * (1 + (tap * c.stepPct) / 100), q = (p: number) => p * dmath.tan(dmath.acos(c.pf));
  const solve = (p: number) => solveMna([
    { kind: 'V', id: 'hv', a: 'h', b: GROUND, e: cx(c.vHvV) },
    { kind: 'T', id: 'tx', a: 'h', b: GROUND, c: 's', d: GROUND, n },
    { kind: 'Z', id: 'line', a: 's', b: 'l', z: cx(c.lineOhm.re, c.lineOhm.im) },
    { kind: 'LOAD', id: 'load', a: 'l', b: GROUND, p, q: q(p), vnom: 230 },
  ], 2 * Math.PI * 50);
  const a = solve(c.nightW), b = solve(c.peakW);
  if (!a.ok || !b.ok) return { ok: false, tap, ratio: n, vNightV: 0, vPeakV: 0, nightPu: 0, peakPu: 0, bandPu: [...c.bandPu], reason: 'primer.noSolution' };
  const vn = abs(a.V['l']!), vp = abs(b.V['l']!);
  return { ok: true, tap, ratio: n, vNightV: vn, vPeakV: vp, nightPu: vn / 230, peakPu: vp / 230, bandPu: [...c.bandPu] };
}

export const primerInertiaInput = (hS: number): FreqInput => {
  const c = PRIMER_INERTIA;
  return {
    f0: c.f0, loadMW: c.loadMW, disturbanceMW: c.stepMW, bess: [], gridCode: { deadbandHz: 0.015, ufls: [] },
    units: Array.from({ length: c.units }, (_, i) => ({ id: `u${i + 1}`, kind: 'steam' as const, S: c.unitMVA, H: hS, R: c.droopPu, P0: c.unitP0MW, Pmin: 0, Pmax: c.unitPmaxMW })),
    window: { maxS: 20, traceDt: 0.1, settleAfterS: 20 },
  };
};
/** "inertia": the frequency after a step loss with every unit's H set to `hS`: runFrequencyWindow (the chapter 6 model). */
export function primerInertia(hS: number): PrimerInertia {
  const r = runFrequencyWindow(primerInertiaInput(hS));
  if (!r.ok) return { ok: false, hS, nadirHz: 0, tNadirS: 0, rocofHzS: 0, fEndHz: 0, trace: { t: [], f: [] }, reason: r.error ?? 'primer.noSolution' };
  return { ok: true, hS, nadirHz: r.nadirHz, tNadirS: r.tNadir, rocofHzS: r.rocof0, fEndHz: r.fEndHz, trace: { t: [...r.trace.t], f: [...r.trace.fHz] } };
}

/** "fault": a bolted fault on the bus behind a source impedance of `zOhm` (reactive): MNA, phase voltage kv / root three. */
export function primerFault(zOhm: number): PrimerFault {
  const c = PRIMER_FAULT;
  const r = solveMna([
    { kind: 'V', id: 'src', a: 'b', b: GROUND, e: cx((c.kv * 1000) / dmath.sqrt(3)), z: cx(0, zOhm) },
    { kind: 'R', id: 'fault', a: 'b', b: GROUND, r: c.rFaultOhm },
  ], 2 * Math.PI * 50);
  if (!r.ok) return { ok: false, zOhm, faultKA: 0, breakerKA: c.breakerKA, tooBig: false, reason: r.error.key };
  const ka = abs(r.I['fault']!) / 1000;
  return { ok: true, zOhm, faultKA: ka, breakerKA: c.breakerKA, tooBig: ka > c.breakerKA };
}

/** "relay": both relays' operating times at `amps` (IEC standard inverse, idmtTime); null = does not operate. */
export function primerRelay(amps: number): PrimerRelay {
  const c = PRIMER_RELAY;
  const t1 = idmtTime('SI', c.near.tms, amps, c.near.is), t2 = idmtTime('SI', c.up.tms, amps, c.up.is);
  const fin = (t: number) => (Number.isFinite(t) ? t : null);
  return { ok: true, amps, nearS: fin(t1), upS: fin(t2), marginS: Number.isFinite(t1) && Number.isFinite(t2) ? t2 - t1 : null };
}

/** "merit": the cheapest way to meet `demandMW` from the four plants: economicDispatch; the marginal plant is the one not at a limit. */
export function primerMerit(demandMW: number): PrimerMerit {
  const units: EdUnit[] = PRIMER_MERIT.plants.map((p) => ({ a: p.a, b: p.b, c: p.c, pMin: p.pMin, pMax: p.pMax }));
  const r = economicDispatch(units, demandMW);
  const plants = PRIMER_MERIT.plants.map((p, i) => ({ id: p.id, mw: r.p[i] ?? 0, pMax: p.pMax, marginal: r.binding[i] === 'free' && (r.p[i] ?? 0) > 1e-6, costPerMWh: p.b + 2 * p.c * (r.p[i] ?? 0) }));
  return { ok: r.feasible, demandMW, lambda: r.lambda, plants, ...(r.feasible ? {} : { reason: r.code || 'primer.noSolution' }) };
}

/** The primer query: primer("cable", lengthM, mm2) | primer("volts", vSendV) | primer("alternator", rpm, poles) | primer("phasor", deg) | primer("capbank", steps)
 * | primer("tap", step) | primer("inertia", H) | primer("fault", zOhm) | primer("relay", amps) | primer("merit", MW) | primer("stops") (every control's stops). */
export function primerQuery(kind: unknown, a?: unknown, b?: unknown): unknown {
  switch (kind) {
    case 'cable': return primerCable(Number(a), Number(b));
    case 'volts': return primerVolts(Number(a));
    case 'alternator': return primerAlternator(Number(a), Number(b));
    case 'phasor': return primerPhasor(Number(a));
    case 'capbank': return primerCapbank(Number(a));
    case 'tap': return primerTap(Number(a));
    case 'inertia': return primerInertia(Number(a));
    case 'fault': return primerFault(Number(a));
    case 'relay': return primerRelay(Number(a));
    case 'merit': return primerMerit(Number(a));
    case 'stops': return {
      cable: { lengthsM: [...PRIMER_CABLE.lengthsM], sizesMm2: [...PRIMER_CABLE.sizesMm2] }, volts: { ...PRIMER_VOLTS, voltsV: [...PRIMER_VOLTS.voltsV] }, sourceV: SOURCE_V, homeW: HOME_W,
      alternator: { rpm: [...PRIMER_ALT.rpm], poles: [...PRIMER_ALT.poles] }, phasor: { anglesDeg: [...PRIMER_AC.anglesDeg] }, capbank: { steps: PRIMER_AC.capSteps, stepVar: PRIMER_AC.capStepVar },
      tap: { taps: [...PRIMER_TAP.taps], bandPu: [...PRIMER_TAP.bandPu] }, inertia: { hS: [...PRIMER_INERTIA.hS], f0: PRIMER_INERTIA.f0 }, fault: { zOhm: [...PRIMER_FAULT.zSourceOhm], breakerKA: PRIMER_FAULT.breakerKA },
      relay: { ampsA: [...PRIMER_RELAY.ampsA] }, merit: { demandMW: [...PRIMER_MERIT.demandMW], ids: PRIMER_MERIT.plants.map((p) => p.id) },
    };
    default: return { ok: false, reason: 'primer.unknown' };
  }
}
