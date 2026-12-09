# R10-G: `u` with a line or a shape begun; pin names stay on a symbol sheet in any netlist mode

Item G of the tenth round. Issues **2045** and **2046** (both numbers used). Built on
8 December 2026 in `/home/analog/g10g` (a clone at `70c93099c`), not committed. Probes, logs
and the user-form runs: `/home/analog/gbs15/R10/G/` (`sc/` the probes, `logs/` the records,
`before/` the unrepaired binary kept from before the first build, `start.sh` the user's start
line on a scratch copy of ONE bench folder).

## Procs and C functions changed or added (full names)

Added:
- `symbol_sheet()` (src/actions.c): the one test of what a symbol sheet is (the symbol mode
  OR a `.sym` name).
- `line_run_note()` (src/actions.c, static): notes the points of a run of line pieces, in the
  fields `new_wire()` uses for a wire (`xctx->wire_run_*`).

Changed:
- `synth_pin_views()`, `pin_views_reconcile_all()`, `pin_views_reconcile_after_move()`
  (src/actions.c): each asks `symbol_sheet()` where it asked the netlist mode (one line each).
- `wire_run_step()` (src/actions.c): steps a run of LINE pieces too (asks which of
  `STARTWIRE` and `STARTLINE` is in hand; the rubber band through `new_line()` for a line).
- `new_line()` (src/actions.c): reads the run's state before its push and calls
  `line_run_note()` after the click (five lines).
