# R10-A: a netlist or a save asked for with a move or a copy under way gives it up first

Item A of the tenth round. Issue **2028**. Built on 8 December 2026 in `/home/analog/g10a`
(a worktree at `e6f193a84`), not committed. Three passes: the first cut; a repair pass
after the second reader's report (`/home/analog/gbs15/driver/verify10_A.md`) on the rulings
`/home/analog/gbs15/R10/rulings10_A.md` (R1 to R6); a last small pass after the closing read
(`/home/analog/gbs15/driver/verify10_A2.md`) on `/home/analog/gbs15/R10/rulings10_A2.md` (S1
to S5). This receipt says the last state. Probes, logs and the rehearsals:
`/home/analog/gbs15/R10/A/` (`logs/` first cut, `logs2/` repair pass, `logs3/` last pass;
the reader's probes in `/home/analog/gbs15/R10/Av/` were run again from here).

## Procs and C functions changed or added (full names)

Added:
- `door_gives_up_in_hand()` (src/callback.c): gives up a move or a copy under way through
  `abort_operation(0)`; with `all` set first a placement (`leave_placement_for()`) and a paste
  (`leave_merge_for()`). Leaves a move bit that stands with nothing selected alone. Answers
  what was given up.
- `door_gave_up_say()` (src/callback.c): the one sentence, status line (`statusmsg_hold()`) and
  Command window (`ciw_echo`, once).
- `door_in_hand_left()` (src/callback.c): is something of the hook's kinds still under way
  (it could not be given up).
- `door_save_tail()` (src/callback.c): what the sentence says of the file after a save
  (nothing when the save did not happen; `the checks read the sheet as drawn` when nothing
  was to write; for a paste that the file is saved without it and how to place it again).
- `save_schematic_asked()` (src/actions.c): `save_schematic()` for the saves a person asks for:
  give up, write, say.
- The `give_up_under_way` branch of the `xschem` command (`xschem_cmds_g()`,
  src/scheduler.c), forms: none (a move or a copy, says the bare sentence), `save` (all kinds,
  says nothing), `said <what> <saved>` (the save's sentence; `<saved>` 0, 1, or 2 for
  "nothing was to write"). Answers 0 to 4, or -1 when a move or a copy is under way and
  could not be given up.
- Declarations of the five functions in src/xschem.h.

Changed:
- `xschem_cmds_n()` (src/scheduler.c), the `netlist` branch: one call of
  `door_gives_up_in_hand("Netlist", 0)` after the two teardowns of issue 0263 and before
  `netlist_sel_keep()`; one call of `door_gave_up_say()` after `netlist_sel_back()`; one local.
- `handle_key_press()` (src/callback.c), the Shift-N arm: the same two calls, two locals; the
  `a` arm (Make symbol): `save_schematic()` became `save_schematic_asked()`.
- `xschem_cmds_m()` (src/scheduler.c), the `make_symbol` branch: the same one word.
- `xschem_cmds_h()` (the `hier_psprint` branch) and `xschem_cmds_l()` (the `list_hierarchy`
  branch) (src/scheduler.c): the give-up before the walk and the sentence after it (R3).
- `save()` (src/actions.c): the arm that is not asked a question and is not `fast` calls
  `save_schematic_asked()`.
- `saveas()` (src/actions.c): its write is `save_schematic_asked()`.
- `go_back()` (src/actions.c): the save at the `Yes` of its question is
  `save_schematic_asked()` (one word).
- `ase::with_design_current` (src/ase.tcl): `xschem give_up_under_way` after its "already
  there" return and before its safety gate; the answer -1 refuses the trip (R2).
- `check_and_save` (src/xschem.tcl): `xschem give_up_under_way save` before the checks,
  `xschem give_up_under_way said ...` after the save (R1).
- Comments only: `leave_placement_for()`'s head (src/callback.c) and the `netlist` branch's
  note on issue 0358 (src/scheduler.c).
- src/startup_quiz_bank.tcl: the new question `netlist-or-save-in-mid-move` (topic `Netlist`,
  which had five); the proof of `save-as-failed-keeps-the-name` names the line of `saveas()`
  as it now reads; the explanation of `hier-round-trip-keeps-view` says that the hierarchy
  list and print give a move, a copy or a placement up first (it said they end it).
- Five older suites, rows that said "as before" for these doors (see "The rows").

`u`, `U`, Escape, `abort_operation()`, `move_objects()`, `save_schematic()`, `hier_psprint()`,
the autosave write and the questions of issues 1994 and 1997 are untouched.

## What is built

**The cause** (the look, `/home/analog/gbs15/driver/look9_L.md` F3 and F4): the netlist
drivers `push_undo()` the sheet as the live step of `move_objects()` has it,
`unselect_all(1)` zeroes `xctx->ui_state` so the move's bit goes with neither
`move_objects(END)` nor `move_objects(ABORT)` run, and `pop_undo()` reads that sheet back;
`save_schematic()`'s own `unselect_all(1)` does the same before `write_xschem_file()`.

**The rule** is one function, `door_gives_up_in_hand()`, called where it is known that the
designer asked:

| door | reaches | under way that is given up |
|---|---|---|
| toolbar `Netlist`, key `n`, the menu's `Netlist`, `xschem netlist`, ASE-L's `Netlist and Run`, Netlist > `Recreate`, the campaign (`ase::netlist_in_place`) | `xschem_cmds_n()` | a move, a copy (a placement and a paste by issue 0263, as before, with their own sentence) |
| Shift-N | `handle_key_press()` | the same |
| Ctrl-s, File > `Save`, the toolbar (`save_door`), `xschem save`, the `Yes` of Quit and of the close button (`hierarchy_ask`: `xschem save`) | `save()` -> `save_schematic_asked()` | a move, a copy, a symbol / text / pin in hand, a paste |
| File > `Save as`, Ctrl-Shift-s, `xschem saveas`, Ctrl-s on an untitled sheet | `saveas()` -> `save_schematic_asked()` | the same |
| `Make symbol` (key `a`, `xschem make_symbol`): it saves the sheet first | `save_schematic_asked()` | the same |
| the way up, `Yes` at `Save changes to this cell ...?` | `go_back()` -> `save_schematic_asked()` | a symbol / text / pin in hand, a paste, a copy, a move with the pointer not moved (a move that changed the sheet was put down before the box: card C1) |
| File > `Check and Save` (R1) | `check_and_save` -> `xschem give_up_under_way save` BEFORE the checks | the same as a save, on a sheet with no unsaved edit too |
| the hierarchy list and the hierarchy print (R3) | `xschem_cmds_l()`, `xschem_cmds_h()` | a move, a copy, a symbol / text / pin in hand, a paste |
| an ASE-L trip from one level down | `ase::with_design_current` -> `xschem give_up_under_way` | a move, a copy |

Not doors of the rule (unchanged): `save_schematic()` itself, `xschem save fast`, the
autosave write, the doors of issue 1994 (their `Yes` gives up by issue 1996 already),
`xschem edit_file` (its save runs only with nothing selected), and Quit, the close button and
the way up with a MOVE that changed the sheet (card C1).

**A clean sheet and Ctrl-s:** kept as it was. `save()` writes nothing there, and the move goes
on (rows K4, K5). Card C3b.

**The sentence** is said after the door's work, so that it stands in the status line when the
door is done and says what happened. The forms: `Move given up, as Escape does: the netlist
is made from the sheet as drawn`; `... the file is saved from the sheet as drawn`; `Paste
given up, as Escape does: the file is saved without it; paste or merge it again to place it`
(R4, S4); `... the hierarchy list is made from the sheet as drawn` and, for a paste, `...
the hierarchy list is made without it; paste or merge it again to place it` (R3, S2; the
same with `the hierarchy print`); `... the checks read the sheet as drawn` (Check and Save
with nothing to write, S3); and the bare `Move given up, as Escape does` when the save did
not happen, the netlist directory cannot be written, or the door is ASE-L's trip. No
sentence names a key but Escape (S1).

### The repair pass, ruling by ruling

- **R1, built.** `check_and_save` gives up before `chksave::run`. Measured on the first cut
  (`logs2/m1_after.out`): a move that lays R1's pin on V1's, Check and Save: one finding
  `Net shorted: IN - 0`, status line `Check and Save: 1 error, 0 warnings, saved`. Now
  (`logs2/m2_after.out`, rows C1 to C4): no finding, `Check and Save: 0 errors, 0 warnings,
  saved`, the file byte for byte the one of the sheet as drawn, the sentence once in the
  Command window. The sentence is said after the save (`... said <what> <saved>`) so that
  it says what the file holds; the summary then takes the status line. Chosen: the move is
  given up at Check and Save on a sheet with no unsaved edit too (the checks read the
  sheet), where Ctrl-s leaves it under way.
- **R2, built as a refusal, not by widening the hook.** `xschem give_up_under_way` answers
  -1 when a move's or a copy's bit stands and was not given up (nothing selected), and
  `ase::with_design_current` then returns the error `ase: a placement, a move or a drawing
  is under way in this window; end it or press Esc, then ask again` before it touches
  anything. Why not widen `door_gives_up_in_hand()` to a move with nothing selected:
  `move_objects(ABORT)` works on what is selected and on the gesture's own snapshot; with
  the selection parked it cannot put the block back, and on a sheet the window was taken
  off it puts another sheet's wires in (seen in the first cut's first build). The refusal is
  three lines of Tcl and one C predicate and touches nothing. The reader's `q7.tcl` road on
  the new build (`logs2/q7b_move_after.out`): no signal, the refusal, the sheet as the move
  had it, the hold released gives the move and its selection back, Escape ends it. Rows W6
  to W9.
