# R12-U: Escape and a resting command (issues 2205, 2206; the driver's addition under issue 2193)

Start: 00:50:36 MST on 12 December 2026 (`date`). Builder of item U of the second batch of the
twelfth round. Copy: `/home/analog/g13u` (a linked worktree at item RB's commit `f3f88a7d7`).
Probes, logs and runners: `/home/analog/gbs15/R13/U/`.

**C functions changed or added (full names):**

- `abort_operation()` (src/callback.c): changed (issue 2205).
- `hand_given_up_line()` (src/callback.c, static): ADDED (issue 2193, the driver's addition).
- `leave_placement_for()`, `leave_merge_for()`, `paste_in_hand_given_up()` (src/callback.c):
  changed (issue 2193).
- `wire_line_only_rests()` (src/scheduler.c, static): ADDED (issue 2206).
- `leave_wire_draw_for()` (src/scheduler.c) and the `descend_pick` branch, which stands in
  `xschem_cmds_d()` (src/scheduler.c): changed (issue 2206).
- Last pass: `wire_line_only_rests()` and `undo_gives_up_wire_or_waiting()` (issue 2206, the
  waiting command), the coordinate form of the `polygon` branch in `xschem_cmds_p()` (issue
  2205: one `xctx->push_undo()`), all in src/scheduler.c: see `## Last pass`.
- `undo_gives_up_gesture()` and the `undo` arm of `run_core()` (src/scheduler.c): changed
  (issue 2193: the gates write no line of their own under `u` and `U`).

No Tcl proc of `src/` changed. `src/startup_quiz_bank.tcl`: three entries added. No header
changed (no whole rebuild).

## Cards

- `escape-with-a-move-under-way-and-a-polygon-begun-puts-the-block-down` -> `cure`: BUILT
  (issue 2205).
- `a-wire-or-line-command-that-only-rests-is-called-in-progress-by-every-other-command` ->
  `quiet`: BUILT for the command that RESTS, at every command that comes through the one gate
  (issue 2206). A command that only WAITS for its first click was not built in the first pass (Open U-1) and IS built in the last: `## Last pass`.
- The driver's addition (`/home/analog/gbs15/R13/U/ADD.md`; the first reader's F5 of item
  RB): BUILT under issue 2193, at the two gates and at Delete with a copy in hand.

## What the user saw, and why (measured FIRST, on the code before the batch)

Probe `/home/analog/gbs15/R13/U/p/today.tcl` (the user's form: the Cadence keys, fluid
editing, the session log on, a private display), run with the binary of `/home/analog/g12t`
(the code before the batch): `logs/today_before.out`. The same probe on the changed copy:
`logs/today_after.out`.

### 2205

A device clicked, `m`, Shift-P and three clicks, Escape (cases A1 to A6 of the probe):

| case | Before: device | Before: polygon | Before: the undo list | After |
|---|---|---|---|---|
| the bench, undo on disk, fluid editing on | PUT DOWN at the pointer (420,320), nine wires, nothing selected | gone | `u` puts the device back, `u` takes the edit; `U`, `U` bring the displaced sheet | back, stored, `u` takes the polygon, `u` the edit |
| one level down | back | gone | the first `u` shows the sheet in mid-move | the same as on the bench |
| undo in memory | back | gone | the first `u` shows the sheet in mid-move | the same |
| fluid editing off | back, nothing selected | gone | a step whose `u` shows nothing; `U`, `U` bring a sheet the user never made | the same |
| a COPY under way (`c`) | not touched | stored | one step, the polygon's | unchanged |

So the card's `Today` is right for the bench and for one level down, with one thing it does
not say: the polygon is NOT stored on the code before (the card: "the polygon is closed and
stored"): it is lost in every one of the four move cases. The session log held `xschem polygon
...` all the same, so the log given again ended on another sheet than the session. The
autosave file beside the bench held the device at (420,320) (row A4, red on the base).

The cause: `abort_operation()` closed the polygon FIRST (`new_polygon(END)`: its `push_undo()`
stores the sheet as the move's live steps have it at that moment) and gave the move up after
it. With the polygon's step on top of the list, the move's give-up (`move_objects(ABORT)`;
`kiss_take_back()` pops a step when the note of its own start does not hold any more) did
not find the list as its start had left it. I did not take the four cases apart further: the
cure is the order.

A copy was right in all five configurations (probe `p/more.tcl`, cases K1 to K4, and A5):
nothing of a copy is on the sheet before it is put down. The polygon begun BEFORE the `m`
(R1 selected, Shift-P, three clicks, `m`, Escape; case M1) and a move with `enable_stretch`
on (case T1) had the fault too; with the other profile (`cadence_compat` off,
`infix_interface` on; case O1) the same steps were right before and are unchanged.

### 2206

The line command resting (Shift-L, two clicks, one Escape: `ui_state` 0, `last_command` 4)
and the wire command resting (a wire ended by a double click: `last_command` 1), then each
door (cases B-rest* of the probe). Before, every one said it:

    Rectangle: in-progress line abandoned
    Polygon: in-progress line abandoned
    Insert symbol: in-progress line abandoned
    Arc: in-progress line abandoned
    Place text: in-progress line abandoned
    Net label: in-progress line abandoned
    Descend: in-progress line abandoned -- click the instance to descend into (ESC to cancel)

(and `wire` for the wire command). The card's `Today` is right. Also measured, and NOT in the
card's steps: a command that only WAITS for its first click (`w` or Shift-L pressed, no
click) gets the same sentences at the same doors (cases B-wait*), and `u` there says `Undo:
in-progress line abandoned` for a line and nothing for a wire. A line or a wire BEGUN gets
the sentence, rightly (cases B-begun*).

The cause: `abort_wire_line_command()` (src/callback.c) answers one `1` for three states (a
draw begun, a command waiting for its click, a command resting), and `leave_wire_draw_for()`
and the `descend_pick` branch said the sentence for any `1`.

### The addition (issue 2193)

`xschem paste`, `xschem place_text` or `xschem place_symbol` typed in the Command window (the
start is a line of the log), then a competing key (cases C-typed* of the probe). Before: `w`,
Shift-L, `r`, Shift-P and `t` give the thing up (`Wire: pending paste abandoned`, `Wire:
pending placement abandoned`) and the log gains no line; the Delete key with a typed copy in
hand gives it up and writes no line either. `u` writes `xschem undo` (right before). A typed
competing command (`xschem place_text`, `xschem rect`) writes its own line, whose replay
gives the thing up by itself (right before). The reader's finding is right, and it has one
more door than `leave_merge_for()`: the twin gate `leave_placement_for()` (a text, a symbol,
a pin), and `paste_in_hand_given_up()` (Delete, Ctrl-x).

## What is built

### 2205: `abort_operation()`

With a move under way AND a polygon begun (and no copy, no thing being placed, no paste) the
polygon is not closed at the top of the function: the move is given up first, in the move's
own arm, and the polygon is closed there, after `abort_pending_merge()` and before
`clear_orphan_gesture_bits()` (which would drop it). Nothing else of the function moved. Every
caller of `abort_operation()` gets the order (Escape, `xschem abort_operation` of a script
or of a replayed log, `placed_alone()`, the right-button menu's `Abort command`).

After (the probe and the suite): the device is back and still selected, ONE polygon is
stored, nothing is in hand; `u`, `u`, `u`, `U`, `U`, `U` walk "the polygon goes, the edit
goes, nothing; the edit again, the polygon again, nothing" in all four configurations and
one level down; the autosave file holds the device at its place and the polygon; the
session's lines given again end on the session's sheet.

### 2206: `wire_line_only_rests()`, `leave_wire_draw_for()`, the `descend_pick` branch

`wire_line_only_rests()` answers 1 when `last_command` is on, no wire or line is begun and
no wire or line command waits for its first click. It is asked BEFORE the teardown. The
teardown runs as before (the resting command goes off: measured, `last_command` 0, and the
next two clicks draw the rectangle and no line: rows N1, N2); `leave_wire_draw_for()` then
returns without its sentence, and the Descend pick says its plain prompt. One function
serves every call site of `leave_wire_draw_for()`.

### The addition: `hand_given_up_line()` and the three doors

`leave_placement_for()` and `leave_merge_for()` read `hand_start_in_log()` before their
teardown and, when the thing was given up and its start is a line, write `xschem
abort_operation 1` through `hand_given_up_line()`; `paste_in_hand_given_up()` does the same.
The helper puts `actionlog_cmd_logged` back as it was, so the wrapper of the command that
asked still writes that command's own line (the idiom of `end_live_fluid_drag()` and of
issue 2096 in `save_schematic()`): row U2193-C-paste-typed. `u` and `U` come through the
same gates and write their own line; a second line before it would make the replayed
`xschem undo` take back an edit the session kept, so the `undo` arm calls the gates inside
`actionlog_suppress_push()` / `actionlog_suppress_pop()` (the teardowns themselves write no
line: read in `abort_placement_preview()`, `abort_pending_merge()` and `delete()`). About 20
lines of C, inside the bound.

**The doors, by a grep** of every caller of `abort_operation()`, `abort_placement_preview()`,
`abort_pending_merge()` and `escape_gesture()`:

| door | what it calls | line now | row |
|---|---|---|---|
| Escape | `escape_terminal()` | yes (item RB) | RB's rows E |
| the key or command of a wire, a line, a rectangle, a polygon, an arc, a circle, a snap wire, a zoom box, a text, a symbol, a net label, a pin or label form's paste gate, a graph, an image, a screen grab, a netlist, a second paste or merge | `leave_placement_for()`, `leave_merge_for()` | yes | U2193-C-{paste,text,symbol}-{w,L,r,P,arc,circ,snap,zoom}, -paste-t, -paste-typed |
| a save's doors, the hierarchy list and print (`door_gives_up_in_hand(what, 1)`) | the same two gates | yes (not driven by a row: their own line gives the thing up in a replay too) | none |
| the Delete key, the key `x` with Ctrl, the right-button menu's cut entry, `xschem delete`, `xschem cut`, each with a copy in hand | `paste_in_hand_given_up()` | yes | U2193-C-paste-del (the Delete key) |
| `u`, `U` | the two gates, from `undo_gives_up_gesture()` | no: their own line | U2193-C-text-u, -paste-U, RB's Z2 |
| a sheet replaced in the window | `give_up_in_hand()` | no (issue 2193, Limits) | none |
| a placement form closed (`ciform::abort_if_placing`, `addpin::abort_if_placing`, `addlabel::abort_if_placing`, the Cancel of the file dialogs) | `xschem abort_operation` | no: Open U-4 | none |
| the right-button menu's `Abort command` | `abort_operation(1)` | no: Open U-4 | none |
| a copy from another xschem whose selection is cleared | `abort_operation(1)` | no: Open U-4 | none |

## The rows, and how each was seen red

"Base" is the binary of `/home/analog/g13rb` (clean at `f3f88a7d7`, the commit this copy was
made at: the code before the item), run through this copy's launcher with
`XSCHEM=/home/analog/g13rb/src/xschem` (`logs/arm_BASE_logdir.out`,
`logs/arm_BASE2_logdir.out`): nothing is written in that tree.

- `tests/headless/test_escape_move_then_polygon_2205.tcl` (new): red on the base: A.1 A.2 A.3
  A4, B.1 B.2 B.3, C-memory-fluid1.1 .2 .3, C-disk-fluid0.1 .2 .3, C-memory-fluid0.3,
  C-memory-fluid1-down.1 .2 .3, S1, S3, D5, L1 (S3 was added after my first run and was
  seen red as the probe's case M1, `logs/more_base.out`; the second reader's run of the
  whole suite on the base shows it red with the others:
  `/home/analog/gbs15/R13/Uv/logs/arm_ownBASE_logdir.out`). Green on the base, as they say
  ("as before"): D1, D2, D3, D4, D6, S2, C-memory-fluid0.1 and .2.
- `tests/headless/test_resting_command_not_in_progress_2206.tcl` (new): red on the base: R1
  to R7 and W1 to W7. Green on the base, as they say: N1, N2 (the teardown always
  ran), K1 to K5 (kept), P1, P2 (as before; the last pass turned them: `## Last pass`).
- `tests/headless/test_escape_gives_up_a_started_line_2193.tcl` (item RB's; group C added,
  rows named U2193-C): red on the base: the 24 rows U2193-C-{paste,text,symbol}-{w,L,r,P,arc,
  circ,snap,zoom}, U2193-C-paste-t, U2193-C-paste-del, U2193-C-paste-typed, and U2193-T3 (the
  two tabs; it needs a display and the log, and the second reader's run on the base shows it
  red with the others). Green on the base, as they say: U2193-C-keyed, U2193-C-text-u,
  U2193-C-paste-U.
- Turned in the same change, each with its reason in a comment: row N7 of
  `tests/headless/test_wire_and_line_give_each_other_up_2115.tcl` (it held `Rectangle:
  in-progress line abandoned` for the resting line command) and row MS9b of
  `tests/headless/test_cmdmode_descend_0201.tcl` (the row issue 0389 names: it held `Descend:
  in-progress wire abandoned -- ...` for the resting wire command).

Every row of the U2193-C group is read at the END of the session's lines given again
(`replay_action_log` on the bench as saved, in the same xschem after the bench is loaded
again: item RB's own `escaped` and `replay_of`), never at a line's text alone. Not a second
xschem process: Gaps.

## Join

- **`abort_operation()` has a twin ending.** Both the move's arm and the copy's arm end with
  `clear_orphan_gesture_bits(); return;`. After a merge `/usr/bin/grep -n 'poly_after_move'
  src/callback.c` must show these lines in this order: the declaration; the assignment (`=
  (xctx->ui_state & STARTPOLYGON) && (xctx->ui_state & STARTMOVE) &&`); `if((xctx->ui_state &
  STARTPOLYGON) && !poly_after_move)`; and `if(poly_after_move && (xctx->ui_state &
  STARTPOLYGON))`. The last one stands in the block `if(xctx->ui_state & STARTMOVE)`, after
  the comment line that ends `reaching here with either still set is impossible. */` and
  before that block's `clear_orphan_gesture_bits();`: NOT in the block `if(xctx->ui_state &
  STARTCOPY)`.
- **RB's line**: `escape_terminal()` is not touched. `xschem abort_operation 1` of a log
  runs `abort_operation(0)`; a replay has no polygon begun (a polygon is replayed by its
  commit line), so the new order changes nothing for a log that holds the line (RB's rows
  E-then, Z6, O3 are green).
- **`hand_given_up_line()`** stands right above `leave_placement_for()`. After a merge
  `/usr/bin/grep -n 'hand_given_up_line(' src/callback.c` must show the definition and its
  call sites, one in `leave_placement_for()`, one in `paste_in_hand_given_up()`, one in
  `leave_merge_for()`, and no other call (the comment over `paste_in_hand_given_up()` names
  the helper by its place, without the parenthesis, since the last pass). A neighbour (NB, RD) who gives a thing in hand up at a NEW place calls
  it with `hand_start_in_log()` read BEFORE the teardown, unless that place writes a line of
  its own that gives the thing up in a replay.
- **`src/scheduler.c`**: `actionlog_suppress_push();` / `actionlog_suppress_pop();` stand at
  two new places, both in the `undo` road: around the two gates in `undo_gives_up_gesture()`
  (the pop BEFORE the `abort_operation()` of a move, which is not wrapped: row case (g) of
  `test_actionlog_suppress_gate` holds that rule) and around `leave_placement_for("Undo")` in
  the `else` arm of the `undo` arm of `run_core()`.
- **The port to the other tree**: the one call is `hand_given_up_line(in_log)` after a
  teardown that answered 1; that tree's own gates need it where they tear a placement or a
  paste down. `wire_line_only_rests()` is asked before `abort_wire_line_command()`.
- `tests/run_regression.tcl`: two lines in each list, after RB's two and before
  `test_no_untitled_litter`. `src/startup_quiz_bank.tcl`: two entries after
  `undo-gives-up-a-shape-begun`, one after `escape-after-typed-paste-in-log`; the proofs
  quote lines of this item alone (`if(poly_after_move && (xctx->ui_state & STARTPOLYGON))`,
  `static int wire_line_only_rests(void)`, `static void hand_given_up_line(int in_log)`).
- Papers: `doc/claude/issues/2193-*.md` (item RB's file: a paragraph in "What it does now",
  its Limits and its Suite section), `doc/claude/issues/0389-*.md` (its status line),
  `doc/claude/issues/2113-*.md` (one Limits bullet), `doc/claude/WIRING.md` (two bullets).

## The states beside the item, and what each did

2205: two devices selected and moved (S1: both back, both selected); the polygon begun
before the `m` (S3); one level down (B); the undo in memory, fluid editing off, both (C); a
move with `enable_stretch` on (probe T1: cured); the other profile (probe O1: right before,
unchanged); a copy (D1, probes K1 to K4: unchanged); a rectangle or a wire with the move
(D3, D4: unchanged); a script's `xschem abort_operation 1` (D5); `u` and `u` (D6: unchanged);
the autosave file on disk (A4); the session log given again (L1). Not tried: a second tab or
window, a drag with the button held and Shift-P pressed meanwhile, a read-only sheet (no
move starts there).

2206: the wire command and the line command, each against seven doors; the next two clicks;
a line and a wire begun; a waiting command; `w` over a resting line command (K5). The other
profile: see "What was run". No display: the rows run on `--nogui` (the status line's record
is read, `xschem get statusmsg`).

The addition: a copy, a text and a symbol against eight gates; a thing taken by its key;
a typed competing command; `u` and `U`; the Delete key; one line of two commands and a
sourced file were read, not driven (the gate reads the note before the typed line is
written, so a paste given up INSIDE its own typed line writes no gate line and the line
replays as it ran). Two tabs: the note is the window's own (issue 2117); item RB's rows T1
and T2 hold it for Escape, and no row of mine drives a gate in a second tab.

## What changed that nobody asked for (against the base)

- 2206: the status line is no longer HELD for five seconds at a gate pressed over a resting
  command (nothing is said, so nothing is held): the pointer's readout comes back at once.
- 2205: after Escape with a move and a polygon the device stays SELECTED (an aborted move
  keeps its selection, as a move alone does); before, nothing was selected on the bench.
- The addition: the Command window's pane shows the line `xschem abort_operation 1` when a
  gate gives a typed thing up (it is written with its echo, as Escape's line is).

## Decisions that are the user's

### Open U-1 (issue 2206, Open 1): a command that only WAITS for its first click is still called in progress (ANSWERED: built silent in the last pass)
`w` (no click), then `r`: `Rectangle: in-progress wire abandoned`. Nothing is begun there
either, and the chosen words ("No sentence when nothing is begun") cover it, but the card's
steps measured the resting command and the brief names it ("a line or wire command that only
rests"): built narrow. Recommended: silent too. It is one condition less in
`wire_line_only_rests()` and two rows (P1, P2) that turn. The wire and line commands already
replace each other's waiting command with no word (issue 2115, row K3).

### Open U-2 (issue 2206, Open 2): `u` with a line command that waits says `Undo: in-progress line abandoned` (ANSWERED: no word, built in the last pass)
Issue 2045's sentence (it tells that the press took no edit back). It follows U-1.

### Confirm U-3 (issue 2193): the line is written at the twin gate and at Delete too
The addition names `leave_merge_for()`. The reader's own second case (a typed text, then
`w`) goes through `leave_placement_for()`, and Delete with a typed copy in hand through
`paste_in_hand_given_up()`; all three are built, inside the bound. The alternative: the
paste's gate alone, the other two as open cards.

### Open U-4 (issue 2193, Limits): four doors still write no line
A placement form closed with its thing in hand, the right-button menu's `Abort command`, a
copy from another xschem whose selection is cleared, a sheet replaced in the window. None
was driven. Each is `hand_given_up_line()` at one more place, if wanted.

### Confirm U-5 (issue 2205): a copy under way keeps the order it had
Measured right in five configurations; the cure is no wider than the move.

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep -rlE 'in-progress (wire|line) abandoned|resting (wire|line)|polygon begun|
pending paste abandoned|pending placement abandoned' doc/claude/issues/` (issues 0243,
0245, 0247, 0248, 0257, 0263, 0265, 0389, 1996, 2028, 2045, 2113, 2114, 2115, 2178, 2193 and
my two); none of them holds `THE RULING IS STILL THE USER'S`, `leave .. for me` or `for me`.
`bash tests/headless/owed.sh show` (read only; `logs/owed_show.txt`): the entries near the
item are `rule 1620` (whether `unselect_all` is logged: not touched; the line written here
keeps the selection) and `rule 1619` (the replay door's wording and whether it runs in the
current session: not touched). The two checks made before the brief
(`/home/analog/gbs15/R13/work/kept_check.md`, `confirm_check.md`) say `clear` for 2205 and
2206. Issue 0389 was OPEN with no kept mark; the card that carried it is answered.

## What was run, on which arm, and what it said

Every start behind `sh /home/analog/gbs15/R13/ok_to_run.sh`, niced, one process tree at a
time, off the user's screen (`env -u DISPLAY AUDIT_DISPLAY=private`), each suite through
`tests/headless/run_suites.sh` (its own `timeout`). Runner: `/home/analog/gbs15/R13/U/run_arm.sh`;
logs: `/home/analog/gbs15/R13/U/logs/arm_*.out`.

**My suites, after the last change of a suite** (`logs/arm_fin_*.out`):

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_escape_move_then_polygon_2205` | ALL PASS (30 checks) | ALL PASS (30 checks) | ALL PASS (31 checks) |
| `test_resting_command_not_in_progress_2206` | ALL PASS (25 checks) | ALL PASS (25 checks) | ALL PASS (25 checks) |
| `test_escape_gives_up_a_started_line_2193` | ALL PASS (5 checks) | ALL PASS (5 checks) | ALL PASS (65 checks) |

The `skip:` lines of these runs: `U2205-L rows` on the two arms without the log (row L1 runs
with `--logdir`: it ran, green); `RB2193-E H K Z T rows` on the two arms without the log
(they, and my U2193-C rows and U2193-T3, run with `--logdir`: they ran, green; T1, T2 and
U2193-T3 need a display, which that arm has).

**The family, the suites a grep of `tests/` finds, and the fences** (`logs/arm_all_*.out`;
the lists `list_nogui.txt`, `list_display.txt` are made from the two registration lists:
the `--nogui` arm ran the suites of `hcases`, the display and `--logdir` arms those of
`dcases`). The grep: `pending (paste|placement) abandoned|abort_operation|descend_pick|
leave_merge_for|leave_placement_for|leave_wire_draw_for|paste_in_hand|in-progress` over
`tests/headless/*.tcl`, plus the brief's family, plus the fences of COMMON.md points 15, 47
and 55.

- `--nogui`: 51 suites, 51 PASS.
- the display: 48 suites, 48 PASS.
- `--logdir`: 48 suites, 48 PASS.

Among them, with their counts on (`--nogui` / the display / `--logdir`):
`test_move_given_up_at_quit_and_way_up_2113` 203 / 231 / 238; `test_shape_draw_gate` 422
(`hcases` only); `test_thing_in_hand_given_up_by_u_2117` 2 / 2 / 36; `test_action_pos_2162`
86 / 97 / 99; `test_wire_and_line_give_each_other_up_2115` (row N7 turned) 41 / 41 / 43;
`test_cmdmode_descend_0201` (row MS9b turned; `dcases` only) 130 / 130;
`test_placement_wire_gate` 189 (`hcases` only); `test_placement_preview_doors` 210 / 212 /
212; `test_paste_in_hand_writes_nothing_2005` 97 / 100 / 100; `test_paste_modify_flag_0244`
445 on each; `test_u_gives_up_a_line_or_a_shape_2045` 166 / 166 / 185;
`test_netlist_or_save_gives_up_a_move_2028` 847 / 844 / 844; `test_drag_abort_backup_1716`
75 / 113 / 114; `test_log_pickup_and_clicks_2225` 5 / 5 / 48; `test_selflog_grep_guard` 391
(`hcases` only); `test_select_log_1620` 31 / 34 / 34; `test_sod_pick_no_select_0204` 75 / 75
(`dcases` only); `test_descend_doors_1228` 31 (`hcases` only). The fences:
`test_issue_stamp` 102, `test_home_isolation` 123, `test_registered_banner_1626` 10,
`test_snprintf_fmt_1608` 48 (`--nogui`); `test_startup_quiz` 687 / 772 / 772;
`test_ase_saved_results_1705` 79 / 92 / 92; `test_ase_simchoice_1395` 31 on each;
`test_fluid_capture_1817` PASS on each; `test_no_untitled_litter` 21 on each (its row G1 is a
`skip:` in a run by hand: see Gaps). After the last change of a suite the fences ran once
more on `--nogui` (`logs/arm_fence_nogui.out`): all PASS, the same counts.

Left out of the grep's list, as not on the item's road (they name `abort_operation` only to
tidy up, or are not suites): `test_wave_viewer`, `test_wave_axis_zoom`, `test_op_annot`,
`test_raw_read_dispatch`, and nine unregistered files.

**Not registered, run once on the display** (`logs/arm_unreg_display.out`):
`test_statusmsg_hold_0248` ALL PASS (7 checks), `test_verb_noun_descend_0200`,
`test_actionlog_suppress_gate`, `test_descend_refusal_channel_0251`,
`test_drag_keeps_selection`: PASS. `test_context_menu_log` and `test_gesture_end_log`:
NORESULT without the log on this copy AND on the base (they need the log); with `--logdir`
both are ALL PASS on this copy and on the base (`logs/arm_unregL_logdir.out`,
`logs/arm_unregLBASE_logdir.out`).

**Probes** (`/home/analog/gbs15/R13/U/p/`, each through `gated_xschem.sh` with `timeout
400`, on a private display with the log on): `today.tcl` (Before on `/home/analog/g12t`,
After), `more.tcl` (a copy in four more configurations, the polygon before the `m`, the
other profile, `enable_stretch`; base and After), `std.tcl` (issue 2206 with `cadence_compat`
off: with `persistent_command` on the first Escape of a wire leaves the command resting, the
base says `Rectangle: in-progress wire abandoned`, After nothing; with it off nothing rests
and nothing changed), `beside.tcl` (finding F1; base and After the same), `shot.tcl` (the
window's own pixels after Escape, by `import -window root` on the private display:
`/home/analog/gbs15/R13/U/shots/sheet.png`: the device back at its place and selected, the
polygon as Escape stores a polygon begun alone, no rubber left; on the base the device put
down at the pointer and no polygon).

`tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13u`: two terminators, no entry
twice, the quiz bank complete with no id twice. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

## The rehearsal: the user's start line, a copy of their settings, a copy of their bench

`/home/analog/gbs15/R13/U/reh/start.sh` and `reh.tcl`: the exec line of `sky130A/run.sh`
(`--script sky130A/cadence_style_rc`, the sheet in `XSCHEM_WORKAREA_SHEET`), HOME a fresh
copy of the settings copy `/home/analog/gbs15/R7/J/home0`, the sheet a COPY of the bandgap
bench in my folder (`wa/tb_bandgap/schematic/tb_bandgap.sch`: 26 instances, 11 wires; its
md5 is the same after the runs, nothing stands beside it, autosave off in the probe), a
private display under openbox at 1920x1080. The settings read there: `cadence_compat` 1,
`fluid_editing` 1, `persistent_command` 1, `infix_interface` 0, `escape_deselects` 0, undo
on disk. Base (`reh/base3.txt`, `reh/base2.txt`) against this copy (`reh/after3.txt`,
`reh/after2.txt`):

- 2205, the block `x1` (wires on its pins) by `m`, Shift-P, three clicks, Escape. Base: `x1`
  is PUT DOWN at (850,-720), the pointer's place, the polygon is not on the sheet, nothing
  is selected. This copy: `x1` is back at (450,-460) and selected, one polygon more, the
  rest of the sheet as loaded; `u` gives the sheet as loaded.
- 2206, Shift-L, two clicks, Escape, `r`. Base: `Rectangle: in-progress line abandoned`.
  This copy: no sentence (the pointer's readout), the line command off.
- 2193, a device copied, `xschem paste` typed in the Command window's own entry, `w`: `Wire:
  pending paste abandoned` in both; the log's last lines on the base `xschem copy`, `xschem
  paste`; on this copy `xschem copy`, `xschem paste`, `xschem abort_operation 1`.

## Quiz

Three questions, all `mc` (the true/false balance of row A11 is not moved):
`escape-move-then-polygon` and `resting-command-is-not-in-progress` under the topic `Lines
and shapes` (it held one question), `competing-key-after-typed-paste-in-log` under `Session
log: moves, clicks` (it held three). No existing question was made wrong: the two that quote
`in-progress ... abandoned` (`undo-gives-up-a-shape-begun`, and the one of issue 2115) are
about a line or a shape BEGUN.

## Older look cards (COMMON.md point 90)

`/home/analog/opx_spike/rulings_1915/try_cards11.json`, `try_cards12.json` and
`/home/analog/gbs15/R12/cards/try_cards13.final.json`, searched for `in-progress` and for
Escape with a polygon: two cards quote the sentence, both for a line BEGUN (`look-u-with-a-
line-or-a-shape-begun-gives-it-up-and-nothing-else`: `Undo: in-progress line abandoned`;
`look-a-wire-begun-in-a-block-is-given-up-by-the-way-up-and-w-gives-a-line-begun-up`: `Wire:
in-progress line abandoned`): unchanged. No card's step is made untrue. No look card is
written for this item (the brief asks for none).

## Files changed (`git status --short`)

```
 M doc/claude/WIRING.md
 M doc/claude/issues/0389-descend-pick-says-in-progress-wire-abandoned-for-a-merely-resting-wire-command.md
 M doc/claude/issues/2113-quit-the-close-button-and-the-way-up-give-a-move-under-way-up-before-their-box.md
 M doc/claude/issues/2193-escape-of-a-thing-whose-start-is-a-line-of-the-session-log-writes-the-line-that-gives-it-up.md
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M tests/headless/test_cmdmode_descend_0201.tcl
 M tests/headless/test_escape_gives_up_a_started_line_2193.tcl
 M tests/headless/test_wire_and_line_give_each_other_up_2115.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2205-escape-with-a-move-under-way-and-a-polygon-begun-gives-the-move-up-first.md
?? doc/claude/issues/2206-a-wire-or-line-command-that-only-rests-is-not-called-in-progress.md
?? doc/claude/left_1915_batch/receipts/R12-U-fix.md
?? tests/headless/test_escape_move_then_polygon_2205.tcl
?? tests/headless/test_resting_command_not_in_progress_2206.tcl
```

Both issue numbers are used. `NUMBERING.md` is not edited.

## Gaps I know of

- **In the user's own form the item was driven once, by script** (see "The rehearsal"
  below): the keys and clicks go in through `xschem callback`, not as X events, the device
  is selected by `xschem select instance`, and no Tip of the day came up in these starts. No form or box is added by this item, so nothing was measured at 1366x768.
- **The replay of the U2193-C rows is in the same xschem** (the bench loaded again, then
  `replay_action_log`), as item RB's rows are, not in a second process.
- **`doc/claude/TEST_LESSONS.md` was not read whole**: its outline, and the bullets on a
  session-log row, on the held click's line, on an undo walk and on "it says nothing". The
  suites are modelled on the family's (`test_move_given_up_at_quit_and_way_up_2113`,
  `test_wire_and_line_give_each_other_up_2115`, item RB's).
- **Row G1 of `test_no_untitled_litter`** is a `skip:` outside the full regression. My two
  suites edit only the named bench in their scratch folder (never an untitled sheet), and
  `find` shows no `untitled~.sch` under `tests/headless/.scratch` after the runs; the lane's
  own start was not reproduced.
- **A gate in a second tab** has one row (U2193-T3); a second window (not a tab) has none.
- **The doors of the table above without a row** (a save's doors with a typed thing in
  hand, Ctrl-x, `xschem delete` typed) were not driven.
- **Item RB's F3** (the mark of "a move with its wires" outlives a stretch move given up
  before its click; RB's receipt names "the Escape road: item U's ground" for its cure) is
  not in my brief or in the addition, and is not built.
- **2206 with no display**: the sentence is read from the window's record (`xschem get
  statusmsg`); nothing else differs there.

## Findings

### F1 (HIGH by the round's scale; older, both builds the same; on the item's road; NOT built): a shape COMPLETED while a move is under way is lost, and Escape then puts the block down
Probe `p/beside.tcl` (`logs/beside_base.out`, `logs/beside_after.out`: the same). R1
clicked, `m` (it hangs on the pointer), then `r` and two clicks (the two corners of a
rectangle), the pointer moved:

- there is NO rectangle on the sheet and the move is still under way;
- Escape then: R1 is PUT DOWN at the place of the second click (380,-120), eleven wires,
  nothing selected; `u` puts it back, `U`, `U` bring the displaced sheet again;
- a third click instead of Escape puts R1 down where it is clicked (as asked), still with
  no rectangle, and the first `u` shows R1 at (380,-120): the sheet in mid-move.

The same with a polygon closed by a click on its first point (cases Q3, Q4). It is the card's
own fault at another exit: an undo step pushed while a move is under way holds the sheet in
mid-move, and what was stored in between is lost at the move's next step. Issue 2205 cures
the exit the card names (Escape with the polygon still open). Not measured for a copy.
A cure of the whole family would be one rule at the drawing commands: `r`, Shift-P, the arc,
the circle (and `w`, Shift-L) pressed with a move or a copy under way give it up first, as
the key `t` does since issue 2006 (`placed_alone()`) and as every other pair of commands
gives each other up. About ten lines at the gates, one sentence (`Rectangle: move given
up`), rows; it is a new behaviour at those keys, so it is the user's.

### F2 (low; older; beside the item; NOT built): Delete with a text or a symbol being placed leaves the placement's bits up
Probe `p/today.tcl`, cases C-typedtext-del and C-typedsym-del (both builds): the thing goes,
`ui_state` keeps `PLACE_TEXT|STARTMOVE` (1056) or `PLACE_SYMBOL|STARTMOVE` (8224) with
nothing selected, the log holds `xschem delete`; the next Escape clears it. What a click does
in that state was not measured.

## What the driver must decide

1. **F1** (HIGH, older, not built): whether the drawing commands give a move under way up
   first. An open card for the user, with the measurements above.
2. **Open U-1** (issue 2206): a command that only waits for its first click still says the
   sentence. Recommended: silent too.
3. **Confirm U-3** (issue 2193): the line is also written at `leave_placement_for()` and at
   Delete with a copy in hand, not only at `leave_merge_for()`.
4. **Open U-4** (issue 2193, Limits): four doors that still write no line.
5. **Open U-2** (issue 2206, Open 2) follows the answer to U-1.

(Items 2 and 5 were answered by the rulings on the second reading and are built: `## Last pass`.
Item 1 stays the user's card; items 3, 4 and 6 were kept.)
6. **Confirm U-5** (issue 2205): the new order is for a MOVE by itself; a copy under way and
   a move that carries a paste, a pin or a placement keep the order they had (a copy was
   measured right before: rows D1 of the suite).

## About my own runs

One process tree at a time. Two chains ran as background tasks of the harness
(`chain1.sh`, `chain2.sh`: suites one after another, each behind the guard) while I wrote
papers; no other start was made while a chain ran. The guard waited once, 60 s (load). No
run stood at a dialog; no `timeout` fired; nothing was signalled. The binary of
`/home/analog/g13rb` (the base) and of `/home/analog/g12t` (before the batch) were RUN
through this copy's launcher with `XSCHEM=`; nothing was written in those trees. One shell
line asked `sh tests/headless/owed.sh show` and failed on the script's bash syntax (it is a
bash script); the second, with `bash`, read the ledger (read only).

**A write outside my two folders, by the product's default.** The first two starts of the
rehearsal (01:32:23 and 01:32:41) used the user's start line as it is, with no `--logdir`:
xschem then writes its session log to `/tmp/Xschem.log` and rotates the older ones
(`/tmp/Xschem.log.N`, a set shared by every xschem of this machine started that way). Two
logs of that set are mine (`/tmp/Xschem.log` and `/tmp/Xschem.log.7`, 405 bytes each), and
the rotation may have dropped the two oldest of the set. I left the set as it is. The later
starts carry `--logdir` into my folder. The first of the two also printed nothing (the start
line's stdout is not the probe's): its lines are in `reh/after.txt` from the second.

Left in my folder for the reader: `wa/` (the copy of one bench folder, 32 kB), `reh/`,
`p/`, `logs/`, `ld/`, `shots/`, `scratch/`.

Autosave files (`find /home/analog/g13u -name '*~.sch' -o -name '*~.sym'`, without
`/.scratch/`): 0 at the start, 0 at the end. None under `/home/analog/gbs15/R13/U/` either.

End: 01:36:53 MST (`date`), the last count taken; the guard's one wait of 60 s is inside it.

## Last pass

Start 02:54:11 MST on 12 December 2026 (`date`), 45 minutes. The rulings:
`/home/analog/gbs15/R13/rulings13_U.md` (read whole); the second reading:
`/home/analog/gbs15/driver/verify13_U1.md` (read whole; its probes in
`/home/analog/gbs15/R13/Uv/` were read and one was copied into my folder, nothing was
written there). The sections above are the first pass as handed back, with a note where the
last pass answered a card.

### Ruling 1 (the second reading's F2): BUILT, one statement

`xctx->push_undo();` before `store_poly()` in the coordinate form of the `polygon` branch
(`xschem_cmds_p()`, src/scheduler.c), where the `rect` branch has its own before
`storeobject()` (issue 0127). Nothing else in the branch.

**What a script that calls `xschem polygon x y x y x y ...` sees now:** the polygon is one
undo step of its own, as a rectangle, a line and an arc called with coordinates are. One
`xschem undo` after it takes the polygon and nothing else. Before, the polygon was stored
with no step, so one `xschem undo` took back the edit made BEFORE the polygon and the
polygon with it. A script that relied on that (one undo for two things) now needs two. The
forms with fewer than three points are untouched (they arm the command and store nothing).

Rows (suite `tests/headless/test_escape_move_then_polygon_2205.tcl`):
- **D7** (every arm): `xschem wire ...`, `xschem polygon` with three points, `xschem undo`
  called as a script calls them: the wire stays, the polygon goes.
- **L2** (`--logdir`): a wire typed in the Command window, Shift-P and three clicks, Escape,
  `u`; the session keeps the wire and has no polygon; the lines the log gained (`xschem wire
  ...`, `xschem polygon ...`, `xschem undo`) given again on the bench as saved through the
  replay door's own proc (`replay_action_log_run`): the wire is there, the polygon is not.
- Both RED on the handed-back code (the binary of the first pass, before `make`):
  `logs/arm_lp_red_logdir.out`: D7 answered `{{1 1} 0 0}` (the undo took the wire too), L2
  the same end in the replay. Green now.
- **L1** now gives its lines again through `replay_action_log_run` too (the second reading's
  F8), on the bench loaded again in the same xschem; green on the handed-back code and now.

### Ruling 2 (cards U-1 and U-2): BUILT, silent

`wire_line_only_rests()` (src/scheduler.c) now answers 1 for a command that only waits for
its first click as well as for one that rests, and 0 only where a wire or a line is begun
(`STARTWIRE` or `STARTLINE`). Its two callers (`leave_wire_draw_for()`, the `descend_pick`
branch in `xschem_cmds_d()`) are unchanged. **One statement outside the two functions the
bound names, inside the ruling's own words** ("`u` there says nothing of an in-progress line
either"): in `undo_gives_up_wire_or_waiting()` the word `Undo: in-progress line abandoned`
is now said for `STARTLINE` only, no longer for a waiting `MENUSTARTLINE`. The teardown of
`u` is as it was.

**Every state in which `abort_wire_line_command()` answers 1, after the change.** The second
reader's probe, copied (`p/vpb.tcl`, `p/vlib.tcl`: 13 states, 10 doors, `persistent_command`
1 and 0, and the stock keys), run on the code of this pass (`logs/lp_pb.T`) against the
reader's own run of the handed-back code (`/home/analog/gbs15/R13/Uv/logs/pb_g13u.T`):

| state (`ui_state`, `ui_state2`, `last_command`) | begun? | `wire_line_only_rests()` | at `r`, Shift-P, Insert symbol, a text, the Descend pick, Ctrl-v, the Arc command, a net label | at `u` |
|---|---|---|---|---|
| a wire begun (1,1,1); a wire with a piece down, still drawing | yes | 0 | `<Command>: in-progress wire abandoned`, as before | no word, as before (the wire begun is given up: issue 2007; the run with a piece down steps back and stays begun) |
| a line begun (4,2,4) | yes | 0 | `<Command>: in-progress line abandoned`, as before | `Undo: in-progress line abandoned`, as before |
| a snap wire begun (1,16,0) | yes | 0 | `... in-progress wire abandoned`, as before | no word, as before |
| the stock keys: `w` begins the wire under the pointer (1,0,1) | yes | 0 | said, as before | as before |
| the wire command waiting, by `w` or the menu (65536,1,0) | no | 1 (was 0) | NOTHING (was said); the Descend pick's prompt is the plain one | no word, as before |
| the line command waiting, by Shift-L or the menu (65536,2,0) | no | 1 (was 0) | NOTHING (was said); the plain prompt | NOTHING (was `Undo: in-progress line abandoned`) |
| the snap wire command waiting, from the menu (65536,16,0) | no | 1 (was 0) | NOTHING (was said); the plain prompt | no word, as before |
| the line command resting (0,2,4); the wire command resting (0,1,1); `persistent_command` 0 after the second click (0,1,1); the stock keys after one Escape (0,0,1) | no | 1 | nothing, as handed back | nothing, the command stays on, as before |
| nothing at all (0,0,0) | no | 0 | nothing | an undo |

The lines that differ between the two runs are the five waiting states (`w`, Shift-L, the
menu's wire, line and snap wire) at the eight doors and, at `u`, the two waiting line states;
no line of a begun state and no line of a resting state differs, and the sentence is counted
on the same lines of the begun states in both runs. After each door the command is off and
`r` with two clicks draws one rectangle, no wire and no line, as before.

Rows (suite `tests/headless/test_resting_command_not_in_progress_2206.tcl`):
- **P1 to P15**: the command armed by `w`, by Shift-L, by `xschem wire`, `xschem line` and
  `xschem snap_wire` and no click made, then `r`, Shift-P, Insert symbol: no `abandoned`
  sentence in the status line or the Command window, nothing begun. **P16, P18**: the Descend
  pick's prompt is the plain one. **P17**: `u` with the line command waiting says no word.
  All RED on the handed-back code (`logs/arm_lp_red_logdir.out`). P19 (`u`, the wire command
  waiting) and P20 (the next two clicks draw the rectangle) were green before and are green.
- **KD1 to KD23** (the one thing that must not be lost): a line, a wire and a snap wire
  BEGUN, at `r`, Shift-P, Insert symbol, the Arc command, `t`, a net label and the Descend
  pick: the sentence names it; `u` with a line begun says `Undo: in-progress line abandoned`;
  the stock keys' wire begun under the pointer is named. Green on the handed-back code and
  now.

**Rows turned for the rule only:**
- P1 and P2 of the 2206 suite as handed back (they held the sentence for the waiting
  command) are now P1 and P4 of the new group and hold the silence.
- `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl`: **T2** (it held `Undo:
  in-progress line abandoned` for the line command that waits; now: the command is given up
  and no `abandoned` word is said) and **J-disk-2**, **J-memory-2** (the menu's line command
  waiting, then `u`: the first element was the line's word; now any status line that is no
  `Undo:` sentence; the rest of the two rows, the log's comment and issue 2048's sentence at
  the second `u`, is as it was). Red on this pass's code before they were turned
  (`logs/arm_lp1_nogui.out`, the first run of this pass), each with its reason in a comment. Issue 2045's Limits say it.
- N7 (2115) and MS9b (0201) of the first pass: KEPT by ruling 8, untouched.

### Rulings 3 to 8

- **3 (F3), not built:** issue 2205's Limits say that a polygon of one or two points closed
  by Escape is stored and that its line given again stores nothing and leaves the Polygon
  command waiting. The driver's card.
- **4 (F1), not built:** issue 2205, Open 1 and its Limit carry the reader's measure (a copy
  under way is right; a rectangle or a polygon completed during a MOVE is lost and Escape
  then puts the block down, on the code before the batch too). The user's card.
- **5 (F4):** nothing here (item RD).
- **6 (F5; my F2), not built:** issue 2193's Limits now say "until the next Escape OR the
  next click, and that click is lost". The driver's card.
- **7 (F6 to F9):** `doc/claude/WIRING.md`: the sentence on issue 2113 now says Escape did
  the same until issue 2205; its bullets on issue 2206 and on `u` say the waiting state.
  The receipt: the Descend pick's branch stands in `xschem_cmds_d()`; the grep of the helper
  names its call sites and no figure; the red rows are listed as a run shows them (S3 and
  U2193-T3 among them). The comment over `paste_in_hand_given_up()` (src/callback.c, a
  comment only) says what a TYPED `xschem delete` or `xschem cut` writes. Row L1 goes through
  `replay_action_log_run`. **F8's two other rows are NOT added**: a typed `xschem delete`
  with a typed copy in hand needs the 2193 suite's session-and-replay frame around it (more
  than ten lines), and the Paste key over a resting command needs a copy put on the
  clipboard before the state is made (the reader's probe does it); both were measured right
  by the second reader and stay his measure.
- **8:** U-3, U-4, U-5 and the two turned rows are as handed back.

### What changed that nobody asked for (this pass, against the handed-back code)

1. At a door over a command that only waits the status line is not held any more: the
   pointer's readout stays (as for a resting command since the first pass).
2. `u` with a line command that waits: nothing tells that this press took no edit back (a
   wire command never said it). Issue 2206's Limits say it.
3. A script's `xschem polygon` with coordinates followed by `xschem undo`: above.
4. Nothing else in the states probe: its lines are the same as on the handed-back code but
   the ones named above.

### What was run in this pass, and what it said

Two builds (`make -C src`, serial, behind the guard): after the two rulings, and again after
the comment over `paste_in_hand_given_up()`; rc 0 and no warning in both
(`logs/lp_make.out`, `logs/lp_make2.out`). The binary is newer than both C sources, and
every figure below is from a run started after the last build and after the last edit of the
file it reads (the 2206 suite was run again after its header comment).

Before the first build, on the handed-back binary (`logs/arm_lp_red_logdir.out`): the 2205
suite 2 red (D7, L2), the 2206 suite 18 red (P1 to P18); every other row of the two green.

The first whole run of this pass found two reds, both mine and both repaired
(`logs/arm_lp1_*.out`): the three rows of the 2045 suite before they were turned, and row A9
of `test_startup_quiz` (the explanation of `resting-command-is-not-in-progress` was over its
budget after I widened it: shortened). The second whole run, on the final code
(`logs/arm_lp_*.out`, `logs/arm_lpx_*.out`), each suite alone through
`tests/headless/run_suites.sh`, `-` where the suite is not registered for the arm:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_action_pos_2162` | PASS (86) | PASS (97) | PASS (99) |
| `test_cmdmode_descend_0201` | - | PASS (130) | PASS (130) |
| `test_drag_abort_backup_1716` | PASS (75) | PASS (113) | PASS (114) |
| `test_escape_gives_up_a_started_line_2193` | PASS (5) | PASS (5) | PASS (65) |
| `test_escape_move_then_polygon_2205` | PASS (31) | PASS (31) | PASS (33) |
| `test_fluid_capture_1817` | PASS | PASS | PASS |
| `test_getprop_index_bounds` | PASS (103) | - | - |
| `test_in_hand_given_up_when_sheet_replaced_1996` | PASS (17) | PASS (35) | PASS (35) |
| `test_issue_stamp` | PASS (102) | - | - |
| `test_menu_keys_follow_table_2003` | PASS (33) | PASS (54) | PASS (54) |
| `test_move_given_up_at_quit_and_way_up_2113` | PASS (203) | PASS (231) | PASS (238) |
| `test_no_untitled_litter` | PASS (21) | - | - |
| `test_obj_pos_bounds_1719` | PASS (285) | PASS (285) | PASS (285) |
| `test_placement_preview_doors` | PASS (210) | PASS (212) | PASS (212) |
| `test_placement_wire_gate` | PASS (189) | - | - |
| `test_registered_banner_1626` | PASS (10) | - | - |
| `test_resting_command_not_in_progress_2206` | PASS (66) | PASS (66) | PASS (66) |
| `test_scripted_shape_undo` | PASS | PASS | PASS |
| `test_selflog_grep_guard` | PASS (391) | - | - |
| `test_shape_draw_gate` | PASS (422) | - | - |
| `test_startup_quiz` | PASS (687) | PASS (772) | PASS (772) |
| `test_thing_in_hand_given_up_by_u_2117` | PASS (2) | PASS (2) | PASS (36) |
| `test_two_menu_texts_name_their_own_key_2059` | PASS (3) | PASS (16) | PASS (16) |
| `test_u_gives_up_a_line_or_a_shape_2045` | PASS (166) | PASS (166) | PASS (185) |
| `test_wire_and_line_give_each_other_up_2115` | PASS (41) | PASS (41) | PASS (43) |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` | - | PASS (80) | PASS (91) |

The list: the three suites of the item; the suites of issues 2115, 0201, 2113 and 0127
(`test_scripted_shape_undo`); every file of `tests/headless/` that holds `xschem polygon` or
`in-progress` (`lp_grep.txt`), `test_obj_pos_bounds_1719` for its child script that calls the
coordinate form; the fences. Not registered, on the display: `test_actionlog_suppress_gate`,
`test_descend_refusal_channel_0251`, `test_nh_editor_flush_scroll`,
`test_pristine_untitled_viewer_0172`, `test_shape_setprop_log`, `test_statusmsg_hold_0248`,
`test_wire_complete_with_selection`: PASS; `test_gesture_end_log`: NORESULT on the display
without the log (as on the base in the first pass) and ALL PASS with `--logdir`.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (issue 2206's stamp
now `open=0`; issue 2205's stays `open=1`). The lists of `tests/run_regression.tcl` were not
touched in this pass (the checker: two terminators, no duplicate, `test_no_untitled_litter`
last in both). The tip of the day: `test_startup_quiz` green on the three arms; the
question `resting-command-is-not-in-progress` now says the waiting command too and its proof
quotes the line of `wire_line_only_rests()` that answers for it. No new question for ruling
1 (a script's `xschem polygon`; nothing on a designer's screen changes).

### Not done in this pass

- F8's two other rows (above). No row was added to `test_scripted_shape_undo` for the
  polygon (row D7 of the 2205 suite holds it).
- No second xschem process for the replays: rows L1 and L2 give the lines again through
  `replay_action_log_run` in the same xschem, on the bench loaded again (the second process
  is the reader's `p/pr.tcl`).
- The rehearsal in the user's form was not run again (the first pass's two starts wrote
  `/tmp/Xschem.log*`; none was made in this pass).

### About my own runs in this pass

One process tree at a time: two chains ran as background tasks of the harness (`chain3.sh`:
the states probe, then the suites one after another, each behind the guard), and while one
ran I wrote papers and started nothing. While the FIRST chain ran I also edited files it
reads (the turned rows of the 2045 suite, the quiz bank twice, the issue files): its arms
therefore read different states, and it was run again whole on the final files; the figures
above are the second run's. The guard never waited. Nothing was signalled; no `timeout` fired. Every start
carried `--nolog` or `--logdir` into my folder (the suites through `run_suites.sh`, the
probe through `runp.sh`): the newest file of `/tmp/Xschem.log*` is of 02:20, before this
pass began. Written: `/home/analog/g13u` and `/home/analog/gbs15/R13/U/` only; the reader's
folder was read and two of its files copied.

Autosave files (`find /home/analog/g13u \( -name '*~.sch' -o -name '*~.sym' \) -not -path
'*/.scratch/*'`): 0 at the end; none in my folder. `git status --porcelain`: 18 lines (the
16 of the first pass, and the suite and the issue file of issue 2045).

End of the last pass: 03:09:52 MST (`date`, at the last count).

## The driver's own check (after the last pass)

Run by the driver on the copy as handed back, after one comment of `wire_line_only_rests()` was put in true
words (the ruling it names is the driver's) and `make -C src` (rc 0, no warning), 03:13 to 03:36 MST on 12
December 2026, one start at a time. Outputs: `/home/analog/gbs15/R13/own/U_a.out`, `U_b.out`, `U_c.out`,
`U_g12t.out`.

- The item's suites and the turned suite of issue 2045, `--nogui` / display / `--logdir`: all PASS
  (2205: 31/31/33; 2206: 66/66/66; 2193: 5/5/65; 2045: 166/166/185).
- The 49 suites this receipt names, display and `--logdir` (98 runs): PASS, but for
  `test_descend_doors_1228` (FAIL on both arms), `test_shape_draw_gate` (TIMEOUT on both arms),
  `test_context_menu_log` and `test_gesture_end_log` (no result on the display) and
  `test_placement_wire_gate` (skips itself with a display; PASS without one, 189 checks). The first, the
  third and the fourth give the same on `/home/analog/g12t`, the code before the batch; the second timed out
  for both readers on the builds before the item too.
- 20 neighbour suites on the display (placements, doors, `u`, the replay door): all PASS.
- `ISSUE-STAMP: ok (0 problems)`; the lists of `tests/run_regression.tcl` and the quiz bank complete, no
  name twice; autosave files 0.
