# CRITIQUE 1.19: "Night Shift" (2026-11-30)

**What this release is:** every job in the 3D look (CC0 models, PBR ground, HDRI skies), a night palette, failure reports that frame what failed, new places (mill, PV farm, waterworks, dressed yards), one camera rule, 52 idea cards with live demos, coach lines that no longer give answers. The owner played the build and asked for the release.

## Gate
| Item | Result | Evidence |
|---|---|---|
| Types and unit tests | 1702 of 1702 (after the wiki was regenerated; it fails when stale) | `pnpm typecheck`, vitest with 2 workers |
| Godot flows | 40 flow and truth tests, the smoke and the text audit pass (text_flow 8938, minimum 8854) | `make flows` |
| Privacy scan | Fixed: local paths in two audit docs, a Blender script and scratch paths in docs. No emails, keys or phone ids. Commit authors are the noreply address. Not changed: the app id and the export company name carry the owner's public handle | git grep |
| Assets | Every model and texture is listed in docs/ASSETS.md with source and CC0 licence; fonts (OFL) added in this release; README and site credit them | docs/ASSETS.md |
| Screenshots | 2560x1440 on the RTX 4090, art director picked, 3 clips | docs/readme/new119 |

## What is not done (written down, not hidden)
- **Art:** mean 5.04 of 10 over 37 jobs, one at 7 (WO-23). Target is 7 for every job.
- **Render faults seen while shooting (art director):** a blown white hotspot on the cooling towers at night (WO-19, WO-20); a black disc beside the WO-19 plant; plant slabs lie over roads; the WO-33 conductors read as thick tubes; small figures float near roofs on the WO-23 report; a block of flats glows like a lantern at the mill; the solar farm is flat stripes.
- **UI:** the "Shift over" banner covers the clock's time; the Career colour legend is clipped; a QA hook that jumps a primer card to a late step logs a freed-node error (`_inert`), not seen with normal clicks.
- **Low tier:** WO-19 about 46 fps on the integrated GPU.
- **Not played by hand:** the finale and the Career in the new look. Gamepad and touch not re-checked on the cards or new places; no physical pad. Windows and macOS builds are produced, not played by a person. Sound has not been listened to.
- Open medium bugs in the ledger: D06 (a click on a wire far from the pegs), D11, D13, B18 (not reproduced).

## Owner-concerns audit (bible/05)
| | Concern | 1.19 |
|---|---|---|
| A | Game, not SaaS | Every job is a place. The Career is a district under glass panels; still dense. |
| B | Its own soul | Night shift on one island and one province. |
| C | Realism, proportion, texture | CC0 models and PBR. Some cloned houses, flat sky by day. |
| D | Readability, contrast | Idea cards use one colour per quantity. A few labels under 16 px at 1080p. |
| E | Every control works | Flows and the smoke pass. Pad and touch not re-played. |
| F | Scroll and input stability | Camera rule: one gesture, one effect (camera_flow). |
| G | Device classes | 4090 shots and play; iGPU low tier measured; phone not checked. |
| H | Impatient first-timer | Six cards before WO-01 is a lot; Skip works. |
| I | Logic integrity | Engine unchanged; demos use the engine's own solvers. |
| K | Fun, long-term play | Not re-scored this release. |
| L | Performance | WO-19 low tier 46 fps. |
| M | Sound | Unheard by any human. |
| O | Release hygiene | Privacy scan done; site, wiki, README, card updated. |

Farid Haddad, Release Engineer, GRID