- **R3, built for both.** The print was driven first (`logs2/m1_after.out`, first cut):
  `xschem hier_psprint <file>` in mid-move left R1 at `240 30`, 8 wires, one undo step more,
  like the list. Both branches now give up with `all` set (they have no teardown of issue
  0263's kind, and a symbol in hand became an instance of the sheet: the listed defect of
  the suite of issue 1916). Rows L (list and print by move, copy, symbol in hand).
- **R4, built; reworded in the last pass (S4).** Measured first (`logs2/m1_after.out`):
  after a paste given up at Ctrl-s, a paste puts the block on the pointer again and a click
  puts it down, after a copy and after a cut alike; `u` brings a CUT block back where it was
  cut from, and takes the own edit back after a copy. `door_save_tail()`; rows P (the
  sentence, the file, the paste again, the click), and the rows H, U and C4 read the
  sentence.
- **R5, NOT built, left in Limits: it is not small.** The hook knows a symbol, a text or a
  paste in hand only when it gives them up (`all`). Tried (`logs2/q1_cut_after.out` against
  `logs2/q1_cut_before.out`): given up as Escape gives it up before the trip, a block that
  was CUT and is in hand is off the sheet when the trip is back, where Before the trip
  brings it back where it was cut from, and `u` does not work after a trip (C2). That is a
  change of behaviour the ruling forbids. A sentence without the give-up needs its own
  detection, a wording of its own (not "as Escape does": for a cut block it is not) and a
  place after the trip's refusals. Taken out again; the trip gives up a move or a copy
  only, and what else is in hand is dropped as before with nothing said
  (`logs2/q1b_cut_after.out`, `q1b_symbol_after.out`: as Before).
