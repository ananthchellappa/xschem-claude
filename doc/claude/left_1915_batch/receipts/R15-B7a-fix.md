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
- A wire drawn by clicks at the sheet's origin can be saved with `-0` for its zeros (measured
  with no display, and with a display and real clicks, before the item and after it). Not
  touched; the suite reads `-0` as `0`.

## What is left

- The piece on the pointer is drawn as before (thin, solid) until it is put down.
- No row types F3 with real keys in a second window (rows `W2`, `W3` use the engine's key
  entry).
- The look on the designer's own X server (the issue file's last open point).
- `test_more_sentences_in_status_line_1988` depends on the test home the suites before it
  leave (above); it is older than this change and not touched.

## A second commit: the slanted wire after a move, and the smaller repairs

(What this section says of a T, and of a wire that goes on across the normal being never dragged, was
taken back by the third commit: see the last section. The rest stands.)

One more commit on `faa917b45`. Functions changed: `insert_exit_stubs()` (`src/move.c`), `new_rect()`
(`src/actions.c`). Procs added (`src/xschem.tcl`): `command_options_dash_number`,
`command_options_dash_refused`, `command_options_tell`, `command_options_key`. Procs changed:
`command_option`, `command_options_prop`, `command_options_say`, `command_options_dash_take`,
`command_options_dash_leave`, `command_options_down`, `command_options_show`.

### The slanted wire

A device at the end of a feed that changes thickness, moved with its wires, left a wire that was
neither horizontal nor vertical. The pass is `insert_exit_stubs()`: it slides the piece at the moved
pin one grid along the pin's normal and moves the end of every wire at that piece's far end with it;
a wire that goes on there in the piece's own line gets one end moved sideways. Measured before the
change, each arrangement by `xschem move_objects ... stretch` with the Cadence key file's settings:

| what | the tree before the item | the item's first commit | now |
|---|---|---|---|
| a T (a bar of two halves, a stem at the joint) and joints of a thick and a plain piece, eight arrangements, five moves each: sheets with a slanted wire, `autotrim_wires` on and off | 15 and 15 of 40 | 21 and 21 | 0 and 0 |
| 14 arrangements with a thick piece, 992 moves with their undone and redone sheets, `autotrim_wires` on | 0 (no joint stands there) | 80 | 0 |
| the same, `autotrim_wires` off | 0 | 72 | 0 |
| the same 992 moves with every wire plain: sheets other than the tree before gives | | 0 | 0 |
| the road by real keys (`w`, click, click, F3, a click on `Thick`, a click on the pin, Escape; a click on the device, `m`, 60 to the right, a click) | | `N 0 0 150 -10`, `N 150 -10 360 -10 {bus=true}`, `N 360 -10 360 0 {bus=true}` | `N 0 0 150 0`, `N 150 0 360 0 {bus=true}`; one `u` takes the move back |

So the fault is older than the item (the all-plain T), and the item's weld made the joint that shows
it at the user's settings.

The pass now drags no wire that goes on across the normal at the far end, and the trace says what
it did. Its first shape declined wherever such a wire stood; two rows of the tree then went red,
and each narrowed it:

- Row S6 of `test_move_landing_1822_1824` (a move the row holds as accepted was refused). The trace
  of that row shows why: the move lays the feed of one resistor across the upper pin of the other,
  which moved too, and the slide is what takes it off that pin; the accepted sheet of the tree
  before holds the slanted wire `100 70 120 60`. So where the far end is on a pin of a device that
  moves too the pass slides as before. That place is named in the issue file's Limits and in
  `WIRING.md` §7 item 24.
- `tests/headless/wireedit/test_wireedit_31_tapped_leg_connectivity.tcl` (`exit stub fired at pin
  M`, both settings of `autotrim_wires`): its fixture is the T itself, and it holds that the stub
  is made there and the tapped pin stays on its net. So at a T whose stem leaves the far end along
  the normal at least as far as the slide goes, the leg is slid alone: the stub is made, the leg's
  new end lands on the stem, the other half and the stem stay. Where no such stem is there (a bare
  joint, a stem the other way) the pass declines.

The other places that take the wires at a corner along were read and measured: `compute_wire_slide()`
(the device moved up and down from the same arrangements: a jog, never a slant, with a thick and a
plain piece the shape an all-plain T gives), `fluid_slide_push_through()` and the straightening of
reversals (both take perpendicular neighbours only). None is changed.

