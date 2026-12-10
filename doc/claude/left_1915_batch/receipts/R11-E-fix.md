# R11-E: something in hand at a door: a move is given up before the box at Quit, the close button and the way up (issue 2113); a wire or a line begun is given up at the way up (2114); `w` and Shift-L give each other up (2115); the guard at the way up's answer (2116)

Builder of item E, eleventh round, first cut, no second reader yet. Built on 2026-12-09 from
19:55 MST in the copy `/home/analog/g11e` (a linked worktree, HEAD detached at `ce551a8a6`), not
committed. Clock: read and planned from 19:55, the first start asked for at 20:04; the guard waited 3600 s (the hold of 19:57 to 21:03: the build stood behind it until 21:04), and the suites, the papers and the scripts of the user's form were written meanwhile; built, run and written up from 21:04 to 21:43 MST. Counted against the 130 minutes: about 50 (9 before the hold, the rest since 21:04). Cards:
`move-under-way-at-quit-the-close-button-and-the-way-up-is-put-down-and-yes-saves-it` -> `give-up`
(issue 2113), `a-wire-or-a-line-begun-in-a-block-stays-in-hand-across-the-way-up` -> `give-up`
(2114), `w-with-a-line-begun-and-shift-l-with-a-wire-begun-leave-both-hanging` ->
`give-up-first` (2115), `way-up-from-an-edited-block-with-a-tab-made-by-a-script-ends-xschem-at-yes`
-> `guard` (2116). All four issue numbers are used. Probes and logs: `/home/analog/gbs15/R11/E/`
(`logs/` the suites and the user's form, `sc/e1.tcl` the cards typed, `rs.sh` one suite on one
arm, `fam.sh` a chain, `start.sh` the user's start line on a scratch workarea).

## Procs and C functions changed or added (full names)

(The first cut's list. Repair pass 1 and the last pass each have their own at the head of
`## Repair pass 1` and of `## Last pass`, the last two sections; `## Cards`, `## What the
driver must decide` and `## Join` say the state after the last pass.)

- `src/actions.c`, changed: `go_back()`. Added: `go_back_other_tab_say()` (static).
- `src/callback.c`, added: `leave_other_draw_for()`. Changed: `door_gave_up_say()` (two more
  kinds: 5 `Wire`, 6 `Line`), `handle_key_press()` (one line in each of the arms `l`, `w`, and
  the two snap wire arms `s` and `W`), `context_menu_action()` (one line in each of the picks
  `Insert wire` and `Insert line`). Comments only: above `end_live_fluid_drag()` and above
  `door_gives_up_in_hand()` (the doors that call them).
- `src/scheduler.c`, changed: `xschem_cmds_l()` (one line in each of the arms `line gui` and
  `line` with no coordinates), `xschem_cmds_w()` (`wire gui`, `wire` with no coordinates),
  `xschem_cmds_s()` (`snap_wire`).
- `src/xschem.h`: the declaration of `leave_other_draw_for()`.
- `src/xschem.tcl`, changed: `hierarchy_ask` (one line, and its comment).
- `src/startup_quiz_bank.tcl`: three questions, topic `Something in hand` (new; three of
  its six places taken): `move-in-hand-at-quit-or-way-up`, `wire-begun-at-the-way-up`,
  `wire-key-with-a-line-begun`. Issue 2116 has none: no hand gets there.
- New suites, before `test_no_untitled_litter`:
  `tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl`,
  `test_wire_or_line_begun_given_up_at_way_up_2114.tcl`,
  `test_wire_and_line_give_each_other_up_2115.tcl` (each in `hcases` and `dcases`),
  `test_way_up_answered_after_another_tab_2116.tcl` (`dcases` alone: a tab needs a window).
  Shared helpers, not a suite: `tests/headless/door_in_hand_lib_2113.tcl`.
- Changed suites: `tests/headless/test_drag_abort_backup_1716.tcl` (rows O11, V1, V2, K1 to
  K3, K7 to K10, K18 and the name of R7; the header), `test_u_gives_up_a_line_or_a_shape_2045.tcl`
  (rows X9, X10, J-5, J-6; two comments).
- Papers: issue files 2113 to 2116 (new); a pointer in issues 1716, 2028 and 2045;
  `doc/claude/TEST_LESSONS.md` (two entries at the end of section 4);
  `doc/claude/WIRING.md` (section 2.1: one new bullet for issues 2113, 2114 and 2116, the
  bullets of issues 2028, 2045, the join of 2007/2045/2047 and 1996 brought up to date).

## What is built

### Issue 2113: a move under way is given up before the box at three doors

What the user saw (card; measured again, below): a device clicked, `m`, the pointer moved, then
the close button, File > `Quit Xschem` or (one level down) Ctrl-e: the device was put down
where the pointer was, the box asked, and `Yes` wrote the displaced device with its stretched
wires into the cell. Cause: `go_back()` and `hierarchy_ask` called `end_live_fluid_drag()`
(issue 1716, finding G1), which ends a live drag as its release would.

What changed:

- `go_back()`: when it asks (`confirm`), `door_gives_up_in_hand("Go up", 0)` FIRST (issue
  2028's function: `abort_operation(0)`, i.e. `move_objects(ABORT)` / `copy_objects(ABORT)`,
  for a move or a copy with something selected and no placement or paste riding it), and
  only when that gave nothing up `end_live_fluid_drag()` as before. `door_gave_up_say(gave_up,
  NULL)` at each way out: the Cancel return, before the line of a save that did not happen,
  and at the end, on the sheet above.
- `hierarchy_ask`: with the word `quit` (File > `Quit Xschem`, Ctrl-q, and the main window's
  close button when it ends xschem: all `quit_ask_all`), `catch {xschem give_up_under_way}`
  before the `xschem end_live_drag` that stays for every word. That verb says the sentence
  itself, at once.
- Nothing else: the box, its words, the saves and the drops are untouched (items A and C).

### Issue 2114: a wire or a line begun is given up when the way up leaves the block

Cause: `go_back()` ends in `unselect_all(1)`, which keeps `ui_state` when nothing is selected,
so `STARTWIRE` / `STARTLINE` and the start point of the sheet below stayed.

- `go_back()`: reads before its question whether a wire or a line is begun (`had_draw`; the
  save of a `Yes` unselects, and an unselect with something selected takes the bit off
  without a teardown), and right before its `unselect_all(1)`, when the level really goes,
  calls `abort_wire_line_command()`; `door_gave_up_say(gave_draw, "it was begun on the sheet
  below")` at the end. Only with `confirm`.
- `door_gave_up_say()`: kinds 5 (`Wire`) and 6 (`Line`).

### Issue 2115: the wire command and the line command give each other up

Cause: the arms of `w` and of Shift-L call the gates against a shape, a placement and a
paste, and none against each other.

- `leave_other_draw_for(what, line)` (new, `src/callback.c`): when a draw of the OTHER kind is
  begun (`STARTLINE` at a wire arm, `STARTWIRE` at a line arm), `abort_wire_line_command()` and
  one held status line `<what>: in-progress line abandoned` / `... wire abandoned`. Called
  beside `leave_shape_draw_for()` at the arms listed above.

### Issue 2116: the way up's box answered after another tab came in front

Cause: `go_back()` went on with `xctx` as it was after the box; a tab made meanwhile is
another context, at its top sheet, and `xctx->currsch--` went below 0.

- `go_back()`: `own_n = xctx->window_number` before the box; after it, when the number of the
  current window is another one: `go_back_other_tab_say()` if the answer was Yes or No, and
  return. Nothing is saved, dropped or left.

## The rows and how each was seen red

"Before" is the unrepaired code: the binary and the Tcl of `/home/analog/g11o/src` under this
copy's suites (`XSCHEM=/home/analog/g11o/src/xschem tests/headless/run_suites.sh ...`, wrapped in
`/home/analog/gbs15/R11/E/rs.sh before <arm> <suite>`); the lists of red rows are
`/home/analog/gbs15/R11/E/logs/red_<suite>.<arm>.txt`.

