# R9-H: the undo list of a sheet is kept across a look into a block (issue 2008)

Ninth round, item H, 8 December 2026 (11:11 to 12:25). Copy `/home/analog/g9h` at `bf872871b`,
nothing committed. Probes and logs: `/home/analog/gbs15/R9/H/` (`sc/` the scripts, `logs/`
what they printed). Issue number 2008 is used. A repair pass followed the second reader
(`/home/analog/gbs15/driver/verify9_H.md`) and the driver's rulings
(`/home/analog/gbs15/R9/rulings9_H.md`): see `## Repair pass`; a last small pass followed the
reader's closing read: see `## Last small pass` at the end, which is the last state. The
counts of checks and the run lines of the sections before it are of the earlier passes;
where an earlier section differs from a later one, the later one holds (finding F1 of the
first pass is cured by the last).

## The procs and C functions changed or added, by full name

No Tcl proc is changed or added. C:

`src/save.c`
- `undo_park_level()` NEW: the way down. Puts the list of the sheet that is left aside in
  `xctx->undo_park[]` when the sheet will provably come back as it is.
- `undo_park_leave()` NEW: the way up, before the load. Was anything changed below; is the
  file that brings the sheet back the one noted.
- `undo_park_back()` NEW: after the load. The list is the window's again, or stays empty.
- `undo_park_cleared()` NEW: a load emptied the list: what was put aside for the level shown
  or one below it is given up.
- `undo_park_drop_all()` NEW: the window's undo is deleted: everything put aside goes.
- `undo_park_emergency()` NEW: a signal ends xschem: the step files put aside are kept.
- `undo_park_free()` NEW (static), `undo_park_in_hand()` NEW (static),
  `undo_park_file_is_sheet()` NEW (static); `undo_park_keep` NEW (a static flag).
- `clear_undo()` changed: one line, calls `undo_park_cleared()`.
- `delete_undo()` changed: one line, calls `undo_park_drop_all()`.
- `descend_symbol()` changed: one line in each of its two arms, calls `undo_park_level()`
  just before the level counter moves.

`src/in_memory_undo.c`
- `mem_undo_park()` NEW, `mem_undo_unpark()` NEW, `mem_undo_park_free()` NEW.
- `mem_clear_undo()` changed: one line, calls `undo_park_cleared()`.
- `mem_delete_undo()` changed: one line (before its early return), calls
  `undo_park_drop_all()`.

`src/actions.c`
- `descend_schematic()` changed: one line, `undo_park_level(filename, set_title & 1)`,
  between the line that notes `sch_readonly[]` and `xctx->currsch++`.
- `go_back()` changed: two lines. `undo_park_leave()` right after the line that copies the
  level's name into `filename`; `undo_park_back()` right after the block that loads the sheet
  (`{ int mine = ... }`). Nothing inside that block is touched (item E changes it).

`src/main.c`
- `sig_handler()` changed: one declaration, a call of `undo_park_emergency()`, and the
  `No emergency save` line is said only when nothing was kept by that call.

`src/xschem.h`
- `Undo_park` NEW (a typedef, after `Undo_ids`); `Xschem_ctx.undo_park[CADMAXHIER]` NEW (a
  field, before `sch_readonly[]`); nine declarations after `undo_gesture_note()`.

Other files: `src/startup_quiz_bank.tcl` (one question, `undo-kept-across-a-look`, topic
`Undo`, which had five), `tests/run_regression.tcl` (one line in each list, before
`test_no_untitled_litter`), `tests/headless/test_undo_kept_across_a_look_2008.tcl` NEW,
`tests/headless/undo_kept_child_2008.tcl` NEW (a helper the suite starts; not a suite),
`doc/claude/issues/2008-the-undo-list-of-a-sheet-is-kept-across-a-look-into-a-block.md` NEW.

## What is built

### "Today" measured first (point 24)