- `new_wire()` (src/actions.c): ONE line, `xctx->wire_run_what = STARTWIRE;` after
  `xctx->ui_state |= STARTWIRE;` (whose run the note is; see "The repair I made on my own
  first cut").
- `leave_shape_draw_for()` (src/callback.c): answers `int` (1: a shape begun was given up);
  every other caller ignores the answer.
- `undo_gives_up_wire_or_waiting()` (src/scheduler.c): `STARTLINE` and a waiting
  `MENUSTARTLINE` count as a wire. Repair pass: a line given up says `Undo: in-progress line
  abandoned` (`statusmsg_hold()`); the function raises `undo_only_gave_up`.
- `run_core()` (src/scheduler.c), the `undo` arm only: returns after the shape gate gave a
  shape up, for `u` (`redo == 0`). Repair pass: the arm lowers `undo_only_gave_up` at its
  start and raises it around the shape gate's return and around the return of
  `undo_gives_up_gesture()` when a move or a copy alone hangs (read from `xctx->ui_state`
  BEFORE the call; no line inside `undo_gives_up_gesture()`). The three statements that quiz
  proofs quote are left letter for letter.
- `core_log_action()` (src/scheduler.c), the `undo` arm, repair pass: writes the comment line
  in place of `xschem undo` when `undo_only_gave_up` is up. `perform_action()` is not touched.
- `xschem_cmds_a()` (src/scheduler.c), the `add_symbol_pin` branch: refuses the two forms
  that make a pin when a person typed the line on a sheet that is no symbol; the replay of a
  drop asks `symbol_sheet()`. Repair pass: the sentence names one cure; the form with a
  place, a name and a direction ends in `set_modify(1)`.
- `undo_only_gave_up` (src/scheduler.c, a file-static int), repair pass: added.
- `::menu_pick_begins_gesture` (src/action_registry.tcl), last pass: added.
- `::menu_invoke_logged` (src/action_registry.tcl), last pass: one condition (it writes no
  line for a pick that only begins a gesture).
- `src/xschem.h`: the two prototypes; the field `wire_run_what` of `Xschem_ctx`.

NOT changed (the brief's neighbours): `pop_undo()`, `mem_pop_undo()`,
`abort_operation()`, `undo_gives_up_gesture()`, `abort_shape_draw()`, `create_pin()`,
`save_text()`, `addpin::place_verb`. No Tcl proc is changed; `src/startup_quiz_bank.tcl`
gains two questions.

## What is built

### Issue 2045 (`same`): `u` with a line or a shape begun

**What the user saw** (the card's "Today", measured again on the unrepaired binary; it holds):
an edit, Shift-L and a click, `u`: the edit was taken back and the line still hung on the
pointer. In a run of three line points `u` took the last piece and the line in hand stayed at
the end of the piece that was gone. An edit, a shape begun, `u`: the shape was given up AND
the edit was taken back by that press. The card had measured a rectangle; **a polygon, an arc,
a circle and the zoom box do the same** (each measured, test bench and user's form).

**The gestures taken as "a shape"**, and what each did on the unrepaired code with `u`:

| gesture (user's keys) | bit | `u` before | `u` now |
|---|---|---|---|
| a line begun, no piece down (Shift-L, a click) | `STARTLINE` | the edit before taken back, the line stays | the line given up, nothing else |
| a run of line pieces | `STARTLINE` | the last piece goes, the line in hand stays at its far end | the last piece goes, the line in hand starts where that piece started |
| a rectangle (`r`, a click) | `STARTRECT` | given up AND the edit before taken back | given up, nothing else |
| a polygon (Shift-P, clicks) | `STARTPOLYGON` | the same | given up whole, nothing else |
| an arc (Shift-C, two clicks) | `STARTARC` | the same | given up, nothing else |
| a circle (Ctrl-Shift-C, two clicks) | `STARTARC` | the same | given up, nothing else |
| the zoom box (`z`) | `STARTZOOM` | the same | given up, nothing else (decision 3) |
| Shift-L pressed, no click yet | `MENUSTART` + `MENUSTARTLINE` | the edit taken back, the command still waits | the command given up, nothing else |
| `r`, Shift-P, Shift-C pressed, no click yet | `MENUSTART` + a shape bit | the command given up AND the edit taken back | the command given up, nothing else |

**The cause** is in the issue file. **What changed:** `new_line()` notes its run
(`line_run_note()`), `wire_run_step()` steps it, `undo_gives_up_wire_or_waiting()` knows a
line, and the `undo` arm of `run_core()` stops after `leave_shape_draw_for()` gave a shape
up. The four shapes and the zoom box need no code of their own: they are one gate.
Both undo kinds, fluid editing on and off (rows L, S of the suite). `U` afterwards and the
walk of `u` and `U` to the ends against a hand list: rows L-10 to L-12, S-3 to S-5, and the
user's form below. What is selected rides along: rows X0, X1 and the user's form with `x1`
and `V1` selected.

### Issue 2046 (`one-test`): pin names on a symbol sheet

**What the user saw** (the card's "Today", measured again; it holds, and the three cases the
card names as not measured are measured): on a `.sym` sheet in ANY mode that is not the symbol
mode (Spice, VHDL, Verilog, tEDAx, Spectre), with the undo on disk, the first `u` took the
names of all pins off, and `U` brought a pin back with no name. Not measured by the card, now
measured on the unrepaired binary:
- **a pin moved without its name in such a mode:** the name stayed behind (rows M-*-0);
- **the name moved without its pin:** the pin did not note the new place, so a save would have
  written the old one (rows M-*-2);
- **a pin copied:** no name on the copy (M-*-3); **Symbol > Pin names > `Hide all pin
  names`:** nothing happened (M-*-4);
- **a netlist asked for** (`xschem netlist`) in the mode Spice: all names left the sheet
  (M-spice-6);
- **a reload:** nothing fails; the reload puts a `.sym` sheet back in the symbol mode (M-*-5).

**The three places** are `synth_pin_views()`, `pin_views_reconcile_all()` and
`pin_views_reconcile_after_move()`; **the one test** is `symbol_sheet()` (the symbol mode OR a
`.sym` name), called at all three and at a fourth place that by its own comment must make what
the move makes (the replay of a pin's drop in the `add_symbol_pin` branch). `pop_undo()` and
`mem_pop_undo()` needed no change: `pop_undo()` already calls `synth_pin_views()`.

**The typed command.** I grepped the suites first, as the brief asks. `test_sch_add_pin` and
`test_perform_action_add_pin_stubs` do not give the symbol's command on a schematic, but
**five registered suites do, with `-place`, on a schematic bench with devices in the mode
Spice**, and two of them put the pin DOWN there and walk `u` and `U` over it:
- `test_given_up_leaves_no_step_1977`: rows `G-sympin-0` to `G-sympin-12` and `GR-sympin-*`
  (in hand, given up by Escape, `u`, `U`; put down; `u`; `U`);
- `test_in_hand_not_written_at_the_way_down_1956`: rows `P1` to `P5` and the `pin` arm of its
  table of things in hand;
- `test_shape_draw_gate`: the row `B <shape> + add_symbol_pin` of every shape;
- `test_paste_modify_flag_0244`: the `add_symbol_pin` arm of its table E2;
- `test_add_wire_label`: the `sympin` arm of its table 0241 H.
And the menu Symbol > `Place symbol pin` gives the BARE command on a schematic (it opens the
form, which places a schematic pin there). So, as the brief rules, the refusal is narrowed
(decision 5): it refuses the two forms that make a pin (`-place`; a place, a name and a
direction) **when a person typed the line** (the Command window, Tools > `Execute TCL
command`: `typed_load_asks()`, the test issue 1994 made for a typed `xschem load`), on a
sheet that is no symbol. The bare command, a script, a suite and a session with no display
are as before. This is the card's own word ("typed"), and it leaves every suite as it was.

### Rows of older suites that moved

- `test_shape_draw_gate`, row `E4 undo still undid the wire`: it held the old behaviour as a
  control ("undo must still do its job with a shape armed on top of it"): one `xschem undo`
  with a rectangle begun gave the rectangle up and took back the wire. It is now two rows:
  `E4 that undo took back nothing else (issue 2045)` (3 wires) and `E4 the next undo undid the
  wire` (2 wires). This is the card's chosen option, row for row. Seen red on the new build
  before the turn: `FAIL: E4 undo still undid the wire -> {3} (exp {2})`
  (`logs/fam_test_shape_draw_gate_nogui.txt`).
- No other row of any suite moved.

### Suites (both registered in BOTH lists, before `test_no_untitled_litter`)

(The first cut's counts; the last state, after the repair pass, is in the table of "What
ran in the repair pass" below.)

| suite | checks no display / display | red on the unrepaired binary |
|---|---|---|
| `test_u_gives_up_a_line_or_a_shape_2045` | 149 / 149 | 55 of 149 (`logs/before2_*.txt`; 54 of 147 before rows X9, X10 were added) |
| `test_pin_names_stay_on_a_symbol_sheet_2046` | 133 (R0 to R9 skipped: a line is typed at a door only with a display) / 143 | 46 of 133; 53 of 143 |

**How each row was seen red:** the unrepaired binary was kept from before the first build
(`/home/analog/gbs15/R10/G/before/xschem`, md5 `9ae26156c7521fbd4221bc91b0e0fd53`, the build
of `70c93099c`) and each suite was run on it through `run_suites.sh` with `XSCHEM=` that
binary and `XSCHEM_SHAREDIR=` the copy's `src` (`logs/before_*.txt`).
- 2045, red before: `L-<undo>/<fluid>-1`, `-2`, `-6`, `-8`, `-9`, `-10` (4 combinations);
  `S-<shape>-<undo>-1` and `-2` (5 shapes, 2 undo kinds); `A-line-1`, `A-line-2`, `A-rect-1`,
  `A-polygon-1`, `A-arc-1`; `X0`, `X1`, `X2`, `X3`, `X8`, `X10`. Row `X9` guards issue 2007's
  own rule and is green on the unrepaired binary; it was red on this item's first cut (see
  "The repair I made on my own first cut"). The other rows are the frame (a line in hand, the
  pieces as drawn, Escape as before, `U` with a shape begun as before, a wire as issue 2007
  left it) and were green before and after.
- 2046, red before: `N-<mode>/disk-1`, `-2`, `-4`, `-5` for the five modes that are not the
  symbol mode (20); `M-<mode>-0`, `-1`, `-2`, `-3`, `-4` for the same five (25); `M-spice-6`;
  on the display arm also `R0`, `R1`, `R3` to `R7` (7). Green before and after: every row
  with the undo in memory, every row in the symbol mode, the reload rows, `F`, `R8` to `R11`.
- No row reads what the Command window was told (the refusal is read as the typed line's
  answer). Both suites were still run once with `--logdir`, as the full regression's display
  lane runs them: 149 and 143 checks, all pass (`logs/log_*_logdir.txt`).

### Quiz (topic counts read from the bank after the change)

- `undo-gives-up-a-shape-begun` (multiple choice), topic `Lines and shapes` (a new topic: 1).
  `Undo` holds 7 and `Editing` 6 already (the cap is 6), `Wires` would have reached 6.
- `pin-names-stay-in-any-netlist-mode` (true/false, the statement is FALSE), topic
  `Labels and pins` (now 3).
- No existing question is made wrong: the two questions of issue 2007 name the wire only, and
  their proofs still match (`test_startup_quiz` green).
- `info complete` of the bank answers 1; `check_lists.tcl`: 306 questions, no id twice.
- Repair pass: the `why` of `undo-gives-up-a-shape-begun` names the status line's word for a
  shape and for a line, and its proof gains two text matches (the two words in the source);
  no new question (`CIW and action log` holds its six). `test_startup_quiz` again on both
  arms after it: see the last lines of `logs/verdicts.txt` (`end3`).

### Papers

- `doc/claude/issues/2045-u-with-a-line-or-a-shape-begun-gives-it-up-and-nothing-else.md`,
  `doc/claude/issues/2046-pin-names-stay-on-a-symbol-sheet-in-any-netlist-mode.md` (stamps
  valid: `ISSUE-STAMP: ok (0 problems)`).
- `doc/claude/issues/2007-...md`: its Limits line and its Open 2 say that issue 2045 built
  the rule; its stamp reads `open=2`.
- `doc/claude/WIRING.md`, section 2.1: the sentence "A line and the shapes are NOT on this
  road" is replaced by the paragraph on issue 2045.
- `doc/claude/TEST_LESSONS.md`, section 5: one lesson ("both arms" means the arms a suite is
  registered for).

## The user's form (their start line, a copy of their settings, real keys and mouse)

`start.sh` (the ninth round's look's, pointed at this copy; the scratch root is a copy of
ONE bench folder, the other library folders are links: COMMON.md, point 57). Tip of the day
on, closed with its `Close`. Probes `sc/u1.tcl`, `sc/p1.tcl`, `sc/r1.tcl`; records
`logs/b_*.txt` (the unrepaired binary through a share folder `before/src`) and `logs/a_*.txt`.
Every generated key carries the pointer's place, every click a time (the look's F5).

**2045, on `tb_bandgap.sch`** (an own edit first: a wire drawn; then the gesture; then `u`
until nothing changes and `U` until nothing changes). Copied from the records:
- before, a line (`b_u_line`): `u #1: ... wires=11 ... ui_state=4 last_command=4` (the edit
  gone, the line in hand); `u #2: nothing changes`.
- after (`a_u_line`): `u #1: ... wires=12 ... ui_state=0`; `u #2: ... wires=11`; `u #3:
  nothing changes`; `U #1: ... wires=12`; `U #2: nothing changes`.
- before, a run (`b_u_linerun`): `u #1 lines=1`, `u #2 lines=0`, `u #3 wires=11` with
  `ui_state=4` all along; after (`a_u_linerun`): `u #1 lines=1 ui_state=4`, `u #2 lines=0
  ui_state=4`, `u #3 ui_state=0` (given up), `u #4 wires=11`, `u #5 nothing changes`; `U`:
  `wires=12`, `lines=1`, `lines=2`, nothing.
- before, each of rectangle, polygon, arc, circle, zoom box (`b_u_rect` ...): `u #1: ...
  wires=11 ... ui_state=0 ... status line: 'Undo: in-progress shape abandoned'` (one press:
  the shape and the edit); after (`a_u_rect` ...): `u #1: ... wires=12 ... ui_state=0 ...
  'Undo: in-progress shape abandoned'`; `u #2: ... wires=11`; `u #3: nothing changes`;
  `U #1: ... wires=12`; `U #2: nothing changes`. The five are alike line for line.
- the command waiting, before: Shift-L then `u`: `wires=11 ... ui_state=65536` (still
  waits); `r` then `u`: `wires=11 ... ui_state=0`. After, both: `u #1: wires=12 ui_state=0`,
  `u #2: wires=11`.
- `x1` and `V1` selected before the gesture (`a_u_linerun_sel`, `a_u_rect_sel`): `selected=2
  {instance:x1 instance:V1}` on every line of the walk.
- 1366x768 (`a2_u_linerun_1366`, `a2_u_rect_1366`; the rows clicked are inside the screen:
  the main window of the copied settings is 1307x1040 and taller than that screen): the same
  walks, line for line (`u #1 lines=1`, `u #2 lines=0`, `u #3 ui_state=0`, `u #4 wires=11`,
  `u #5 nothing changes`; the rectangle: `u #1 wires=12 ui_state=0`, `u #2 wires=11`). The
  first two runs at that size (`a_u_*_1366`) clicked below the screen's edge and are not
  counted.

**2046, on `bandgap.sym`** (6 pins): Options > Netlist format / Symbol mode > `Spice
netlist`, the undo on disk.
- before (`b_p_spice`): `2 after u: pins=6 texts=2 {@name @symname} ; painted START=0`;
  `3 after U:` the same; the form's pin NEWP: `4 ... pins=7 texts=3`; `6 after U: pins=7
  texts=2 ... painted NEWP=0`.
- after (`a_p_spice`, and the same at 1366x768 in `a_p_spice_1366`): `2 after u: pins=6
  texts=8 {@name @symname CLK EN_N START VBG VCC VSS} ; painted START=1`; `3 after U:` the
  same; `4 ... pins=7 texts=9`; `5 after u: pins=6 texts=8`; `6 after U: pins=7 texts=9 ...
  painted NEWP=1`; `7 the pin START moved 40 down without its name: its name was at {-125
  -44}, is at {-125 -4}`; `9 the NAME of VBG moved 40 up without its pin ... the pin's
  name_dy=-44` (was `-4`).
- the symbol mode as opened (`a_p_symbol`): the same lines, word for word, as in the mode
  Spice. (`painted START=0` right after the form's drop is the probe's: the picture is taken
  with the new pin selected; it reads so in the symbol mode too.)

**The typed command and the cures its sentence names, followed by hand** (`a_r_typed`,
`a_r_typed_1366`), on the bench with an unsaved edit. THIS IS THE FIRST CUT'S SENTENCE; the
repair pass took its second cure out (R2), and the sentence as it is now is in card G1:
- `xschem add_symbol_pin -place` typed in the Command window: its log shows `add_symbol_pin:
  not done. This sheet is a schematic, not a symbol: the name of a symbol pin would not stay
  on it. For a schematic pin use Symbol > Place symbol pin; to draw a symbol here, choose
  Options > Netlist format / Symbol mode > Symbol global attrs first.` (in view: `the last
  line is in view: 1`, wrapped, at both screen sizes; the Command window at 1366x768 is
  `659x292+352+225`). After it: `wires=12 ... ui_state=0 modified=1 ... {tb_bandgap~.sch}`,
  as before it; `u`: `wires=11`; `U`: `wires=12`.
- the same with `600 -300 TYPEDPIN in`: the same sentence, `pins(layer 5 boxes)=0`.
- cure 1, Symbol > `Place symbol pin`: the form `Add Pin`, `verb add_sch_pin`, a click:
  `devices=27`; `u`: `devices=26`.
- cure 2, Options > Netlist format / Symbol mode > `Symbol global attrs`, the command typed
  again: `ui_state=16424` (the pin on the pointer), a click: `pins(layer 5 boxes)=1 texts=6`
  with `CUREPIN` among the names; `u`: `pins=0 texts=5`; `U`: `pins=1 texts=6`, `CUREPIN`
  there. Back to `Spice netlist` after one more `u`.
- the bare command typed: `Add Pin form up=1 ; verb add_sch_pin`.

## States beside the item that were tried

On the test bench of the suites, without a display and with one (`sc/states.tcl`, records
`logs/states_nogui.txt`, `logs/states_gui.txt`; the two read alike line for line where both
ran):
- **A block one level down:** an edit, Shift-L, two clicks; `u` four times: the piece, the
  line given up, the edit, nothing.
- **The autosave off:** the same walk; nothing beside the cell.
- **A read-only sheet** (no display; with one the refusal is the modal box `Read-only
  view`): Shift-L and `u` are refused as before; nothing in hand, nothing taken back.
- **A symbol sheet in the mode Spice:** a line run and `u`, `u`, `U`: the piece goes, the line
  is given up, the piece is made again; the names `{A B}` on every line.
- **A pin deleted on that sheet:** its name goes with it; `u`: both back; `U`: both gone.
- **A pin copied with Ctrl-c, Ctrl-v and a click on that sheet:** the names `{A A B}`; `u`:
  `{A B}`; `U`: `{A A B}`.
- **The symbol pin's command given by a SCRIPT on the bench** (the Limit): put down:
  `pins=1 texts={SCRPIN}`; `u`: gone; `U`: `pins=1 texts={}`, the pin's name attribute
  `SCRPIN`. As before this item.
- **`U` with a line begun and an edit to redo** (decision 1): the edit is made again and the
  line stays in hand, as before.
- **A polygon of four points:** `u` gives it up whole; the next `u` takes the edit.
- **A run of five line pieces:** `u` eight times: 4, 3, 2, 1, 0 pieces with the line in hand,
  the line given up, the edit, nothing; `U` eight times: the edit, 1 to 5 pieces, nothing.
- **`xschem undo` given as a command with a rectangle begun:** the rectangle is given up, the
  edit stays; again: the edit is taken back.
- **A click after `u` gave a line up:** a new line begins (the command is still on, as after
  the first Escape); Escape, Escape lets it go.
- **A second tab** (display): a line run with one piece down, a new tab and back: `u` takes
  the piece with the line in hand, `u` gives the line up, `u` takes the edit: the run's
  record is the window's own (`xctx`).
- **Things selected:** two devices before a line run and before a rectangle (rows X0, X1;
  `x1` and `V1` in the user's form): selected on every line of the walk.
- **Something else moved the undo list in mid-run** (rows X2, X3): `u` gives the line up and
  steps nothing.
- **A line left hanging when `w` is pressed, a wire left hanging when Shift-L is pressed**
  (rows X9, X10, `sc/coarm.tcl`): see "The repair I made on my own first cut".
- **An unsaved edit under the refusal** (rows R3 to R5; the user's form): the sheet, the
  `*`, the undo list and the autosave file (byte for byte) are as they were.
- Not met by this item: an ASE-L session window, a campaign, `Re-run Point`, a run directory,
  a second xschem on the bench (nothing is written or removed at a new moment; no box is
  added; no wait is added).

## The repair I made on my own first cut

Doing the reader's work on the first cut I tried a line left in hand when `w` is pressed
(`sc/coarm.tcl`, on both binaries). `w` does not give a line begun up (older), so after the
wire's clicks BOTH bits are set (`ui_state=5`), and the clicks go to the wire. On the
unrepaired binary `u` then stepped the wire's run (issue 2007); **on my first cut it gave
both up and stepped nothing**, because `wire_run_step()` answered 0 when both bits were set.
Repaired: `xctx->wire_run_what` notes whose run the note is (one line in `new_wire()`, one in
`line_run_note()`), and with both bits set `wire_run_step()` steps that one. Rows `X9` (green
on the unrepaired binary, red on the first cut `{6 6 0 1}`, green now) and `X10` (the mirror
case, a wire left hanging under a line run: red on both earlier binaries `{2 2 0 5}`, green
now). The first cut's binary is kept as `/home/analog/gbs15/R10/G/mid/xschem`
(`logs/mid_*.txt`, `logs/before2_*.txt`).

## What ran, with the verdict lines

Everything at `nice -n 15 ionice -c 3`, one process tree at a time, through
`tests/headless/run_suites.sh` (`env -u DISPLAY AUDIT_DISPLAY=private`; with and without
`--nogui`), the load read before every start (`logs/waited.txt`: four waits of 60 s, load 15
to 23, all before 20:31; one diagnostic start of the user's form at 20:20 was made at a load
of 20, my slip: the read was printed and not acted on, and every later start went through the
gate). GO was at 20:13:56; the last run ended at 21:01:52. Verdict lines:
`logs/verdicts.txt`; each run's own record: `logs/<tag>_<suite>_<arm>.txt`.

Builds: `make -C src`, serial: `make exit=0`, the same six older warnings (none in a line of
this item), twice (the first cut, the repair).

**My two suites** (last build, `logs/rep_*`):

| suite | no display | display |
|---|---|---|
| `test_u_gives_up_a_line_or_a_shape_2045` | `RESULT: ALL PASS (149 checks)` | `RESULT: ALL PASS (149 checks)` |
| `test_pin_names_stay_on_a_symbol_sheet_2046` | `RESULT: ALL PASS (133 checks)`, `skip: R0 to R9` | `RESULT: ALL PASS (143 checks)` |

With the action log on (`--logdir`, display): `ALL PASS (149 checks)` and `ALL PASS (143
checks)`.

**The family and the fences.** Each once per arm it is registered for on the first cut
(`logs/fam_*`), and the ones on the road of the repair once more after it (`logs/rep_*`,
marked `+`). "h" = registered for the arm without a display only; "none" = not registered,
run by hand.

| suite | no display | display |
|---|---|---|
| `test_u_steps_a_wire_run_2007` + | ALL PASS (144) | ALL PASS (144) |
| `test_given_up_leaves_no_step_1977` + | ALL PASS (152) | ALL PASS (181) |
| `test_click_leaves_nothing_1976` + | ALL PASS (63) | ALL PASS (63) |
| `test_scripted_shape_undo` + | ALL PASS | ALL PASS |
| `test_sch_add_pin` (h) | ALL PASS (34) | ALL PASS (25) |
| `test_add_pin_lib_symbol_view` (h) | ALL PASS | ALL PASS |
| `test_modify_symbol_pins` (none) | ALL PASS | ALL PASS |
| `test_perform_action_add_pin_stubs` (none) | ALL PASS | ALL PASS |
| `test_undo_snapshot_checked_1973` | ALL PASS (24) | ALL PASS (29) |
| `test_mem_undo_header_1914` | ALL PASS (20) | ALL PASS (20) |
| `test_fluid_capture_1817` + (row V1) | ALL PASS | ALL PASS |
| `test_shape_draw_gate` (h) + | first cut: `1 FAILED (420 passed)`, the row `E4` that held the old behaviour; turned: ALL PASS (422), twice | not registered there (see below) |
| `test_placement_wire_gate` (h) + | ALL PASS (189) | not run |
| `test_sympin_drop_log` (none; needs Tk) | self-skip (no Tk) | ALL PASS |
| `test_in_hand_not_written_at_the_way_down_1956` | ALL PASS (53) | ALL PASS (57) |
| `test_crossview_paste` (h) | ALL PASS | not run |
| `test_paste_modify_flag_0244` | ALL PASS (445) | ALL PASS (445) |
| `test_add_wire_label` | ALL PASS (234) | ALL PASS (223) |
| `test_in_hand_given_up_when_sheet_replaced_1996` + | ALL PASS (17) | ALL PASS (35) |
| `test_issue_stamp` (h) +, last after the last paper | ALL PASS (102) | |
| `test_home_isolation` (h) + | ALL PASS (123) | |
| `test_startup_quiz` + | ALL PASS (503) | ALL PASS (588) |
| `test_ase_saved_results_1705` | ALL PASS (79) | ALL PASS (92) |
| `test_registered_banner_1626` (h) + | ALL PASS (10) | |
| `test_no_untitled_litter` + | ALL PASS (21) | ALL PASS (21) |
| the wire-editing suites (`tests/headless/wireedit/run_wireedit.sh`, no display) + | `WIREEDIT: ALL PASS`, twice | |

- **`test_shape_draw_gate` on the display arm is not a verdict.** My first chain started
  every family suite on both arms. That suite is registered for the arm without a display
  only: with a display its table of competing commands opens the modal `Enter text` dialog
  (`xschem place_text`) and waits. I read the window's title on my own Xvfb and stopped the
  run by its pid. The lesson is added to `doc/claude/TEST_LESSONS.md`, section 5.
- The wire-editing runner left `untitled~.sch` in the root of the copy (the ninth round's
  finding F3 of item G, older); removed after each of its two runs.
- The four files my first pins probes wrote into the ninth round's look folder
  (`/home/analog/gbs15/R9/L/logs/*_view.svg`, through that look's `painted` helper) are
  removed; the probe now writes its picture into this item's folder.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10g`: 2 terminators, `hcases`
  and `dcases` end at `test_no_untitled_litter`, no entry twice; the quiz bank complete.

## The repair pass (the second reader's findings; rulings `/home/analog/gbs15/R10/rulings10_G.md`)

The reader's report: `/home/analog/gbs15/driver/verify10_G.md` (0 HIGH, 1 MEDIUM, 4 LOW).
Started 21:35, 8 December; the first pass's binary is kept as `/home/analog/gbs15/R10/G/p1/xschem`
(md5 `e138e724101b3f43f60d9ee2f68125a8`) and every new row was seen red on it
(`logs/p1_*.txt`). Everything above this section describes the first cut where it does not
say "repair pass"; what follows is the last state.

**R1 (the reader's F1, my F3): the session log.** Built at the one place that writes the
press's line, the `undo` arm of `core_log_action()`: when the press only gave something up
whose start is not in the log, it writes `# undo: what was begun is given up, no edit is
taken back` in place of `xschem undo`. The line goes through `log_action()`, so it counts
as the press's own (`actionlog_cmd_logged`) and neither `dispatch_input_action()` nor the
Command window's `ciw_log_outcome` adds `xschem undo`; the Command window shows the comment.
`perform_action()` and the two `log_action("xschem undo ...")` literals are as they were
(`test_selflog_grep_guard`: ALL PASS, 391 checks).
- Cured: a line begun, the line command waiting, a rectangle, a polygon, an arc, a circle,
  the zoom box (the must), and the two siblings at the same site: **a wire begun** (the same
  return, `undo_gives_up_wire_or_waiting()`) and **a move or a copy on the pointer**. The
  move needed NO line in `undo_gives_up_gesture()`: the `undo` arm reads `xctx->ui_state`
  before the call (`STARTMOVE` or `STARTCOPY` with none of `STARTMERGE`, `START_SYMPIN`,
  `PLACE_SYMBOL`, `PLACE_TEXT`). So there is no STOP for the move and **no card G6**.
- Rows `G-line`, `G-run0`, `G-rect`, `G-polygon`, `G-arc`, `G-circle`, `G-zoom`, `G-wire`,
  `G-move` of the 2045 suite, each by replay: an edit that IS in the log (a wire drawn with
  `w`, two clicks, Escape), the thing begun, `u`; the lines the log gained given again to
  the bench as saved; the row reads `{edit kept} {the two sheets are the same} {an xschem
  undo among the lines} {a comment among them}`: `{1 1 0 1}`. On the first pass's binary
  each read `{1 0 1 0}`. `G-real`: a `u` with nothing in hand still writes `xschem undo`.
  The rows need the session log: they print `skip:` under `--nolog` and run under
  `--logdir` (165 checks there).
- **The paste, measured, and it is NOT as the ruling took it** (`sc/plog.tcl`,
  `logs/plog_r2.txt`, `logs/plog_before.txt`, both binaries alike): RD clicked, Ctrl-c,
  Ctrl-v, `u`: the log gained `xschem wire ... | xschem select_at 350 0 | xschem copy |
  xschem undo`. There is NO line for the paste itself, so those lines given again take back
  the edit (4 wires in the session, 3 after the replay). The ruling asks that a paste keeps
  its `xschem undo` and gets a row for it: built so (row `G-paste` reads that the line is
  there and no comment is), and the replay's difference is finding F4 below and card G9.
  I did not cure it: a paste given as a COMMAND (`xschem paste`, `xschem merge`) has its
  start in the log and needs the line, and the two cannot be told apart where the line is
  written.

**R2 (F2): the sentence.** It reads now: `add_symbol_pin: not done. This sheet is a
schematic, not a symbol: the name of a symbol pin would not stay on it. For a schematic pin
use Symbol > Place symbol pin.` Row `R7` reads that it ends with that cure and does not
name `Symbol global attrs` (red on the first pass's binary: `{0 1}`). The account of the
symbol mode is in issue 2046's Limits.

**R3 (the reader's decision 2): the line's word.** `u` that gives a line begun up, or the
line command that waits, says `Undo: in-progress line abandoned` on the status line (held,
as the shape's word). Rows `T0` (a line begun), `T2` (the command waiting): red on the first
pass's binary; `T1` (a step back says no such word), `T3` (a wire says none), `T4` (the
shape's word as before): green on both.

**R4 (my F1): `xschem add_symbol_pin <x> <y> <name> <dir>` marks the sheet.** One line,
`set_modify(1)`, at the end of that form. I ran every suite that gives the form: the
registered `test_placement_wire_gate` (189) and `test_crossview_paste` pass, and so do the
unregistered `test_perform_action_apply_pin_prop`, `test_empty_value_swallows_token_0183`
(69), `test_sympin_drop_log` (display) and `test_verb_noun_copy_move` (display; it skips itself without one). No suite
reads the old state: no STOP, **no card G7**. Rows `C0` (the pin, `modified` 1, the autosave
file `sy~.sym` beside the symbol), `C1` (the `*` in the title, display), `C2` (File > `Clear
Schematic` asks `save file?`; answered Cancel, the pin is still there; display), `C3` (`u`
takes the pin and its name back). On the first pass's binary: `C0` `{3 {A B NEWC} 0 {}}`,
`C1` no `*`, `C2` `{{} 0 untitled.sch}` (nothing asked, the sheet cleared, the pin gone),
`C3` red too.

**What ran in the repair pass** (`logs/verdicts.txt` from the line `---- repair pass`; one
process tree at a time at `nice -n 15 ionice -c 3`; the load was read before every start and
never stood above 14 in this pass: no wait; the first cut had waited 4 minutes in all). The
build: `make exit=0`, no warning. Every suite the first cut ran, once per arm it is
registered for, after the last change to the code and to the suites:

| suite | no display | display | display, session log on (`--logdir`) |
|---|---|---|---|
| `test_u_gives_up_a_line_or_a_shape_2045` | ALL PASS (154), `skip: G rows` | ALL PASS (154), `skip: G rows` | ALL PASS (165) |
| `test_pin_names_stay_on_a_symbol_sheet_2046` | ALL PASS (135), `skip: R0 to R9`, `skip: C1, C2` | ALL PASS (147) | ALL PASS (147) |
| `test_u_steps_a_wire_run_2007` | ALL PASS (144) | ALL PASS (144) | ALL PASS (144) |
| `test_given_up_leaves_no_step_1977` | ALL PASS (152) | ALL PASS (181) | ALL PASS (181) |
| `test_click_leaves_nothing_1976` | ALL PASS (63) | ALL PASS (63) | ALL PASS (63) |
| `test_scripted_shape_undo` | ALL PASS | ALL PASS | |
| `test_sch_add_pin` (h) | ALL PASS (34) | ALL PASS (25) | |
| `test_add_pin_lib_symbol_view` (h) | ALL PASS | ALL PASS | |
| `test_modify_symbol_pins`, `test_perform_action_add_pin_stubs` (none) | ALL PASS | ALL PASS | |
| `test_undo_snapshot_checked_1973` | ALL PASS (24) | ALL PASS (29) | |
| `test_mem_undo_header_1914` | ALL PASS (20) | ALL PASS (20) | |
| `test_fluid_capture_1817` | ALL PASS | ALL PASS | |
| `test_shape_draw_gate` (h) | ALL PASS (422) | | |
| `test_placement_wire_gate` (h) | ALL PASS (189) | | |
| `test_crossview_paste` (h) | ALL PASS | | |
| `test_sympin_drop_log` (none; needs Tk) | | ALL PASS | |
| `test_in_hand_not_written_at_the_way_down_1956` | ALL PASS (53) | ALL PASS (57) | ALL PASS (57) |
| `test_paste_modify_flag_0244` | ALL PASS (445) | ALL PASS (445) | ALL PASS (445) |
| `test_add_wire_label` | ALL PASS (234) | ALL PASS (223) | ALL PASS (223) |
| `test_in_hand_given_up_when_sheet_replaced_1996` | ALL PASS (17) | ALL PASS (35) | ALL PASS (35) |
| `test_issue_stamp` (h), last after the last paper | ALL PASS (102) | | |
| `test_home_isolation` (h) | ALL PASS (123) | | |
| `test_startup_quiz` | ALL PASS (503) | ALL PASS (588) | |
| `test_ase_saved_results_1705` | ALL PASS (79) | ALL PASS (92) | |
| `test_registered_banner_1626` (h) | ALL PASS (10) | | |
| `test_no_untitled_litter` | ALL PASS (21) | ALL PASS (21) | |
| new for R1, the log site and its readers: `test_selflog_grep_guard` (h) | ALL PASS (391) | | |
| `test_perform_action_undo`, `test_perform_action_redo` (display lane) | | | ALL PASS, ALL PASS |
| `test_selflog_output` (display lane) | | | ALL PASS (90) |
| `test_drag_abort_backup_1716` | ALL PASS (74) | | ALL PASS (113) |
| `test_replay_door_1619` | ALL PASS (63) | | ALL PASS (65) |
| `test_select_log_1620` | ALL PASS (31) | | ALL PASS (34) |
| `test_edited_sheets_say_it_1950` | ALL PASS (12) | | ALL PASS (33) |
| new for R4, unregistered: `test_perform_action_apply_pin_prop`, `test_empty_value_swallows_token_0183` (69) | ALL PASS | | |
| `test_verb_noun_copy_move` (none) | self-skip | ALL PASS | |
| the 58 wire-editing suites, once, at the end, through `run_suites.sh --nogui` by path | 58 PASS, no other verdict | | |

`test_readonly_guard` (unregistered, a banner of its own) gives the launcher no verdict
line (`NORESULT`); its output holds no `FAIL` line. It left `xschem_library/examples/Q1~.sch`
in the copy (the autosave of its own control row, `xschem wire 10 10 200 10` on the tree's
`Q1.sch`: older, not this item's; the file holds that wire and no pin). Removed.

The user's form in this pass: thirteen starts (`logs/c_*.txt`): the ten card runs, R4 on
`bandgap.sym`, the reader's replay probe for R1, and card G1 at 1366x768.

**R5: papers.** Issue 2046, Limits: what "typed" covers (a proc of the user's own, a
timer's handler, a line on the port or the pipe while a typed line waits); the undo in
memory; why the sentence names one cure. Issue 2045, Limits: no band after a step back until
the pointer moves (not built, the band's drawing is not touched); what the log still says
`xschem undo` for. Issue 2045's Open list gains the polygon (5). `doc/claude/WIRING.md`
holds the log's rule and the line's word.

## Last pass (the closing read's findings; rulings `/home/analog/gbs15/R10/rulings10_G2.md`)

The closing read: `/home/analog/gbs15/driver/verify10_G2.md` (0 HIGH, 2 MEDIUM, 3 LOW).
Started 22:26, 8 December. This section and the cards below are the last state.

**S1 (F1 and F2, one cause): BUILT, no STOP.** A gesture begun from the menu bar had its
start in the log (`xschem wire`, `xschem line gui`, `xschem rect`, `xschem move_objects`);
given again that line left a command waiting for ever, and since this item `xschem undo`
there lets the waiting command go and takes nothing back.
- **Where the line came from, read first:** of the doors of a hand only the MENU BAR wrote
  it. The context menu's table (`ctxmenu_log_cmd`, src/callback.c) holds nothing for a
  gesture's start ("whose replayable form is the gesture END"); the toolbar's buttons have
  no logger (`toolbar_add` gives the button its bare command); the keys' rows are nolog'd.
  The menu bar's interceptor `::menu_invoke_logged` (issue 0930) wrote every pick's command
  that the core had not written itself.
- **The cure, 3 lines of code and a comment** (src/action_registry.tcl): a proc
  `::menu_pick_begins_gesture` (one regular expression over the pick's command: `xschem`
  with `wire`, `snap_wire`, `line`, `line gui`, `rect`, `polygon`, `arc`, `circle`,
  `zoom_box`, `move_objects` or `copy_objects` bare or with `stretch`, `kissing`), and one
  condition in `::menu_invoke_logged`: such a pick writes no line. A command with
  coordinates (`xschem wire 0 0 100 0`, `xschem move_objects 10 20`) is written as before.
  No C changed in this pass. The comment / `xschem undo` logic of the repair pass is as it
  was. **The zoom box and the snap wire are in the list though the ruling's list does not
  name them:** both are let go by `u` (the shape gate; `MENUSTARTSNAPWIRE`), and their
  menu commands left the same waiting state in a replay.
- **Rows of other suites: none had to turn.** I read `test_selflog_output`,
  `test_context_menu_log`, `test_replay_door_1619` and the suites that name the interceptor
  (`test_ase_simdlg_0937`, `test_ase_window`): no row reads the arming line of a menu pick.
  `test_context_menu_log` already holds the same rule for the context menu ("gesture-start
  (place wire) logs no line").
- **Rows, by replay, in the 2045 suite (display and `--logdir`)**: `G-menu-wire`,
  `G-menu-line` (a click), `G-menu-line0` (no click), `G-menu-rect`, `G-menu-move`: an edit,
  the menu's pick, `u` (given up), `u` (the edit taken back); the log's lines given again
  leave the session's sheet, and no line of the pick is among them: `{1 0}`.
  `G-menu-line-drawn`, `G-menu-rect-drawn`: the menu's pick, the thing DRAWN, Escape, Escape,
  one real `u`: `{1 0}`. `G-key-line-drawn`: the control by the key. **Red first on the
  pass-2 state** (the same binary, before the change to `action_registry.tcl`;
  `logs/p2_test_u_gives_up_a_line_or_a_shape_2045_logdir.txt`): the seven menu rows read
  `{0 1}`, the key's control was green.
- **The reader's own roads, run again on the last state** from the user's start line:
  `sc/h6.tcl` (`logs/d_h6.txt`): every menu-begun case reads `= THE SESSION'S SHEET`; the
  two that still differ are the paste by keys and by a script's command (card G9, not
  built). `sc/h7.tcl` (`logs/d_h7.txt`): both drawn cases read `= THE SESSION'S SHEET`.
  `sc/h8.tcl` (`logs/d_h8.txt`) gives hand-written lists of lines to the build, the
  arming line included, so it reads as at the closing read (`xschem line gui | # undo: ... |
  xschem undo` leaves the edit): that is now the Limit for a line TYPED in the Command
  window; a menu's pick no longer writes such a list (`h6`).
- **The spec** (`doc/claude/specs/action_logging.md`): its open question on the
  gesture-START commands is answered in place: no door of a hand writes them; why the state
  they left in a replay was not benign; a typed line is still written as typed.

**S2: card G11** is written under `## Cards` and was run as written (`logs/d_g11.txt`).

**S3:** row `G-paste` carries a comment naming card G9 and why it does not compare the
two sheets. Nothing else changed in it.

**S4, papers:** `doc/claude/WIRING.md` (the menu case, after S1); issue 2045 (what it does
now: a gesture begun from a menu; Limits: a command TYPED in the Command window is still
written as typed and its replay is one undo short, new with this item for a line and a
shape; the status line's word stays until a click, over a later real undo too); card G1,
step 2 (a second terminal, its `cd`, a folder of the card's own; run as written,
`logs/d_g1b.txt`: the folder holds `pin.tcl`, nothing in `~/.xschem` is newer); card G8 as
it was.

**Quiz:** no new question (`CIW and action log` holds its six); the `why` of the existing
`log-what` says the rule (a gesture is written once, as its result; beginning it writes no
command; a `u` that only gives it up writes a comment) and its proof gains three clauses.
`test_startup_quiz` ran again on both arms after it (`logs/verdicts.txt`, tag `end5`).

**What ran in the last pass** (`logs/verdicts.txt` from the line `---- last pass`; one
process tree at a time at `nice -n 15 ionice -c 3`; the load was read before every start
and stood below 14: no wait). No build: the change is Tcl. Once per arm, after the change:

| suite | no display | display | display, `--logdir` |
|---|---|---|---|
| `test_u_gives_up_a_line_or_a_shape_2045` | ALL PASS (154) | ALL PASS (154) | ALL PASS (173) |
| `test_pin_names_stay_on_a_symbol_sheet_2046` | ALL PASS (135) | ALL PASS (147) | ALL PASS (147) |
| `test_selflog_grep_guard` (h) | ALL PASS (391) | | |
| `test_selflog_output` (display lane) | | | ALL PASS (90) |
| `test_context_menu_log` (not registered) | | | ALL PASS |
| `test_replay_door_1619` | ALL PASS (63) | | ALL PASS (65) |
| `test_perform_action_undo` (display lane) | | | ALL PASS |
| `test_shape_draw_gate` (h) | ALL PASS (422) | | |
| `test_startup_quiz` | ALL PASS (503) | ALL PASS (588) | |
| the suites that name the menu's interceptor: `test_ase_simdlg_0937` | ALL PASS (5) | | ALL PASS (55) |
| `test_ase_window` | | | ALL PASS (392) (`logs/d_h8_test_ase_window_logdir.txt`: the tag is a slip of my chain) |
| `test_issue_stamp` (h), last | ALL PASS (102) | | |

The user's form in this pass: card G11, card G1's step 2, and the reader's probes `h6`,
`h7`, `h8` (`logs/d_*.txt`). Every start of the user's form writes its session log into
`/tmp` (`Xschem.log`, `Xschem.log.<n>`: the copied settings), as the reader's starts did;
they are left there.

## Cards

Each card's steps were run as written, on the repaired build, from the user's start line
(`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
from the root of the copy), with a copy of the user's settings, real keys (each carrying the
pointer's place) and clicks (each with a time), at 1920x1080: probe `sc/cards.tcl`, records
`logs/c_<card>.txt`. The keys are the user's (their settings copy): `u`, `U`, Shift-L (a
line), `r` (a rectangle), Shift-P (a polygon), `w` (a wire), `z` (the zoom box), Escape.
"An edit" in the steps is a wire drawn at an empty place: `w`, a click, a click, Escape.

**Confirm G1. The symbol's pin command is refused only when you type it.**
(`logs/c_g1.txt`; at 1366x768 `logs/c_r2_1366.txt`.)
1. Start the bench. In the Command window type `xschem add_symbol_pin -place` and press
   Return. You see, in the Command window: `add_symbol_pin: not done. This sheet is a
   schematic, not a symbol: the name of a symbol pin would not stay on it. For a schematic
   pin use Symbol > Place symbol pin.` Nothing hangs on the pointer; the title has no `*`.
2. In a second terminal make the file in a folder of the card's own (nothing is written
   into the tree or into `~/.xschem`):
   `mkdir -p ~/card_g1 && cd ~/card_g1 && echo 'xschem add_symbol_pin 600 -300 SCRIPTPIN in' > pin.tcl`
   Then, in xschem's Command window, type `source ~/card_g1/pin.tcl` and press Return. You
   see a pin box with the name `SCRIPTPIN` on the sheet, and the `*` in the title: a
   script's call is not refused. (Run as written in the last pass: `logs/d_g1b.txt`.)
3. On the sheet press `u`: the pin and its name go. Press `U`: the pin box is back and its
   name is NOT on the sheet (the pin still holds `name=SCRIPTPIN`).
Built: only a line a person types is refused; a script places the pin as before, and there
the name still leaves the sheet at `u`, `U` with the undo on disk. The other way: the
command refuses on a sheet that is no symbol whoever gives it (then the rows of five
registered suites that place a symbol pin on a schematic bench move to a symbol sheet).

**Confirm G2. `u` with a line begun, with the line command only waiting, with a wire, with
the zoom box; `U`.** (`logs/c_g2line.txt`, `c_g2wait.txt`, `c_g2wire.txt`, `c_g2zoom.txt`,
`c_g2U.txt`.)
1. An edit. Shift-L, one click at an empty place, move the pointer: a line hangs on it.
   Press `u`: the line is gone, the wire you drew stays, and the status line says `Undo:
   in-progress line abandoned`. Click at an empty place: a NEW line begins there (the line
   command is still on, as after one Escape). Press Escape, then `u`: now the wire you drew
   goes.
2. An edit. Shift-L and NO click. Press `u`: nothing on the sheet changes, the status line
   says the same word. Click at an empty place: no line begins. Press `u`: the wire you
   drew goes.
3. An edit. `w`, one click, move the pointer: a wire hangs on it. Press `u`: the wire in
   hand is gone, the edit stays, the status line says no such word. A click begins nothing
   (the wire command is off). Press `u`: the edit goes.
4. An edit. `z`, move the pointer: the zoom box. Press `u`: the box is gone, the view is as
   it was, the status line says `Undo: in-progress shape abandoned`. Press `u`: the edit
   goes.
5. An edit, `u` (it is taken back). Shift-L, a click. Press `U`: the edit is made again and
   the line still hangs. Escape, Escape, `u`. `r`, a click. Press `U`: the rectangle is
   given up AND the edit is made again (`Redo: in-progress shape abandoned`).
Built: after `u` gave a line up its command stays on; a command that only waits is let go;
a wire's command goes off; the zoom box follows the shape's rule; `U` is as it was. The
other ways: `u` lets the line command go too, as for a wire; `u` with a command only
waiting takes the last edit back and leaves the command on; the zoom box is the view's and
`u` takes the last edit back as before; `U` with a line or a shape begun only gives it up.

**Confirm G3. A polygon begun is given up whole.** (`logs/c_g3.txt`.)
1. An edit. Shift-P, four clicks at four places, move the pointer. Press `u`: every point
   of the polygon is gone at once, the wire you drew stays (`Undo: in-progress shape
   abandoned`). Press `u`: the wire goes.
2. For comparison: Shift-L, three clicks (two pieces), `u`: only the last piece goes and the
   line still hangs, from where that piece started.
Built: the polygon is one shape for `u`. The other way: `u` takes one point of it back, as
in a run of line pieces.

**Confirm G4. A test row of the shape gate was turned to the new rule.** (`logs/c_g4.txt`.)
In the user's steps: an edit; `r` and one click (a rectangle hangs on the pointer); Edit >
`Undo`: the rectangle is given up and the wire you drew STAYS; Edit > `Undo` again: the wire
goes. Before this round the first Edit > `Undo` took the rectangle and the wire together,
and row `E4` of `test_shape_draw_gate` held exactly that ("undo still undid the wire"). It
now holds the new behaviour in two rows (the first undo takes nothing else back; the next
one takes the wire).

**Defect G5 (older, not built). `w` with a line begun, and Shift-L with a wire begun, leave
both hanging.** (`logs/c_g5.txt`.)
1. Shift-L, one click: a line hangs on the pointer. Press `w` (the line is not given up),
   then click twice: a piece of WIRE is put down and both a wire and a line are in hand
   (`ui_state=5`). One Escape lets both go.
2. The mirror: `w`, one click; Shift-L; two clicks: a piece of LINE is put down, both hang.
   Escape, Escape.
Every other pair of drawing commands gives the first one up when the second is pressed.

**Defect G8 (older, not built). Two typed forms of the pin command say nothing.**
(`logs/c_g8.txt`.)
1. In the Command window type `xschem add_symbol_pin 600 -300 NODIR` (a place and a name,
   no direction) and press Return: no pin is made and nothing is said; the form `Add Pin`
   comes up, as for the bare command.
2. Close the form. Type `xschem add_symbol_pin -place now`: the same.
(The reader read them as doing nothing; in my run the form came up both times.)

**G6 and G7 are not needed:** the move is cured at the log's own place without a line in
`undo_gives_up_gesture()` (R1), and no suite reads the old state of R4.

**Defect G9 (older, found in the repair pass; not built. My steps ran on the test bench; the
second reader ran them in the user's form and they hold: `Gv/logs/c_h6.txt`; again on the
last state, `logs/d_h6.txt`, `paste by KEYS`). A copy on the pointer given up by `u` is written to the session
log as `xschem undo`, and the log holds no line for the paste.** (`sc/plog.tcl`,
`logs/plog_r2.txt`; the same on the unrepaired binary, `logs/plog_before.txt`.) An edit;
click a device, Ctrl-c, Ctrl-v (its copy hangs on the pointer); `u`: the copy is given up,
the edit stays. The session log gained `xschem wire ...`, `xschem select_at ...`,
`xschem copy`, `xschem undo`. Those lines given again to the bench as saved take the edit
back (3 wires where the session has 4). The ruling takes a paste's start to be in the log;
by the key it is not. By reading, a symbol or a text being placed by its key is the same
case; not measured. A cure must tell a paste taken by its key from one given as a command
(`xschem paste`), whose start is in the log.

**Confirm G11 (last pass). A gesture begun from a menu leaves no line of its start in the
session log.** (`logs/d_g11.txt`.)
1. Start the bench. The Command window's title names the session log, for instance `xschem
   CIW - /tmp/Xschem.log.8`.
2. An edit. Tools > `Insert line`, two clicks at empty places (one piece of line), Escape,
   Escape.
3. In a second terminal: `cd /tmp && tail -n 3 Xschem.log.8` (the folder and the name from
   the title). You see the wire you drew and the line as coordinates, for instance `xschem
   wire 40 -50 140 -50` and `xschem line 280 -50 390 -50`, and NO line `xschem line gui`
   between them.
4. Tools > `Insert wire`, one click, move the pointer (a wire hangs on it). Press `u`: the
   wire in hand goes. Press `u`: the line piece goes.
5. In the second terminal: `tail -n 4 Xschem.log.8`. You see `xschem wire 40 -50 140 -50`,
   `xschem line 280 -50 390 -50`, `# undo: what was begun is given up, no edit is taken
   back`, `xschem undo`, and no line `xschem wire` on its own.
Built: a pick of the menu bar that only begins a gesture writes no line; the gesture's
result is written when it ends, as for the key, the context menu and the toolbar. Before,
the pick's command was written, and Tools > `Replay action log...` of such a log left a
command waiting and came out one undo short. The other way: none that replays right; a
comment line for the pick (`# Tools > Insert line`) could be written if every pick must
leave a trace.

**No card G10:** S1 is built (no STOP).

## What changed that nobody asked for

Measured against the unrepaired binary (the rows named, and `sc/states.tcl`):
1. **`xschem undo` given as a command** (Edit > `Undo`, the toolbar, a script) with a shape
   begun gives the shape up and pops nothing: it is the key's own command. A script that
   begins a shape and calls `xschem undo` once to take back an edit now needs to call it
   twice (the turned row `E4` of `test_shape_draw_gate`).
2. **The zoom box** is on the same gate as the four shapes: `z`, `u` now gives the box up
   and keeps the edit (before: the box and the edit).
3. **After `u` gave a line up, the line command is still on** (`last_command=4`): the next
   click begins a new line, as after the first Escape. In the user's form a wire's command
   goes off at once; a line's did not at Escape before this item either.
4. **On a `.sym` sheet in a mode that is not the symbol mode** more than `u` and `U` changed,
   all through the one test: a pin moved takes its name along, a moved name is noted in the
   pin, a copied or pasted pin has its name, Symbol > Pin names switches the names, a netlist
   leaves the names, and the replay of a logged pin drop writes the name's place as the drop
   did.
5. **The typed command** on a schematic is refused for a person; nothing changed for scripts.
6. `leave_shape_draw_for()` answers `int`: no caller's behaviour changes but the `undo` arm's.

## Decisions that are the user's

1. **`U` with a line or a shape begun and nothing of a run to make again** (issue 2045, Open
   1): left as it was (it makes again what could be redone; a shape begun goes with it). The
   other way: that press only gives the line or the shape up, as issue 1976 ruled for a move.
2. **The line command after `u` gave a line up** (Open 2): stays on, as after the first
   Escape. The other way: off, as a wire's in the user's form (one line in
   `undo_gives_up_wire_or_waiting()`).
3. **The zoom box** (Open 3): follows the rule (the card says "a shape"; the box is on the
   same gate). The other way: one test more, and `u` with a zoom box begun goes on to take
   back the last edit as it did.
4. **`u` with a line or shape command that only waits for its first click** (Open 4): gives
   the command up and takes back nothing, as the ninth round built for `w`, `m`, `c`.
5. **Whom the typed symbol-pin command refuses** (issue 2046, Open 1): a person who types the
   line. The other way (whoever gives it): then the rows listed above under "The typed
   command" move to a sheet in the symbol mode first; about an hour with the runs.
6. **A sheet in the symbol mode that is no `.sym`** is a symbol sheet for the names while it
   is in that mode (issue 2046, Open 2): as before this item.

## Gaps I know of

- **A script still loses the name.** A symbol pin placed on a schematic by a script (or by a
  suite) comes back from `u`, `U` with no name text, the undo on disk; the pin keeps its
  `name` attribute (`sc/states.tcl`, line 7). Only the typed line is refused.
- `U` with a line or a shape begun is not on the rule (decision 1).
- The session log still says `xschem undo` for a paste on the pointer and for a thing being
  placed, given up by `u` (finding F4, card G9), and `xschem redo` for a `U` that only gives
  a move up. A line, a shape, a wire, a waiting command and a move are cured (R1).
- A gesture's command TYPED in the Command window is still written to the log as typed; its
  replay is one undo short (issue 2045, Limits). A gesture begun from a menu, the context
  menu, the toolbar or by its key writes no line of its start (last pass, S1).
- The toolbar's buttons were read (no logger), not pressed.
- F4 of the reader (no band after a step back until the pointer moves) is not built, by
  the ruling.
- The other netlist modes (VHDL, Verilog, tEDAx, Spectre) were driven on the test bench, not
  in the user's form; a symbol in a second tab was not driven.
- The user's Windows X server was not used (Xvfb with openbox only).
- At 1366x768 the main window of the copied settings (1307x1040) is taller than the screen,
  so its status line lies below the screen's edge there: the shape's sentence `Undo:
  in-progress shape abandoned` was read from the status line's widget at that size, not seen
  on the screen (older than this item; the sentence is the gate's of issue 0269).
- The Execute TCL dialog marks its line as typed the same way as the Command window (read
  from the code); only the Command window was driven.
- The eight-copies-at-once run of a new suite was not made (withdrawn by COMMON.md, point
  57). Neither suite polls or waits: they give the editor its events directly.

## Findings

### F1 (LOW, older; CURED in the repair pass, R4): `xschem add_symbol_pin <x> <y> <name> <dir>` left the title clean

The command with a place, a name and a direction makes the pin and never declares an edit:
`modified` stays 0, there is no `*` and no autosave file, so a Quit right after it asks
nothing. Seen on the unrepaired binary (row R6 of the 2046 suite, display arm, before:
`{{0 {}} 1 {12 3 1 0}}`: one pin, one text more, `modified` 0) and on the repaired one on a
symbol sheet (`sc/states.tcl`, line 8). Only scripts give this form (the form `Add Pin` uses
`-place`, whose drop declares the edit). Not on this item's path: not cured.

### F2 (LOW, older, not cured; card G5): `w` with a line begun, Shift-L with a wire begun: both hang

`w` pressed with a line in hand does not give the line up, and Shift-L with a wire in hand
does not give the wire up: after the next clicks `ui_state` holds `STARTWIRE` and `STARTLINE`
together (`sc/coarm.tcl`: `A then three clicks: ... ui_state=5`), with one pair of start
coordinates between them. The clicks go to the command pressed last. Every other pair of
drawing commands gives the first up (the gates of issues 0240 and 0269). Seen on the
unrepaired binary; this item only makes `u` step the right run there.

### F3 (MEDIUM; the reader's F1; CURED in the repair pass, R1, for a line, the shapes, a wire, a waiting command and a move): a `u` that only gives something up was written to the session log as `xschem undo`

First cut: `sc/alog.tcl` with `--logdir` on both binaries (`logs/alog_before.txt`,
`logs/alog_after.txt`); the reader's `sc/g5.tcl` by replay. Now: rows G of the 2045 suite,
and the reader's own probe run again on the repaired build from the user's start line
(`logs/c_r1.txt`): for a wire, a line, a rectangle and a move the log gained `xschem wire 40
-50 140 -50 | # undo: what was begun is given up, no edit is taken back`, and the lines
given again leave `THE SESSION'S SHEET` in all four.

### F4 (LOW to MEDIUM, older; found in the repair pass; card G9): a paste on the pointer given up by `u` is written as `xschem undo`, and the log has no line for the paste

`sc/plog.tcl` (`logs/plog_r2.txt`, `logs/plog_before.txt`: alike). The session keeps the
edit (4 wires); the log's lines given again take it back (3). Not cured: the ruling asks
that a paste keeps its line, and a paste given as a command needs it. By reading, a symbol,
a text or a pin taken in hand by its key is the same; not measured.

## What the driver must decide

- **Last pass, S1:** built with no STOP (3 lines of Tcl and a comment; no row of another
  suite turned). Two things go past the ruling's list and are yours to confirm: the zoom
  box and the snap wire are among the picks that write no line (same waiting state, same
  `u`); and a pick writes NOTHING, not a comment, as the context menu and the key write
  nothing (issue 0930's "every menu pick is logged" then holds for a gesture through its
  result, written when it ends).
- **F4 / card G9** (older, not built): the paste by its keys has no line in the session
  log, its give-up writes `xschem undo`, a replay loses the edit. The reader's `h6` shows
  the same for a script's `xschem paste`.
- **A line TYPED in the Command window** (`xschem line gui`) is still written as typed and
  its replay is one undo short: in issue 2045's Limits, new with this item for a line and
  a shape. Not built, by the ruling.
- R1 cured the wire and the move too (three statements of the `undo` arm set one flag;
  nothing inside `undo_gives_up_gesture()` or `perform_action()`). If item A's copy changed
  the statement `if(undo_gives_up_gesture(redo ? "Redo" : "Undo")) return TCL_OK;` of the
  `undo` arm, the join keeps my two lines around it.
- Cards: G1 to G5, G8, G9, G11 are written with their runs; G6, G7 and G10 are not needed.
- For the join with A and H: no line of `pop_undo()`, `mem_pop_undo()`, `src/save.c`,
  `abort_operation()`, `undo_gives_up_gesture()` or `perform_action()` is touched.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M doc/claude/specs/action_logging.md
 M src/action_registry.tcl
 M doc/claude/issues/2007-u-with-a-wire-begun-gives-it-up-or-steps-the-run-back.md
 M src/actions.c
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_shape_draw_gate.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2045-u-with-a-line-or-a-shape-begun-gives-it-up-and-nothing-else.md
?? doc/claude/issues/2046-pin-names-stay-on-a-symbol-sheet-in-any-netlist-mode.md
?? doc/claude/left_1915_batch/receipts/R10-G-fix.md
?? tests/headless/test_pin_names_stay_on_a_symbol_sheet_2046.tcl
?? tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.)
`src/save.c` is NOT touched (the plan expected `pop_undo()` there).
