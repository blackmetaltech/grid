// Concept primers: every number a primer demo prints is the engine's own (solveL01 / solveL03 on the catalogue's copper rows), the demo is
// never a job's own setup, and the physics the cards teach holds in those numbers (longer -> more R, lower V; thicker -> less R; higher
// voltage -> less current and less loss for the same power).
import { describe, expect, it } from 'vitest';
import { COPPER } from '../data/conductors';
import { cableLoopR } from '../sim/bench/mna';
import { solveL01, solveL03 } from '../sim/bench/scenarios';
import { HOME_W, L03_LOAD_W, SOURCE_V, HOMES, GEOM } from './bench';
import { PRIMER_CABLE, PRIMER_VOLTS, primerCable, primerQuery, primerVolts, PRIMER_ALT, PRIMER_AC, PRIMER_TAP, PRIMER_INERTIA, PRIMER_FAULT, PRIMER_RELAY, PRIMER_MERIT,
  primerAlternator, primerPhasor, primerCapbank, primerTap, primerInertia, primerInertiaInput, primerFault, primerRelay, primerMerit } from './primer';
import { emfPeak, emfRms, frequencyHz } from '../sim/bench/machine';
import { runFrequencyWindow } from '../sim/dynamics/frequency';
import { economicDispatch } from '../sim/dispatch/ed';
import { idmtTime } from '../sim/protection/relays';
import { SC } from '../sim/ch7/data';
import { MACHINE } from './ch2/machine';
import { Engine } from '@core/kit';
import { dmath } from '@core/numerics';
import { GAME } from '../game';

describe('primer demos', () => {
  it('cable: the numbers are solveL01 with one lamp on the catalogue row', () => {
    for (const mm2 of PRIMER_CABLE.sizesMm2) for (const L of PRIMER_CABLE.lengthsM) {
      const p = primerCable(L, mm2), row = COPPER.find((c) => c.areaMm2 === mm2)!;
      const R = cableLoopR(row.r20OhmPerKm, L, 2), r = solveL01({ vSource: SOURCE_V, loopROhm: R, homes: 1 });
      expect(p.rOhm).toBeCloseTo(R, 12);
      if (!r.ok) { expect(p.ok).toBe(false); continue; }
      expect(p.ok).toBe(true);
      expect(p.vLampV).toBeCloseTo(r.vLoad, 12); expect(p.iA).toBeCloseTo(r.iA, 12); expect(p.lossW).toBeCloseTo(r.cableLossW, 12);
      expect(p.glow).toBeCloseTo(Math.min(1, r.loadW / HOME_W), 12);
      expect(p.vSourceV).toBe(SOURCE_V);
    }
  });
  it('cable: longer gives more R and a dimmer lamp; thicker gives less R and a brighter lamp', () => {
    const mm2 = PRIMER_CABLE.sizesMm2[2]!;
    const ls = PRIMER_CABLE.lengthsM.map((L) => primerCable(L, mm2)).filter((p) => p.ok);
    for (let i = 1; i < ls.length; i++) { expect(ls[i]!.rOhm).toBeGreaterThan(ls[i - 1]!.rOhm); expect(ls[i]!.vLampV).toBeLessThan(ls[i - 1]!.vLampV); expect(ls[i]!.glow).toBeLessThan(ls[i - 1]!.glow); }
    const ts = PRIMER_CABLE.sizesMm2.map((a) => primerCable(300, a)).filter((p) => p.ok);
    for (let i = 1; i < ts.length; i++) { expect(ts[i]!.rOhm).toBeLessThan(ts[i - 1]!.rOhm); expect(ts[i]!.vLampV).toBeGreaterThan(ts[i - 1]!.vLampV); }
  });
  it('cable: one lamp, never the homes of L01 or L02', () => {
    expect(PRIMER_CABLE.homes).toBe(1);
    expect(HOMES.l01).not.toContain(1); expect(HOMES.l02).not.toContain(1);
  });
  it('volts: the numbers are solveL03 at each sending voltage; higher voltage, less current and less loss', () => {
    const row = COPPER.find((c) => c.areaMm2 === PRIMER_VOLTS.mm2)!;
    let last: ReturnType<typeof primerVolts> | null = null;
    for (const v of PRIMER_VOLTS.voltsV) {
      const p = primerVolts(v), r = solveL03({ rOhmPerKm20C: row.r20OhmPerKm, loopKm: PRIMER_VOLTS.loopKm, vSend: v, pLoadW: PRIMER_VOLTS.loadW });
      expect(r.ok).toBe(true); if (!r.ok) continue;
      expect(p.ok).toBe(true); expect(p.iA).toBeCloseTo(r.iA, 12); expect(p.lossW).toBeCloseTo(r.lossW, 12); expect(p.lossPct).toBeCloseTo(r.lossPctExact, 12); expect(p.lossPctOfSent).toBeCloseTo(100 * p.lossW / (p.lossW + PRIMER_VOLTS.loadW), 12); expect(p.vFarV).toBeCloseTo(r.vFar, 12);
      if (last) { expect(p.iA).toBeLessThan(last.iA); expect(p.lossW).toBeLessThan(last.lossW); }
      last = p;
    }
  });
  it("volts: not L03's load or distance", () => {
    expect(PRIMER_VOLTS.loadW).not.toBe(L03_LOAD_W);
    expect(PRIMER_VOLTS.loopKm * 1000 / 2).not.toBe(GEOM.l03.distanceM);
  });
  it('the bridge query answers the same numbers', () => {
    const g = new Engine(GAME); g.act('newGame', [1, 'sandbox']);
    const e = g.q('primer', ['cable', 200, 6]) as ReturnType<typeof primerCable>;
    expect(e).toEqual(primerCable(200, 6));
    expect(g.q('primer', ['volts', 230])).toEqual(primerVolts(230));
    const st = primerQuery('stops') as { cable: { lengthsM: number[] }; sourceV: number };
    expect(st.cable.lengthsM).toEqual([...PRIMER_CABLE.lengthsM]); expect(st.sourceV).toBe(SOURCE_V);
  });
});