On the unrepaired build (`/home/analog/gopw/src/xschem`, the suite's rows A1 to A4 and the
look's own record `/home/analog/gbs15/driver/look8_L.md`, F3): Delete, a way down, a way up,
`u`: nothing changes. The card's "Today" is right.

### What the user saw and why

`load_schematic()` empties the window's one undo list at every load that resets
(`clear_undo()`, `mem_clear_undo()`), and the way down and the way up are two such loads.

### What changed

The card's option `look`, exactly: after a way down and up with nothing changed below, `u`
works as before the trip; after an edit made below, or when the sheet that comes back is not
the one that was left, the list is empty, as today.

The list of the sheet that is left goes aside WITH ITS STORAGE (the folder of step files and
its id ring on disk, the slots in memory), and the level below starts in storage of its own.
The look's sketch kept only the three numbers and gave the list up at any step taken below.
A step is taken below without any edit by a click on a connected device (issue 1976: taken
and given back), by a netlist's own save and restore, and by ASE-L's walks; with the numbers
alone each of them would have written over the first step of the sheet above. The undo's own
counting is untouched: no arithmetic of `push_undo()`, `pop_undo()`, `mem_push_undo()` or
`mem_pop_undo()` is changed.

When the list goes aside (`undo_park_level()`): it holds a step; nothing is in hand; and
the file the way up will read holds the sheet byte for byte (`undo_park_file_is_sheet()`:
the sheet is written to a temporary file and compared). With unsaved edits that is this
window's autosave file (a second tab on the same cell writes the same file), with none it
is the cell's file (a sheet with a list and no `*` was saved by this session, so its file
holds it; the file's time is not asked: the editor's record of it has one-second steps and
says nothing of a `*` a script took off). What the file is (device, inode, size, time to the
nanosecond) is noted.

When it comes back (`undo_park_leave()`, `undo_park_back()`): no step stayed on the list of
the level below, the sheet below is not flagged, the file opened below is as it was at the
way down, the file that brings the sheet back is the one noted, the undo kind is the one the
list was taken in, the level is the same cell, and the sheet came back flagged as it was
left. Anything changed below gives up every list put aside in the window.

### The rows, and how each was seen red

`tests/headless/test_undo_kept_across_a_look_2008.tcl`: 111 checks without a display, 115 with
one. Seen red by running the same file on the unrepaired binary
(`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh [--nogui] ...`;
`logs/red_final_nogui.txt`: `38 FAILED (69 passed)`, `logs/red_final_gui.txt`: `39 FAILED (72
passed)`; rows C4 and C5 were added after those two runs and are guards).

Red there, each with the undo on disk and in memory unless said: A2, A4, A6, A7, A9 (`u` and
`U` after the look; the walk to both ends against the same walk with no trip; a saved sheet),
B2 (`u` after `u u U` below), B4 (after a netlist below), D2 (two levels), D5 (a level
between gets its own list back), D8 (a symbol), D9 (a quiet walk below), D10 (a script's way
up), R3, R4 (a full list), R5 (the autosave switched off after the edit), O5 (a reload
below), L3; disk only: O2, L1 (folders counted), S2 (a missing step is said after the look);
Q4 (a signal one level down: the emergency folder is the bench's); display only: T4 (a tab
closed one level down: two folders, then none).

Green on both builds, kept as guards (the list empty as before, and nothing left over): A1,
A3, A5, A8, A10, B1, B3, B5, B6, B6b, B7, B8 (an edit below: answered No, taken back, saved),
C1 to C5 (the cell's file or the autosave file written meanwhile, or the cell's file written
right after the save and before the way down), D1, D3, D4, D6, D7 (an
edit two levels down), R1, R2 (a refused way down leaves the list), O1, O3, O4, H1, H2
(something in hand), L0, L2, L4, S1, Q1, Q2, Q3, Q5, T1 to T3 (a look in a new tab), E1, E2.

No row counts what the Command window was told; the suite was run once with `--logdir` all
the same (`logs/green_logdir.txt`: `ALL PASS (104 checks)`, before the last eleven rows).
Three runs in a row on each arm at a load average of 13 to 18 (`logs/soak_gui.txt`,
`logs/soak_nogui.txt`): 3 of 3 each.

### What ran, with the verdict lines

On the last build, `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh`:

- `--nogui` (`logs/final2_nogui.txt`): `RESULT: 45/45 runs passed`. The suite itself (`ALL
  PASS (111 checks)`), the brief's family (`test_undo_snapshot_checked_1973`,
  `test_given_up_leaves_no_step_1977`, `test_click_leaves_nothing_1976`,
  `test_way_down_refused_stays_1982`, `test_fluid_capture_1817`), the registered suites whose
  names hold `undo` (`test_mem_undo_header_1914`, `test_scripted_shape_undo`,
  `test_undo_dir_fail_1725`, `test_undo_link_symbols`, `test_undo_selection`, the five
  `test_wave_*undo*`), the way down's (`test_in_hand_not_written_at_the_way_down_1956`,
  `test_descend_refused_without_autosave_1951`, `test_autosave_write_checked_1952`,
  `test_autosave_written_beside_and_renamed_1958`, `test_ase_way_home_is_asked_1957`,
  `test_drag_abort_backup_1716`, `test_discard_removes_autosave_1980`,
  `test_descend_doors_1228`, `test_ase_way_home_three_doors_1983`,
  `test_untitled_autosave_1486`, `test_annot_hier_0911`), the fences (`test_issue_stamp`,
  `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`,
  `test_registered_banner_1626`, `test_ase_simchoice_1395`, `test_suite_watchdog_1403`,
  `test_no_untitled_litter`), and ten unregistered suites of the way down
  (`test_hier_close_prompt`, `test_descend_preserve`, `test_descend_symbol`,
  `test_descend_readonly`, `test_hier_walkup`, `test_descend_newwin_return`,
  `test_backup_recovery`, `test_descend_untitled_preserve`, `test_descend_fidelity`,
  `test_descend_goback_selflog`).
- with a display (`logs/final2_gui.txt`): `RESULT: 29/29 runs passed`. The suite itself (`ALL PASS
  (115 checks)`), the same
  family where it is registered for a display (with `test_perform_action_undo`; without
  `test_descend_doors_1228`, `test_untitled_autosave_1486`, `test_annot_hier_0911`,
  `test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626`,
  `test_suite_watchdog_1403`, which are in the other list only), `test_startup_quiz`,
  `test_ase_saved_results_1705`, `test_ase_simchoice_1395`, `test_no_untitled_litter`.
- the suite at 1366x768 (`AUDIT_SCREEN=1366x768x24`): `ALL PASS (104 checks)` (before the
  last eleven rows).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- valgrind over a probe of every way out, both undo kinds, ending one level down with a list
  put aside (`sc/x2.tcl`, `logs/vg.*.txt`): no error reported.

### In the user's form (point 1), both screen sizes

The start line on a scratch workarea (a copy of this copy's `sky130A`; `start.sh`), a copy of
the user's settings (`home0`, as the look's), private Xvfb with openbox, keys and clicks
generated. `sc/p1.tcl`:

- `logs/pA2.txt`, `logs/pA4.txt` (1920x1080; the last build) and `logs/pA3.txt` (1366x768):
  click `V4`, Delete;
  click `x1`, `e`, `OK` in the form `Descend into x1`; below a click on a device and `u`, `u`,
  Shift-u (each answered by the box `Read-only view`, as before; the block stays, 101
  devices); Ctrl-e; `u`: **`V4` is back (26 devices)**; Shift-u: gone; `u`: back; `u` again:
  nothing. Then Delete on `V5`, Ctrl-x on `x1`, Ctrl-e, `u`, `u`, `u`: `V5` back, `V4` back,
  nothing; Shift-u three times: `V4` gone, `V5` gone, nothing.
- `logs/pC.txt`: the same with `xschem undo_type memory` and Ctrl-x: `u` brings `V1` back.
- Folders of undo steps, in a folder of the probe's own: one throughout; none after the
  exit; none after an exit made one level down (`logs/pQ.txt`).
- `logs/p4.txt` (`sc/p4.tcl`, last build): Delete on `V4`, Ctrl-x on `x1`, File > `Quit
  Xschem` pressed inside the block: one box, `Schematic "tb_bandgap.sch" has unsaved changes.
  Save changes before quitting?`, `No`: xschem ends (exit 0); no folder of undo steps is left,
  no autosave file is left.