Beside a thick piece the copper of a move still differs from the same sheet all plain: 220 of the 992
moves with the user's settings (268 before this change) and 12 with `autotrim_wires` off (72); the
nets differ in 2 and in none, as before. The lines of `src/move.c` that leave a thick wire out of a
clean-up pass are not touched.

### The smaller repairs

| what | before this change | now |
|---|---|---|
| a length that is none typed into the form (`0`, `100`, `1.5`, letters, nothing) and Return | the old length shown again, nothing said | one sentence in the Command window and its short form in the status line; the old length shown again |
| the action moved to F4 by a key file, F3 taken off | the sentences and the status line said F3 | they say F4; with no key bound they name the Command palette's entry |
| a rectangle drawn on the pin layer of a symbol with the rectangle's options set | `B 5 ... {bus=true dash=7 fill=full}` | `B 5 ... {}`; another layer of the symbol and the pin layer of a schematic as before |
| F3 in a second window after the form stood in the first | the form came up where it stood, over the first window | over the second window's own corner; in the first window where it stood |
| the form made narrow | the line under the choices cut | it wraps |
| the verb's sentence for a command with no options | named five commands | names the eight it takes |

A wire pulled with the button held, measured with a real pointer and the Cadence key file's settings
(`en_pin_select 1`): pulled from a resistor's pin, the piece is on the pointer when the button is
let go, the wire command is active, F3 brings `Wire options`, and the click stores the piece with
the options as they stand (`N 300 -100 300 0 {bus=true}` with `Thick` set, plain with it off; one
`u` takes it). The free end of a wire pulled the same way lengthens that wire, which keeps its own
thickness with `Thick` set and with it off. Nothing was changed for it; row `K7` holds it.

### Rows added, and what turned each red

Rows `O6`, `M1` to `M3`, `B1`, `D9` to `D11`, `W4`, `K4` to `K7`, `T2`; rows `P1` to `P3` now wait
for the stacking order both ways. Rows `M1` and `M2` also read the net of the moved pin.

| the fault | how | the suite's last line | rows red |
|---|---|---|---|
| the engine as the item's first commit (`src/move.c` and `src/actions.c` of that commit, rebuilt; the two files put back with the same bytes after) | the files | `RESULT: 5 FAILED (64 passed)` | `M1`, `M2` (30 slanted wires over its 27 moves), `M3`, `B1`, `K4` |
| Escape in the length's entry takes the typed length | the running xschem | `RESULT: 1 FAILED (66 passed)` | `K6` |
| the form's place is not kept | the running xschem | `RESULT: 1 FAILED (66 passed)` | `D9` |
| F3 with the form up makes the form anew | the running xschem | `RESULT: 1 FAILED (66 passed)` | `D10` |
| a length that is none is refused without a word | the running xschem | `RESULT: 1 FAILED (66 passed)` | `K5` |
| one place for every window | the running xschem | `RESULT: 1 FAILED (66 passed)` | `W4` |
| the line under the choices does not wrap | the running xschem | `RESULT: 1 FAILED (66 passed)` | `D11` |
| the sentences say F3 whatever the key table holds | `src/xschem.tcl` itself, with no display (the row reads a child xschem, which a fault in the running one does not reach); the file put back with the same bytes | `RESULT: 1 FAILED (41 passed)` | `T2` |

The engine's fault ran on the display with the suite as it stands. The others ran on the display
with the suite as it was before rows `O6` and `K7` were added.

### Runs

The suite three times running on each arm, each arm one start: no display `ALL PASS (43 checks)` three
times; the display (1920x1080) `ALL PASS (69 checks)` three times; with `--logdir` `ALL PASS (72
checks)` three times; once at 1366x768 `ALL PASS (69 checks)`. On the tree before the item, the
display: `RESULT: 30 FAILED (0 passed)`. Rows `P1` to `P3` ten times running in one start on the
display, the load between 9.98 and 10.14 at each: three ok rows and no red each time.

The family of the move, each arm one start: every suite under `tests/headless` that names the exit
stubs, every `test_fluid*`, every suite with `move_objects` and `stretch` (80 in all, 39 of them
registered), with no display: 49 `ALL PASS`, 31 that skip themselves for want of a display; the tree
before gives the same 49 and 31. The 31 on the display: 30 `ALL PASS`, and
`test_rotate_stretch_short_0104` red in one row (`rot180-ip (-30,70): no NEW dangling endpoints`),
which the tree before gives red with the same figures. `test_issue_stamp`, `test_snprintf_fmt_1608`,
`test_home_isolation` and `test_startup_quiz` beside them: green, the last after one proof of the
second question was set to the new text of `new_rect()`.

