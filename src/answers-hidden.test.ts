// BUGS P02-P04 (educator review 11-30): the coach lines and briefs that come before the player commits must not hand over the answer.
// The hint ladder after a failed run (level.Lxx.try*) may still walk there step by step; these first lines may not.
import { describe, expect, it } from 'vitest';
import { en } from './locales/en';

const T = (k: string): string => { const s = en[k]; expect(s, k).toBeTypeOf('string'); return s!; };

describe('first-contact lines leave the answer to the player', () => {
  it('WO-04: the poles line and its why do not name the pole count', () => {
    for (const k of ['coach.L04.poles', 'coach.L04.poles.why']) { expect(T(k)).not.toMatch(/\b12\b/); expect(T(k)).not.toMatch(/8⅓/); }
  });
  it('WO-03: the voltage why does not name the converter voltage or the loss ratio', () => {
    const s = T('coach.L03.voltage.why');
    expect(s).not.toMatch(/380/); expect(s).not.toMatch(/\b64\b/); expect(s).not.toMatch(/eight times/);
  });
  it('WO-05: the brief does not say which volts tile and where the transformers go', () => {
    const s = T('level.L05.brief');
    expect(s).not.toMatch(/11 kV/); expect(s).not.toMatch(/transformer at each end/);
  });
  it('WO-06: the rating line does not name the rating to pick', () => {
    expect(T('coach.L06.rating')).not.toMatch(/800 kVA|above \d/);
  });
  it('WO-29: the insulator why does not do the creepage sum', () => {
    const s = T('coach.L29.insulators.why');
    expect(s).not.toMatch(/372|31 mm|12 kV|320 mm/);
  });
  it('WO-01: no exclamation marks in the story and the first coach line', () => {
    for (const k of ['level.L01.story1', 'level.L01.story2', 'coach.L01.hut', 'coach.L01.hut.why']) if (en[k]) expect(en[k]).not.toContain('!');
  });
});