- `logs/p2.txt`: Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`; the same
  look: `u` brings `V4` back. Then Ctrl-x, ASE-L's Simulation > Netlist > `Recreate` pressed
  while the window is inside the block (the Command window: `xschem go_back 0`, `xschem
  netlist ...`, then home again; `Status: Ready`), Ctrl-e, `u`: `V4` is back.

- `logs/p3.txt` (`sc/p3.tcl`, last build): Delete on `V4`, File > `Save` (no `*`, no autosave
  file), `e` and `OK`, Ctrl-e: the bench as saved, no `*`; `u`: `V4` is back, with the `*`;
  Shift-u: gone; `u`: back.

No form, box or sentence is added, so nothing was measured for buttons in view.

### Neighbouring states tried (points 10, 29, 32, 43)

- Both undo kinds: every group of the suite.
- A full list (85 steps): R3, R4. What could be redone before the trip: A5 to A7.
- Two levels down, an edit between, an edit two levels down: D1 to D7. A symbol: D8.
- A way down into a new tab: T1 to T3 (as before). A tab closed one level down: T4.
- A refused way down (unsaved edit, autosave off): R1, R2; rows A7 of
  `test_way_down_refused_stays_1982` (a missing file) still pass.
- The autosave off with a file that holds the sheet: R5.
- Something in hand (`sc/x1.tcl`, both builds, the form's road and the typed verb): a symbol
  in hand: the list is empty after the look, as before, and no `u` shows nothing; a paste in
  hand comes back put down (as before) and `u` takes it away, `u` again brings the deleted
  device back; a move begun and stepped by command: `u` after the look brings the deleted
  device back, no empty step.
- File > `Reload` below: kept (O5). `xschem clear force` and a load below: empty, no folder
  left (O1, O2). The undo kind switched below: empty, no folder left (O3, O4, L4).
- A read-only sheet below (the user's form): a click and `u` there take no step.
- ASE-L up with a state loaded, and its own trip from inside the block: above.
- An exit and a signal one level down: Q1 to Q5.
- The autosave file made unreadable, or removed, while the window is below: F2 below.
- A second tab on the same bench, both edited (`sc/x5.tcl`, `logs/x5.txt`, with a display).
  The second tab quiet while the first is inside the block: the first comes back with its own
  sheet and `u` brings its deleted device back. The second tab edits meanwhile (it writes the
  same autosave file): the first tab comes back with the SECOND tab's sheet, as before this
  item (older; two tabs on one cell share one autosave file), and its list is empty: `u`
  changes nothing.
- NOT tried: a campaign under way, `Re-run Point` under way, a second ASE-L session window, a
  run directory that cannot be written, a full disk at the way down (the comparison file
  cannot be made then and the list is not kept: read, not driven).

### What changed that nobody asked for (point 2)

Measured against the unrepaired binary; all four are in the issue file.

1. Folders under `XSCHEM_TMP_DIR` with the undo on disk: while a window is inside a block
   the folder of the sheet above waits and a second one is made if a step is taken below
   (rows L1, T4: 2 where the old code had 1); after a load at level 0 made from inside a
   block no folder is left where the old code kept one (O2).
2. With the undo in memory the slots of the sheet above are kept while the window is below.
3. `xschem go_back 2` after the user's own way down gives the list of the sheet above back
   (D10; the old code left the window with the block's empty list).
4. A signal while the window is inside a block (`sc/x3.tcl`): the old code kept one folder,
   `xschem_emergencysave_blk_...`, with the bench's two steps in it under the block's name.
   Now `EMERGENCY SAVE DIR: .../xschem_emergencysave_tb_...` holds them (Q3 to Q5), and the
   block's folder is kept as before when a step was taken there.

### The files (`git status --short`)

```
 M src/actions.c
 M src/in_memory_undo.c
 M src/main.c
 M src/save.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/run_regression.tcl
?? doc/claude/issues/2008-the-undo-list-of-a-sheet-is-kept-across-a-look-into-a-block.md
?? doc/claude/left_1915_batch/receipts/R9-H-fix.md
?? tests/headless/test_undo_kept_across_a_look_2008.tcl
?? tests/headless/undo_kept_child_2008.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed over.)

### Decisions that are the user's

