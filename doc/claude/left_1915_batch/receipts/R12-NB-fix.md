# R12-NB: the one position of issue 2162, its last two places (issues 2223 and 2224)

Item NB of the second batch of the twelfth round. Cards N7 and N8 of
`/home/analog/gbs15/R13/chosen13.md`. Built in `/home/analog/g13nb` (a linked worktree at
`da2c31c76`); nothing committed. Probes, logs and pictures: `/home/analog/gbs15/R13/NB/`.

**C functions and procs changed or added (full names):**

| where | name | what |
|---|---|---|
| `src/callback.c` | `hover_press_pin()` | ADDED (static): the press's own pin test, repeated for the hover outline. The press is not routed through it |
| `src/callback.c` | `draw_hover()` | asks `hover_press_pin()` after `find_closest_obj()`; the outline's record can be `INST_PIN` |
| `src/callback.c` | `handle_button_release()` | the Cadence-profile branch that keeps only the clicked object: `find_closest_obj()` at `action_pos()` in the place of `xctx->mousex_snap, xctx->mousey_snap` (one call, two locals, a comment) |
| `src/draw.c` | `draw_hover_shape()` | a `case INST_PIN`: the dashed box about the pin's point |
| `src/scheduler.c` | `object_descriptor()` | a `case INST_PIN` (reached from `xschem hover` alone): `type pin` |
| `src/scheduler.c` | the `hover` branch of `xschem_cmds_h` | its comment only |
| `src/findnet.c` | `find_closest_pin()` | its comment only: the list of its callers names the hover outline |
| `src/move.c` | `draw_sel_entry()` | its comment only: "a selected pin has none, as the hover has none" no longer held |
| `src/calculator.tcl` | the comment above `calc::pick_hover` | two lines of comment (see F4) |
| `src/ase_window.tcl` | the comment above `ase::ui::sod_prompt_text` | two lines of comment (see F4) |

No code of `handle_button_press()`, `end_move_copy_logged()`, `abort_operation()` or
`find_closest_pin()` is changed. That table is the BUILD's; the repair pass added one test to
`hover_press_pin()`, a block at the end of `callback()`, one line in
`net_hilight_interactive()` and the Tcl proc `cmdmode::holds` (`src/cmdmode.tcl`): the table
at the head of `## Repair pass`, which also holds the suite's rows and counts as they are now
(band K; 37 / 13 / 39 rows on the three arms, where the build's sections below say 27 / 13 / 29).

## What is built

### N7, issue 2223: the outline goes to the pin a press would take

**Today, measured first on the unrepaired code** (my copy before any change; later the built
`/home/analog/g12t`), in the user's form: the start line on a scratch copy of the workarea, a
copy of the user's settings, 1366x768 under openbox, the pointer on every fifth pixel of the
canvas (48830 places), nothing selected (`n7scan.tcl`, logs `logs/n7B_bench.txt`,
`logs/n7B_block.txt`):

| sheet | the press's pin search finds a pin | outline on the pin | on the pin's device | on another object | on nothing |
|---|---|---|---|---|---|
| bench `tb_bandgap`, before | 882 | 0 | 342 | 516 | 24 |
| bench, after | 882 | 882 | 0 | 0 | 0 |
| block `bandgap`, before | 3427 | 0 | 1543 | 1636 | 248 |
| block, after | 3427 | 3427 | 0 | 0 | 0 |

At every pin place the click was done for real through the C event door: it selected exactly
that pin at 882 of 882 and 3427 of 3427, before and after; a press and a drag of 40 pixels at
every fourth began a wire at 221 of 221 and 857 of 857. So the card's `Today` holds (its 24
and 248 are the "on nothing" column; its 117 of 885 was the first batch reader's sample of
the places where arrow and crosshair differ).

**The cause.** `handle_button_press()` runs `find_closest_pin()` at `action_pos()` before it
takes the object, when `en_pin_select` is on, the interface is the intuitive one, no Shift or
Ctrl is held and the object found there is not already selected. `draw_hover()` asked
`find_closest_obj()` alone.

