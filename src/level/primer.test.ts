// Concept primers: every number a primer demo prints is the engine's own (solveL01 / solveL03 on the catalogue's copper rows), the demo is
// never a job's own setup, and the physics the cards teach holds in those numbers (longer -> more R, lower V; thicker -> less R; higher
// voltage -> less current and less loss for the same power).
import { describe, expect, it } from 'vitest';
import { COPPER } from '../data/conductors';
import { cableLoopR } from '../sim/bench/mna';
import { solveL01, solveL03 } from '../sim/bench/scenarios';
import { HOME_W, L03_LOAD_W, SOURCE_V, HOMES, GEOM } from './bench';
import { PRIMER_CABLE, PRIMER_VOLTS, primerCable, primerQuery, primerVolts } from './primer';
import { Engine } from '@core/kit';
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
      expect(p.ok).toBe(true); expect(p.iA).toBeCloseTo(r.iA, 12); expect(p.lossW).toBeCloseTo(r.lossW, 12); expect(p.lossPct).toBeCloseTo(r.lossPctExact, 12); expect(p.vFarV).toBeCloseTo(r.vFar, 12);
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