- **R6, papers and the drive.** Results > `Highlight Non-Converged Nodes`
  (`ase::ui::conv_highlight_door`) from an edited block in mid-move, a real session on the
  display arm, the two readers of the log answered by stand-ins as the suite of issue 1933
  does (`m3.tcl`, `logs2/m3_move_{before,after}.out`): Before (`/home/analog/gopw`) `FATAL:
  signal 11`; this copy: the door answers, `Status: Ready`, the block as before the move
  with its edit, R1 selected, `Move given up, as Escape does` once. After is clean, nothing
  to repair; rows W1 to W5 hold the trip. The issue file, this receipt, the comment in
  `ase::with_design_current` and WIRING.md now say where the crash was (a trip from a block
  WITH an unsaved edit and a move under way: that door; not the netlist's doors, not Find).

### The last small pass, ruling by ruling

- **S1.** The papers and card C3c say Edit > `Cut`: in the user's form `.drw <Control-x>` is
  `cadence::descend_into_inst` (`logs3/card_keys.txt`). Every key the cards name was read in
  the user's settings copy: Escape, `m`, `w`, `u`, `n`, Ctrl-s, Ctrl-v and Ctrl-c have no
  binding over the editor's own; `e` opens the Descend form (`hi_descend`); Ctrl-e is
  `cadence::return_one_level`; Edit > `Cut` (no key), Edit > `Paste` (Ctrl+V), File >
  `Merge` (B), Simulation > `Changelog from current hierarchy`, File > Image export >
  `Hierarchical PDF/PS Export` are there; Edit > `Make Editable` is the Edit menu's entry
  on a read-only sheet (`Make Read Only` on an editable one). Every card was typed once
  more as written at 1920x1080 (`cards.tcl`, `logs3/card_*.txt`): C1, C3a (and with `n`),
  C3b, C3c (and its `u` variant), C3d (and its `u` variant) hold to the letter; C2's steps
  1, 2 and 4 hold, its step 3 was not driven from the start line. The sentences the product
  prints name no key but Escape after S4.
- **S2.** The wider R3 stays. The list and the print say, for a paste in hand, `Paste given
  up, as Escape does: the hierarchy list is made without it; paste or merge it again to
  place it` (`the hierarchy print` at the print). New rows L for a text, a paste after a
  copy and a paste after a cut at both doors: the sheet, the sheets the list names (one
  less with the block cut), the sentence, and that a paste again and a click put the block
  on the sheet. Issue 1916's file says what its group G asserts since issue 2028; issue
  2028's file has the table of what each thing in hand did before and does now (the cut
  block: before, back where it was cut from; now, off the sheet, in the clipboard, `u`
  brings it back) and Open 7; card C3d.