The suites of `tests/headless/wireedit/` (not registered; `run_wireedit.sh`, no display), one start:
every one `ALL PASS`, as on the tree before. The first shape of the repair had
`test_wireedit_31_tapped_leg_connectivity` red there (above).

Eighteen arrangements of thick and plain pieces (the records' `p2.tcl`: a load, a save, the five
netlists, edits) against the item's first commit: the 29 netlists the same text apart from the line
that names the folder; the lines of a load and a save with no edit the
same, 18 of 18 saved with the same bytes; none of the 624 step sheets differs.

### What is left

- The exception of the exit stub's pass where the far end lies on a pin of a device that moves too
  (the issue file's Limits, `WIRING.md` §7 item 24): the slanted wire of that place is as old as
  the pass.
- The copper beside a thick piece (the issue file's Limits).
- `test_rotate_stretch_short_0104`, red before and after; it is not registered.

## A third commit: the pass that makes the exit stub narrowed again

One more commit. Function changed: `insert_exit_stubs()` (`src/move.c`): against the tree before
the item it is that tree's function with ONE block added and nothing taken out. The second commit's
branch "the leg is slid alone" and its decline at every wire that is not along the normal are gone.

Why: a reading of the second commit by a differential on the tree's own sheets (copies of the
sheets, a fixed sample of devices, each moved nine ways, the whole sheet two ways, two devices
together; then two moves one after the other) found two things worse than the tree before:

- at every T with a stem along the pin's normal the leg, slid alone, was tied to the stem by touch
  (its end on the stem's middle); the next move of a device at the stem's far end was refused
  where the tree before made it, and with `fluid_enforce_invariants` off it was made and a pin
  came off its net;
- a wire slanted as its author drew it, at the leg's far end, was taken for a wire in the leg's
  line; the pass declined, the feed stayed on its own device's edge and the whole move was
  refused where the tree before made it.

So the pass now declines only at a BARE joint: every wire that ends at the leg's far end lies
across the normal (level for a normal that stands, upright for one that lies). Any other wire that
ends there (along the normal's line either way, slanted, of no length) leaves the pass as the tree
before has it, with its drag of every end at the corner; so does a far end on a pin of a device
that moves too. The decline is asked before the search for the row, so the trace says one thing for
one leg. The slanted wire that the tree before leaves at a T is NOT cured by this issue: it is an
open risk in `doc/claude/WIRING.md` (§11 item 20) with what the two tries met.

### Measured (the tree before the item against this commit)

Each probe ran on this commit only and is compared with the record of the same probe on the tree
before the item, kept from the reading of the second commit (the probes move devices on COPIES of
the tree's sheets; nothing is saved in a tree).

| what | result |
|---|---|
| the tree's own sheets, the user's settings: 222 sheets, a fixed sample of devices, each moved nine ways, the whole sheet two ways, two devices together: 8733 steps | the saved sheet after the move: 0 steps differ from the tree before; the netlist: 0; the undone sheet: 0; the redone sheet: 0; the same 8238 moves change the sheet in both; no move that one tree makes and the other does not (the second commit: 198 steps differed, one move refused) |
| two moves one after the other on the same sheets: 6816 steps | the sheet after the first move: 0 differ; the second move is made in 6390 steps in both; made by the tree before and not by this commit: 0 (the second commit: 4); the other way: 0; the sheet and the netlist after both: 0 differ |
| the same sheets of `xschem_library` with the settings as shipped: 5590 steps | 0 differ (sheet, netlist, undone, redone) |
| arrangements with a T (the stem up, down, both, as long as the slide, a thick half, a normal that lies; a second device on the stem), one move and two | every line of the record the same as the tree before gives |
| 14 arrangements with a thick piece, 992 moves with their undone and redone sheets, `autotrim_wires` on and off | sheets with a slanted wire: 0 and 0; the 992 all-plain twins: the same bytes as the tree before, on and off |
| the road by real keys (`w`, click, click, F3, a click on `Thick`, a click on the pin, Escape; a click on the device, `m`, 60 to the right, a click) | the plain piece and the thick piece one straight run to the pin, the copper of the same road all plain; one `u` takes the move back |

The slanted wire that the tree before leaves at a T is there again, as in the tree before (my own
probe of eight arrangements: 15 of 40 moves, the same 15).


### Rows

`M1` to `M3` hold the two bare joints (the legs with the T are gone; no row holds the older slant
and none claims its cure). New: `M4` the next move after a move at the joint, `M5` a wire slanted
as drawn at the far end, `M6` a pin whose normal lies, `D12` a typed length when the form goes
down, `D13` the form whole inside the screen.

| the row | what it holds | red under | what red showed |
|---|---|---|---|
| `M1` | the two bare joints, the device 60 to the right, the user's settings: one straight run, nothing slanted, one undo step, the pin on its net | the engine of the first commit (`src/move.c` of the tree before the item, rebuilt; the file put back with the same bytes after) | the plain piece slanted in the moved and in the redone sheet |
| `M2` | the two joints, `autotrim_wires` on and off, four ways and the whole sheet: 18 moves | the same | 20 slanted wires over the 18 moves |
| `M3` | the trace at the joint (declined, and that line only), a true corner slid with its stub | the same; and the engine of the second commit | no decline in the trace; with the second commit's engine its other words |
| `M4` | the next move after a move at the joint (the device again two ways, the label at the feed's other end two ways; `autotrim_wires` on and off; the refusal on and off): 32 pairs, the second move made, both pins on their nets | the engine of the first commit | a slanted wire in every one of the 32 pairs (the second move made and the pins on their nets in all) |
| `M5` | a wire slanted as drawn at the far end: the move made as before the issue, the stub at the pin, the slanted wire's end taken along | the engine of the second commit (its `src/move.c`, rebuilt, no display; the file put back with the same bytes) | no stub: the feed left on the pin's line |
| `M6` | the joint at a pin whose normal lies (the device turned a quarter), both feeds, on and off, four ways and the whole sheet: 20 moves | the engine of the first commit | 24 slanted wires over the 20 moves |
| `K4`, `K8` | the road by real keys and the next move of the device by the same keys | the engine of the first commit | the plain piece slanted after the first move |
| `D12` | a length typed and not confirmed is settled when the form goes down (`Close`: taken; `0` and `Close`: one sentence; the command ended: taken) | the form going down without settling the entry (in the running xschem) | `RESULT: 1 FAILED (75 passed)` |
| `D13` | the form dragged to the screen's lower right corner comes up whole inside the screen the next time | the place not kept inside the screen (in the running xschem) | `RESULT: 1 FAILED (75 passed)` |
| `D14` | a wider form where a narrower one stood ends inside its window's right edge | the line that moves it left taken out (in the running xschem) | `RESULT: 1 FAILED (75 passed)` |

The engine of the first commit on the display: `RESULT: 7 FAILED (69 passed)` (`M1` to `M4`, `M6`,
`K4`, `K8`; `M5` green there, as the tree before drags that wire too). The engine of the second
commit with no display: 2 red (`M3`, `M5`). The same suite with no fault put in, in the fault
harness: no red.


### Runs

The suite three times running on each arm, each arm one start: no display `ALL PASS (46 checks)` three
times; the display (1920x1080) `ALL PASS (76 checks)` three times; with `--logdir` `ALL PASS (79
checks)` three times; once at 1366x768 `ALL PASS (76 checks)`. (The first three runs with `--logdir`
were red in the new row `D12`: with a session log the option's own line is echoed into the Command
window when a typed length is taken, and the row counted it as a sentence. The row now counts the
sentences; every arm ran again after that.)

The family of the move as in the second commit's section, each arm one start: with no display 53
`ALL PASS` (the 49 of the family, `test_startup_quiz`, `test_issue_stamp`, `test_snprintf_fmt_1608`,
`test_home_isolation`) and 31 that skip themselves for want of a display; on the display 31 `ALL
PASS` and `test_rotate_stretch_short_0104` red in one row, as on the tree before. The suites of
`tests/headless/wireedit/`, one start in the copy: every one `ALL PASS`.

Eighteen arrangements of thick and plain pieces (a load, a save, the five netlists, edits) against the
first and the second commit: the 29 netlists the same text apart from the line that names the folder,
18 of 18 saved with the same bytes, none of the 624 step sheets differs.

### What is left

- The slanted wire at a T after a move (older than the issue; `doc/claude/WIRING.md` §11 item 20).
- A joint of a thick and a plain piece with a third wire at the same point that is slanted or has no
  length is dragged as before the issue; no row holds that case.
- The exception at a pin of a device that moves too, and the copper beside a thick piece (the issue
  file's Limits).

## A fourth commit (24 December 2026): what the decline at a bare joint costs, said; one row; the form moved only where it is wider

No C file is changed by this commit. `insert_exit_stubs()` and `trim_wires()` are as the third commit
has them.

### Measured on 24 December 2026, in a reading of the third commit (the reading's own measurement, not this commit's)

The instrument is NOT the tree's sheets: it is a set of MIXED COPIES of them. In a copy of each of the
229 sheets of the differential's list every plain wire that is level or upright and at least three
grid steps long was cut near its middle into a thick and a plain piece in one line, so that a bare
joint stands in the middle of most feeds; the copper and the nets are the sheet's own. Each sampled
device was then moved as in the differential (one move, the user's settings, the move's trace on),
on this tree only, and each step was set beside the same step on the plain copy.

- 222 mixed copies ran. 27 of them are left out of every figure: there a cut fell on the middle of a
  wire that another wire crosses, and a wire's end on a wire's middle is a tie, so the mixed copy
  joined two nets the sheet keeps apart. 195 sheets and 7719 steps stay.
- The pass that makes the exit stub declined at a bare joint in 605 of the 7719 steps. Of the 605:
  made on both sheets 542, on neither 39, on the mixed sheet only 5, and **on the plain sheet and
  NOT on the mixed one 19**. Run again alone, the 19 were refused again; the tree before the item
  makes all 19 on the same mixed files (its tidy welds the two pieces at the load); and with the
  joint made not bare (a short stub wire added at it) this tree makes all 19.
- **With `fluid_enforce_invariants` 0 the same 19 moves are made, and 18 of them end in another
  circuit** than the plain sheet's after the same move: two pins of one device on one net, two
  nets made one, or a pin alone on a net.
- Over all 7719 steps: 121 moves are made on the plain sheet and refused on the mixed one. 19 are
  the ones above; **in the other 102 the pass did not decline at all**. 21 of the 102 run again were
  refused again, and the tree before the item makes all 21 on the same mixed files. **The other way
  round: 49** moves are made on the mixed sheet and refused on the plain one. The cause of the 102
  and of the 49 was not looked for.
- No slanted wire at a declined joint in any step.

On the tree's own sheets as they are none of this shows: the differential of the third commit has
no step that differs from the tree before the item. A bare joint of a thick and a plain piece is
made by the wire's `Thick` option, or by hand in a wire's properties.

### What this commit does with it

- The issue file's Limits say it in plain words: at a bare joint the moved pin gets no exit stub and
  a feed that lies along its own device is not taken off it, so a connected move can be refused
  where the same sheet all plain makes it; more moves are refused on a sheet with a thick and a
  plain piece in one line than on the same sheet all plain, and some the other way round; a refused
  move leaves the sheet as it was, and with `fluid_enforce_invariants` 0 it can end in another
  circuit. `doc/claude/WIRING.md` §11 item 21 is the open risk; §7 item 24 says where the decline
  stands (after the four older tests of the pin, before anything is searched or slid).
- The sentence of "What it does now" about the bare joint is narrowed to where it holds (the feed's
  other end on a pin or a label).
- Row `M7`: a T one of whose halves is thick is no bare joint (no decline in the trace, the exit stub
  at the pin). Red with the line `else other = 1;` taken out of `insert_exit_stubs()` (a scratch
  build, no display; the file put back with the commit's bytes and rebuilt after): two decline lines
  and no stub in each of its two feeds, `RESULT: 1 FAILED (46 passed)`, no other row red.
- The form is moved inside its window's edge only where it is WIDER than the one that stood there
  (before, a form of the same width that stood less than 8 pixels inside the edge was moved too).
  Rows `D15` (a form that is no wider stays where it stood, 4 pixels inside the edge), `D16` (a wider
  form is not moved where the one before reached past the edge) and `D17` (nor where its window is
  too narrow for it). Each red under its own fault put into the running xschem on the display, each
  `RESULT: 1 FAILED (79 passed)`: the test for "wider" taken out (`D15`); the test for "the one before
  ended inside the edge" taken out (`D16`); the test for "the window is wide enough" taken out (`D17`).

### Runs

The suite three times running on each arm, each arm one start: no display `ALL PASS (47 checks)`, the
display (1920x1080) `ALL PASS (80 checks)`, with `--logdir` `ALL PASS (83 checks)`, each three times;
once at 1366x768 `ALL PASS (80 checks)`. (The first three runs with `--logdir` were red in the new
rows `D15` and `D16`: on that arm the main window ended close to the screen's right edge, by the
rows' own readings, and a form is kept whole inside the screen whatever the window's edge is. The
two rows now put such a window at the screen's left first; every arm ran again after that.)
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The differential on the
tree's sheets, the family of the move's suites and the wire suites were not run again: no C file is
changed.