1. **Something in hand at the way down: the list is not kept** (as before). What is in hand
   does not come back, and the step its placement took would show nothing. The alternative:
   take that one step back and keep the rest. (Issue file, Open 1.)
2. **Nothing is said when `u` finds an empty list after a way up** (the card's `say` was not
   chosen). (Open 2.)
3. **An edit below that is taken back with `u` still empties the list.** (Open 3.)
4. The four things of "What changed that nobody asked for".
5. **The autosave file cannot be read at the way up (F2): the list is kept**, and `u` gets
   the sheet back. The alternative is the card's letter: empty. (Open 4.)

## Gaps I know of

- A move begun with the key `m` and left by `e` was not driven by keys (by command only).
- An edit below, two levels, a symbol: on the suite's fixture only; in the user's form the
  block is read-only and holds no block.
- The states listed as NOT tried above.
- The Windows build was not compiled. No leak accounting (`-d 3 -l`) was run; valgrind
  reported no error on the probe.
- The suite's rows Q start a second xschem (as `test_undo_dir_fail_1725` does); under a very
  high load their bound is 120 s each.
- The probe rig is still in `/home/analog/gbs15/R9/H/` (20 MB: `wa` is a copy of this copy's
  `sky130A`); the throwaway homes and undo folders of the probes are removed.

## Findings

### F1 (older, a script's road, not cured): `xschem go_back 2` after an edit below, then `u`, puts the block's sheet into the window of the sheet above