- **S3.** `check_and_save` reads the `*` after the give-up and before the save; with no
  unsaved edit it hands 2 to `... said`, and the sentence is `Move given up, as Escape does:
  the checks read the sheet as drawn`. Rows C5 to C7 (the file's bytes and time unchanged).
- **S4.** ONE wording, no key: `...: the file is saved without it; paste or merge it again
  to place it`. Rows P follow it; new rows P-merge (a block merged from a file in hand,
  Ctrl-s: the sentence, no line of the block in the file, a merge again and a click put it
  on the sheet).
- **S5.** The explanation of `hier-round-trip-keeps-view` ends `... a move, a copy, a
  placement or a paste under way they give up first.` (396 characters); nothing is said of
  a drawing.

**Seen in the user's form** (first cut; the look's probes run again on this copy,
`sc/t3.tcl`, `t3e.tcl`, `t9.tcl`; records `logs/t3_*.txt`, `logs/t3e.txt`, `logs/t9_*.txt`):
the user's start line on a scratch copy of the bandgap bench, an own edit, `x1` clicked, `m`,
the pointer moved 40,30, then ASE-L `Netlist and Run`, the toolbar button, `n`, Shift-N,
Ctrl-s, File > `Save`: `x1` back at its place, the netlist 188 lines against 188 with none
different, the file with `x1` at `450 -460`; at 1366x768 the sentence needs 535 pixels in a
label 874 wide; the Command window has it once. File > `Quit Xschem`, `Yes`, with a paste in
hand: the file holds the sheet as drawn. The repair pass was driven on the test bench and
with a real session on the display arm, not from the user's start line.

## The rows and how each was seen red

Suite `tests/headless/test_netlist_or_save_gives_up_a_move_2028.tcl`, registered in `hcases`
and `dcases` before `test_no_untitled_litter`.

First cut (groups N, S, H, K, E, U, W1 to W5): red on a build of `HEAD`'s three C files
(`logs/red3_full_nogui.out`: 362 rows FAIL, then `FATAL: signal 11` in group W after W0); the
second reader ran the suite on the Before tree: 366 FAIL, then the same signal.

Repair pass:
- C1 to C3 (R1): seen red by probe on the first cut's build (`logs2/m1_after.out`: one
  finding, `1 error`). C4 (a paste at Check and Save): the first cut said the other sentence.
- P-copy.1, P-cut.1 (R4): the first cut said `... the file is saved from the sheet as
  drawn` (`logs2/m1_after.out`). P.2 to P.4 hold on both (they are what the sentence leans
  on).
- L (R3): red by probe on the first cut's build (`logs2/m1_after.out`: the sheet not as
  drawn after the list and after the print, nothing said, nothing selected). The symbol in
  hand: the old rows of the suite of issue 1916 asserted that it stays.
- W6 to W9 (R2): the first cut died there (the reader's `q7` logs, 3 of 3).
- The rows H-paste and U-paste read the new sentence of R4.

Last pass (seen red on the repair pass's build by the closing read's probes, `q9` to `q11`
in `/home/analog/gbs15/R10/Av/logs/`):
- C5 to C7 (S3): that build said `... the file is saved from the sheet as drawn` on a sheet
  where nothing was written.
- P-copy.1, P-cut.1, P-merge.1 (S4): that build said `... Ctrl-v pastes it again`, also
  for a merged block, where Ctrl-v pastes something else.
- L-list and L-print by text, copy, cut (S2): the `.3` rows of the two pastes were red (the
  sentence did not say that the list is made without the block nor how to place it again);
  `.1`, `.2` and `.4` hold on that build (they are what the sentence leans on).

Rows of older suites that said "as before" and now say the rule:
- `test_netlist_keeps_selection_1923`: three rows (a current-level netlist, a hierarchical
  netlist, Netlist > `Recreate` in mid-move).
- `test_drag_abort_backup_1716`: O4 joins O2 and O3; O7 also reads that the pin is back.
- `test_paste_in_hand_writes_nothing_2005`: V2.
- `test_placement_preview_doors`: F12.
- `test_walks_leave_window_1916` (repair pass): the four rows of group G, the list and the
  print with a placement or a move under way. They asserted "the gesture is ended with
  nothing selected" and, for a placement, "the instance STAYS on the sheet (the listed
  defect ...). The day the walk takes it away this row is the one to change"; they now
  assert the give-up: the instance is not on the sheet, what a move held is still selected.

## What was run

After the repair pass, every suite the first cut ran, once per arm, through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, one at a time at
`nice -n 15 ionice -c 3`, the load read before each start (it never stood above 14: no wait).
Verdict lines: `/home/analog/gbs15/R10/A/logs2/fences_nogui.out` and `fences_disp.out`.

- This item's suite: `--nogui` ALL PASS (819 checks); display ALL PASS (816 checks, one
  `skip:` line: K10 to K12 need no display); once more with `--logdir`: ALL PASS (816).
