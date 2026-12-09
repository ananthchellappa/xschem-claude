# R10-H: the undo list across a look into a block: kept when the block is as it was (issue 2047), `u` says why when it was given up (issue 2048), a thing in hand costs its one step (issue 2049)

Tenth round, item H, 8 December 2026 (19:36 to 19:55: reading, the C and the suites
written with nothing started, before the file GO stood; 23:19 to 23:58: built, run and
written up). Copy
`/home/analog/g10h`, a linked worktree at `70c93099c`, nothing committed. Probes and logs:
`/home/analog/gbs15/R10/H/` (`sc/` the scripts, `logs/` what they printed, `p1/xschem` the
binary of the copy before the change, `p2/xschem` the binary as it was handed to the second
reader, `start.sh` the user's start line on the scratch workarea `wa/`, `typed.sh` a card's
terminal lines run as typed in a throwaway HOME). A repair pass followed the second reader
(`/home/analog/gbs15/driver/verify10_H.md`) and the rulings
(`/home/analog/gbs15/R10/rulings10_H.md`): see the section "Repair pass" near the end; the
join section and the cards are that pass's. A last pass of papers and cards only followed
the closing read (`/home/analog/gbs15/driver/verify10_H2.md`,
`/home/analog/gbs15/R10/rulings10_H2.md`): the section "Last pass" at the end. The code and
the suites are the repair pass's. The three issue numbers 2047, 2048 and 2049 are used.

## The procs and C functions changed or added, by full name

No Tcl proc is changed or added. C (the first cut; the repair pass added
`undo_park_other_level()` in `src/save.c`, two lines in `run_core()` and one declaration:
see the section "Repair pass"):

`src/save.c`
- `undo_park_leave()` changed. Issue 2047: "changed below" is the stamp of the file opened
  below against the one of the way down, and no longer the block's `*` or the steps on its
  list (the old rule stays where the way down opened no file). Issue 2048: notes why the
  list does not come back. Empties the steps of the sheet below wherever the level's own
  list does not come back.
- `undo_park_back()` changed: hands the reason to `undo_park_gone()`; empties the window's
  list in its arm "the sheet came back otherwise".
- `undo_park_level()` changed. Issue 2049: takes the one step of a thing in hand back
  (`undo_gesture_drop()`) and goes on to put the list aside. Issue 2048: notes in
  `xctx->undo_why[]` whether the level has a step `u` could take back and what would be said.
- `undo_park_in_hand()` changed (static): answers 1 (a thing a placement or a copy made,
  which the way down's write leaves out), 2 (a move or a copy under way, or a placement the
  writers do not know), 0 (nothing; also a cut block in hand, which is written).
- `undo_park_file_is_sheet()` changed (static): two lines, the sheet is written for the
  comparison without what is in hand, as `write_backup_leaving()` writes it.
- `undo_park_cleared()` changed: one line, takes the note of issue 2048 off.
- `undo_park_drop_all()` changed: the same line, before its early return.
- `undo_park_gone()` NEW (static), `undo_park_say()` NEW, `undo_park_why` NEW (a static).

`src/scheduler.c`
- `run_core()` changed: one line in its `undo` arm, `if(redo == 0) undo_park_say();`, right
  before `pop_undo_keep_selection(redo, set_modify);`.

`src/xschem.h`
- `Xschem_ctx.undo_why[CADMAXHIER]`, `Xschem_ctx.undo_gone`, `Xschem_ctx.undo_gone_cell[]`
  NEW (after `undo_level`); `UNDO_WHY_KEPT` to `UNDO_WHY_KIND` (six defines) and the
  declaration of `undo_park_say()` NEW (after `undo_park_emergency()`).

NOT touched in this round: `go_back()`, `descend_schematic()`, `descend_symbol()`,
`pop_undo()`, `mem_pop_undo()`, `push_undo()`, `mem_push_undo()`, `in_memory_undo.c`,
`actions.c`, `callback.c`.

Other files: `src/startup_quiz_bank.tcl` (three questions under the new topic `Undo and
blocks`; the `why` of `undo-kept-across-a-look` corrected: "an edit saved below");
`tests/run_regression.tcl` (three lines in each list, before `test_no_untitled_litter`);
`tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl`,
`tests/headless/test_u_says_why_after_a_way_up_2048.tcl`,
`tests/headless/test_in_hand_costs_one_step_2049.tcl` NEW;
`tests/headless/undo_look_helpers_2047.tcl` NEW (the fixture and helpers the three share;
not a suite); `tests/headless/test_undo_kept_across_a_look_2008.tcl` (rows B6, B7, D6, F1
and the text of L1 say the new rule); `tests/headless/test_paste_in_hand_writes_nothing_2005.tcl`
(rows J11 and J15 say the new rule); `doc/claude/TEST_LESSONS.md` (one point in section 1:
`u u U` cannot tell an empty undo list from a kept one); the three issue files, and one
paragraph at the head of issue 2008's file that points at them.

## What is built

### "Today" measured first (COMMON.md point 24)

On the copy's build before the change (`p1/xschem`), by the rows of the three suites and by
`sc/p_pin.tcl`:

- Card 2047: right. An edit below taken back with `u`, or given up with `No`, empties the
  bench's list (rows A2, A5, C2, C3, D1 red there).
- Card 2048: right. Nothing is said (rows S1, S3, W1 to W5 red there).
- Card 2049: right for a symbol, a text and a copy after Ctrl-v (rows H1, H2, T1, C1, C2 red
  there), and for a cut block by a typed way down (X2). **Wrong for a pin**: through the
  road of the form `Descend into ...` a pin in hand is written by the way down and comes
  back put down, and the list IS kept, with the pin's step (`logs/p_pin_red.txt`, the same
  on the new build, `logs/p_pin.txt`). Nothing is built there; it is finding F2.

### Issue 2047: what changed

`undo_park_leave()`: the sheet below is what its file holds once the window leaves it, so
the compare is of that file with what it was at the way down (`backup_file_stamp()`:
device, inode, size, time). The same: the list of the sheet above comes back. An edit taken
back with `u`, an edit given up with `No`, a script's way up that drops the edit unasked:
kept. A save below (also of a sheet that is the same as before): the file was written, the
list is empty as before, and every list put aside above goes with it.

Because the list of the level below can now hold steps when the level's own list comes
back or fails to, the steps of the sheet below are emptied in every arm in which the list
does not come back (`undo_park_leave()`, `undo_park_back()`), and replaced by it when it
does (as before: `delete_undo()` of the block's folder, `mem_undo_unpark()`).

**The time of the way up** on the bench of the user's start line (`tb_bandgap`, 25 devices
after a Delete; the block `bandgap`, 101 devices; `xschem go_back` timed inside the session,
forty times, two sessions per binary, alternating; `logs/timing3.txt`):

| | before (`p1/xschem`) | now |
|---|---|---|
| after a clean look, median | 8.4 ms, 8.0 ms | 9.2 ms, 8.2 ms |
| after an edit below taken back, median | 7.6 ms, 8.1 ms | 8.9 ms, 8.4 ms |
| smallest of the forty | 7.4, 7.2 / 6.8, 7.1 ms | 8.1, 7.0 / 7.6, 7.2 ms |

The compare reads no bytes: one `stat` of the block's file, which the way up made already.
After an edit below the new way up also removes the block's own undo folder (it gives the
bench's list back where the old one gave it up). The differences are inside the spread of
a shared machine.

### Issue 2048: what changed