**What changed.** `draw_hover()` asks `hover_press_pin()`, which repeats that test in that
order. It answers 0 in the two states where a plain press never comes to the pin test: while
the net highlight or unhighlight mode waits for its click (that click takes a net), and
while the persistent wire or line tool rests armed (`persistent_command` with a last
command and nothing in hand: that press begins a wire at the snapped pointer; the
Cadence-style settings switch `persistent_command` on, and a wire ended by a double click
leaves the tool so until Escape). Where it answers a pin, the outline's record is `INST_PIN`, instance and
pin, and `draw_hover_shape()` strokes `drawtemprect()` about `get_inst_pin_coord()` with the
half-size `PIN_SEL_HANDLE_H` of a selected pin's mark. Erase and repair are the paths every
other outline uses (the classic one and the styled overlay's). `xschem hover` answers
`type pin index <instance> layer <pin> id <instance id> name {<instance name>}`.

**Nothing else moved**: the two scans' per-place tables (`logs/n7B_bench.dump` against
`logs/n7A_bench.dump`, and the block's) differ in the pin places only: 882 and 3427 lines,
none of them a place without a pin.

### N8, issue 2224: the release that keeps only the clicked object asks the position its press asked

**Staged first** (the card said "read in the code, not staged"; it took a few minutes): rows
S1, S2, S7, S8 of the new suite, red on the unrepaired binary on both arms.

**Today, measured in the user's form** with `draw_crosshair 0` (`n8f5.tcl`, after the first
batch reader's `f5.tcl`; `logs/n8B.txt`, `logs/n8A.txt`): 424 places of the bench where the
arrow is on an object and its snap point is on another object or on nothing.

| | before | after |
|---|---|---|
| both objects selected, a click on the arrow's object: NOT kept alone | 153 of 153 | 0 of 153 |
| the snap point on nothing, the arrow's object and a far one selected: not kept alone | 254 of 267 | 0 of 267 |
| control: arrow and snap point on one object (897 places): not kept alone | 0 | 0 |
| clicks that left the sheet marked modified | 0 | 0 |

With the crosshair on (the user's own settings) the same clicks at the 424 places leave the
same selection before and after (`logs/n8B.dump` against `logs/n8A.dump`: 0 differing lines).

**What changed.** One call in `handle_button_release()`: `find_closest_obj()` at
`action_pos()`. With a crosshair that stands for the pointer that is the snapped pointer, as
it was; without one, the arrow.

**NOT built there, measured:** see F1 (the release's line in the session log) and F3 (the
pointer that crosses a snap point under the drag threshold, with a crosshair).

## Cards

- **N7 `build`**: the OUTLINE alone, by the driver's ruling 2 on the plan. The other half of
  the card's option ("the pin rule of the save and plot prompt and of the Calculator's current
  pick then follows the outline too") is NOT built: an open card (below, O2).
- **N8 `build`**: built, one call.
- Issue numbers 2223 and 2224: both used.

## The suite and how each row was seen red

`tests/headless/test_hover_pin_release_2223.tcl`, in both lists of `tests/run_regression.tcl`
before `test_no_untitled_litter` (`check_lists.tcl`: hcases 478, dcases 443, no entry twice).
It sets its zoom itself (`xschem origin`), so no place depends on the window's size (point
97), takes `wm geometry . {}` first, switches the autosave off, saves nothing, and gives up
every drag before the button comes up (row P9 reads the sheet at the end).

Red first: the suite of my copy on the binary before the batch
(`XSCHEM=/home/analog/g12t/src/xschem tests/headless/run_suites.sh ...`), every row's line
written to `logs/rows_B8_<arm>.txt`; green: `logs/rows_A8_<arm>.txt` (the last text of the
suite; the first cut's rows, without H10: `logs/rows_B2_<arm>.txt`, `logs/rows_A2_<arm>.txt`).

| arm | before | after |
|---|---|---|
| display | 13 ok, 14 FAIL: H1 H2 H3 H8 H9 H10 X1 X2 X3 X4, S1 S2 S7 S8 | 27 ok |
| `--nogui` | 9 ok, 4 FAIL: S1 S2 S7 S8 | 13 ok |
| `--logdir` | 14 ok, 15 FAIL: the display's 14 and L2 | 29 ok |

`skip:` lines: display: `NB2224-L1 L2` (needs `--logdir`); `--nogui`: `NB2223-H1..H10`,
`NB2223-X1..X4` (nothing is outlined without a display) and `NB2224-L1 L2`; `--logdir`: none.

The rows that are green before too are controls. Each control of the pin test was seen RED
with its one test taken out of `hover_press_pin()` (`mutate.sh`, `mutate.py`; the copy's
sources put back from `keep/` and compared after): 

| taken out of `hover_press_pin()` (or of `draw_hover_shape()`) | rows red |
|---|---|
| the net highlight modes' line | H7 |
| the `en_pin_select` test | H5 |
| the intuitive interface's test | H6 |
| the "device already selected" case | H4 |
| the `drawtemprect()` of the pin's box (`src/draw.c`) | X1 X2 X3 X4 |
| the resting persistent tool's line | H10 |

(`logs/rows_m2ut1.txt` to `logs/rows_m2ut6.txt`, on the suite's last text; every other row
green in each. The first five were also seen so on the suite before row H10:
`logs/rows_mut1.txt` to `logs/rows_mut5.txt`.)


- P1 to P4, P9: the fixture.
- H1: the crosshair on a pin where a wire ends: the outline is on the pin (before: `wire#3`).
- H2: on the pin of a device by itself (before: the device).
- H3: no crosshair, the arrow above a pin and on nothing (before: no outline).
- H4: the device SELECTED: the outline is on the device and a drag moves it.
- H5: pin selection off: the device. H6: the stock interface: the device, and the click
  selects it. H7: the net highlight mode: the object, and the click selects no pin.
- H10: the persistent wire tool at rest (`persistent_command` on, a last command standing,
  nothing in hand; reached by `xschem abort_operation` with a wire begun from a pin in hand,
  which keeps the last command the first time): the outline at the pin is the device, a
  click there begins a wire and selects no pin; with the tool left the outline is on the
  pin (that last clause is what makes the row red on the binary before).
- H8: the whole fixture, at every 1.7 units (11972 places), with and without a crosshair: 0
  places differ; the row counts its pin places (144 and 38) and does real clicks at every
  fifth (28 and 7, each selecting the pin).
- H9: `xschem hover`.
- X1, X2 (classic and brightbox looks): the window gains pixels in the hover colour inside
  the pin's box (49 in the logged run) and loses them all when the pointer goes; equal to a
  fresh redraw.
- X3, X4: the same over a SELECTED pin (its mark is the same box with a cross): the mark is
  whole after the outline left.
- S1 to S8: the release (S3, S4, S5, S6 are the controls: one object under arrow and snap
  point; the arrow on nothing; with a crosshair, on wire 0 and on nothing).
- L1: with a crosshair the release's line, run again, selects what the session kept (green
  before too). L2: without one, the click keeps the arrow's object and writes the line a
  plain click at that place writes (red before by the object kept; see F1 for what the line
  itself is worth).

## What I ran

Every start behind `ok_to_run.sh`, at `nice -n 15 ionice -c 3`, one after the other (`chain.sh`,
`chain2.sh`, `chain3.sh`, `chain6.sh`, `chain8.sh`; a verdict line per run in
`logs/chain_<tag>.sum`). Builds: `make -C src`, serial, rc 0 and no warning each time. Private Xvfb
1920x1080 with openbox for the suites; 1366x768 for the probes in the user's form.

**The family, the suites a grep of `tests/` found for what I changed, the fences** (found by
`/usr/bin/grep -rl` for `xschem hover`, `draw_hover`, `draw_hover_shape`, `hover_inst_rect`,
`object_descriptor`, `find_closest_pin`, `hover_type`, `handle_button_release`, `action_pos`,
`lastsel != 1`, `find_closest_obj(`, `en_pin_select`, `hover_highlight`, `pin_pending`,
`select_pin`; the old line's text `find_closest_obj(xctx->mousex_snap` stands in no suite;
the one suite that compiles a C file of mine alone is `test_pin_marker_1724`). These runs
are of the first cut, before the resting-tool test and the reworded comments; the suites
among them that read the outline or a pin's mark were run again on the last code (below):

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_action_pos_2162` | PASS (97), 3 skip lines | PASS (86), 8 skip lines | PASS (99), 1 skip line |
| `test_select_at` | FAIL (5 red) | NORESULT | PASS |
| `test_cadence_drag` | FAIL (2 red) | NORESULT | FAIL (2 red) |
| `test_wire_vertex_grab` | FAIL (1 red) | NORESULT | FAIL (1 red) |
| `test_hover_highlight` | PASS | NORESULT | - |
| `test_hover_selection_repair` | PASS | NORESULT | - |
| `test_pin_at_1724` | PASS (97) | PASS (97) | - |
| `test_pin_marker_1724` | PASS (151) | PASS (81), 1 skip line | - |
| `test_ase_terminal_pick_1724` | PASS (272) | PASS (272) | - |
| `test_selection_look_pixels` | PASS (201) | self-skip | - |
| `test_dblclick_connected_grow` | PASS (189), 1 skip line | PASS (144), 2 skip lines | - |
| `test_drag_keeps_selection` | PASS (14) | self-skip | - |
| `test_connected_drag_keeps_selection_0113` | PASS (7) | self-skip | - |
| `test_calc_pick` | PASS (177) | self-skip | - |
| `test_rdw_keys_1245` | PASS (107) | self-skip | - |
| `test_wave_snap` | PASS (106) | PASS (64) | - |
| `test_node_token_split` | PASS (174) | PASS (174) | - |

**The reds and the runs with no verdict are the same on the binary before the batch**
(`XSCHEM=/home/analog/g12t/src/xschem`, `logs/chain_bef1.sum`; the `FAIL:` lines compared as
sorted text, equal in all six pairs):

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_select_at` | FAIL (5 red) | NORESULT | PASS |
| `test_cadence_drag` | FAIL (2 red) | NORESULT | FAIL (2 red) |
| `test_wire_vertex_grab` | FAIL (1 red) | NORESULT | FAIL (1 red) |
| `test_hover_highlight` | - | NORESULT | - |
| `test_hover_selection_repair` | - | NORESULT | - |

They are the older reds the first batch's ruling R12 named for the gate (`test_select_at`:
`action log open`, SA5, SA6b ...; `test_cadence_drag`: `Ctrl+drag leaves wires behind
(detached)`, `non-cadence plain drag leaves wires behind`; `test_wire_vertex_grab`:
`stock(cadence off): free end NOT grabbed`). None of the three is in `tests/run_regression.tcl`.
The five `NORESULT` on `--nogui` are display suites that print nothing without one.

**The fences** (points 15, 47, 55, 96), first on the first cut (before the resting-tool line
and the reworded comments):

| suite | nogui | display |
|---|---|---|
| `test_issue_stamp` | PASS (102) | PASS (102) |
| `test_home_isolation` | PASS (123) | PASS (123) |
| `test_startup_quiz` | PASS (683) | - |
| `test_no_untitled_litter` | PASS (21), 1 skip line | - |
| `test_ase_saved_results_1705` | PASS (79) | - |
| `test_registered_banner_1626` | PASS (10) | - |
| `test_fluid_capture_1817` | PASS, 1 skip line | - |
| `test_ase_simchoice_1395` | PASS (31) | - |
| `test_selflog_grep_guard` | PASS (391) | - |
| `test_descend_doors_1228` | PASS (31) | - |

and again after the last change of code:

| suite | nogui | display |
|---|---|---|
| `test_issue_stamp` | PASS (102) | - |
| `test_home_isolation` | PASS (123) | - |
| `test_startup_quiz` | PASS (683) | PASS (768) |
| `test_no_untitled_litter` | PASS (21), 1 skip line | PASS (21), 1 skip line |
| `test_selflog_grep_guard` | PASS (391) | - |
| `test_registered_banner_1626` | PASS (10) | - |

**The last runs, after the last change of code and on its build** (`logs/make6.log`; the new
suite and issue 2162's on the three arms; on the display the suites that read `xschem hover`
or a pin's mark, the two whose comments I reworded among them):

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_hover_pin_release_2223` | PASS (27), 1 skip line | PASS (13), 3 skip lines | PASS (29) |
| `test_action_pos_2162` | PASS (97), 3 skip lines | PASS (86), 8 skip lines | PASS (99), 1 skip line |
| `test_hover_highlight` | PASS | - | - |
| `test_hover_selection_repair` | PASS | - | - |
| `test_selection_look_pixels` | PASS (201) | - | - |
| `test_pin_marker_1724` | PASS (151) | PASS (81), 1 skip line | - |
| `test_calc_pick` | PASS (177) | - | - |
| `test_ase_terminal_pick_1724` | PASS (272) | PASS (272) | - |
| `test_pin_at_1724` | PASS (97) | PASS (97) | - |

**The new suite on the binary before the batch** (rows in `logs/rows_B6_<arm>.txt`, the
green ones in `logs/rows_A6_<arm>.txt`):

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_hover_pin_release_2223` | FAIL (14 red), 1 skip line | FAIL (4 red), 3 skip lines | FAIL (15 red) |

`skip:` lines of `test_action_pos_2162`: display: R1, R2 (need `--logdir`), D3 D4 (need
`--nogui`); `--nogui`: the display rows H, F, K (outline), X, and R1, R2; `--logdir`: D3 D4.

After the last run: `git status --short` holds only the files listed at the end; no `~` file
in the tree newer than the build (`find . -name '*~*' -newer src/xschem`: nothing).

**The suite where the regression's display lane meets it** (ONE launcher call with the
session log on, behind the two suites that stand before it in the list; `logs/lane6.out`):
`test_limits_line_in_form_2167` PASS (38), `test_ase_join_run_bars_forms_2188` PASS (29),
`test_hover_pin_release_2223` PASS (29).

**The bench scan once more on the last code** (`logs/n7A6_bench.txt`): the press's pin search
finds a pin at 882 places, the outline is on that pin at 882, the real clicks select it at
882 of 882, the drags begin a wire at 221 of 221; the per-place table is byte for byte the
first after-table (`cmp logs/n7A6_bench.dump logs/n7A_bench.dump`); 20000 motions 8672 ms.