- The fences, ALL PASS on both arms (checks `--nogui` / display): `test_startup_quiz`
  (502 / 587), `test_issue_stamp` (102 / 102), `test_home_isolation` (123 / 123),
  `test_no_untitled_litter` (21 / 21), `test_wave_grid` (514 / 768),
  `test_ase_saved_results_1705` (79 / 92), `test_registered_banner_1626` (10 / 10),
  `test_selflog_grep_guard` (391 / 391).
  `test_startup_quiz` was red once on each arm in this pass, row A9 (the explanation of
  `hier-round-trip-keeps-view` was over its budget of 420 characters after my edit, 451 and
  then 426); it was shortened to 407 and the suite run again on both arms: green.
- The family, ALL PASS on both arms: `test_walks_leave_window_1916` (151 / 212),
  `test_netlist_keeps_selection_1923` (146 / 159),
  `test_paste_in_hand_writes_nothing_2005` (97 / 100), `test_drag_abort_backup_1716`
  (74 / 112), `test_placement_preview_doors` (210 / 212),
  `test_click_leaves_nothing_1976` (63 / 63), `test_given_up_leaves_no_step_1977`
  (152 / 181), `test_fluid_capture_1817`, `test_discard_removes_autosave_1980` (17 / 41),
  `test_doors_ask_before_sheet_goes_1994` (3 / 94), `test_text_placed_alone_2006` (39 / 42),
  `test_u_steps_a_wire_run_2007` (144 / 144),
  `test_in_hand_given_up_when_sheet_replaced_1996` (17 / 35),
  `test_xschem_save_answers_1993` (17 / 17), `test_save_written_beside_and_renamed_1974`
  (38 / 46), `test_other_writes_say_it_1975` (16 / 18), `test_edited_sheets_say_it_1950`
  (12 / 33), `test_close_button_quits_1997` (0 / 15), `test_quit_asks_again_1998` (11 / 34),
  `test_level_file_of_another_session_1999` (57 / 87),
  `test_in_hand_not_written_at_the_way_down_1956` (53 / 57),
  `test_op_values_marked_after_edit_1962` (25 / 37), `test_netlist_holds_window_1924`
  (17 / 133), `test_netlist_unworked_line_said_1989` (19 / 26),
  `test_netlist_lacks_said_at_run_end_2011` (4 / 15), and for `src/ase.tcl`:
  `test_ase_way_home_is_asked_1957` (24 / 29), `test_ase_netlist_in_block_unsaved_1935`
  (29 / 33), `test_ase_netlist_refused_in_edited_block_1937` (22 / 25),
  `test_ase_op_cards_on_edited_bench_1938` (26 / 28), `test_ase_core` (696 / 696).
- One arm only, by their own self-skip: `test_drag_keeps_selection` (14),
  `test_fluid_editing` (28), `test_statusmsg_hold_0248` (7) on the display arm;
  `test_placement_wire_gate` (189) without a display.
- Not run: the full regression (the driver's); `test_ciw_autocomplete` (not registered;
  it does not run under these launchers).
- Probes of this pass, one xschem at a time: `m1`, `m2`, `m3` (both builds), the reader's
  `q1` and `q7` (`logs2/`). One run on the Before tree left a scratch folder under its
  `tests/headless/.scratch/` (the run died with signal 11): removed. Nothing else was
  written in `/home/analog/gopw`.
- `sh /home/analog/gbs15/R10/snap.sh A 2` was run from the copy after the last change.

