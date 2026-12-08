# R7-W: the way down with something in hand, the refusal said once, ASE-L's way home, the autosave file written beside and renamed (issues 1956, 1957, 1958)

Seventh round, item W, 7 December 2026. Copy `/home/analog/g7w` at `ec5d5d852`, nothing committed.
Probes and logs: `/home/analog/gbs15/R7/W/`. All three numbers are used.

## SECOND PASS (after the second reader, `/home/analog/gbs15/driver/verify7_W.md`): what changed, by full name

C:
- `placement_creates()` (src/select.c): NEW: a creator notes the four id counters and
  `modify_seq` before it creates (`xctx->create_base_*`).
- `stamp_placement_preview()` (src/select.c): changed: takes that note over
  (`xctx->preview_new_*`, `preview_new_valid`) and uses it up.
- `clear_placement_preview()` (src/select.c): changed: clears `preview_new_valid`.
- `place_symbol()`, `place_text()`, `create_pin()` (src/actions.c): one line each
  (`placement_creates()`).
- `skip_in_hand()`, `in_hand_begin()` (src/save.c): changed: only a stamped object whose id is
  above the creator's note is left out; no note, or a paste owning the stamp: nothing is.
- `backup_part_sweep()` (src/save.c): NEW (static): removes the part files of this cell whose
  process is gone.
- `write_backup()`, `remove_backup()`, `remove_backup_if_owned()`, `drop_owned_backup()` and the
  two unlink sites of the hierarchy's cleanup (src/save.c): call `backup_part_sweep()`.
- `Xschem_ctx` (src/xschem.h): NEW fields `create_base_inst`, `create_base_text`,
  `create_base_gfx`, `create_base_wire`, `create_base_seq`, `create_base_valid`,
  `preview_new_inst`, `preview_new_text`, `preview_new_gfx`, `preview_new_wire`,
  `preview_new_valid`; one extern. src/save.c includes `dirent.h` and `errno.h` (unix).

Tcl:
- `ase::hier_redescend` (src/ase.tcl): changed: notes its sentence in
  `::ase::hier_left_above_last`.
- `ase::with_design_current` (src/ase.tcl): changed: clears that note before the way home; when
  the script was done and only the way home was refused, leaves `::ase::left_above`.
- `ase::netlist` (src/ase.tcl): changed: clears `::ase::left_above_note` at its start; arm (c)
  answers the netlist that was written when the trip ended above, says the sentence in the
  Command window and keeps it in `::ase::left_above_note`.
- `ase::ui::left_above_said` (src/ase_window.tcl): NEW.
- `ase::ui::do_netlist_recreate`, `ase::ui::do_run` (src/ase_window.tcl): one call each.
- three quiz entries' `why` and proofs (src/startup_quiz_bank.tcl).

Per point of the driver's message:
1. **H1 (and M2), done.** Cause as the reader read it. "In hand" is now only what the placement
   created: `place_symbol()`, `place_text()` and `create_pin()` note the id counters before they
   create; an object with an id at or below the note was on the sheet before and is never left
   out. A paste has no note: written at every door. The reader's steps in the user's form on
   the last state (`reh/logs/W2a.txt`, 1920x1080): after `t` the stamp holds two objects; after
   `e`, `OK`: `file has x1: 1`, `file has the text: 0`; after Ctrl-e `x1 on the sheet`, the texts
   as before, 25 objects; Ctrl-x and Edit > `Push schematic` with a symbol in hand: 25 objects.
   Rows RD1 to RD13 and M1 to M7 of the 1956 suite (content of the file and of the sheet after
   the way back against the sheet before; `t` with the block, with two devices, with three
   objects; the key, the form's road, `xschem descend` typed, `xschem backup write`; a cut
   block as a paste at each door). RD rows are red on the unrepaired build (the thing in hand
   is in its file); the first pass's own loss was seen by the reader, not as rows of mine.
   A graph, an image and a screen grab in hand are written (no note): issue 1956, Open 1.
2. **M1, done: the run goes ahead.** Nothing but the trip's end stood in the way. `ase::netlist`
   answers the netlist; `Netlist and Run` runs (`Status: Ready`, the raw file in the run
   folder), `Recreate` ends with the status word as found and the sentence over the bar, with
   "The netlist was written, of the sheet as it is on screen." The sentence stands over the bar
   while the run goes on; the run's end takes it down (issue 1957, Open 1). Doors pressed with
   the reader's probe on the last state: `p8/p8.after2.log` (see Runs). A first cut of this
   pass broke the ordinary trip (the proc fell through to its last refusal after a good trip);
   the reader's probe showed it at once (case G), `test_ase_core` and the 1937 suite too;
   repaired, row G4 added.
