// Concept primers (owner 11-29): the live demonstrations a primer card shows before a job that introduces an idea. Read-only: every number a
// primer prints comes from here, and here only calls the engine's own solvers and tables (no new physics, no engine number changes).
// A demo is deliberately NOT the job's own setup (one lamp, not the job's homes; a smaller load on a longer loop), so it never shows a job's answer.
import { COPPER } from '../data/conductors';
import { cableLoopR } from '../sim/bench/mna';
import { solveL01, solveL03 } from '../sim/bench/scenarios';
import { HOME_V, HOME_W, SOURCE_V } from './bench';

/** "cable": one lamp at the end of a two-core copper cable from the island's source. The sliders' stops. */
export const PRIMER_CABLE = { lengthsM: [50, 100, 200, 300, 400, 600, 800], sizesMm2: COPPER.map((c) => c.areaMm2), homes: 1 } as const;
/** "volts": the same power sent down the same cable at several sending voltages (a load and loop unlike any job's). */
export const PRIMER_VOLTS = { voltsV: [SOURCE_V, 2 * SOURCE_V, 3 * SOURCE_V, 4 * SOURCE_V], loadW: 150, mm2: 16, loopKm: 3 } as const;

export interface PrimerCable { ok: boolean; lengthM: number; mm2: number; rOhm: number; vSourceV: number; vLampV: number; iA: number; lossW: number; lampW: number; lampRatedW: number; glow: number; reason?: string }
export interface PrimerVolts { ok: boolean; vSendV: number; loadW: number; mm2: number; loopKm: number; rOhm: number; iA: number; lossW: number; lossPct: number; vFarV: number; reason?: string }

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
  if (!r.ok) return { ok: false, iA: 0, lossW: 0, lossPct: 0, vFarV: 0, reason: r.error.key, ...base };
  return { ok: true, iA: r.iA, lossW: r.lossW, lossPct: r.lossPctExact, vFarV: r.vFar, ...base };
}

/** The primer query: primer("cable", lengthM, mm2) | primer("volts", vSendV) | primer("stops") (the sliders' stops). */
export function primerQuery(kind: unknown, a?: unknown, b?: unknown): unknown {
  switch (kind) {
    case 'cable': return primerCable(Number(a), Number(b));
    case 'volts': return primerVolts(Number(a));
    case 'stops': return { cable: { lengthsM: [...PRIMER_CABLE.lengthsM], sizesMm2: [...PRIMER_CABLE.sizesMm2] }, volts: { ...PRIMER_VOLTS, voltsV: [...PRIMER_VOLTS.voltsV] }, sourceV: SOURCE_V, homeW: HOME_W };
    default: return { ok: false, reason: 'primer.unknown' };
  }
}