After the last small pass (S1 to S5), the suites it touches, once per arm, one at a time,
the load read before each start (never above 14: no wait); verdict lines
`/home/analog/gbs15/R10/A/logs2/fences_nogui.out` and `fences_disp.out` (the repair pass's
are beside them as `*_pass2.out`): this item's suite ALL PASS 847 / 844 (display: one
`skip:` line) and once with `--logdir` ALL PASS (844); `test_walks_leave_window_1916`
151 / 212; `test_check_and_save` 15 / 21; `test_startup_quiz` 502 / 587; `test_issue_stamp`
102 / 102. The cards typed in the user's form: ten starts, one at a time
(`logs3/card_*.txt`). `sh /home/analog/gbs15/R10/snap.sh A 3` was run after the last change.
The other suites of the first cut were not run again in this pass (it changed two
sentences, one status value and rows).

`git status --short` at hand-back:

```
 M doc/claude/WIRING.md
 M doc/claude/issues/1916-a-hierarchy-walk-and-netlist-and-run-leave-the-design-window-as-they-found-it.md
 M src/actions.c
 M src/ase.tcl
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_drag_abort_backup_1716.tcl
 M tests/headless/test_netlist_keeps_selection_1923.tcl
 M tests/headless/test_paste_in_hand_writes_nothing_2005.tcl
 M tests/headless/test_placement_preview_doors.tcl
 M tests/headless/test_walks_leave_window_1916.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2028-a-netlist-or-a-save-gives-up-a-move-under-way-first.md
?? doc/claude/left_1915_batch/receipts/R10-A-fix.md
?? tests/headless/test_netlist_or_save_gives_up_a_move_2028.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.)

## What changed that nobody asked for

- Every `xschem netlist` gives a move or a copy up, whoever calls it (the cell view
  machinery `-keep_symbols`, the OP save block; read in the code). ASE-L's Find in design
  does not get there in mid-move: it refuses first, then and now.
- A current-level netlist (Shift-N, `-nohier`) on a flat SPICE sheet used to leave the move
  under way (and netlist the sheet as the move had it); it now gives the move up.
- A netlist asked for with a COPY under way now leaves the device selected (before: nothing
  selected).
- Netlist > `Recreate` and the run asked from a block with NO unsaved edit in mid-move:
  before, the move was dropped with nothing said and nothing selected; now the device stays
  selected and the sentence is said. The sheet is the same.
- `Make symbol` and the way up's `Yes` give up what is in hand before their save.
- The hierarchy list and print give up a symbol, a text or a paste in hand too. Before: the
  symbol (the text, the copy) became an object of the sheet, and a block that was CUT and
  was in hand was put back where it was cut from, so that the list named its cell. Now the
  cut block is off the sheet, as Escape leaves it, and the list is made without it; the
  clipboard has it, a paste places it again, `u` brings it back where it was cut from.
  Ruled to stay (S2); card C3d.
- Check and Save gives a move up on a sheet with no unsaved edit (Ctrl-s there does not).
- A paste given up at a save says another sentence than the first cut's.
- A new command `xschem give_up_under_way` with three forms.

## Neighbouring states tried

- A block one level down, the netlist asked there; a second tab (the move in the other tab
  goes on); the autosave off; memory undo; fluid editing off; `escape_deselects` on;
  several things selected; a sheet with no unsaved edit; a save that fails (first cut:
  `logs/p2.out`, rows).
- ASE-L's trip from an edited block with a move, a copy, a drag with the button held, a
  wire begun, a symbol, a text, a paste after a copy, a paste after a cut in hand (the
  reader's `q1.tcl` on the new build, `logs2/q1*_after.out`): a move, a copy and a drag are
  given up with the sentence; the others as Before.
- The trip asked with the selection parked (`q7.tcl`), a move and a copy: refused.
- A drag with the button held and `n`, and with Ctrl-s: tried by the second reader, clean.
- Not tried: a read-only sheet (no move can start there), a second ASE-L session window, a
  campaign under way, the other netlist formats.

## Gaps I know of

- The suites the brief names as `test_placing_1811`, `test_placing_1801_1803`,
  `test_placing_1797_1799` and `test_gesture_1793_1794` are not in this tree.
- The repair pass's doors (Check and Save, the hierarchy list and print) were not driven
  from the user's start line, and the print not through its file selector (the command
  with a file name).
- The sentence of a print whose file selector is given up says `the hierarchy print is
  made ...` though no file was made (the walk did read the sheet as drawn); as a netlist
  that could not write its file says of the netlist.
- The hierarchy print was driven by its command with a file name; its menu entry (File >
  Image export > `Hierarchical PDF/PS Export`) and its pages were not.
- Card C2's step 3 (the highlight door after a run that did not converge) was not driven
  from the user's start line.
- `test_ciw_autocomplete` (not registered) does not run under the launchers.
- The sentence on the user's own Windows X server was not looked at.
- The emergency-save folders that crashing runs on the Before builds left under `/tmp`
  (the reader's eight and mine) are not removed: they cannot be told from other sessions'
  beyond doubt.

## Findings

### F1 (medium, now card C1): Quit, the close button and the way up with a MOVE under way put it down and save it

Not built (ruled: a card). See C1.

### F2 (grave before this item, cured): an ASE-L trip from an edited block in mid-move died

`ase::with_design_current` from a block WITH an unsaved edit and a move under way: `FATAL:
signal 11` on the code before this issue, at the proc (every run) and at the one door that
reaches it, Results > `Highlight Non-Converged Nodes` (driven, `logs2/m3_move_before.out`).
Not at ASE-L's netlist doors (refused from an edited block, issue 1937; from a block with no
unsaved edit the move was dropped silently) and not at Find (refused in mid-move on both
builds). Cured by the give-up before the trip (rows W1 to W5); the parked-selection road is
refused (R2, rows W6 to W9). The cause of the crash itself was not followed.

### F3 (medium, ruled R4, now card C3c): a CUT block in hand at a save is saved as cut

Stays built; the sentence says the file is saved without it and how to place it again.

## Cards (texts for the driver; steps in the form the user types them)

Start for every card, from the root of the tree:
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`