`undo_park_say()`, called for the user's `u`. The sentences as the product prints them
(copied from `logs/pB.txt`, the user's start at 1366x768):

- status line: `Undo: nothing to take back after going down and up: a sheet below, or its file, was changed.`
- Command window: `Undo: nothing to take back on tb_bandgap.sch after going down and up: a sheet below, or its file, was changed. Edits made from now on can be undone.`

The four other reasons (rows W1 to W5 of the suite): `something was in hand at the way
down.`, `this sheet may not be as it was left.`, `it went into an embedded symbol.`, `the
undo was switched while below.` Which code path says which, and why each is true there, is
in the comment of `undo_park_leave()` and in the issue file's table.

Said only while true: the note is put up by the way up (`undo_park_gone()`) only when the
level's list held a step `u` could take back before the way down and did not come back;
it names the sheet; `undo_park_cleared()` and `undo_park_drop_all()` take it off (every
load, reload, new sheet with a cleared list, engine switch, close); `undo_park_say()` says
it only when the sheet shown is the one named and the three numbers of the list are zero.

No cure is named: there is none for a list that is gone. The Command window's form ends
with `Edits made from now on can be undone.`

### Issue 2049: what changed

`undo_park_level()`: a thing in hand that the way down's write leaves out (a symbol, a
text, a copy after Ctrl-v) has its one step taken back by `undo_gesture_drop()` while the
note of that step holds; the list then goes aside as for any look. `u` after the look walks
the edits made before the thing was picked up; what could be redone before still can.
A cut block in hand (it is written and comes back put down) is no longer "in hand that
does not come back": its step is kept at every door. A move or a copy under way at a typed
way down: not kept, as before.

### The rows, and how each was seen red

Red on `p1/xschem` (the copy's own build at `70c93099c`, taken before the first compile of
the change, started with `XSCHEM_SHAREDIR=/home/analog/g10h/src`), with the suites' last
text, both arms (`logs/f1red_*`):

- `test_undo_kept_when_block_is_as_it_was_2047`: `18 FAILED (24 passed)` on both arms: A2,
  A5, A8, C2, C3, C5, D1, E1, F1, each with the undo on disk and in memory. Guards (green on
  both builds): A1, A3, A4, A6, A7, B1, B2, B3 (saved below: empty), C1, C4, C6.