- **`test_move_given_up_at_quit_and_way_up_2113`**: Before 96 red of 180 without a display and 110
  red of 198 with the session log on. Red there: in every case of Q, B, U and C the rows that
  read the sheet after the door (`.2`), the file on disk (`.3`: at File > Quit Xschem, `Yes`,
  the fixture's file held R1 at `240 30` and 8 wire lines where the sheet as drawn has `200 0`
  and 4; at the way up the block's file held `140 30` and 7 where it has `100 0` and 3), the
  sentence (`.4`, `.5`, `.3` of U), the user's next action and the walk of `u` and `U`
  (after a Cancel the first `u` took the move back: a step was left); Q-clean and U-clean
  (a box came with nothing edited before the move); Q-copy, U-copy, U-sel; X1, X2; L1 to L4
  (the log gained `xschem select_at ...` and `xschem move_objects 40 30 kissing`; L3: on
  Before the lines given again did not even leave the session's sheet). Green on both builds, as they should be: the
  legs "one box" of the cases with an edit, rows K1 to K4 (what is kept), and the two cases
  `C-*-fluid0-quit-Yes` (a plain move at Quit's `Yes` was already given up by the save of
  issue 2028).
- **`test_wire_or_line_begun_given_up_at_way_up_2114`**: Before 23 red of 36 (24 of 38 with the
  session log on: G2): W-1 to W-3, the
  `-1`, `-3`, `-4` rows of `W-yes`, `W-no`, the same for L, E1, E2, S1, P1, P2 (on Before the
  next click on the bench stored a wire from the block's point: 4 wires where the bench has
  3). Green on both: the files (`-2`), rows K (kept) and G1 (the log held no line of a wire
  on either build: that row holds the log, it does not discriminate).
- **`test_wire_and_line_give_each_other_up_2115`**: Before 20 red of 34 (of 36 with the session
  log on): A1 to A3, B1 to B3, C1
  to C3, D1 to D3, M1 to M6, R1, P1 (both bits up: `{{4 0} 1 1}`). Green on both: the
  Escapes (A4, A5 ...), R2, rows K and G1, G2 (the lines given again left the session's
  sheet on either build: they hold the log, they do not discriminate).
- **`test_way_up_answered_after_another_tab_2116`** (display): each row alone
  (`E2116_ONLY=<row>`) on Before: T-cancel and T-back pass; T-no, T-yes, T-key and T-real end
  xschem, `NORESULT (exit 134)`; through `gated_xschem.sh` the last words are `free(): invalid
  pointer` (`logs/t2116yes_before.out`, `logs/t2116no_before.out`).
- **The turned rows of the two older suites**, run on Before from this copy:
  `test_drag_abort_backup_1716`: O11, V1, V2 red without a display; with one also K1, K2, K3,
  K7, K8, K9, K10, and K18 with the session log on (K4, K5 and one band go red there too: on
  Before K3's `Yes` still saves the dragged shapes and the new K3 does not put the file back;
  an effect of running the new suite on the old code, not a row of the new code).
  `test_u_gives_up_a_line_or_a_shape_2045`: X9, X10, J-disk-5, J-disk-6, J-memory-5,
  J-memory-6 red.
- **A break built once:** `had_draw` read at the teardown instead of before the question
  (the first cut): P1 and P2 of the suite of issue 2114 red (the wire command stayed on and
  the next click on the bench began a wire; no sentence); with the `confirm` test dropped
  K-script red too (`logs/sab_had_draw.out`). Restored and rebuilt.

## What was run

Every start behind `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one
process tree at a time, on a private Xvfb (`env -u DISPLAY AUDIT_DISPLAY=private`,
1920x1080, openbox). Verdicts are `run_suites.sh`'s (`RESULT: ALL PASS (n checks)`).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_move_given_up_at_quit_and_way_up_2113` (new) | 180 | 194 | 198 |
| `test_wire_or_line_begun_given_up_at_way_up_2114` (new) | 36 | 36 | 38 |
| `test_wire_and_line_give_each_other_up_2115` (new) | 34 | 34 | 36 |
| `test_way_up_answered_after_another_tab_2116` (new, display) | 2 (skips) | 28 | 28 |
| `test_drag_abort_backup_1716` (rows turned) | 74 | 112 | 113 |
| `test_u_gives_up_a_line_or_a_shape_2045` (rows turned) | 166 | 166 | 185 |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | 844 | 844 |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` | not registered | 80 | 91 |

The `skip:` lines of the new suites: without a display `B rows` (the close button) of 2113
and `T rows` of 2116; with `--nolog` `L rows` of 2113 and `G rows` of 2114 and of 2115. Every
group ran on the arm it names (the table).

The family, each ALL PASS on the arms it is registered for (`logs/fam_*.txt`):
without a display `test_in_hand_costs_one_step_2049` (38), `test_in_hand_given_up_when_sheet_replaced_1996`
(17), `test_given_up_leaves_no_step_1977` (152), `test_u_steps_a_wire_run_2007` (144),
`test_paste_in_hand_writes_nothing_2005` (97), `test_shape_draw_gate` (422),
`test_placement_wire_gate` (189), `test_fluid_capture_1817`, `test_quit_asks_again_1998` (11),
`test_doors_ask_before_sheet_goes_1994` (3), `test_descend_form_marks_refused_file_2037` (21),
`test_click_leaves_nothing_1976` (63), `test_text_placed_alone_2006` (39),
`test_undo_kept_across_a_look_2008` (137); on the display `2049` (38), `1996` (35), `1977` (181),
`2007` (144), `2005` (100), `test_key_mark_own_window_2078` (31), `test_fluid_capture_1817`,
`1998` (34), `1994` (94), `test_status_label_follows_tab_2079` (12), `test_cmdmode_descend_0201`
(130), `2037` (29), `test_close_button_quits_1997` (15), `test_close_button_tab_asks_2050` (12),
`test_close_other_window_1720` (137), `1976` (63), `2006` (42), `2008` (144).
`test_shape_draw_gate` and `test_placement_wire_gate` are registered without a display only
and were not started with one.

The suites came from a grep of `tests/` for `end_live_drag`, `hierarchy_ask`, `quit_ask_all`,
`given up, as Escape`, `in-progress`, the gates' names and `another tab came in front`, not
from the family's name alone. Two unregistered suites that read the gates' sentences pass on
both builds (`test_statusmsg_hold_0248`, `test_wire_complete_with_selection`).

The fences, as the last step, after the last edit: `test_issue_stamp` (102),
`test_home_isolation` (123), `test_startup_quiz` (577 without a display, 662 with),
`test_ase_saved_results_1705` (79, 92), `test_registered_banner_1626` (10),
`test_ase_simchoice_1395` (31, 31), `test_no_untitled_litter` (21, 21),
`test_fluid_capture_1817`; `tclsh /home/analog/gbs15/R11/check_lists.tcl` (both lists end at
`test_no_untitled_litter`, no entry twice, the bank complete); `tclsh
tests/headless/issue_stamp.tcl` -> `ISSUE-STAMP: ok (0 problems)`. `test_startup_quiz` was red
once (row A9: my first question was 243 characters long, the budget is 240) and is green
since.

The build: `make -C src`, serial; the warnings are the six the base build has
(`/home/analog/gbs15/R11/g11o_make.log`).

**In the user's form** (the start line on a scratch copy of the workarea, a copy of the
user's settings, the Tip of the day on; `/home/analog/gbs15/R11/E/start.sh`, `sc/e1.tcl`,
`logs/a_*.txt` this copy, `logs/b_*.txt` the code before):

| card, door | screen | Before | now |
|---|---|---|---|
| 2113: a wire drawn, `x1` clicked, `m`, the pointer moved by 40,30, the close button, `Yes` | 1366x768 | the file holds `x1` at `490 -430` and 24 wire lines | `450 -460` and 12 wire lines (the file was written: the wire drawn first is in it) |
| 2113: the same, `Cancel` | 1366x768 | (the card) | `x1` back, still selected, the `*` stays; `Move given up, as Escape does` in the status line (220 px of 874) and once in the Command window; `u`, `u`, `U`: the wire, nothing, the wire |
| 2113: File > `Quit Xschem`, `Cancel` | 1920x1080 | | the same |
| 2113: no edit first, the close button | 1920x1080 | a box | no box, xschem ends, the file as saved |
| 2113: in the block (`e`, `OK`, Edit > `Make Editable`), a wire drawn, a label clicked, `m`, Ctrl-e, `Yes` | 1920x1080 | up; nothing said | up; the sentence on the bench; the block's file is the one a save of the sheet as drawn writes |
| 2114: in the block `w` and a click, Ctrl-e, a click on the bench | 1920x1080 | the wire still in hand; the click stored a wire on the bench (its `*`) | nothing in hand; `Wire given up, as Escape does: it was begun on the sheet below` (451 px of 874); the click stores nothing |
| 2115: Shift-L, a click, `w`, two clicks, Escape | 1920x1080 | both in hand after the clicks | `Wire: in-progress line abandoned`; one piece of wire, only the wire in hand; one Escape |
| 2115: `w`, a click, Shift-L, two clicks, Escape, Escape | 1366x768 | | `Line: in-progress wire abandoned`; only the line in hand |

Every box of these runs is the product's own (`Ask Save`, `Descend into x1`), pressed by its
button. No form or box of this item is new, so no window was measured for its buttons.

## What changed that nobody asked for

Measured against the code before; each a thing a designer could notice.

1. **A copy under way is given up at the three doors too** (confirm card E-C1).
2. **A move with the pointer not yet moved, and a plain move (fluid editing off), is given
   up before the box.** Before, such a move stayed in hand through the box: a Cancel left the
   block on the pointer, the `Yes` gave it up at its save (issue 2028). Now nothing hangs on
   the pointer after a Cancel. It is the card's rule ("give the move up before the box").
3. **Ctrl-q or the close button in mid-drag with nothing edited ends xschem with no box**,
   and Ctrl-e goes up with none (the card: "the box then asks only about edits made before
   the move"; the issue's first lines of "What it does now" say it).
4. **With the button still held at the key**, the release that follows finds no move and
   does nothing (the `hold` cases). What a held motion between the key and the release does
   was not measured on either build.
5. **The wire or line command goes off** when the way up gives the wire or the line up
   (confirm card E-C3).
6. **`xschem go_back` given by a script with its default argument** (the walks of
   `src/xschem.tcl`, the viewer's cross-probe) is the asking form and gives a move, a wire
   or a line up with the sentence; `xschem go_back 0` and `2` do not.
7. **The typed `xschem wire`, `xschem line`, `xschem snap_wire`** give the other kind's draw
   up too (they are the menu's commands).

## Neighbouring states tried

- **A second tab** (probe `p/p2.tcl`, display): the move in the first tab, Quit, Cancel: one
  box, the sheet as drawn, the sentence once; the second tab untouched.
- **A move left under way in the OTHER tab** (edited), Quit pressed in the first, Cancel at
  that tab's box: its block is back where it was before its box (Before: put down).
- **The close button with another tab open** (`p/p4.tcl`): `Save changes before closing?`, the
  move is put down, on both builds (card E-O1).
- **The door pressed twice** (Cancel, then again): rows X2 (Quit) and probe `p/p2.tcl` S3
  (the way up: Cancel, then Yes saves the sheet as drawn).
- **The autosave off** (row X1): no file comes or goes beside the cells.
- **Both undo kinds, fluid editing on and off** (rows C).
- **Other things selected** (rows U-sel, P1 of 2114, P1 of 2115).
- **A block one level down with the bench above**: every U row. With the bench EDITED above
  and the way up from the block: not driven with a move in hand (the bench's autosave file
  is read by the way up as before; nothing of this item touches that).
- **Something else in hand at the doors**: a symbol (K2), a cut block (K3, K4), a copy
  (Q-copy, U-copy), a held drag (the `hold` cases). A text and a pin being placed, and a
  paste of a copy at Quit, were not driven: they ride the move's bit as the symbol does and
  the give-up leaves them (`door_gives_up_in_hand()` with `all == 0`).
- **Not met by this item**: an ASE-L session window, a campaign or a run under way (their
  boxes come before `quit_ask_all`), a read-only sheet (no move starts there), no display
  (the three suites run without one).

## Gaps I know of

- **The context menu's `Insert wire` / `Insert line`, the fallback key `l` and Shift-W** carry
  the call of issue 2115 and were not driven.
- **The fallback `end_live_fluid_drag()` after a give-up that gave nothing up** has no row of
  its own (a move's bit with nothing selected at the way up or at Quit).
- **The way up's `Yes` whose save does not happen, with a move given up**: the sentence is
  said before `Not going up: ...`; by the code, not driven.
- **The session log's lines are given again by the suite** (`uplevel` of each `xschem ...`
  line on the bench as saved: rows L3, L4 of 2113, G2 of 2114, G1, G2 of 2115), not through
  Tools > `Replay action log...` in a fresh xschem. A wire begun by a TYPED `xschem wire gui`
  is in the log; given again, the command waits where the session had the wire given up
  (the sheet, the level and the files are the same); not driven.
- **A tab with a move under way and no unsaved edit at a Quit pressed in another tab** was
  not driven (nothing changed there).
- **The emergency-save folders** `/tmp/xschem_emergencysave_tb_*`: six crashing runs on
  Before (the rows of issue 2116) may have left some; they cannot be told from other
  sessions' beyond doubt and are not removed.
- The user's-form runs press the product's boxes by their buttons; the box's corner was not
  pressed there (it answers as Cancel: `ask_save` returns the empty answer it starts with).

## Findings

### F1 (LOW, older, not this item's): the first live step of a move is missed at the pointer place where the last move was given up

A device clicked, `m`, the pointer at P, Escape; the device clicked again, `m`, the pointer
moved straight to P: the device does not follow (the move is under way) until the pointer
moves on to another grid point. Measured on Before (`/home/analog/gbs15/R11/E/p/p3.tcl`,
`logs/p3_before.out`: R1 stays at `200 0` at the second move's first place `240 30`, and is
at `250 30` after one more step). Cause: the no-motion test at the head of the live step in
`move_objects()` compares with the last step's point (`x2`, `y2`), which neither a give-up
nor the next start resets. It made five rows of my suite vacuous on its first run (the
`.0` legs caught it); the gestures now move the pointer in two steps, and
`doc/claude/TEST_LESSONS.md` has the entry. Cure, if wanted: reset `x2`, `y2` at the move's
start; one line, not built (not on this item's path).

### F2 (MEDIUM, older, card E-O2): a block that was cut and taken up again is in no file after Quit's `Yes`

Unchanged by this item and pinned as it is by row K4. The user's to decide.

## Decisions that are the user's

After the last pass the cards are in the next section: the open card E-O2 (a cut block
still on the pointer at Quit: issue 2028, Open 6), the open defect cards E-X1 (Escape with
a move under way and a polygon begun) and E-X2 (a command that only rests is called
`in-progress`), the delegated cards E-D1 to E-D5 (the first cut's open cards E-O1, E-O3,
E-O4 and E-O5 and its finding F1, built by the driver's rulings), and the confirm cards
E-C1 to E-C6 (E-C6 was the open card E-O6: the tab menu's `Close tab` and File > `Close
schematic`, built by ruling C6).

## Cards

The state after the last pass (rulings C1 to C8). Every card works on a scratch workarea made anew and carries
`--norecent`, which keeps the copy out of File > `Open recent`. Nothing is written into the
tree; no card netlists or simulates. Each look card was typed off screen as written, at
1366x768, with a copy of the user's settings (`/home/analog/gbs15/R11/E/sc/e1.tcl`,
`start.sh`; the log is named with each card).

**S0, the start of every card.** In a second terminal `cd` to the root of the tree, then
these three lines:
`rm -rf ~/r11try_e && mkdir -p ~/r11try_e && cp -r sky130A ~/r11try_e/`
`ln -s "$PWD/src" ~/r11try_e/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_e/xschem_libs_newsym`
`cd ~/r11try_e && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
If the Tip of the day comes up, press its `Close`. The bench, its block and their library
are the copy's (18 MB). For a card's next start give the three lines again (the first makes
the copy anew). When done: `rm -rf ~/r11try_e`.

### Look cards (what is built)

**Look E-1 (issue 2113, the close button).** S0. 1. With the pointer over the schematic
press `w`, click at an empty place in the lower left of the sheet, click a little to the
right of it, press Escape: a wire is drawn and the title gets its `*`. 2. Click the block
`x1`. 3. Press `m` and move the pointer a little; do not click: the block follows. 4. Press
the window's close button. Expect: the block is back at its place; the box `Ask Save` reads
`Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes before quitting?`; the
status line under it reads `Move given up, as Escape does`. 5. `Cancel`: nothing hangs on
the pointer, `x1` is still selected, the title keeps its `*`; `u` (the pointer over the
schematic) takes the wire of step 1 back and nothing else (`logs/c_E1_close_cancel.txt`).
Or, in the copy, `Yes`: xschem ends; the copy's file holds `x1` at `450 -460` and the wire
of step 1 (`logs/c_E1_close_yes.txt`). Without step 1 no box comes and xschem ends.

**Look E-2 (issue 2113, the way up).** S0. 1. Click `x1`, press `e`, `OK` in `Descend into
x1`; the block opens read-only: Edit > `Make Editable`. 2. Draw a wire at an empty place as
in E-1. 3. Click a device or a label of the block, press `m`, move the pointer a little.
4. Press Ctrl-e. Expect: what you picked up is back at its place and the box reads
`Schematic "bandgap" has unsaved changes.` / `Save changes to this cell before returning to
the upper level?`. 5. `No`: the bench is shown, the status line reads `Move given up, as
Escape does`, and the copy's block file is as it was (`logs/c_E2_up_no.txt`).

**Look E-3 (issue 2114, a wire).** S0. 1. Go down as in E-2, step 1. 2. Press `w` and click
once at an empty place: a wire hangs on the pointer. 3. Press Ctrl-e. Expect: no box; the
bench is shown; the status line reads `Wire given up, as Escape does: it was begun on the
sheet below`. 4. Click at an empty place of the bench: nothing is drawn, the title has no
`*` (`logs/c_E3_wire.txt`).

**Look E-4 (issue 2115).** S0. 1. Press Shift-L and click once at an empty place: a line
hangs on the pointer. 2. Press `w`. Expect: the line is gone and the status line reads
`Wire: in-progress line abandoned`. 3. Click twice at empty places: a piece of wire is
drawn; no line hangs. 4. Escape (`logs/c_E4_line_w.txt`).

Issue 2116 has no look: no hand gets there (the box holds the pointer and the keyboard).

### Delegated cards (the user handed the driver their decisions for the night; built by the driver's rulings; each with the other options and how to undo)

**E-D1 (was open card E-O3; ruling R1), `give-up`: Ctrl-w, and the close button when another
tab is open, give a move or a copy up before their box**, as Quit and the way up do.
Look: S0; steps 1 to 3 of E-1; then Ctrl-w. Expect: the block is back; the box reads
`Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes before closing?`; the
status line reads `Move given up, as Escape does`; `Cancel` (`logs/c_E6_ctrlw_cancel.txt`).
The other option: `keep` (the block is put down where the pointer is, then the box asks; a
`Yes` saves it there: the rule of issue 1716).
To undo: in `hierarchy_ask` (`src/xschem.tcl`) put the test back
(`if {$action eq {quit}} { catch {xschem give_up_under_way door} }`) and take the line
`catch {xschem give_up_under_way door}` out of `close_without_a_word` and of
`main_window_close`; rows W1 to W5 of the suite of issue 2113 and K4 to K6 of
`test_drag_abort_backup_1716` turn back.

**E-D2 (ruling R1, the family; ruling C4), `give-up`: every door whose `save file?` has a
`Yes` that saves gives a move or a copy up before it.** The doors it turns, all of them:
Ctrl-o and File > `Open` in place; a typed `xschem load` with no name; Ctrl-n and File >
`Clear Schematic`; File > `Clear Symbol`; a typed or scripted `xschem clear`; the way down
into an embedded symbol by `i`, by Edit > `Push symbol` and by a script (`xschem
descend_symbol`). A drag with Button-1 still held is given up there too (as at Quit, the
close button, Ctrl-w and the way up): it was put down as its release would. A Cancel there
no longer leaves a plain move in hand. A move given up leaves nothing to ask about, so with
no other edit the door goes on with no box; that holds for a script's unforced `xschem
clear` and `xschem descend_symbol` too (they stopped at a question about the block that was
put down).
Look: S0; steps 1 to 3 of E-1; then File > `Clear Schematic`. Expect: the block is back;
the box `Ask Save` reads `save file?`; the status line reads `Move given up, as Escape
does`. `Cancel`: the sheet is still there with the wire of step 1 and its `*`, nothing
hangs on the pointer; `u` (the pointer over the schematic) takes the wire of step 1 back
and nothing else (`logs/c_E9_clear_cancel.txt`).
The other option: `keep` (a live drag is put down and asked about; a plain move stays in
hand through the box).
To undo: `ask_new_file()`, `clear_schematic()` (`src/actions.c`) and the embedded arm of
`descend_symbol()` (`src/save.c`) call `end_live_fluid_drag()` again where they call
`door_before_box()` and `door_before_box_say()`; rows V3, V4, V4b, V7, K12 and K13 of
`test_drag_abort_backup_1716` and R-wire-Ctrl-n, R-line-Ctrl-n of the suite of issue 2113
turn back.

**E-D3 (was open card E-O4; ruling R3), `give-up`: a rectangle, a polygon or an arc begun in
a block is given up by the way up.** Look: S0; go down as in E-2, step 1; press `r` and
click once at an empty place: a rectangle hangs on the pointer; Ctrl-e. Expect: no box, the
bench, `Rectangle given up, as Escape does: it was begun on the sheet below`; a click on the
bench draws nothing (`logs/c_E7_rect.txt`). The other option: `leave` (the shape stays in
hand on the bench, its first corner a point of the block).
A polygon (ruling C2): the points clicked are lost at the way up, where Escape would have
closed and stored the polygon; so its sentence does not name Escape: `Polygon given up: it
was begun on the sheet below`, and with a move `Move and polygon given up`. The other
option for a polygon (delegated, not built): close and store it as Escape does, then ask
about the block.
To undo: in `go_back()` read `had_draw` for a wire and a line only (the three shape bits
go out of that expression); rows H of the suite of issue 2114 turn back.

**E-D4 (was open card E-O5; ruling R4), `name-it`: every gate names what went.** Look: S0;
press Shift-L and click once: a line hangs; press `r`. Expect: the line is gone and the
status line reads `Rectangle: in-progress line abandoned` (it read `... wire abandoned`)
(`logs/c_E8_line_r.txt`). The other option: `leave`.
To undo: `wire_line_is_line()` (`src/scheduler.c`) answers 0; rows N1, N3, N4, N6 and N7 of
the suite of issue 2115 turn back. Its limit, as the closing reader measured it: with a
line or wire command that only rests (a line drawn, one Escape pressed, nothing begun)
EVERY gate (Rectangle, Polygon, Insert symbol, the Descend pick) says `...: in-progress
line abandoned` (or `wire`), though nothing was in progress (issue 0389, open; defect card
E-X2 below).

**E-D5 (the receipt's F1; ruling R5), cured: a move's first step at the place where the last
move was given up.** No look: a hand cannot place one motion event on one grid point (rows
F1 to F3 do). The other option: file it and leave it.
To undo: the line `xctx->x2 = xctx->x1; xctx->y2 = xctx->y1;` goes out of
`move_objects()` and of `copy_objects()` (`src/move.c`); rows F1 to F3 turn back.

### Defect cards (open; found, not built)

**E-X1 (older; found by the closing reader). Escape on the canvas with a move under way and
a polygon begun** (a block on the pointer by `m`, then Shift-P and three clicks, then
Escape): the polygon is closed and stored and the block is PUT DOWN where the pointer is,
not given up; one level down the block is back but the undo list keeps a step with the
sheet in mid-move. The same on the code before the round. The doors of this item no longer
go that way (ruling C1: they drop the polygon first); Escape itself is not changed.
Answers. `cure`: Escape gives the move up first, then closes the polygon. `leave`.
Recommended: `cure`.

**E-X2 (older, issue 0389; ruling C5). A wire or line command that only rests is called
`in-progress` by every gate**: a line drawn, one Escape pressed (nothing begun, the command
still on), then `r`: `Rectangle: in-progress line abandoned`; the same at the Polygon gate,
at Insert symbol and at the Descend pick. Nothing was in progress.
Answers. `quiet`: no sentence when nothing is begun. `leave`.
Recommended: `quiet`.

### Open cards (the user's)

**E-O2 (issue 2028, Open 6; ruling R2 was built and taken out again). A block that was cut
and taken up again, still on the pointer at Quit.** The user answered this question for a
save on the page of 9 December (card `cut-block-in-hand-at-a-save-is-saved-as-cut-and-the-sentence-says-how-to-place-it-again`:
`yes`, saved as cut; not taken: `put-back`). The `Yes` of Quit, of the close and of the way
up is that save, so nothing is changed. What is different at Quit: xschem ends, and the
sentence that names the way back is in a window that is gone.
Steps (S0: the copy; the outcome is in the copy's file only). 1. Draw a wire as in E-1.
2. Click the block `x1`. 3. Edit > `Cut`, then Edit > `Paste`: the block hangs on the
pointer. 4. File > `Quit Xschem`.
Today (`logs/c_E5_cut_cancel.txt`, `logs/c_E5_cut_yes.txt`, and rows K3, K4 of the suite): the box asks about the unsaved changes. `Cancel`: the block still hangs
on the pointer. `Yes`: xschem ends; the copy's file holds the wire of step 1 and NO line of
`x1` (the Command window said `Paste given up, as Escape does: the file is saved without it;
paste or merge it again to place it` before it closed).
Where the block is after Quit's `Yes` (by reading, not driven): in no cell file, but still
in the clipboard file (`.clipboard.sch` in the user's configuration folder holds it while
the block hangs, and nothing in `src/` removes that file at exit), so Edit > `Paste` in the
next session brings it back.
Answers. `leave`: as it is (the user's answer for a save holds at Quit too). `put-down`:
at Quit, the close button, Ctrl-w and the way up the block is put back where it was cut
from before the box, by taking the cut back, where it is sure that the cut is the last
step (built and measured in this pass, then taken out; kept as
`doc/claude/left_1915_batch/receipts/R11-E-kept-cut-back.patch`). `ask`: with a pasted block
in hand the door's box carries one more line (`A pasted block is still on the pointer and
will not be in the file`).
Recommended: `put-down` for the doors that end the session or leave the sheet; the user's
answer for a save stays.

### Confirm cards (a choice made to build at all)

**E-C1. A copy under way is given up at these doors too.** The card says "a move"; the
function of issue 2028 gives up a move or a copy, and a copy puts nothing on the sheet.

**E-C2. Where the sentence is said.** At the way up when the door's work is done, so that it
stands on the sheet above. At Quit, the close button, Ctrl-w, an open, a clear and the way
down into an embedded symbol when the move is given up, before the box. The words are issue
2028's with no second half: `Move given up, as Escape does`. "Before the box at every door"
holds with a polygon also begun since the last pass (ruling C1, built as the cure, not by
its stop rule): the polygon is dropped first and the sentence is `Move and polygon given
up`.

**E-C3. The wire (and the shape) is given up AFTER the question of the way up, the move
BEFORE it.** A Cancel makes no way up: the wire stays in hand there, as before. With a move
also under way both go before the box (`Move and wire given up, as Escape does`), at the way
up and since the last pass at Quit, the close button, Ctrl-w, an open and a clear too
(ruling C3). With the give-up the wire or line command goes off, as it does where another
sheet takes the window: whether the wire command stays on after a give-up is issue 1996's
open item 1, and what the user rules there holds for the way up too. The words: `Wire given
up, as Escape does: it was begun on the sheet below`; a circle begun is called an arc.

**E-C4. The guard of issue 2116 also stands at `No`** (the card names `Yes`): on the code
before, a `No` given after another tab came in front ended xschem too.

**E-C5. The words of the pair's gate**: `Wire: in-progress line abandoned`, `Line: in-progress
wire abandoned` (the form of the other gates, status line only).

**E-C6 (was open card E-O6; ruling C6, delegated), `give-up`: the tab menu's `Close tab` and
File > `Close schematic` give a move or a copy up before their box**, as Ctrl-w does in the
same tab. Their box is still the engine's (`<cell>: UNSAVED data: want to exit?`, `OK` and
`Cancel`; it cannot save). With a move under way and nothing else edited no box comes and
the tab closes as it does with no move under way; with an edit before, `Cancel` leaves the
block back at its place and `u` takes that edit only. Built at the hand's two doors only (a
line in the close entry of `tab_ctx_cmd`, `src/xschem.tcl`, and in the row `file.close` of
`src/actions.csv`): `xschem exit` typed or run by a script and the `xschem exit closewindow`
calls keep the rule of issue 1716 (row T7). No look: rows T1 to T6 of the suite of issue
2113 drive the two entries with a display, and row K11 of `test_drag_abort_backup_1716`.
The other option: `as-1716` (the block is put down where the pointer is; the box comes also
when nothing else was edited; its `Cancel` leaves the block put down with one more undo
step).
To undo: the line `catch {xschem give_up_under_way door}` goes out of both places; rows T1
to T6 and K11 turn back.
Searched before building (point 76): the Open lists of issues 2050, 2077 and 2032 and
`owed.sh show`. Issue 2050, Open 1 (with `rule 2050` in the user's queue) and issue 1997,
Open 2 are about WHICH BOX these two entries ask with (the option `all` was not chosen; the
card of this round `file-close-schematic-and-the-tab-menus-close-ask-differently-from-ctrl-w-in-a-blocks-tab`
answered `same` for two states in a block's tab, another item's); none is about a move in
hand at them, and the box is not changed here.

## What the driver must decide

After the last pass (rulings C1 to C8; the section `## Last pass` has the detail):

- **C1 is built as the cure, not by its stop rule**, in `door_gives_up_in_hand()`: so the
  doors of issue 2028 (a netlist, a save, Check and Save, the hierarchy list and print)
  drop a shape begun with the move first too. There the shape goes with no word of its
  own, as a rectangle went before (row P8).
- **Row K11 of `test_drag_abort_backup_1716`** turned with C6 (File > `Close schematic` in
  an `m` move: with an edit made before, the engine's box, the move given up).
- **Items 2 and 3 below are settled** by C6 (card E-C6) and C4 (card E-D2 has its doors,
  its look and its log).
- **The join with the item that makes these two entries ask as Ctrl-w does** (`same`): both
  items write in the close entry of `tab_ctx_cmd` and in the row `file.close` of
  `src/actions.csv`; see `## Join`.

After repair pass 1:

1. **Ruling R2 is NOT in the tree** (built, measured, taken out): the user answered the
   question themselves for a save (issue 2028, Open 6, card
   `cut-block-in-hand-at-a-save-is-saved-as-cut-and-the-sentence-says-how-to-place-it-again`:
   `yes`; not taken: `put-back`). Open card E-O2; the patch is
   `doc/claude/left_1915_batch/receipts/R11-E-kept-cut-back.patch`.
2. **Ruling R1 named the tab menu's `Close tab`; it is `xschem exit`** (a box that cannot
   save), so it keeps the old rule: open card E-O6, one line if wanted. Another item of this
   round changes how these two ask (`same` as Ctrl-w): the join section says what follows.
3. **Card E-D2** (R1's family clause): File > `Open` in place, File > `Clear Schematic` and
   the way down into an embedded symbol give a move up before `save file?`; a Cancel there
   no longer leaves a plain move in hand. Built as ruled; the user has not seen this one.
4. **Row J4 of `test_yes_on_never_saved_sheet_opens_save_as_2032`** (another item's suite)
   turned with R1: the close's sentence is now `Move given up, as Escape does`.
5. **R9 is done in part**: Quit with the ASE-L window or the Waveform Viewer in front, and
   with a run under way, was not driven.
6. **An older defect met and cured by R5's sibling line**: after a copy was given up, the
   same copy again with the pointer straight to the same place and a click put the copy
   down ON the device it was copied from (row F3 on Before).

## Join

The state after the last pass, for items C (the words of Quit's box, the guard under a
Quit's form) and A, part 2 (a sentence at a tab's next way up, in `go_back()`), who build
after this item, and for the item that makes File > `Close schematic` and the tab menu's
`Close tab` ask as Ctrl-w does.

**Shared C function: `go_back()` (`src/actions.c`).** Every line of mine, in order:

1. four declarations at the top: `int gave_up = 0;`, `int had_draw = 0;`, `int with_move =
   0;`, `int gave_draw = 0;`
2. first thing inside `if(xctx->currsch>0)`, where the one line `if(confirm)
   end_live_fluid_drag();` stood: the block
   `if(confirm) { had_draw = <wire 5, line 6, rectangle 7, polygon 8, arc 9, read from
   ui_state>; gave_up = door_before_box("Go up", &with_move); if(with_move) had_draw = 0; }`
   (since the last pass the teardown of the drawing that went with the move is inside
   `door_before_box()`, which every door calls). `had_draw` is read BEFORE the give-up.
3. inside `if(xctx->modified) { if(confirm) {`: `int own_n = xctx->window_number;` beside
   `char as[...]`; right after `tcleval(as);` the guard `if(xctx->window_number != own_n) {
   if(strcmp(tclresult(), "")) go_back_other_tab_say(); return; }`; the Cancel arm is a
   block that says `door_before_box_say(gave_up, with_move);` before its `return`
4. in `if(save_ok==0) {`: `door_before_box_say(gave_up, with_move);` before the `Not going
   up` line
5. right before `unselect_all(1);`: `if(had_draw) { <abort_wire_line_command() or
   abort_shape_draw()>; gave_draw = had_draw; }`
6. after the `log_action("xschem go_back ...")` lines at the end:
   `door_before_box_say(gave_up, with_move); door_gave_up_say(gave_draw, "it was begun on
   the sheet below");`

What a merged `go_back()` must keep (the reader's list, still true): the block of point 2
stays BEFORE `if(xctx->modified)`; the guard stays the first thing after `tcleval(as)`, and
nothing may evaluate Tcl between the box and the last read of `tclresult()` (the guard and
the `yes` test both read it); a sentence of item A's is said after the guard's return,
never before it. A sentence of A's part 2 at the end of the way up comes BEFORE my two
calls of point 6 if it is to stand in the Command window only, AFTER them if it is to be
what stands in the status line (a held line replaces a held line); the join decides and
adds a row with both said.

**Shared procs (`src/xschem.tcl`).** Three lines of mine, each `catch {xschem
give_up_under_way door}`:

- `hierarchy_ask`: right before its `xschem end_live_drag`, for every word it is called
  with (`quit`, `close`, `open`, `clear`). It runs BEFORE any box. Item C changes the words
  of the box and what is under a Quit's form: neither touches this line.
- `close_without_a_word` (Ctrl-w's first step): right before its `catch {xschem
  end_live_drag}`. If item C refuses Ctrl-w while a Quit's form is up, its refusal belongs
  BEFORE this line (in `close_schematic_window`, before `close_without_a_word` is called):
  a Ctrl-w that is refused must not give a move up.
- `main_window_close`: right before its `xschem end_live_drag`, in the arm that closes
  only a tab.

Since the last pass (ruling C6) two more places hold that line, each right before `xschem
exit`: the close entry of `tab_ctx_cmd` (after its `xschem new_schematic switch $win_path`,
so that it acts on the tab that is closed) and the command of the row `file.close` of
`src/actions.csv` (`catch {xschem give_up_under_way door}; xschem exit`; the row has `nolog`
set, so the menu writes no line of its own into the session log). The item that makes
these two entries ask as Ctrl-w does in a block's tab (`same`) writes in the same two
places: if its road then passes `close_schematic_window` or `hierarchy_ask`, my line there
is redundant and can go (the give-up comes with that road); if it keeps `xschem exit`, my
line stays in front of it. Rows T1 to T6 of the suite of issue 2113 and K11 of
`test_drag_abort_backup_1716` say which. The `exit` arm of the dispatcher still calls
`end_live_fluid_drag()` (a typed `xschem exit`: row T7).

**Item A's `door_stop_log()` in `go_back()`** (the live line `xschem go_back` left in the
session log when the way up is not made; older; not touched here): the call belongs in the
three branches that `return` with the level kept, each after my `door_before_box_say()` of
that branch where there is one: the Cancel arm of the question (`else if(!strcmp(tclresult(),
"")) { ... return; }`), the arm `if(save_ok==0)` of a `Yes` whose save did not happen
(before its `Not going up` line is held), and the guard of issue 2116 (`if(xctx->window_number
!= own_n)`), which must still be the first thing after `tcleval(as)`.

**The doors and what stands before their box now:**

| door | road | before the box |
|---|---|---|
| File > `Quit Xschem`, Ctrl-q; the close button when it ends xschem | `quit_xschem` -> `quit_ask_all` -> `hierarchy_ask quit` | `xschem give_up_under_way door` (`door_before_box()`; says `Move given up, as Escape does` at once), then `xschem end_live_drag` |
| Ctrl-w | `close_schematic_window` -> `close_without_a_word`, then `hierarchy_close` -> `hierarchy_ask close` | the same, first in `close_without_a_word` |
| the close button with another tab open | `main_window_close` -> `close_schematic_window` | the same, first in `main_window_close` |
| the way up (Ctrl-e, BackSpace, Edit > `Pop`, the toolbar, the context menu) | `go_back(1)` | `door_before_box("Go up", &with_move)`; the sentence at each way out |
| File > `Open` in place, File > `Clear Schematic` | `ask_new_file()`, `clear_schematic(1)` | `door_before_box(..., &with)` and `door_before_box_say(gave, with)` |
| the way down into an embedded symbol | `descend_symbol()` | the same |
| the tab menu's `Close tab`, File > `Close schematic` | `tab_ctx_cmd ... close`, the row `file.close` -> `xschem exit` | `xschem give_up_under_way door`, then the engine's box |

**The sentences I say and where:** `Move given up, as Escape does`, `Copy given up, as Escape
does` (issue 2028's, no second half); `Move and wire given up, as Escape does` (and `line`,
`rectangle`, `arc`; `Copy and ...`), `Move and polygon given up`; `Wire given up, as Escape
does: it was begun on the sheet below`, and `Line`, `Rectangle`, `Arc`, and `Polygon given
up: it was begun on the sheet below` (the way up);
`<door>: in-progress line abandoned` / `... wire abandoned` from every gate (status line
only); the Descend pick's `Descend: in-progress line abandoned -- click the instance to
descend into (ESC to cancel)`; `Go up: nothing was saved or dropped and no level was left,
because another tab came in front while the question was up. Go to the tab of the block and
go up again.` with the short form `Go to the tab of the block and go up again: nothing was
saved or dropped (Go up)`.

**`door_gave_up_say()`'s table** now ends `"Wire", "Line", "Rectangle", "Polygon", "Arc"`
(kinds 5 to 9). A neighbour that adds a kind takes 10 and puts it at the END: the proof of
the quiz question `wire-begun-at-the-way-up` quotes `"Placement", "Paste", "Wire", "Line"`.
The proof of `move-in-hand-at-quit-or-way-up` quotes `gave_up = door_before_box("Go up",
&with_move);` and, in the bodies of `::hierarchy_ask` and `::tab_ctx_cmd`, `catch {xschem
give_up_under_way door}`: a join that
re-indents or rewrites either reddens `test_startup_quiz`. Existing proofs read
`::hierarchy_ask`'s body for words it must NOT hold (`go_back`, `xschem backup drop`): my
line and its comment hold neither.

**The checks of issue 1716 that turned, and why** (rows of
`tests/headless/test_drag_abort_backup_1716.tcl`):

| row | old claim | new claim | why |
|---|---|---|---|
| O11 | `go_back` mid-drag asks about the drag (asks 1) | gives it up, asks nothing (asks 0) | nothing was edited before the drag |
| V1, V2 | Cancel: the dragged shapes stay; Yes: saved where the screen had them | an edit first; Cancel: asked once, the device is back; Yes: the file holds the device at its old place and the edit | the box is about the edit made before |
| V3, V4 (V4b new) | `clear schematic` mid-drag asks about the drag | an edit first: asked once, the drag given up; V4b: no edit, nothing asked, the sheet cleared | `save file?` has a Yes that saves |
| V7 | the way down into an embedded symbol mid-drag, Cancel: the dragged block stays | an edit first: asked once, the block is back | the same |
| K1 to K9 | Ctrl-q, Ctrl-w, Ctrl-e held, Cancel / No / Yes: put down, asked, Yes saved it | real key events, an edit before the drag, the product's own box: given up before the box; Cancel, No and Yes each read on the sheet and the file | one rule at every door whose box can save |
| K10 | Ctrl-q held in the child, Cancel at the child's prompt | given up, nothing asked | nothing was edited before the drag |
| K11 | File > `Close schematic` in an `m` move: the engine's box, declined, the block put down | an edit first: the engine's box once, the move given up | ruling C6: the hand's entry gives the move up as Ctrl-w does |
| K12, K13 | File > `Clear Schematic` in an `m` move, Ctrl-o held: asked about the move | an edit first: asked once, the move given up | `save file?` has a Yes that saves |
| K18 | Edit > `Pop` in an `m` move: the log gains the move's line, then the menu's | the menu's own line, no line of a move | a move given up writes no line |

NOT turned: band L and row R7 (the verb `xschem end_live_drag` is unchanged), V5 and V6
(the ways down that ask nothing), K14 to K17 (the engine's box at a Quit's other tabs and at another window's button).

**Rows of another issue's suite that turned:** `test_u_gives_up_a_line_or_a_shape_2045`:
J-5 and J-6 (first pass: the way up no longer carries the line or the wire); X9 and X10
gained a leg. Item F owns `u`, the undo list and the session log: my change does not touch
`run_core()`; these rows read what `u` does AFTER my doors.

**For a neighbour that adds an arm of the wire or the line command:** the arm calls
`leave_other_draw_for("<its word>", 1)` (wire arm) or `(..., 0)` (line arm) beside
`leave_shape_draw_for()`. A neighbour that adds a gate over `abort_wire_line_command()` asks
`wire_line_is_line()` (`src/scheduler.c`, static) BEFORE the teardown for its word, or goes
through `leave_wire_draw_for()`.

**Registration:** three lines in `hcases`, four in `dcases`, each a line of its own right
before `"headless/test_no_untitled_litter"]` (unchanged by the repair pass).

## Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_E1.md`: no HIGH, one MEDIUM made by
the papers, six LOW) and the driver's rulings `/home/analog/gbs15/R11/rulings11_E1.md` (R1 to
R10; where a choice was the user's the driver took it for the night: the cards of kind
`delegated` under `## Cards`). Clock: the pass began at 22:28 and was written up at 23:35 MST; the guard waited about 24 minutes in all (the load stood at 14 or more several times; the rows and the papers were written meanwhile); about 43 of the 100 minutes are counted. The sections above describe the first cut; where
this section says otherwise, this section and the issue files are the last state.

### Procs and C functions changed or added in this pass (full names)

- `src/callback.c`, added: `door_gives_up_move()`, `door_before_box()`,
  `door_before_box_say()`. Changed: `door_gave_up_say()` (kinds 7 `Rectangle`, 8 `Polygon`,
  9 `Arc`, after `Line`).
- `src/actions.c`, changed: `go_back()` (the block before the question, the teardown before
  the unselect, the sentences), `clear_schematic()` and `ask_new_file()` (one call each).
- `src/save.c`, changed: `descend_symbol()` (the embedded arm's call).
- `src/move.c`, changed: `move_objects()` and `copy_objects()` (one line each at START).
- `src/scheduler.c`, added: `wire_line_is_line()` (static). Changed: `leave_wire_draw_for()`,
  the arm `descend_pick` of `xschem_cmds_d()` (its sentence), the arm `give_up_under_way` of
  `xschem_cmds_g()` (the word `door`).
- `src/xschem.h`: the declarations of `door_gives_up_move()`, `door_before_box()`,
  `door_before_box_say()`.
- `src/xschem.tcl`, changed: `hierarchy_ask` (its line is now for every word and calls
  `xschem give_up_under_way door`), `close_without_a_word` and `main_window_close` (one line
  each).
- `src/startup_quiz_bank.tcl`: `move-in-hand-at-quit-or-way-up` (its explanation and its
  proof), `wire-begun-at-the-way-up` (its explanation). No new question.
- Suites: `test_move_given_up_at_quit_and_way_up_2113` (groups W and F new; K1 turned into
  W; K3 and K4, the cut block, hold today's behaviour as before), `test_wire_or_line_begun_given_up_at_way_up_2114` (groups H and B new; the
  three shape rows of K turned into H), `test_wire_and_line_give_each_other_up_2115` (group N
  new), `test_drag_abort_backup_1716` (V3, V4, V7 turned, V4b new, K1 to K9 rewritten, K12,
  K13 turned; its stand-in for `ask_save` keeps the product's box for band K),
  `test_yes_on_never_saved_sheet_opens_save_as_2032` (row J4 turned: issue 2032's suite,
  another item's).
- Papers: issue files 2113, 2114, 2115 (rewritten where the rulings changed them),
  `doc/claude/WIRING.md` (the bullet of issues 2113/2114 rewritten, the gates' sentence, the
  move's start), `doc/claude/TEST_LESSONS.md` (first pass: two entries, missing from the list
  at the top of this receipt until now).

### What changed, ruling by ruling

**R1, one rule at every door whose box can save.** The test on the word `quit` is gone:
`hierarchy_ask` gives up for every word it is called with. The words and their doors:
`quit` (`quit_ask_all`: File > Quit Xschem, Ctrl-q, the close button when it ends xschem),
`close` (`hierarchy_close`: Ctrl-w, and the close button when another tab is open),
`open` and `clear` (`open_asks_above`: the sheets above at an open or a clear inside a
block). Two procs look at the sheet before `hierarchy_ask` is reached and give up first
too: `close_without_a_word` (Ctrl-w) and `main_window_close` (the button: its test "is
anything unsaved" came before the give-up). The remaining callers of
`end_live_fluid_drag()`, each with its door and what was done:

| caller | door | its box | now |
|---|---|---|---|
| `go_back(confirm)` | the way up | `Ask Save`, Yes saves | gives up (first pass) |
| `ask_new_file()` in place | File > Open, Ctrl-o | `save file?`, Yes saves | gives up (this pass) |
| `clear_schematic(cancel)` | File > Clear Schematic, Ctrl-n | `save file?`, Yes saves | gives up (this pass) |
| `descend_symbol()`, embedded arm | the way down into an embedded symbol | `save file?`, Yes saves | gives up (this pass) |
| `descend_symbol()`, plain arm; `descend_schematic()` | the ways down | none | old rule, kept |
| the `exit` arm of the dispatcher, not forced | File > Close schematic, the tab menu's `Close tab` | the engine's `UNSAVED data: want to exit?`, OK / Cancel: cannot save | old rule, kept |
| `destroy_window()`, `destroy_tab()`, `destroy_all_windows()`, `destroy_all_tabs()` | another window's own close button; the tabs and windows a Quit closes | the same box | old rule, kept |
| the `end_live_drag` arm (`hierarchy_ask`, `close_without_a_word`, `main_window_close`) | after the give-up | | a no-op unless the give-up left a live drag |

**The ruling names the tab menu's `Close tab` among the doors of `hierarchy_ask`; it is not
one.** `tab_ctx_cmd` runs `xschem exit` for it, as File > `Close schematic` does: the
engine's box, which cannot save. By the ruling's own rule ("one that asks a box whose `Yes`
saves gives up too; the others keep the old rule and are named in issue 2113") it keeps the
old rule and is named there; nothing was built for it (open card E-O6, with the one line).
"A tab's own close button" I read as the window's close button with another tab open: built.

**R2, the cut block: NOT built; built first, measured, then TAKEN OUT again** by the
driver's later rule (a delegated ruling is not built where the user kept or answered the
question themselves). The user answered this question on the page of this evening, for a
save: card `cut-block-in-hand-at-a-save-is-saved-as-cut-and-the-sentence-says-how-to-place-it-again`
(issue 2028, Open 6), answer `yes` ("saved as cut, with the sentence that names the way
back"); the option not taken was `put-back` ("a save with a cut block in hand puts the block
back where it was cut from before it writes"). The `Yes` of Quit, of the close and of the
way up is that save (issue 2028's doors), and R2's `put-down` is the option the user did
not take. The entry `rule 2028` is still in the user's queue (`owed.sh show`, read only).
So the code is as it was for a cut block (rows K3 and K4 hold it), the card is OPEN and
names issue 2028 (card E-O2 below), and what was built is kept:
`doc/claude/left_1915_batch/receipts/R11-E-kept-cut-back.patch` (seven files, `patch -p1` from
the root of the copy; `README.txt` beside it). What it was: `door_takes_cut_back()` in
`src/callback.c`, called first by `door_before_box()`: sure by two tests on notes the tree
already keeps, `undo_gesture_holds(GEST_UNDO_PASTE)` (the paste's own push is the one thing
on the list since Ctrl-v) and `gest_undo_cur == cut_undo_cur` (that push stands right on the
cut's step), with `xctx->merge_is_cut` and undo on; then `abort_pending_merge()` and one
`pop_undo(0, 1)`; a sheet that was clean before the cut is clean again. Measured with it in
(it is not in the tree now): rows P of the suite on three arms with both undo kinds (Quit
Cancel and Yes, no edit before the cut, the way up, Ctrl-w; an edit between, a pasted copy,
undo off and a block cut in another tab left as before), and in the user's form at
1366x768 (`logs/c_E5_cut_yes.txt`: the file holds `x1` at `450 -460`;
`logs/c_E5_cut_cancel.txt`: `Paste given up, as Escape does: the block you cut is back where
it was`, Shift-u gives the cut again). The other four delegated rulings (R1's E-O3, R3,
R4, R5) were checked the same way: no open issue and no entry of the user's queue keeps
their question (issue 1996, Open 2 names a wire at the ways down and up: the user's card of
this round answered the way up; issue 0389 is an open defect of the Descend pick's word for
a RESTING wire command, with a sketch and no ruling asked: R4 does not cure it and keeps
its row MS9b).

**R3, shapes at the way up:** given up after the question, kinds 7 to 9 after `Line`; a
circle is called an arc; a zoom box is left (no drawing).

**R4, every gate names what went:** `leave_wire_draw_for()` and the Descend pick's sentence
say `line` when a line is given up. No row of a registered suite held the old word for a
line (the grep's suites pass unchanged: `test_shape_draw_gate`, `test_placement_wire_gate`,
`test_cmdmode_descend_0201`, `test_statusmsg_hold_0248`, `test_wire_complete_with_selection`);
rows N1 to N7 of 2115 are new.

**R5, the first live step:** `x2`, `y2` are set to the start point at the START of a move
and of a copy (the sibling with the same test). Rows F1 to F3.

**R6, a wire with a move also under way:** `had_draw` is read first; both go before the
box, the wire command goes off, `Move and wire given up, as Escape does`. Rows B.

**R7, band K:** K1 to K9 drive real Tk key events with Button-1 held, an edit made before
the drag (a wire) and the product's own box `Ask Save`, pressed by its buttons from a
timer; Cancel, No and Yes differ again at Ctrl-q, Ctrl-w and Ctrl-e.

**R8, the cards:** every card starts on a scratch workarea made anew (`rm -rf` first) with
`--norecent`; no step asks for `Yes` on a bench of the tree; Look E-4 step 3 and Look E-1's
wire are as the reader asked; each card was typed as written at 1366x768.

**R9, what the reader could not drive:** a move under way in a second WINDOW (tabs off) at
Quit: driven (`p/p5.tcl`): Before the block is put down, now it is back before that
window's box. A text being placed at Quit (Cancel, Yes), at Ctrl-w's questions (Cancel) and
at the way up (Cancel, Yes): five lines, identical on both builds (Cancel leaves it in
hand; `Yes`: `Placement given up, as Escape does: the file is saved from the sheet as
drawn`, and the file holds no such text): nothing changed there. NOT driven: Quit with the
ASE-L window or the Waveform Viewer in front, and with a run under way (see "What I did
not do").

### What changed that nobody asked for, in this pass

1. **At File > `Open` in place and File > `Clear Schematic`, a Cancel at `save file?` no
   longer leaves a plain move in hand** (it is given up before the box, by R1's family
   clause); with nothing edited before the move no box comes and the clear clears (row
   V4b); an open then goes on to its file dialog (by the code, not driven).
2. **Ctrl-w in mid-drag on a sheet with no unsaved edit puts no box** (row W3; the put-down
   drag used to make one), so the close goes on, as Quit ends xschem.
3. **The close's sentence** at a `Yes` on a never-saved sheet is `Move given up, as Escape
   does`, said before the box (it was `...: the file is saved from the sheet as drawn`,
   said by the save): row J4 of issue 2032's suite.
4. **A move's and a copy's first motion event at its own start point makes no step** (the
   count starts at the start point); nothing a designer sees, and the two scripted starts
   already did so.
5. **The wire command goes off** when a move and a wire go together at the way up.
6. **The Descend pick's sentence and every gate's** name a line as a line.

### The rows and how each was seen red

Before = the binary and Tcl of `/home/analog/g11o/src` under this copy's suites
(`/home/analog/gbs15/R11/E/rs.sh before <arm> <suite>`).

- **`test_move_given_up_at_quit_and_way_up_2113`**, the rows of this pass: W1 to W4 red on
  Before without a display (the move was put down at Ctrl-w's questions and at the key),
  W5 with one (the close button with another tab open); F1, F2 red (the device stayed where
  it was at the second move's first place), F3 red (`{1 {200 0}}` where `{1 {240 30}}` is
  owed: on Before the copy was put down ON the device it was copied from). K2 to K4 green
  on both builds, as they should be (a symbol and a cut block in hand: unchanged). Before
  in all: 103 red of 186 without a display, 113 of 201 with one.
- **`test_wire_or_line_begun_given_up_at_way_up_2114`**: H-rectangle, H-polygon, H-arc (rows 1
  to 3 each) and B-Cancel, B-No (rows 1 to 3 each) red on Before; H-cancel green on both.
  Before in all: 38 red of 49.
- **`test_wire_and_line_give_each_other_up_2115`**: N1, N3, N4, N6, N7 red on Before (`wire`
  said for a line); N2 and N5 (a wire begun: `wire`) green on both. Before in all: 25 red
  of 41.
- **`test_drag_abort_backup_1716`** on Before with a display: O11, V1, V2, V3, V4b, V7, K1,
  K3, K4, K6, K7, K9, K10, K12, K13 red (15); the three `No` rows K2, K5, K8 are green on
  both builds (a `No` drops the dragged block and the edit alike), and V4 (clear, `No`,
  with an edit) too. K1 on Before reads `p2-kept 1` and `release {0 1 1}` (put down); K6
  reads the file's `p2` at `200 -100` where `150 -130` is owed. The box leg `{1 1}` (one
  box of the product, with the door's own words) is green on both: the real box came up
  and was pressed.
- **`test_yes_on_never_saved_sheet_opens_save_as_2032`**, row J4 (turned): red on Before with
  the new sentence owed.
- With the cut block's lines in (now out, the patch): rows P were green on three arms; they
  were not run on Before as rows (K3 and K4 of the first cut hold Before's behaviour).

### What was run

Every start behind the guard, one process tree at a time, private Xvfb. After the last
edit of this pass (`logs/fam_r1c.txt` to `fam_r1g.txt`, `fam_fence3.txt`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_move_given_up_at_quit_and_way_up_2113` | 186 | 201 | 205 |
| `test_wire_or_line_begun_given_up_at_way_up_2114` | 49 | 49 | 51 |
| `test_wire_and_line_give_each_other_up_2115` | 41 | 41 | 43 |
| `test_way_up_answered_after_another_tab_2116` | 2 (skips) | 28 | 28 |
| `test_drag_abort_backup_1716` (turned) | 75 | 113 | 114 |
| `test_u_gives_up_a_line_or_a_shape_2045` (turned in the first pass) | 166 | 166 | 185 |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` (row J4 turned) | not registered | 80 | 91 |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | 844 | |

The `skip:` lines are those of the first pass plus `W5` of 2113 without a display (the
close button with another tab open); each ran on the arm it names.

The family again by the grep, each ALL PASS on its registered arms: without a display
`2049` (38), `1977` (152), `2007` (144), `2005` (97), `test_shape_draw_gate` (422),
`test_placement_wire_gate` (189), `test_fluid_capture_1817`, `1998` (11), `1994` (3), `2037`
(21), `1976` (63), `2006` (39), `2008` (137), `1996` (17), and for the move's start
`test_label_ride` (165), `test_dblclick_connected_grow` (144), `test_label_ride_net_1831`,
`test_move_landing_guard` (`test_fluid_editing` skips itself without a display); on the
display `2049` (38), `1977` (181), `2007` (144), `2005` (100), `2078` (31), `1998` (34),
`1994` (94), `1996` (35), `2079` (12), `test_cmdmode_descend_0201` (130), `2037` (29), `1997`
(15), `2050` (12), `1720` (137), `1976` (63), `2006` (42), `2008` (144),
`test_fluid_editing` (28), `test_dblclick_connected_grow` (186), `test_fluid_capture_1817`,
and the two unregistered suites that read the gates' words (`test_statusmsg_hold_0248`,
`test_wire_complete_with_selection`).

The fences, last: `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
(577; 662 with a display), `test_ase_saved_results_1705` (79), `test_registered_banner_1626`
(10), `test_ase_simchoice_1395` (31), `test_no_untitled_litter` (21 on both arms),
`test_fluid_capture_1817`; `check_lists.tcl` (both lists end at `test_no_untitled_litter`, no
entry twice, the bank complete); `tests/headless/issue_stamp.tcl` -> `ISSUE-STAMP: ok (0
problems)`. The build's warnings are the base build's six.

**In the user's form, at 1366x768, every card as typed** (`start.sh` makes the scratch
workarea anew and starts with `--norecent`; `logs/c_*.txt`, typed again on the last build):
E-1 with `Cancel` and with `Yes` (the copy's file: `x1` at `450 -460`, 12 wire lines, the
wire drawn first in it), E-2 with `No` (the copy's block file as it was), E-3, E-4 (after
the second click `ui_state=0`: a piece of wire, nothing hangs), E-D1 (Ctrl-w: `Save changes
before closing?`, the block back), E-D3 (`Rectangle given up, as Escape does: it was begun on
the sheet below`, 490 px of 874), E-D4 (`Rectangle: in-progress line abandoned`), and the
open card E-O2 (`Cancel`: the block still hangs; `Yes`: the copy's file is written and holds
no line of `x1`). Every status line fits its label.

Probes: `p/p5.tcl` on both builds (`logs/p5_after.out`, `logs/p5_before.out`): the second
window, a text being placed.

### What I did not do, and why

- **R2 is not in the tree** (above): the user's own answer on issue 2028, Open 6 covers it.
  The patch and its measurements are kept.
- **R1 for the tab menu's `Close tab`** (and File > `Close schematic`): not built. They are
  `xschem exit`, whose box cannot save; by the ruling's own rule they keep the old rule
  (open card E-O6 has the one line).
- **R9, Quit with the ASE-L window or the Waveform Viewer in front, and with a run under
  way: not driven.** A session window with a state and a run, and a viewer window, need a
  bench fixture of their own; the time went to the rows and the cards. By the code: the
  boxes of a running campaign and of a running simulation come before `quit_ask_all`
  (`quit_xschem`), where the give-up is; `quit_ask_all` asks the window Quit was pressed in
  and then every other window with unsaved edits, each made current first, and the
  give-up is the first thing of each (driven for a second tab and for a second window).
  A viewer window is a context with no sheet to move on.
- **A zoom box being dragged at the way up**, and **the way up's `Yes` whose save does not
  happen**: by the code, not driven.
- **The other forty registered suites that take the asking way up** (the reader's grep):
  not run; the full regression's.
- **The emergency-save folders under `/tmp`** that deaths on Before may have left: not
  removed (they cannot be told from other sessions' beyond doubt).

## Last pass

The rulings of `/home/analog/gbs15/R11/rulings11_E1c.md` (C1 to C8) on the closing reader's
report `/home/analog/gbs15/driver/verify11_E1c.md`. Nothing is committed.

### Procs and C functions changed or added in this pass (full names)

- `door_gives_up_in_hand()` (`src/callback.c`): calls `abort_shape_draw()` before
  `abort_operation(0)` when it gives a move or a copy up (C1).
- `door_before_box()` (`src/callback.c`): now `int door_before_box(const char *what, int
  *with)`; it reads what drawing is begun, calls `door_gives_up_move()`, and after a move
  or a copy was given up tears the wire or line command down (`abort_wire_line_command()`)
  and answers the kind in `*with` (C3). Declaration in `src/xschem.h`.
- `door_before_box_say()` and `door_gave_up_say()` (`src/callback.c`): the polygon's
  sentences (C2).
- `go_back()`, `ask_new_file()`, `clear_schematic()` (`src/actions.c`), the embedded arm of
  `descend_symbol()` (`src/save.c`), the `give_up_under_way` arm of `xschem_cmds_g()`
  (`src/scheduler.c`): they call `door_before_box(what, &with)` and
  `door_before_box_say(gave, with)` (C3). `go_back()` lost its own copy of the teardown.
- `tab_ctx_cmd` (`src/xschem.tcl`), its close entry, and the row `file.close` of
  `src/actions.csv`: `catch {xschem give_up_under_way door}` before `xschem exit` (C6).
- Comments only: above `door_gives_up_move()` and in the head of `door_gives_up_in_hand()`
  (`src/callback.c`), in the `exit` arm of the dispatcher (`src/scheduler.c`).
- `src/startup_quiz_bank.tcl`: the question `move-in-hand-at-quit-or-way-up` names the two
  entries in its `why`, and its proof quotes the new call and the line in `::tab_ctx_cmd`.

Files changed in this pass: `src/callback.c`, `src/actions.c`, `src/save.c`,
`src/scheduler.c`, `src/xschem.h`, `src/xschem.tcl`, `src/actions.csv` (new in `git status
--short`: 27 lines before the pass, 28 after), `src/startup_quiz_bank.tcl`;
`tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl`,
`tests/headless/test_wire_or_line_begun_given_up_at_way_up_2114.tcl`,
`tests/headless/test_drag_abort_backup_1716.tcl`; the issue files 2113, 2114, 2115 and
1716; `doc/claude/WIRING.md`, `doc/claude/TEST_LESSONS.md`; this receipt.

### C1: a move under way and a polygon begun. Built as the CURE (the stop rule was not used)

The cause, by reading `abort_operation()`: with a polygon begun it calls `new_polygon(END)`
first, which closes and stores the polygon with an undo step of the sheet as the move's
live step has it; the move's arm then no longer puts the block back clean. The doors now
drop the shape first (`abort_shape_draw()`: nothing stored, no undo step, the title
untouched) and then take the road of a move alone. `abort_operation()` and what Escape does
on the canvas are not changed (defect card E-X1).

Measured with the closing reader's probes (`g10.tcl`, `g5.tcl`, `g9.tcl`, copied to
`/home/analog/gbs15/R11/E/c1p/`, run by `rc.sh`; logs `logs/c1_g10.after.txt`,
`logs/c1_g5.after.txt`, `logs/c1_g9.after.txt`), on a display:

| state | measured after the cure | the reader's measure before it |
|---|---|---|
| an edit, move and polygon, Ctrl-q, `Yes` (row D) | the file holds `R1` at `200 0`, 4 wire lines, no polygon; told `Move and polygon given up` | `R1` at `420 320`, 9 wire lines |
| the control: the move alone (row G) | `R1` at `200 0`, 4 wire lines | the same |
| Ctrl-w, `Yes` (row E) | the same file as row D | `420 320` |
| the call itself, then `u` twice (row A) | `R1` at `200 0`; the first `u` takes the edit made before (4 wires to 3), the second finds nothing | the block displaced; `u` brought `200 0` back |
| no edit, Ctrl-q (row F) | no box, the title clean | a box all the same |
| Ctrl-q, Ctrl-w, Ctrl-o, Ctrl-n, Cancel (`g9`) | the sheet is back at each (`sheet_back=1`), nothing in hand | `sheet_back=0` |
| one level down, an edit, the way up, Cancel, then `u` (row P2) | the block at `100 0`; the first `u` takes the edit only, the second finds nothing | `u` put `R1` at `420 320` |
| one level down, no edit, the way up (row P3) | no box, up on the bench, the title clean | a box (`asked=1`), a `*` |

Because the cure is in `door_gives_up_in_hand()`, the doors of issue 2028 (a netlist, a
save, Check and Save, the hierarchy list and print) have it too: with a move and a polygon
they wrote or read the displaced block under `Move given up, as Escape does: ...`. There
the shape goes with no word of its own, as a rectangle went there before (row P8).

### C2: the polygon's sentence

`Polygon given up: it was begun on the sheet below` at the way up, `Move and polygon given
up` (and `Copy and polygon given up`) with a move, at every door. Row H-polygon-2 of the
suite of issue 2114 turned with it; card E-D3 has the line.

### C3: a wire or a line begun together with a move, at every door

The teardown that `go_back()` had of its own is now inside `door_before_box()`, which
every door calls: at Quit, the close button, Ctrl-w, an open, a clear, the embedded way
down and the two close entries the sentence names both (`Move and wire given up, as Escape
does`), the wire or line command goes off and the next two clicks draw nothing (`g9`:
`lc=0`, the wire count unchanged after two clicks, at all four doors, for a wire and for a
line). A rectangle begun with a move is named too (`Move and rectangle given up, as Escape
does`); it was dropped with no word there. A wire or a line begun with NO move at these
doors is as it was.

### C6: the tab menu's `Close tab` and File > `Close schematic`

Built (card E-C6), after the search that point 76 asks for: the Open lists of issues 2050,
2077 and 2032, issue 1997's, the user's answers of this round
(`/home/analog/gbs15/R11/chosen11.md`) and `owed.sh show` (read only,
`/home/analog/gbs15/R11/E/logs/owed_show_c.txt`). What is kept there is WHICH BOX these two
entries ask with (issue 2050, Open 1, `rule 2050` in the queue; issue 1997, Open 2; this
round's card answered `same` for two states in a block's tab, another item's). Nothing
there is about a move in hand at them, and the box is not changed by this line.
Not in the C `exit` arm: a typed `xschem exit` keeps the old rule (row T7).
Row K11 of `test_drag_abort_backup_1716` held the old rule at File > `Close schematic` (no
edit, an `m` move: the engine's box, declined, the block put down). It now makes an edit
first and holds: the engine's box once, the move given up, the block back. Seen red with
its old claim on this pass's build (`got {0 untitled.sch 0 0 0}`: nothing was edited
before, so no box came and the window closed, as with no move under way).

### C4, C5, C7: papers

Card E-D2 names every door, the held drag and the script's `xschem clear` and `xschem
descend_symbol`, and has its look and log. Card E-D4 has the measured limit; defect card
E-X2. Card E-C3 names issue 1996, Open 1 (and issue 2114's Open 1 points there). Card E-O2
says where the block is after Quit's `Yes` (by reading, not driven). Card E-C2, issue 2113
and `doc/claude/WIRING.md`: "before the box at every door" holds with a polygon too.
`## Join` has the line for item A's `door_stop_log()` and the two places shared with the
item that builds `same`.

### The rows added or turned in this pass, and how each was seen red

In `tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl`:

- **P1 to P8** (C1), on every arm. P1: an edit, a move and a polygon, Ctrl-q, `Yes`, the
  FILE (`R1` at `200 0`, 4 wire lines, no polygon). P2, P3: Ctrl-w, `Cancel`, then `u`
  twice. P4, P5: one level down, the way up, `Cancel`, then `u` twice. P6: one level down
  with no edit (no box, up, the bench clean, the block's file as it was). P7: no edit at
  Ctrl-q (no box). P8: the give-up of issue 2028's doors (`xschem give_up_under_way`), then
  `u`.
- **R-wire-Ctrl-w-1, -2, R-wire-Ctrl-n-1, -2, R-line-Ctrl-w-1, -2, R-line-Ctrl-n-1, -2**
  (C3), on every arm: one box, both gone, the command off, one sentence that names both;
  then two clicks draw nothing.
- **T1 to T6** (C6), with a display: each of the two entries with an edit before (`Cancel`:
  the engine's box once, the move given up, the sheet the one with the edit, both tabs
  there; then `u` takes the edit only) and with nothing edited (no box; the tab closes as
  it does with no move under way, the two cases compared in the row). **T7** (as before):
  `xschem exit` typed with a move under way puts the block down and asks.

How they were seen red: this pass's cures were switched off in the source (the one call of
`abort_shape_draw()` in `door_gives_up_in_hand()`; the teardown of `door_before_box()` at
every door but the way up; the two lines of C6), the binary built, the display arm run:
21 red, P1, P2, P3, P5, P6, P7, P8, the eight R rows and T1 to T6
(`/home/analog/gbs15/R11/E/logs/test_move_given_up_at_quit_and_way_up_2113.gui.pass1.out`).
P4 is green on both (one level down the block was back; the fault there was the undo
step, which P5 holds). T7 is an "as before" row, added after that run. Then the cures were
put back and the binary built again.
On the code before the round (`XSCHEM=/home/analog/g11o/src/xschem`, a display): 136 RED of 224.

In `tests/headless/test_wire_or_line_begun_given_up_at_way_up_2114.tcl`: **H-polygon-2**
turned (C2: `Polygon given up: it was begun on the sheet below`).

In `tests/headless/test_drag_abort_backup_1716.tcl`: **K11** turned (C6; an edit is made
first, the row reads that the move was given up). Its old claim was seen red on this
pass's build with a display: `got {0 untitled.sch 0 0 0} want {1 bandgap.sch 0 1 1}`.

### What was run (the final build; each suite once per arm; `logs/fam_dM.txt`, `fam_dF.txt`, `fam_cG.txt`, `fam_cN.txt`)

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_move_given_up_at_quit_and_way_up_2113` | 202 | 224 | 228 |
| `test_wire_or_line_begun_given_up_at_way_up_2114` | 49 | 49 | 51 |
| `test_wire_and_line_give_each_other_up_2115` | 41 | 41 | 43 |
| `test_way_up_answered_after_another_tab_2116` | 2 | 28 | 28 |
| `test_drag_abort_backup_1716` | 75 | 113 | 114 |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | 185 |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` | 2 | 80 | 91 |

Family and fences, ALL PASS: with a display `test_netlist_or_save_gives_up_a_move_2028` 844,
`test_close_button_tab_asks_2050` 12, `test_block_tab_closes_without_a_word_2077` 21,
`test_close_button_quits_1997` 15, `test_close_other_window_1720` 137,
`test_file_doors_ask_1959` 64, `test_in_hand_given_up_when_sheet_replaced_1996` 35,
`test_menu_keys_follow_table_2003` 54, `test_alt2_new_tab_and_menu_keys_1981` 41,
`test_keybindings_help`, `test_close_with_viewer` 12,
`test_level_file_of_another_session_1999` 89, `test_in_hand_costs_one_step_2049` 38,
`test_paste_modify_flag_0244` 445, `test_replay_door_1619` 65, `test_startup_quiz` 662, `test_close_button_tab_asks_2050` 12, `test_block_tab_closes_without_a_word_2077` 21, `test_no_untitled_litter` 21; without one
`test_netlist_or_save_gives_up_a_move_2028` 847, `test_shape_draw_gate` 422,
`test_placement_wire_gate` 189, `test_in_hand_given_up_when_sheet_replaced_1996` 17,
`test_menu_keys_follow_table_2003` 33, `test_startup_quiz` 577, `test_issue_stamp` 102, `test_registered_banner_1626` 10, `test_home_isolation` 123. The lists and the stamps: `terminators: 2 (want 2) hcases: 394 entries, last=headless/test_no_untitled_litter, dups=0 dcases: 351 entries, last=headless/test_no_untitled_litter, dups=0 quiz: complete=1 questions=380 dups= self-test PASSED (180 parser cases) history: full -- a full clone: every stamped revision must resolve ISSUE-STAMP: ok (0 problems)`.
The build: `make -C src` rc 0; the warnings are the base's six.

The look of card E-D2 was typed off screen as written, at 1366x768, on a scratch copy with
`--norecent` (`/home/analog/gbs15/R11/E/logs/c_E9_clear_cancel.txt`): the box `Ask Save` reads `save file?` (`Yes`, `Cancel`, `No`) and `Cancel` was pressed by its button; the block is back (`x1` at its place, 12 wires with the wire of step 1), the title keeps its `*`, the status line (220 px of 874) and the Command window read `Move given up, as Escape does`; `u` takes the wire of step 1 back (12 wires to 11) and `u` again takes nothing more; the copy's files are as they were and nothing was written in the tree.

### What I did not run or do, and why

- **`test_shape_draw_gate` with a display stood until its own `timeout`** (200 s, no output
  before it). The suite is registered for the headless arm only and its header names
  `--nogui`; there it is green (422). I did not compare it with the code before the round
  on a display. `test_placement_wire_gate` skips itself with a display.
- **`test_action_log_dispatch` gives no verdict line** on either arm (`NORESULT`), and
  `test_keybindings_help` none without a display: on the code before the round `test_action_log_dispatch` gives NORESULT without a display and NORESULT with one, `test_keybindings_help` NORESULT without one.
- **Card E-C6 has no look typed by me**: its rows drive the two menu entries with a display.
- **Not driven in the state of C1**: a COPY with a polygon, a held drag with a polygon, the
  way down into an embedded symbol, a real Ctrl-s and a real netlist key (the same call:
  P8 drives it through `xschem give_up_under_way`).
- **Escape on the canvas** with a move and a polygon is not changed (defect card E-X1); the
  resting command's `in-progress` is not changed (defect card E-X2).
- **Still not driven** (repair pass 1's gap): Quit with the ASE-L window or the Waveform
  Viewer in front, and with a run under way.
- The full regression was not run (the driver's).

### About my own runs

- **One error of mine, caught**: after the run that shows the new rows red I put the three
  source files back with `cp -p`; their date was older than the object just built, so
  `make` did nothing and the chain I then started ran on the binary without the cures (its
  first sign: the R rows red where they had been green). I stopped that chain by its task
  id (TaskStop; no `kill`), built again after a `touch` (`callback.c` named in the `make`
  output), and ran everything again. No figure above is from the stopped chain. The lesson
  is in `doc/claude/TEST_LESSONS.md`.
- I ran no `kill`, `pkill` or `killall` and looked up no parent. One run stood at its own
  `timeout` (above).
- Clock (from `date`): the rulings were read from 00:38 MST on 10 December; the cure of C1 was measured at 00:41, inside its 25 minutes, so the stop rule was not needed; written up at 01:07. The guard waited 241 s in three waits; about 25 of the 60 minutes are counted.

## The kept patch, at the commit (the driver's note)

`doc/claude/left_1915_batch/receipts/R11-E-kept-cut-back.patch` is the cure that was built for
ruling R2 (a cut block taken up again is put back before the box), measured and taken out,
because the user had answered that question for a save (issue 2028, Open 6). It was cut on the
code of repair pass 1. The last pass changed `door_before_box()` (it takes a second argument
and names a drawing begun with the move), so on the committed code the patch applies only in
part: its hunks in `door_before_box()` and its callers need a merge by hand. It is kept as the
reference for the open card E-O2, not as something to apply blind.