**After the last change of all** (one comment in `src/callback.c` and the words of row H10;
no code and no row's test): built again (`logs/make8.log`: rc 0, no warning), then:

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_hover_pin_release_2223` | PASS (27), 1 skip line | PASS (13), 3 skip lines | PASS (29) |
| `test_action_pos_2162` | PASS (97), 3 skip lines | PASS (86), 8 skip lines | PASS (99), 1 skip line |

and the new suite on the binary before the batch, on that last text (`logs/rows_B8_<arm>.txt`):

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_hover_pin_release_2223` | FAIL (14 red), 1 skip line | FAIL (4 red), 3 skip lines | FAIL (15 red) |

**Text checks, after the last edit of any paper**: `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`; `info complete` of the bank, of the suite and of
`tests/run_regression.tcl`: 1; `check_lists.tcl`: hcases 478, dcases 443, no entry twice, the
bank complete with 486 questions; `test_issue_stamp` on `--nogui` once more at 21:06: PASS
(102 checks).


## States beside the item (points 10, 32, 39)

In the user's form, `nbstates.tcl` (`logs/statesA.txt`; the code before: `logs/statesB.txt`):

- **Read-only window**: the crosshair on a pin: the outline is on the pin, the click selects
  it (the press's read-only path).
- **One level down** (Descend into the block from the bench): at 11583 places (every ninth
  pixel) the outline is on what the press takes first at all of them; a pin at 725.
- **A second tab**: the outline's record is the window's own (`pin#1/0` in the bench's tab,
  nothing in a new empty tab, `pin#1/0` again back in the bench's tab).
- **The net highlight mode with two wires selected**: the outline stays on the wire under the
  crosshair; the mode's click highlights its net and leaves nothing selected (so the
  release's branch finds nothing to keep).
- **After the key `w`** (the wire tool waits for its first click, `ui_state` 65536): no
  outline, as before; after Escape the outline is back on the pin.
- **The persistent wire tool at rest** (the user's settings: `persistent_command 1`). The
  tool rests, with nothing in hand, after a wire is ended by a double click
  (`handle_double_click()` drops `STARTWIRE` and keeps the last command), until the Escape
  key (`escape_do()` drops the last command at once in the Cadence profile; without that
  profile, read there, the first Escape of a wire leaves the tool resting too). While it
  rests every plain press begins a wire at the snapped pointer (`handle_button_press()`, the
  branch "start another wire or line in persistent mode", before the pin test), the status
  bar reads `DRAW WIRE!` and the snap diamond stays up. `hover_press_pin()` answers 0 there,
  so the outline is what it was before the item, on the object. Driven in the user's form
  (`restinfo.tcl`: the key `w`, a click, a double click 60 pixels on; `logs/restA.txt`, the
  code before `logs/restB.txt`, pictures `pics/after_rest.png`, `pics/before_rest.png`):
  after the double click `ui_state` 0, `last_command` 1, the status bar `DRAW WIRE!`; the
  outline at the pin `START` of `x1` is the block; a click there leaves `ui_state` 1 (a
  wire begun) and nothing selected; after the Escape key `last_command` 0, and at the next
  motion the outline is on the pin (before the batch: the block throughout). The wire drawn
  was taken back by undo in the scratch copy.
  **My first cut did NOT have this test**: it showed the pin's box there, where a click
  begins a wire and selects no pin. I found it reading the press's branches again during
  the HOLD, not by a row (`nbstates.tcl` and the scans always left the tool before they
  read). Row H10 and the sixth mutant fence it. **And my first account of the state was
  wrong**: I wrote that one Escape after a wire leaves the tool resting; the look probe
  showed `last_command` 0 after one Escape KEY in the user's form. The test in the code
  was right; the comment, the row's words and the papers were put right, and the state
  driven the way a designer reaches it.
- **The device selected, pin selection off, the stock interface**: rows H4, H5, H6.
- **A locked device, the pin layer hidden**: no pin answers in `find_closest_pin()` (its own
  rule), so the outline is on the object: not driven, read in the code.
- **Something in hand** (a wire, a move, a placement): `draw_hover()` draws nothing, the
  condition is untouched.
- **Undo**: neither change pushes or pops a step; the release's click leaves the sheet
  unmodified (row S3, and 0 modified clicks of 1317 in `n8f5.tcl`).
- **No display**: `draw_hover()` returns at once (`has_x`); the release's rows S run on
  `--nogui`.
- **Time** (point 72): `n7scan.tcl` ends with 20000 motions over the sheet: bench 8409 ms before
  and 9580 ms after (two runs under different loads), block 6479 ms before and 6149 ms after:
  no difference above the noise at the user's size. At 2000 devices in memory, the whole
  sheet in view (`nbscale.tcl`, `logs/scale.txt`, under a 4 GB ceiling), microseconds per
  motion, before and after: pin selection on with a crosshair 339 and 423; pin selection off
  with a crosshair 327 and 362 (the same code path: the noise of the two runs); pin selection
  on without a crosshair 252 and 418. So at most about 0.17 ms more per motion, where the
  whole of a large sheet is in view and nearly every place is within a pin's reach (the
  outline was on a pin at 195 of 400 motions read there): the pin search walks every device
  once more and the small box is redrawn more often. No memory is taken (`find_closest_pin()`
  allocates nothing). These figures are of the build before the resting-tool test came in;
  that test is one integer read per motion (`xctx->last_command`, 0 unless a tool rests),
  and the bench scan was run once more on the last build (N7A6).

## What changed that nobody asked for

- (SUPERSEDED by the repair pass: while such a pick waits there is no pin's box now.)
  The outline at a pin while a pick written in Tcl waits (the Calculator's pick, the save and
  plot prompt, the results window's pick, plot difference): the C code does not know of such
  a pick, so the outline goes to the pin there too, while the pick takes its object and net
  at the crosshair and its pin at the ARROW (issue 2162, Open 8). Before, the outline there
  was on the object under the crosshair. Open card O2.
- Zoomed far out, the outline is on a pin at most places near a device (a pin's reach is a
  distance on the screen): the press took a pin there before too; now the outline says so
  instead of showing the device (issue 2223, Limits; `logs/scale.txt`).
- `xschem hover` can answer `type pin`. No Tcl of the tree reads `xschem hover`; three suites
  of others do (`test_action_pos_2162`, `test_hover_highlight`, `test_hover_selection_repair`:
  run, below).
- Without a crosshair, the release's line in the session log no longer agrees with what the
  session kept where the arrow's object lies between snap points (F1).

## Decisions that are the user's

**Open cards**

- **O1 (issue 2223, Open 1). A mark where a press begins a wire and takes no pin.** At a
  junction of wires, at a connected wire end and, with pin selection off, at a device's pin,
  a press begins a wire while the outline is on the wire or the device. Measured on the bench in the
  user's form (`n7scan.tcl` with `WIREPASS=1`, `logs/n7A_wire.txt`): of the places where no
  pin is found and an outline is on, a press and a drag was done at 2424 (every third, within
  the probe's time): a wire was begun at 0. So on the user's bench at this view the class was
  not met; it stands on the first batch reader's fixture (a T of three wires in memory:
  `/home/analog/gbs15/R12/N2v/junc.tcl`) and on row H5's place (pin selection off: the click
  at a device's pin selects nothing).
  And in the user's own settings (`persistent_command 1`): after a wire ended by a double
  click the wire tool rests armed until Escape (the status bar reads `DRAW WIRE!`, the snap
  diamond stays up), every plain press on the sheet begins a wire, and the outline goes on
  showing the object under the crosshair (older; the item keeps the pin's box out of that
  state, row H10, and changes nothing else in it).
  Options: `mark` (the same dashed box at the point the wire would start from; a new sign on
  the sheet), `no-outline-while-the-tool-rests` (the outline off while every press begins a
  wire), `leave`. Recommendation: `leave` until it is asked for; the card named the pin.
- **O2 (issue 2223, Open 2). The other half of N7: the pin rule of the save and plot prompt
  and of the Calculator's current pick follows the outline.** Not built (ruling 2). It
  reverses the built choice of issue 2162, Open 8 (Confirm C10), which is under the owed
  `rule 2162`. SINCE THE REPAIR PASS: while such a pick waits the outline shows no pin's
  box (it is the object under the crosshair, as before the item), so the item no longer
  makes the outline name a pin where the pick's click takes a net. What stays measured
  (the second reader's rows F; row K9 of the suite on its own fixture): where the pick's
  own pin rule, asked at the arrow, takes a pin (the arrow on the pin's own square), the
  outline is the object, as before the item; the pick's words on the design window name
  the pin. Options: `follow` (the pick's pin at the crosshair: the first batch measured 67
  bench places where a net's voltage became a pin's current), `box-where-the-pick-takes-a-pin`
  (each pick tells the editor what its click takes; the main cut of the repair pass's
  ruling 1, not built), `leave`. Recommendation: `leave`.
- **O3 (issue 2223, Open 3). The fly-line star at a pin**: of the pin's net, or of the
  object's net as it is. Not built. Recommendation: `leave`.
- **O4 (issue 2224, Open 1; finding F1). The session log's click line in a session without
  the crosshair** names the snapped place. The second reader's measure on the bench (no
  crosshair, the arrow on a wire whose snap point lies on the block `x1`, both selected, a
  click, the Delete key): the session removes the WIRE; its log given again removes the
  BLOCK. With the crosshair on (the user's settings) both remove the same. The cure is item
  RB's in this batch (a click's line names the place the click read), not built here; row
  L2 states today's line as a limit and turns with it. No option of mine is left open here.
- **O5 (issue 2224, Open 2; finding F3). The release after a pointer that crossed a snap
  point under the drag threshold, with a crosshair.** Options: `press` (ask the press's place
  where the press was a plain one), `leave`. Recommendation: `leave` (the card says nothing
  changes with a crosshair).

**Confirm cards**

- **C1 (issue 2223, Open 4). What the outline at a pin looks like**: the dashed box of the
  hover outline, as large as a selected pin's mark, without its cross. The other option: the
  pin's own drawn square.
- **C2. The release's place without a crosshair is the arrow WHERE IT IS AT THE RELEASE**
  (`action_pos()`), not the pixel of the press: the two other re-selects of the release read
  the same way without a crosshair, and a click that does not go through the press's own
  pick leaves no press pixel behind.
- **C3 (issue 2223; rulings 2 and 7). The outline is read again after a key press and a button
  release**, with no pointer motion, where the key or the click changed what a press takes:
  Ctrl-A with the pointer on a pin (the outline goes to the device a drag would move), Escape
  with a wire in hand under the resting tool (the pin's box is back), the net highlight
  mode's key. What the two readers measured: before, the outline named a pin where a press
  and a drag moved a device, until the next motion (the second reader's F3); after, the
  closing reader found it in step at every end of the three picks, without a display, at the
  top of a script, from a replayed log and with the pointer over the menu bar; a key typed
  in ANOTHER xschem window no longer moves the outline of the window the pointer rests in
  (row M1); inside a graph a key takes off the graph frame's stale outline; a key on a pin
  costs 0.32 ms against 0.16 ms. NOT read again: after a command that no key or click of
  the canvas carried (a form, a script, the Options menu): there it shows at the next motion.

**Look card (pixels: the suites are green, please look)**

- **Look NB-1 (issue 2223): the dashed outline at a pin.** CORRECTED in the repair pass as the
  second reader measured it, and typed again from its first line (see `## Repair pass`,
  ruling 5): off screen at 1366x768 in the user's form, in a fresh scratch home, the clicks
  and keys handed to the editor through its event door at the pixels a person points at. NOT
  with a real pointer; the `rm -rf` of the first line was not run (the scratch home was new).
  Pictures of the last typing: `pics/after_type_step2.png`, `pics/after_type_step4.png`,
  `pics/after_type_step5.png`; the first cut's `pics/after_*.png`, `pics/before_*.png`.
  1. In a terminal, `cd` to the root of the tree, then:
     `rm -rf ~/r13try_nb && mkdir -p ~/r13try_nb && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r13try_nb/`
     `./sky130A/run.sh ~/r13try_nb/tb_bandgap/schematic/tb_bandgap.sch --norecent`
     If the Tip of the day comes up, press its `Close` button. If the `Library Manager` or
     the Command window lies over the block `x1` (the bandgap block in the left half of the
     sheet), drag it aside by its title bar. Click once on an empty place of the sheet.
  2. Put the pointer on the RIGHT edge of the block `x1`, on the small square of its pin
     `VBG`. A small dashed yellow box comes on about the pin's square. (Before: the dashed
     outline of the label beside the pin, or none.)
  3. Click. The pin is selected: a box with a diagonal cross. Click once on an empty place
     of the sheet: nothing is selected. (Escape does not let a selection go in these
     settings.)
  4. Put the pointer on the LEFT edge of the block, on the square of its top pin `START`.
     The dashed box is on the pin. (Before: the dashed outline ran along the wire that ends
     on the pin.)
  5. Click inside the block's box, away from its pins: the block is selected. Put the
     pointer on the block's left edge just ABOVE the square of `START` (one grid row up:
     the crosshair jumps to the grid point above the pin): the dashed outline goes around
     the whole block, because a press there picks the selected block up. Put it back on the
     pin's own square: the box is on the pin again (the wire that ends there is under the
     crosshair and is not selected, so a press takes the pin). Click once on an empty
     place: nothing is selected.
  6. To leave: File > `Quit Xschem` (nothing was changed, nothing asks). Then in the
     terminal: `rm -rf ~/r13try_nb`
  Not a step, for the eye that draws wires: while the status bar reads `DRAW WIRE!` (after a
  wire ended by a double click, until Escape) a press begins a wire, and the outline at a
  pin is what it was before, the object under the crosshair (on the square of `START` the
  wire that ends there); after Escape the pin's box is back at once.
- **Look NB-2 (issue 2224)**: none for the user's own settings (with the crosshair on nothing
  changes). In a session with `draw_crosshair 0` it is rows S1, S2 and the probe `n8f5.tcl`.

## Join

- **`src/callback.c` with RB and U (join JC).** My hunks: (1) the new static
  `hover_press_pin()` directly above `draw_hover()`; (2) four lines inside `draw_hover()`,
  in its first `if`; (3) in `handle_button_release()`, the branch that begins
  `else if(cadence_compat && xctx->lastsel != 1 && state == Button1Mask && !xctx->mouse_moved`:
  the locals `double ax, ay;`, a comment, `action_pos(&ax, &ay);` and
  `sel = find_closest_obj(ax, ay, 0);`. After the merge:
  `/usr/bin/grep -n 'hover_press_pin' src/callback.c` must show two lines (the definition
  and ONE call, inside `draw_hover()`), and
  `/usr/bin/grep -c 'find_closest_obj(xctx->mousex_snap, xctx->mousey_snap, 0)' src/callback.c`
  must be 0.
- **`hover_press_pin()` repeats the press's tests by hand**, in the press's order: the net
  highlight modes' branch, the branch "start another wire or line in persistent mode"
  (`!xctx->readonly && persistent_command && xctx->last_command`), then the plain pin branch
  (`en_pin_select`, `!already_selected`, `intuitive`, no Shift or Ctrl). If RB, U or a later
  item changes one of these conditions of `handle_button_press()` or puts another branch
  that takes a plain press before the pin branch, the same change goes into
  `hover_press_pin()`; row H8 (the whole fixture) and rows H4 to H7 and H10 are the fence.
  The other branches that come before (the deselect mode, the menu-armed commands, a
  placement or a gesture in hand) are states in which `draw_hover()` draws nothing.
- **RB's log lines.** I changed no log line. The release's `select_object()` call keeps its
  arguments (`xctx->mousex, xctx->mousey`): the line it stashes is the snapped place either
  way. If RB changes what `log_action_stash_select_at()` writes, row L2 of my suite still
  holds (it compares the release's line with a plain click's line at the same place); F1 is
  then to be read again.
- **`src/scheduler.c`** (others of the batch change it): my hunks are a comment in the `hover`
  branch and one `case INST_PIN` in `object_descriptor()`.
- **`src/draw.c`**: one `case INST_PIN` in `draw_hover_shape()`.
- **Comment-only hunks, in files others of the batch may change**: `src/findnet.c` (above
  `find_closest_pin()`), `src/move.c` (above `draw_sel_entry()`), `src/calculator.tcl` (above
  `calc::pick_hover`), `src/ase_window.tcl` (above `ase::ui::sod_prompt_text`),
  `tests/headless/test_calc_pick.tcl` (above `pg22_slot`), `tests/headless/test_pin_marker_1724.tcl`
  (the head of its band PN). Each is the one sentence that said what the outline shows at a
  pin; if a hunk does not apply, type the sentence again, nothing depends on it.
- **`tests/run_regression.tcl`**: one line in each list, before `test_no_untitled_litter`.
- **`src/startup_quiz_bank.tcl`**: `hover-outline-on-pin` (topic `Labels and pins`, now 4)
  and `click-keeps-clicked-object` (topic `Crosshair`, now 3). Their proofs quote my own
  lines: `static int hover_press_pin(double ax, double ay`, `the pin a plain press would take
  (issue 2223`, `action_pos() (issue 2224)`.
- **Papers of the first batch that I turned** (point 90): `doc/claude/issues/2162-*.md` (its
  two Limits lines, the last sentence of the pin rule's Limits line, Open 2 and Open 10, the
  stamp: `open=8`, `tree=da2c31c76`), `doc/claude/code_analysis/hover_highlight_decision.md`
  (one paragraph), `doc/claude/specs/pin_selection.md` (4.4, one bullet),
  `doc/claude/specs/ase_l.md` (two sentences) and `doc/claude/specs/calculator.md` (one
  sentence) where they said that at a pin with a wire the outline is the wire, and
  `doc/claude/TEST_LESSONS.md` (one bullet at the end of its section 4: `xschem hover` can
  answer a pin).
- **Look cards of the first batch**: any card that says "the outline is on the device" or "on
  the wire" with the pointer AT A PIN and pin selection on is untrue now (the outline is on
  the pin). I searched the first batch's cards
  (`/home/analog/gbs15/R12/cards/*.json`) for a step with the outline at a pin: the one look
  card that names the outline and a press (`look-your-own-wish-first-of-the-round-...`, N2-1)
  stands on the grid row above the block's top line, away from its pins, where its own step
  3 drags the block (at a pin that drag began a wire before too); the scans' tables show no
  change at a place without a pin. Not typed again by me.

## Gaps I know of

- **The outline while a pick written in Tcl waits** (the Calculator's pick, the save and plot
  prompt): not driven. No ASE-L session was started in my probes; what is written of it (O2,
  F4) is read from `draw_hover()` (it knows of no such pick) and from the first batch's
  figures.
- **A locked device, the pin layer hidden**: read in `find_closest_pin()`'s own rule, not
  driven.
- **The selection looks `bright` and `halo`**: the pixel rows X run `classic` and `brightbox`
  (the default); the two others share the styled overlay's path with `brightbox`.
- **The persistent LINE tool at rest**: read in `handle_button_press()` (the same branch as
  the wire tool's, which row H10 drives), not driven. **Outside the Cadence profile with
  `persistent_command` on** (the first Escape of a wire leaves the tool resting): read in
  `escape_do()`, not driven with the Escape key; row H10 reaches the state by
  `xschem abort_operation`.
- **Tabs and windows**: a second (empty) tab was driven; a detached tab and a second window
  on the same sheet were not.
- **The user's form was run at 1366x768 only** (the suites on the launchers' 1920x1080).
  The user's saved main window is taller than that screen, so the pixel check of the look
  probe was read on a 1920x1200 screen (the look card).
- **Look steps**: rehearsed through the C event door (the probe hands the pointer's place to
  `xschem callback`), with pictures, in the workarea's form and in the card's own start
  form; not typed with a real pointer.
- **The Escape family was not run for the resting tool**: the test added to
  `hover_press_pin()` reads state the Escape key and a double click change; the suites I ran
  that press Escape or draw wires are the ones in the tables (`test_action_pos_2162`,
  `test_dblclick_connected_grow` before the line came in, the new suite). The line can only
  take a pin's box away, never add one.
- **The whole regression**: not run (the driver's).

## Findings

### F1 MEDIUM (older class, reached at one more door by N8): without a crosshair the release's line in the session log names the SNAPPED place, and that line run again keeps another object than the session kept

Row L2 on `--logdir` shows it in its detail (`logs/rows_A2_logdir.txt`): the click keeps
`wire#1`, its line is `xschem select_at 50 20`, and that line run again selects `wire#0`.
On the code before (`logs/rows_B2_logdir.txt`) the release kept `wire#0`, the defect N8
cures, and its line agreed with that. The PLAIN click of such a session writes the same line
and replays the same way, before and after ("a plain click there takes {wire#1}, its line
{xschem select_at 50 20}"): `log_action_stash_select_at()` snaps every click's place. This is
finding F6 of the first batch's item N2 ("without a crosshair the click's line in the session
log carries the snapped place"; ruled "not built", and it has no card). With a crosshair that
stands for the pointer, the user's settings, the line is right (row L1, green before and
after). Size of the cure: the line names the place the click read when no crosshair stands
for the pointer; it changes every click's line of such a session and the rows that quote
them (`test_select_at`, the replay suites): the session log's own item. NOT built; card O4.
There is no narrower cut at the release: the line is written inside `select_object()`.

### F2 LOW, older (card O1): a press that begins a wire and takes no pin has no mark of its own, and while the persistent wire tool rests the outline is on objects that no press takes

Two classes, before and after alike. (a) At a junction of wires, at a connected wire end, and
with pin selection off at a device's pin, the press begins a wire (`add_wire_from_wire()`,
`add_wire_from_inst()`) while the outline is on the wire or the device; on the user's bench:
0 of 2424 places tried (above). (b) In the user's own settings (`persistent_command 1`),
after a wire ended by a double click the wire tool rests armed until Escape: every plain
press on the sheet begins a wire, and the outline goes on showing the object under the
crosshair as if a press took it; the status bar reads `DRAW WIRE!` meanwhile and the snap
diamond stays up (`logs/restA.txt`, `logs/restB.txt`: the same before and after). The item
does not touch (b) beyond keeping the pin's box out of it (row H10). The card names the pin.

### F3 LOW, older (card O5): with a crosshair, a pointer that crosses a snap point under the drag threshold leaves the whole selection

`jitter.tcl` (`logs/jitter.txt`, no display needed): two wires selected, the crosshair on one
of them at the press, the pointer one pixel further at the release so that the crosshair
stands on the next grid row: the selection stays as it was, before and after (with no motion
the clicked wire is kept alone). The release's two other re-selects were given the place of
the press in the first batch; this one reads the place of the release. Not built: the card
says that with a crosshair nothing changes, and clicks of a pick mode come to this branch
with no press place of their own.

### F4, CURED in the repair pass by the fallback (no pin's box while a pick waits); as handed back: LOW, made by the item as ruled (card O2): while a pick written in Tcl waits, the outline can be on a pin that the pick's click does not take

Read, not driven. `draw_hover()` knows of no pick written in Tcl; with pin selection on the
outline at a pin is the editor's pin box at the crosshair, and the pick's pin rule
(`ase::ui::sod_terminal_at`) is asked at the arrow, takes device pins only and lets a wire
win. Before, the outline there was the object under the crosshair, which is what such a pick
takes for a net. The pick's own marker and words are unchanged. Six sentences said what the
outline shows at a pin and held no longer with pin selection on: four comments ("on a pin
with a wire ending on it the outline is the wire": `src/calculator.tcl` above
`calc::pick_hover`, `src/ase_window.tcl` above `ase::ui::sod_prompt_text`,
`tests/headless/test_calc_pick.tcl`, `tests/headless/test_pin_marker_1724.tcl`) and two spec
sentences (`doc/claude/specs/ase_l.md`, `doc/claude/specs/calculator.md`). All six now say
that the outline follows the editor's own press; comments only, no row reads them. Issue
1724's own text keeps its sentence (a record of its time).

### F5 (for the gate; older, not made here): three unregistered suites of the family are red on the display arm

`test_select_at` (5 rows), `test_cadence_drag` (2), `test_wire_vertex_grab` (1), with the same
failing lines on the binary before the batch; five display suites answer nothing on
`--nogui`. The first batch's ruling R12 already names them.

### F6, CURED in the repair pass (the outline is read again at the end of `callback()`); as handed back: LOW, made by the item: after the Escape key leaves the resting wire tool, the outline at a pin under a still pointer stays on the object until the pointer moves

`logs/restA.txt`: "after the Escape key: ui_state 0 last_command 0; the outline, the pointer
not moved: {type instance ...}; after a motion: {type pin ...}". The outline is read again
at a pointer motion and at a redraw; `escape_do()` drops the last command AFTER
`abort_operation()` has redrawn. Before the item the outline did not depend on the tool, so
nothing lagged. The cure is one line, `draw_hover(0);`, where `escape_do()` drops the last
command; NOT built: it is in the Escape key's own function, outside the two cards' three
functions, and would want the Escape family run again. The same lag, read and not driven:
the key that enters the net highlight mode with the pointer still on a pin.

## What the driver must decide

(As handed back after the build. What is the driver's after the repair pass is at the end of
`## Repair pass`.)

1. **F1**: keep N8 as built with the open card O4 (my recommendation: the user's own
   settings draw the crosshair, where the line is right), or take N8's one call back until
   the session log's click line is cured.
2. **O2**: the other half of N7 stays unbuilt (ruling 2). F4 is what that leaves on the
   sheet while a Calculator or prompt pick waits; a card for the user.
3. **F6**: the one line in `escape_do()` that reads the outline again when Escape leaves
   the resting wire tool: take it in the join (the function is the Escape key's), or leave
   the lag of one motion.
4. **Join JC**: `hover_press_pin()` repeats the press's tests by hand (the net highlight
   modes, the resting persistent tool, the plain pin branch); if RB or U reshapes those
   branches of `handle_button_press()` the two must be kept in step (rows H4 to H8, H10).
5. **O1**: a mark where a press begins a wire and takes no pin, and what the outline shows
   while the persistent wire tool rests (the user's settings: after a wire ended by a double
   click, until Escape): an open card.
6. **The look card** below is a pixel thing: the suites are green, the user's eye is owed.

## About my own runs

- **Time**: read `date` at 17:16:15 (start); the last run ended at 21:06:06. The guard
  waited 540 seconds in all before the HOLD (load over 14: 60, 180, 60, 120 and 120 s). The
  HOLD stood from 18:02:40 to 20:47:00 (164 minutes): nothing of mine ran in it (a chain
  stood at the guard, 4440 s by the guard's own count for the last one); I wrote the
  resting-tool test, row H10, the sixth mutant and papers meanwhile. By the clock without
  the waits and the HOLD: about 58 minutes of the 130 at the hand-back (21:07).
- **A defect of my own first cut, found by reading and cured** (the resting wire tool, see
  "States beside the item"), and **my first account of that state was wrong** (same place).
- **Two chains of mine stopped by me, with TaskStop, while they stood at the guard** under
  the HOLD with nothing of them running: `chain3.sh` (its last steps not begun) and
  `chain5.sh` (not begun at all). Their steps were run after the HOLD by `chain6.sh` and
  `chain8.sh`, the build first. `chain4.sh` was never started.
- **One removal refused, nothing removed**: a shell loop of mine held `rm -f` of a log file
  with a variable in its path; the harness's safety check refused the whole command, nothing
  ran. I gave the files run tags and removed nothing by hand. `start.sh` removes its own
  scratch home under my folder, as the first batch's did.
- **A slip of my suite's first cut**: it cleared the modified flag with `xschem set modified 0`
  (no such setter: `xschem set_modify 0`) and took a drag back by "undo if modified", which
  took two fixture steps back (seen as row P9 red on the binary before). The drag helper now
  gives the gesture up before the release and the flag is cleared by the right verb.
- **A slip of a probe**: `lookinfo.tcl` asked `xschem window_snapshot` on the 1366x768 screen,
  where the user's saved main window is taller than the screen: `XGetImage failed`, and two
  probe runs ended there with no picture. The check now fails soft, the pictures are taken
  from the screen, and the pixel check was read on a 1920x1200 screen.
- **The copy's sources were changed on purpose** by `mutate.sh` (one test taken out at a
  time: five mutants on the first cut, six on the last code) and put back from `keep/`;
  `cmp` says they are the kept ones and the copy was built again each time.
- **The order of the last runs**: after the last CODE change (the resting-tool line) came
  the build `logs/make6.log` and every run of `chain6.sh`. After that one comment in
  `src/callback.c` and the words of row H10 were put right (no code, no row's test): built
  again (`logs/make8.log`) and the new suite and issue 2162's suite run again on the three
  arms, the new suite on the binary before too (`chain8.sh`). The family's other suites and
  the fences were not run again after that comment.
- **One output of mine was too long** (a search of the first batch's cards printed about
  sixty lines).
- No run ended at its `timeout`; nothing was signalled; one process tree at a time.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_NB1.md`: 0 HIGH, 2 MEDIUM, 5 LOW) and
the driver's rulings (`/home/analog/gbs15/R13/rulings13_NB.md`). Nothing committed. Where a sentence
above this section says otherwise, this section holds; the cards O2 and O4, the look card NB-1 and
the notes at F4 and F6 above were turned in place.

**C functions and procs changed or added in the pass (full names):**

| where | name | what |
|---|---|---|
| `src/callback.c` | `hover_press_pin()` | its last test: no pin while a command mode holds the canvas's press (`cmdmode::holds`), asked only where the pin search found a pin |
| `src/callback.c` | `callback()` | a block at its END (an `else if` behind the block that reads the position again after a view change): `draw_hover(0)` after a key press and a button release, for the outermost event, in the states the outline is drawn in |
| `src/scheduler.c` | `net_hilight_interactive()` | one line where the click mode is entered: `draw_hover(0)` |
| `src/cmdmode.tcl` | `cmdmode::holds` | ADDED: does a registered mode hold the press of a canvas now (1 or 0, never raises) |
| `src/calculator.tcl`, `src/ase_window.tcl`, `tests/headless/test_calc_pick.tcl`, `tests/headless/test_pin_marker_1724.tcl` | the four comments named in `## Join` | the sentence turned to the built state (while the pick waits the outline is the object, no pin's box) |
| `tests/headless/test_hover_pin_release_2223.tcl` | band K (rows K1 to K10), row L2 | added; L2's words and one clause turned |

### Ruling 1 (F2): the FALLBACK is built: no pin's box while a pick written in Tcl waits

**Why not the main cut.** The picks' pin rule is one Tcl proc (`ase::ui::sod_terminal_at`), but
whether a click ASKS it is each pick's own state: the Calculator's pick only with a current
selector armed and behind `calc::pick_base`; Select On Design behind `ase::ui::sod_design_shown`;
the results window's pick (`rdw::pick_*`) has no pin rule at all (plot difference is a flavour
of Select On Design, `ase::ui::plot_difference`, so it is under `ase_sod`). So C
would have to call a second Tcl proc that repeats three picks' click conditions and hands back
an instance and a pin: more than the bound's "one mark and one branch", and I could not build
and stage that soundly in this pass. Row K9 shows what the main cut would add: on its fixture
the pick's own rule takes a pin at 3 of the 6 places, where the outline is the object now.

**The mark is not a new variable.** The three picks already keep, for `cmdmode`, what each
holds on a canvas NOW (`calc::pick_held`, `ase::ui::sod_held`, `rdw::pick_held`: empty when the
pick has ended or is suspended), and each pick's every end (its click, Escape, its window
closed, a switch, a suspend by a descend) goes through its ONE release proc, which those
records follow. `cmdmode::holds <canvas> <ButtonPress-1>` reads them; `hover_press_pin()` asks
it LAST and only where the press's pin search found a pin (a call into Tcl; nothing is added
at any other place or at a motion off the pins). C: three lines of code. Nothing of the picks
is changed: issue 2162's Open 8 and what a pick's click takes are as they were.

**Staged** (row K9, display): the Calculator's own seize of the canvas (`calc::_pick_seize
.drw`: the press, the release, Escape and the double click of the canvas are the pick's),
ended by the pick's own end (`calc::pick_end cancel`, what its Escape runs). No Calculator
window was up and the pick's click itself was not driven; what the pick's rule takes was asked
at the arrow as the second reader's rows F asked it. Six places within a snap step of a pin
(the reader's five, its fifth being two):

| pointer (sheet units) | outline before the pick | while the pick waits | the pick's own pin rule at the arrow | so its click takes | the outline then is | after the pick's end |
|---|---|---|---|---|---|---|
| (140,20) on R1's upper pin, where wire 3 ends | the pin | `wire#3` | the pin `R1:P` | the pin's current | the object, as before the item (the limit) | the pin |
| (143.4,20.6) on wire 3, a little off the pin | the pin | `wire#3` | none | the net of `wire#3` | right | the pin |
| (141.2,23.5) on R1's lead under the pin | the pin | `wire#3` | none | the net of the object under the crosshair, `wire#3` | right | the pin |
| (260,20) on R2's upper pin, no wire | the pin | R2 | the pin `R2:P` | the pin's current | the object (the limit) | the pin |
| (262.5,22.5) beside that pin | the pin | R2 | the pin `R2:P` (in this view the rule reaches it; in the reader's view it did not) | the pin's current | the object (the limit) | the pin |
| (258,16.5) above it, on nothing | the pin | R2 | none | the object under the crosshair, R2 | right | the pin |

(`logs/rows_RC_display.txt`, row K9's own words; the registry said 1 while the pick waited and
0 after its end, and the canvas's press binding was the one of before.)

Row K10: ANY registered mode that holds the canvas's press takes the box away (a mode of the
row's own), and the box is back when the mode is gone. With the registry's test taken out of
`hover_press_pin()` (the ninth mutant; that is the handed-back code at these rows): K9 and K10
red. The second reader's "red at three of the five" was for the main cut; under the fallback
the row is red on the handed-back code at all six places (the pin's box was on at each).

**The first batch's confirm card C10** (`/home/analog/gbs15/R12/cards/confirm13.fc.json`, not
mine to edit; for the driver): with the fallback the outline while those picks wait is again
the object under the crosshair, so C10's title and its "0" hold as the first batch wrote them.
One sentence to add to it, so that it says what the second batch did: "Since issue 2223 the
editor's own outline shows a pin's box where a plain press takes a pin, but NOT while one of
these picks waits: then it is the object under the crosshair, as when this card was written;
where the arrow is on a device pin's own square the pick takes the pin and the outline is the
object (issue 2223, Open 2)." Had the handed-back code stood, its "0" would have needed the
pin places said (882 of the 48830 scanned on the bench, by my own table at the head).

### Ruling 2 (F3 with my F6): built at the END of `callback()`, and one line more (the driver's to keep or drop)

The block: for the outermost event, on the window it began on, after a `KeyPress` or a
`ButtonRelease`, in the states `draw_hover()` draws in: `draw_hover(0)`, which returns at once
when the outline is what it was. Nothing is added at a pointer motion. No line in `escape_do()`.

**One line more than the ruling's one place.** The ruling's row "after the key that enters the
net highlight mode" cannot be green from `callback()`: the Cadence-style keys 9 and 8 are raw
Tk bindings (`bind .drw <Key-9> {xschem hilight_net_interactive; break}` in
`src/cadence_style_rc`) that never reach `callback()`. So `net_hilight_interactive()` reads the
outline itself where it enters the click mode (one line, `src/scheduler.c`). **The driver's**:
keep it (the user's own key is then covered), or drop it and take row K6 out; the eleventh
mutant is that line.

Rows, each `xschem hover` with NO pointer motion (display):

- K5: the pointer on R2's lower pin, Ctrl-A: the outline goes from the pin to R2, and a press
  and a drag there moves the selection (the reader's first row of F3).
- K6: the pointer on R1's upper pin, `xschem hilight_net_interactive`: the outline goes from
  the pin to the object whose net the mode's click takes.
- K7: the persistent tool at rest, a wire begun by a click at R2's lower pin, the Escape key:
  the wire and the tool go, the outline is on the pin (my F6).
- K8: `en_pin_select` switched and a key press arriving: the tree binds NO key to the switch
  (the Options menu's entry is its only door, and the menu moves the pointer), so the row
  sets the variable, as a key a designer bound would, and sends a Shift key press.
- The tenth mutant (the block's `draw_hover(0)` out): K5, K7, K8 red.

NOT covered, and said in issue 2223's Limits: a state changed by a command that no key or
click of the canvas carried (a form, a script, a raw Tk binding to another command, the
Options menu).

### Ruling 3 (F4): not built; the words made true

Issue 2223's Limits now say what was measured: with Ctrl held a press at a device's pin begins
a wire from it and the box stays on the pin; with Alt the click takes nothing and the box is on
the pin. Rows K1 and K2 state both as limits. Open 5 of issue 2223 is the card (low; the
driver's recommendation: leave); the stamp is `open=5`.

### Ruling 4 (F1): N8 stays; row L2 no longer pins the snapped line as good

L2 keeps its first clause (the click keeps the arrow's object) and STATES today's line as a
limit in its own words: the line is the snapped place's, as a plain click's is, and given
again it selects ANOTHER object (a new clause: `run again selects` is not the kept wire). With
item RB's repair of the click's line that clause turns: the join turns the row to "the line
given again selects the object the session kept". Card O4 above says the reader's measure (a
replay removes the block where the session removed a wire) and that RB's repair is its cure.
Nothing of the cure is built here; nothing was written or run in `/home/analog/g13rb`.

### Ruling 5 (F5): the look card NB-1 corrected and typed again

Corrected as measured: steps 3 and 5 let the selection go by a click on an empty place (Escape
does not: `escape_deselects` is 0 in the user's settings); step 5 stands on the block's left
edge one grid row above the pin's square, where the selected block itself is under the
crosshair; step 4's "Before" says the wire. The card is above, in its place. Typed again from
its first line in the user's form at 1366x768, off screen, in a fresh scratch home
(`looktype.tcl`, the card's own start line; clicks and keys through the C event door at the
pixels a person points at, NOT a real pointer), TWICE: `logs/lookT.txt` (the code before:
`logs/lookTB.txt`) showed step 5's first wording wrong; after its correction the whole card
once more, `logs/lookT2.txt`, and every step read as the card says:

- Step 1: the Tip of the day was up and closed; a click on an empty place: nothing selected.
- Step 2: the pointer on the square of `VBG`: the outline is the pin (`type pin index 1 layer
  3 ... name {x1}`); on the code before: the label `p1` beside it.
- Step 3: the click selects the pin; Escape leaves it selected (`escape_deselects` 0); a
  click on the empty place: nothing selected.
- Step 4: the pointer on the square of `START`: the outline is the pin; the object under the
  crosshair there is the wire `wire#8`; on the code before the outline was `wire#8`.
- Step 5: a click inside the block selects it. My first wording of the step ("just inside
  the left edge, to the right of the pin") was WRONG in the card's own form: one grid step
  right of `START` the wire is still under the crosshair and the outline is the pin. Measured
  place by place with the block selected (`step5.tcl`, `logs/lookS5.txt`): on the pin's row
  (the pin's square and one step right) the outline is the pin; one grid row ABOVE or BELOW
  the pin, on the block's edge, the block is under the crosshair, the pin search still
  finds `START`, and the outline is the block. The card's step 5 says that place, and the
  second typing read it so: the pointer one grid row above the square of `START` (crosshair
  300,-510): the outline is the block `x1`, the pin search there still answers `START`
  (picture `pics/after_type_step5.png`); back on the square of `START`, the block still
  selected: the pin (the wire `wire#8` is under the crosshair). A click on the empty place:
  nothing selected. (Also measured: the WIRE that ends on `START` selected, the pointer on the pin:
  the outline is the wire; row K3 is that rule on the fixture.)
- Step 6: the sheet is not modified at the end (nothing asks at Quit).
- The line about the resting tool: after Escape the pin's box is back with no motion now
  (row K7); the outline at `START`'s square while the tool rests is the wire (the reader's
  measure), which the card's last line now says.

### Ruling 6 (rows) and the mutants

New rows: K1 (Ctrl at a pin), K2 (Alt), K3 (a selected WIRE at a pin: the outline is the wire
and a drag moves it), K4 (the resting tool in a READ-ONLY window: the pin, and the click
selects it). Each test of the repair taken out, one at a time, on the display arm
(`mutate2.sh`, `logs/rows_m3ut<n>.txt`; the sources put back from `keep/`, compared and built
again):

| taken out | rows red |
|---|---|
| `hover_press_pin()`: the net highlight modes' line | H7, K6 |
| the `en_pin_select` test | H5, K8 |
| the intuitive interface's test | H6 |
| the "device already selected" case | H4, K5 |
| `draw_hover_shape()`: the `drawtemprect()` of the pin's box | X1 X2 X3 X4 |
| the resting persistent tool's line | H10, K7 |
| NEW: the "wire already selected" case | K3 |
| NEW: `!xctx->readonly` of the resting tool's line | K4 |
| NEW: the registry's test (`cmdmode::holds`) | K9, K10 |
| NEW: `callback()`'s `draw_hover(0)` at its end | K5, K7, K8 |
| NEW: `net_hilight_interactive()`'s `draw_hover(0)` | K6 |

Every other row green in each.

K1 and K2 state limits; there is no test of the code to take out for them.

### Ruling 7 (F7): none built

### The suites, after the last change of any file

The new suite and issue 2162's on the three arms; on the display the suites that read the
outline or a pin's mark, the pick suites, the double click and the drag (`logs/chain_rB.sum`;
after the last change of C code, `logs/makeA.log` rc 0, no warning; the sources put back
after the mutants and built again, `logs/make_back3.log`):

| suite | display | nogui | logdir |
|---|---|---|---|
| `test_hover_pin_release_2223` | PASS (37), 1 skip line | PASS (13), 4 skip lines | PASS (39) |
| `test_action_pos_2162` | PASS (97), 3 skip lines | PASS (86), 8 skip lines | PASS (99), 1 skip line |
| `test_hover_highlight` | PASS | - | - |
| `test_hover_selection_repair` | PASS | - | - |
| `test_selection_look_pixels` | PASS (201) | - | - |
| `test_pin_marker_1724` | PASS (151) | PASS (81), 1 skip line | - |
| `test_calc_pick` | PASS (177) | - | - |
| `test_ase_terminal_pick_1724` | PASS (272) | PASS (272) | - |
| `test_pin_at_1724` | PASS (97) | PASS (97) | - |
| `test_dblclick_connected_grow` | PASS (189), 1 skip line | - | - |
| `test_drag_keeps_selection` | PASS (14) | - | - |
| `test_rdw_keys_1245` | PASS (107) | - | - |

The new suite of my copy on the binary before the batch (`logs/rows_RBB_<arm>.txt`): display
14 ok, 22 red (H1 H2 H3 H8 H9 H10, K1 K2 K4 K5 K6 K7 K8 and band K ending at K9, where
that tree has no `cmdmode::holds`, X1 to X4, S1 S2 S7 S8); `--nogui` 9 ok, 4 red (S1 S2 S7
S8); `--logdir` 15 ok, 23 red (the display's and L2). K3 is green there (a control: the
seventh mutant is its proof).

The fences (`logs/chain_rF.sum`):

| suite | nogui | display |
|---|---|---|
| `test_issue_stamp` | PASS (102) | - |
| `test_home_isolation` | PASS (123) | - |
| `test_startup_quiz` | PASS (683) | PASS (768) |
| `test_no_untitled_litter` | PASS (21), 1 skip line | PASS (21), 1 skip line |
| `test_selflog_grep_guard` | PASS (391) | - |
| `test_registered_banner_1626` | PASS (10) | - |

After the last edit of any file of the tree (four comments in Tcl files), the new suite once
more (`logs/chain_rC.sum`, rows in `logs/rows_RC_<arm>.txt`): display 37, `--nogui` 13 (4 skip
lines: bands H, K, X and L), `--logdir` 39; and where the regression's display lane meets it
(one launcher call with the session log on, behind `test_limits_line_in_form_2167` (38) and
`test_ase_join_run_bars_forms_2188` (29)): PASS, 39 rows (`logs/laneC.out`).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. Not run again in the
pass: the bench scans and the 2000-device timing of the build (the pass adds nothing at a
pointer motion off the pins; at a pin place one call into Tcl), and the whole regression
(the driver's).

### The join, added to `## Join` above

- **`callback()` has a hunk of mine at its END** (the `else if` after the block that ends in
  `draw_crosshair(3, 0);`, before `window_mark_lower(marked);`), and RB's three lines after
  `hand_start_event();` near its start: they do not meet.
- **`escape_do()` needs no line of mine** (my F6 is cured at the end of `callback()`): whoever
  owns it (item U) keeps only that the tool is left by the Escape that gives a wire up.
- **`hover_press_pin()`**: one more test at its end (`cmdmode::holds`). After the merge
  `/usr/bin/grep -c 'cmdmode::holds' src/callback.c` shows the call and its comment's mention;
  `src/cmdmode.tcl` must hold `proc cmdmode::holds`.
- **`src/scheduler.c`, `net_hilight_interactive()`**: the one line (above; the driver's).
- **RB's cure of the click's line and row L2**: after it, L2's last clause is red by design;
  turn it to "given again selects `wire#1`" and add the join's row: the row of issue 2224 read
  at the END OF A REPLAY without a crosshair (the same object kept).
- **The first batch's confirm card C10**: the sentence under ruling 1.
- **Comments turned again** (the same four as in the build): above `calc::pick_hover`,
  above `ase::ui::sod_prompt_text`, above `pg22_slot` in `test_calc_pick.tcl`, the head of
  band PN in `test_pin_marker_1724.tcl`; two sentences in `doc/claude/specs/ase_l.md`, one in
  `doc/claude/specs/calculator.md`, one Limits line of `doc/claude/issues/2162-*.md`.

### What is the driver's after the repair pass

1. **The one line in `net_hilight_interactive()`** (ruling 2 named one place; the user's key 9
   never reaches it): keep, or drop with row K6.
2. **Ruling 1 is the fallback**: card O2 keeps the question of the box where the pick's own
   rule takes a pin (K9's table), and C10 gets the sentence above.
3. **Row L2 turns with RB's cure** (the join), and the join's row at the end of a replay.
4. **Issue 2223, Open 5** (Ctrl and Alt held): a card for the user, low.
5. **The look card NB-1** as corrected: typed off screen, the user's eye is still owed.

### About my runs in the pass

- **Time**: `date` at the start 21:58:19; the last start (the card typed the second time)
  ended at 22:27:28. The guard waited twice (121 s and 120 s, load). About 27 minutes
  of the 70 by the clock at the hand-back, the guard's waits taken off.
- **Ruling 1's main cut not built** (said above with the reason); ruling 2 has one line more
  than its one place (said above; the driver's).
- **A slip, cured**: row K9's first cut asked for exactly two places where the pick's rule
  takes a pin; on my fixture's view it is three. The clause now asks for at least two of
  each kind and the table says three.
- **A slip, cured**: the corrected look card's step 5 was wrong as I first wrote it (above,
  ruling 5); found by typing it, put right from a place-by-place measure.
- **Tcl files of the tree were edited while a chain ran** (four comments, during the mutant
  runs): each written to a temporary file and renamed over the old one, so no start could
  read half a file; the suites that source them ran after that (the family, the fences,
  the last runs).
- The copy's sources were changed on purpose by `mutate2.sh` (eleven mutants) and put back
  from `keep/` (`cmp`: the kept ones; built again).
- Every start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, on a private Xvfb, one
  process tree at a time, each with a `timeout`; one wait of mine was a bounded loop that
  ended by itself. Nothing signalled, nothing committed, nothing written in
  `/home/analog/g13rb`, `/home/analog/gbs15/R13/NBv/` or the first batch's cards.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify13_NBc.md`: 0 HIGH, 1 MEDIUM made by the
repair pass, 4 LOW) and the driver's rulings (`/home/analog/gbs15/R13/rulings13_NB_last.md`).
Nothing committed. Where a sentence above says otherwise, this section holds.

**Code: 3 lines of C code (one line replaced by two, one condition added) and their comments;
no Tcl** (`src/callback.c`):

- `callback()`, the block at its end (ruling 1, M1): one condition more,
  `xctx->current_win_path && !strcmp(win_path, xctx->current_win_path)`: the outline is read again
  only for a key press or a button release that came through the current context's OWN canvas.
  Tabs share one canvas and are as before.
- `hover_press_pin()` (ruling 2, F1): the registry is asked as
  `expr {[llength [info commands ::cmdmode::holds]] && [cmdmode::holds {<top>.drw} <ButtonPress-1>]}`:
  where the proc is not there the answer is 0 (no mode holds, the box stays) and nothing is
  printed. `cmdmode::holds` itself never raises.

**Rows: band M, four rows, display only** (a fifth `skip:` line on `--nogui`), last in the suite
so that their windows meet no other band; row P9 reads the sheet after them:

| row | what | this pass's code | the repair pass's binary (kept aside for the run) | its test taken out |
|---|---|---|---|---|
| M1 | two windows of their own; the REAL pointer (warped) on a pin of the second, the current one; a Shift key press through the MAIN canvas, carrying the place measured from the main canvas and then a place where the second window holds a wire: the outline stays the pin, the window stays current, 0 pixels of it change; the control (the key through its own canvas) keeps it | ok | RED: the outline went (`''`), then stood on `wire#4`; 97 pixels changed | the binary before the pass is that |
| M2 | the Results window's pick armed by its own door (`rdw::open`, `rdw::pick_start`): no pin's box while it waits; the Escape KEY on the canvas: the registry 0, the press the editor's, the pin's box at the next read | ok | ok (a fence: nothing of the pass makes it) | - |
| M3 | the pointer has left the canvas: a Shift and an Escape key that carry the pin's place draw no outline, 0 pixels; with the pointer back the box is there | ok | ok (a fence) | `xctx->mouse_inside` out of `draw_hover()`: M3 RED alone (`logs/Lm12_display.out`); put back from `keep/`, compared, built again |
| M4 | `cmdmode::holds` renamed away for the row, the editor's messages captured (`xschem log`): the box is on the pin at two pins and nothing is printed about the registry | ok | RED: `tclvareval(): error executing cmdmode::holds ...: invalid command name` | the binary before the pass is that |

**Suites after the last build** (`logs/chain_L2.sum`; `make` rc 0, no warning, `logs/makeLb.log`):
`test_hover_pin_release_2223` display 41, `--nogui` 13 (5 skip lines), `--logdir` 43, all green;
`test_action_pos_2162` 97 / 86 / 99, green. On the repair pass's binary the display arm: 39 ok, 2
red (M1, M4; `logs/LB_display.out`). NOT run again in this pass: the family suites, the fences,
the lane order, the mutants one to eleven of the repair pass (their lines are untouched but for
the registry's call, whose result test, the ninth mutant's line, is as it was), the look card
(no step of it has two windows or a key). The driver runs the suites.

**Papers.** Ruling 4 (F3): the clause under ruling 1 above is put right (plot difference is a
flavour of Select On Design, under `ase_sod`). Issue 2223: two Limits lines (the own canvas, the
pointer off the canvas, a share directory without the registry) and band M in its Suite section;
its stamp is not changed. `doc/claude/code_analysis/hover_highlight_decision.md`: the sentence
about the read at the end of `callback()` says "through the context's own canvas".

**Ruling 5 (the scheduler line stays; F4), said once:** inside a graph a key press or a button
release now takes OFF the dashed outline of the graph's frame that crossing its edge had left on
(the closing reader's `graph.tcl`, row G8: 529 pixels, the frame's outline; before, it stayed
until the pointer left); and a key press on a pin costs about 0.32 ms where it cost 0.16 ms (the
reader's `tm.tcl`, 5000 keys), on an empty place the same as before. Nothing built for either.

**Ruling 6 (older, not built):** the Results window's pick stays on the canvas after its window
is closed (the same before the item): no pin's box then until Escape. The driver's card. Row M2
ends its pick by the Escape key BEFORE it closes that window, so it does not lean on that fault.

**Ruling 7:** Confirm card C3 is added to `## Cards` above.

**Join, added:** `callback()`'s end block now also names `win_path` (the function's first
parameter) and `xctx->current_win_path`; `hover_press_pin()`'s call is the `expr` above. If a
port takes `src/callback.c` without `src/cmdmode.tcl`, the editor is quiet and shows the pin's
box while a pick waits (the handed-back build's limit), nothing worse. The root the closing
reader names beside M1 (a key through another window's canvas sets the current context's mouse
fields from that canvas; the block of issue 2162 above mine reads them after a key that changes
the view) is older and not touched: a question for the driver.

**My runs in the pass:** `date` at the start 23:26:25, at the last check 23:34:09; every start behind `ok_to_run.sh` at
`nice -n 15 ionice -c 3` with a `timeout`, on a private Xvfb, one process tree at a time; three
builds (the pass's, the M3 mutant, back). The repair pass's binary was copied to
`src/xschem_rp_nb` for the red run and removed after it (`git status --short`: the 22 lines
below). Nothing signalled, nothing committed.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/code_analysis/hover_highlight_decision.md
 M doc/claude/issues/2162-the-hover-outline-and-a-press-use-one-position-the-one-the-crosshair-shows.md
 M doc/claude/specs/ase_l.md
 M doc/claude/specs/calculator.md
 M doc/claude/specs/pin_selection.md
 M src/ase_window.tcl
 M src/calculator.tcl
 M src/callback.c
 M src/cmdmode.tcl
 M src/draw.c
 M src/findnet.c
 M src/move.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M tests/headless/test_calc_pick.tcl
 M tests/headless/test_pin_marker_1724.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2223-the-hover-outline-goes-to-the-pin-a-press-would-take.md
?? doc/claude/issues/2224-the-release-that-keeps-only-the-clicked-object-asks-the-position-its-press-asked.md
?? doc/claude/left_1915_batch/receipts/R12-NB-fix.md
?? tests/headless/test_hover_pin_release_2223.tcl
```

Not in the tree: `/home/analog/gbs15/R13/NB/` (the probes `n7scan.tcl`, `n8f5.tcl`,
`nbstates.tcl`, `nbscale.tcl`, `jitter.tcl`, `lookinfo.tcl`, `restinfo.tcl`; the starts
`start.sh`, `runsh.sh`, `chain.sh` to `chain8.sh`, `mutate.sh`, `mutate.py`; of the
repair pass `looktype.tcl`, `step5.tcl`, `chainA.sh`, `chainB.sh`, `chainC.sh`, `mutate2.sh`,
`sumtab.py`, `rowsum.py`, `repair_section.md` (the draft of the section above); `logs/`,
`pics/`, `keep/`).

## The join with item RB (JC), by the driver, 12 December

Card O4 above is CLOSED. Item RB of the same batch built the cure (issue 2225: a click's line names the
place the click read), row `NB2224-L2` of `tests/headless/test_hover_pin_release_2223.tcl` turned at the
join, and issue 2224's file says so (its Open 1 reads `Built`; its stamp counts one open point). The
suite passed in the merge copy at the batch's head on the `--nogui` arm, a private display and `--logdir`
(the last fence before the whole regression).
