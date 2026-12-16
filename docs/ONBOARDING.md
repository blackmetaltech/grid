# Onboarding: what a new player is told, and when

Owner, first phone build of a sister game: "The game begins too abruptly ... we need to give context on what is going on and how to play, so the player can
build a model in their head, and only then can they play." GRID already had a work order before every job and an idea card before every new idea, but a new
save went straight to the prologue's work order: nothing said what the game is.

| When | What |
|---|---|
| **Take the night shift** on a save that has not seen it | **The introduction** (`ui/grid_onboard.gd`), six pages: what GRID is, a job from work order to shift report, what the hands do (tray, sites, tags, breaker), reading the screen (instruments, radio, pin, lit windows), moving the view (finger words on a touch screen, mouse words otherwise), where help is. Then the first job loads |
| Any time | **How to play** on the title, and in the pause menu (not on a landscape phone, whose pause card is full at four rows): the same pages |
| Every job | the work order (`ui/work_order.gd`), as before |
| A job with a new idea | its idea card first (`ui/primers`), as before |

Every page has Skip; Esc and Android's Back skip; a skipped card counts as seen (`GridSettings` "intro", in `user://grid.cfg`). No page is over 75 words.
The card stays inside the safe area (the shell's root, repaired by `ui/grid_safe.gd`), its keys are 48 dp and do not scroll, and nothing under it can be
touched. Off by itself in headless, smoke and capture runs; `GRID_ONBOARD=1` forces it on, `=0` off. The words are in `ui/grid_strings.gd` (`ONB_*`).

Tested by `scripts/touch-test.sh` (finger taps through every page at 2400x1080 and 1080x2400 with an imitated notch). **Not seen in the game** (the title and
the shell need `core/`) and not on a phone; the wording was written from the code and the design notes, and wants a read by someone who has played.
