# R12-N2: one position for the hover outline and for a press, the one the crosshair shows (issue 2162)

Item N2 of the twelfth round, the user's own wish of 10 December 2026. Built in two parts in
ONE copy, `/home/analog/g12n2` (a linked worktree at the round's base `5482231da`); the code
before the round is `/home/analog/g11z` (read only; its binary was started on this copy's
suites and on a scratch workarea, nothing was written there). Probes, logs and pictures:
`/home/analog/gbs15/R12/N2/`. Nothing is committed. Issue number 2162 is used.

# Part 1 (builder's receipt)

Started 22:03:59 (MST, 2026-12-10, by `date`); 130 minutes; the driver's HOLD stood from
22:19:07 to 23:39:38 and its minutes are not counted (`## About my own runs`).

**C functions added** (all in `src/callback.c`, declared in `src/xschem.h`):
`action_follows_crosshair()`, `action_pos()`, `action_pos_of()`.
**C functions changed** (all in `src/callback.c`): `draw_hover()`, `draw_flylines()`,
`handle_button_press()`, `handle_button_release()`, `handle_motion_notify()`, `callback()`
(three locals and one block at its end).
**No Tcl proc changed.** New suite `tests/headless/test_action_pos_2162.tcl`, registered in
`hcases` and `dcases` of `tests/run_regression.tcl` before `test_no_untitled_litter`.
Papers: `doc/claude/issues/2162-*.md` (new), one paragraph each in
`doc/claude/specs/pin_selection.md` (4.1) and
`doc/claude/code_analysis/hover_highlight_decision.md` (section 1).

## What the user saw, and why (measured FIRST, on the code before the round, in their form)

The start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
on a scratch copy of the workarea, a copy of their settings, 1366x768 under openbox
(`start.sh`, `repro.tcl`; log `logs/before_1366.txt`). Their settings as the product reads
them: `draw_crosshair=1 crosshair_size=2 use_cursor_for_selection=1 cadence_compat=1
snap_cursor=1 persistent_command=1 en_pin_select=1 hover_highlight=1 cadsnap=10`.

The probe puts the pointer on every third pixel of the canvas (135248 places) and reads, at
each, what the hover outline is on (`xschem hover`) and what the press would take (the
object under the crosshair, `xschem object_at` at `mousex_snap, mousey_snap`). Then it does
the user's own steps with real pointer warps at places of each class: a press, a drag of
45 by 35 pixels, a release.

| | Before (`/home/analog/g11z`) | After part 1 |
|---|---|---|
| the outline and the press agree | 130080 places | 135248 places |
| A: the outline shows NOTHING, the press takes an object | 3223 | 0 |
| B: the outline shows an object, the press takes NOTHING | 1371 | 0 |
| C: the outline shows one object, the press takes ANOTHER | 574 | 0 |
| class A, press and drag | 6 of 6 became A MOVE (block `x1` from outside its box at (354,435), (465,435), (576,435); two texts) | at the same places the outline is on `x1` (or the text) before the press, and the drag moves it |
| class C, press and drag | 6 of 6 began A WIRE from a pin under the arrow | the same places: the outline is on the object under the crosshair; a wire is begun where the crosshair is within the pick distance of the pin |

**The cause, by function, and where the card's reading of the code was not what the code
does.** The brief says most press sites test the raw pointer, "among them the ones that
decide between a selection rectangle and a connected move". Measured: with the user's
settings the button-1 press of `handle_button_press()` already took its object at the
crosshair (the inline condition `draw_xhair && (use_cursor_for_sel || crosshair_size ==
0)`), and that object decides rectangle or move. What read the raw pointer was the hover
outline (`draw_hover()`) and the pin test of the same press (`find_closest_pin()` at
`xctx->mousex, xctx->mousey`). So the user saw an outline on nothing, pressed and dragged
for a rectangle, and the press took the object under the crosshair (within 12 pixels times
the display scaling of it) and moved it with its wires. The tool was loyal to the crosshair
in the press and NOT in what it showed; the cure is the one the user asked for all the
same: one position.

## What is built

- `action_follows_crosshair()`: 1 when `draw_crosshair` is on and (`use_cursor_for_selection`
  is set or `crosshair_size` is 0), never on a `no_snap` canvas. Read from the Tcl
  variables at call time. It is the press site's old inline condition, word for word, plus
  the `no_snap` test (on such a canvas the two `_snap` fields are copies of the raw pointer,
  so the answer is the same position either way).
- `action_pos(&x, &y)`: `xctx->mousex_snap, xctx->mousey_snap` when it follows the
  crosshair, else `xctx->mousex, xctx->mousey`.
- `action_pos_of(rawx, rawy, &x, &y)`: the same for an earlier raw pointer position in
  sheet coordinates (snapped with `tclgetcadsnap()` when it follows the crosshair).
- `draw_hover()`: the outline's object is `find_closest_obj()` at `action_pos()`.
- `draw_flylines()`: the picked object, the hub point of the same-net slide
  (`flyline_hub_point()`) and the origin given to `flyline_compute()` are at `action_pos()`.
- `handle_button_press()`, the button-1 select block only: the object pick asks
  `action_pos()` (the inline condition is gone, the local `use_cursor_for_sel` with it); the
  two pin tests (`find_closest_pin()`: the plain press that begins a wire from a pin or
  selects it, the Shift press that adds a pin) ask the same place; the place handed to
  `select_object()` with the picked object is the same place.
- `handle_button_release()`: the two `select_object(..., NULL)` calls that select "what is
  under the cursor" again (after a plain click's move was given up with a stub wire made;
  the Ctrl click on a launcher) ask `action_pos()`.
- `handle_motion_notify()`: the start of a Shift drag, which takes the object of the press
  off the selection, looks at `action_pos_of()` the press point.
- `callback()`: it notes the view (`zoom`, `xorigin`, `yorigin`) it found; after the event's
  handler, when the event was a key press, a button press or a button release, nothing is in
  hand (`ui_state` holds at most a selection or a net highlight mode), this window is still
  the event's, a crosshair is drawn, and the view or the snap is no longer what the event
  found, it computes the pointer's place again from the event's pixel in the NEW view with
  the NEW snap and draws the hover outline, the fly-lines and the crosshair there. Before,
  `draw()` ended with the crosshair at the old sheet place, which the new view shows
  somewhere else, and it stood there until the next motion (`## The position is the one the
  crosshair draws`). Card Confirm N2-3.

NOT changed, on purpose: `select_rect()` (the rectangle's corners stay the raw pointer's:
that is what still takes an object between snap points); `move.c`, the fluid passes,
`select.c` (no wiring code is touched; no row of a wiring suite turned).

## The rows, and how each was seen red

`tests/headless/test_action_pos_2162.tcl`. Red was seen by running THIS suite on the binary
of the code before the round (`XSCHEM=/home/analog/g11z/src/xschem
tests/headless/run_suites.sh ...` from this copy: the binary reads its own `src`), on the
three arms: `--nogui` 7 FAILED (16 passed), the display 16 FAILED (19 passed), `--logdir`
the same 16 (20 passed); logs `logs/fam_endold_*.log` (earlier runs, before rows G9, G10
and K5 were written: `logs/fam_red_*.log`, `logs/fam_g9old_*.log`). On this copy's binary:
23, 35 and 36 checks, all green (`logs/fam_end_*.log`).

| rows | what they say | on the code before |
|---|---|---|
| H1, H2, H3, H6, H7 (display) | the outline is on the object under the crosshair, not the arrow; H7 over the whole fixture, every place | RED |
| F1 (display) | the fly-line star is of the net under the crosshair | RED |
| G1b, G2b (display) | what is outlined before the press is what the press and drag take (a move; a rectangle) | RED |
| G3 | pin selection on, the crosshair on nothing, the arrow on a pin: the press begins no wire | RED |
| G5, G6 | Shift, a press and a drag: the object taken off again is the crosshair's | RED |
| G9 | Ctrl and a click with the crosshair on a wire that carries a command (a launcher), the arrow beside it: the release finds the wire again and the command runs once | RED (ran 0 times) |
| G10 | WITHOUT the crosshair the same click beside the wire runs nothing, one on the wire runs it once | control |
| K1, K4, K3 | after the key `f` or a key that halves the snap the crosshair's place is the pointer's snap point at once; a click with no motion in between takes what the crosshair is on | RED |
| K5 (display) | the pointer and the crosshair on a wire, then the key `f`: the hover outline is on what lies at the pointer's snap point in the new view | RED (the outline stayed on the wire) |
| P1 to P4 | the fixture is as the rows read it | control |
| H4, H5, F2, G4, G4b, G7, L3, K2 | WITHOUT a crosshair that stands for the pointer everything reads the raw pointer, as before | control (green before and after) |
| G1, G1c, G2 | the press and drag at the crosshair (a move, undo; a rectangle): the object pick was at the crosshair already | control |
| G8 | a click on a resistor whose pin is on another's pin leaves it selected and no stub wire | control |
| L1, L2 | the limit: a click with the arrow ON a small box between snap points takes nothing; a rectangle takes it | control |
| R1 (`--logdir`) | the click's line in the session log, run again, selects the same wire | control |

Two things I believed and the rows corrected. G8 was written for the release's second
`select_object()` (a plain click whose move is given up after a stub wire): measured on both
binaries (`kiss.tcl`, `kiss_old.tcl`), since issue 1976 the selection is not lost there and
the branch `if(xctx->lastsel == 0)` is not reached, so G8 is a control and **that changed
line of `handle_button_release()` has no row that was red** (`## Gaps I know of`); the other
one, the Ctrl click on a launcher, has row G9. R1 was
written as a cure of the session log; it is green on the old binary, because
`log_action_stash_select_at()` snaps the place it writes: with a crosshair the click's line
was right before too. The claim is out of the papers.

## What was run

Every start was one line behind the guard, `nice -n 15 ionice -c 3`, on a private Xvfb
(`AUDIT_DISPLAY=private`, `DISPLAY` unset), one suite at a time (`fam.sh`, `lists.sh`). The
lists: MINE (the new suite), FAM (6: hover, fly-lines, snap keys, the undo snapshot), FENCE
(7), GREPD (19 found by grep in `tests/` for the functions changed), PICK (24 more whose
name says pick, hover, flyline or select), CROSS (16 that run with the crosshair ON: they
source `src/cadence_style_rc` or set `draw_crosshair 1`).