// pass 2 (11-30, BUGS P06): the chapter 2-8 demos. Every number is the engine's own solver on a setup that is no job's.
describe('primer demos, chapters 2-8', () => {
  it('alternator: f = poles x rpm / 120 and e0 = N B A w from the machine formulas; faster or more poles, higher f and voltage', () => {
    for (const n of PRIMER_ALT.rpm) for (const p of PRIMER_ALT.poles) {
      const a = primerAlternator(n, p), f = frequencyHz(p, n), e0 = emfPeak(PRIMER_ALT.turns, PRIMER_ALT.fieldT, PRIMER_ALT.areaM2, 2 * Math.PI * f);
      expect(a.ok).toBe(true); expect(a.fHz).toBeCloseTo(f, 12); expect(a.peakV).toBeCloseTo(e0, 9); expect(a.rmsV).toBeCloseTo(emfRms(e0), 9);
      expect(a.peakV / a.rmsV).toBeCloseTo(Math.SQRT2, 9);
    }
    expect(primerAlternator(1000, 6).fHz).toBeGreaterThan(primerAlternator(1000, 4).fHz);
    expect(primerAlternator(1500, 4).rmsV).toBeGreaterThan(primerAlternator(750, 4).rmsV);
  });
  it("alternator: never WO-04's shaft speed", () => {
    for (const f0 of [50, 60]) expect(PRIMER_ALT.rpm as readonly number[]).not.toContain(f0 * MACHINE.rpmPerHz);
  });
  it('phasor: the same useful power; a wider angle needs more line current and gives a lower power factor; Tellegen holds', () => {
    let last = 0;
    for (const d of PRIMER_AC.anglesDeg) {
      const a = primerPhasor(d);
      expect(a.ok).toBe(true); expect(a.angleDeg).toBe(d);
      expect(a.iA).toBeGreaterThan(last); last = a.iA;
      expect(a.pfLine).toBeLessThanOrEqual(1 + 1e-12);
      expect(Math.abs(a.sLineVA - a.iA * PRIMER_AC.vSourceV)).toBeLessThan(1e-6 * a.sLineVA);   // S = V I at the source
      expect(a.lossW).toBeCloseTo(a.iA * a.iA * PRIMER_AC.lineOhm.re, 6);                      // the line's heat is I^2 R
    }
    expect(primerPhasor(0).pfLine).toBeCloseTo(1, 3);
  });
  it('capbank: each step cancels reactive current until the line Q crosses zero, then over-corrects', () => {
    const rs = Array.from({ length: PRIMER_AC.capSteps + 1 }, (_, k) => primerCapbank(k));
    const best = rs.reduce((b, r, k) => (r.iA < rs[b]!.iA ? k : b), 0);
    for (let k = 1; k <= best; k++) { expect(rs[k]!.iA).toBeLessThan(rs[k - 1]!.iA); expect(rs[k]!.qLineVar).toBeLessThan(rs[k - 1]!.qLineVar); }
    for (let k = best + 1; k < rs.length; k++) expect(rs[k]!.iA).toBeGreaterThan(rs[k - 1]!.iA);
    expect(rs[best]!.pfLine).toBeGreaterThan(0.99); expect(best).toBeGreaterThan(0); expect(best).toBeLessThan(PRIMER_AC.capSteps);
  });
  it('tap: each step up raises night and peak alike; the night-peak spread is the same at every tap (a tap moves, it does not shrink)', () => {
    const rs = PRIMER_TAP.taps.map((t) => primerTap(t));
    for (let i = 1; i < rs.length; i++) { expect(rs[i]!.nightPu).toBeGreaterThan(rs[i - 1]!.nightPu); expect(rs[i]!.peakPu).toBeGreaterThan(rs[i - 1]!.peakPu); }
    const spread = rs.map((r) => r.nightPu - r.peakPu);
    for (const x of spread) expect(x).toBeGreaterThan(0);
    expect(Math.max(...spread) / Math.min(...spread)).toBeLessThan(1.25);   // about the same: the loads are constant-impedance, so the drop grows a little with the voltage
    expect(rs.some((r) => r.peakPu < PRIMER_TAP.bandPu[0] && r.nightPu < PRIMER_TAP.bandPu[1])).toBe(true);
    expect(rs.some((r) => r.peakPu >= PRIMER_TAP.bandPu[0] && r.nightPu <= PRIMER_TAP.bandPu[1])).toBe(true);
  });
  it('inertia: runFrequencyWindow itself; more H, slower fall (RoCoF) and a shallower, later lowest point', () => {
    let last: ReturnType<typeof primerInertia> | null = null;
    for (const h of PRIMER_INERTIA.hS) {
      const a = primerInertia(h), r = runFrequencyWindow(primerInertiaInput(h));
      expect(a.ok).toBe(true); expect(a.nadirHz).toBe(r.nadirHz); expect(a.rocofHzS).toBe(r.rocof0); expect(a.trace.f).toEqual(r.trace.fHz);
      expect(a.rocofHzS).toBeCloseTo((-PRIMER_INERTIA.stepMW * PRIMER_INERTIA.f0) / (2 * h * PRIMER_INERTIA.units * PRIMER_INERTIA.unitMVA), 9);
      if (last) { expect(a.nadirHz).toBeGreaterThan(last.nadirHz); expect(a.tNadirS).toBeGreaterThan(last.tNadirS); expect(Math.abs(a.rocofHzS)).toBeLessThan(Math.abs(last.rocofHzS)); }
      last = a;
    }
  });
  it('fault: I = V / Z through MNA; halving Z doubles the fault current; the smallest Z is too much for the breaker', () => {
    for (const z of PRIMER_FAULT.zSourceOhm) {
      const a = primerFault(z), vph = (PRIMER_FAULT.kv * 1000) / Math.sqrt(3);
      expect(a.ok).toBe(true); expect(a.faultKA * 1000).toBeCloseTo(vph / dmath.hypot(z, PRIMER_FAULT.rFaultOhm), 3);
    }
    expect(primerFault(0.4).faultKA / primerFault(0.8).faultKA).toBeCloseTo(2, 3);
    expect(primerFault(PRIMER_FAULT.zSourceOhm[0]).tooBig).toBe(true); expect(primerFault(PRIMER_FAULT.zSourceOhm[3]).tooBig).toBe(false);
  });
  it("fault: not chapter 7's feeder source", () => {
    const zL24 = (SC.l24.kv * SC.l24.kv) / SC.l24.sscMVA;
    for (const z of PRIMER_FAULT.zSourceOhm) expect(Math.abs(z - zL24)).toBeGreaterThan(0.05);
  });
  it('relay: idmtTime for both relays; the near relay is always faster; the margin shrinks as the current grows', () => {
    let lastM = Infinity;
    for (const i of PRIMER_RELAY.ampsA) {
      const a = primerRelay(i);
      expect(a.nearS).toBeCloseTo(idmtTime('SI', PRIMER_RELAY.near.tms, i, PRIMER_RELAY.near.is), 12);
      expect(a.upS).toBeCloseTo(idmtTime('SI', PRIMER_RELAY.up.tms, i, PRIMER_RELAY.up.is), 12);
      expect(a.marginS!).toBeGreaterThan(0); expect(a.marginS!).toBeLessThan(lastM); lastM = a.marginS!;
    }
  });
  it('merit: economicDispatch itself; cheaper plants fill first; the price never falls as demand rises', () => {
    let lastL = -Infinity;
    for (const d of PRIMER_MERIT.demandMW) {
      const a = primerMerit(d), r = economicDispatch(PRIMER_MERIT.plants.map((p) => ({ a: p.a, b: p.b, c: p.c, pMin: p.pMin, pMax: p.pMax })), d);
      expect(a.ok).toBe(true); expect(a.lambda).toBe(r.lambda); expect(a.plants.map((p) => p.mw)).toEqual(r.p);
      expect(a.plants.reduce((x, p) => x + p.mw, 0)).toBeCloseTo(d, 3);
      for (let k = 1; k < a.plants.length; k++) if (a.plants[k]!.mw > 1e-6) expect(a.plants[k - 1]!.mw).toBeGreaterThan(0);
      expect(a.lambda).toBeGreaterThanOrEqual(lastL); lastL = a.lambda;
      // each plant's marginal cost at its output is b + 2c x mw; the marginal plant sits at the price lambda
      PRIMER_MERIT.plants.forEach((pl, i) => expect(a.plants[i]!.costPerMWh).toBeCloseTo(pl.b + 2 * pl.c * a.plants[i]!.mw, 9));
      for (const pl of a.plants) if (pl.marginal) expect(pl.costPerMWh).toBeCloseTo(a.lambda, 6);
    }
  });
  it("merit: not chapter 7's plants", () => {
    const ids = Object.keys(SC.l26.plants);
    for (const p of PRIMER_MERIT.plants) expect(ids).not.toContain(p.id);
  });
  it('the bridge query answers every demo and its stops', () => {
    const g = new Engine(GAME); g.act('newGame', [1, 'sandbox']);
    expect(g.q('primer', ['alternator', 1000, 6])).toEqual(primerAlternator(1000, 6));
    expect(g.q('primer', ['phasor', 35])).toEqual(primerPhasor(35));
    expect(g.q('primer', ['capbank', 3])).toEqual(primerCapbank(3));
    expect(g.q('primer', ['tap', 2])).toEqual(primerTap(2));
    expect(g.q('primer', ['inertia', 3])).toEqual(primerInertia(3));
    expect(g.q('primer', ['fault', 0.8])).toEqual(primerFault(0.8));
    expect(g.q('primer', ['relay', 900])).toEqual(primerRelay(900));
    expect(g.q('primer', ['merit', 600])).toEqual(primerMerit(600));
    const st = g.q('primer', ['stops']) as Record<string, Record<string, unknown>>;
    for (const k of ['alternator', 'phasor', 'capbank', 'tap', 'inertia', 'fault', 'relay', 'merit']) expect(st[k]).toBeTruthy();
    expect(JSON.parse(JSON.stringify(primerRelay(100)))).toEqual(primerRelay(100));   // below pick-up: null times survive the bridge
  });
});