- `test_u_says_why_after_a_way_up_2048`: `16 FAILED (20 passed)` without a display, `19
  FAILED (19 passed)` with one: S1, S3, N3 (issue 2047's case), W1, W2, W3, W4, W5, each
  with both kinds; with a display also S2 (the Command window) and P1 (the short forms met).
  Guards: S4, S5, N1, N2, N4 to N7 (not said). Those two counts were taken before row S3b
  existed; with it: `18 FAILED (20 passed)` and `21 FAILED (19 passed)` (`logs/f2red_*`).
  **S3b** (a quiet walk into the block and back after the trip, the form the annotations
  walk in: `u` still says the sentence): `undo_park_back()` as first written took the note
  off at every way up that had none to give, found on reading it again. Red on that build,
  kept as `p1b/xschem` (`logs/cut1_2048_nogui.txt`: `2 FAILED (36 passed)`, S3b with both
  kinds), and red on `p1/xschem` as S1 is.
- `test_in_hand_costs_one_step_2049`: `16 FAILED (12 passed)` on both arms: H1, H2, H3, H5,
  T1, C1, C2, X2 with both kinds. Guards: H4 (no edit before: nothing lost, nothing said),
  T2 (a pin through the form's road comes back put down with its step), X1 (the cut block
  through the form), M1 (a move under way), L1 (folders).

Rows of older suites that said the old rule and were rewritten: B6, B7, D6, F1 of
`test_undo_kept_across_a_look_2008` (B6 passed under the new rule for the wrong reason, `u u
U` ends on the same sheet either way: it now reads one `u`); J11, J15 of
`test_paste_in_hand_writes_nothing_2005` (red on the new build before the rewrite:
`logs/f1_nogui_test_paste_in_hand_writes_nothing_2005.txt`, `4 FAILED (93 passed)`).

### What ran on the last build, with the verdict lines

(The first cut's runs and counts, kept as they stood. The counts of the last build are in
the section "Repair pass": 58, 38 and 38 checks without a display, 58, 40 and 38 with one.)

Every run through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh`, one at a time, after a read of the load (`sc/run1.sh`,
`sc/final.sh`). On the last build of `src/save.c` (`logs/final_f2.txt`; the 2047 suite once
more after its guard row B1 was made to read one `u`, `logs/f3_*`):

- **Without a display, 21 of 21 runs passed.** The three suites: `ALL PASS (42 checks)`
  (2047), `ALL PASS (38 checks)` (2048), `ALL PASS (28 checks)` (2049). The family:
  `test_undo_kept_across_a_look_2008` (137 checks), `test_last_tab_close_empties_undo_2002`,
  `test_undo_snapshot_checked_1973` (24), `test_given_up_leaves_no_step_1977` (152),
  `test_in_hand_not_written_at_the_way_down_1956` (53),
  `test_paste_in_hand_writes_nothing_2005` (97), `test_way_down_refused_stays_1982` (41),
  `test_mem_undo_header_1914` (20), `test_more_sentences_in_status_line_1988`,
  `test_click_leaves_nothing_1976` (63). The fences: `test_startup_quiz` (504),
  `test_ase_saved_results_1705` (79), `test_ase_simchoice_1395` (31),
  `test_fluid_capture_1817`, `test_no_untitled_litter` (21), `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_registered_banner_1626` (10).
- **With a display, 18 of 18 runs passed.** The three suites: `ALL PASS (42 checks)`, `ALL
  PASS (40 checks)`, `ALL PASS (28 checks)`. The family: 2008 (144 checks), 2002, 1973 (29),
  1977 (181), 1956 (57), 2005 (100), 1982 (48), 1914 (20), 1988, 1976 (63). The fences:
  `test_startup_quiz` (589), `test_ase_saved_results_1705` (92), `test_ase_simchoice_1395`
  (31), `test_fluid_capture_1817`, `test_no_untitled_litter` (21).
- **With the action log on (`--logdir`), 3 of 3**: 42, 40 and 28 checks.
- The two suites of ASE-L's own way home (`logs/extra_f1.txt`):
  `test_ase_way_home_is_asked_1957` `ALL PASS (24 checks)` without a display and `ALL PASS
  (29 checks)` with one; `test_ase_way_home_three_doors_1983` (display only) `ALL PASS (20
  checks)`.
- On `p1/xschem` with the same suite text (`logs/f2red_*`, `logs/f3red_*`): 2047 `18 FAILED
  (24 passed)` on both arms; 2048 `18 FAILED (20 passed)` without a display, `21 FAILED (19
  passed)` with one; 2049 `16 FAILED (12 passed)` on both arms.
- `test_issue_stamp` once more after the last edit of an issue file: `ALL PASS (102
  checks)` (`logs/f3_nogui_test_issue_stamp.txt`).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10h`: `terminators: 2`, `hcases:
  342 entries`, `dcases: 284 entries`, both ending at `test_no_untitled_litter`, no entry
  twice; `quiz: complete=1`, no id twice. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`.
- The build: `nice -n 15 make -C src`, serial; the six `discards 'const' qualifier` warnings
  are on lines older than this round, none is new.
- Waited on the load (above 14) before runs: 12 minutes in all (`logs/waited.txt`). No run
  timed out; none was started twice for a red.

### In the user's form (COMMON.md point 1), both screen sizes

Their start line on a scratch workarea (`start.sh`: a copy of this copy's `sky130A`, a copy
of their settings as the ninth round's `home0`, private Xvfb with openbox, keys and clicks
generated with a pointer place and a time; `sc/p_user.tcl`).

- `logs/pA.txt` (1366x768), `logs/pA1920.txt` (1920x1080), issue 2047: click `V4`, Delete;
  click `x1`, Ctrl-x (`bandgap.sch (read-only)`); Edit > `Make Editable`; click `R1`,
  Delete (100 devices), `u` (101, the title keeps its `*`); Ctrl-e: `Ask Save`, `Schematic
  "bandgap" has unsaved changes.` / `Save changes to this cell before returning to the upper
  level?`, buttons `Yes` `Cancel` `No`, pressed `No`; the bench with 25 devices; `u`: **`V4`
  is back (26)**; Shift-u: gone; `u`: back; `u` again: nothing. Undo folders: 2 while below
  after the edit, 1 after the way up, 0 after the exit.
- `logs/pB.txt` (1366x768), `logs/pB1920.txt` (1920x1080), issue 2048: Delete on `V4`;
  Ctrl-x; Edit > `Make Editable`; Delete on `R1`; File > `Save`; Ctrl-e (no question); `u`:
  nothing changes, the status line and the Command window read the two sentences above (649
  of the line's 874 pixels); `u` again: said again; Shift-u: not said; Delete on `V5`, `u`:
  `V5` back and nothing said; `u`: nothing, nothing said; a second look and `u`: nothing
  said. Undo folders after the exit: 0.
- `logs/pC.txt` (1366x768), issue 2049: Delete on `V4`; click `x1`, Ctrl-c, Ctrl-v, the
  pointer moved (26 devices, a copy `x2` hangs); `e`: the form `Descend into x2`, `OK`: the
  block; Ctrl-e: the bench with 25 devices; `u`: **`V4` is back**; Shift-u: gone; `u`: back;
  `u` again: nothing.
- `logs/pK1.txt` (1366x768), the first cut's card H1 as it was written then, steps 2 to 7
  (its step 7 is the confirm card H-c1 now, and H1 ends at step 6): as `pA`, then the second
  look with Delete, `u`, Ctrl-e and `Yes`: the block is saved (its file in the workarea has
  its 101 devices, `R1` among them); `u` on the bench changes nothing and the status line
  reads the sentence of issue 2048.
- `logs/pK4.txt` (1366x768), a block that was cut and hangs: Delete on `V4`; click `x1`,
  Edit > `Cut` (24 devices), Ctrl-v, the pointer moved (25, the block hangs). By Ctrl-x (the
  key of the way down of the user's key set, no form): the block opens; Ctrl-e: the bench
  with `x1` put down; `u`: `x1` off (24); `u`: `x1` back (the cut undone); `u`: `V4` back
  (26); `u`: nothing. By `e` and `OK` in the form `Descend into x1`: the same four.

In both screen sizes the user's window opens at its saved 1307x1040 and the status line's
lower edge is at y=1120, below the screen (issue 1988, Open 5; finding F1).

### Neighbouring states tried (COMMON.md points 10, 29, 32, 33, 43)

- Both undo kinds: every group of the three suites.
- Several levels, a level between with its own steps, a save two levels down: 2047 C1 to
  C6, 2048 W5. A way down into a symbol: 2047 D1. An embedded symbol: 2048 W4. A way down
  into a new tab: rows T1 to T5 of the 2008 suite (display; as before).
- A script's way up over an edit below: 2047 E1, 2008 F1 and F2.
- The block read-only, as in the user's start (Edit > `Make Editable` first): `pA`, `pB`.
- A step taken and given back below, a netlist below, a reload below: 2008's B3, B4, O5,
  unchanged.
- The close of the last tab from inside a block and a tab closed one level down: 2008's J1
  to J8, T4, and `test_last_tab_close_empties_undo_2002`, both arms.
- No write, no question, no refusal and no wait is added, so the doors of points 30 and 43
  (a file gone or unreadable at that moment, twenty tabs, the disk full) meet nothing new;
  `undo_park_file_is_sheet()` makes its temporary file as before (where it cannot be made
  the list is not kept).
- Something selected before a thing is picked up: a symbol's and a copy's arm drop the
  selection; the filter is `in_hand_begin()`, the one the way down's write uses (issue
  1956's rule for a selection that rides with a text). Not driven with a text by the `t`
  key and a selection riding along.
- NOT tried: a second ASE-L session window, a campaign or `Re-run Point` under way (no code
  of ASE-L is touched); a sheet of a read-only library; the autosave off with an edit
  below.

### What changed that nobody asked for (COMMON.md point 2)

Measured against `p1/xschem`; each is in an issue file.

1. `xschem go_back 2` and `xschem go_back 0` after an edit below (a script's way up, which
   drops the edit unasked): the list of the sheet above comes back; before it was emptied
   (2047 E1; the 2008 suite's F1).
2. A cut block in hand at a typed way down or the key of the way down: the list is kept,
   with the block's step; before it was empty (2049 X2; the 2005 suite's J15).
3. stderr gets the sentence of issue 2048 at each `u` that says it.

### The action log

Nothing new is written to it: a `u` that says the sentence is logged as `xschem undo`, as
any `u`. The three suites ran once with the action log on (`--logdir`): the same counts.

### The files (`git status --short`)

(The first cut's list; the last one is in the section "Repair pass".)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2008-the-undo-list-of-a-sheet-is-kept-across-a-look-into-a-block.md
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_paste_in_hand_writes_nothing_2005.tcl
 M tests/headless/test_undo_kept_across_a_look_2008.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2047-an-edit-below-that-was-taken-back-or-given-up-keeps-the-undo-list-of-the-sheet-above.md
?? doc/claude/issues/2048-u-on-an-undo-list-that-a-way-down-and-up-gave-up-says-why.md
?? doc/claude/issues/2049-something-in-hand-at-the-way-down-costs-its-one-undo-step-only.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-H-fix.md
?? tests/headless/test_in_hand_costs_one_step_2049.tcl
?? tests/headless/test_u_says_why_after_a_way_up_2048.tcl
?? tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl
?? tests/headless/undo_look_helpers_2047.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed over.)

## Join with G and A

The second reader's section "For the join with G and A" (`/home/analog/gbs15/driver/verify10_H.md`)
as it stands, with the repair pass's test in the arm.

G's `undo` arm of `run_core()` and H's lines do not touch the same lines; A changes nothing
in that arm (its `src/scheduler.c` hunks are other verbs; in `go_back()` it changes the `yes`
line only). The merged `undo` arm must read, in this order:

```
undo_only_gave_up = 0;
undo_only_gave_up = 1;
if(leave_shape_draw_for(redo ? "Redo" : "Undo") && redo == 0) return TCL_OK;
undo_only_gave_up = 0;
if(redo == 0 || redo == 1) {
  if(wire_run_step(redo)) return TCL_OK;
  if(!redo && undo_gives_up_wire_or_waiting()) return TCL_OK;
  undo_only_gave_up = !redo && (xctx->ui_state & (STARTMOVE | STARTCOPY)) &&
      !(xctx->ui_state & (STARTMERGE | START_SYMPIN | PLACE_SYMBOL | PLACE_TEXT));
  if(undo_gives_up_gesture(redo ? "Redo" : "Undo")) return TCL_OK;
  undo_only_gave_up = 0;
} else {
  leave_placement_for("Undo");
}
if((redo == 0 || redo == 1) && undo_park_other_level(redo ? "Redo" : "Undo")) return TCL_OK;
if(redo == 0) undo_park_say();
pop_undo_keep_selection(redo, set_modify);
return TCL_OK;
```

and the `redo` arm, which G does not change, ends

```
if(wire_run_step(1)) return TCL_OK;
if(undo_gives_up_gesture("Redo")) return TCL_OK;
if(undo_park_other_level("Redo")) return TCL_OK;
pop_undo_keep_selection(1, 1);
return TCL_OK;
```

H's two lines of the `undo` arm go AFTER G's `if/else` block, `undo_park_other_level()`
first, then `undo_park_say()`, then the pop: there every early `return TCL_OK` is behind
them and `undo_only_gave_up` is 0 on every road that reaches them, so that a press that
only says a sentence of H's (the list was given up; the list is of a sheet above) is logged
`xschem undo` and not as G's comment. G leaves the `redo` arm alone: H's line there goes
before `pop_undo_keep_selection(1, 1)`.
**No row of G's suite or of H's three would catch H's lines placed before G's returns**: G's
rows make no look, so `undo_park_say()` is silent there; H's rows begin no line, shape or
wire. The one check that holds the line is row-less on order: `test_startup_quiz` proves the
text `if(redo == 0) undo_park_say();` is in `src/scheduler.c`.

**JOIN ROWS the merge must add** (they need the merged build; none is in a suite of this
copy):

1. **The order row**, written inside G's suite (`test_u_gives_up_a_line_or_a_shape_2045`),
   on the display arm, run with `--logdir` for its two log lines. A Delete on the bench, a
   look with a change saved below, a line begun as that suite begins one (its helpers
   `begin` and `point`: the line's key and a click; the menu's form `xschem line gui` waits
   for its FIRST click), `u`: G's word in the status line (`Undo: in-progress line
   abandoned`), G's comment in the action log (`# undo: what was begun is given up, no edit
   is taken back`), NO sentence of issue 2048 in the Command window; `u` again: the sentence
   of issue 2048, and `xschem undo` in the action log.
2. **The row of the new untitled sheet** (the reader's `R20-untitled-sheet`,
   `/home/analog/gbs15/R10/Hv/pA.tcl`), as the reader ran it: an untitled sheet with a block
   and one edit; down; a change saved in the block; up; `u` says the sentence (right); the
   clear of File > `Clear Schematic` (`xschem set_modify 0 ; xschem clear force` in the
   row); on the empty new sheet `u` says NOTHING of issue 2048. On this copy alone it says the
   sentence there (the reader's F3; issue 2048's Limits). **Where H's note is taken off:**
   `undo_park_drop_all()` (`src/save.c`: `xctx->undo_gone = 0;`, before its test of
   `undo_park_keep`), which is the first call of `delete_undo()` and of `mem_delete_undo()`;
   and `undo_park_cleared()` (the same line), which `clear_undo()` and `mem_clear_undo()`
   call. Item B (`/home/analog/g10b`, `af019b234`) calls `last_sheet_given_up()` in
   `clear_schematic()`, which is `xctx->delete_undo()`: it reaches `undo_park_drop_all()` on
   both undo kinds. The join checks that B's call still stands in `clear_schematic()`,
   after the clear has happened, and adds the row.

Also at the join:

- **`go_back()` (`src/actions.c`): A, and H's two calls of the ninth round.** A changes the
  line of the answer `yes` (`save_schematic_asked()`). H changes nothing in `go_back()`;
  `undo_park_leave()` stays right after the line that copies the level's name and
  `undo_park_back()` right after the block that loads the sheet (a `return` between them
  calls `undo_park_back()` first). A's `Yes` saves: the block's file is written, the list is
  given up and `u` says `a sheet below, or its file, was changed`.
- **`tests/headless/test_paste_in_hand_writes_nothing_2005.tcl`: A and H.** Rows J11 and J15
  (H) and V2 (A) both stay.
- **`src/xschem.h`: G, A, B and H.** H's fields stand after `Xschem_ctx.undo_level`; its
  defines and two declarations (`undo_park_say()`, `undo_park_other_level()`) after
  `undo_park_emergency()`.
- **`src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`: all.** H's three questions
  stand right after `undo-kept-across-a-look` under a topic of their own (`Undo and
  blocks`), two of them false; H's three registrations are lines of their own before
  `test_no_untitled_litter` in both lists.
- `pop_undo()` and `mem_pop_undo()` (G's ground) are not touched by H: the test of the list's
  level is asked in `run_core()`.
- G's refusal of a typed `xschem add_symbol_pin -place` on a schematic sheet asks
  `typed_load_asks()`: a suite's call is not typed, so row T2 of the 2049 suite and rows P1,
  RD11 to RD13 of the 1956 suite still take a pin in hand. If the join's build refuses them,
  T2 goes (it is a guard for an older thing).
- After the join: the suites of issues 2008, 2028, 2031, 2045, 2047, 2048, 2049, 2005 and
  1956 on both arms.

## Cards

Each card was run AS TYPED at 1366x768 (`typed.sh`: the card's three terminal lines run
verbatim in a shell whose HOME is a throwaway copy of the user's settings, then clicks, the
user's keys, menu entries by their labels and lines typed in the Command window;
`sc/cards2.tcl`; logs `logs/card_H1.txt`, `card_Hc1.txt`, `card_H2.txt`, `card_H3.txt`,
`card_H4.txt`, `card_D1.txt`), the step to leave included: xschem ended with 0 each time, no
recent list was written, the tree's `sky130A` was untouched and held no autosave file. In
this start the schematic window opens at its saved size and its status line lies below the
screen's edge at 1366x768; where a card reads a sentence it reads it in the Command window
(the window whose title begins `xschem CIW`), which is in view.

### H1 (issue 2047): a change in a block that is taken back with `u`, or given up with `No`, keeps the bench's undo list

What it does now: after a way down and up the bench's undo list is kept when the block's
file is as it was at the way down, also after a change in the block that was taken back
with `u` or given up with `No`. Before: any change in the block emptied the bench's list.
Steps:
1. In a second terminal `cd` to the root of the tree, then type these three lines (if
   `~/r10try_wa` is left from another card: `rm -r ~/r10try_wa` first):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   xschem opens the copy's bench (18 MB copied). If the Tip of the day comes up, press its
   `Close`.
2. Click the source `V4` and press Delete: the title reads `tb_bandgap.sch*`.
3. Click the block `x1` and press Ctrl-x: the block opens, `bandgap.sch (read-only)`. Edit >
   `Make Editable`: the title reads `bandgap.sch`.
4. Click the device `R1` and press Delete, then press `u`: `R1` is back; the title reads
   `bandgap.sch*`.
5. Press Ctrl-e: `Ask Save` reads `Schematic "bandgap" has unsaved changes.` / `Save changes
   to this cell before returning to the upper level?`. Press `No`: the bench, without `V4`.
6. Press `u`: `V4` is back. Press Shift-u: `V4` is gone again. (Before: neither changed
   anything.)
7. To leave: File > `Quit Xschem`, `No` at `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before quitting?`: xschem ends. In the second terminal: `rm -r ~/r10try_wa`.
What these steps write, as typed: in `~/r10try_wa` the bench's autosave file while xschem
runs (the copy is file for file the tree's `sky130A` afterwards); in the settings the
window's place alone (`~/.xschem/geometry`).

### H2 (issue 2048): `u` on a list that a way down and up gave up says why, every time it is pressed

What it does now: one sentence, the short form in the schematic window's status line and
the whole of it in the Command window; five reasons, each said only where it is the case;
said again at every `u` while nothing was put on the list; not at Shift-u. Before: nothing
was said. The other way for the choice: say it once.
Steps:
1. In a second terminal `cd` to the root of the tree, then type these three lines (if
   `~/r10try_wa` is left from another card: `rm -r ~/r10try_wa` first):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   xschem opens the copy's bench (18 MB copied). If the Tip of the day comes up, press its
   `Close`.
2. Click the source `V4` and press Delete.
3. Click the block `x1` and press Ctrl-x. Edit > `Make Editable`. Click the device `R1` and
   press Delete. File > `Save`: the title reads `bandgap.sch`.
4. Press Ctrl-e: the bench (nothing is asked), without `V4`.
5. Press `u`: nothing changes. Bring the Command window to the front (its title begins
   `xschem CIW`): its last line but one reads `Undo: nothing to take back on tb_bandgap.sch
   after going down and up: a sheet below, or its file, was changed. Edits made from now on
   can be undone.` (its last line is `xschem undo`, the key's own record). The schematic
   window's status line reads the short form, `Undo: nothing to take back after going down
   and up: a sheet below, or its file, was changed.`; in this start it is below the screen's
   edge.
6. Click the schematic window's title bar, move the pointer into the sheet and press `u`
   again: the same line once more in the Command window.
7. Click the source `V5` and press Delete, then press `u`: `V5` is back and no new sentence
   comes. Press `u` again: nothing changes, and the Command window's last two lines are
   `xschem undo` twice.
8. To leave: File > `Quit Xschem`, `No` at `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before quitting?`: xschem ends. In the second terminal: `rm -r ~/r10try_wa`.
What these steps write, as typed: in `~/r10try_wa` the block's file without `R1` (step 3)
and the bench's autosave file while xschem runs; in the settings the window's place alone.

### H3 (issue 2049): a symbol that hangs on the pointer at the way down costs its one step

What it does now: the symbol in hand is given up by the way down (as before), its one undo
step is taken back with it, and the edits made before it are still on the list. A copy
that hangs after Ctrl-c, Ctrl-v does the same (rows C1, C2 and I4, I5 of
`test_in_hand_costs_one_step_2049`, row J11 of `test_paste_in_hand_writes_nothing_2005`);
the card takes a symbol because a copy would replace xschem's clipboard file. The user's
menu bar has no entry that takes a symbol in hand (the sheet's context menu has `Insert
symbol`, the keys are Ins and Shift-I, each through the chooser, which was not rehearsed),
so the symbol is taken by a line typed in the Command window. Before: `u` after the look
did nothing.
Steps:
1. In a second terminal `cd` to the root of the tree, then type these three lines (if
   `~/r10try_wa` is left from another card: `rm -r ~/r10try_wa` first):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   xschem opens the copy's bench (18 MB copied). If the Tip of the day comes up, press its
   `Close`.
2. Click the source `V4` and press Delete.
3. Bring the Command window to the front (its title begins `xschem CIW`), type
   `xschem place_symbol sky130_tests_ase/bandgap` in its entry and press Enter: the
   keyboard is still on the Command window. Click the schematic window's TITLE BAR: that
   gives the keyboard back to the sheet (a click IN the sheet would put the symbol down).
   Move the pointer into the sheet: a second block symbol hangs on it.
4. With the pointer in the sheet press Ctrl-x: the block opens, `bandgap.sch (read-only)`
   (the way down goes into the symbol in hand).
5. Press Ctrl-e: the bench, without `V4` and without the second block.
6. Press `u`: `V4` is back. Press Shift-u: gone again. Press `u`: back. Press `u` again:
   nothing changes.
7. To leave: File > `Quit Xschem`, `No` at `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before quitting?`: xschem ends. In the second terminal: `rm -r ~/r10try_wa`.
What these steps write, as typed: in `~/r10try_wa` the bench's autosave file while xschem
runs; in the settings the window's place alone (the clipboard file is as it was: the run
read its size and sum before and after).

### H4, the confirm card H-c2 (issue 2049, ruling R4): a block that was cut and hangs keeps its step at the key of the way down too

This card replaces what you last copied or cut in xschem (`~/.xschem/.clipboard.sch`).
What it does now: a cut block that hangs on the pointer comes back from a look put down,
at the place it was cut from (as before), and the undo list comes back with it at every
door: `u` takes the block off, `u` again undoes the cut, the next `u` takes back the edit
before. Before: so through the form `Descend into ...` only; by Ctrl-x the list was empty.
The card's words were "take the one step back"; for a cut block that would leave a block on
the sheet that no `u` takes off, so its step is kept (ruled so under the delegation of 8
December). The other way: give the cut block up like a copy (the block would be lost).
Steps:
1. In a second terminal `cd` to the root of the tree, then type these three lines (if
   `~/r10try_wa` is left from another card: `rm -r ~/r10try_wa` first):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   xschem opens the copy's bench (18 MB copied). If the Tip of the day comes up, press its
   `Close`.
2. Click the source `V4` and press Delete.
3. Click the block `x1`. Edit > `Cut`: the block is gone. Press Ctrl-v and move the
   pointer: the block hangs on it.
4. Press Ctrl-x: the block opens, `bandgap.sch (read-only)`.
5. Press Ctrl-e: the bench; `x1` is on the sheet, put down where it was cut from.
6. Press `u`: `x1` is gone. Press `u`: `x1` is back. Press `u`: `V4` is back. Press `u`
   again: nothing changes.
7. To leave: File > `Quit Xschem`, `No` at `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before quitting?`: xschem ends. In the second terminal: `rm -r ~/r10try_wa`.
What these steps write, as typed: in `~/r10try_wa` the bench's autosave file while xschem
runs; in the settings the window's place and the clipboard file (the cut block's 144 bytes
in place of what it held).

### Confirm H-c1 (issue 2047, ruling R2): after `u` in the block, `No` at the way up keeps the bench's list and `Yes` empties it

What it does now: a change in the block that was taken back with `u` still leaves the
block's `*`, so Ctrl-e asks `Save changes?`. `No` keeps the bench's undo list (card H1).
`Yes` writes the block's file, and the list of the sheets above is given up whenever a
file below was written: `u` on the bench then does nothing and says why. Ruled as built
under the delegation of 8 December. The other ways: read the block's bytes (the second
reader measured that it would not help at the first such save of a file that is not in the
editor's present form), or count a block whose every step was taken back as having nothing
to save.
Steps:
1. In a second terminal `cd` to the root of the tree, then type these three lines (if
   `~/r10try_wa` is left from another card: `rm -r ~/r10try_wa` first):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   xschem opens the copy's bench (18 MB copied). If the Tip of the day comes up, press its
   `Close`.
2. Click the source `V4` and press Delete.
3. Click the block `x1` and press Ctrl-x. Edit > `Make Editable`: the title reads
   `bandgap.sch`.
4. Click the device `R1` and press Delete, then press `u`: `R1` is back; the title reads
   `bandgap.sch*`.
5. Press Ctrl-e: `Ask Save` reads `Schematic "bandgap" has unsaved changes.` / `Save changes
   to this cell before returning to the upper level?`. Press `Yes`: the bench, without
   `V4`.
6. Press `u`: nothing changes. Bring the Command window to the front (its title begins
   `xschem CIW`): its last line but one reads `Undo: nothing to take back on tb_bandgap.sch
   after going down and up: a sheet below, or its file, was changed. Edits made from now on
   can be undone.`
7. To leave: File > `Quit Xschem`, `No` at `Schematic "tb_bandgap.sch" has unsaved changes.`
   / `Save changes before quitting?`: xschem ends.
8. In the second terminal (it is free again):
   `grep -cw 'name=R1' ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   prints `1` (the block was saved with `R1` in it), then `rm -r ~/r10try_wa`.
What these steps write, as typed: in `~/r10try_wa` the block's file at step 5 (the same
devices, written anew) and the bench's autosave file while xschem runs; in the settings the
window's place alone. (The run read the `grep` of step 8 while xschem was still up; its
answer does not change at the leave.)

