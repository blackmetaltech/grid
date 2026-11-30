// Educator review 11-30 (primer pass 3): a technical word may not reach the player in a job's brief, story, lesson or coach lines before the
// concept card that teaches it has opened. The map below is the educator's term -> first card; the card -> job map is read from the Godot
// data (godot/ui/primers/primer_data.gd, JOBS) so there is one source; the play order is LEVEL_SPECS. A card opens before its job's work
// order, so a word is fine in the job its card belongs to and every job after it.
import { describe, expect, it } from 'vitest';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { en } from './locales/en';
import { LEVEL_SPECS } from './level';

/** term (a regular expression over the text, case-insensitive unless it says otherwise) -> the card that first teaches it. */
export const TERMS: [RegExp, string][] = [
  [/\bfrequency\b|\bhertz\b/i, 'ac'],
  [/\btransformers?\b/i, 'transformer'],
  [/\bper unit\b|\d\s?pu\b/i, 'per_unit'],
  [/\bclearance\b/i, 'sag_clearance'],
  [/\bcreepage\b/i, 'creepage'],
  [/\bcapacitors?\b/i, 'capacitor'],
  [/\bphasors?\b|\bphase angle\b|\blags?\b/i, 'phasor'],
  [/\breactive\b|\bpower factor\b|\bkvar\b|\bMvar\b/i, 'reactive_power'],
  [/\breactance\b|\bimpedance\b/i, 'reactance'],
  [/\bharmonics?\b|\bTHD\b/i, 'harmonic_resonance'],
  [/\bfaults?\b|\bshort circuits?\b/i, 'fault'],
  [/\bthree-phase\b|\bthree phases?\b/i, 'three_phases'],
  [/\bneutral\b/i, 'three_phase'],
  [/√3|\bsquare root of three\b|\bline voltage\b|\bphase voltage\b|\b(in|wired in|star or) (star|delta)\b|\bstar-delta\b/i, 'star_delta'],
  [/\bpower angle\b|\bload angle\b/i, 'power_angle'],
  [/\bexcitation\b/i, 'excitation_q'],
  [/\btap changers?\b|\btap steps?\b/i, 'tap_changer'],
  [/\bFerranti\b/i, 'ferranti'],
  [/\bN-1\b|\bN minus one\b/i, 'n_minus_one'],
  [/\bload flow\b|\bpower flow solver\b/i, 'load_flow'],
  [/\binertia\b|\bRoCoF\b/i, 'inertia_rocof'],
  [/\bdroop\b/i, 'droop_reserve'],
  [/\bfault level\b/i, 'fault_level'],
  [/\brelays?\b/i, 'cascade'],
  [/\bgrading\b/i, 'grading'],
  [/\bcritical clearing\b/i, 'critical_clearing'],
  [/\bmerit order\b|\blambda\b/i, 'merit_order'],
  [/\breclosers?\b/i, 'fuse_saving'],
  [/\bSAIDI\b|\bSAIFI\b/, 'reliability_indices'],
  [/\bfirm capacity\b/i, 'firm_capacity'],
  [/\bfeeders?\b/i, 'currents_add'],
  [/\bgovernors?\b/i, 'droop_reserve'],
  [/\bSTATCOMs?\b/, 'pv_nose'],
  [/\bactive power\b/i, 'reactive_power'],
  [/\bseries compensation\b/i, 'series_capacitor'],
  [/\bdirect[- ]on[- ]line\b/i, 'motor_start'],
  [/\binverters?\b/i, 'energy_vs_power'],
];

const PRIMER_SRC = readFileSync(join(__dirname, '..', 'godot', 'ui', 'primers', 'primer_data.gd'), 'utf8');
const ORDER = LEVEL_SPECS.map((l) => l.id);

/** card -> the first job that may use its words: the job it opens before (JOBS), or the job after the one it follows (AFTER). */
export function cardJobs(): Record<string, string> {
  const out: Record<string, string> = {};
  for (const [name, shift] of [['JOBS', 0], ['AFTER', 1]] as const) {
    const at = PRIMER_SRC.indexOf(`const ${name} := {`);
    const block = PRIMER_SRC.slice(at, PRIMER_SRC.indexOf('}', at));
    for (const m of block.matchAll(/"(\w+)": \[([^\]]*)\]/g)) for (const c of m[2]!.matchAll(/"(\w+)"/g)) out[c[1]!] = ORDER[ORDER.indexOf(m[1]!) + shift]!;
  }
  return out;
}

/** a card's own words: its title, steps and picture labels, from the Godot data. */
function cardText(card: string): string {
  const at = PRIMER_SRC.indexOf(`\t"${card}": {`);
  const end = PRIMER_SRC.indexOf('\n\t},', at);
  return PRIMER_SRC.slice(at, end);
}

/** the player-facing text of a job: its brief, title, place, story, lesson and hint lines, and its coach lines. */
const textsOf = (job: string): [string, string][] =>
  Object.entries(en).filter(([k, v]) => typeof v === 'string' && (k.startsWith(`level.${job}.`) || k.startsWith(`coach.${job}.`))) as [string, string][];

describe('technical words wait for their concept card', () => {
  const jobs = cardJobs();
  const order = ORDER;
  it('every term maps to a card that a job opens, and that card uses the word', () => {
    const missing: string[] = [];
    for (const [re, card] of TERMS) {
      expect(jobs[card], card).toBeTypeOf('string');
      if (!re.test(cardText(card))) missing.push(`${card} does not use ${re}`);
    }
    expect(missing).toEqual([]);
  });
  it('no brief, story, lesson or coach line uses a term before its card', () => {
    const bad: string[] = [];
    for (const [re, card] of TERMS) {
      const at = order.indexOf(jobs[card]!);
      for (const job of order.slice(0, Math.max(0, at))) {
        for (const [k, v] of textsOf(job)) if (re.test(v)) bad.push(`${k}: "${v.match(re)![0]}" before the ${card} card (${jobs[card]})`);
      }
    }
    expect(bad).toEqual([]);
  });
  it('no card uses a term before the card that teaches it', () => {
    const bad: string[] = [];
    for (const [card, job] of Object.entries(jobs)) {
      const steps = (cardText(card).match(/"steps": \[([\s\S]*?)\]/)?.[1] ?? '');
      for (const [re, teach] of TERMS) {
        if (teach === card) continue;
        if (order.indexOf(jobs[teach]!) > order.indexOf(job) && re.test(steps)) bad.push(`${card}: "${steps.match(re)![0]}" before the ${teach} card`);
      }
    }
    expect(bad).toEqual([]);
  });
});