Typed once more as written in the last pass, with the copy of the user's settings, at
1920x1080 (`/home/analog/gbs15/R10/A/logs3/card_*.txt`).

### C1, open card: a move under way at Quit, the close button and the way up

Steps. 1. Click the block `x1`. 2. Press `m` and move the pointer a little; do not click.
3. Press the window's close button (or File > `Quit Xschem`; or, one level down in a block
that can be edited, Ctrl-e).
Today. The block is put down where the pointer is, then the box `Schematic "tb_bandgap.sch"
has unsaved changes. Save changes before quitting?` comes up. `Yes` saves the bench with
`x1` at the new place (measured at the close button at 1366x768, the pointer moved 40,30:
the file holds `490 -430` where it had `450 -460`, and 23 wire lines where there were 12).
`No` drops it, `Cancel` leaves it put down. Since issue 2028 a netlist and a save in the same
state give the move up instead.
Answers. `keep`: as today, the move is put down and the box asks (the rule of issue 1716).
`give up`: the move is given up before the box, as at the netlist and save doors; the box
then asks only about edits made before the move.
Recommended: `give up`. One rule for a move in mid-air at every door, and a `Yes` pressed in
passing no longer writes a block that a stray move of the pointer displaced into the file.
Cost if chosen: it replaces rows L, V, K and R7 of `test_drag_abort_backup_1716`.

### C2, defect card (not this item's cause): `u` after an ASE-L trip from an edited block

Steps. 1. Click the block `x1`, press `e`, and press `OK` in the form `Descend into x1`.
The block opens read-only (the title says so): Edit > `Make Editable`. 2. Draw a wire at an
empty place (`w`, click, click, Escape): the title has its `*`. 3. In the ASE-L window:
Results > `Highlight Non-Converged Nodes`, after a run whose log names nodes that did not
converge (ASE-L then takes the design window to the bench and back; its other doors are
refused from an edited block). 4. Back in the design window, press `u`.
Today (before and after issue 2028). The wire of step 2 stays: `u` takes nothing back, and
the title keeps its `*`. Measured on the test bench by calling the trip
(`ase::with_design_current`) from the edited block with nothing in hand (the reader), and
through the door with a real session and the log's readers answered by stand-ins
(`/home/analog/gbs15/R10/A/logs2/m3_move_after.out`, line `u1`); steps 1, 2 and 4 were typed
in the user's form (with no step 3, `u` takes the wire back, as it should); step 3 was not
driven from the user's start line (it needs a run that does not converge).

### C3a, confirm card: a save in mid-move leaves nothing selected

Steps. 1. Draw a wire at an empty place (`w`, click, click, Escape). 2. Click `x1`, press
`m`, move the pointer. 3. Press Ctrl-s.
You see. `x1` is back in its place and is not selected, the title is clean, and the status
line reads `Move given up, as Escape does: the file is saved from the sheet as drawn`. With
`n` (a netlist) in place of Ctrl-s, `x1` is back in its place and still selected.
Built so because every save unselects; to keep the selection would change every save.