| list, arm | verdicts | PASS | not PASS |
|---|---|---|---|
| MINE, `--nogui` / display / `--logdir` | 1 / 1 / 1 | 23 / 35 / 36 checks | none; `skip:` lines on `--nogui` (H, F, G1b, G2b, K5: no outline without a display; R1) and one on the display (R1: no session log) |
| FAM + FENCE, `--nogui` | 13 | 9 | NORESULT `test_hover_highlight` (in `dcases` only), `test_hover_selection_repair` (unregistered; the same on the binary before); SKIP (no X) `test_flylines_render`, `test_snap_bindkeys` |
| FAM + FENCE, display | 13 | 12 | FAIL `test_snap_bindkeys` (unregistered; its rows need the session log; the same rows on the binary before) |
| FAM + FENCE, `--logdir` | 13 | 13 | none |
| GREPD, `--nogui` | 19 | 11 | 5 SKIP (no X), 3 NORESULT (`test_cadence_drag`, `test_wire_complete_with_selection`, `test_wire_vertex_grab`: unregistered, they end with no result line without a display) |
| GREPD, display | 19 | 15 | FAIL `test_cadence_drag` (2 rows), `test_wire_vertex_grab` (1 row), `test_rdw_window_1245` (row HT5): all three unregistered, the SAME rows fail on the binary before; TIMEOUT `test_shape_draw_gate` (in `hcases` only: on a display it waits in the `Enter text` dialog, `doc/claude/TEST_LESSONS.md`, issue 2045; PASS 422 checks on `--nogui`) |
| CROSS, `--nogui` | 16 | 8 | 4 SKIP (no X), 3 NORESULT (`test_cadence_descend_newwin_ro`, `test_launch_context`, `test_annot_declutter_1244`), FAIL `test_op_param_store_1245` (row PK1 reads the machine's PDK variable; unregistered; the same on the binary before) |
| CROSS, display | 16 | 14 | NORESULT `test_cadence_descend_newwin_ro` and FAIL `test_op_param_store_1245` (PK1): both unregistered, both the same on the binary before |
| PICK, `--nogui` | 24 | 17 | 6 SKIP (no X), NORESULT `test_select_at` |
| PICK, display | 24 | 22 | FAIL `test_select_at` (5 rows, all need the session log: PASS on `--logdir`, and the same 5 on the binary before), FAIL `test_calc_selector_names` (row PK11 says `winfo` is absent: the suite is in `hcases` only; PASS on `--nogui`) |
| `test_select_at`, `test_select_log_1620`, `--logdir` | 2 | 2 | none |
| `tests/pin_gestures.tcl` (display, through `gated_xschem.sh`) | | 9 ok, 0 FAIL | |
| `tests/pin_select.tcl` (`--nogui`) | | 24 ok, 0 FAIL | |
| `tests/headless/test_flylines.sh` | | `RESULT: ALL PASS` | |
| `tclsh tests/headless/issue_stamp.tcl` | | `ISSUE-STAMP: ok (0 problems)` | |

**Every red was run again on the binary before the round on the same arm**
(`XSCHEM=/home/analog/g11z/src/xschem`, `logs/fam_old_*.log`): the set of failed rows on
the display is the same on both binaries, row for row (18 rows; `test_calc_selector_names`
PK11 was not run again: it is that suite's own fixture row on an arm it is not registered
for). **No suite registered in `tests/run_regression.tcl` fails on an arm it is registered
for.** The wiring and drag suites of these lists that can run (`test_fluid_editing`,
`test_connected_drag_keeps_selection_0113`, `test_wire_complete_with_selection`,
`test_dblclick_connected_grow`, `test_drag_keeps_selection`, `test_fluid_capture_1817`,
`test_perform_action_wire_cut`, `test_drag_abort_backup_1716`) pass on the display; the
two with red rows there (`test_cadence_drag`, `test_wire_vertex_grab`) have the same red
rows before the round, and neither sets a crosshair. **No row of a wiring suite turned.**

After the last edit of the suite (rows G9, G10) the fences were run again:
`test_registered_banner_1626`, `test_no_untitled_litter`, `test_home_isolation`,
`test_issue_stamp` on `--nogui` and the first two on the display: all PASS
(`logs/fam_end_*.log`); `git status --short` still shows the eight lines of `## Files
changed`, and no `untitled~.sch` or other litter is in the copy.

NOT run: the whole regression (the driver's); `test_wave_viewer`; the suites of these lists
on the user's own X server.

## A user WITHOUT the crosshair sees no change: the proof

By construction. `action_follows_crosshair()` answers 0 unless `draw_crosshair` is on AND
(`use_cursor_for_selection` is set OR the crosshair is the full-size one). With 0,
`action_pos()` hands back `xctx->mousex, xctx->mousey` and `action_pos_of()` hands back its
arguments: every changed call then gets the very numbers the line it replaces got (the
minus lines of `git diff src/callback.c`). The block at the end of `callback()` asks
`tclgetboolvar("draw_crosshair")` and does nothing without it. `draw_crosshair` is 0 by
default, so every suite that does not set it runs the old path on every line.

By rows of the new suite, green on both binaries: H4 and H5 (the outline), F2 (the star),
G4 and G4b (the pin), G7 (the Shift drag), G10 (the launcher), L3 (the small box), K2 (the
key `f` refreshes nothing).

By the existing suites, none of which is edited (`git status --short`: the one new suite
file, one line in each list): everything in `## What was run` that can run on its arm
passes, and every red there fails the same rows on the binary before the round. The lists
were chosen to be the ones a mistake here would turn: the hover and fly-line suites, every
suite the changed functions' names are found in, the pick and select suites, the two pin
tests, and the 16 suites that DO set a crosshair.

## The position is the one the crosshair draws (the brief's "stale snap")

The brief asks: are `mousex_snap, mousey_snap` right at every event that reads them? Read
in `callback()`: both fields (and the raw pair) are computed from the event's own pixel at
EVERY event before its handler runs, so a press, a release, a key never read a place older
than themselves. What CAN be old is the crosshair that is drawn: `draw()` ends with
`draw_crosshair()` at the field, a sheet place, and a key that changes the view redraws the
sheet under it, so the crosshair is drawn at the old sheet place in the new view.

Measured in the user's form at 1366x768 with real pointer warps and real keys (the key
events carry the pointer's place), a picture of the screen read for the crosshair's own
colour in the 9x9 pixels around the pointer's snap point (`stale.tcl`, `lib.tcl` proc
`marks`; logs `logs/stale_before_1366.txt`, `logs/stale_after_1366.txt`):

| the pointer at rest, then | Before: a crosshair at the pointer's snap point? | After |
|---|---|---|
| Shift+Z twice (zoom in about the pointer) | yes | yes |
| the key `f` from a zoomed view | NO (0 pixels) | yes |
| the key Right (the sheet pans) | NO (0 pixels) | yes |
| the key Up | NO (0 pixels); the hover outline stays on the text that was there | yes; no outline |
| Alt+Down (the snap is halved) | in part (10 pixels of 15) | yes |
| Alt+Up (the snap is doubled) | NO (8 pixels: the old square's edge) | yes |
| a wheel notch (the sheet pans) | yes; but the hover outline is on the OLD object or on none while the crosshair is on a text | yes; the outline is on what the crosshair is on |
| Ctrl + wheel, Shift + wheel | yes | yes |

So before the round, after `f`, an arrow key or a snap key the crosshair stood where the
pointer was not, and a click with no motion in between acted at the pointer's snap point
(the click's own event computes it), not where the crosshair was drawn. That is a second
way for "the position the crosshair shows" and "the position of the action" to differ, so
it is repaired here, narrowly: the block at the end of `callback()` (`## What is built`).
Rows K1, K4, K3 and K5 (red before), K2 (without a crosshair nothing is refreshed, as
before).

NOT repaired, measured or read: a view change with a wire, a move or a rectangle in hand
(the rubber band's own drawing owns the crosshair there; not tried); a view change made
outside `callback()` (a menu entry, a toolbar button, a typed command: the pointer is then
not at rest on the sheet); the last step of a drag that pans the sheet (the crosshair
trails by that step until the next motion; read, not measured).

## The limit, measured

A click at a crosshair takes what lies within the pick distance (12 pixels times the
display's scaling: 16.7 pixels on the screen measured) of a SNAP POINT. What only a pointer
between snap points reaches, no click at a crosshair takes. Measured in the user's form at
1366x768 on their bench `tb_bandgap` and its block `bandgap` (`limit.tcl`, log
`logs/limit_after_1366.txt`): for each snap and zoom, the set of objects and pins some raw
pointer place takes (a lattice finer than the pick distance) less the set some snap point
takes.

| sheet, view | snap 10 (the default AND the user's: neither `src/cadence_style_rc` nor their xschemrc sets `cadsnap`) | snap 5 (one Alt+Down) | snap 20 (one Alt+Up) |
|---|---|---|---|
| bench (44 objects, 29 pins), as the start line shows it (a snap step of 10 is 10 pixels) | none | none | none |
| bench, 2 times closer | none | none | 4 objects (wires), 12 pins |
| bench, 4 and 8 times closer | none | none | 5 objects, 12 pins |
| block (164 objects, 117 pins), as it opens (a snap step of 10 is 6 pixels) | none | none | 2 objects (instances), 0 pins |
| block, 2 times closer | none | none | 2 objects, 0 pins |
| block, 4 times closer | none | none | 26 objects, 75 pins |
| block, 8 times closer | none | none | 28 objects, 75 pins |

So at the snap the user works with nothing on these two sheets is out of a click's reach at
any zoom tried: they are drawn on that grid. After one Alt+Up the pins and wires on the odd
tens are out of reach once the view is close enough that half a snap step is wider than the
pick distance. For OBJECTS this limit is older than the round (the press read the crosshair
before); for PINS it is new (card Confirm N2-2). A selection rectangle still takes such an
object (row L2); a finer snap or a wider view brings it back under a click. The suite holds
the limit as rows L1 (a small box between snap points: the click with the arrow ON it takes
nothing), L2, L3.

## Time

At the user's size (the bench `tb_bandgap` as their start line shows it, 1366x768, their
settings; `look.tcl`, 3000 pairs of pointer motions through `xschem callback`, each a full
`handle_motion_notify()` with the hover test and the crosshair's redraw):

| one pointer motion | Before (`g11z`) | After, three runs |
|---|---|---|
| over empty sheet | 546 microseconds | 614, 642, 669 |
| inside the block `x1` | 538 microseconds | 509, 540, 573 |

The helper adds three reads of Tcl variables per ask (`draw_crosshair`,
`use_cursor_for_selection`, `crosshair_size`); `draw_hover()` asks once per motion, the
fly-lines once when they are on. The runs were taken at `nice 15` beside other sessions'
work and differ among themselves by more than the two columns differ, so the honest
sentence is: no cost of the helper is seen above the noise of these runs (about 0.1 ms on
0.55 ms); it is NOT shown to be zero. A motion costs about half a millisecond either way.
Memory: nothing is allocated by the change. The block at the end of `callback()` costs one
comparison of three doubles per key or button event, and the redraw of the outline and the
crosshair only when the view or the snap changed.

## Files changed (`git status --short`)

```
 M doc/claude/code_analysis/hover_highlight_decision.md
 M doc/claude/specs/pin_selection.md
 M src/callback.c
 M src/xschem.h
 M tests/run_regression.tcl
?? doc/claude/issues/2162-the-hover-outline-and-a-press-use-one-position-the-one-the-crosshair-shows.md
?? doc/claude/left_1915_batch/receipts/R12-N2-fix.md
?? tests/headless/test_action_pos_2162.tcl
```
`git diff --stat`: `src/callback.c` 149 lines, `src/xschem.h` 5, `tests/run_regression.tcl`
2, the two papers 13. `doc/claude/issues/NUMBERING.md` is not edited (2162 is the driver's
reservation). No tip-of-the-day question (part 2's).

## Join

For item K (`/home/analog/g12k`: the wheel code of `src/callback.c`, `waves_callback()`,
`waves_put_x()`) and for part 2 of this item.

- **None of K's functions is touched**: not `handle_mouse_wheel()`, not `waves_callback()`,
  not `waves_put_x()`. One thing of mine RUNS after K's wheel code: the new block at the end
  of `callback()` (after `switch(event)`, before `window_mark_lower(marked)`) also sees a
  wheel step, which arrives as a button press. A wheel zoom is about the pointer, so the
  pointer's sheet place is the same before and after and the block only draws the hover
  outline, the fly-lines and the crosshair again; a wheel notch that PANS the sheet moves the
  place, and there the block is seen: before the round the hover outline stayed on the old
  object after such a notch until the pointer moved (`logs/stale_before_1366.txt`, the
  lines `wheel up one notch` and `wheel down one notch`), now it is on what the crosshair is
  on. A row of K's that reads `xschem hover` right after a wheel notch with a crosshair
  drawn meets this; if K's wheel code changes what a step
  does to the view, the block follows it (it reads `xctx->zoom`, `xorigin`, `yorigin` and
  the snap, nothing else). It does nothing on a `no_snap` canvas (the Waveform Viewer's),
  without a crosshair, or with something in hand. `callback()` gained three locals,
  `found_zoom`, `found_xo`, `found_yo`, set right after the `_snap` fields are computed. `handle_button_press()` calls `handle_mouse_wheel()` in its `else if`
  chain ABOVE the button-1 block; my lines are all inside the block that begins `if(!excl
  && !(xctx->ui_state & STARTSELECT) && ...` under `/* Button1Press to select objects.`.
- The helper: `int action_follows_crosshair(void)`, `void action_pos(double *x, double *y)`,
  `void action_pos_of(double rawx, double rawy, double *x, double *y)`, defined in
  `src/callback.c` right above the comment of `draw_hover()`, declared in `src/xschem.h`
  right above `extern void draw_hover(int force);`. Contract: the comment over them. The
  ONE call a port needs is `action_pos()`.
- Lines of this copy's `src/callback.c` after part 1 (measured on the working file over
  `5482231da`; re-grep by function name): the helper's comment and its three functions 4901
to 4954 (`action_follows_crosshair()` at 4926, `action_pos()` at 4933, `action_pos_of()` at
4944; `draw_hover()` then begins at 4969, `draw_flylines()` at 5144, `handle_mouse_wheel()`
at 7737, `handle_motion_notify()` at 7965, `handle_button_press()` at 10046,
`handle_button_release()` at 10502, `callback()` at 11235 with its new block at 11514); `draw_hover()` its
  `find_closest_obj` call; `draw_flylines()` its declaration line, its `find_closest_obj`
  call, its `flyline_hub_point` and `flyline_compute` calls; `handle_motion_notify()` the
  `if(!xctx->already_selected)` block of the Shift band; `handle_button_press()` the
  declaration of `ax, ay`, the object pick, the two `find_closest_pin` calls, the
  `select_object(ax, ay, SELECTED, 0, &sel)` call, and the removed first line
  `int use_cursor_for_sel`; `handle_button_release()` the two `select_object(..., NULL)`
  calls.
- The parameters `draw_xhair` and `crosshair_size` of `handle_button_press()` are no longer
  read in it; they are left in the signature so that K's and part 2's diffs of the call in
  `callback()` do not meet mine.
- `tests/run_regression.tcl`: one line in each list, before `test_no_untitled_litter`.

### What part 2 starts from: every site that does NOT ask `action_pos()` yet

`src/callback.c`, by function:
- `net_hilight_mode_click()`: `find_closest_obj` and `select_object` at the raw pointer.
  **After part 1 alone this is worse than before for a crosshair user**: the hover outline
  that tells which net the click will take is now at the crosshair, the click still at the
  arrow. The same holds for every key below. Part 2's first sites.
- `deselect_mode_click()`: `find_closest_pin` at the raw pointer, and its object pick;
  `unselect_at_mouse_pos()` (Alt click): `select_object(raw, 0)`.
- `check_menu_start_commands()`: `find_closest_instance` (the Descend pick) and three
  `select_object` (the pick-ups of a command begun from a menu or a key) at the raw pointer.
- `handle_button_press()`: Ctrl and Shift with the right button (`select_object` raw); the
  Shift click while a property dialog is up (`semaphore >= 2`); `xctx->mx_double_save =
  xctx->mousex` (the rectangle's first corner: stays raw).
- `handle_button_release()`: the Cadence-profile release that keeps only the clicked object
  (`find_closest_obj` at `mousex_snap, mousey_snap` whether or not a crosshair is drawn; its
  `select_object(xctx->mousex, xctx->mousey, ..., &sel)` is given the object). Card Open N2-4.
- `handle_double_click()`: `select_object(raw, ..., 1, ...)`.
- `handle_key_press()`: every key that acts on the object under the cursor (it calls into
  the functions below).
- `act_select_same_net()`, `act_select_same_net_add()`: `select_same_net_by_name(raw)`.
- The handle tests of the object the press took: `edit_line_point()`, `edit_wire_point()`,
  `edit_rect_point()`, `edit_arc_point()`, `edit_polygon_point()` (`POINTINSIDE(xctx->mousex,
  xctx->mousey, ...)`), reached from `try_grab_shape_point()` and
  `grab_free_wire_vertex()`. Card Open N2-5 says what each choice does.
- `grab_free_wire_vertex()`: `select_object(xctx->mousex, xctx->mousey, SELECTED, 0, sel)`:
  the object is given, so the place only reaches the session log (which snaps it itself,
  `log_action_stash_select_at()`).
- `draw_crosshair()`: while Shift moves the crosshair to the nearest pin (`snap_cursor 0`)
  `action_pos()` still answers the snapped pointer; `snapped_wire()` and
  `end_place_move_copy_zoom()` ask `find_closest_net_or_symbol_pin()` at the raw pointer
  (the diamond's aid, not this position by the ruling).
- `context_menu_action(xctx->mousex_snap, xctx->mousey_snap)` in
  `handle_button_release()`: the snapped pointer always.
Other files: `launcher()` (`src/actions.c`: `select_object(mx, my, 0, 0, NULL)` at the raw
pointer), `edit_property()` (`src/editprop.c`: `select_object(xctx->mousex, xctx->mousey,
...)` while the form takes a new selection), `src/findnet.c` (a polygon point test at the
raw pointer), `src/scheduler.c` (`closest_object`: `find_closest_obj(xctx->mousex,
xctx->mousey, 0)`, a hand reaches it only by typing; `select_at`, `object_at`, `pin_at`,
`flylines at`: typed coordinates, no pointer).

## The states beside the item, and what each did

| state | what it did |
|---|---|
| no crosshair (`draw_crosshair 0`, the default) | tried: rows H4, F2, G4, G7, L3, K2 and every suite of `## What was run`: the raw pointer everywhere, as before |
| the small crosshair with `use_cursor_for_selection 0` | tried (row H5): the outline follows the raw pointer, as before; after a key that changes the view the crosshair and the outline come to the pointer at once (read; the row K1 runs with `use_cursor_for_selection 1`), no action's place changes |
| the full-size crosshair (`crosshair_size 0`) | tried (row H6): it stands for the pointer, the outline is at it |
| the user's settings on their bench, 1366x768 and 1920x1080 | tried (`repro.tcl`, `look.tcl`, `stale.tcl`, `limit.tcl`) |
| `--nogui` | tried (the suite's first arm): no hover outline and no fly-lines exist there, their rows print `skip:`; the press rows run |
| the session log on (`--logdir`) | tried: row R1, the click's line selects the same object again |
| the snap halved or doubled (Alt+Down, Alt+Up) | tried: row K3, `stale.tcl`, `limit.tcl` |
| a wire in hand, then the key `f` with no motion | tried on a private display (`states.tcl`; `logs/states_after.txt` and `logs/states_before.txt` hold the same lines): the wire stays in hand, the block at the end of `callback()` steps aside, Escape drops the wire, no wire is added |
| a move begun from a command and waiting for its first click, then the key `f` | tried (the same probe): the same lines on both binaries; Escape leaves the wire where it was |
| a move, a copy or a rectangle in MID DRAG, then a key | NOT tried by a probe of mine: the press sites that end those are not changed; the existing wiring and drag suites ran (`## What was run`) |
| the Waveform Viewer and every `no_snap` canvas | read, NOT tried by hand: `action_follows_crosshair()` answers 0 there and the block at the end of `callback()` is skipped; `test_wave_snap` and `test_wave_subwindows` ran |
| two windows or two tabs | NOT tried by hand; the block at the end of `callback()` runs only while the window is still the event's (`xctx == marked`); `test_close_other_window_1720` and `test_cadence_descend_newwin_ro` ran |
| a sheet opened read-only | NOT tried |
| Shift moving the crosshair to the nearest pin (`snap_cursor 0`) | NOT tried: part 2's (the position is still the snapped pointer) |
| a press while a property form is up (`semaphore >= 2`) | NOT tried: that Shift click is not changed (part 2's list) |

## What changed that nobody asked for (against the code before the round)

With a crosshair that stands for the pointer:
1. The fly-line star's origin slides under the crosshair, in snap steps, not under the
   arrow (follows from the fly-lines asking the one position).
2. A press looks for a PIN under the crosshair (card Confirm N2-2).
3. After a key or a wheel step that changed the view or the snap, with nothing in hand, the
   crosshair, the hover outline and the fly-lines come to the pointer at once (card Confirm
   N2-3). This also holds for the small crosshair with `use_cursor_for_selection 0`, which
   does not stand for the pointer: there the crosshair and the hover outline (at the raw
   pointer) are brought up to date, and no action's place changes.
4. Until part 2 is in: in the net highlight pick modes and for the keys that act on the
   object under the cursor, the outline is at the crosshair and the action at the arrow
   (before part 1 both were at the arrow).
With no crosshair drawn (`draw_crosshair 0`, the default): nothing (the proof above). With
a crosshair drawn that does not stand for the pointer: only the second sentence of point 3.
(That second sentence was TAKEN BACK by the repair pass, ruling R2: the block now asks
`action_follows_crosshair()`, so such a session is as before the round; see `## Repair
pass`.)

## Decisions that are the user's

See `## Cards`: Confirm N2-2 and Confirm N2-3 (built, the user's to confirm), Open N2-4 and
Open N2-5 (not built).

## Gaps I know of

1. **One changed line of `handle_button_release()` has no row that was red**: the plain
   click's re-select sits in a branch issue 1976 made unreachable in what I could stage
   (`kiss.tcl`). It asks `action_pos()` by reading only; row G8 is a control. (The other
   changed line there, the Ctrl click on a launcher, has row G9.)
2. **`handle_motion_notify()`'s Shift drag**: rows G5 and G6 were red; G6 only with
   `intuitive_interface 0`, G5 with the default.
3. **The handles** (`edit_wire_point()` and its four sisters) still read the arrow: with the
   crosshair on a free wire end a press grabs the end or begins a new wire by where the
   arrow is in the grid cell (`handle.tcl`; card Open N2-5; part 2's site).
4. **Until part 2 is in, a crosshair user's pick modes and keys read the arrow while the
   outline is at the crosshair** (finding F1).
5. `doc/claude/WIRING.md` and `doc/claude/TEST_LESSONS.md` were read in the parts on the
   press, the kiss and the rows that pass for the wrong reason, not whole.
6. The states marked NOT tried in the table above.
7. The look card's steps were tried off screen at both sizes with pointer warps; what only
   the user's own screen shows (the arrow and the crosshair together, on their X server) is
   the look itself.
8. The motion's cost is measured to the noise of this machine tonight, not below it.

## Findings

### F1 (high; of part 1 alone): the pick modes and the keys read the arrow while the outline is at the crosshair

For a crosshair user, after part 1 and before part 2: the net highlight and deselect pick
modes (`net_hilight_mode_click()`, `deselect_mode_click()`), the Alt click
(`unselect_at_mouse_pos()`), Ctrl and Shift with the right button, the double click
(`handle_double_click()`), the pick-ups of a command begun from a menu or a key
(`check_menu_start_commands()`) and the keys that act on the object under the cursor still
read the arrow; the outline that announces them is now at the crosshair. Before part 1
both were at the arrow. Not staged (the sites are part 2's, listed in `## Join`); read in
the code. Part 1 is a stage, not a thing to land alone.

### F2 (medium; older, repaired narrowly): after a key that changes the view or the snap the crosshair stood where the pointer was not

`## The position is the one the crosshair draws`. Repaired for the case with nothing in
hand; card Confirm N2-3. The rest (something in hand; a view change from a menu; the last
step of a pan drag) is as it was.

### F3 (medium; the brief's premise): the press already took its OBJECT at the crosshair

`## What the user saw, and why`, last paragraph. What read the arrow with the user's
settings: the hover outline, the fly-lines, the pin test of the press. The object pick's
inline condition in `handle_button_press()` was the same test the helper makes now. So the
user's "I end up moving-connected some object" was a press that did what the crosshair
said under an outline that said nothing; measured, 3223 such places of 135248 on their
bench at 1366x768.

### F4 (medium; mine, a choice): a press no longer takes a pin the crosshair is not near

Card Confirm N2-2; `## The limit, measured` has the figures.

### F5 (medium; older, not built): the Cadence-profile release reads the snapped pointer without a crosshair

`handle_button_release()`, the release that keeps only the clicked object of a larger
selection: `find_closest_obj(xctx->mousex_snap, xctx->mousey_snap, 0)` whatever the
crosshair's settings, while the press, without a crosshair, took its object at the raw
pointer. Read, not staged. Making it ask `action_pos()` changes a session WITHOUT the
crosshair, which this item must not; card Open N2-4.

### F6 (low; older, not built): without a crosshair the click's line in the session log carries the snapped place

`log_action_stash_select_at()` writes `snap_to_grid(x), snap_to_grid(y)`. With a crosshair
that is the place the click read (row R1). Without one the click read the raw pointer: for
an object between snap points the line, run again, can select another object or none.
Staged on a private display with the session log on (`f6.tcl`; `logs/f6_after.txt` and
`logs/f6_before.txt` hold the same lines): a wire at y=45, the pointer 0.8 units from it,
no crosshair: the click takes the wire, its line is `xschem select_at 50 50`, and that line
run again takes nothing. It is the session log's ground (`doc/claude/specs/select_at.md`),
not this item's; not built.

### F7 (low; older, part 2's site): which handle is pressed still reads the arrow

`handle.tcl` (logs `logs/handle_after.txt`, `logs/handle_before.txt`: the same lines from
both binaries); card Open N2-5. A view where one snap step is 63 pixels, a free wire end at
(20,20), the crosshair on it at each press: with the arrow 0.2 units from the end the end is
grabbed and stretched; with the arrow 3 units (19 pixels) from it, in the same grid cell,
a NEW wire is begun.

### F8 (low; the harness): `sh tests/headless/owed.sh show` does not run

The script needs bash (`bash tests/headless/owed.sh show` runs). A brief that says `sh`
gets an error, not a ledger.

## What the driver must decide

1. **F1**: part 1 is not to land without part 2 (or the pick modes and keys are joined
   first): the outline moved to the crosshair, those sites did not.
2. **F2**: the block at the end of `callback()` is more than the brief's letter ("show that
   the two fields are right at every event"): the fields were right, the crosshair drawn was
   not, and I repaired that narrowly. Keep it (card Confirm N2-3) or take it out (rows K1,
   K3, K4, K5 go with it; K2 stays).
3. **F3**: the brief's and the card's sentence "most press sites test the raw pointer, among
   them the ones that decide between a rectangle and a move" is not what the code did with
   the user's settings; the user's page should say what was wrong (the outline and the pin
   test), in the words of `## What the user saw, and why`.
4. **F4**: the pin under the crosshair (card Confirm N2-2) takes pins off the grid away from
   a click at a coarse snap; the measured figures are in `## The limit, measured`.
5. **F5, F6**: two older things beside the item (the Cadence release without a crosshair;
   the session log line without a crosshair): cards or issues of their own, not built here.
6. The one release line with no red row (gap 1): accept by reading, or have part 2 stage
   it.

## Cards of part 1 (superseded)

(Part 1's cards as they stood then. The COMPLETE list after the repair pass, each card in its
final wording, is `## Cards` at the end of this file; of the cards below, N2-3 is reworded
there and Open N2-5 became Confirm N2-5.)

Typed as the user types them (COMMON.md, point 70). The look card's own lines were tried
off screen at 1366x768 and at 1920x1080 with a copy of the user's settings and real pointer
warps (`start2.sh`, `look.tcl`; logs `logs/card_1366.txt`, `logs/card_1920.txt`): the sheet
opens with its symbols, the main window is 1307x1040 at both sizes (taller than the smaller
screen: the user's own geometry, older; the card's places are in its upper half), the
steps do what the card says, and the tree's `git status` is the same before and after.

### Look N2-1 (issue 2162): the dashed hover outline is on what a press takes (only your own screen shows the arrow and the crosshair together)

What it does now: with your settings (the small crosshair, `use_cursor_for_selection 1`) the
dashed yellow outline goes around the object under the CROSSHAIR, which is the object a
press takes. Before, it went around the object under the arrow: beside an object the
outline showed nothing while a press and drag moved the object with its wires.
Steps:
1. In a terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r12try_n2 && mkdir -p ~/r12try_n2 && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r12try_n2/`
   `./sky130A/run.sh ~/r12try_n2/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close` button.
2. Put the pointer in the narrow empty strip between the help text `Select one or more
   graphs ...` and the top edge of the block `x1` under it (the bandgap block in the left
   half of the sheet), a little right of the block's top left corner. No dashed outline is
   on.
3. Move the pointer slowly down toward the block's top edge. When the small square
   crosshair jumps onto the grid row just inside the edge, the dashed yellow outline comes
   on around the whole block; the tip of the arrow is then still two or three pixels above
   the edge. (Before: the outline came on only when the tip of the arrow reached the
   edge.)
4. With the outline on, hold the left mouse button, drag up and to the right, let go: the
   block moves with its wires. With the pointer over the sheet press the key `u`: the
   block is back where it was.
5. Put the pointer back as in step 3, then move it up a pixel or two until the outline
   goes off. Hold the left mouse button and drag: a selection rectangle is drawn, and
   nothing moves. Let go. (Before: at that place no outline was on and the drag moved the
   block with its wires. This is the complaint.)
6. To leave: File > `Quit Xschem`. A box `Ask Save` comes up, `Schematic "tb_bandgap.sch"
   has unsaved changes. Save changes before quitting?`: press `No`. Then in the terminal:
   `rm -rf ~/r12try_n2`

### Confirm N2-2 (issue 2162, Open 1): a press looks for a PIN under the crosshair too

What it does now: with pin selection on and the crosshair standing for the pointer, the
press that begins a wire from a pin (or selects the pin on a click, or adds it with Shift)
tests the crosshair's place, as the object pick of the same press always did. Before, it
tested the arrow: with the crosshair on nothing and the arrow within the pick distance of a
pin, a press and drag meant as a rectangle began a wire from that pin (measured on your
bench: 6 of 6 such places tried).
What you lose: a pin that lies off the grid, farther than the pick distance (12 pixels
times the display scaling) from every snap point, is not taken by a press any more until
the snap is made finer (Alt+Down) or the view wider. `doc/claude/specs/pin_selection.md`
4.1 said the arrow on purpose, for such pins. Measured on your bench and its block: at the
snap of 10 you work with, and at 5, no pin is out of a click's reach at any zoom tried (up
to 8 times closer than the sheet opens). After one Alt+Up (snap 20): 12 of the bench's 29
pins from 2 times closer on, 75 of the block's 117 pins from 4 times closer on.
The alternative: the pin stays under the arrow (then the outline and the object are at the
crosshair and the pin is not).

### Confirm N2-3 (issue 2162, Open 4): after a key that changes the view or the snap, the crosshair is under the pointer at once

What it does now: while a crosshair is drawn and nothing is in hand, a key or a wheel step
that changes the view (`f`, the arrow keys) or the snap (Alt+Up, Alt+Down) brings the
crosshair, the hover outline and the fly-lines to the pointer's place in the new view at
once. Before, the crosshair stayed on the old place of the sheet, which the new view shows
somewhere else, until the pointer moved; a click with no motion in between acted at the
pointer while the crosshair stood elsewhere. Measured in your form at 1366x768: before,
after `f` from a zoomed view, after the Right or the Up key and after Alt+Up no crosshair
was drawn at the pointer's grid point; now one is, after each.
Not changed: without a crosshair nothing is brought up to date before the next event, as
before (so there the hover outline stays on the old object until the pointer moves); with a
wire, a move or a rectangle in hand, as before.
The alternative: leave it until the pointer moves (take the block at the end of
`callback()` out; rows K1, K3, K4, K5 of the suite go with it).

### Open N2-4 (issue 2162, Open 2; NOT built): the release of the Cadence profile that keeps only the clicked object

Today, with or without a crosshair: when several objects are selected and one of them is
clicked, the release looks for "the clicked object" at the SNAPPED pointer
(`handle_button_release()`), while the press, without a crosshair, took its object at the
raw pointer. Read in the code, not staged.
Options: (a) leave it (built: nothing changes without the crosshair); (b) the release asks
the one position, `action_pos()`: with a crosshair nothing changes, without one the release
reads the raw pointer as its press did. (b) is one line and changes a session without the
crosshair, which this item must not.

### Open N2-5 (issue 2162, Open 3; NOT built, part 2's site): which HANDLE of the taken object is pressed

Today the test of the handle under the press (a wire or line end, a box corner or edge, an
arc end, a polygon point) reads the arrow, within 7.4 pixels of the handle. With the
crosshair exactly on a free wire end, the press grabs the end when the arrow is within
those 7.4 pixels and begins a NEW wire when it is not; that can happen once a snap step is
wider than about 15 pixels on the screen. Measured, the same before the round: one snap
step 63 pixels wide, the crosshair on the end: the arrow 0.2 units from the end stretches
the wire, the arrow 3 units (19 pixels) from it begins a new wire.
Options: (a) the handle test asks the one position too: the crosshair on the end always
grabs it; a handle off the grid by more than 7.4 pixels is then reached only with a finer
snap; (b) leave the arrow.

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep -rli` under `doc/claude/issues` for `use_cursor_for_selection`, `hover
outline`, `hover highlight`, `hover_highlight`, `crosshair` (26 files), crossed with the
marks `THE RULING IS STILL THE USER'S` and `for me`: no file. `bash
tests/headless/owed.sh show` (read only), its lines searched for hover, crosshair, cursor,
snap, pin, select, 2162: no entry on where a press or the outline is read. (`sh
tests/headless/owed.sh` does not run: the script needs bash.) One earlier paper speaks to a
choice I built: `doc/claude/specs/pin_selection.md` 4.1, "Pin hit-testing uses the raw
cursor position ... so a pin off the snap grid is still selectable". It is not a kept
question; it is the reason card Confirm N2-2 exists.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: the file is the driver's to join)

1. **An instance's box includes its texts, and their extent follows the font and the arm.**
   The box of the fixture's resistor read 108..166 on `--nogui` and another width with a
   display. A row about "a place beside the instance" stands on the symbol's own edges.
2. **`xschem get mousex_snap` can read `-0`**: compare numbers, not strings.
3. **A row for "the release after X" must be seen to reach its branch.** G8 was written for
   a branch issue 1976 had closed; it passed on both binaries.
4. **A key sent as `xschem callback .drw 2 0 0 <key> ...` puts the pointer on the canvas
   corner**: every event's pixel becomes the pointer's place. Carry the pointer's pixel in a
   key event, as X does.
5. **After a key press alone the mouse fields say where the crosshair is DRAWN; after the key
   release they are right again while the drawing is not.** Only a picture of the screen
   tells the two apart (`lib.tcl`, proc `marks`).
6. **`XSCHEM=<the binary before> tests/headless/run_suites.sh <suite>` from the changed copy**
   runs the new suite on the old C code without writing in the old tree: red first for a C
   change. It does not serve for a Tcl change (the binary reads its own `src`).
7. **The default `intuitive_interface 1` makes Shift + press on an object the start of a
   copy**: a row about the Shift band sets it to 0 or stands on a pre-selected object.
8. **A session log row is not red just because a pick moved**: `log_action_stash_select_at()`
   snaps what it writes.

## About my own runs

- **Clock** (every time from `date`, MST): started 22:03:59 on 10 December; the driver's
  HOLD stood from 22:19:07 to 23:39:38 (80.5 minutes: nothing was started; I read the code
  and wrote rows and papers); the guard also made me wait on the machine's load (600 s in
  the family logs' `ok_to_run: waited` lines, 60 s each at two probe starts). The last run ended at 00:48:22 on 11 December, the papers
  after it: about 75 counted minutes of the 130.
- **Every start was one line behind the guard**, at `nice -n 15 ionice -c 3`, one process
  tree at a time: the family and the lists ran as one sequential shell line in the
  background while I wrote. The harness also moved a few of my foreground commands to the
  background when they passed its three minutes (a guard wait among them); each ended by
  itself. Nothing was ended by me: no `kill`, no stop of any task.
- **Nothing of mine ran on the user's screen**: every xschem was started by
  `run_suites.sh` or `gated_xschem.sh` with `AUDIT_DISPLAY=private` and `DISPLAY` unset.
- **Nothing written outside** `/home/analog/g12n2` and `/home/analog/gbs15/R12/N2`. The
  probes in the user's form ran on a scratch copy of the workarea (or, for the look card's
  own lines, of the one bench folder) inside a scratch HOME under my folder, removed after
  each run; the bench file's md5 was the tree's after every run. The binary of
  `/home/analog/g11z` was started from this copy (`XSCHEM=`); `git -C /home/analog/g11z
  status --short` prints nothing. No schematic of a tree was saved. Not committed.
- **Two artefacts of my own probes, found and thrown away**: the first stale probe sent its
  keys with no pointer place, which the product reads as the canvas corner (`lib.tcl` proc
  `key` now carries the place); `handle.tcl` first printed the crosshair's place after the
  release, not at the press.
- **Two things I wrote and then took back because a measurement said otherwise**: that the
  click's line in the session log carried the arrow's place (it never did with a
  crosshair: row R1 is green on the old binary), and that row G8 covered the release's
  re-select (it does not: gap 1).
- **Kept in `/home/analog/gbs15/R12/N2`** for the reviewers: `start.sh`, `start2.sh`,
  `runsh.sh`, `lib.tcl`, the probes (`repro.tcl`, `stale.tcl`, `limit.tcl`, `look.tcl`,
  `handle.tcl`, `kiss.tcl`, `kiss_old.tcl`, `bbox.tcl`, `states.tcl`, `f6.tcl`), `fam.sh`,
  `lists.sh`, and `logs/` (texts, and the pictures of the look runs).

# Part 2 (builder's receipt)

Started 00:51:41 (MST, 2026-12-11, by `date`); 110 minutes. The driver's HOLD stood from
00:52:18 to 02:01:43 (when the guard let the first build through) and its minutes are not counted (`## About my own runs (part 2)`).
Part 1 above is as its builder left it; where part 2 changed something of part 1 it is said
under `## What part 2 changed in part 1`.

## What is built

Every site of part 1's list `### What part 2 starts from` now asks `action_pos()`, or stays
where it was with its reason written beside it (the table below). With a crosshair that
stands for the pointer, the double click, the Alt click, the deselect mode, Ctrl and Shift
with the right button, the net highlight and unhighlight modes, the click that follows a
key armed with nothing selected (`m`, `c`, rotate, flip), the Descend pick, the
select-same-net chords, the handles of the taken object (the driver's ruling 2), a curve's
control points, the launcher's deselect, `xschem closest_object` and a snapped wire with
the snap cursor off all read the crosshair's place, the place the hover outline announces.
Without such a crosshair each reads the raw pointer, as before.

**C functions added** (`src/callback.c`): `snapped_wire_from()`.
**C functions changed**, `src/callback.c`: `net_hilight_mode_click()`,
`unselect_at_mouse_pos()`, `deselect_mode_click()`, `snapped_wire()`,
`check_menu_start_commands()`, `edit_line_point()`, `edit_wire_point()`,
`edit_rect_point()`, `edit_arc_point()`, `edit_polygon_point()`, `act_select_same_net()`,
`act_select_same_net_add()`, `handle_button_press()` (the two right-button chords),
`handle_double_click()`; `src/actions.c`: `launcher()`; `src/findnet.c`:
`find_closest_bezier()`; `src/scheduler.c`: the `closest_object` branch of the `xschem`
command.
**No Tcl proc changed.** `src/startup_quiz_bank.tcl`: two questions added
(`crosshair-is-the-position`, `crosshair-between-grid-points`, new topic `Crosshair`), the
`why` of `hover-outline` gained a sentence, and the proof of the existing question
`dblclick-labels` quotes the changed line of `handle_double_click()` as it now is.
Another suite: `tests/headless/test_dblclick_connected_grow.tcl`, rows LF16 and GQ4 stand on
another place (finding F14; `## A row of another suite that the rule turned (repaired)`).
Suite: `tests/headless/test_action_pos_2162.tcl`, new bands Q, M, A, B, D, V, S, E, W, T, C,
Z, U and row R2 after part 1's bands (no row of part 1 renumbered or changed): 48 rows more
on `--nogui`, 46 on the display, 47 with the session log on.
Papers: the issue file (rewritten to the last state), `doc/claude/WIRING.md` (2.1, one
bullet), `doc/claude/code_analysis/hover_highlight_decision.md`,
`doc/claude/specs/deselect_one_mode.md`, `doc/claude/specs/dblclick_connected_select.md` (a
sentence each), `doc/claude/TEST_LESSONS.md` (part 1's lessons and part 2's).

## The driver's rulings on part 1, and what part 2 did with each

| ruling (11 December) | done |
|---|---|
| 1. the block at the end of `callback()` stays, not widened | not touched; no site of part 2 reads the place after such a key in another way than `action_pos()` |
| 2. card Open N2-5 IS BUILT: which handle is pressed asks the same place; F7 red first | built in the five handle tests and for a curve's control points; F7 seen red first (rows E1, E3 to E7, Z1 on part 1's binary; `handle.tcl` on both binaries); the card is now Confirm N2-5 |
| 3. gap 1 (the release line with no red-first row): stage it, give it a row | staged with the undo list moved while the button is down (`xschem push_undo` between the press and the release); rows U1 (red on the code before the round), U2 |
| 4. F5 and F6 are NOT built | neither site is touched (`handle_button_release()`'s Cadence-profile release; `log_action_stash_select_at()`); cards Open N2-4 and finding F6 stand as part 1 wrote them |
| 5. `select_rect()` stays at the raw pointer | not touched |
| 6. a session without the crosshair sees NO change, proved again over every site of part 2, on both binaries | `## A user WITHOUT the crosshair sees no change: the proof, again`: by construction, by 17 control rows green on three binaries, and by a walk in the user's form with the crosshair off whose record is the same byte for byte on the code before the round and on the copy |
| 7. part 1's lessons go into `doc/claude/TEST_LESSONS.md`, with part 2's | written there (sections 1, 3, 4, 6) |

## Every site of part 1's list, one by one

"Changed" means: it asks `action_pos()` now; without a crosshair that stands for the pointer
it gets the raw pointer, the very numbers of the line it replaces.

| site (function) | what it does | part 2 | row |
|---|---|---|---|
| `net_hilight_mode_click()` | the click of the net highlight and unhighlight modes (keys 9 and 8 of the Cadence-style keys) | changed: the object and the place given to `select_object()` | M1, M2, M8 (red), M3 |
| `deselect_mode_click()` | deselect mode: a selected PIN under the cursor | changed | M6 (red), M7 |
| `unselect_at_mouse_pos()` | deselect mode's object; the Alt click | changed | M4, A1 (red), M5, A2 |
| `check_menu_start_commands()`, the Descend pick | `find_closest_instance()` | changed | V5 (red), V6 |
| `check_menu_start_commands()`, the three pick-ups | the click after `m`, `c`, a rotate or flip key with nothing selected | changed | V1, V2, V3 (red), V4 |
| `check_menu_start_commands()`, area deselect (`MENUSTARTDESEL`) | first corner of a rectangle | STAYS raw: a rectangle's corner | |
| `handle_button_press()`, Ctrl and Shift with the right button | `select_object()` then `select_connected_nets()` | changed | B1, B2, B4 (red), B3, R2 (`--logdir`, red) |
| `handle_button_press()`, the Shift click while a property dialog is up (`semaphore >= 2`) | adds an object to the form's set | STAYS as it is: no hand reaches it. The branch needs `edit_symbol_prop_new_sel` not empty; only `edit_prop_legacy` sets it, and nothing calls that proc (`/usr/bin/grep -rn edit_prop_legacy src tests`: its definition and comments). The property form of today (`slickprop::edit_form`) does not raise the semaphore | |
| `edit_property()` (`src/editprop.c`), the loop on `edit_symbol_prop_new_sel` | the same legacy form taking a new object | STAYS: the same reason; and the function is item B's at the join | |
| `handle_button_press()`, `mx_double_save = mousex` | first corner of the selection rectangle | STAYS raw (ruling 5) | L2 (part 1) |
| `handle_button_release()`, the Cadence-profile release | keeps only the clicked object | STAYS (ruling 4; card Open N2-4) | |
| `handle_button_release()`, `context_menu_action(mousex_snap, mousey_snap)` | the right button's menu | STAYS: the menu picks NO object under the cursor (it acts on the selection; with none it offers the insert commands), and the place it hands on is where a wire, a line, a shape or a text is PUT, snapped by that rule already. Asking `action_pos()` would hand the raw pointer to a session without a crosshair | |
| `handle_double_click()`, the Cadence-style grow | the seed of `select_grow_connected_step()` | changed | D1 (red), D2 |
| `handle_double_click()`, the pick that overrides a lock | the object whose properties are opened | changed | D3 (red, `--nogui`), D4 |
| `act_select_same_net()`, `act_select_same_net_add()` | the chord Ctrl+Alt+Shift+left button of the Cadence-style keys, and its adding twin | changed | S1, S2 (red), S3 |
| `edit_wire_point()`, `edit_line_point()`, `edit_rect_point()`, `edit_arc_point()`, `edit_polygon_point()` | which handle of the taken object is pressed | changed (ruling 2) | E1, E3, E4, E5, E6, E7 (red), E2, E8 |
| `grab_free_wire_vertex()`, its `select_object(mousex, mousey, ..., sel)` | selects the wire it was GIVEN | STAYS: the object is given, the place reaches only the session log, and `log_action_stash_select_at()` snaps it: the line is the same either way | |
| `snapped_wire()` | the pin a snapped wire starts or ends at | changed only where Shift moves the CROSSHAIR to the pin (`snap_cursor` off and a crosshair that stands for the pointer): `snapped_wire_from()`. With the snap cursor on, the diamond is the aid and it looks from the raw pointer (`find_snap_position()`): unchanged | W1 (red), W2 |
| `find_snap_position()`, `draw_snap_cursor()` | the diamond of Options > `Draw snap cursor` | STAYS raw: the ruling of NEW_ITEMS.md (a wire-drawing aid, not this position) | W2 |
| `draw_crosshair()` | where the crosshair is drawn | not touched | |
| `launcher()` (`src/actions.c`) | deselects the launcher after its command ran | changed | T1 (red), T2 |
| `find_closest_bezier()` (`src/findnet.c`) | a curve's control points were tested at the POINTER whatever place was asked | changed only when a crosshair stands for the pointer: then the place asked (`action_follows_crosshair()`); otherwise the pointer, as before (also for the typed commands) | Z1 (red), Z2 |
| `closest_object` (`src/scheduler.c`) | a typed command: the object under the pointer | changed | C1 (red), C2 |
| the other typed commands of `src/scheduler.c` | `select_at`, `object_at`, `instance_at`, `pin_at`, `net_at`, `flylines at`, `select_grow_connected`, `select_same_net`: typed coordinates; `rotate`, `flip`, `flipv`, the placements: a place where something is PUT, snapped already; `snap_wire`, `descend_pick`, `deselect_mode`, `hilight_net_interactive`: they arm what the rows above read | no pointer place is read: not touched | |
| `waves_selected()` | is the pointer in a graph of the sheet | STAYS raw: the graph's own cursor measures at the pointer (item K's ground) | |
| `handle_key_press()` | no key picks an object by the pointer itself: `m`, `c`, the rotate and flip keys and the Descend key ARM a pick-up, and its click is the row above; the pivots of Shift+R, Shift+F, Shift+V and the placements read the snapped pointer, a place where something is put | nothing to change | V1 to V6 |
| `addpin::cycle_type` (`src/xschem.tcl`, Ctrl + middle button) | selects "what is under the pointer" at the SNAPPED pointer, with or without a crosshair | STAYS: with a crosshair it is the one position already; asking it would change a session without one (the kind of card Open N2-4) | |
| the Tcl picks: `calc::pick_click`, `rdw::pick_click`, `ase::ui::sod_click`, `ase::ui::pd_click` | read `xschem get mousex` on purpose (issue 1303) | NOT built: finding F9, card Open N2-9 | |

## What was measured, in the user's form

The user's start line (`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
typed from the root of a scratch copy of the workarea), a fresh copy of their settings, a
private Xvfb of 1366x768 with openbox (`p2/start.sh`, `p2/same.tcl`; the settings the probe
read: `draw_crosshair=1 crosshair_size=2 use_cursor_for_selection=1 cadence_compat=1
snap_cursor=1 persistent_command=1 en_pin_select=1 hover_highlight=1 cadsnap=10
fluid_editing=1`). The probe extends part 1's `repro.tcl`:

1. **The scan**, the pointer on every third pixel of the canvas (135248 places): the hover
   outline against the object under the crosshair, and against the object under the raw
   pointer.
2. **The actions, done for real** through the editor's event door, at the places where the
   raw pointer and the crosshair are on DIFFERENT things (outside the graphs of the sheet,
   whose presses are the graph's): the hover outline, a plain click, a double click, an Alt
   click (with the two candidates selected first), Ctrl and the right button, Shift and the
   right button, a click in the net highlight mode, the key `m` then a click, the key `c`
   then a click. Each is done twice: with the pointer at the place, and with the pointer
   exactly ON the crosshair's own pixel; what each leaves (the selection, the highlighted
   nets, what is in hand at the press) must be the same. Then the outline, which is on the
   crosshair's object, and every action name the same object. Each action is given up
   after; the probe counts the give-ups that left something in hand (0 in every run).

| | the code before the round (`g11z`) | after part 2 |
|---|---|---|
| scan: the outline is NOT on the object under the crosshair | 5168 of 135248 (3223: no outline, and a press takes an object; 1371: an outline, and a press takes nothing; 574: another object) | 0 of 135248 |
| scan: the outline is NOT on the object under the raw pointer | 0 of 135248 | 5168 of 135248 (the places where the two differ: card Open N2-9) |
| places where the actions were done | 699: every tenth of the 5168 where the two differ (517), a sample where they agree (151), a sample of empty places (31) | ALL 5168 where the two differ, 151 where they agree, 31 empty (two runs: 4546 places in a budget of 300 s, then the other 804) |
| the outline differs from the pointer-on-the-crosshair outline | 336 of 699 | 0 |
| a plain click differs | 17 (a pin under the arrow, part 1's site) | 0 |
| a double click differs | 255 | 0 |
| an Alt click differs | 336 | 0 |
| Ctrl and the right button differs | 316 | 0 |
| Shift and the right button differs | 316 | 0 |
| a click in the net highlight mode differs | 88 | 0 |
| the key `m`, then a click, differs | 336 | 0 |
| the key `c`, then a click, differs | 336 | 0 |

Logs: `p2/logs/same_new_1366.txt`, `p2/logs/same_new2_1366.txt`, `p2/logs/same_old_1366.txt`. The same walk on PART 1's
binary alone in the user's form did not start (gap 10); what part 1 alone does at these
sites is in the suite's rows on that binary.

## The rows, and how each was seen red

The suite `tests/headless/test_action_pos_2162.tcl` was run row by row (`p2/probe.sh`, the
suite's own stdout kept) on three binaries: the copy's (part 1 and part 2), PART 1'S ALONE
(`p2/part1src/xschem`: the copy's `src/xschem` as part 1 left it, copied before the first
build of part 2 into a folder of links to the other files of `src/`, with a link
`xschem_library` beside it), and the code before the round (`/home/analog/g11z/src/xschem`).
The table of every row on every arm is `p2/logs/rows_table.txt` (`p2/rows.py`).

| rows | on part 1's binary | on the code before the round | on the copy's binary |
|---|---|---|---|
| the ACTION rows of part 2: M1, M2, M4, M6, M8, A1, B1, B2, B4, D1, D3, V1, V2, V3, V5, S1, S2, E1, E3, E4, E5, E6, E7, W1, T1, C1, Z1 (27) | RED, each, on `--nogui`; the same on the display (26: D3 prints `skip:` there) and with the session log on | RED | green |
| R2 (the session log line of a Ctrl and right button pick; `--logdir` only) | RED | not run there | green |
| U1 (ruling 3, part 1's gap 1: the release that selects again) | green (part 1 repaired that line) | RED: `selected after the release {}` | green |
| the CONTROLS, without the crosshair: M3, M5, M7, A2, B3, D2, D4, V4, V6, S3, E2, E8, W2, T2, C2, Z2, U2; and Q1, E9, W3 (the fixture, everything put back) | green | green | green |
| part 1's rows | green (all) | red where part 1 saw them red: G3, G5, G6, G9, K1, K3, K4 on `--nogui` | green |

So every action row of part 2 was seen red on the code it repairs, and every control row is
green on all three binaries: with no crosshair the three binaries do the same at each of
those sites. Counts: `--nogui` 71 checks (part 1 left 23), the display 81 (35), `--logdir`
83 (36).

How the two rulings were staged:
- **Ruling 2, F7** (the handles): part 1's own probe `handle.tcl`, run on both binaries
  (`p2/logs/handle_p1.txt`, `p2/logs/handle_new.txt`). The crosshair on the free end of a
  wire in each press; one snap step is 63 pixels wide. Part 1's binary: the arrow 0.2 units
  from the end stretches the wire; the arrow at (23,23) and at (16.5,23.5), in the same grid
  cell, begins a NEW wire. The copy's binary: all three presses grab the end. Rows E1 (the
  wire), E3 and E4 (a box's corner and edge), E5 (a line), E6 (a polygon's point), E7 (an
  arc's end), Z1 (a curve's control point).
- **Ruling 3, gap 1** (`handle_button_release()`, the re-select after a click whose move was
  given up): the branch is reached only when the undo list moved while the button was down
  (issue 1976 gives the click back the short way otherwise), so row U1 types
  `xschem push_undo` between the press and the release. Red on the code before the round
  (nothing selected after the release: it looked under the arrow), green after part 1.

Two rows were wrong as first written, and were corrected before they counted (neither was a
product defect):
- E7 expected the arc's start to follow the pointer; an arc's grabbed end turns by the
  DIRECTION of the drag (`move.c`). The row now reads that the arc stays on its circle,
  covers other angles of it and is not where a whole move would put it (`p2/arc.tcl`).
- W1 and W2 stood on the end of a wire; the nearest-pin search offers the second end of a
  wire only when its first end is in view too (finding F13). They now stand on two pins.

## What was run

Every start was one line behind the guard, `nice -n 15 ionice -c 3`, on a private Xvfb
(`AUDIT_DISPLAY=private`, `DISPLAY` unset) or with no display, one suite at a time
(`p2/fam.sh`, `p2/chain.sh`, `p2/fin.sh`; the lists in `p2/lists.sh`). The lists are part
1's (MINE, FAM 6, FENCE 7, GREPD 19, PICK 24, CROSS 16) and one more, P2LIST (18): the
suites a search of `tests/` named for the functions part 2 changed and the words of their
doors (the verb-noun pick-ups, the rotate prompt, the context menu, the Descend pick, the
shapes' handles, the wire placement, the highlight and its log, the session log's writer).

| list, arm | verdicts | PASS | not PASS |
|---|---|---|---|
| MINE, `--nogui` / display / `--logdir` | 1 / 1 / 1 | 71 / 81 / 83 checks | none. `skip:` lines: on `--nogui` H1 to H7, F1 F2, G1b, G2b, K5 (no outline without a display), R1, R2 (no session log); on the display R1, R2, and D3 D4 (the locked device's form would come up); with `--logdir` D3 D4 |
| `test_dblclick_connected_grow` (a row repaired), the three arms | 3 | 144 / 186 / 190 checks | none; its own `skip:` lines name the arm that runs each band |
| FAM, `--nogui` | 6 | 2 | NORESULT `test_hover_highlight`, `test_hover_selection_repair`; SKIP (no X) `test_flylines_render`, `test_snap_bindkeys`: as part 1 |
| FAM, display | 6 | 5 | FAIL `test_snap_bindkeys` (9 rows that need the session log): as part 1 |
| FAM and seven more that need the session log, `--logdir` | 13 | 13 | none (`test_select_at`, `test_select_log_1620`, `test_selflog_output`, `test_context_menu_log`, `test_apply_hilight_log`, `test_deselect_mode`, `test_select_same_net_by_label`) |
| GREPD, `--nogui` | 19 | 11 | 5 SKIP (no X), 3 NORESULT: as part 1 |
| GREPD, display | 19 | 15 after the repair of row GQ4 (14 on the first run) | FAIL `test_cadence_drag` (2 rows), `test_wire_vertex_grab` (1), `test_rdw_window_1245` (1); TIMEOUT `test_shape_draw_gate` (it waits in a dialog on a display; `hcases` only): as part 1 |
| PICK, `--nogui` | 24 | 17 | 6 SKIP (no X), NORESULT `test_select_at`: as part 1 |
| PICK, display | 24 | 22 | FAIL `test_select_at` (5 rows, PASS with `--logdir`), `test_calc_selector_names` (1 row): as part 1 |
| CROSS, `--nogui` | 16 | 8 | 4 SKIP, 3 NORESULT, FAIL `test_op_param_store_1245` (1 row): as part 1 |
| CROSS, display | 16 | 14 | NORESULT `test_cadence_descend_newwin_ro`, FAIL `test_op_param_store_1245`: as part 1 |
| P2LIST, `--nogui` | 18 | 8 | 7 SKIP (no X or no Tk), NORESULT `test_context_menu_log`, `test_context_menu_descend_refusal_0249`, FAIL `test_context_menu_descend_edit` (2 rows): the SAME verdicts on part 1's binary |
| P2LIST, display | 18 | 15 | NORESULT `test_context_menu_log` (PASS with `--logdir`), `test_context_menu_descend_refusal_0249`; SKIP `test_placement_wire_gate` (needs `--nogui`, PASS there): the SAME on part 1's binary |
| FENCE, the three arms, after the last edit | 7 / 7 / 7 | 7 / 7 / 7 (`test_startup_quiz` 641 checks on `--nogui`, 726 on the other two) | none. `skip:` lines: `test_no_untitled_litter` G1 on each arm (not started by `tests/run_regression.tcl`), `test_fluid_capture_1817` G1 to G10 on `--nogui` (need a display) |
| EXTRA (60: every other `test_*.tcl` of `tests/headless` that names `cadence_style_rc`, `draw_crosshair` or `use_cursor_for_selection`; run after finding F14, under a deadline), display | 59 started | 56 | NORESULT `test_ciw`, `test_phase3_mints` (no result line on a run through the launcher); TIMEOUT `test_wave_markers` (issue 1488, older: `CLAUDE.md` names it); NOT STARTED (the deadline): `test_yes_on_never_saved_sheet_opens_save_as_2032` |
| EXTRA, `--nogui` | 37 started | 23 | 11 SKIP (no X or no Tk), NORESULT `test_altf5_ciw`, `test_ciw`, `test_clone_canvas_bindings`; NOT STARTED (the deadline): 23, named in `p2/logs/extra.out` |
| `tests/pin_gestures.tcl` (display, through `gated_xschem.sh`) | | 9 ok, 0 FAIL | |
| `tests/pin_select.tcl` (`--nogui`) | | 24 ok, 0 FAIL | |
| `tests/headless/test_flylines.sh` | | `RESULT: ALL PASS` | |
| `tclsh tests/headless/issue_stamp.tcl` | | `ISSUE-STAMP: ok (0 problems)` | |

**Every verdict was set beside part 1's of the same arm** (`p2/cmp.sh`: part 1's logs in
`../logs/`, mine in `p2/logs/`): 83 suites an arm; ONE differed, `test_dblclick_connected_grow`
on the display (the section above). **Every FAIL was run again on part 1's binary on the
same arm and its failed lines compared, line for line** (`p2/reds.sh`, `p2/logs/reds.out`):
`test_cadence_drag`, `test_wire_vertex_grab`, `test_rdw_window_1245`, `test_select_at`,
`test_snap_bindkeys`, `test_op_param_store_1245`, `test_calc_selector_names` on the display,
`test_context_menu_descend_edit` and `test_op_param_store_1245` on `--nogui`: the SAME
failed lines on both binaries, each. The whole of P2LIST was run on part 1's binary on both
arms: the same verdicts. None of those red suites is registered for the arm it is red on
(unregistered, or in `hcases` alone and red on the display; `test_op_param_store_1245`'s one
row reads the machine's PDK variable, as part 1 says). **No suite registered in `tests/run_regression.tcl` fails on an arm it is registered
for.** The two wiring suites with red rows on the display (`test_cadence_drag`,
`test_wire_vertex_grab`) set no crosshair and fail the same lines on part 1's binary;
`test_fluid_editing`, `test_connected_drag_keeps_selection_0113`,
`test_wire_complete_with_selection`, `test_drag_keeps_selection`, `test_fluid_capture_1817`,
`test_perform_action_wire_cut`, `test_cadence_stretch_move`, `test_rotate_stretch_reconnect`,
`test_u_gives_up_a_line_or_a_shape_2045`, `test_wire_and_line_give_each_other_up_2115` and
`test_scripted_shape_undo` pass on the display. **No row of a wiring suite turned.**

One fence was red on its first run and is repaired: `test_startup_quiz`, two rows. A9: the
`why` of my question `crosshair-is-the-position` was 465 characters (the budget is 420);
shortened to 418. A15: the proof of an EXISTING question, `dblclick-labels`, quotes the line
`select_grow_connected_step(xctx->mousex, xctx->mousey, 1);` of `handle_double_click()`,
which this part changed; the question is as right as it was, its proof now quotes
`select_grow_connected_step(ax, ay, 1);`. After: 641 checks, all pass.

After finding F14 the search was widened once: the 60 other suites that name the
crosshair's settings or the user's profile file (list EXTRA, `p2/extra.sh`) were run on the
display, where a row like GQ4 would turn: of the 59 started, 56 pass and none FAILS (the
gesture suites under the user's profile among them: `test_click_leaves_nothing_1976`,
`test_given_up_leaves_no_step_1977`, `test_netlist_or_save_gives_up_a_move_2028`, the
`test_fluid_*` suites, `test_label_ride`, `test_add_wire_label`, `test_multi_window`,
`test_wave_viewer`). The NORESULT and TIMEOUT verdicts of that list were NOT set beside
part 1's binary (no time): `test_wave_markers` is the older stall of issue 1488; the three
NORESULT suites print no result line.

NOT run: the whole regression (the driver's); anything on the user's own X server; of
EXTRA, one suite on the display and 23 on `--nogui` (the deadline).

## A row of another suite that the rule turned (repaired)

`tests/headless/test_dblclick_connected_grow.tcl` (registered in both lists), rows LF16 and
GQ4, on the DISPLAY arm only: red on the first run of the lists (`p2/logs/chain.out`), the
one verdict that differed from part 1's. Taken apart on both binaries (`p2/gq4_suite.tcl`,
`p2/logs/gq4s_new.txt`, `p2/logs/gq4s_p1.txt`): band G of that suite runs under the profile
of `src/cadence_style_rc` (the crosshair on) and double-clicks "on a label" at a point 3
units inside the corner of the label's box, (220.585,194.875). On the display the box
begins at y=191.875 (it follows the font), so the snap point of that click, (220,190), is
OUTSIDE the box and within the pick distance of the wire W4 the label sits on.

| at that place | part 1's binary | the copy's binary |
|---|---|---|
| one click selects | W4 (the press read the crosshair before the round already) | W4 |
| one double click selects | W4 and the label LC: it grew from the LABEL, under the arrow | W3, W4 and LC: it grows from the WIRE, the object the click took |
| after three, Edit Properties goes to | LC | LA (the grow was seeded on a wire: that suite's own "stated limit", its row GQ1) |

So the row stood on a place where the click and the double click named two objects, which
is what this item removes. The row means "a LABEL as the seed": its place is now the first
of (that corner point, the snap points inside the label's box) where the label is picked
at the place AND at its snap point, and LF16 asserts both. On `--nogui` the corner point
still serves; on the display the row stands on a snap point inside the box. With the
repaired place the suite passes on all three binaries on the display (186 checks) and on
`--nogui` (144). Nothing else of that suite is changed.

## A user WITHOUT the crosshair sees no change: the proof, again

Ruling 6, over every site part 2 touched, on the binaries before and after.

**By construction.** Every changed line asks `action_pos()`, which hands back
`xctx->mousex, xctx->mousey` unless `action_follows_crosshair()` answers 1 (`draw_crosshair`
on AND (`use_cursor_for_selection` set OR the full-size crosshair), never on a `no_snap`
canvas): the very numbers of the line it replaces (the minus lines of `diff -u
/home/analog/gbs15/R12/snap_N21/src/callback.c src/callback.c`, kept in
`p2/logs/cb_p2.diff`). The two sites that are not a plain `action_pos()`:
`snapped_wire_from()` starts from the raw pointer and asks the helper only when the snap
cursor is off AND the crosshair stands for the pointer; `find_closest_bezier()` tests the
raw pointer, as it did, unless the helper answers 1 (and asks it only when the pointer or
the place asked is on a control point). `draw_crosshair` is 0 by default.

**By rows, on three binaries** (the code before the round, part 1 alone, the copy): the
control rows M3, M5, M7, A2, B3, D2, D4, V4, V6, S3, E2, E8, W2, T2, C2, Z2, U2 are green on
all three, on every arm they run on (`p2/logs/rows_table.txt`), and the control halves
of M8 and B4 print the same values on all three (their detail strings). Each does, without a
crosshair, the same press, chord, key or command as the action row beside it, at a place
where the raw pointer and the snap point are on different things. Row B4 holds the small
crosshair that does NOT stand for the pointer (`use_cursor_for_selection 0`): the raw
pointer, as before.

**By a walk in the user's form with the crosshair turned off, on the binaries before and
after** (`p2/same.tcl` with `NOCROSS=1`: the bench `tb_bandgap` from the user's start line
at 1366x768, their settings but `draw_crosshair 0`): at 319 places (where
the raw pointer and the snap point are on different things, and a sample of the others) the
hover outline, a click, a double click, an Alt click, Ctrl and Shift with the right button,
a click in the net highlight mode, and a click after the key `m` and after the key `c` were
done for real and what each left (the selection, the highlight, what was in hand) was
written out, one line an action. The two files (`p2/logs/dump_old.txt` from
`/home/analog/g11z`, the code before the round, with its own Tcl; `p2/logs/dump_new.txt`
from the copy) are the same byte for byte (`cmp`; 2995 lines, one md5), and the two scans
print the same counts: with no crosshair the outline is on the raw pointer's object at all
135248 places on both.

**By the existing suites**, none of which is edited: `## What was run` below.

## Time and memory, at the user's size

The bench `tb_bandgap` as the start line shows it, 1366x768, the user's settings; part 1's
`look.tcl`, 3000 pairs of pointer motions through `xschem callback`, each a full
`handle_motion_notify()` with the hover test and the crosshair's redraw. Taken one after
the other on the same quiet machine (`p2/logs/time_old_1366.txt`, `time_new_1366.txt`,
`time_new2_1366.txt`):

| one pointer motion | before the round (`g11z`) | after part 2, two runs |
|---|---|---|
| over empty sheet | 249.5 microseconds | 201.5, 235.4 |
| inside the block `x1` | 233.7 microseconds | 189.3, 186.0 |

(Part 1's figures, about 0.55 ms, were taken beside other sessions' work; these are not to
be compared with them.) No cost is seen above the spread of the runs; it is not shown to be
zero. What part 2 adds on a motion: in `find_closest_bezier()`, for each control point of
each curve of the sheet, one more box test; the helper (three reads of Tcl variables) is
asked there only when the pointer or the place asked is ON a control point. The first cut
asked the helper once per curve per motion; it was changed before the first build so that a
sheet of many curves pays nothing. On a press, a chord, a key-armed click or a double click:
one `action_pos()` (three reads of Tcl variables). Memory: nothing is allocated.

## The states beside the item, and what each did (part 2)

| state | what it did |
|---|---|
| no crosshair (`draw_crosshair 0`, the default) | tried: the control rows on three binaries, the walk with the crosshair off, every suite of `## What was run`: the raw pointer everywhere, as before |
| the small crosshair with `use_cursor_for_selection 0` | tried (row B4): the right-button chord reads the raw pointer, as before; the other sites ask the same helper |
| the full-size crosshair (`crosshair_size 0`) | tried (row B4): it stands for the pointer, the chord reads the crosshair |
| the user's settings on their bench, 1366x768 and 1920x1080 | tried (`same.tcl`, `look2.tcl`, `limit2.tcl`) |
| `--nogui` | tried: every row of part 2 but the session log's runs there (no hover outline exists there; row Z1 then reads the click alone) |
| the session log on (`--logdir`) | tried: row R2 (the line of a Ctrl and right button pick, run again, selects the same; a pick that takes nothing writes no line) |
| pin selection on, the Cadence-style keys (`cadence_compat 1`, `en_pin_select 1`) | tried: rows M6, M7 (a selected pin in the deselect mode), D1, D2 (the double click's grow), E1 to E8, U1, U2; the walk in the user's form runs with both on |
| pin selection off, the stock keys | tried: the other bands run with `cadence_compat 0` |
| the persistent wire command (`persistent_command 1`, the user's) | tried in the user's form (the walk: every action is given up after and nothing is left in hand); NOT in the suite |
| the net highlight, net unhighlight and deselect modes | tried: rows M1 to M8 |
| a move, a copy or a rotate armed by a key and waiting for its click | tried: rows V1 to V4; the flip keys share the pick-up's branch with the rotate and have no row of their own |
| the Descend pick | tried: rows V5, V6 (the two procs that answer it stubbed for the row) |
| a wire, a move or a rectangle in MID DRAG | not changed by part 2 (no site of part 2 is read in mid drag); the existing wiring and drag suites ran |
| a snapped wire with the snap cursor off | tried: rows W1 to W3. With a wire already in hand and Shift+W to END it at a pin: read (the same `snapped_wire_from()`), NOT tried by a row |
| a snapped wire with the snap cursor ON (the user's setting) | tried: row W2: as before |
| a locked device | tried on `--nogui` (rows D3, D4); on a display the row would raise the property form and prints `skip:` |
| a curve (a polygon with `bezier=true`) | tried: rows Z1, Z2 |
| the Waveform Viewer and every `no_snap` canvas | read, NOT tried by hand: `action_follows_crosshair()` answers 0 there; `test_wave_snap` and `test_wave_subwindows` ran |
| two windows or two tabs | NOT tried by hand; no site of part 2 keeps a place across events |
| a sheet opened read-only | NOT tried: no site of part 2 writes; the picks select as before |
| a press while a property form is up (`semaphore >= 2`) | NOT changed and NOT tried (finding F11) |
| the user's own X server | NOT tried: every run was on a private Xvfb (look card Look N2-10) |

## What changed that nobody asked for (against part 1)

With a crosshair that stands for the pointer, beyond "the same object as the outline":
1. `xschem closest_object` (a typed command) answers the object under the crosshair, not
   under the arrow. Nothing in `src/` calls it; a user's script that does sees the change
   only with such a crosshair.
2. A curve is no longer taken (outlined, pressed) because the ARROW is on one of its control
   points: the control points are tested at the crosshair too (`find_closest_bezier()`). It
   follows from the rule; nobody named it.
3. After Ctrl and a click on a launcher the launcher is no longer left selected when the
   arrow was beside it (`launcher()` takes it off at the place the press took it).
4. A snapped wire with the snap cursor off starts at the pin the crosshair is drawn on (card
   Confirm N2-7).
5. With the crosshair on a handle, a press grabs the handle wherever the arrow is in the
   grid cell; with the crosshair NOT on it and the arrow on it, the press no longer grabs it
   (card Confirm N2-5).
With no crosshair, or one that does not stand for the pointer: nothing. (True of the whole
item only since the repair pass, ruling R2: until then part 1's block at the end of
`callback()` also brought a small crosshair that does NOT stand for the pointer under the
pointer after a view key; the reader's walk showed it at 5 of 26 view keys.)

## What part 2 changed in part 1

No product line of part 1 was found wrong; none is changed. What part 2 touched of part 1's:
- the suite: its header (the list of bands), the first comment line, and `fluid_editing`
  added to the variables its `keep` loop saves and puts back (part 2's handle rows set it).
  No row of part 1 is renumbered, reworded or moved; they run before part 2's bands.
- one comment in `src/callback.c` over `act_select_same_net()` (it said the raw pointer).
- the issue file: rewritten to the last state (its stamp, its `What it does now`, its
  limits and its open list).
- part 1's receipt: nothing but this `# Part 2` at its end. Part 1's lessons, which its
  receipt lists "not written there", are now in `doc/claude/TEST_LESSONS.md` (ruling 7).
- part 1's finding F1 (the pick modes and the keys read the arrow while the outline is at
  the crosshair) and F7 (the handles) are cured by part 2; F2, F3, F4 stand as written; F5,
  F6 are not built (ruling 4); F8 was not looked at again beyond one call (below).

## Files changed (`git status --short`, both parts)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M doc/claude/code_analysis/hover_highlight_decision.md
 M doc/claude/specs/dblclick_connected_select.md
 M doc/claude/specs/deselect_one_mode.md
 M doc/claude/specs/pin_selection.md
 M src/actions.c
 M src/callback.c
 M src/findnet.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_dblclick_connected_grow.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2162-the-hover-outline-and-a-press-use-one-position-the-one-the-crosshair-shows.md
?? doc/claude/left_1915_batch/receipts/R12-N2-fix.md
?? tests/headless/test_action_pos_2162.tcl
```
Part 2's own: `src/actions.c`, `src/findnet.c`, `src/scheduler.c`,
`src/startup_quiz_bank.tcl`, `tests/headless/test_dblclick_connected_grow.tcl`,
`doc/claude/TEST_LESSONS.md`, `doc/claude/WIRING.md`, the two specs of the deselect mode
and of the double click's grow; and, on top of part 1, `src/callback.c` (part 2's lines
against part 1's snapshot: `p2/logs/cb_p2.diff`), the suite, the issue file, the hover
paper, this receipt. `src/xschem.h`, `tests/run_regression.tcl` and
`doc/claude/specs/pin_selection.md` are as part 1 left them. `CLAUDE.md` is not touched
(37468 characters). `doc/claude/issues/NUMBERING.md` is not edited (2162 is the driver's
reservation). Nothing is committed. No `untitled~.sch` or other litter is in the copy.

## Join

Written whole for BOTH parts of the item (it replaces part 1's `## Join` above for whoever
joins). The item's neighbour in `src/callback.c` is item K (`/home/analog/g12k`: the wheel
code, `waves_callback()`, `waves_put_x()`); `src/editprop.c` is item B's.

- **None of K's functions is touched by either part**: not `handle_mouse_wheel()`, not
  `waves_callback()`, not `waves_put_x()`. `waves_selected()` is read by this item and not
  changed (a graph of the sheet stays at the raw pointer). **`src/editprop.c` is not
  touched** (`edit_property()`'s loop on `edit_symbol_prop_new_sel` stays as it is: the
  site table says why).
- **One thing of this item RUNS after K's wheel code** (part 1): the block at the end of
  `callback()` (after `switch(event)`, before `window_mark_lower(marked)`) also sees a wheel
  step, which arrives as a button press. A wheel zoom is about the pointer, so the pointer's
  sheet place is the same before and after and the block only draws the hover outline, the
  fly-lines and the crosshair again; a wheel notch that PANS the sheet moves the place, and
  there the block is seen: before the round the hover outline stayed on the old object after
  such a notch until the pointer moved, now it is on what the crosshair is on. A row of K's
  that reads `xschem hover` right after a wheel notch with a crosshair drawn meets this; if
  K's wheel code changes what a step does to the view, the block follows it (it reads
  `xctx->zoom`, `xorigin`, `yorigin` and the snap, nothing else). It does nothing on a
  `no_snap` canvas (the Waveform Viewer's), without a crosshair, or with something in hand.
  `callback()` gained three locals, `found_zoom`, `found_xo`, `found_yo`, set right after
  the `_snap` fields are computed. Part 2 did not touch `callback()`.
- **The helper** (part 1): `int action_follows_crosshair(void)`, `void action_pos(double *x,
  double *y)`, `void action_pos_of(double rawx, double rawy, double *x, double *y)`, defined
  in `src/callback.c` right above the comment of `draw_hover()`, declared in `src/xschem.h`
  right above `extern void draw_hover(int force);`. Contract: the comment over them. The ONE
  call a port needs is `action_pos()`. Part 2 calls it from three more files
  (`src/actions.c`, `src/findnet.c`, `src/scheduler.c`), which all include `xschem.h`.
- **New in part 2**: `static void snapped_wire_from(double *px, double *py)` right above
  `snapped_wire()` in `src/callback.c`.
- **Where the item's lines are in `src/callback.c`**, by function (line numbers of this
  copy's working file over `5482231da`, measured after the last edit; re-grep by name):
  the helper's three functions `action_follows_crosshair()` 4929, `action_pos()` 4936,
  `action_pos_of()` 4947; `draw_hover()` 4972 and `draw_flylines()` 5147 (part 1: their
  `find_closest_obj` calls, the star's hub); `net_hilight_mode_click()` 544;
  `unselect_at_mouse_pos()` 5251; `deselect_mode_click()` 5293; `snapped_wire_from()` 5324 and
  `snapped_wire()` 5331; `check_menu_start_commands()` 5353 (the Descend pick and the three
  pick-ups); `edit_line_point()` 5681, `edit_wire_point()` 5721, `edit_rect_point()` 5811,
  `edit_arc_point()` 5902, `edit_polygon_point()` 5940 (each: two locals, one `action_pos()`,
  the `POINTINSIDE` tests); `act_select_same_net()` 6679 and `act_select_same_net_add()` 6688;
  `handle_mouse_wheel()` 7783 (K's, untouched); `handle_motion_notify()` 8011 (part 1: the
  `if(!xctx->already_selected)` block of the Shift band); `handle_button_press()` 10092 (part
  1: the button-1 block; part 2: the two right-button chords); `handle_button_release()`
  10552 (part 1: its two `select_object(..., NULL)` calls); `handle_double_click()` 10823 (part
  2: the grow's seed and the lock-override pick); `callback()` 11292, its last block ending
  near 11588 (part 1). Other files: `launcher()` at 5356 of `src/actions.c`,
  `find_closest_bezier()` at 54 of `src/findnet.c`, the `closest_object` branch at 3610 of
  `src/scheduler.c`.
  In `handle_button_press()` the `else if` chain calls `handle_mouse_wheel()` ABOVE the
  button-1 block; part 1's lines are all inside the block that begins `if(!excl &&
  !(xctx->ui_state & STARTSELECT) && ...` under `/* Button1Press to select objects.`; part
  2's two hunks are the Ctrl and the Shift chords of the RIGHT button (`button == Button3 &&
  state == ControlMask`, `... == ShiftMask`), above it. Neither is in the wheel's branch.
  The parameters `draw_xhair` and `crosshair_size` of `handle_button_press()` are no longer
  read in it; they are left in the signature so that K's diff of the call in `callback()`
  does not meet this item's.
- **Other C files, one hunk each**: `src/actions.c` `launcher()` (the declaration line and
  one call after it); `src/findnet.c` `find_closest_bezier()` (two locals and the test of the
  control points); `src/scheduler.c` the `closest_object` branch of the `xschem` command.
  `src/xschem.h`: part 1's three declarations, nothing more.
- **`tests/run_regression.tcl`**: part 1's one line in each list (`hcases`, `dcases`),
  before `test_no_untitled_litter`. Part 2 added no registration (the same suite).
- **`tests/headless/test_dblclick_connected_grow.tcl`** (the double click's grow; in both
  lists): rows LF16 and GQ4 stand on another place (`## A row of another suite that the
  rule turned`). An item that edits band GQ of that suite meets these lines: the block
  between `lassign [lrange [lindex [split [xschem instance_bbox LC] ...` and the three
  `stream_tk $lcx $lcy`, the proc `lc_at`, and LF16's name and expected list (one more
  element).
- **`src/startup_quiz_bank.tcl`**: a new topic `Crosshair` with two questions
  (`crosshair-is-the-position`, `crosshair-between-grid-points`) and one sentence more in
  the `why` of `hover-outline`. The proofs quote text that is this item's alone: the two
  helper signatures in `src/callback.c`, the default of `use_cursor_for_selection`, a
  sentence of the helper's own comment, and the menu label `Half Snap Threshold`
  (`src/xschem.tcl`; not this item's: if a neighbour renames that entry the second proof
  turns). The topics `Selection`, `Editing`, `Cadence profile` and `User interface` are at
  the bank's cap, so the questions could not go there. **One proof of an EXISTING question
  is changed**: `dblclick-labels` quoted the call
  `select_grow_connected_step(xctx->mousex, xctx->mousey, 1);` of `handle_double_click()`;
  it now quotes `select_grow_connected_step(ax, ay, 1);`. An item that touches that call
  again turns that proof again.
- **`doc/claude/TEST_LESSONS.md`**: lessons appended at the ENDS of sections 1, 3, 4 and 6
  (each paragraph begins with its subject in bold and names issue 2162); a join that also
  appends there keeps both.
- **`doc/claude/WIRING.md`** 2.1: one bullet ("Where a press is read (issue 2162)").
- **Rows a join must keep an eye on**: every row of `test_action_pos_2162` that sends a
  wheel step or reads `xschem hover` after a key (band K, part 1); row W1 to W3 arm
  `xschem snap_wire` and send Shift+W: if another item changes what that key does with a
  wire in hand, they follow. Row K13 of `test_rdw_window_1245` pinned the text
  `xschem get mousex]` in `src/rdw.tcl`; since the repair pass (ruling R1) it pins
  `xschem get action_pos]` there and the absence of both older spellings.
- **The repair pass and the last pass touch three Tcl files of other features**:
  `src/calculator.tcl` (`calc::pick_click`: the getter for its object and net, the raw
  pointer for its pin rule; `calc::pick_hover`: a comment only, its code is the code before
  the round; two more comments), `src/rdw.tcl` (`rdw::pick_click` and its comment) and
  `src/ase_window.tcl` (`ase::ui::pd_click`: the getter; `ase::ui::sod_click` and
  `ase::ui::sod_prompt_now`: comments only, their code is the code before the round). In
  each, only where the default coordinates are read. `src/scheduler.c`: one new branch
  `action_pos` under `xschem get` (first letter `a`) and the comment over the `mousex`
  branch. An item that edits one of those procs keeps the line that reads
  `xschem get action_pos` and, in the two callers of the pin rule, the lines that read
  `xschem get mousex` / `mousey`.
- **Who shares these files in the round, by letter**: `src/scheduler.c` with items C and E
  and with the merge (this item's lines there: the `action_pos` branch under `get`, the
  comment over `mousex`, and part 2's `closest_object` branch); `src/ase_window.tcl` with
  items H, J, K and G (this item's lines there: the default coordinates of
  `ase::ui::pd_click`, and comments in `ase::ui::sod_click` and `ase::ui::sod_prompt_now`);
  `src/callback.c` with item K, as said at the head of this section.
- **For items C, D and E (the session log): a DEFECT that is older than this item and not
  repaired by it** (the reader's finding F3, the driver's ruling R6). With the crosshair
  standing for the pointer, a pick-up after the key `m` is written into the session log as
  `xschem select_at ...` and `xschem move_objects ... kissing`, which replayed is a
  CONNECTED move, not the pick-up the user made; and four kinds of click write no line at
  all. The same lines are written with the arrow on the object, before the round and
  after; the item makes the place reachable at more pointer positions. It is a card of the
  session log's own (recommendation `build`, head of the second batch), listed in
  `## Cards` of the repair pass.
- **The look cards quote**: the block `x1` and the help text `Select one or more graphs ...`
  of the bench `tb_bandgap` (part 1's card), the keys `u` (Look N2-1), `m` and `Escape`
  (Look N2-10) and `q` (Confirm N2-11) of the Cadence-style keys (`src/cadence_style_rc`), the box `Ask Save` and File > `Quit Xschem`.
  An item that changes one of those keys or that bench changes the card.

## Decisions that are the user's

Not built, each an open card under `## Cards`:
- **Open N2-4** (part 1's, kept as written): the Cadence-profile release without a crosshair.
- **Open N2-8**: the Shift PRESS while Shift has moved the crosshair to the nearest pin.
- **Open N2-9**: the picks written in Tcl (Calculator, results window, the save and plot
  prompts) read the arrow on purpose (issue 1303).
Built and to confirm: Confirm N2-2, N2-3 (part 1's), N2-5 (the handles, by the driver's
ruling), N2-6 (the rule and its limit), N2-7 (the snapped wire).

## Cards of part 2 (superseded)

(Part 2's cards as they stood then. The COMPLETE list after the repair pass is `## Cards` at
the end of this file; of the cards below, Confirm N2-5 is rewritten there and Open N2-9
became Confirm N2-9, built.)

Part 1's cards Look N2-1, Confirm N2-2, Confirm N2-3 and Open N2-4 stand as written above
(the driver's rulings). Part 1's card Open N2-5 is BUILT by the driver's ruling and is
replaced by Confirm N2-5 here. Typed as the user types them (COMMON.md, point 70); the look
card's own lines were tried off screen with a copy of the user's settings and real pointer
warps, at 1366x768 and at 1920x1080 (`p2/start2.sh`, `p2/look2.tcl`; logs
`p2/logs/look2_new_1366.txt`, `p2/logs/look2_new_1920.txt`; the tree's `git status` is the
same before and after each).

### Confirm N2-5 (issue 2162, Open 3; BUILT by the driver's ruling): which HANDLE of the taken object is pressed is tested at the crosshair

What it does now: with the crosshair standing for the pointer, the test of the handle under
a press (a wire or line end, a box corner or edge, an arc end, a polygon point, a curve's
control point) reads the crosshair's place. With the crosshair on a free wire end the press
always grabs the end. Before, it read the arrow, within 7.4 pixels of the handle: with the
crosshair exactly on the end, the arrow 0.2 units from it stretched the wire and the arrow 3
units (19 pixels at that zoom) from it began a NEW wire (`handle.tcl`, the same lines on
the code before the round and after part 1). Now all three presses of that probe grab the end (`p2/logs/handle_new.txt`).
What you lose: a handle that lies off the grid by more than 7.4 pixels from every snap
point (a polygon point: 3.7 sheet units) is grabbed only after a finer snap (Alt+Down).
Measured on your bench and its block (`p2/limit2.tcl`, wire ends; 1366x768): at the snap of
10 you work with, and at 5, every one of the bench's 22 and the block's 116 wire ends lies
on a snap point, so none is out of a press's reach at any zoom. After one Alt+Up (snap 20):
8 of the bench's 22 ends at every zoom tried, and 78 of the block's 116 from 2 times closer
than the block opens (at the view it opens in, 7.4 pixels still cover half a snap step).
The alternative: the arrow, as it was (rows E1, E3 to E7 of the suite go with it).

### Confirm N2-6 (issue 2162, Open 5): the rule, and what it cannot reach

The rule built: in the schematic editor, when a crosshair is drawn and stands for the
pointer (your settings: the small crosshair with `use_cursor_for_selection 1`; or the
full-size crosshair), EVERY press, pick mode and key that asks "what is under the cursor"
asks the crosshair's place, and the dashed outline is on the object that place takes: the
plain press, the double click, the Alt click, Ctrl and Shift with the right button, the
net highlight and deselect modes, the click after `m`, `c` and the rotate and flip keys, the
Descend pick, the select-same-net chords, the handles of the taken object. Without such a
crosshair everything reads the arrow, as before.
Measured in your form on the bench `tb_bandgap` at 1366x768, the pointer on every third
pixel: the outline is on the object under the crosshair at all 135248 places; at ALL 5168
places where the arrow and the crosshair are on different things, a click, a double click,
an Alt click, Ctrl and Shift with the right button, a click in the net highlight mode and a
click after the key `m` and after the key `c`, each done for real, left what the same action
leaves with the arrow on the crosshair itself: 0 differences. Before the round, at 699
places tried: the double click differed at 255, the two right-button chords at 316, the
Alt click and the two keys at 336, the highlight mode at 88 (`## What was measured`).
What stays at the arrow: the corners of a selection rectangle; a pan; a zoom about the
pointer; where something is put (snapped already); the diamond of `Draw snap cursor`; the
graphs of the sheet.
What it cannot reach, measured by part 1 on your bench and its block: at the snap of 10 you
work with, and at 5, nothing, at any zoom tried (to 8 times closer than the sheet opens).
After one Alt+Up (snap 20): 12 of the bench's 29 pins from 2 times closer on, 75 of the
block's 117 pins from 4 times closer on. A selection rectangle, a finer snap (Alt+Down) or a
wider view reaches them.
What changes with it at a place where the arrow is INSIDE an object's box and the crosshair
just outside it (a label lying along a wire): the double click now grows from what the click
took (the wire), not from the label under the arrow (finding F14).
Not under the rule yet: the picks of the Calculator, the results window and the save and
plot prompts (card Open N2-9).
The alternative: none built; the old code read the arrow at all those places while the plain
press read the crosshair.

### Confirm N2-7 (issue 2162, Open 6): a snapped wire, with the snap cursor off, starts at the pin the crosshair is drawn on

What it does now: with Options > `Draw snap cursor` OFF and a crosshair that stands for the
pointer, moving the pointer with Shift held draws the crosshair itself on the nearest pin or
wire end (measured on a private display, `p2/xshift.tcl`: the pointer's snap point between
two pins, the crosshair's pixels are at the pin nearest the SNAP POINT and none at the snap
point; it jumps when the pointer crosses a snap point with Shift held, not on the press of
Shift alone). Shift+W (and the end of such a wire) now takes THAT pin. Before, the crosshair was drawn on the pin
nearest to the snapped pointer while the wire took the pin nearest to the arrow: between two
pins the wire could start at the one the crosshair was NOT on (row W1 of the suite: the
arrow nearest a resistor's pin, the crosshair on a label's pin; the wire began at the
resistor's pin).
Not changed: with `Draw snap cursor` ON (your setting) the diamond is the aid and both look
from the arrow, as before; without a crosshair, as before.
The alternative: the pin nearest to the arrow, as it was.

### Open N2-8 (issue 2162, Open 7; NOT built): the Shift press while Shift has moved the crosshair onto a pin

Today, before and after: with `Draw snap cursor` OFF, a crosshair drawn and nothing in hand
(or a wire in hand), moving the pointer with Shift held draws the crosshair on the nearest
pin or wire end in view, however far (measured: `p2/xshift.tcl`). A
Shift PRESS then acts at the snapped pointer (it adds the object there to the selection, or
begins the adding rectangle), not at the pin the crosshair is drawn on. So in that one state
the crosshair does not show the position of the press.
Options: (a) leave it (built: nothing changes); (b) the Shift press acts at the pin too:
then Shift+click always adds a pin's owner or a wire end's wire, wherever the pointer is,
and the adding rectangle (Shift and a drag on empty sheet) can never begin while a pin is in
view; (c) do not move the crosshair to the pin on a bare Shift (only while a wire is being
drawn or Shift+W is armed): then the crosshair stays the press's position. (c) changes what
`draw_crosshair()` shows, which this item must not on its own.
With your settings (`Draw snap cursor` ON) the state does not arise.

### Open N2-9 (issue 2162, Open 8; NOT built): the picks of the Calculator, of the results window and of the save and plot prompts read the ARROW

Today, before and after: those picks are written in Tcl and read the raw pointer on purpose
(issue 1303: "the smallest target must be reachable"; `calc::pick_click`, `calc::pick_hover`,
`rdw::pick_click`, the pin test of `ase::ui::sod_click` and `ase::ui::sod_prompt_now`,
`ase::ui::pd_click`). With a crosshair that stands for the pointer the dashed outline of
the schematic editor is at the crosshair while such a pick takes what is under the arrow:
at the places where the two differ (5168 of the 135248 places of the scan of the bench `tb_bandgap` at 1366x768) the pick takes another object than the
outline is on, or nothing.
Options: (a) leave them at the arrow (built: nothing changes); (b) they ask the one position
too. The size of (b): one getter in `src/scheduler.c` (`xschem get action_x`, `action_y` or
the like), the default coordinates of the six procs above, and the rows that pin the raw
pointer (row K13 of `test_rdw_window_1245` greps the text `xschem get mousex]`; the rows of
issue 1303). With (b) a pin or a device terminal off the grid by more than the pick distance
is reached only with a finer snap, which is what issue 1303 chose against.

### Look N2-10 (issue 2162): the right button and a key take what the dashed outline is on

What it does now: with your settings the dashed yellow outline is on the object under the
CROSSHAIR, and Ctrl with the right button and the click after the key `m` take that same
object. Before, those two read the arrow: with the outline on the block and the tip of the
arrow above its edge they took nothing.
Steps:
1. In a terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r12try_n2 && mkdir -p ~/r12try_n2 && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r12try_n2/`
   `./sky130A/run.sh ~/r12try_n2/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close` button.
2. Put the pointer in the narrow empty strip above the top edge of the block `x1` (the
   bandgap block in the left half of the sheet), a little right of the block's top left
   corner, and move it slowly down toward the edge. Stop when the dashed yellow outline
   comes on around the block: the tip of the arrow is then still two or three pixels above
   the edge.
3. Without moving the pointer, hold Ctrl and click the right mouse button: the block is
   selected with the wires and the pins on it. (Before: nothing was selected.) Then move
   the pointer up into the empty strip and click the left mouse button there: nothing is
   selected.
4. Put the pointer back as in step 2 (the outline on, the tip of the arrow above the edge).
   With the pointer over the sheet press the key `m`, then click the left mouse button: the
   block is in hand and follows the pointer. (Before: nothing was picked up.) Press the key
   `Escape`: the block is back where it was, still selected. Click the left mouse button in
   the empty strip: nothing is selected.
5. To leave: File > `Quit Xschem`. If a box `Ask Save` comes up, press `No`. Then in the
   terminal: `rm -rf ~/r12try_n2`

Tried off screen as typed (`p2/start2.sh`, `p2/look2.tcl`, real pointer warps, a press and a
key with their place and time) at 1366x768 and at 1920x1080, the same lines at both: the
outline comes on with the pointer at pixel (300,524) and nothing under the arrow itself;
Ctrl and the right button select 12 objects, the block among them; `Escape` does NOT take
that selection away (a first wording of step 3 said it did), a click 30 pixels above does;
after `m` and the click the block is in hand; after `Escape` it is where it was and the
sheet is not modified. A first step 5 (the key `9` and a click) was taken OUT of the card:
with the outline on the BLOCK the net highlight mode highlights nothing (it acts on nets),
and beside a wire no place was found at this zoom where the outline is on the wire and the
arrow is not. The pick modes are in the suite (rows M1 to M8) and in the walk.

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep -rlE "THE RULING IS STILL THE USER|leave .* for me|I will decide|kept by the
user" doc/claude/issues`, and of the files it names those that also say `crosshair`, `hover`,
`pick mode`, `under the pointer` or `under the cursor`: one, issue 1727 (plot the difference
of two nets, Alt+Shift+D). The choices the user kept there (C1 to C4) are its command, its
prompts on the status line, one shot, its legend: none is the PLACE its pick reads. Its pick
is one of the Tcl picks this part does not turn (card Open N2-9), so nothing kept is built
over. `/usr/bin/grep -rliE 'crosshair|use_cursor_for_selection' doc/claude/issues` (21 files)
read by title: issue 1303 is the one on the place of a pick (the Calculator's and the
results window's picks read the raw pointer: a decision taken and built, not a kept
question, and the reason this part does NOT turn those picks).
`bash tests/headless/owed.sh show` (kept in `p2/logs/owed_show.txt`; it runs with `bash`,
part 1's F8 is the `sh` spelling): no line says `crosshair`; of the lines that say `hover`
one is on this ground, the look debt `hover_on_selected_obj` (the dashed outline over a
SELECTED object, waiting for the user's eyes; not a question on the place, and nothing of it
is changed: the outline is drawn as it was, at the place part 1 gave it).

## Gaps I know of

1. **Not read whole: `doc/claude/TEST_LESSONS.md` and `doc/claude/WIRING.md`.** Read: their
   headings, the ends of the sections part 2 writes into, 2.1 of the wiring paper, and every
   passage a search for the commands and functions of part 2 named (the double click's
   stream, a key-armed move, `xschem setprop`, `xschem undo`, the handle grabs). The rest was
   not read.
2. **The actions were done for real at 5350 places, not at each of the 135248.** The scan
   (the outline against the object under the crosshair) is of every third pixel; the nine
   actions were done at all 5168 places where the raw pointer and the crosshair are on
   different things and at a sample of the others (151 where they agree, 31 empty). Each
   action is compared with the same action done with the pointer ON the crosshair's own
   pixel, not with a rule of its own for "the object it names". The graphs of the sheet
   were to be left out; the probe found none on this bench (its test reads the sheet's file
   for rectangles of layer 2 with `flags=graph`), so no place was left out.
3. **Rows with no red-first of their own**: none of the action rows; the controls and Q1,
   E9, W3 are green on every binary by design. M8 and B4 each hold an action half and a
   control half in ONE row (red on part 1's binary by the action half).
4. **Row D3 and D4 run only on `--nogui`** (on a display the property form of the locked
   device would come up and wait). The site is one line and the row is red on part 1's
   binary there.
5. **No row for**: the flip keys with nothing selected (they share the rotate's pick-up,
   row V3); Shift+W ending a wire already in hand at a pin; the area deselect's first corner
   (unchanged); the select-same-net chord's line in the session log.
6. **The legacy property form's two sites are unreachable and unchanged** (finding F11).
7. **The look card's steps were tried off screen only** (a private Xvfb with openbox, real
   pointer warps): only the user's own screen shows the arrow and the small crosshair
   together.
8. **The motion cost was measured three times** (once on the code before the round, twice
   after), niced, on a machine other sessions also use: two runs of one binary differ by as
   much as the two binaries do.
9. **Not run: the whole regression** (the driver's), anything on the user's own X server,
   and of the list EXTRA one suite on the display and 23 on `--nogui`. Suites outside the lists that stand, under a profile with the
   crosshair, on a place where the arrow and the crosshair are on different things would
   turn as row GQ4 did (finding F14); only the whole regression names them.
10. **Part 1's binary alone never ran a probe under the user's start line**: with the
   scratch workarea's `src` pointing at the folder of links that holds part 1's binary, the
   start stood without a line until its `timeout`, three times (400 s, 60 s, 60 s; the
   third with that folder alone in a folder of its own); the cause was not found. The suite
   ran on that binary on all three arms. The "before" of the walk in the user's form is
   therefore the code before the round (`g11z`), not part 1 alone.

## Findings

Numbered on from part 1's (F1 to F8 above).

### F9 (high for a user with the crosshair; older, made visible by part 1; NOT built): the picks written in Tcl read the arrow while the outline is at the crosshair

`calc::pick_click` and `calc::pick_hover` (the Calculator's pick), `rdw::pick_click` (the
results window's), the pin test of `ase::ui::sod_click` and `ase::ui::sod_prompt_now` (the
save and plot prompts) and `ase::ui::pd_click` (plot the difference of two nets) read
`xschem get mousex` and `mousey`, the raw pointer, on purpose (issue 1303; row K13 of
`test_rdw_window_1245` pins the text). With a crosshair that stands for the pointer the
schematic editor's outline is on the crosshair's object, so at the places where the two
differ (5168 of the 135248 places of the scan of the bench `tb_bandgap` at 1366x768) such a pick takes another object than the outline is on, or none.
Before the round the outline was at the arrow, as these picks are: for them part 1 made a
difference where there was none. Not built: issue 1303 chose the arrow for these picks and
the user's sentence of 10 December is about the schematic editor's own actions; card Open
N2-9 carries the two options and the size of the cure.

### F10 (low; older, beside the item): no hover outline in the deselect mode, nor while a key-armed pick-up waits for its click

`draw_hover()` draws only while nothing is in hand but a selection or a net highlight mode.
In the deselect mode (the key `d`) and after `m`, `c` or a rotate
or flip key with nothing selected, the next click takes the object under the one position
and no outline says which. The same before the round and without a crosshair. Cure: let
`draw_hover()` draw in those two states too (its mask, one line, and rows); not built, it
would show an outline where a session without the crosshair has none today.

### F11 (low; older): two sites of part 1's list are behind a form nothing opens

The Shift click of `handle_button_press()` under `semaphore >= 2` and the loop of
`edit_property()` (`src/editprop.c`) both wait for `edit_symbol_prop_new_sel`, which only
`edit_prop_legacy` (`src/xschem.tcl`) sets; nothing calls that proc
(`/usr/bin/grep -rn edit_prop_legacy src tests`: its definition and comments). Left as they
are: a changed line no hand and no row can reach would be a gap. If the legacy form is ever
wired again, both sites read the raw pointer.

### F12 (low; older, not built): a small crosshair that does NOT stand for the pointer still jumps to the nearest pin on Shift

With `use_cursor_for_selection 0`, the small crosshair and the snap cursor off, Shift draws
the crosshair on the pin nearest to the SNAPPED pointer while a snapped wire takes the pin
nearest to the ARROW (`snapped_wire_from()` asks the crosshair only when it stands for the
pointer). Unchanged on purpose: in that setting nothing may change. One line if wanted.

### F13 (low; older, beside the item, NOT built): the nearest-pin search never offers the second end of a wire whose first end is out of view

`find_closest_net_or_symbol_pin()` (`src/findnet.c`) tests a wire's first end against the
view and, when it is outside, goes on to the next WIRE (`continue`): the second end is never
tested, though it may be in view and nearest. Met by rows W1 and W2 as first written (the
end (80,20) of a wire that begins at (20,20), out of the zoomed view, was never the answer).
It decides where Shift draws the crosshair, where the snap cursor's diamond goes and where a
snapped wire starts, with or without a crosshair. Cure: test each end on its own (four
lines). Not built: it changes a session without the crosshair, and it is not this item's
rule; the rows stand on two pins.

### F14 (medium; a consequence of the rule, the row repaired): a double click with the arrow in a label's box and the crosshair beside it grows from the wire

With the crosshair, where the arrow is inside the box of a label that lies along a wire and
the crosshair is just outside the box, the click took the wire before the round already;
the double click grew from the LABEL (it read the arrow) and now grows from the WIRE, the
object the click took and the outline is on. Row GQ4 of `test_dblclick_connected_grow` (in
both lists) stood on such a place on the display arm and was red; it is moved to a place
where the label is under the crosshair too (`## A row of another suite that the rule
turned`). For a designer: to grow from a label on a wire, the crosshair must be on a snap
point inside the label's box that is not on the wire; when the box holds none, the grow
starts from the wire (and Edit Properties after it goes to the first label of the net, that
suite's stated limit). The whole regression may hold more rows that stand on such a place
under a profile with the crosshair; the lists of this part found this one.

## What the driver must decide

1. **F9 (high for a user with the crosshair): the Tcl picks read the arrow while the outline
   is at the crosshair.** Card Open N2-9 has the options and the size of the cure. Until it
   is ruled, the Calculator's pick, the results window's pick and the save and plot prompts
   take the arrow's object at the places where the two differ.
2. **Card Open N2-8: the Shift press while Shift has moved the crosshair onto a pin** (the
   snap cursor off; not the user's setting). Not built.
3. **F10 (low): no hover outline in the deselect mode nor while a key-armed pick-up waits.**
   One line and rows; it would add an outline for sessions without the crosshair.
4. **F13 (low): the nearest-pin search skips the second end of a wire whose first end is out
   of view.** Four lines; it changes a session without the crosshair.
5. **F14 (medium): the double click grows from what the click took**, also where the
   arrow is in a label's box; a registered suite's row was moved for it. Read the row's new
   place (`tests/headless/test_dblclick_connected_grow.tcl`, LF16 and GQ4) and say if the
   old behaviour at that place was wanted.
6. **The confirm cards**: N2-5 (the handles, built by ruling 2), N2-6 (the rule and its
   limit), N2-7 (the snapped wire), with part 1's N2-2 and N2-3; and the look card Look
   N2-10 beside part 1's Look N2-1.
7. **The join with item K** in `src/callback.c` (`## Join`): no function of K's is touched.

## About my own runs (part 2)

- **Clock** (every time from `date`, MST, 11 December 2026): started 00:51:41. The driver's
  HOLD was set at 00:52:18; the guard let my first build through at 02:01:43 (it printed
  `ok_to_run: waited 1920 s` for the build line, which I had put behind it at 01:29:43;
  before that I waited at the HOLD file itself, reading and writing). Those 69 minutes are
  not counted. Three more waits of the guard for the load (60 s, 60 s, 120 s). The receipt was closed at 03:42 (by `date`): 98 minutes counted (the 37 seconds before the HOLD, and the time from 02:01:43 on less 4 minutes at the guard), of 110.
- **During the HOLD** nothing was built or started: the code of every site, the suite's
  bands, the probes, the quiz questions, the papers and most of this receipt were written,
  and read against part 1's snapshot.
- **One build**, serial, `make -C src` behind the guard, 10 seconds (`p2/logs/make1.log`;
  its one warning, `actions.c:655`, is not in a line of this item). The binary the runs
  used is that build; no C file was edited after it.
- **Every start** of a suite, a probe or xschem was one line behind
  `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3`, one process tree at a
  time, on a private Xvfb or with no display (`env -u DISPLAY AUDIT_DISPLAY=private`),
  through `tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh` from the
  copy's root. Nothing was started on the user's screen. The probes that can grow ran
  under `timeout`; none allocates with its input.
- **Nothing was killed.** Runs that ended at their own `timeout`: three starts of part 1's
  binary under the user's start line that never ran their probe (gap 10; 400 s, 60 s,
  60 s); two runs of a probe of mine that took `exit` away and then raised (`p2/gq4.tcl`
  as first written; 400 s each; the second was queued on the same shell line and could not
  be taken back; the lesson is in `doc/claude/TEST_LESSONS.md`; about 13 minutes of the
  counted time went there); `test_shape_draw_gate` on the display (200 s, as in part 1);
  `test_wave_markers` on the display, in the list EXTRA (200 s) and once more when my own
  script set it beside part 1's binary (400 s; I kept its second run from starting with a
  flag file, `p2/SKIP_PROBES`, read by `p2/probe.sh`, and stopped nothing).
- **Nothing was written outside** `/home/analog/g12n2` and `/home/analog/gbs15/R12/N2/`.
  The user's-form probes ran on a scratch copy of the workarea and a fresh copy of the
  settings under `p2/`, removed after each run; the bench file's md5 after each run is the
  tree's. No schematic of the tree was saved. No sub-agent. No commit, no stash, no reset.
- **Kept in `/home/analog/gbs15/R12/N2/p2/`**: the probes (`same.tcl`, `look2.tcl`,
  `limit2.tcl`, `xshift.tcl`, `arc.tcl`, `gq4_suite.tcl`, `diag.tcl`), the launchers
  (`start.sh`, `start2.sh`, `probe.sh`, `fam.sh`, `chain.sh`, `fin.sh`, `reds.sh`, `cmp.sh`,
  `rows.py`, `lines.sh`, `lists.sh`), part 1's binary (`part1src/`, `p1tree/`, the link
  `xschem_library`), and `logs/`.

# Repair pass (builder's receipt)

After the reader of the whole item (`/home/analog/gbs15/driver/verify12_N22.md`: the wish met,
0 disagreements at 48830 places; findings F1 to F10) and the driver's rulings on them
(`/home/analog/gbs15/R12/rulings12_N22.md`, R1 to R12). Built in `/home/analog/g12n2` on top
of parts 1 and 2, uncommitted. My probes and logs: `/home/analog/gbs15/R12/N2/p2/rp/`
(copies of the reader's `picks.tcl`, `walk.tcl`, `runwalk.sh`, `start.sh` with my paths;
nothing was written in the reader's folder) and `/home/analog/gbs15/R12/N2/p2/logs/`.

## Repair pass

(The pass the driver and the diff call pass 3. Its ruling R1 was NARROWED afterwards by the
last pass, ruling L1: the pin rule of the picks went back to the arrow, so of the six procs
named below three ask the getter today. `## Last pass`, further down, says what stands.)

### What changed, by ruling

- **R1 (BUILT): the picks written in Tcl ask the one position.** ONE getter,
  `xschem get action_pos` (`src/scheduler.c`, under `get`, first letter `a`): a list `x y`,
  what `action_pos()` answers (the crosshair's point when the crosshair stands for the
  pointer, the raw pointer otherwise; each number written as `xschem get mousex` writes it;
  never the snapped pair by itself). The six picks default their coordinates from it:
  `calc::pick_click`, `calc::pick_hover` (`src/calculator.tcl`), `rdw::pick_click`
  (`src/rdw.tcl`), the pin test of `ase::ui::sod_click`, `ase::ui::sod_prompt_now`,
  `ase::ui::pd_click` (`src/ase_window.tcl`). What each of them read beside it (the snapped
  pair for the prompt's wire and source pick and for the Calculator's on-copper wording) is
  as it was.
  Rows: `test_rdw_window_1245` P3 (the getter answers a pair), K13 turned (the text
  `xschem get action_pos]` in `rdw::pick_click`, neither older spelling), K13b new, the
  behaviour row on issue 1303's own sheet (the shipped `cmos_inv.sch`, a pixel found at run
  time whose own point is on one device and whose grid point is on another: no crosshair,
  the device under the arrow; a crosshair that stands for the pointer, the device at the
  crosshair; a small crosshair an action does not follow, the device under the arrow).
  That suite is in NO list (issue 1655), so the same behaviour is also row C3 of the
  registered `test_rdw_keys_1245` (display, real motion, the default path), and the six
  procs are pinned in the item's own registered suite: rows I1 (the getter on four crosshair
  settings) and I2 (each of the six bodies asks it and reads no pointer pair by itself).
  Of the suites the reader names, only K13 pinned the old TEXT; the rows of
  `test_calc_pick`, `test_ase_terminal_pick_1724`, `test_ase_plot_difference_1727`,
  `test_sod_pick_no_select_0204`, `test_pin_marker_1724` and the other rows of the two
  results window suites run with no crosshair, where the getter answers the raw pointer:
  they pass UNCHANGED, which is the proof that issue 1303's cure holds without the
  crosshair. In them only prose was turned (two sentences of `test_calc_pick.tcl`, one
  comment of `test_rdw_keys_1245.tcl`).
  The reader's table, turned (`rp/picks.tcl`: the coordinates each hit test is called with
  are what the pick's own proc body reads in the tree it runs on), in the user's form at
  1366x768, every fifth pixel, 48830 places, 1943 where the arrow and the crosshair are on
  different things:

  | pick | the reader's After (before this pass) | after this pass, with the crosshair | crosshair off: this copy | crosshair off: the code before the round |
  |---|---|---|---|---|
  | Calculator: object / net / class | 1943 / 443 / 1785 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
  | plot difference: object / net | 1943 / 443 | 0 / 0 | 0 / 0 | 0 / 0 |
  | results window: device | 1074 | 0 | 0 | 0 |
  | save and plot prompt: object / net / pin test | 0 / 0 / 76 | 0 / 0 / 0 | 1943 / 443 / 0 | 1943 / 443 / 0 |

  With the crosshair off the counts and the ten places printed are the same on this copy
  and on `/home/analog/g11z` (`rp/logs/picks_new_nocross.txt`, `rp/logs/picks_old_nocross.txt`;
  the prompt's 1943 / 443 there is its wire pick at the snapped pointer against an outline
  at the arrow: older than the round, not touched). Log with the crosshair:
  `rp/logs/picks_new.txt`.
- **R2 (BUILT): the block at the end of `callback()` asks `action_follows_crosshair()`.**
  A small crosshair that does not stand for the pointer is left where it was after a key
  that changes the view or the snap, as before the round. Row K6 (red on the binary before
  the pass). Rows K1, K3, K4, K5 keep their settings. The reader's walk (`rp/walk.tcl`,
  `rp/runwalk.sh`, mode `xhair_ucs0`, 300 steps, 602 lines) run twice on `/home/analog/g11z`
  and twice on this copy: the 5 view-key lines that differed in the reader's records are
  the same on both trees. What still differs between a g11z record and a record of this
  copy is 1 line (first pair) and 3 lines (second pair), each only in the field `at=` (the
  snapped place read after the step) of a click, a Shift click or a key step, never of a
  view key; the same field differs in 4 lines between the two runs of g11z's OWN binary
  and in 6 between the reader's g11z record and mine, so it is not a difference of the
  trees (my two runs of this copy are byte-identical). With that field set aside: 0 lines
  differ in both pairs (the reader's pair: 5). The `stock` mode, once on each tree: 0 lines
  with the field set aside, 2 with it.
- **R3 (BUILT, narrower than the two lines ruled; see "no ruling asked for").** The
  release's two re-selects in `handle_button_release()` ask the place of the PRESS
  (`action_pos_of()` of `mx_save`, `my_save`) when the crosshair stands for the pointer.
  Rows U3 (the kiss stub given up after the undo list moved, the pointer moved one pixel
  with the button down across the middle between two snap rows) and U4 (Ctrl and a click on
  a launcher, the same pixel of motion): both red on the binary before the pass, where the
  release looked one snap step away and found nothing. U5 is the control without the
  crosshair.
- **R4 (nothing in the code).** Card Confirm N2-5 rewritten (below). Rows O0, O1, O2 of
  the suite pin what is built on the reader's band H4 (a free wire whose end lies 5 units
  off the grid, the wire selected, the pointer exactly on the end, a drag of 30 units: with
  the crosshair the wire is moved whole; without it the end is stretched and the other end
  stays). Both green on the binary before the pass too (the row pins, it does not repair).
  One paragraph in issue 2162's Limits, with the reader's counts as counts.
- **R5 (nothing in the code).** Card Confirm N2-11 with typed look steps (below), rehearsed
  at 1366x768. Rows GQ4b and GQ4c of `test_dblclick_connected_grow` stand on the place row
  GQ4 stood on before part 2 moved it: with the profile's crosshair the three double clicks
  grow from what the crosshair is on (on the display arm: the wire; Edit Properties then
  opens the net's first label), without the crosshair from the label under the arrow, as
  before. GQ4b says in its name which of the two it met, and prints `skip:` where the
  crosshair is on neither.
- **R9 (BUILT).** The comment over the `mousex` branch of `src/scheduler.c`, the comment of
  section P and of K13 in `test_rdw_window_1245.tcl`, the comments beside `rdw::pick_click`
  and `calc::pick_click` (and the Calculator's paragraph about which pair decides) say what
  a click asks now; no line number is left in any of them. The receipt's "nothing" sentence
  (part 2) and part 1's point 3 carry a note that R2 made them true; the `## Join` line
  about the keys names `u`, `m`, `Escape` and `q`.
- **R10 (BUILT).** Three rows and their controls in `test_action_pos_2162`: band O (the
  reader's band H4, above); band X, row X1 (display): a second tab on another sheet has its
  own position, a click there takes what that tab's outline is on, and back on the first
  tab the position is the first tab's own with nothing selected; band Y, rows Y0 to Y2:
  every line of `src/cadence_style_rc` that sets a variable to a number is applied (the
  profile turns the crosshair on by itself), then the click beside a wire, the click with
  the crosshair on nothing, and the grab of a free wire end.
- **R11 (cards).** `## Cards` at the end of this file is the complete list in its final
  wording. Look N2-1 and Look N2-10 were typed once more as written at 1366x768 in the
  user's form after the pass (`p2/start2.sh` with part 1's `look.tcl` and `p2/look2.tcl`;
  logs `p2/logs/look1_rp.txt`, `p2/logs/look10_rp.txt`): every step does what its card
  says; N2-10's record is the one of part 2. The pass changes nothing either card shows
  (the user's crosshair stands for the pointer; neither card presses a Tcl pick).
- **The receipt's `## Join`** (part 2's, the one written for both parts) names R6's defect
  for items C, D and E and the three Tcl files the pass touches. **Issue 2162's Limits**
  say R7's pin case with the reader's counts and R4's sentence; its Open list has 10 items
  (stamp `open=10`), `tclsh tests/headless/issue_stamp.tcl` says `ok (0 problems)`.

### What is not done

- R6 (the session log's line for a pick-up after `m`, the four clicks with no line), R7
  (the outline does not show the pin a press would take), R8 (the Cadence profile's release
  without a crosshair), R12 (the older reds): not this pass's, as ruled. R6 and R7 have
  their cards below; R8 is card Open N2-4.
- The other option of card Confirm N2-5 (a handle inside the crosshair's own snap cell is
  taken from that snap point) is offered, not built.
- No behaviour row WITH the crosshair on the own fixtures of the Calculator's pick, of the
  save and plot prompt and of plot difference: for those three the proof is row I2 (the
  text of the proc), row I1 (the getter) and the table above (their own hit tests at the
  getter's place, 0 of 1943). The results window has its behaviour rows (K13b, C3).
- The form of card N2-11's last step was not read from the screen in the rehearsal (which
  object's properties the key `q` hands to the form was; the form's title and its `Cancel`
  button are read in `edit_prop` of `src/xschem.tcl`). A try to read the real form stood
  until its run's own `timeout` (240 s): the form's wait nested inside my probe's wait. The
  step was taken out of the probe.
- No new tip-of-the-day question: `crosshair-is-the-position` says "the pick modes" and
  stays true; `test_startup_quiz` passes unchanged.
- No lesson added to `doc/claude/TEST_LESSONS.md` in this pass, and `CLAUDE.md` is not
  touched.
- Not run: the whole regression (the driver's), the cards at 1920x1080, anything on the
  user's own screen or on `:0`.

### The runs, with their counts

Every start behind `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3`, one
process tree at a time, `env -u DISPLAY AUDIT_DISPLAY=private` through
`tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh`. The guard never held a
start (every `waited:` is 0 s; no HOLD file was met).

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `make -C src` (serial), twice | rc 0, no warning line; the second time nothing to do | | |
| `test_action_pos_2162` (before the pass: 71 / 81 / 83) | PASS 83 | PASS 94 | PASS 96 |
| the same file on the binary before the pass (`p2/p2tree`) | 4 FAILED: K6, U3, U4, I1 | 5 FAILED: K6, U3, U4, X1, I1 | |
| `test_dblclick_connected_grow` (before: 144 / 186 / 190) | PASS 144 | PASS 188 | PASS 192 |
| `test_rdw_window_1245` (in no list) | PASS 216 | 1 FAILED of 274: HT5 | |
| `test_rdw_keys_1245` (`dcases`) | | PASS 107 | |
| `test_calc_pick` (`dcases`) | | PASS 177 | |
| `test_ase_terminal_pick_1724` (both lists) | PASS 272 | PASS 272 | |
| `test_ase_plot_difference_1727` (both lists) | PASS 53 | PASS 209 | |
| `test_sod_pick_no_select_0204` (`dcases`) | | PASS 75 | |
| `test_pin_marker_1724` (both lists) | PASS 81 | PASS 151 | |
| the pick family, 25 suites (the 6 files named `*pick*` and the 19 other suites of my list `PICK`) | 18 PASS, 6 SKIP (they need a display), 1 NORESULT | | |
| `test_startup_quiz` | PASS 641 | PASS 726 | |
| `test_issue_stamp` | PASS 102 | PASS 102 | |
| `test_home_isolation`, `test_registered_banner_1626`, `test_no_untitled_litter` | PASS 123, 10, 21 | PASS 123, 10, 21 | |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` | | |

- **A session without the crosshair, after the pass**: part 2's walk in the user's form at
  1366x768 with the crosshair off (`p2/same.tcl`, `NOCROSS=1`: 613 places, nine actions done
  for real at each, 5740 lines of what each left) run on the code before the round
  (`/home/analog/g11z`) and on this copy: the two records are byte-identical
  (`p2/rp/logs/dump_rp_old.txt`, `p2/rp/logs/dump_rp.txt`). The reader's `stock` walk and
  the picks table with the crosshair off say the same (above).
- On the binary before the pass, X1 and I1 are red because they ask the getter that binary
  does not have; K6, U3 and U4 are the rows of R2 and R3. The other new rows (O0 to O2, Y0
  to Y2, U5, I2) are green there: they pin what was built already.
- **Red, and older than the pass**: row HT5 of `test_rdw_window_1245` on the display arm
  (the same line in part 2's record on this copy and on part 1's binary; the suite is in no
  list); `test_select_at` NORESULT on `--nogui` (the same verdict in my three earlier
  records).
- My own reds on the way, repaired before these runs: row C3 as first written (a second
  press at one pixel, then an event pump between the motion and the pick, which let a
  layout event overwrite the engine's pair, issue 1659: the row now pumps first and calls
  the default path itself); row Y2's reading of the stretched wire.

### What the closing reader should press

- **The six picks with the crosshair on**, each at a place where the arrow and the crosshair
  are on different things: the Calculator's pick armed for a net and for a current (its
  prompt's words while hovering are worked out from the same place and kept per place: with
  the crosshair they change when the crosshair jumps, not while the arrow moves inside a
  grid cell); the results window's pick; the save and plot prompt beside a device pin; plot
  difference, first and second net. Then the same with `use_cursor_for_selection 0` and
  with the crosshair off: the arrow decides.
- **A pick armed while the pointer is over the Waveform Viewer's canvas or a graph**: the
  getter answers the raw pointer on a canvas that does not snap.
- **R2**: the small crosshair with `use_cursor_for_selection 0`, then `f`, an arrow key,
  Alt+Up: the crosshair stays on its old place until the pointer moves, as before the round;
  with `use_cursor_for_selection 1` it comes under the pointer.
- **R3**: with the crosshair, a click on a device whose pin lies on another's pin, the hand
  not quite still (one or two pixels with the button down) at the edge of a grid cell; Ctrl
  and a click on a launcher the same way; both also in a second window.
- **Row K13b** on a font or a view where no pixel within 40 of the filed point has its own
  point and its grid point on two different devices: the row then FAILS (it does not skip).
- **Card N2-11's steps** on the real screen, with the form of its last step.
- **Interleavings not descended**: a Tcl pick armed, then a view key (R2's block) before
  the click; two windows, a pick armed in one and the pointer handed to the other.

### What changed that no ruling asked for

1. **R3 is guarded.** The ruling's two lines alone would have moved the re-select of a
   session WITHOUT the crosshair from the release's pixel to the press's pixel (at most two
   pixels apart: the drag threshold). The standing rule is that such a session sees no
   change at all, so there the release reads the pointer where it is, as before; only with a
   crosshair that stands for the pointer does it ask the press's place.
2. The results window's refusal sentence, for a build that cannot answer the getter, now
   reads "cannot report the position a click acts at" (it named the un-snapped pair).
3. Rows beyond the ones named: P3 and C3 (the registered sibling, because
   `test_rdw_window_1245` gates nothing), K6 (R2), U3 to U5 (R3), I1 and I2 (the six procs
   pinned where T1 runs), GQ4c (the control of R5's row), O0 (the view the band needs).
4. Two more comment sentences in `src/calculator.tcl` and `src/rdw.tcl` ("the click reads
   the engine's ... pair") and three in the test files named above.
5. The two older `## Cards` headings of this file are renamed (`## Cards of part 1
   (superseded)`, `## Cards of part 2 (superseded)`) so that one heading `## Cards` is left.
6. Issue 2162: stamp `open=8` to `open=10`; its "What asks it" names the six picks and says
   that the release asks the press's place.
7. Three papers that said the Tcl picks read the raw pointer, or that the release reads the
   position, follow the code: one sentence in `doc/claude/specs/ase_l.md`, one in
   `doc/claude/code_analysis/hover_highlight_decision.md`, the bullet of
   `doc/claude/WIRING.md` 2.1.

### Files changed by the pass (`git status --short` of the copy: 24 lines, 21 `M` and 3 `??`)

`src/callback.c`, `src/scheduler.c`, `src/calculator.tcl`, `src/rdw.tcl`,
`src/ase_window.tcl`; `tests/headless/test_action_pos_2162.tcl`,
`tests/headless/test_dblclick_connected_grow.tcl`, `tests/headless/test_rdw_window_1245.tcl`,
`tests/headless/test_rdw_keys_1245.tcl`, `tests/headless/test_calc_pick.tcl` (prose only);
`doc/claude/issues/2162-...md`, `doc/claude/WIRING.md` (the bullet of 2.1: the release asks
the press's place; an end off the grid), `doc/claude/code_analysis/hover_highlight_decision.md`
and `doc/claude/specs/ase_l.md` (one sentence each: the Tcl picks ask the getter); this
receipt. New against part 2 in the status: the three Tcl sources, the three other suites and
`doc/claude/specs/ase_l.md`. The binary before the pass is kept at
`/home/analog/gbs15/R12/N2/p2/p2tree/src/xschem` (md5 `95625bfccdfe...`).

### About my own runs

- Clock by `date`: the pass began at 05:01:09 MST on 11 December 2026 and this section was
  closed at 05:47 MST (46 minutes); the limit was 100 minutes. Guard waits: 0 s.
- One run of mine stood until its own `timeout` (240 s): the try to read the real form of
  card N2-11 (above). No process of it was left; I signalled nothing.
- The harness moved two of my foreground waits into the background (a bounded loop that
  waited for a chain's last line, and the stood run above); each ended by itself.
- All runs of the pass were chains of one process tree after another, each start behind the
  guard: `p2/rp/logs/chain1.out` to `chain4.out` say what ran in which order.

## Last pass

After the closing reader (`/home/analog/gbs15/driver/verify12_N2c.md`, findings F1 to F7:
the repair pass holds but at one pick) and the driver's rulings on it
(`/home/analog/gbs15/R12/rulings12_N2c.md`, L1 to L7). In `/home/analog/g12n2`, uncommitted.
Probes and logs of this pass: `/home/analog/gbs15/R12/N2/p2/rp/c/` (copies of the closing
reader's `sodreal.tcl`, `pinflip.tcl`, `picks3.tcl` and `start.sh` with my paths; nothing was
written in the reader's folder) and `/home/analog/gbs15/R12/N2/p2/logs/`.

### What changed, by ruling

- **L1 (BUILT): the pin rule is back at the arrow.** Every caller of
  `ase::ui::sod_terminal_at` hands it the raw pointer, with or without a crosshair:
  `ase::ui::sod_click` (its pin test), `ase::ui::sod_prompt_now` (its words) and
  `calc::pick_hover` (its words) have the CODE of the code before the round again (their
  bodies, comments set aside, are the same lines as in `/home/analog/g11z`);
  `calc::pick_click` keeps the getter for its object and its net and hands the raw pointer
  (or the point passed) to `calc::pick_imeasure`, which asks the pin rule. The comments at
  the four places say why (a pin lies on a snap point; at the crosshair every click on a
  wire's end at a device would be that pin); none carries a line number.
  The closing reader's probes on the copy after the change, in the user's form at 1366x768:
  `sodreal.tcl` (the prompt's own click driven for real at the 160 places where the pin
  rule answers differently at the arrow and at the crosshair, and at 40 others): the words
  and the kind of what is queued are the same with the crosshair and with the crosshair off
  at all 200 places; at the 160 the kinds are a pin's current 20, another current 54,
  nothing 19, a voltage 67, which are the counts of the code before the round
  (`rp/c/logs/sodreal_A.txt`). `pinflip.tcl` asks the rule itself at both points, so its
  table is the geometry's and reads as before (the same answer at 48670 places, a pin only
  at the crosshair at 140, only at the arrow at 16, another pin at 4): what changed is that
  no pick hands it the crosshair's point any more. `picks3.tcl` (what each pick hands to
  its hit test on its default path, 48830 places): the Calculator's click, the results
  window's click and plot difference at the crosshair's point at all 48830; the
  Calculator's words, the prompt's pin test and the prompt's words at the arrow at all
  48830 (`rp/c/logs/picks3_A.txt`). My turned table (`rp/picks.tcl`, 1943 places): object
  and net 0 for the Calculator, the results window, the prompt and plot difference; the
  prompt's pin test 76 again, which is the first reader's count and is what "a pin where
  the arrow is on it" means (`rp/logs/picks_last.txt`).
  Papers: card Confirm N2-9 rewritten (the other option offered with the closing reader's
  counts, not built); card Open N2-12 gains its sentence; the sentence of
  `doc/claude/specs/ase_l.md` has its old reason back, beside the new rule; issue 2162
  ("What asks it", Limits, Open 8 and 10) and
  `doc/claude/code_analysis/hover_highlight_decision.md` say the same.
- **L2 (papers).** "Ctrl and a rectangle around the end" in card Confirm N2-5, in issue
  2162's Limits and in `doc/claude/WIRING.md` 2.1, each with the reason (a plain rectangle
  takes nothing or the whole wire).
- **L3 (BUILT; a helper of five statements and two calls in `src/callback.c`).** After Ctrl
  and a click on a launcher, `launcher_off_at_press()` asks the PRESS's place once more
  when the launcher is still the one thing selected and a crosshair stands for the pointer:
  the launcher is not left selected after a pixel or two of motion. Nothing is done without
  such a crosshair, nor when the launcher's command left another window in front. Both
  click roads call it (the Cadence-style one and the stock one: the stock one had the same
  fault). Row U4 reads the selection after the release; row U6 is the same click in the
  stock interface. Both are red on the binary before this pass (the command ran once and
  the wire stayed selected).
- **L4 (card).** Step 4 of card Confirm N2-11 quotes the form as the closing reader read it
  from the screen: the heading `LA — devices/lab_pin`, the fields `Name` `LA` and `lab`
  `NA`, `1 of 3` between `◀ Prev` and `Next ▶`; before: `LC — devices/lab_pin`, `3 of 3`.
- **L5 (rows; inside its 20 minutes).** ONE registered behaviour band for the picks, by the
  closing reader's method (stand-ins at the hit tests' callees, each pick called for real on
  its default path): rows I3 (a crosshair that stands for the pointer: the Calculator's
  click, the results window's click and plot difference hand the crosshair's point to the
  test of their object or net; the Calculator's current pick and its words, the prompt's
  click and its words hand the arrow to the pin rule) and I4 (no crosshair, and a small one
  an action does not follow: the arrow, all seven) of `test_action_pos_2162`, at 336 places
  of the fixture, on both arms. Row I2 (text) stays beside them, turned to the new truth:
  three procs ask the getter, the pointer pair is read only where the pin rule is asked.
  K13b's title says what the row reads (the pick's answer and the getter, not the outline).
  GQ4b: a comment says which branch a display pins; and one row more, GQ4d, stands on a
  place that does not move with the font (6 units left of the label's pin, 4 above the
  wire), so R5's answer is pinned on every arm that runs the band.
- **L6 (papers).** Issue 1300 carries the results window's sentence as it reads now and
  what makes it fire (the old quote stays as filed; the file is in the stamp baseline and
  needs no stamp line); the comment over `rdw::pick_click` has its sentence whole again;
  `## Join` names by letter who shares `src/scheduler.c` (C, E and the merge) and
  `src/ase_window.tcl` (H, J, K, G); card Open N2-8 carries the driver's recommendation
  (leave it).
- **L7**: accepted by the driver; nothing built.

### What is not done

- The other option of card Confirm N2-9 (the pin at the crosshair too): offered, not built.
- Row I3 was not seen red on a binary: it is red by construction on the Tcl of the repair
  pass (there three of its seven hand-ons were the crosshair's point; the closing reader's
  `picks3.tcl` measured exactly that), and that Tcl is no longer on disk beside a binary.
- `pinflip.tcl` cannot "give the kinds of the code before the round": it never calls a
  pick. What the ruling asks of it is shown by `sodreal.tcl` and `picks3.tcl` above.
- No new tip-of-the-day question, no lesson in `doc/claude/TEST_LESSONS.md`; `CLAUDE.md` is
  not touched. Not run: the whole regression, anything on the user's screen.

### The runs, with their counts

Every start behind `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3`, one
process tree at a time, `env -u DISPLAY AUDIT_DISPLAY=private`, every probe under a
`timeout`. The guard never held a start (every `waited:` is 0 s; no HOLD file was met).

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `make -C src` (serial) after the C change, and once more | rc 0, no warning line; the second time nothing to do | | |
| `test_action_pos_2162` (after the repair pass: 83 / 94 / 96) | PASS 86 | PASS 97 | PASS 99 |
| the same file on the binary before this pass (`p2/p3tree`) | 2 FAILED: U4, U6 | | |
| `test_dblclick_connected_grow` (after the repair pass: 144 / 188 / 192) | PASS 144 | PASS 189 | PASS 193 |
| `test_rdw_keys_1245` (`dcases`) | | PASS 107 | |
| `test_calc_pick` (`dcases`) | | PASS 177 | |
| `test_ase_terminal_pick_1724` (both lists) | PASS 272 | PASS 272 | |
| `test_ase_plot_difference_1727` (both lists) | PASS 53 | PASS 209 | |
| `test_sod_pick_no_select_0204` (`dcases`) | | PASS 75 | |
| `test_pin_marker_1724` (both lists) | PASS 81 | PASS 151 | |
| `test_rdw_window_1245` (in no list; K13b's title) | PASS 216 | 1 FAILED of 274: HT5 | |
| `test_startup_quiz` | PASS 641 | PASS 726 | |
| `test_issue_stamp` | PASS 102 | PASS 102 | |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` | | |

- The closing reader's probes and my table, in the user's form at 1366x768: under L1 above.
- **A session without the crosshair, after this pass**: part 2's walk with the crosshair off
  (613 places, nine actions done for real at each, 5740 lines) on this copy is byte-identical
  to the record of the code before the round (`p2/rp/logs/dump_lp.txt`,
  `p2/rp/logs/dump_rp_old.txt`). Row I4 says the same of the seven hand-ons of the picks.
- **Red, and older than the round's passes**: row HT5 of `test_rdw_window_1245` on the
  display arm (the suite is in no list), as in the repair pass's runs. Nothing else.
- My own red on the way: rows I3 and I4 as first written used a name the suite already
  holds as a plain variable; renamed, then green.

### What changed that no ruling asked for

1. Row U6 (the stock interface) and the second call of the helper there: the same fault
   on the other click road.
2. Row GQ4d (L5 asked for a fixture line or a comment: this is a comment and one row).
3. `doc/claude/code_analysis/hover_highlight_decision.md` and issue 2162 follow L1 (the
   ruling names the card, the spec sentence and the comments).
4. A note at the head of `## Repair pass` that L1 narrowed its R1.

### About my own runs

- Clock by `date`: the pass began at 06:27:25 MST on 11 December 2026 and this section was
  closed at 06:41 MST; the limit was 55 minutes. Guard waits: 0 s. L5 took about 6 minutes.
- No run stood; nothing was signalled. The runs were chains of one process tree after
  another (`p2/rp/c/logs/chainL.out`, `p2/rp/logs/chainM.out`, `p2/rp/logs/chainN.out`).
- `git status --short` of the copy: 25 lines (22 `M`, 3 `??`); new against the repair pass:
  `doc/claude/issues/1300-...md`. Changed in this pass: `src/callback.c`,
  `src/calculator.tcl`, `src/ase_window.tcl`, `src/rdw.tcl` (a comment);
  `tests/headless/test_action_pos_2162.tcl`, `tests/headless/test_dblclick_connected_grow.tcl`,
  `tests/headless/test_rdw_window_1245.tcl` (a title and a comment); issues 2162 and 1300,
  `doc/claude/WIRING.md`, `doc/claude/specs/ase_l.md`,
  `doc/claude/code_analysis/hover_highlight_decision.md`; this receipt. The binary before
  this pass is kept at `/home/analog/gbs15/R12/N2/p2/p3tree/src/xschem`.

## Cards

The complete list after the repair pass and the last pass, each card in its final wording
(the driver's rulings R11 and L1 to L6). Look: N2-1, N2-10. Confirm: N2-2, N2-3, N2-5, N2-6, N2-7, N2-9, N2-11. Open: N2-4, N2-8,
N2-12. Defect of the session log: N2-13. Typed as the user types them (COMMON.md, point 70).
The two look cards and the steps of N2-11 were tried off screen as written at 1366x768 after
the pass, with a copy of the user's settings, real pointer warps, and presses and keys that
carry their place and time (`p2/start2.sh` with part 1's `look.tcl` and with `p2/look2.tcl`;
`p2/rp/start3.sh` with `p2/rp/n11b.tcl`; logs `p2/logs/look1_rp.txt`, `p2/logs/look10_rp.txt`,
`p2/rp/logs/n11b.txt`, `p2/rp/logs/n11b_nocross.txt`; the tree's `git status` is the same
before and after each).

### Look N2-1 (issue 2162): the dashed hover outline is on what a press takes (only your own screen shows the arrow and the crosshair together)

What it does now: with your settings (the small crosshair, `use_cursor_for_selection 1`) the
dashed yellow outline goes around the object under the CROSSHAIR, which is the object a
press takes. Before, it went around the object under the arrow: beside an object the
outline showed nothing while a press and drag moved the object with its wires.
Steps:
1. In a terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r12try_n2 && mkdir -p ~/r12try_n2 && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r12try_n2/`
   `./sky130A/run.sh ~/r12try_n2/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close` button.
2. Put the pointer in the narrow empty strip between the help text `Select one or more
   graphs ...` and the top edge of the block `x1` under it (the bandgap block in the left
   half of the sheet), a little right of the block's top left corner. No dashed outline is
   on.
3. Move the pointer slowly down toward the block's top edge. When the small square
   crosshair jumps onto the grid row just inside the edge, the dashed yellow outline comes
   on around the whole block; the tip of the arrow is then still two or three pixels above
   the edge. (Before: the outline came on only when the tip of the arrow reached the
   edge.)
4. With the outline on, hold the left mouse button, drag up and to the right, let go: the
   block moves with its wires. With the pointer over the sheet press the key `u`: the
   block is back where it was.
5. Put the pointer back as in step 3, then move it up a pixel or two until the outline
   goes off. Hold the left mouse button and drag: a selection rectangle is drawn, and
   nothing moves. Let go. (Before: at that place no outline was on and the drag moved the
   block with its wires. This is the complaint.)
6. To leave: File > `Quit Xschem`. A box `Ask Save` comes up, `Schematic "tb_bandgap.sch"
   has unsaved changes. Save changes before quitting?`: press `No`. Then in the terminal:
   `rm -rf ~/r12try_n2`

### Look N2-10 (issue 2162): the right button and a key take what the dashed outline is on

What it does now: with your settings the dashed yellow outline is on the object under the
CROSSHAIR, and Ctrl with the right button and the click after the key `m` take that same
object. Before, those two read the arrow: with the outline on the block and the tip of the
arrow above its edge they took nothing.
Steps:
1. In a terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r12try_n2 && mkdir -p ~/r12try_n2 && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r12try_n2/`
   `./sky130A/run.sh ~/r12try_n2/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close` button.
2. Put the pointer in the narrow empty strip above the top edge of the block `x1` (the
   bandgap block in the left half of the sheet), a little right of the block's top left
   corner, and move it slowly down toward the edge. Stop when the dashed yellow outline
   comes on around the block: the tip of the arrow is then still two or three pixels above
   the edge.
3. Without moving the pointer, hold Ctrl and click the right mouse button: the block is
   selected with the wires and the pins on it. (Before: nothing was selected.) Then move
   the pointer up into the empty strip and click the left mouse button there: nothing is
   selected.
4. Put the pointer back as in step 2 (the outline on, the tip of the arrow above the edge).
   With the pointer over the sheet press the key `m`, then click the left mouse button: the
   block is in hand and follows the pointer. (Before: nothing was picked up.) Press the key
   `Escape`: the block is back where it was, still selected. Click the left mouse button in
   the empty strip: nothing is selected.
5. To leave: File > `Quit Xschem`. If a box `Ask Save` comes up, press `No`. Then in the
   terminal: `rm -rf ~/r12try_n2`

Tried off screen as typed (`p2/start2.sh`, `p2/look2.tcl`, real pointer warps, a press and a
key with their place and time) at 1366x768 and at 1920x1080, the same lines at both: the
outline comes on with the pointer at pixel (300,524) and nothing under the arrow itself;
Ctrl and the right button select 12 objects, the block among them; `Escape` does NOT take
that selection away (a first wording of step 3 said it did), a click 30 pixels above does;
after `m` and the click the block is in hand; after `Escape` it is where it was and the
sheet is not modified. A first step 5 (the key `9` and a click) was taken OUT of the card:
with the outline on the BLOCK the net highlight mode highlights nothing (it acts on nets),
and beside a wire no place was found at this zoom where the outline is on the wire and the
arrow is not. The pick modes are in the suite (rows M1 to M8) and in the walk.

### Confirm N2-2 (issue 2162, Open 1): a press looks for a PIN under the crosshair too

What it does now: with pin selection on and the crosshair standing for the pointer, the
press that begins a wire from a pin (or selects the pin on a click, or adds it with Shift)
tests the crosshair's place, as the object pick of the same press always did. Before, it
tested the arrow: with the crosshair on nothing and the arrow within the pick distance of a
pin, a press and drag meant as a rectangle began a wire from that pin (measured on your
bench: 6 of 6 such places tried).
What you lose: a pin that lies off the grid, farther than the pick distance (12 pixels
times the display scaling) from every snap point, is not taken by a press any more until
the snap is made finer (Alt+Down) or the view wider. `doc/claude/specs/pin_selection.md`
4.1 said the arrow on purpose, for such pins. Measured on your bench and its block: at the
snap of 10 you work with, and at 5, no pin is out of a click's reach at any zoom tried (up
to 8 times closer than the sheet opens). After one Alt+Up (snap 20): 12 of the bench's 29
pins from 2 times closer on, 75 of the block's 117 pins from 4 times closer on.
The alternative: the pin stays under the arrow (then the outline and the object are at the
crosshair and the pin is not).

### Confirm N2-3 (issue 2162, Open 4): after a key that changes the view or the snap, a crosshair that stands for the pointer is under the pointer at once

What it does now: while a crosshair that stands for the pointer is drawn (your settings: the
small crosshair with `use_cursor_for_selection 1`; or the full-size crosshair) and nothing is
in hand, a key or a wheel step that changes the view (`f`, the arrow keys) or the snap
(Alt+Up, Alt+Down) brings the crosshair, the hover outline and the fly-lines to the
pointer's place in the new view at once. Before, the crosshair stayed on the old place of
the sheet, which the new view shows somewhere else, until the pointer moved; a click with no
motion in between acted at the pointer while the crosshair stood elsewhere. Measured in your
form at 1366x768: before, after `f` from a zoomed view, after the Right or the Up key and
after Alt+Up no crosshair was drawn at the pointer's grid point; now one is, after each.
Not changed: without a crosshair, and with a small crosshair that does NOT stand for the
pointer (`use_cursor_for_selection 0`), nothing is brought up to date before the next event,
as before the round (a scripted walk of 300 steps in such a session writes the same lines on
the code before the round and on this one at every view key); with a wire, a move or a
rectangle in hand, as before.
The alternative: leave it until the pointer moves (take the block at the end of
`callback()` out; rows K1, K3, K4, K5 of the suite go with it).

### Confirm N2-5 (issue 2162, Open 3): a handle is taken where the CROSSHAIR is on it; with the arrow on a wire end that lies off the grid, the press moves the wire

What it does now: with the crosshair standing for the pointer, which handle of the taken
object is pressed (a wire or line end, a box corner or edge, an arc end, a polygon point, a
curve's control point) is tested at the crosshair. With the crosshair on a free wire end the
press always grabs the end, wherever the arrow is inside the grid cell. Before, the test
read the arrow, within 7.4 pixels of the handle: with the crosshair exactly on the end, the
arrow 19 pixels from it began a NEW wire.
What happens at an end that lies OFF the snap grid: the crosshair cannot stand on it. With
the wire selected and the tip of the arrow exactly on such an end, the press takes the WIRE
the crosshair is on and a drag moves that wire whole; the end is not stretched. Before the
round the end followed the arrow. Measured: a wire whose end lies 5 units off the grid, one
snap step 20 pixels wide, the wire selected, the arrow on the end, a drag to the right:
before the round a new segment ran from the end; now the whole wire stands 30 units to the
right. Closer in (one snap step 65 pixels wide) the end could not be pressed at the snap of
10 before the round either.
How the end is reached: Alt+Down (the finer snap: at 5 the crosshair stands on such an end
and the press grabs it), or Ctrl held and a rectangle dragged around the end (a plain
rectangle takes nothing, or the whole wire; so it did before the round).
How many such ends your own sheets hold (counted over them): wire ends off the 10 grid, 998
of 25944, in 75 of 241 sheets; 969 of the 998 lie on the 5 grid.
The other option, offered and NOT built: a handle that lies inside the crosshair's own snap
cell is taken from that snap point (the crosshair beside the end grabs the end though it
does not stand on it). One snap point then answers for the wire and for an end beside it.
The alternative to the card as a whole: the arrow, as it was (rows E1, E3 to E7 and O1 of
the suite go with it).

### Confirm N2-6 (issue 2162, Open 5): the rule, and what it cannot reach

The rule built: in the schematic editor, when a crosshair is drawn and stands for the
pointer (your settings: the small crosshair with `use_cursor_for_selection 1`; or the
full-size crosshair), EVERY press, pick mode and key that asks "what is under the cursor"
asks the crosshair's place, and the dashed outline is on the object that place takes: the
plain press, the double click, the Alt click, Ctrl and Shift with the right button, the
net highlight and deselect modes, the click after `m`, `c` and the rotate and flip keys, the
Descend pick, the select-same-net chords, the handles of the taken object. Without such a
crosshair everything reads the arrow, as before.
Measured in your form on the bench `tb_bandgap` at 1366x768, the pointer on every third
pixel: the outline is on the object under the crosshair at all 135248 places; at ALL 5168
places where the arrow and the crosshair are on different things, a click, a double click,
an Alt click, Ctrl and Shift with the right button, a click in the net highlight mode and a
click after the key `m` and after the key `c`, each done for real, left what the same action
leaves with the arrow on the crosshair itself: 0 differences. Before the round, at 699
places tried: the double click differed at 255, the two right-button chords at 316, the
Alt click and the two keys at 336, the highlight mode at 88 (`## What was measured`).
What stays at the arrow: the corners of a selection rectangle; a pan; a zoom about the
pointer; where something is put (snapped already); the diamond of `Draw snap cursor`; the
graphs of the sheet.
What it cannot reach, measured by part 1 on your bench and its block: at the snap of 10 you
work with, and at 5, nothing, at any zoom tried (to 8 times closer than the sheet opens).
After one Alt+Up (snap 20): 12 of the bench's 29 pins from 2 times closer on, 75 of the
block's 117 pins from 4 times closer on. A selection rectangle, a finer snap (Alt+Down) or a
wider view reaches them.
What changes with it at a place where the arrow is INSIDE an object's box and the crosshair
just outside it (a label lying along a wire): the double click now grows from what the click
took (the wire), not from the label under the arrow (card Confirm N2-11).
Under the rule too, since the repair pass, for their object and net: the picks of the
Calculator, the results window and plot difference; a device pin is taken by the Calculator's
current pick and by the save and plot prompt where the ARROW is on it, as before (card
Confirm N2-9).
Where a pin is under the crosshair the press takes the pin, whatever the outline is on:
older, not built (card Open N2-12).
The alternative: none built; the old code read the arrow at all those places while the plain
press read the crosshair.

### Confirm N2-7 (issue 2162, Open 6): a snapped wire, with the snap cursor off, starts at the pin the crosshair is drawn on

What it does now: with Options > `Draw snap cursor` OFF and a crosshair that stands for the
pointer, moving the pointer with Shift held draws the crosshair itself on the nearest pin or
wire end (measured on a private display, `p2/xshift.tcl`: the pointer's snap point between
two pins, the crosshair's pixels are at the pin nearest the SNAP POINT and none at the snap
point; it jumps when the pointer crosses a snap point with Shift held, not on the press of
Shift alone). Shift+W (and the end of such a wire) now takes THAT pin. Before, the crosshair was drawn on the pin
nearest to the snapped pointer while the wire took the pin nearest to the arrow: between two
pins the wire could start at the one the crosshair was NOT on (row W1 of the suite: the
arrow nearest a resistor's pin, the crosshair on a label's pin; the wire began at the
resistor's pin).
Not changed: with `Draw snap cursor` ON (your setting) the diamond is the aid and both look
from the arrow, as before; without a crosshair, as before.
The alternative: the pin nearest to the arrow, as it was.

### Confirm N2-9 (issue 2162, Open 8; BUILT): the picks of the Calculator, of the results window and of plot difference take the object the dashed outline is on; a device PIN is taken where the ARROW is on it, as before

What it does now: with a crosshair that stands for the pointer, the click of the
Calculator's pick, the click that shows a device in the results window and the click of
plot difference ask the crosshair's place for their object and their net, as every press of
the editor does: the pick takes the object the dashed outline is on. Before, they read the
tip of the arrow (on purpose, since issue 1303): with the outline on one object such a pick
took another, or nothing.
Measured in your form on the bench at 1366x768, the pointer on every fifth pixel (48830
places; at 1943 of them the arrow and the crosshair are on different things): the pick's own
test answered for another object than the outline is on at all 1943 for the Calculator and
for plot difference (another net named at 443) and at 1074 for the results window; now at 0
for each.
A device PIN is another matter, and is as it was: the save and plot prompt's click and the
Calculator's current pick take a pin where the tip of the ARROW is on it, with or without a
crosshair, and the pin's marker and the prompt's words (`... pin R1:P (terminal current)`)
show it while you hover. A pin lies on a grid point: asked at the crosshair, every click on
a wire's end at a device would be that pin's current, and a net held only by short wires
between pins could not be picked for its voltage. So at a pin the dashed outline (at the
crosshair) and these two picks (at the arrow) can name different things; the marker and the
words say which the click takes.
Not changed: without a crosshair, or with a small one that does not stand for the pointer,
all these picks read the tip of the arrow, as issue 1303 made them (the same table with the
crosshair off: the counts of the code before the round, place for place).
What you lose: with the crosshair, a device or a wire that lies between snap points and
farther than the pick distance from each of them is reached by such a pick only after a
finer snap (Alt+Down) or from a wider view. On the bench and its block at the snaps of 10
and 5 nothing is out of reach (card Confirm N2-6).
The other option, offered and NOT built: the pin at the crosshair too. It stood for one pass
and was measured on the bench at every fifth pixel: the pin rule then answers differently at
160 of the 48830 places; the KIND of what the prompt's click queues changed at 95 of them
(at 67 a net's voltage became a pin's current, at 19 nothing became a current, at 9 the
other way), with the dashed outline on the wire or the label, not on the pin; a wire's end
at a device pin could then be picked for its voltage only one snap step along the wire.
Nothing of the bench went out of reach (every voltage, 8 of 8, and every current, 24 of 24,
could still be queued from some place). It becomes right once the outline can show a pin
(card Open N2-12).
The alternative to the card as a whole: the arrow for everything, as it was (rows K13, K13b,
C3, I2 and I3 go with it; the outline and these picks then disagree at those places).

### Confirm N2-11 (issue 2162, Open 9): a double click with the arrow on a label's letters and the crosshair on the wire the label lies on grows from the WIRE

What it does now: with the crosshair standing for the pointer the double click reads the
crosshair's place, as the click before it does. Where a label lies on a wire, the tip of the
arrow can be on the label's letters while the crosshair is on the wire: the dashed outline
is on the wire, the click takes the wire, and the double click grows from the wire. Once the
whole net is grown, the key `q` (Edit Properties) opens the form of the FIRST label of the
net, as after a double click on a wire. Before the round the click took the wire there too,
while the double click grew from the label under the arrow and `q` stayed on that label.
Steps:
1. In a terminal, `cd` to the root of the tree, then paste these lines (they write a small
   sheet of five wires and three labels into a scratch folder; each line stands by itself,
   so spaces in front of a pasted line do no harm):
   ```sh
   rm -rf ~/r12try_n2 && mkdir -p ~/r12try_n2 && f=~/r12try_n2/label_on_wire.sch
   echo 'v {xschem version=3.4.8RC file_version=1.3}' > $f
   echo 'G {}' >> $f
   echo 'K {}' >> $f
   echo 'V {}' >> $f
   echo 'S {}' >> $f
   echo 'E {}' >> $f
   echo 'N 0 200 100 200 {lab=NA}' >> $f
   echo 'N 100 200 100 100 {lab=NA}' >> $f
   echo 'N 100 100 200 100 {lab=NA}' >> $f
   echo 'N 200 100 200 0 {lab=NA}' >> $f
   echo 'N 200 0 300 0 {lab=NA}' >> $f
   echo 'C {devices/lab_pin} 100 150 0 0 {name=LA lab=NA}' >> $f
   echo 'C {devices/lab_pin} 150 100 0 0 {name=LB lab=NA}' >> $f
   echo 'C {devices/lab_pin} 250 0 0 0 {name=LC lab=NA}' >> $f
   ```
   then:
   `./sky130A/run.sh ~/r12try_n2/label_on_wire.sch --norecent`
   If the Tip of the day comes up, press its `Close` button.
2. The sheet shows five wires in a staircase and three labels `NA` on them. Put the tip of
   the arrow on the letters of the label at the top right (the one on the top wire), a
   little above the wire that runs through the label. The dashed yellow outline is on the
   WIRE (the top wire, along its whole length), not around the label, and the small
   crosshair sits on the wire. (With the tip near the top edge of the letters the crosshair
   jumps one grid row up and the outline leaves the wire: come back down.)
3. Double click the left mouse button there. The top wire, the wire that runs down from its
   left end and the label are selected. (Before: the top wire and the label only.)
4. Double click there twice more: all five wires and all three labels are selected. With the
   pointer over the sheet press the key `q`: the form `Edit Properties` comes up. Its heading
   reads `LA — devices/lab_pin`, its field `Name` holds `LA` and its field `lab` holds `NA`,
   and between `◀ Prev` and `Next ▶` it says `1 of 3`: it is the form of the first label of
   the net (the one on the lower left, on the wire that runs up), not of the label under the
   arrow. Press its `Cancel` button. (Before: the heading read `LC — devices/lab_pin`, `Name`
   held `LC`, and it said `3 of 3`.)
5. Click the left mouse button on the empty sheet below the top wire: nothing is selected.
   To leave: File > `Quit Xschem`. Then in the terminal: `rm -rf ~/r12try_n2`
The alternative: the label under the arrow, as it was (the double click then reads another
place than the click it follows and than the outline shows; row GQ4b of
`test_dblclick_connected_grow` goes with it).

Tried off screen as typed at 1366x768 (`p2/rp/n11b.tcl`): the sheet opens with one snap step
41 pixels wide; the label's box is 139 by 82 pixels with the wire through it, wholly on the
screen; with the pointer 20 pixels above the wire, inside the box, the outline is on the
wire; one double click selects 2 wires and the label `LC`; after the third, 5 wires and the
3 labels are selected and `q` hands the form the properties `name=LA lab=NA`; a click on the
empty sheet leaves nothing selected and the sheet is not modified. With the crosshair off
(the control): the outline is on the label, one double click selects 1 wire and `LC`, and
after the third `q` hands the form `name=LC lab=NA`. My rehearsal did not read the form
from the screen (`## Repair pass`, "What is not done"); the closing reader did, with a timer
that closed it by its own `Cancel` button, at 1366x768 and at 1920x1080: a window titled
`Edit Properties`, its `Cancel` button in view, which does not wait for an answer, with the
heading, the fields and the count that step 4 now quotes word for word from that record
(`/home/analog/gbs15/driver/verify12_N2c.md`, finding F4).

### Open N2-4 (issue 2162, Open 2; NOT built): the release of the Cadence profile that keeps only the clicked object

Today, with or without a crosshair: when several objects are selected and one of them is
clicked, the release looks for "the clicked object" at the SNAPPED pointer
(`handle_button_release()`), while the press, without a crosshair, took its object at the
raw pointer. Read in the code, not staged.
Options: (a) leave it (built: nothing changes without the crosshair); (b) the release asks
the one position, `action_pos()`: with a crosshair nothing changes, without one the release
reads the raw pointer as its press did. (b) is one line and changes a session without the
crosshair, which this item must not.
Recommendation (the driver's ruling R8): (b), in the second batch.

### Open N2-8 (issue 2162, Open 7; NOT built): the Shift press while Shift has moved the crosshair onto a pin

Today, before and after: with `Draw snap cursor` OFF, a crosshair drawn and nothing in hand
(or a wire in hand), moving the pointer with Shift held draws the crosshair on the nearest
pin or wire end in view, however far (measured: `p2/xshift.tcl`). A
Shift PRESS then acts at the snapped pointer (it adds the object there to the selection, or
begins the adding rectangle), not at the pin the crosshair is drawn on. So in that one state
the crosshair does not show the position of the press.
Options: (a) leave it (built: nothing changes); (b) the Shift press acts at the pin too:
then Shift+click always adds a pin's owner or a wire end's wire, wherever the pointer is,
and the adding rectangle (Shift and a drag on empty sheet) can never begin while a pin is in
view; (c) do not move the crosshair to the pin on a bare Shift (only while a wire is being
drawn or Shift+W is armed): then the crosshair stays the press's position. (c) changes what
`draw_crosshair()` shows, which this item must not on its own.
With your settings (`Draw snap cursor` ON) the state does not arise.
Recommendation (the driver's): (a), leave it: with your settings the state does not arise.

### Open N2-12 (issue 2162, Open 10; older; NOT built): where a pin is under the crosshair the press takes the pin, while the dashed outline is on the device, on another object or on nothing

Today, before the round and after: with pin selection on, a press looks for a pin first,
within the pick distance of the crosshair, and pin selection reaches further than a device's
box. The hover outline does not know of pins: it is on the device, on a wire or a label
beside the pin, or on nothing. Measured on the bench at 1366x768: at 117 of 885 places tried
a click selects a pin (and a drag begins a wire) while the outline is on the pin's own
device (33) or on another object, a wire or a label (84). Over all 48830 places at every
fifth pixel, no outline is on and the press finds a pin: on the bench at 24 places (44
before the round), on its block at 248 (287 before). You meet it at a block's pins: no
outline, and a press and drag begins a wire. The same at a junction of wires: with nothing
selected, a click with the crosshair on the junction begins a wire and selects nothing while
the outline is on one of the wires.
Options: (a) leave it (built: nothing changes); (b) the outline goes to the pin a press
would take, so that it again says what the press does. With (b) the pin rule of the save and
plot prompt and of the Calculator's current pick, which reads the arrow today (card Confirm
N2-9), follows the outline too.
Recommendation (the driver's ruling R7): (b), as an item of its own with a reader, at the
head of the second batch.

### Defect N2-13 (the session log's; older; NOT this item's and NOT repaired): a pick-up after the key `m` is written into the session log as a connected move, and four kinds of click write no line

Today, before the round and after, with the arrow on the object or beside it: with nothing
selected, the key `m` and a click pick an object up, and the session log gets
`xschem select_at <point>` and then `xschem move_objects <dx> <dy> kissing`. Run again, that
is a connected move: in the session the block went with its wires and the labels on them, in
the replay the block goes alone and stubs are made. The Alt click, the click of the deselect
mode, the click of the net highlight mode and a click that takes a pin wrote no line.
Measured (40 mixed actions with the session log on, then the log run again on a fresh copy
of the sheet): with the crosshair the replay ends with another selection, 18 wires for the
session's 19, five labels and their wires on other places and other nets highlighted;
without the crosshair the replay ends where the session ended, before the round and after.
With `m` and a click only and the arrow on the crosshair's own pixel, the session ends the
same on both trees, the replay ends the same on both trees, and on both the replay does not
end where the session ended. This item makes the pick-up take an object at more pointer
places, so a user with the crosshair meets the fault more often.
Options: (a) leave it; (b) the session log writes the pick-up as what it was, and a line for
each of the four clicks.
Recommendation (the driver's ruling R6): (b), a card of the session log, at the head of the
second batch; `## Join` names it for items C, D and E.