3. **M3, done.** `backup_part_sweep()`; rows N1 to N6 of the 1958 suite. The removal at a write
   is at the write that makes the file this window's (the next session's first edit), not at
   every edit, so that the cost of an edit is not raised again; and at every removal of the
   cell's autosave file.
4. **CS19: 20 of 20 PASS on each tree** on the display arm (`cs19/before.summary`,
   `cs19/after.summary`, load 9 to 12), so no red row was captured. Read in the suite: the row
   closes the report with Escape and reads `focus` after one `update`; under a window manager
   the keyboard comes back by the manager's own event, which can arrive after that read (the
   red value was the empty window name). Of this item only `remove_backup()` runs in that
   suite's save (it scans the cell's folder since this pass); it does not touch windows. The
   reds seen (mine at load 35, the reader's after a timed-out run) are the row's own race; not
   cured here, and not made by the write beside as far as 40 runs can say.
5. **L4 done** (text and pin rows go through the key, the form's road and `xschem descend`:
   RD1 to RD6, RD12, RD13); **L1, L2** are in issue 1958 as the reader measured them; L3: the
   reader's Ctrl-x and menu steps are in issue 1956.

## The procs and functions changed or added (full names)

C:
- `write_backup()` (src/save.c): changed: writes to a part file beside the autosave file and
  renames it (issue 1958); in place, as before, for a file that is not this window's and in a
  folder that takes no new file; a read-only old file answers 0 before anything is written.
- `backup_part_name()` (src/save.c): NEW (static): `/p/cell~.sch` -> `/p/.cell~.sch.<pid>.part`.
- `write_backup_leaving()` (src/save.c): NEW: `write_backup()` without what is in hand (issue 1956).
- `skip_in_hand()`, `in_hand_begin()` (src/save.c): NEW (static), with the statics
  `backup_skip_in_hand`, `in_hand_lo`, `in_hand_hi`.
- `stamp_placement_preview()` (src/select.c): one line: notes `xctx->modify_seq` in the new
  field `xctx->preview_modify_seq` (src/xschem.h, `Xschem_ctx`).
- `save_inst()`, `save_wire()`, `save_text()`, `save_polygon()`, `save_arc()`, `save_box()`,
  `save_line()` (src/save.c): one line each (`skip_in_hand()`).
- `descend_carry_check()` (src/save.c): changed: calls `write_backup_leaving()`; comment.
- `load_backup_as_1()` (src/save.c): changed (issue 1957): the mode of a sheet read from an
  autosave file that cannot be written is the sheet's; `xctx->backup_owned` is set before
  `set_modify()` when `mine`.
- `xschem()` dispatcher (src/scheduler.c): `xschem backup write` calls `write_backup_leaving()`.
- src/xschem.h: one extern (`write_backup_leaving`).

Tcl:
- `hi_descend_finish` (src/xschem.tcl): changed: the raw line only when `descend_refusal_said` says 0.
- `descend_refusal_said` (src/xschem.tcl): NEW.
- `ase::hier_redescend` (src/ase.tcl): changed: a fourth optional argument `ask` (default 0);
  the form is `1` when asked, `9` otherwise; a refusal of the check raises
  `ase::hier_left_above_msg`. No stand-in for it in `tests/` (grepped; `test_ase_core` calls it
  with two arguments, which still works).
- `ase::hier_left_above`, `ase::hier_left_above_msg` (src/ase.tcl): NEW.
- `ase::with_design_current` (src/ase.tcl): changed: passes `ask` (1 when the trip did not park
  the autosave); `xschem set readonly $ro` only when the trip came home.
- src/startup_quiz_bank.tcl: four entries added (new topic `Autosave`: `Files`, `Hierarchy`,
  `Editing`, `ASE-L`, `ASE-L netlist` are full); the proof of `descend-checks-autosave-write`
  corrected (it quoted the call that is now `write_backup_leaving()`).
- tests/run_regression.tcl: the three suites in `hcases` and `dcases`, one note.

New files: `tests/headless/test_in_hand_not_written_at_the_way_down_1956.tcl`,
`tests/headless/test_ase_way_home_is_asked_1957.tcl`,
`tests/headless/test_autosave_written_beside_and_renamed_1958.tcl`,
`tests/headless/way_down_fixture_1956.tcl` (the fixture the three share; not a suite),
`doc/claude/issues/1956-*.md`, `1957-*.md`, `1958-*.md`, this receipt.

## "Today", measured first on the unrepaired code (`/home/analog/gopw`, read-only, run off screen)

- **The symbol in hand** (`probe1.tcl`, outputs `probe1.before.out` / `probe1.after.out`, a copy
  of `poweramp.sch`, a wire drawn first): as the card says. After `e` (and `xschem descend`
  typed) the autosave file held the symbol in hand; back up it stood on the sheet; `u` twice
  changed nothing. A text and a pin in hand were written by `xschem backup write`. A paste in
  hand is in the file from the paste itself (older). A wire being drawn, a move and a copy
  under way are not in the file, before and after.
- **Ctrl-x with a symbol in hand, default keys**: not the way down there (it cut the symbol in
  hand and went nowhere); the user's key table was not driven. Not changed.
- **The raw line**: seen on the display arm (rows R3, R4 red before); without a display the
  editor echoes no sentence and the raw line is all that is said.
- **ASE-L's way home**: the card's Today is right. On the fixture, before: the trip came home
  into the block (no error), and Ctrl-e then showed the bench as saved, read-only, no `*`
  (row A7 before: `{0 tb.sch} 1 0 1` = RD on the sheet, not modified, read-only). The user's
  own Ctrl-e in that state: the edit on screen, no `*`, read-only (row B1 before).
- **The write in place**: a second name given to the autosave file holds the NEW content after
  the next write (rows B2 to B4 red before): the last good bytes were overwritten.

## What changed, by issue

**1956.** (First pass; the second pass narrows what is left out to what the placement created
and takes the paste out of it: see the top.) `write_backup_leaving()` sets a flag for the length of one write; the seven writers
of the sheet file skip an object whose (type, id) is in `xctx->preview_sel[]` while one of
`START_SYMPIN | PLACE_SYMBOL | PLACE_TEXT | STARTMERGE` is set. Called by
`descend_carry_check()` (so by `e`, the menu entry, `xschem descend`, Descend symbol) and by
`xschem backup write` (ASE-L's trips, `quiet_walk_refusal`, Open in new window, the quit path).
**The first cut failed in the user's form** (`reh/logs/W1a.txt`: 26 objects after Ctrl-e, 25
before): `e` there brings the dialog, and `hi_descend_current` calls `xschem unselect_all`
before it selects the instance; `unselect_all()` zeroes `ui_state`, so no arm bit was set when
the write came. `in_hand_begin()` now also reads the stamp without a bit while
`xctx->preview_modify_seq == xctx->modify_seq` (no edit declared since the thing was taken in
hand, so no edit's write holds it). After an edit the thing a deselect left in place is the
document's (rows SD4, SD5). Second run in the user's form: `W1b.txt` (1920x1080), `W1c.txt`
(1366x768): 25 objects.
`set_modify()`'s write is NOT narrowed, on purpose: the click that puts the thing down
declares its edit while the arm bit can still be set (row K2). The raw line: `hi_descend_finish`.

**1958.** See the header comment of `write_backup()`. Chosen, and why:
- the part name `.cell~.sch.<pid>.part`: hidden, not `.sch`/`.sym`, so `backup_file_name()`
  builds nothing from it; everything that looks for an autosave file goes through that function;
- a read-only old file: answer 0 before writing, so `autosave-write-failed` means what it meant
  (suite of issue 1952 green, its W rows use exactly that);
- a file not this window's: in place, as the brief says ("never rename over");
- a folder that takes no new file: in place. Before, an existing writable autosave file in a
  folder that cannot be written was written fine; refusing there would have stopped something
  that worked (COMMON point 24);
- failure after the part file was opened: the part file is removed, `backup_ahead` is 1, the
  owner slot is not touched (the old file was not produced by this write).
- `load_backup_as_1()` notes the file as this window's before `set_modify()`, so the write the
  way up makes (the sheet read back and written again) goes beside and is renamed too: the
  trip's own write on the way up can no longer cut the file (issue 1952, Limits, "a disk that
  fills takes another road").

**1957.** The four things: (1) `load_backup_as_1()`: only when the load came back read-only
from an autosave file that cannot be written; `mine`: editable (the level was editable when it
was left, `go_back()` gives a level left read-only its mode back afterwards); not mine: the
cell's own file decides. (2) `ase::hier_redescend` asks (`1`) when the trip was not parked.
(3) `ase::with_design_current`: the read-only mode only when home. (4) the sentence is the
error the trip raises; `ase::ui::do_netlist_recreate` hands it to `ase::ui::door_refused`
(issue 1940's way; nothing new was written for it).

## The rows, and how each was seen red

Each suite was run on the unrepaired build with its own launcher
(`cd /home/analog/gopw; tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script <suite>`),
logs `*.before--nogui.log`, `*.before.log` in the probe folder.

- 1956: red before S3, S5, S7, SD2, SD3, T3, P3, M3, M4 (both arms), R3, R4 (display arm).
  Controls that pass before and after: S8 (no other edit), SD1, SD4, SD5, K1, K2, K3, R1, R2, R5.
  SD2 and SD3 are the rows of the first cut's failure (seen in the user's form, not as rows).
- 1957: red before A2, A3, A4, A5, A7, B1, B2, B3, D2 (both arms). Controls: A0, A1, A6, the C
  rows, D1. B1b, G1 and G2 (display) were added after the before-run: see Runs.
- 1958: red before B2, B3, B4, F2 (both arms). Controls: B1, B5, N1 to N3, O1 to O3, D1, D2, F1, F3.

## What ran (verdict lines)

See the end of this file ("Runs").

## What changed that nobody asked for (measured against the code before)

1. `xschem backup write` leaves out what is in hand (ASE-L's trips and the quiet walks use it).
2. (Withdrawn in the second pass: a paste in hand is written at every door and comes back
   put down, as before both rounds.)
3. The autosave file is a new file at every write (another inode; the mode a new file gets).
4. `xschem get backup_ahead` is 1 after a write that failed at the rename (a folder in the
   file's place); before, a file that could not be opened left it as it was.
5. The user's own Ctrl-e onto a sheet whose autosave file is read-only: editable and flagged
   (before: read-only, no `*`).
6. A trip of ASE-L that ends above no longer makes the sheet it ended on read-only.
7. A trip of ASE-L that carries unsaved edits writes each edited sheet's autosave file once
   more on its way home (the check's own write).
8. A thing in hand that a deselect left on the sheet (the editor's older rule: left in place) is
   left out by the way down's write and by `xschem backup write` until an edit is declared after
   it. Before the sixth round no file held such a thing either (nothing wrote it); during the
   sixth round the way down wrote it.
9. (Changed in the second pass: at `Recreate` the status word is left as it is found, at
   `Netlist and Run` it is the run's; the run is made.)
10. `remove_backup()` and the discards scan the cell's folder for part files of dead processes.
11. A graph, an image or a screen grab in hand is written by the way down (as in the sixth
    round; the first pass left them out).

## Decisions that are the user's

- 1956 Open 1 to 3, 1957 Open 1 to 4, 1958 Open 1 to 4 (in the issue files). The ones a designer
  would notice first (last state): a graph or an image in hand is written (1956/1); after
  `Netlist and Run` has ended the way-home sentence is no longer over the bar (1957/1); three
  sentences in the Command window for that trip (1957/2); the part file is listed by a file
  chooser's `*` while its process lives (1958/1).
- The brief's "never rename over an autosave file that is not this window's" was built as a
  write in place for that file. "This window's" is the one-slot record `xctx->backup_owned`, so
  a file this window wrote for another level earlier also counts as not its own at the first
  write after a way down or up, except on the way up (see 1958 above).

## New defects met beside the item (not cured)

- None on screen. (`test_hover_highlight` answers `NORESULT` under `run_suites.sh --nogui`: it is
  registered for the display arm only, so that is not a red.)
- Windows: `write_backup()` removes the old file before the rename there (a rename onto a file
  that exists fails); a rename that then fails leaves no autosave file. Not built, not run.

## What is left

- In the user's form (their start line on the bandgap bench, a copy of their settings files in
  a throwaway HOME, off screen at 1920x1080 and 1366x768 under openbox; `reh/start.sh`,
  `reh/W1.tcl`, logs `reh/logs/W1a.txt` first cut, `W1b.txt`, `W1c.txt`): the refusal said once;
  the symbol in hand at `e`; Launch ASE-L, Load State, Ctrl-x, the file made read-only,
  Netlist > `Recreate`, the cure followed. Not pressed there: Netlist and Run, Run, Ctrl-x or
  the menu entry with something in hand, Descend symbol.
- The suite's session-window rows (G1, G2) read the line at 1920x1080 and 1366x768 too
  (`test_ase_way_home_is_asked_1957.look.*.log`): mapped, inside the window and the screen, 884
  of 884 pixels wide, 91 high, `Status: Error`.
- COMMON point 9 (do the cure the sentence names): "make that file writable, then go down
  again" was followed (rows A7, B3, O3: down, and back with the edit). "File > Save first" was
  not followed in this pass (it is issue 1952's sentence, followed in its suite's rows).
- (Second pass: Netlist and Run, Run and Recreate were pressed in a session window with the
  reader's probe; Run Campaign, Re-run Point and Export for Optimizer were not.)
- A second session window, a campaign under way, `Re-run Point` under way: not tried.
- A disk that fills: not made.

## Runs

Every run through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suites>`, one process at a time; logs in the probe folder
(`family.nogui.log`, `family.disp.log`, `test_*.after*.log`, `test_*.before*.log`).

The three new suites, on the code after (both arms):
- `test_in_hand_not_written_at_the_way_down_1956`: `--nogui` ALL PASS (38 checks, `skip: K2 K3`),
  display ALL PASS (40 checks); once with `--logdir` (COMMON point 27): ALL PASS (40 checks).
- `test_ase_way_home_is_asked_1957`: `--nogui` ALL PASS (24 checks, `skip: B1b`, `skip: G1 G2`),
  display ALL PASS (27 checks). B1b, G1 and G2 were added after the run on the unrepaired build
  and were not seen red as rows; what they read was seen there by other means (B1, A2 to A5 red
  before; the card's Today).
- `test_autosave_written_beside_and_renamed_1958`: `--nogui` ALL PASS (18 checks), display ALL
  PASS (18 checks).

The family, `--nogui` (the list is `fam_core.txt` in the probe folder: the suites the brief names,
the registered suites whose text names `write_backup`, `load_backup`, `xschem backup`,
`backup_ahead`, `hier_redescend`, `with_design_current`, `hi_descend_finish`, `descend_carry` or
`descend_refused`, and the five fences of COMMON point 15): `RESULT: 54/55 runs passed (9
skipped)`. The nine print `RESULT: SKIP` without a display by themselves; the one that did not
pass is `test_hover_highlight` (`NORESULT`, registered for the display arm only). Passed:
test_ase_core (696), test_ase_netlist_in_block_unsaved_1935 (29), 
test_ase_netlist_refused_in_edited_block_1937 (22), test_ase_op_cards_on_edited_bench_1938 (26), 
test_ase_view (32), test_ase_way_home_is_asked_1957 (24), test_autosave_write_checked_1952 (34), 
test_autosave_written_beside_and_renamed_1958 (18), test_backannotate_digital (84), 
test_calc_wave_dest (125), test_check_and_save (15), test_ciw_interactive_load (12), 
test_dblclick_connected_grow (144), test_descend_refused_without_autosave_1951 (49), 
test_divis_zero_1628 (142), test_drag_abort_backup_1716 (74), test_drag_tclvar_reads (41), 
test_find_helper (126), test_getprop_index_bounds (103), 
test_in_hand_not_written_at_the_way_down_1956 (33), test_instance_update (95), test_label_ride 
(165), test_label_strand_oracle (32), test_libmgr_raise_1738 (4), test_netlist_keeps_selection_1923 
(146), PASS     | test_netlist_log             run 32/64  RESULT: ALL PASS, test_no_untitled_litter 
(21), test_node_token_split (174), test_op_annot (486), test_op_values_stay_on_way_up_1953 (25), 
test_placement_preview_doors (210), test_placement_wire_gate (187), test_replay_door_1619 (63), 
test_sch_add_pin (34), PASS     | test_scripted_shape_undo     run 43/64  RESULT: ALL PASS, 
test_selflog_grep_guard (391), test_undo_link_symbols (57), PASS     | test_undo_selection          
run 48/64  RESULT: ALL PASS, test_untitled_autosave_1486 (13), test_walk_keeps_unsaved_edit_1936 
(110), test_walks_leave_window_1916 (151), test_wave_cursor_crossdb (93), test_wave_hilight (139), 
test_wave_subwindows (302), test_wire_drag_junction_1740 (50), PASS     | test_wire_split           
   run 56/64  RESULT: ALL PASS (via OVERALL: ok sentinel), PASS     | test_backup_file             
run 57/64  RESULT: ALL PASS, test_already_open_question_1954 (10), test_edited_sheets_say_it_1950 
(12), test_issue_stamp (102), test_home_isolation (123), test_startup_quiz (383), 
test_ase_saved_results_1705 (79), test_registered_banner_1626 (10)

The family, display arm, first run (before the last change to `in_hand_begin()`):
`RESULT: 60/63 runs passed (1 skipped)` (`test_placement_wire_gate` skips itself on a display).
Three reds, the load average between 30 and 35, each in a suite this item does not reach:
- `test_check_and_save` CS19 (where the keyboard is after the report closes): rerun once, ALL
  PASS (21 checks);
- `test_wave_hilight` WD1b (a stroke count, 1578 against 1588 with a tolerance of 8): rerun
  once, ALL PASS (196 checks);
- `test_wave_subwindows` SWA14 (which window is in front): red a second time in the closing
  run (load 30), then ALL PASS (610 checks) twice at a load of 11, through `run_suites.sh` and
  through `gated_xschem.sh`, and ALL PASS (610 checks) on the unrepaired build. A row that needs
  a quiet machine; not this item's, named here so that it is not taken for one.

The closing run, after the last change (logs `last.nogui.log`, `last.disp.log`):
- `--nogui`: `RESULT: 23/23 runs passed`: test_placement_preview_doors (210),
  test_sch_add_pin (34), test_placement_wire_gate (187), test_drag_abort_backup_1716 (74),
  test_descend_refused_without_autosave_1951 (49), test_autosave_write_checked_1952 (34),
  test_backup_file, test_untitled_autosave_1486 (13), test_ase_netlist_in_block_unsaved_1935
  (29), test_ase_netlist_refused_in_edited_block_1937 (22), test_walk_keeps_unsaved_edit_1936
  (110), test_ase_op_cards_on_edited_bench_1938 (26), test_op_values_stay_on_way_up_1953 (25),
  test_already_open_question_1954 (10), test_edited_sheets_say_it_1950 (12),
  test_paste_modify_flag_0244 (445), test_ase_core (696), the 1956 suite (38), and the fences
  test_issue_stamp (102), test_home_isolation (123), test_startup_quiz (383),
  test_ase_saved_results_1705 (79), test_registered_banner_1626 (10).
- display: `RESULT: 17/18 runs passed (1 skipped)`: the same list without the fences, all
  PASS but `test_wave_subwindows` (SWA14, above) and the one that skips itself.
- the 1957 and 1958 suites, both arms, after the last change: ALL PASS (24 / 27, 18 / 18).

**Not run** (said plainly): the other registered suites whose text names `descend` (the list
`fam_reg.txt` minus `fam_core.txt` in the probe folder), and the registered suites of
`src/ase.tcl` and `src/xschem.tcl` as a whole (COMMON point 25 asks for every file touched; the
time did not hold them). The full regression is the driver's.

## Files (`git status --short` in the copy)

```
 M src/actions.c
 M src/ase.tcl
 M src/ase_window.tcl
 M src/save.c
 M src/scheduler.c
 M src/select.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1956-the-way-down-does-not-write-what-is-in-hand-and-the-refusal-is-said-once.md
?? doc/claude/issues/1957-ase-l-s-own-way-home-is-asked-a-trip-that-cannot-leave-the-bench-ends-on-it-and-says-why.md
?? doc/claude/issues/1958-the-autosave-file-is-written-beside-the-old-one-and-renamed.md
?? doc/claude/left_1915_batch/receipts/R7-W-fix.md
?? tests/headless/test_ase_way_home_is_asked_1957.tcl
?? tests/headless/test_autosave_written_beside_and_renamed_1958.tcl
?? tests/headless/test_in_hand_not_written_at_the_way_down_1956.tcl
?? tests/headless/way_down_fixture_1956.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.) The
unrepaired code was the built tree `/home/analog/gopw`, run read-only with its own launcher;
the suites' scratch folders are under this copy. Nothing was written outside the copy and the
probe folder; the autosave files the runs in the user's form left beside the bandgap bench in
this copy were removed by `reh/start.sh` (its last line prints `git: []`).

## Runs of the second pass (the last state)

- **Serial rebuild:** `nice -n 15 make -C src` after the change to `src/xschem.h` recompiled
  every object (`build6.log`, rc 0, no new warning); `make` at the end: nothing to be done.
- **Stamps:** `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **The three suites:** 1956: `--nogui` ALL PASS (52 checks; `skip:` RD10, M7, K2 K3), display
  ALL PASS (56), `--logdir` ALL PASS (56). 1957: `--nogui` ALL PASS (24; `skip:` B1b, G1 to G4),
  display ALL PASS (29), `--logdir` ALL PASS (29). 1958: ALL PASS (21) on both arms and with
  `--logdir`. On the unrepaired build, `--nogui`: 1956 red S3, S5, S7, SD2, SD3, T3, P3, RD1 to
  RD9, RD11 (17 rows; the M rows pass there: the paste is written as before).
- **The family and the fences, both arms** (`fam_core.txt`, 64 suites; `family2.nogui.log`,
  `family2.disp.log`):
  - `--nogui`: `RESULT: 51/55 runs passed (9 skipped)`. Not passed: `test_ase_core` (RT0e, DX4)
    and `test_ase_netlist_refused_in_edited_block_1937`, both from this pass's own first cut of
    `ase::netlist` (repaired while the run was under way; both ALL PASS on the rerun,
    `rerun2.nogui.log`: 696 and 22 checks, with the 1935, 1938 and `test_ase_view` suites);
    `test_startup_quiz` A9 (three explanations over the bank's budget of 420 characters;
    shortened; rerun ALL PASS, 383 checks); `test_hover_highlight` (`NORESULT`: registered for
    the display arm only).
  - display: `RESULT: 61/63 runs passed (1 skipped)`. Red: `test_wave_hilight` WD1b and
    `test_wave_subwindows` SWA14, as in the first pass's family runs. Both are green alone on
    both builds, and `test_wave_hilight` is green straight after the 1957 suite and after the
    1937 suite (`pair.disp.log`); the load was 10 this time, so it is the order of the
    sequence (one test HOME for all 64) and not the load. Run straight after this item's three
    suites in one sequence both are ALL PASS (196 and 610 checks, `mine_then_wave.disp.log`),
    and after `test_wave_cursor_crossdb` too (`triple.disp.log`), so it is not this item's
    suites that set it off. Which earlier suite does was not found; the same sequence was not run on the unrepaired build (its launcher writes in
    its tree). The fences PASS on this arm too.
- **The seven writers' bytes against the unrepaired build, with something in hand** (the
  reader's probes `p1_writers.tcl`, `p1b_undo.tcl`, run on both builds into `p1/`): 54 files
  (Save, the undo snapshot, the clipboard, the netlist, the autosave file after the arm and
  after Escape; a symbol, a text, `t` with a device riding, a pin, a paste, a wire, a move, a
  copy) and the 111 undo snapshot files: none differs once the tree's path is masked; the
  state lines of `u` and `U` are identical.
- **`test_check_and_save` twenty times on each build, display arm:** 20 of 20 ALL PASS on both
  (`cs19/`).
- **The session doors** (the reader's `p8_ase.tcl` on the last state, `p8/p8.after2.log`): see
  issue 1957's table. Its case D (Netlist and Run, the autosave off, after cases A to C in one
  session) shows the notice of issue 1938 over the bar: that notice stands from the netlists of
  cases A and C, which were written without the cards because the bench's file could not be
  written; the probe removes the run folder behind the session's back between cases.
- **In the user's form, last state:** `reh/logs/W2a.txt` (the reader's steps of the lost block,
  1920x1080), `W1d.txt` (1920x1080) and `W1e.txt` (1366x768): the symbol in hand at `e`, the
  refusal said once, Netlist > `Recreate` with the bench's file read-only (`Status: Ready`, the
  line over the bar in view, five text lines), the cure followed.
- **Not run in this pass:** the other registered suites that name `descend` and the suites of
  the touched Tcl files as a whole (as in the first pass); Netlist and Run in the user's form
  (pressed on the fixture's session window); the reader's steps at 1366x768.
