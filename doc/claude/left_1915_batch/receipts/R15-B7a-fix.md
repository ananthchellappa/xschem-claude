# R15-B7a: F3 brings up the options form of the command that is active (issue 2390)

Functions added: `command_active_name()`, `set_manhattan_lines()` (`src/callback.c`);
`drawn_options()`, `log_drawn_piece()` (`src/actions.c`, static).
Functions changed: `callback()` (its last lines), `init_input_bindings()` and the table
`action_registry[]` (`src/callback.c`); `scheduler()` (`xschem get command_active`, `xschem get
manhattan_lines`, `xschem set manhattan_lines`; `src/scheduler.c`); `new_wire()`, `new_line()`,
`new_rect()`, `new_arc()`, `new_polygon()` (`src/actions.c`); `trim_wires()` (`src/check.c`).
Procs added (`src/xschem.tcl`, one block before `## Issue 2372: THE SHEET'S OWN PROPERTY`):
`command_options_kind`, `command_option`, `command_options_prop`, `command_options_window`,
`command_options_say`, `command_options_form`, `command_options_keys_back`,
`command_options_pick`, `command_options_dash_take`, `command_options_dash_leave`,
`command_options_corner`, `command_options_corner_now`, `command_options_down`,
`command_options_follow`, `command_options_show`, `command_options_down_by_hand`. No proc
that stood before is changed.

Base: `5f8a5ae89`.

## What a designer saw before

