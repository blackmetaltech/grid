// 1128c C38: the HUD frequency dial shows only on jobs where frequency is part of the job (levelInfo.freqInPlay, from freqInPlay(spec)).
import { describe, expect, it } from 'vitest';
import { LEVEL_SPECS, specOf } from './index';
import { freqInPlay } from './spec';

// The decision per job, written out so a change to a level's data that flips one fails here and has to be argued.
const WITH_DIAL = ['P0', 'L19', 'L20', 'L21', 'L22', 'L28'];   // the prologue blackout, chapter 6 (WO-19..22), the finale's frequency-band star

describe('frequency dial per job', () => {
  it('is shown on exactly the frequency jobs', () => {
    const shown = LEVEL_SPECS.filter(freqInPlay).map((s) => s.id).sort();
    expect(shown).toEqual([...WITH_DIAL].sort());
  });
  it('is hidden on WO-24 (relay coordination) and shown on WO-19 (reserve and nadir)', () => {
    expect(freqInPlay(specOf('L24')!)).toBe(false);
    expect(freqInPlay(specOf('L19')!)).toBe(true);
  });
});