`sc/x3.tcl`, row G1, the same on both builds: Delete `V1` on the bench, `xschem descend`,
Delete `R1` in the block, `xschem go_back 2`, `xschem undo`: the window is at level 0 under
the bench's name and holds the block (3 devices, `R1` back). That form of the way up does
not empty the list, so the block's steps stay in the window. No key or menu takes that road
(Ctrl-e and the close paths use the form that empties; the product's own callers of `xschem
go_back 2`, `op_annot::_unwind`, `op_annot::_descended` and the traversal of
`src/xschem.tcl`, only take back their own quiet ways down). The same family, also older: a
quiet way down typed on a sheet that has a list (`xschem descend -inst x1 0`) leaves that
list in the window below (the look's H3). Low.

### F2 (older, another card's; reported for the join): the autosave file unreadable or gone at the way up

`sc/x4.tcl`, both builds, both undo kinds: Delete `V1`, Delete `RD`, the way down, then the
bench's autosave file is made unreadable (mode 000); the way up. The bench comes back EMPTY
(0 devices) with its `*`, on both builds: the load of the autosave file fails and the way up
goes on (the card `open-or-reload-of-a-file-that-cannot-be-read-empties-the-window` of this
round is about that kind of load; the way up is one more door of it, and item E changes the
way up). What my change does there: the file is still the one noted (a change of mode does
not change what it is), so the list comes back, and `u` brings the sheet of before the last
edit back (11 devices), `u` again the saved sheet (12); on the old code `u` did nothing and
the sheet was gone. By the letter of the card the list should be empty ("the sheet that
comes back is not the one that was left"); kept, it is the only way back to the sheet. I
left it kept and did not add a check that would take it away; it is decision 5 below.
With the file REMOVED while below, the cell's file is read (the edits are gone, as before)
and the list is empty, on both builds.

### F3 (harness, older, both builds): four suites run by hand on an arm they are not for

`test_descend_symbol` (unregistered) does not end on the display arm (`TIMEOUT`);
`test_hi_descend` and `test_cadence_descend_newwin_ro` (unregistered) print no `RESULT` on
either arm (`NORESULT`); `test_descend_doors_1228` (registered for the arm without a display
only) is red when run by hand with a display. None is in the list of the arm it fails on.

## What the driver must decide

1. The storage: a folder (or the slots) per level while below, instead of the look's three
   numbers. It is what makes a click or a netlist below free; it is also items 1, 2 and 4 of
   "What changed that nobody asked for". Keep, or fall back to the numbers alone (then any
   step taken below costs the list).
2. The join with item E in `go_back()`: my two lines stand outside the block E changes; if E
   adds a `return` between them (a way up refused after the level counter moved), the record
   of that level stays marked and is given up at the next way down from that level or at the
   close. Nothing is lost by it; say if E does that and I name the line to add.
3. F1: file it, or cure it with this item (two lines in `undo_park_leave()`: empty the list
   when something was changed below and the way up does not reset).
4. F2: the empty bench at the way up is older and grave, and it is on item E's road (or on
   the card `open-or-reload-of-a-file-that-cannot-be-read-empties-the-window`); whoever cures
   it decides whether my kept list stays (decision 5).
5. Decisions 1 to 3 and 5 above go on the user's page or stay in the issue's Open list.

## Repair pass (8 December 2026, 12:53 to 13:09)

After the second reader (0 HIGH, 1 MEDIUM, 3 LOW) and the rulings. Nothing committed.

### The C functions changed or added in this pass, by full name (no Tcl changed)

`src/save.c`
- `undo_park_level()` changed: one guard. The list is not put aside when it is not the list
  of the sheet shown (`xctx->undo_level != lev`).
- `undo_park_cleared()` changed: notes the level at which the list starts anew
  (`xctx->undo_level = xctx->currsch`), before its early return.
- `undo_park_back()` changed: one line, notes the level the list is given back to.

`src/xschem.h`
- `Xschem_ctx.undo_level` NEW (a field, after `undo_park[]`).

### Per ruling

- **F2 (repaired).** Reproduced first with the reader's steps on my fixture (Delete `V1`,
  Delete `RD`; `xschem descend 0 0` on `xm`; from there `xschem descend` on `x2`, `xschem
  go_back`; `xschem undo`): the bench stood in the window under `mid.sch`. Now the look's load
  empties the stray list, as before the item. The guard asks whose the list in the window is
  (the level at which it was last emptied or given back) and not the reader's sketch
  (`undo_park[i].way == 0` for a level above): the records of the levels above are also zero
  in a tab opened inside a block (a new context) and after an edit below was given up (the
  records are freed), and the sketch would have refused the look there too. Row T5 fences
  the first of the two (a tab opened inside a block, an edit there, a look further down,
  `u`: the edit is taken back).
- **F1 (not repaired here, for the join with item T).** `/home/analog/gbs15/R9/H/join_F1.tcl`:
  the designer's way by keys on the fixture (select `V1`, Delete; select `x1`, `e`; Ctrl-w;
  `No` at `Schematic "tb.sch" has unsaved changes. Save changes before closing?`; `u`; `u`;
  Shift-u), both undo kinds, the folders under `XSCHEM_TMP_DIR` counted. How to run it is in
  its first lines (`cd <copy> && env -u DISPLAY AUDIT_DISPLAY=private timeout 300
  tests/headless/gated_xschem.sh --pipe -q --nolog --script .../join_F1.tcl`; it needs a
  display and ends with `JOIN-F1: ok` or `JOIN-F1: RED (<n> of <m>)`). On this copy today:
  `JOIN-F1: RED (5 of 8)` (`logs/join_F1_g9h.txt`): `u` brings the bench back (12 devices)
  under `untitled.sch` with both kinds, and with the undo on disk one folder is left. Item
  T's line was not added.
- **F3 (the issue file).** "The list is empty when" gains the block's own file written or
  removed by something else while below and `xschem set no_undo 1` still on at the way up;
  "What else changed" gains the hang-up (one folder per level with steps, where one stayed)
  and the folder that stays after a typed `xschem clear force` below; the Limits and Open 1
  say that a move begun with `m` and left by the key of the way down is put down first and
  the list is kept; Open 4 says what Shift-u shows after that `u` and that File > `Save`
  without `u` writes the empty sheet over the cell's file (older); the Limits say what a
  quiet way down that is not taken back leaves, and that a look from there empties it.
- **My own F1** (`xschem go_back 2` after an edit below): stays; its line is in the Limits.
- **F4 (for the join with item E).** The places of my three calls (`undo_park_level()` in
  `descend_schematic()` and `descend_symbol()`, `undo_park_leave()` and `undo_park_back()` in
  `go_back()`) and what must stay around each are in the reader's report, section "F4 LOW
  (for the join with item E)" of `/home/analog/gbs15/driver/verify9_H.md`; a `return` added
  between the two lines of `go_back()` must call `undo_park_back()` first.

### The new rows, seen red on the first pass's build

G1, G2 (a quiet way down, a look from there, `u`, `u` and `U`: the block's sheet stays in
the block's window), with the undo on disk and in memory: red on the first pass's binary,
kept aside for this pass as `src/xschem.pass1` and removed afterwards (`logs/r2_red_nogui.txt`:
`4 FAILED (111 passed)`, `logs/r2_red.txt`: `4 FAILED (116 passed)`). T5 (display) is green
on both binaries: a guard for the tab opened inside a block.

### What ran on the last build

Every run with `PATH=/home/analog/gbs15/R9/simbin:$PATH` (COMMON.md point 53).
- The suite: `ALL PASS (115 checks)` `--nogui` (`logs/r2_green_nogui.txt`), `ALL PASS (120
  checks)` with a display (`logs/r2_green.txt`).
- The family and the fences, `--nogui` (`logs/r2_final_nogui.txt`, the 35 suites of the first
  pass's list): `RESULT: 34/35 runs passed`. The one red:
  `test_home_isolation`, row H6e (the reaper of a private Xvfb: "gone after 2182 ms", at a
  load average of 14 to 17), a row that reads nothing of this item. Run again alone
  (`logs/r2_home_again.txt`): `ALL PASS (123 checks)`, with `test_issue_stamp` `ALL PASS (102
  checks)`. It passed in the three runs of the first pass too; the driver's full regression
  is the judge.
- The family with a display (`logs/r2_final_gui.txt`, the 29 suites of the first pass's list):
  `RESULT: 29/29 runs passed` (the suite: `ALL PASS (120 checks)`).
- The user's form once more (`logs/pA5.txt`, 1920x1080): Delete, `e` and `OK`, Ctrl-e, `u`:
  `V4` is back; Shift-u: gone; two steps, a look by Ctrl-x, `u` `u` `u`, Shift-u three times:
  as in the first pass; no folder left after the exit.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### The simulator (COMMON.md point 53)

No run of mine used the linked `ngspice`: the probes of the user's form found
`/home/analog/gbs15/R6/reh/a/bin/ngspice` (first on the PATH in `start.sh`, printed in
`logs/p2.txt`) and started no simulation (ASE-L's `Recreate` makes a netlist only); none of
the suites I ran starts the PATH's `ngspice` (their text was searched: stand-ins, or a fixed
other path with a skip). `start.sh` now puts `/home/analog/gbs15/R9/simbin` first, and this
pass's suite runs had it first too.

### Left

- F1 waits for the join with item T (the probe above is its row).
- The four Open items of the issue file and the older things beside the item are the
  driver's cards.

## Last small pass (8 December 2026, 13:23 to 13:32)

After the reader's closing read (`/home/analog/gbs15/driver/verify9_H.md`, "Closing read of
the repair pass": F2 and F3 closed; C1, C2, C3 left). Nothing committed.

### Every changed line of source

- `push_undo()` (`src/save.c`): 1 line added,
  `if(!xctx->head_undo_ptr) xctx->undo_level = xctx->currsch;` (C1).
- `mem_push_undo()` (`src/in_memory_undo.c`): the same 1 line added, after its `no_undo`
  return (C1).
- `undo_park_leave()` (`src/save.c`): 4 lines added in its "changed below" arm: a comment of
  three lines and `xctx->clear_undo();` (C2, and the first pass's own F1).
- `src/xschem.h`: the comment of `Xschem_ctx.undo_level`, 1 line changed and 1 added (it
  names the two pushes). No code.

### Per point

- **C1 (repaired).** A list that starts with its first step is the list of the sheet shown.
  File > `Clear Schematic` (Ctrl-n; `xschem clear schematic`) pressed inside a block puts the
  level to 0 without emptying the list, so the level noted was still the block's, and the
  first look from the new sheet took the sheet's own list for a foreign one. Rows N1, N2.
- **C2 (repaired, by the two lines offered for my F1; nothing more was needed).** When
  something was changed below, the steps left in the window are emptied in
  `undo_park_leave()`, whatever form the way up has. The titled way up emptied them a moment
  later anyway (its load); `xschem go_back 2` left them, and they were the stray list of the
  reader's steps. Rows F1 (my own F1: the block's sheet no longer comes into the bench's
  window) and F2 (the reader's steps: an edit below, `xschem go_back 2`, a quiet way down
  into another block, a look, `u`).
- **C3 (not built: the join with item T and the card about File > `Clear Schematic`).**
  `/home/analog/gbs15/R9/H/join_F1.tcl` has a second case per undo kind: two Deletes on the
  bench, Ctrl-n, `No`, a block placed and a wire drawn (by command), a look (`e`, Ctrl-e), `u`
  four times; the questions asked are counted (one at the close, one at the clear) and
  `modified` is printed after each step; the folder row is made for the undo on disk only
  (the memory kind prints a line that says so). On this copy today (`logs/join_F1_g9h.txt`):
  `JOIN-F1: RED (7 of 9)`: after Ctrl-w from inside the block `u` shows 12 devices under
  `untitled.sch` (two rows red with each kind) and one folder is left with the undo on disk;
  after the clear at the top the four `u` show `1 0 11 12` devices with both kinds (the
  bench under `untitled.sch`: one row red with each kind). The two precondition rows pass.
- **The issue file.** "What it does now" gains the new sheet made inside a block; "What else
  changed" says what `xschem go_back 2` does now over an edit below; the Limits gain File >
  `Clear Schematic` on a sheet that has a list (older, not cured, no longer hidden by a
  look) and lose the line about `xschem go_back 2`; "How" names the two pushes and the
  emptying in `undo_park_leave()`; the three "measured by the second reader" are reworded.

### The new rows, seen red on the repair pass's build

N2 (the first look from a new sheet made inside a block keeps its list), F1, F2, each with
the undo on disk and in memory: red on the repair pass's binary, kept aside for this pass as
`src/xschem.pass2` and removed afterwards (`logs/r3_red_nogui.txt`: `6 FAILED (117 passed)`,
`logs/r3_red.txt`: `6 FAILED (122 passed)`; F2 there reads `{1 {1 mid.sch} 0 0 1}`: the first
block's sheet under the second block's name). N1 is green on both.

### What ran on the last build (`PATH=/home/analog/gbs15/R9/simbin:$PATH`)

- The suite: `ALL PASS (123 checks)` `--nogui`, `ALL PASS (128 checks)` with a display.
- `--nogui` (`logs/r3_final_nogui.txt`): `RESULT: 7/7 runs passed`: the suite,
  `test_undo_snapshot_checked_1973`, `test_given_up_leaves_no_step_1977`,
  `test_click_leaves_nothing_1976`, `test_way_down_refused_stays_1982`,
  `test_in_hand_not_written_at_the_way_down_1956`, `test_issue_stamp`.
- With a display (`logs/r3_final_gui.txt`): `RESULT: 6/6 runs passed`: the suite and the
  same five.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Since both pushes gained a line, eleven more suites of the undo and of the way down on
  both arms (`logs/r3_more_nogui.txt`: `RESULT: 12/12 runs passed`, with `test_startup_quiz`;
  `logs/r3_more_gui.txt`: `RESULT: 11/11 runs passed`): `test_undo_dir_fail_1725`,
  `test_mem_undo_header_1914`, `test_undo_link_symbols`, `test_undo_selection`,
  `test_scripted_shape_undo`, `test_fluid_capture_1817`, `test_drag_abort_backup_1716`,
  `test_descend_refused_without_autosave_1951`, `test_ase_way_home_is_asked_1957`,
  `test_discard_removes_autosave_1980`, `test_autosave_write_checked_1952`.
- The user's form once more (`logs/pA6.txt`, 1920x1080): the card's steps as in the passes
  before (`u` brings `V4` back, Shift-u takes it away; two steps across a look by Ctrl-x).
- NOT run again in this pass: the rest of the family and the other fences.

### Left

- F1 of the reader and C3 wait for the join with item T (the probe is their row).
- Older, in the Limits: a quiet way down typed on a sheet that has a list and not taken back
  keeps that list in the window below.