Measured on the tree before with real keys on a private Xvfb under openbox, the Cadence key
file sourced (`probe_before.tcl`, `before_user.out` in the item's records):

- F3 had no row of the key table and no binding of the drawing area. With nothing under way,
  with a wire waiting for its first click and between two pieces of a wire it changed nothing
  (the engine's state, the objects, the windows, the status line) and said nothing.
- Every drawing command stored its object with no attribute: `w`, a click, a click gave `N ...
  {lab=#net1}`; a line, a rectangle, an arc, a circle and a polygon `{}`. Thick, dashed and
  filled were typed into the property form of each object afterwards.
- `l`, `p` and `i` brought their forms up at once, the keyboard in the form's first field; F3
  with one of them up did nothing.

The suite run on that tree through its own launcher: `RESULT: 25 FAILED (0 passed)` on the
display (`before_suite_display.out`): every row that ran is red there. The rows of the session
log did not run on that tree (they need `--logdir`); they are new lines of new code.

## What changed

**The action.** `tools.command_options`, Tcl-backed (`command_options_form`), marked `nolog`;
its default key F3, idle-only (`set_input_binding_idle`), mirrored in `src/keybindings.csv`
and `src/actions.csv`; a comment block of `src/cadence_style_rc` names it and the line that
moves it; one line in `src/keys.help` and `doc/xschem_man/commands.html`.

**Which command is active.** `command_active_name()` reads the window's state and answers
`wire`, `line`, `rect`, `polygon`, `arc`, `circle` for a drawing command in hand, started and
waiting for its first click, or (the wire and the line, with `persistent_command`) at rest
between two runs; `move`, `copy`, `place`, `other` for what has no options form; the empty
string for nothing. `xschem get command_active`.

**The form.** `command_options_show` builds one toplevel, `.cmdopt`, tied to the window it
serves (`wm transient`), with `Close` and the line that says what it does packed first, so a
form dragged short keeps them. Every widget has `-takefocus 0`; as the form comes up the
keyboard is given back to the drawing area by the watch of issue 2121 (`ase::ui::kbd_back`),
and after every click on a tick or a choice by `command_options_keys_back`. The length of the
dashes is the one field that takes keys: a click marks the old length whole, Return takes the
new one and gives the keyboard back, Escape puts the old one back.

**The form follows its command.** While a form is up (`::command_options_served` names the
window and its number), `callback()` asks `command_options_follow` after every event of a
drawing area: in the served window the form comes down when `xschem get command_active` is
no longer the form's command, and the corner style shown is the window's; in another window
the form stays unless the served window is gone.

**The options reach what is stored.** `drawn_options()` asks `command_options_prop <command>`
at the moment an object is stored and hands the string to `storeobject()`, `store_arc()`,
`store_poly()`: `bus=true`, `dash=<n>`, `fill=<false|true|full>`, in that order, as the
property form writes them. Nothing set gives NULL, the call the code made before. The
object's line of the session log carries the string as a word of the coordinate form;
nothing set gives the line as it was.

**The corner style** is the window's own (`orthogonal_wiring`, `xctx->manhattan_lines`):
`set_manhattan_lines()` sets what the key Space cycles, with the band on the pointer drawn
again, and `xschem set manhattan_lines <0|1|2>` is the line the form writes.

**The tidy of the wires.** `trim_wires()` welds two pieces in one line only where their `bus`
values are equal. Found at the suite's first run: with `autotrim_wires` (the Cadence key file
sets it) a thick piece put down in line with the plain piece before it came out as ONE plain
wire, because the weld kept wire i's attributes and dropped the other's. For two plain wires
the new condition is always true. `doc/claude/WIRING.md` section 1.3 says it.

The steps of row `S9` on the tree before (`s9_before.tcl` in the item's records, through that
tree's launcher): plain, thick, thick, plain in one line came out as `N 0 0 400 0 {}`, one
plain wire; here as `N 0 0 100 0 {}`, `N 100 0 300 0 {bus=true}`, `N 300 0 400 0 {}`. A thick
piece along a plain wire that covers it: before `N 0 300 400 300 {}` (the piece gone), here
plain, thick, plain; a plain piece along a thick wire: before the whole wire thick, here
thick, plain, thick (row `S10`).

## Rows

`tests/headless/test_f3_command_options_2390.tcl`, registered in `hcases` and `dcases`
(before `headless/test_no_untitled_litter`). Rows `F2390-*`: `A1`–`A5`, `O1`–`O5`, `S1`–`S6`
with the stock settings and with the user's, `S7`–`S9`, `C1`, `C2`, `D0` (no display) or
`D1`–`D8`, `R1`, `R2`, `N1`, `N2` with both settings, `P1`–`P3`, `W1`–`W3`, `L1`–`L3`
(`--logdir`), `K1` with both settings, `K2`, `K3` (real keys and a real pointer through
`tests/headless/real_keys.py`), `Y1` (the Cadence key file in a child xschem), `T1`, `E1`.
What each is about: the issue file's section `Rows`.

## Runs of the suite

Each start behind the batch's guard and lock, through `tests/headless/run_suites.sh` with
`env -u DISPLAY AUDIT_DISPLAY=private` (a private Xvfb from :200 up, 1920x1080x24, openbox):

| run | no display (`--nogui`) | the display | `--logdir` |
|---|---|---|---|
| 1, the first build (no change of `trim_wires()`) | `RESULT: 5 FAILED (14 passed)` | `RESULT: 9 FAILED (28 passed)` | `RESULT: 11 FAILED (29 passed)` |
| 2, the second build | `RESULT: 6 FAILED (30 passed)` | `RESULT: 6 FAILED (48 passed)` | `RESULT: 8 FAILED (49 passed)` |
| 3 | `RESULT: ALL PASS (36 checks)` | `RESULT: ALL PASS (54 checks)` | `RESULT: ALL PASS (57 checks)` |
| 4, the rows of windows hold `mouse_follows_focus` still | `RESULT: ALL PASS (36 checks)` | `RESULT: ALL PASS (54 checks)` | `RESULT: ALL PASS (57 checks)` |
| 5, the suite as committed (row `S10`, row `W3` with the corner style picked from the other window) | `RESULT: ALL PASS (37 checks)` | `RESULT: ALL PASS (55 checks)` | `RESULT: ALL PASS (58 checks)` |

What run 1 found in the product: rows `D2` and `K1` (the user's settings) read ONE plain wire
`N 0 0 200 0 {}` where a plain piece and a thick one were drawn in one line (the weld of
`trim_wires()`, cured in the second build); row `K3` read the length 5 after `12` was typed (a
click into the length put the cursor before the old digit: the entry now marks the old length
whole when it gets the keyboard). Everything else red in runs 1 and 2 was the suite's own
reading (a getter for the undo position that does not exist; a wire's record of two lines;
`-0`; which key is Create Instance; where a wire ends with the stock settings; a list compared
as a string); `doc/claude/TEST_LESSONS.md` section 4 keeps what was learned.

Other runs of the suite: the display arm at `AUDIT_SCREEN=1366x768x24`: `RESULT: ALL PASS (54
checks)`. In a test home that another suite had used (`XSCHEM_TEST_HOME=<dir>`, after
`test_double_esc_deselects_2388` there): run 3 `RESULT: 1 FAILED (53 passed)`, row `W3` (the
second window came up under the pointer where it rested and became the current one in the
middle of the row); run 4 there `RESULT: ALL PASS (54 checks)` on the display and `RESULT: ALL
PASS (57 checks)` with `--logdir`; run 5 there `RESULT: ALL PASS (55 checks)`.

`skip:` lines: with no display the rows of the form, of the placing forms, of windows, of real
keys and of the Cadence key file (`D1`–`D8`, `P1`–`P3`, `W1`–`W3`, `K1`–`K3`, `Y1`); without
`--logdir` the rows `L1`–`L3`. With `--logdir` on a display no row is skipped.

## Faults put in, each seen red in the row that is there for it

`mutant.tcl` in the item's records changes the body of one proc in the running xschem and
then sources the suite; a change that does not meet its place ends the run with exit 9.

| the fault | where | the suite's last line | rows red |
|---|---|---|---|
| a tick makes the wire drawn last thick too | `command_options_pick` | `RESULT: 4 FAILED (50 passed)` | `D2`, `R1`, `K1` (stock), `K1` (user) |
| the form comes up at the command's start | `command_options_follow`, with the engine made to ask it at every event | `RESULT: 2 FAILED (52 passed)` | `D1`, `R1` |
| the options are forgotten when the form goes | `command_options_down` | `RESULT: 1 FAILED (53 passed)` | `R1` |
| the session log's line of an option is dropped (with `--logdir`) | `command_options_pick` | `RESULT: 2 FAILED (55 passed)` | `L2`, `L3` |
| F3 in a move ends the move | `command_options_form` | `RESULT: 2 FAILED (52 passed)` | `N2` (stock), `N2` (user) |

Run on the display with the suite as of run 3.

## Families and fences

Each list ran as one start of `tests/headless/run_suites.sh` behind the guard and the lock
(`family.txt`, `fam_nogui.out`, `fam_late_nogui.out`, `fam_display.out`, `fam_logdir.out` in the
item's records).

**With no display** (49 suites in two starts): 39 green, 4 skipped themselves for want of a
display (`test_gesture_end_log`, `test_toggle_editmode_log`, `test_key_graph_context`,
`test_selflog_output`), and `test_startup_quiz` was red, `RESULT: 2 FAILED (859 passed)`, rows
`A1` and `A2`: the second new question was a false statement marked `shipped`; it is `myth`
now, and the suite alone then gave `RESULT: ALL PASS (862 checks)`. Five older suites print
no verdict there
(`test_bindings_file`, `test_keybindings_help`, `test_remap`,
`test_wire_complete_with_selection`, `test_phase3_mints`: `NORESULT`, exit 0); the first four
are green on the display. Green: `test_selflog_grep_guard` (394 checks), `test_issue_stamp`
(102), `test_home_isolation` (123), `test_no_untitled_litter` (30),
`test_registered_banner_1626` (10), `test_suite_watchdog_1403` (40), `test_wave_grid` (525, row
`GZP33` among them), `test_menu_keys_follow_table_2003`,
`test_palette_menu_entry_writes_no_line_2342`, `test_two_menu_texts_name_their_own_key_2059`,
`test_ase_run_key_1764`, `test_double_esc_deselects_2388`, `test_key_setting_value_in_log_2327`,
`test_transform_keys_remap`, `test_polygon_below_three_points_2261`,
`test_scripted_shape_undo`, `test_shape_draw_gate` (423), `test_u_gives_up_a_line_or_a_shape_2045`
(166), `test_u_steps_a_wire_run_2007` (144), `test_actionlog_suppress_gate`,
`test_draw_key_gives_up_a_move_2259` (124), `test_wire_split`, `test_perform_action_trim_wires`,
`test_label_ride` (165), `test_fluid_capture_1817`, `test_fluid_bodyshove_guards_0132`,
`test_hover_wire_end_2330`, `test_ase_trip_home_takes_its_sheet_2177`,
`test_u_says_why_after_ase_trip_2178`, `test_zero_length_wire_in_file_2331`,
`test_doors_write_their_line_2359`, `test_form_stays_above_2272`,
`test_form_frame_in_view_2155`, `test_run_keyboard_stays_2121`,
`test_more_sentences_in_status_line_1988`, `test_tab_bar_doors_write_their_lines_2292`,
`test_log_lines_replay_as_the_session_went_2232`, `test_placement_preview_doors`,
`test_alt2_new_tab_and_menu_keys_1981`.

**On the display** (51 suites, one start, one test home for all): `RESULT: 49/51 runs passed`.
Green: the lists above with `test_startup_quiz` (947 checks), `test_wave_grid` (782),
`test_bindings_file`, `test_keybindings_help`, `test_remap`, `test_nolog`,
`test_keybind_snap_grid`, `test_gesture_end_log`, `test_toggle_editmode_log`,
`test_wire_complete_with_selection`, `test_key_graph_context`, `test_selflog_output`.
`test_phase3_mints` printed no verdict (it is green with `--logdir`).
`test_more_sentences_in_status_line_1988`: `RESULT: 4 FAIL`, rows `P1`, `P2`, `PV`, `D5`, each
by the one value that asks whether the sentence fits the status line's label. Not this
change: alone the suite is green on this copy and on the tree before; started as the third
of `test_form_frame_in_view_2155`, `test_run_keyboard_stays_2121`,
`test_more_sentences_in_status_line_1988` in one test home it gives the same `RESULT: 4 FAIL`
with the same four rows on the tree before (`more_alone_*.out`, `more_seq_*.out`).

**With `--logdir`** (30 suites: the ones that press a drawing command or tidy wires, and the
fences of the session log): `RESULT: 30/30 runs passed`.

`tclsh /home/analog/gbs15/R15/check_lists.tcl`: 641 and 635 entries, no duplicate, the quiz
bank complete, no stray entry. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`.

The first start with no display ran before two later changes: the quiz question's kind,
and the corner style's refusal keeping the form's choice (three procs of the form, which
nothing reaches without a display). The late fences with no display, the display list and
the `--logdir` list ran on the tree as committed, with the binary as built.

Not run: the whole regression (it is not this item's to run), and what `family_rest.txt` in
the item's records lists.

## Quiz

Two questions in a new topic `Command options`: `f3-options-of-the-command` (which key),
`f3-options-apply-from-the-next` (what is drawn already is not touched). `test_startup_quiz`:
`RESULT: ALL PASS (862 checks)` with no display, `RESULT: ALL PASS (947 checks)` on the display.

## Join

- `src/xschem.tcl`: one block of its own, before the comment `## Issue 2372: THE SHEET'S OWN
  PROPERTY, WRITTEN THROUGH ITS FORM`. No line of another proc is touched.
- `src/callback.c`: two functions after `cycle_manhattan_lines()`; one row of
  `action_registry[]` after `tools.raise_ciw`; one binding after the row of Alt-F5; five lines
  before the last `return 0;` of `callback()`.
- `src/scheduler.c`: `command_active` before `constr_mv` in the `get` arm of `c`;
  `manhattan_lines` before `min_lw` in the `get` arm of `m`, and after `line_width` in the
  first half of the `set` arm.
- `src/actions.c`: two static functions before `wire_run_step()`'s comment; the store calls
  and the log lines of the five commands.
- `src/check.c`: one condition in the weld of `trim_wires()`.
- `tests/run_regression.tcl`: one line in each list before `headless/test_no_untitled_litter`.
- `src/startup_quiz_bank.tcl`: a section `Command options` after `Lines and shapes`.
- `doc/claude/FAQ.md`: Q117 on top. An item joined beside this one that also took Q117 takes
  the next number.
- `doc/claude/issues/NUMBERING.md`: 2390 TAKEN AHEAD of the pointer, after the entry of 2389;
  the pointer line is not moved; 2391 is named as kept for the item beside.
- `doc/claude/TEST_LESSONS.md`: a section at the end of section 4. `doc/claude/WIRING.md`:
  a paragraph at the end of section 1.3.

## Decisions that are the user's

The assumptions of this first cut are the issue file's section `Open`: one set
of options for the session; one set for the arc and the circle; the fill as a choice of
three; the length 5; the corner style as the window's own setting, in the wire's form only;
no menu entry; the key idle-only; nothing for the commands that place; a look on the
designer's own X server.

## Met beside the item

- With a circle armed the status bar's mode field is empty (`update_statusbar()` has no arm
  for it; the arc says `DRAW ARC!`). Not touched.
- A wire drawn by clicks at the sheet's origin is saved with `-0` for its zeros when xschem
  runs with no display, and with `0` with one. Not touched; the suite reads `-0` as `0`.

## What is left

- The piece on the pointer is drawn as before (thin, solid) until it is put down.
- No row types F3 with real keys in a second window (rows `W2`, `W3` use the engine's key
  entry).
- The look on the designer's own X server (the issue file's last open point).
- `test_more_sentences_in_status_line_1988` depends on the test home the suites before it
  leave (above); it is older than this change and not touched.