### Confirm H-c3 (issue 2047, ruling R1): after a script's quiet way up and quiet way down, `u` in the block takes nothing back and says why

What it does now: when a script has left the undo list of a sheet ABOVE in the window
under the block (the bench's list: `xschem go_back 2`, then `xschem descend -inst x1 0`,
after the user's own way down), `u` and Shift-u there take nothing back, put nothing again,
write no file and say
`Undo: nothing done: the undo list in this window is of a sheet above.` (the Command window:
`Undo: not done, the sheet is as it was. The undo list in this window is not this sheet's:
it is the list of tb.sch, a sheet above, left here by a way down that keeps it.`, on the
suite's bench `tb.sch`). Before: `u` put the bench's sheet into the block's window and
wrote it to the block's autosave file. Ruled under the delegation of 8 December: one test
where the pop starts, and it asks for "a sheet above" (ruling S1). Three shapes of a
script's quiet ways remain, as before the round, where `u` still brings another level's
sheet: the list of a sheet BELOW standing at the top; the list of one block under another
block of the same depth; an edit made in the block while the bench's list stood under it
(defect card D2).
No steps for a hand: no key, menu entry or form takes that road. The rows: Q1 to Q4 of
`tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl`, each with a look that
changed nothing and a look with an edit below, with the undo on disk and in memory.

### Confirm H-c4 (issue 2047): a script's way up over an edit below gives the list of the sheet above back

What it does now: `xschem go_back 2` and `xschem go_back 0` (a script's ways up, which drop
an edit of the block unasked) give the list of the sheet above back, as `No` does for a
hand; and a quiet walk made below while a step of the block is pending no longer costs the
bench its list. Before: the list was emptied. Nobody asked for it: it follows from reading
"changed below" from the block's file.
No steps for a hand (a typed `xschem go_back 2` leaves the window's title on the block).
The rows: E1 of `tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl`, F1 and F2
of `tests/headless/test_undo_kept_across_a_look_2008.tcl`; the second reader's `R6`, `T1`
and `T10` (`/home/analog/gbs15/R10/Hv/pA.tcl`, `pC.tcl`).

### Defect D1 (older, NOT built): with a text on the pointer no key goes down into a block

What it does: a text being placed hangs on the pointer; the key `e` over a block brings no
form, Ctrl-x does not go down, and nothing is said. Issue 2049's rule for a text in hand is
therefore reached by command only (the road of the form; row T1 of the 2049 suite). The
second reader also read a state bit left set after the `e` (`ui_state` 66600 against 1064),
which Escape clears.
Steps:
1. In a second terminal `cd` to the root of the tree, then type these three lines (if
   `~/r10try_wa` is left from another card: `rm -r ~/r10try_wa` first):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   xschem opens the copy's bench (18 MB copied). If the Tip of the day comes up, press its
   `Close`.
2. Click the source `V4` and press Delete.
3. Tools > `Insert text`: the form `Enter text`. Type `HANDTEXT` and press `OK`; move the
   pointer into the sheet: the text hangs on it.
4. Move the pointer over the block `x1` and press `e`: no form comes; the window stays on
   the bench with the text on the pointer. (With nothing in hand `e` over a selected block
   brings the form `Descend into x1`.)
5. Press Ctrl-x: the window stays on the bench.
6. Press Escape: the text is gone from the pointer. Press `u`: `V4` is back.
7. To leave: File > `Quit Xschem`, `No` at `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before quitting?`: xschem ends. In the second terminal: `rm -r ~/r10try_wa`.
What these steps write, as typed: in `~/r10try_wa` the bench's autosave file while xschem
runs; in the settings the window's place alone.

### Defect D2 (older, NOT built): after a script's quiet way down or up `u` can still bring another level's sheet

What it does: an undo step is a whole copy of a sheet with nothing in it that says which
sheet, and the window's record of the list is a LEVEL (`Xschem_ctx.undo_level`). The test
of issue 2047 refuses `u` when the list is of a level above the one shown. Three shapes get
past it, on the code before the round, on the first cut and on the last build alike:
- a bench with no undo step, a quiet way down, an edit in the block, a quiet way up: `u` on
  the bench brings the block's sheet into the bench's window and writes the bench's
  autosave file with it (the list is of a level BELOW);
- the same, then a quiet way down into another block of the same depth: `u` there brings
  the first block's sheet into the second block's window (both levels are equal);
- the refused state (the bench's list under the block), an edit in the block, a quiet way
  up: the edit's step went onto the bench's list, and `u` on the bench brings the block's
  sheet before the bench's own steps (both levels are equal).
No steps for a hand: only a script's `xschem descend ... 0` and `xschem go_back 2` make a
quiet way; no key, menu entry or form does, and the editor's own quiet walks come back up
before a key is read. The probes and rows: `/home/analog/gbs15/R10/Hv/pE.tcl`, rows
`E3-empty-list-quiet-down-edit-quiet-up`,
`E4-list-of-one-block-under-another-block-of-the-same-depth` and
`E2-bench-list-below-then-an-edit-below`, side by side in `Hv/pE_pass.rows`, `pE_p2.rows`
and `pE_before.rows`, both undo kinds.
What a cure takes: the list knows its SHEET, not its level (the sheet's name noted when the
list starts, as `Xschem_ctx.undo_gone_cell` is noted for issue 2048, and asked at the same
door in `run_core()`), and a push that starts a new list when the sheet shown is not the
list's. Asking for "another level" in place of "a level above" would close the first shape
alone, and until the round's item about File > `Clear Schematic` is joined it would refuse
every `u` on a new sheet made inside an edited block.

No card for the pin in hand through the form's road (finding F2 below): no key or menu
entry takes that road on a sheet that has a block. The status line below the screen's edge
is issue 1988's Open 5 and has its card from the eighth round.

## Gaps I know of

(The first cut's list, kept as it stood. Since then: a symbol in hand was driven by keys at
every door of the user's form (the second reader's run `typed_SY`; card H3); a text in hand
has no way down by a key (defect card D1); ASE-L's two way-home suites ran green; what is
still not done is at the end of the sections "Repair pass" and "Last pass".)

- A symbol and a text in hand were not driven by keys in the user's form (the copy after
  Ctrl-v was); the suite takes them in hand by command on both arms, a text through the
  form's road only.
- Four of the five reasons of issue 2048 were driven on the suite's bench only; the user's
  form saw `a sheet below, or its file, was changed`.
- The eight copies at once of COMMON.md point 55 were not started (point 57 forbids copies
  side by side). The three suites send no key, wait on no timer and poll nothing.
- ASE-L's own trip from inside a block (Simulation > Netlist > `Recreate`) with an edit
  below was not driven in the user's form; the two suites of that trip are green on both
  arms (`test_ase_way_home_is_asked_1957`, `test_ase_way_home_three_doors_1983`).
- The Windows build was not compiled. No leak accounting was run: the change allocates
  nothing (three fixed fields of the window's record).
- The probe rig stays in `/home/analog/gbs15/R10/H/` (`wa`: 18 MB, a copy of this copy's
  `sky130A`); the throwaway homes and undo folders of the probes are removed.

## Findings

(The first cut's own findings, kept as they stood. The readers' findings and the rulings on
them: `/home/analog/gbs15/driver/verify10_H.md`, `/home/analog/gbs15/R10/rulings10_H.md`,
`/home/analog/gbs15/driver/verify10_H2.md`, `/home/analog/gbs15/R10/rulings10_H2.md`. F3 is
ruled: the cut block keeps its step, card H4.)

### F1 LOW (older, issue 1988 Open 5): in the user's start the status line is below the screen's edge

The window opens at its saved 1307x1040 on 1366x768 and on 1920x1080 alike; the status
line's lower edge is at y=1120 (`logs/pB.txt`, `logs/pB1920.txt`: "lower edge at y=1120 of
768", "of 1080"). The sentence of issue 2048 is then in a line out of view; the Command
window has it. Not built: the card of the status line's place is another item's.

### F2 LOW (older, a script's road): a pin in hand through the form's road is put down by the way down

`sc/p_pin.tcl`, both builds: two Deletes, `xschem add_symbol_pin -place` (a pin in hand),
the road of the form `Descend into x1`, the way up: the autosave file holds the pin, the pin
is on the sheet, put down, and `u` takes it off. Issue 1956 leaves a thing in hand out of
the write while its arm stands; the form's road takes the arm off and the pin had declared
an edit. The list is kept with the pin's step on both builds, so nothing of issue 2049 is
missing there. A pin is placed on a symbol sheet, where nothing can be gone down into.

### F3 (the card's "Today", point 24): a cut block by a typed way down

The card says the list is empty there and asks for "the one step" to be taken back. The
block comes back put down, so its step shows something; built: the step is kept and `u`
takes the block off, as through the form. Decision 2 below.

## What the driver must decide

(The first cut's list, superseded by the rulings: point 1 is ruled as built (R2, confirm
card H-c1); point 2 is ruled, the cut block keeps its step (R4, card H4); point 3 stands as
built; point 4 is the section "Join with G and A"; point 5: F1 is issue 1988's, F2 stays
filed; point 6 is ruled (R7): card H3 takes a symbol and writes nothing in the settings,
card H4 says in its first sentence that it replaces the clipboard file.)

1. **Issue 2047, how "the same" is read.** Built: the block's file as it was at the way down
   (its identity and time). An edit taken back or given up keeps the list; a save below
   empties it also when what was saved is the sheet as it was (`u`, then `Yes`). The other
   way reads the file's bytes at every way down and keeps the list there too (issue 2047,
   Open 1; card H1, step 7).
2. **Issue 2049, a cut block in hand.** Built: its step is kept at every door (F3). The
   card's letter would take the step back and leave a block on the sheet that no `u` takes
   off.
3. **Issue 2048, the words.** Five reasons, said at every `u` while true, not at Shift-u;
   the new quiz topic `Undo and blocks`.
4. The join with G in `run_core()` (above).
5. F1 and F2 go on cards or stay filed.
6. Cards H3 and H4 write the clipboard file in `~/.xschem` (Ctrl-c, Edit > `Cut`); the
   round's rule for cards says nothing is written there. Keep them (the user copies and
   cuts every day), or drop the two cards and leave the suites as their evidence.