### C3b, confirm card: Ctrl-s on a sheet with no unsaved edit leaves the move under way

Steps. 1. With the bench just opened (no `*`), click `x1`, press `m`, move the pointer.
2. Press Ctrl-s.
You see. Nothing is written and nothing is said; `x1` is still on the pointer. Escape gives
the move up, a click puts it down. (File > `Check and Save` in the same state gives the move
up, because its checks read the sheet.)
Built so because it is the least change and writes nothing.

### C3c, confirm card: a cut block in hand at a save is saved as cut, and the sentence says how to place it again

Steps. 1. Draw a wire at an empty place (`w`, click, click, Escape). 2. Click the source
`V1`, choose Edit > `Cut`, then press Ctrl-v: the device is on the pointer. Move the
pointer; do not click. 3. Press Ctrl-s.
You see. The device is off the sheet, the title is clean, and the status line reads `Paste
given up, as Escape does: the file is saved without it; paste or merge it again to place
it`. The saved file has no line of the device. Ctrl-v puts it on the pointer again and a
click puts it down (the title then has its `*`); `u` in place of Ctrl-v brings it back where
it was cut from. After Edit > `Copy` in place of the cut the sentence is the same, and the
original is in the file. (In your key set Ctrl-x is not the cut: it goes down into a block.)
Built so because the cut is a finished edit of yours and Escape leaves the same sheet.

### C3d, confirm card: the hierarchy list and print give up a thing in hand of any kind

Steps. 1. Draw a wire at an empty place (`w`, click, click, Escape). 2. Click the block
`x1`, choose Edit > `Cut`, then press Ctrl-v: the block is on the pointer. Move the pointer;
do not click. 3. Choose Simulation > `Changelog from current hierarchy`.
You see. The list names the bench alone (`tb_bandgap.sch`): the block is off the sheet, and
the status line reads `Paste given up, as Escape does: the hierarchy list is made without
it; paste or merge it again to place it`. Ctrl-v puts the block on the pointer again and a
click puts it down; `u` in place of Ctrl-v brings it back where it was cut from.
Before issue 2028 the list put the cut block back where it was cut from and named its
sheets. With `m` in place of the cut and the paste, the block goes back to its place, stays
selected, and the sentence is `Move given up, as Escape does: the hierarchy list is made
from the sheet as drawn`; a symbol or a text in hand is taken off (before: it stayed on the
sheet as an object nobody placed). File > Image export > `Hierarchical PDF/PS Export` does
the same with `the hierarchy print` in the sentence.
Built so because it is one rule at every door that reads the sheet back: what is in hand is
given up first, as at a netlist and a save.

## What the driver must decide

1. C1 (open card): `keep` or `give up` at Quit, the close button and the way up.
2. C2 (defect card) and C3a to C3d (confirm cards): the texts above, typed as written.
3. R5 stays unbuilt (a cut block in hand at an ASE-L trip is left to the trip, no sentence).
4. S4's wording names no key (`paste or merge it again to place it`), by the ruling's own
   example; Edit > `Paste` and File > `Merge` are the entries.

## For a join: the ONE function a door calls

- A door in C whose `Yes` (or whose key) SAVES the sheet calls
  **`save_schematic_asked(name)`** (src/actions.c) in place of `save_schematic(name, 0)`. A
  door that saves through `save(0, 0)`, `xschem save`, `saveas()` or `xschem saveas` needs
  nothing: it is in already. A door that asks through `save(1, ...)` gives up at its `Yes`
  by issue 1996 (`give_up_in_hand()`), as before.
- A door that needs the give-up WITHOUT a save (it reads the sheet back, or leaves it) calls
  `door_gives_up_in_hand(what, all)` and, when its work is done, `door_gave_up_say(gave,
  how)` (src/callback.c); from Tcl, `xschem give_up_under_way` (a move or a copy; -1 means
  "leave the sheet alone") or, before checks that end in a save, `xschem give_up_under_way
  save` and afterwards `xschem give_up_under_way said <what> <saved>`.

Neighbours of the round that runs beside this one, whose code this item leaves alone: item
G (what `u` does with a line or a shape begun: this item gives up neither, at any door);
item H (what a way down does with a thing in hand: this item touches the way UP's `Yes` in
`go_back()` and ASE-L's trip, not `descend_schematic()`); items B, C and J (doors whose
`Yes` saves: a typed `xschem reload` / `clear`, the `Save as` form on a sheet never saved,
the close button on a tab): see the function above.

`doc/claude/issues/NUMBERING.md` is not changed (the driver reserves the number).