## Repair pass (9 December 2026, 00:31 to 00:52)

After the second reader (`/home/analog/gbs15/driver/verify10_H.md`: 1 HIGH, older and
widened by the item; 2 MEDIUM; 6 LOW) and the rulings R1 to R8
(`/home/analog/gbs15/R10/rulings10_H.md`). Nothing committed. Before any change the binary
as it was handed to the reader was kept as `p2/xschem` (what stood there, the build before
row S3b's repair, is `p1b/xschem` now); outside the tree both need
`XSCHEM_SHAREDIR=/home/analog/g10h/src`.

### The C functions changed or added in this pass, by full name (no Tcl proc)

`src/save.c`
- `undo_park_other_level()` NEW: 1 when the list in the window is the list of a level above
  the one shown and holds something; says the one sentence.

`src/scheduler.c`
- `run_core()` changed: one line in its `undo` arm (before the line of `undo_park_say()`),
  one line in its `redo` arm (before `pop_undo_keep_selection(1, 1);`).

`src/xschem.h`
- the declaration of `undo_park_other_level()`.

Suites: group Q (rows Q1 to Q4) in `tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl`;
rows I1 to I5 in `tests/headless/test_in_hand_costs_one_step_2049.tcl`. Papers: Limits lines
in the three issue files; this receipt's `## Join with G and A` and `## Cards`, written anew.

### Per ruling

- **R1 (built).** The test sits where the pop starts, in `run_core()` (`src/scheduler.c`),
  after every early return of today and beside the line of issue 2048, and NOT in
  `pop_undo()` or `mem_pop_undo()`:

  ```
  /* the `undo` arm */
  if((redo == 0 || redo == 1) && undo_park_other_level(redo ? "Redo" : "Undo")) return TCL_OK;
  if(redo == 0) undo_park_say();
  pop_undo_keep_selection(redo, set_modify);

  /* the `redo` arm (the key Shift-u and Edit > `Redo` come through it) */
  if(undo_park_other_level("Redo")) return TCL_OK;
  pop_undo_keep_selection(1, 1);
  ```

  and the test itself, in `undo_park_other_level()` (`src/save.c`), is two lines:

  ```
  if(!xctx || xctx->no_undo || xctx->undo_level < 0 || xctx->undo_level >= xctx->currsch) return 0;
  if(!xctx->cur_undo_ptr && !xctx->head_undo_ptr && !xctx->tail_undo_ptr) return 0;
  ```

  followed by the sentence through `undo_say()` (the short form held in the status line,
  the whole in the Command window, as issue 2048's) and `return 1`. Two lines of call, one
  function of eleven lines, one declaration. The forms of `xschem undo` that only scripts
  use (4 and 2) are not asked, as they are not asked by issue 2048's line.
  **Two things the test does on purpose, for the driver to see:** (a) it reads "the list is
  of a level ABOVE the one shown" (`undo_level < currsch`), not "of another level": File >
  `Clear Schematic` pressed inside a block that has steps leaves the block's list at the
  top (older; item B empties it), and the new sheet's own steps then sit on that list: a
  test for "another level" would refuse every `u` on the new sheet until item B is joined.
  (b) An empty list is nobody's: a tab opened inside a block starts with the record at 0
  and one level down, and must not be told a sentence at `u`.
  Kept: the annotations' quiet walk (row S3b of the 2048 suite), the netlister's own pops
  (they call `pop_undo()` directly), every row of the 2008 suite (verdicts below).
  **Rows, red first on the first cut's binary** (`p2/xschem`): Q1 (`u` twice in the block:
  the sheet stays the block's, the first says why), Q2 (the block's autosave file is not
  written), Q3 (back on the bench `u` and `U` walk the bench's own two steps), Q4 (Shift-u
  in the block with a step of the bench to redo: nothing, and it says why; back on the
  bench Shift-u makes the Delete again), each after a look with nothing changed and after a
  look with an edit below, with the undo on disk and in memory:
  `logs/r2red_p2_2047_nogui.txt` `16 FAILED (42 passed)`,
  `logs/r2redp2_gui_test_undo_kept_when_block_is_as_it_was_2047.txt` `16 FAILED (42
  passed)`. On the pre-change binary `p1/xschem`: `32 FAILED (26 passed)` on both arms (the
  first cut's 18 and 14 of the 16; there the look with an edit below empties the list, so
  its Q2 holds).
- **R2 (nothing built).** Issue 2047's Limits say the narrow reading in the user's terms;
  confirm card H-c1, run as typed with `Yes`.
- **R3 (nothing built).** Issue 2048's Limits name the new untitled sheet; the join section
  names the JOIN ROW and where the note is taken off (`undo_park_drop_all()`, reached by
  item B's `last_sheet_given_up()`; `undo_park_cleared()`).
- **R4 (stands).** Card H4 is the confirm card H-c2; rows X1, X2 of the 2049 suite and J15
  of the 2005 suite.
- **R5 (rows).** I1 to I5 of the 2049 suite: after the way down and right after the way up
  (before anything is unselected) the editor's gesture bits are 0 and nothing is selected,
  for a symbol (a typed way down, the form's road), a text (the form's road) and a copy
  (both). Guards: green on `p2/xschem` too (`logs/r2red_p2_2049_nogui.txt`: `ALL PASS (38
  checks)`), as the reader measured.
- **R6 (papers).** Limits lines: issue 2048 (a `u` that only says the sentence is a live
  `xschem undo` in the session log, as before); issue 2047 (a file replaced in place with
  its old size and time counts as unchanged; a script's `xschem go_back 0` over an edit
  below leaves the block's autosave file). And for this receipt: at Edit > `Push symbol`
  with a symbol in hand the compare of the sheet with its file now runs where the old code
  returned before it, and prints the older `save_inst(): WARNING: inst N .ptr = -1` lines
  on stderr once more per way down (11 more than before, the reader's count); the compare
  holds.
- **R7 (cards).** `## Cards` above: each card carries its three terminal lines; H1, H2, H3
  (a SYMBOL in hand, taken by a line typed in the Command window; one sentence about the
  copy), H4 with its first sentence about the clipboard file (= H-c2); confirm cards H-c1,
  H-c3 (no steps for a hand: rows), H-c4 (rows); defect card D1 (a text in hand has no way
  down by a key). Six ran as typed, below.
- **R8 (join).** `## Join with G and A` above: the reader's section as it stands, the
  merged `undo` arm with R1's test, the `redo` arm, the two JOIN ROWS. Nothing of G's, A's
  or B's is rebuilt.

### What ran on the pass's build

Every run through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh`, one at a time, each after a read of the load
(`sc/pass2.sh`; verdict lines `logs/final_r2.txt`):

- **Without a display, 21 of 21 runs passed.** The three suites: `ALL PASS (58 checks)`
  (2047), `ALL PASS (38 checks)` (2048), `ALL PASS (38 checks)` (2049).
  `test_undo_kept_across_a_look_2008` (137 checks),
  `test_paste_in_hand_writes_nothing_2005` (97), 2002, 1973 (24), 1977 (152), 1956 (53),
  1982 (41), 1914 (20), 1988, 1976 (63); the fences `test_startup_quiz` (504),
  `test_ase_saved_results_1705` (79), `test_ase_simchoice_1395` (31),
  `test_fluid_capture_1817`, `test_no_untitled_litter` (21), `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_registered_banner_1626` (10).
- **With a display, 18 of 18 runs passed.** The three suites: `ALL PASS (58 checks)`, `ALL
  PASS (40 checks)`, `ALL PASS (38 checks)`. The 2008 suite (144 checks), the 2005 suite
  (100), 2002, 1973 (29), 1977 (181), 1956 (57), 1982 (48), 1914 (20), 1988, 1976 (63);
  `test_startup_quiz` (589), `test_ase_saved_results_1705` (92), `test_ase_simchoice_1395`
  (31), `test_fluid_capture_1817`, `test_no_untitled_litter` (21).
- **With the action log on (`--logdir`), 3 of 3**: 58, 40 and 38 checks.
- On `p1/xschem` with the pass's suite text: 2047 `32 FAILED (26 passed)` on both arms;
  2048 `18 FAILED (20 passed)` without a display, `21 FAILED (19 passed)` with one; 2049
  `16 FAILED (22 passed)` on both arms.
- `test_issue_stamp` once more after the last edit of an issue file: `ALL PASS (102
  checks)` (the last line of `logs/final_r2.txt`). `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`. `tclsh /home/analog/gbs15/R10/check_lists.tcl
  /home/analog/g10h`: `terminators: 2`, `hcases: 342 entries`, `dcases: 284 entries`, both
  ending at `test_no_untitled_litter`, no entry twice; `quiz: complete=1`, no id twice.
- The build: `nice -n 15 make -C src`, serial; the six `discards 'const' qualifier`
  warnings are the older ones.

### The cards as typed

`typed.sh` (the second reader's launcher, copied): the card's three lines run verbatim in a
shell whose HOME is a fresh copy of the user's settings, on a private Xvfb of 1366x768 with
openbox; `sc/cards2.tcl` presses the steps. H1, H-c1, H2, H3, H4 and D1 ran as written, the
step to leave included (`Ask Save` about `tb_bandgap.sch`, `No`, xschem ended with 0). After
each: no recent list; in the throwaway `~/.xschem` only `geometry` is newer than the start,
and `.clipboard.sch` too after H4 alone; the copy `~/r10try_wa/sky130A` differs from the
tree's in the block's file after H-c1 and H2 and in nothing after the others; nothing new in
the tree's `sky130A`, no autosave file in the tree. H-c3 and H-c4 have no steps for a hand.

### The files (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2008-the-undo-list-of-a-sheet-is-kept-across-a-look-into-a-block.md
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_paste_in_hand_writes_nothing_2005.tcl
 M tests/headless/test_undo_kept_across_a_look_2008.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2047-an-edit-below-that-was-taken-back-or-given-up-keeps-the-undo-list-of-the-sheet-above.md
?? doc/claude/issues/2048-u-on-an-undo-list-that-a-way-down-and-up-gave-up-says-why.md
?? doc/claude/issues/2049-something-in-hand-at-the-way-down-costs-its-one-undo-step-only.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-H-fix.md
?? tests/headless/test_in_hand_costs_one_step_2049.tcl
?? tests/headless/test_u_says_why_after_a_way_up_2048.tcl
?? tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl
?? tests/headless/undo_look_helpers_2047.tcl
```

### Waited, and what I could not do

- Waited on the load (above 14, a wait sleeps 60 s): 3 minutes in this pass (15 minutes
  over both passes, `logs/waited.txt`).
- While writing this pass's cards a replacement cut the receipt's body (it looked for the
  words of a heading and met them in the header first); the receipt was rebuilt from its
  snapshot of the first hand-back (`snap_H1`) with this pass's sections put in again
  (`sc/rebuild_receipt.py`). Nothing of the tree but this file was touched by it.
- Not done: the two JOIN ROWS (they need the merged build); a card with steps for H-c3 and
  H-c4 (a script's road); the symbol of H3 taken through a menu entry (the chooser's road
  was not rehearsed; the line typed in the Command window is the reader's and ran as
  typed); the Windows build; leak accounting.

## Last pass (9 December 2026, 01:13 to 01:17): papers and cards only

After the closing read (`/home/analog/gbs15/driver/verify10_H2.md`: the repair pass holds;
0 MEDIUM, 6 LOW, 1 HIGH that is older and on a script's roads only) and the rulings S1 and
S2 (`/home/analog/gbs15/R10/rulings10_H2.md`). Nothing committed. **No file of `src/` or
`tests/` was changed**: each of the eleven changed or new files there is byte for byte the
one in `snap_H2` (`cmp`), and the list of changed files under the two folders is the same.
No xschem was started and no suite was run.

### What was written

- **S1.** The test of `undo_park_other_level()` keeps "a sheet above" (`undo_level <
  currsch`). Issue 2047's Limits name the three shapes of a script's quiet ways that
  remain (the second reader's E3, E4, E2), one sentence each, in the user's terms. Defect
  card **D2** in `## Cards` (older, not built, no steps for a hand): the reader's probe and
  rows named, and what a cure takes (the list knows its sheet).
- **S2, issue 2047.** The sentence about the bench's own list says what holds (as long as
  nothing was edited in the block after the quiet way down); the heading of that part says
  "one shape closed". Limits lines: `xschem undo 4` and `xschem undo 2` are not asked; in
  the refused state the sentence names no way out, and the user's own way up from it gives
  the bench's list up without a word, as before.
- **S2, issue 2048.** Its Limits name `undo_park_drop_all()`, reached through item B's
  `last_sheet_given_up()`, in place of `undo_park_cleared()`.
- **S2, the join section.** H's two lines go after G's `if/else` block,
  `undo_park_other_level()` first; G leaves the `redo` arm alone; the order row is written
  inside G's suite in the form that suite uses (its helpers `begin` and `point`, the display
  arm, `--logdir`); the row of the new untitled sheet as the reader ran it.
- **S2, the receipt.** The first cut's sections that the passes made stale are marked where
  they stand, nothing removed: the verdict lines and counts, the list of files, card H1's
  "steps 2 to 7" in the user's form, `## Gaps I know of`, `## Findings`, `## What the driver
  must decide`; the head points at this section.
- **S2, the cards.** H3 says that the keyboard stays on the Command window after the typed
  line, that a click on the schematic window's TITLE BAR gives it back to the sheet (a
  click in the sheet would put the symbol down), and that the user's menu bar has no entry
  for a symbol. H-c3's words follow S1 (a sheet above; the three shapes that remain).

### How the receipt was edited

Fifteen replacements in the sections above, one at a time, each of a text that stood exactly once
(`/home/analog/gbs15/R10/H/sc/rep1.py`, the old and new texts in `sc/rep/`), the line count
read before and after each: 888 lines at the start, 956 after the fifteenth, and this
section appended; eight headings of the second level before, nine with this one.

### Checks

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (the stamps are
unchanged; no Open list was changed). `sh /home/analog/gbs15/R10/snap.sh H 3`.

### Not done, by the rulings

The three shapes of D2 are not closed. The two JOIN ROWS wait for the merged build.
