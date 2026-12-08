# R9-E: two xschem on one bench: the way back up, Quit's `Yes` and a close look at the file of the level above (issue 1999)

Tree: `/home/analog/g9e`, on top of `bf872871b`, not committed. Probes, logs and pictures:
`/home/analog/gbs15/R9/E/`. Cards:
`quit-yes-for-the-bench-from-inside-a-block-saves-another-sessions-sheet-over-your-edit` and
`close-inside-a-block-removes-another-sessions-file-of-the-bench-above`, both `repair`.

## Procs and C functions changed or added (for the join; the LAST state, after the repair)

Added, `src/save.c`: `level_backup_forget()`, `level_backup_as_noted()` (static),
`level_backup_note()`, `level_backup_copy_to()`, `level_backup_replaced()`,
`level_backup_removed_here()` (static), `level_backup_held_write()`, `level_backup_return()`,
`carry_check()` (static: the former body of `descend_carry_check()`), `walk_carry_check()`;
one static variable `load_content_from`.

Changed:
- `backup_note_identity()` (`src/save.c`): one more loop, the records of the levels above.
- `load_schematic()` (`src/save.c`): its one `my_fopen(name, ...)` reads `load_content_from`
  when that is set (3 comment lines, 1 changed line).
- `descend_carry_check()` (`src/save.c`): now a wrapper of `carry_check(verb, 0)`; the body
  gained two places for a walk, and the last clause of its sentence for a file that is not
  this session's reads "and its edits are then in no file".
- `remove_backup()`, `remove_backup_file_if_owned()`, `drop_owned_backup()` (`src/save.c`):
  one call of `level_backup_removed_here()` beside each removal.
- `ask_drop_unsaved()` (`src/save.c`): the removal of a level above asks
  `level_backup_as_noted()`; both removals call `level_backup_removed_here()`; the record is
  forgotten with the mark.
- `descend_symbol()` (`src/save.c`): one line after each of its two `sch_backup_mine[]` lines.
- `descend_schematic()` (`src/actions.c`): one line after its `sch_backup_mine[]` line.
- `copy_hierarchy_data()` (`src/actions.c`): one line after its `sch_backup_mine[]` line.
- `go_back()` (`src/actions.c`): only the block that reads the level above: `int theirs =
  ...level_backup_replaced(...)`, `if(theirs) level_backup_return(filename, set_title,
  theirs); else if(...)`, and `if(!theirs) level_backup_forget(xctx, xctx->currsch);` as the
  block's last line. No local, no line after `log_action`, no `return` added.
- `free_xschem_data()` (`src/xinit.c`): one line.
- the dispatcher's `backup` branch (`src/scheduler.c`): `held <file>` and `foreign [verb]`.
- `Xschem_ctx` (`src/xschem.h`): six fields after `sch_backup_mine[]` (`sch_backup_st[]`,
  `sch_backup_nsec[]`, `sch_backup_known[]`, `sch_backup_copy[]`, `sch_backup_copy_len[]`,
  `sch_backup_cell_time[]`); six prototypes after `level_backup_is_mine()`.

Tcl, `src/xschem.tcl`: added `way_up_file_lost_stop`, `newwin_foreign_refusal`; changed
`hierarchy_carry_saves` (two lines around its `xschem go_back 0`), `quiet_walk_refusal` (one
block before its write), `open_sub_schematic` (one line before each of its two
`newwin_capture_unsaved` calls), `hi_descend_newwin` (one line before its
`newwin_capture_unsaved` call). There is no `way_up_file_box` any more. C sets the Tcl
variables `::way_up_file` (`kept` or `lost`), `::way_up_file_msg`, `::way_up_file_brief`,
`::walk_refused_msg` (it reads `XSCHEM_TMP_DIR`, as `open_tmpfile()` always did).

Other files: `src/startup_quiz_bank.tcl` (three questions, a topic of their own),
`tests/headless/test_level_file_of_another_session_1999.tcl` (new),
`tests/run_regression.tcl` (one line in each list, before the last entry),
`tests/headless/test_quit_asks_first_1978.tcl` (the words of its `note:` line J1 and the
comment over it), `doc/claude/issues/1980-*.md` (its Limit on the levels above points here),
`doc/claude/issues/1951-*.md` (the quoted last clause of the way down's sentence),
`doc/claude/issues/1999-*.md` (new).

**The sections from "What is built" to "The last runs" describe the FIRST CUT. The last
section, "The repair after the second reader", is the last state: there is no box, the bytes
go through the session's temporary folder and not beside the cell, a file that is gone or
cannot be read brings the bytes back too, and the first cut's finding F1 is cured.**

## Files changed (`git status --short`, not committed)

```
 M doc/claude/issues/1980-edits-thrown-away-are-not-offered-back.md
 M src/actions.c
 M src/save.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_quit_asks_first_1978.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1999-two-xschem-on-one-bench-the-way-up-and-the-close-look-at-the-file-of-the-level-above.md
?? doc/claude/left_1915_batch/receipts/R9-E-fix.md
?? tests/headless/test_level_file_of_another_session_1999.tcl
```

(Since the repair after the second reader also: ` M src/scheduler.c` and
` M doc/claude/issues/1951-with-the-autosave-off-the-way-down-from-an-edited-sheet-is-refused-and-names-the-two-ways-out.md`.)

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as given.) Issue number
1999 is used. Nothing was written in another tree; `/home/analog/gopw` was run, not changed.

## What is built

**"Today", measured first** on the unrepaired code (`/home/analog/gopw`, the same commit) with
a real second xschem, still running, through the suite's rows (`before5_--nogui.log`,
`before5_gui.log`): both cards are as written. The way up shows the other session's sheet as
this window's (U1 before: V1 back, R1 gone, marked); Quit's and Ctrl-w's `Yes` save it into
the cell (Q1 to Q3); `No`, `No` and the `OK` of a close remove the other session's file (N1
to N4). Nothing else held the bench: the way down clears the undo list and throws the sheet
away, so the autosave file was the only copy of this window's bench.

**The record.** Where the way down sets `sch_backup_mine[]`, `level_backup_note()` notes what
the level's file is (the note issue 1980 keeps for the sheet on screen, `backup_owned_st`:
device, inode, size, time; no second identity), the cell file's time as the window knew it,
and reads the file's bytes into memory. The user's own way down has just written that file
(`descend_carry_check()`), so the bytes are the sheet the way up would have read. A tab of the
same session that writes the path renews the record of every other tab's level above
(`backup_note_identity()`), so one xschem with two tabs is as before.

**The way back up** (`go_back()`): `level_backup_replaced()` answers 1 only when the record is
known, the file is there and it is not the file noted. Then `level_backup_return()`: the file
is not read, written or removed; the claim on its path is given up; the bytes go into a part
file beside the cell (the name `write_backup()` uses, so a relative symbol is found and
`backup_part_sweep()` knows the file), are loaded, and the part file is removed at once. The
sheet comes back flagged and nothing is written (`backup_ahead` is set). One sentence: whole to
the Command window, short on the status line, and for a way up made by hand in a box that does
not wait (`way_up_file_box`). When the bytes cannot be brought back, the cell is read as saved
and the sentence says the edits are gone; a close's walk that was answered `Yes` for that sheet
stops there with the sentence in a box (`way_up_file_lost_stop`).

**The close** (`ask_drop_unsaved()`): a level above is removed only when
`level_backup_as_noted()`, as the level on screen is since issue 1980. The `No` of Quit and
Ctrl-w for the level above needed nothing more: the way up no longer takes the file, so
`xschem backup drop` finds it is not this window's.

**In the user's form** (their start line on a scratch copy of the workarea in a copy of their
settings, the Tip of the day on and closed with its `Close`, keys and clicks generated, the
second xschem a real one on the same scratch root; `reh/logs/e1_*.txt`, `e2y_*.txt`,
`e2n_*.txt`, at 1920x1080 and 1366x768):
- V4 deleted on `tb_bandgap`, Ctrl-x into `x1`, the second xschem deletes V3; Ctrl-e: the
  window shows its own bench (V4 gone, V3 there, `*`), the other xschem's file is the same
  (md5), the box is 752x220 at +1160+117 (1920) and +606+117 (1366), `OK` in view both times.
  The same with the Tip of the day left up (`e1tip_1366.txt`).
  The status line's words fit its label (799 of 874 px) but the label is below the screen's
  edge at the user's saved window size (by 10 px at 1920x1080, by 322 at 1366x768: the card
  `status-line-below-the-screen-edge-at-the-saved-window-size`, left by the user): that is why
  the box.
- Ctrl-x again: `Not going down: save the other session and Reload here, or close it and Save
  here.`; the other xschem's file the same.
- File > `Reload`, `Yes`: the bench as saved; the other xschem's file the same.
- File > `Quit Xschem` from inside the block, `Yes`: the cell holds this window's edit (no
  V4, V3 there). `No`: the cell as it was, the other xschem's file there with its own sheet.
- The cell's folder made read-only before File > `Quit Xschem`, `Yes` (`e3_*.txt`, the Tip of
  the day left up): the box `Quit stopped.` with the sentence, 744x220, `OK` in view on both
  screens; afterwards xschem is still there on the bench as saved, the cell and the other
  xschem's file as they were. Its short form fits the status line's label (758 of 874 px).

**The cures the sentences name, followed** (rows U4, U4b, U5; `reh` STEP 6): File > Reload
here; save in the other session, then File > Reload here (this window shows the other
session's saved sheet, no autosave file left); the other session closed, then File > Save
here (the cell holds this window's edit). Each did what the sentence says.

**Neighbouring states tried:** the block edited too (U6, Q1, N1); two levels down with both
levels' files replaced (U10); the autosave switched off inside the block (U8) and before the
way down (L3); the other session saved the cell meanwhile (U9: the save here asks first);
ASE-L's trip from inside the block (U11: reads this window's bench; its way home is refused
by issue 1957's rule and it says so); a second tab of this session on the bench (O7, O8: as
before); a tab made from inside the block with Alt-e (O9: both tabs come back to this
session's bench); the file gone (O5: as before); the folder not writable at the way up (L1,
L2, L2b); a read-only block (the user's form). Not tried: a second ASE-L session window, a
campaign or a run under way (the change is not on their path); a symbol level
(`descend_symbol()`: the same two lines, not driven).

**What changed that nobody asked for** (measured against `/home/analog/gopw`): all of it is
under "What the driver must decide" below. One xschem alone: rows O1 to O8 are green before
and after.

## Suite and runs

`tests/headless/test_level_file_of_another_session_1999.tcl`, registered in `hcases` and
`dcases`. On this tree: `--nogui` 27 checks, display arm 33 checks, `--logdir` 33 checks, all
pass (`rs_--nogui.log`, `rs_gui.log`, `rs_--logdir.log`).

Seen red on the unrepaired build (`/home/analog/gopw/tests/headless/gated_xschem.sh` with this
suite's file; `before5_*.log`): `--nogui` 20 red (U1 to U11 without U2b and U4b, Q1 to Q3, N1,
N2, L1, L2, L2b, L3), display arm 24 red (those and U2b, N3, N4, O9). Green before and after,
by design: U4b (a cure followed), U2b without a display, O1 to O8 (one xschem alone).

Family and fences, one suite at a time, both arms, in four runs (`fam_p1.txt`, `fam_p2.txt`,
`fam_p3.txt`, `fam_p4.txt`, logs `fam_p<n>_<arm>_<suite>.log`): the verdicts are in the last
section of this receipt.

Quiz: `way-up-other-session-file` and `close-in-block-leaves-other-session-file`, topic
`Two xschem on one bench` (new; `Autosave`, `Hierarchy` and `Saving and closing` are full).

## Gaps I know of

- THE FILE GONE is as before (F1 below): the other session's File > Save removes the autosave
  file, and this window's way up then reads the cell as that session saved it, its own edit
  gone, nothing said. Measured on every run by the suite's `note:` line O5b.
- A script's quiet way down (`xschem descend 1 2`) from a bench that came back from the kept
  bytes leaves no mark: a later way up reads the cell as saved (the suite's `note:` line "U
  (what is left)"). The user's own way down and ASE-L's way home are refused there.
- A level whose file the window could not vouch for at the way down (the record not known:
  only after a write that failed, which the user's way down refuses) goes up as before, and
  its file is left at a close.
- ASE-L's trip was driven through `ase::with_design_current` in the suite, not through the
  session window. `descend_symbol()` was not driven.
- The suite named in the brief as `test_descend_newwin_refusal_1773` is not in this tree; I
  ran `test_descend_newwin_return` and `test_rdw_window_1245` (which names issue 1773) in its
  place; neither is registered, nor is `test_backup_file`, which was run too.
  `test_rdw_window_1245` has one red row on the display arm, HT5 (`.statusbar.10` does not
  take the annotation sentence), red on the unrepaired `/home/analog/gopw` alike
  (`gopw_gui_test_rdw_window_1245.log`); `tests/run_regression.tcl` says why that suite is in
  no list (issue 1655). Not this item's.
- Between the look at the file and its read on the way up there is no second look (a
  replacement in those microseconds is read as before).
- The part file the bytes go through at the way up is made as `write_backup()` makes its own
  (the default mode), and lives for the length of one load.
- The box of the way up was driven with the Tip of the day left up and with it closed; not
  with the main window minimized (Ctrl-e cannot be pressed there).

## Findings

### F1 (MEDIUM, older; the other face of a card the user left; CURED in the repair, rows G1 and G2): the other session's Save removes the file under this window

This window deletes V1 on the bench and goes down; the other xschem deletes R1 and SAVES.
`remove_backup()` after its save removes the autosave file by its path. This window's way up
finds none and reads the cell: V1 is back, R1 gone, no mark, nothing said. See it: the
`note:` line O5b in any log of the suite. With the bytes this window now keeps, the way up
could bring the edit back; inside one xschem a second tab's Save removes the file too, and
there it would change what the first tab shows, so it was not built (issue 1999, Open 1).

### F2 (LOW, a flake under load): `test_file_doors_ask_1959` row T2

Red once in the first family run (`box-never-seen`, a box polled for 6.5 s) with the load
average above 8; green at the rerun and in every run after it.

## What the driver must decide

(After the repair, the open points are in the last section, "The repair after the second
reader": its Gaps. The list below is the first cut's; its points 1 to 5 were ruled.)

1. F1: build the file-gone face (for another session's removal only, or for a second tab's
   too), or leave it with the card the user left.
2. The way up shows this window's own bench from bytes kept in memory (issue 1999, Open 2);
   the alternatives were the saved cell with a sentence, or a refused way up.
3. Quit's `Yes` saves this window's edit and ends; the sentence about the other session is
   then only in the Command window, which closes (Open 3). The save removes the other
   session's autosave file (`remove_backup()`: the card
   `file-save-removes-the-cells-autosave-file-whoever-wrote-it`, left by the user).
4. A box at the way up made by hand (Open 4): new, only with two sessions on one bench.
5. A save after such a way up asks `Has been changed since opening. Save anyway?` when the
   other session saved the cell meanwhile (Open 5): new.
6. The words of the `note:` line J1 of `test_quit_asks_first_1978.tcl` were changed (item C
   may change that suite too): one `puts` line and the comment over it.

## The last runs: family and fences

One suite at a time through `tests/headless/run_suites.sh`, `--nogui` and then the display
arm on a private Xvfb. The whole family, the fences and the suites that read the changed
files ran on the binary before the last change (`/home/analog/gbs15/R9/E/fam_p3.txt`,
`fam_p3b.txt`); the last change only shortened the two status-line forms (the short form of
the sentence that says the edits are gone needed 1063 px of the status line's 874 at the
user's window size), and after it the closing run was made on the last binary (`fam_p4.txt`):
this item's suite, `test_discard_removes_autosave_1980`, `test_quit_asks_first_1978`,
`test_way_down_refused_stays_1982`, `test_close_other_window_1720`,
`test_drag_abort_backup_1716`, `test_untitled_autosave_1486`,
`test_descend_refused_without_autosave_1951`, `test_autosave_write_checked_1952`,
`test_in_hand_not_written_at_the_way_down_1956`, `test_file_doors_ask_1959`,
`test_walk_keeps_unsaved_edit_1936`, `test_ase_way_home_is_asked_1957`,
`test_go_back_readonly_1905`, `test_snprintf_fmt_1608`, `test_no_untitled_litter` and the
seven fences: PASS on both arms (`test_close_other_window_1720` skips itself without a
display). The verdicts of the whole run before it:

- This item's suite: `--nogui` 27 checks, display 33, `--logdir` 33: all pass.
- Family (`fam_p3.txt`): `test_discard_removes_autosave_1980`, `test_quit_asks_first_1978`,
  `test_way_down_refused_stays_1982`, `test_backup_file`, `test_descend_newwin_return`,
  `test_close_other_window_1720`, `test_drag_abort_backup_1716`, `test_untitled_autosave_1486`,
  `test_descend_refused_without_autosave_1951`, `test_autosave_write_checked_1952`,
  `test_in_hand_not_written_at_the_way_down_1956`,
  `test_autosave_written_beside_and_renamed_1958`, `test_file_doors_ask_1959`,
  `test_already_open_question_1954`, `test_block_beside_bench_question_1961`,
  `test_go_back_readonly_1905`, `test_walk_keeps_unsaved_edit_1936`,
  `test_ase_netlist_in_block_unsaved_1935`, `test_op_values_stay_on_way_up_1953`,
  `test_ase_way_home_is_asked_1957`, `test_save_written_beside_and_renamed_1974`,
  `test_other_writes_say_it_1975`, `test_alt2_new_tab_and_menu_keys_1981`,
  `test_edited_sheets_say_it_1950`, `test_ase_way_home_three_doors_1983`,
  `test_wait_marks_same_window_1963`, `test_given_up_leaves_no_step_1977`,
  `test_undo_snapshot_checked_1973`, `test_no_untitled_litter`: PASS on both arms, but
  `test_close_other_window_1720` without a display (it skips itself: `RESULT: SKIP (no X)`).
- Fences: `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_ase_simchoice_1395`,
  `test_fluid_capture_1817`: PASS on both arms.
- `test_rdw_window_1245`: PASS without a display; on the display arm its row HT5 is red, here
  and on the unrepaired tree (see Gaps).
- Suites that read the text of the files this item changed (`fam_p3b.txt`):
  `test_snprintf_fmt_1608`, `test_selflog_grep_guard`, `test_mem_undo_header_1914`,
  `test_undo_dir_fail_1725`, `test_netlist_holds_window_1924`, `test_startup_guard_0663`,
  `test_lib_dialog_wayout_0999`, `test_reopen_readonly`, `test_descend_goback_selflog`,
  `test_descend_untitled_preserve`, `test_replay_door_1619`: PASS on both arms.
  `test_statusmsg_hold_0248` and `test_prop_form_readonly` PASS on a display and skip
  themselves without one; `test_placement_wire_gate` PASS without a display and skips itself
  on one. `test_descend_doors_1228` (registered for the arm without a display only): PASS
  there; on the display arm `1 FAILED (0 passed)`, the same on the unrepaired tree
  (`gopw_gui_test_descend_doors_1228.log`). `test_ciw` (in no list): `NORESULT` on both arms,
  the same on the unrepaired tree (`gopw_nogui_test_ciw.log`).
- In the run before (`fam_p2.txt`): the same verdicts, and `test_startup_quiz` red once
  without a display for a proof of this item's own question that quoted a line of `go_back()`
  as it was before the box (corrected; green since). In the first run (`fam_p1.txt`): this
  suite's L2 red on a display (the box of the row before arrived late: the row now lets it
  come first), and F2.
- The full regression was not run (the driver's).

## The repair after the second reader (rulings `/home/analog/gbs15/R9/rulings9_E.md`)

The sections above describe the first cut; where they differ, this section is the last state
(the issue file is rewritten to it). Logs of this part: `/home/analog/gbs15/R9/E/r2_*`.

### What changed, by function

`src/save.c`
- `level_backup_replaced()`: answers WHY the file is not taken (0 take it as before; 1 written
  by something else; 2 gone and not removed by this process, bytes kept; 3 the noted file
  cannot be opened for reading, bytes kept). Same name and arguments.
- `level_backup_return()`: third argument `why`. The bytes go through `open_tmpfile()` (the
  session's temporary folder, `XSCHEM_TMP_DIR`), not through a part file beside the cell;
  `load_schematic()` reads the sheet from there under the cell's own name (new static
  `load_content_from`, read at the one `my_fopen` of `load_schematic()`), so name, folder and
  symbol search are the cell's. The claim on the path is given up only for why 1. Shown bytes
  are forgotten there; bytes that could not be read back stay (only the note is voided). Four
  sentences (written by something else, gone, cannot be read; and the two that say the sheet
  is as saved: bytes still held, or no bytes kept). No box.
- new `level_backup_removed_here()` (static), called where this process removes an autosave
  file: `remove_backup()`, `remove_backup_file_if_owned()`, `drop_owned_backup()`,
  `ask_drop_unsaved()` (both removals). It voids the note and the bytes every tab keeps of
  that path for a level above: one xschem with two tabs is as today.
- new `level_backup_held_write()` (`xschem backup held <file>`).
- `descend_carry_check()` is now a wrapper of the new static `carry_check(verb, walk)`; its
  body gained two places (`if(walk && !(on && exists && !mine)) return 1;` after the tests,
  and the `if(walk) { ... return 0; }` before the status line). New `walk_carry_check()`
  (`xschem backup foreign [verb]`). The last clause of the way down's sentence for a file
  that is not this session's now reads "and its edits are then in no file" (it said "lost on
  its own way back up", which this repair made untrue); the quote in issue 1951's file
  follows.
`src/actions.c`, `go_back()`: the local `level_file_said` and the box's lines after
`log_action` are gone; in the block the call is `if(theirs) level_backup_return(filename,
set_title, theirs);` and the last line is `if(!theirs) level_backup_forget(xctx,
xctx->currsch);`. No `return` was added anywhere in `go_back()`. `descend_schematic()` and
`descend_symbol()` are as in the first cut: `level_backup_note()` only reads the file, and
sits before the `sch_readonly[]` line.
`src/scheduler.c`: `xschem backup held <file>` and `xschem backup foreign [verb]`.
`src/xschem.h`: prototypes (`level_backup_return()` with `why`, `level_backup_held_write()`),
the comment of the fields.
`src/xschem.tcl`: `way_up_file_box` is removed; `quiet_walk_refusal` asks `xschem backup
foreign` before its write and answers that sentence; new `newwin_foreign_refusal`, called
before each of the three `newwin_capture_unsaved` calls (`open_sub_schematic` twice,
`hi_descend_newwin`); `way_up_file_lost_stop`: comment and one sentence.
`src/startup_quiz_bank.tcl`: two proofs follow the code; one question added
(`other-session-save-keeps-my-bench`, same topic, three of six).

### The rulings, one by one

- F1 + F4 + the builder's F1 + F7 (one rule): built. Rows G1 (the reader's C7: both sessions
  a level down, Quit `Yes` here; the other session's way up shows its own bench with its
  `*`, and its save asks first), G2 to G2d (the reader's C8: the other session's File > Save;
  both cures of the sentence followed), G3 (one xschem, the file removed by hand), G4 to G4c
  (one xschem, the file unreadable: the bench, not an empty sheet; no `Unable to open file`
  alert; the status line names no save of an empty sheet), L1 to L1c (the temporary folder
  takes no file: the bytes are held, `xschem backup held <file>` writes them, File > Open
  shows them), L4 (the cell's folder read-only: the bench all the same, nothing made beside
  the cell), O10 (one xschem, a second tab SAVES the bench: the first tab reads the saved
  cell, as today), O7 and O8 (as before).
- F2, F3, F6: the box is out. Rows U2b (the status line's label and the Command window's
  text as shown, the sentence once), U2c (no alert, no `.alert` window, the keyboard on
  `.drw` before and after), G2b.
- F5: `quiet_walk_refusal` refuses beside a file that is not this window's, with the way
  down's sentence, before its write. Rows W0 (the guard), W1 (`traversal`), W2
  (`op_annot::save_cards`), W3 (`sky130_sch_expand`), W4 (`ase::op_cards_capture`: ASE-L says
  `ASE: no device OP save cards were added` with the sentence), each reading the other
  xschem's file byte for byte; W5 (nobody else: the guard refuses nothing). A sibling of the
  same cause, not named by the reader, is cured with it: the doors into a new tab or window
  wrote the same file (`newwin_capture_unsaved`); rows W6, W7 (Alt-e: refused, no tab made).
- F8: rows read what is shown (above); the Limits of the issue file are rewritten.
- The lines ruled "stays / CONFIRM CARD" (the bytes kept in memory; Quit's `Yes` saves and
  ends; the save asks `Has been changed since opening`) are as they were.

### Seen red

On the unrepaired `/home/analog/gopw` with this suite's file (`r2_before_--nogui.log`,
`r2_before_gui.log`): without a display 35 rows red (U1 to U11 without U4b, Q1 to Q3, N1, N2,
L1 to L4, G1, G2, G2c, G3, G3b, G4, G4c, W0 to W4), on a display 42 (those and U2b, N3, N4,
G2b, W6, W7, O9). Green there by design: U2c (no box on that build either), U4b, G2d, G4b,
W5, O1 to O4, O6 to O8, O10.
Against the FIRST CUT (its binary is not kept): the reader's probes on it are the red state of
G1 (`p1` C7), G2 (`p1` C8; also this suite's own `note:` line O5b in the first cut's log
`/home/analog/gbs15/R9/E/full_gui.log`: `V1-on-the-sheet=1 R1-on-the-sheet=0 mark=0 said={}`),
G4 (`p1` C2, `p5` O.8), U2c (`p2` G1), W0 (`p7` Q.1); L4 is the first cut's row L1 turned
round (there: `lost`). W6 and W7 were not seen red on the first cut (read:
`newwin_capture_unsaved` wrote with `xschem backup write`; red on the unrepaired build).

### Runs of this part (last binary; one suite at a time, private Xvfb for the display arm)

- This suite: 43 checks without a display, 55 with one; three times on each arm
  (`r2_rs_*_1.log` to `_3.log`), once more on each after the last change of the suite's own
  cleanup (`_5.log`), once with `--logdir` (55): all pass.
- The reader's family (`r2fam_a.txt`): without a display 34 suites and 16 more of this part's
  doors: PASS, but `test_close_other_window_1720`, `test_cmdmode_descend_0201` and
  `test_traversal_flag_leak` (they skip themselves without a display; the last two then PASS
  on one, `r2_close.txt`), `test_ciw` NORESULT (the same on the unrepaired build), and
  `test_startup_quiz` red once for the new question's explanation, 7 characters over its
  budget (shortened; PASS on both arms since, `r2_close.txt`). With a display the reader's 12
  and 8 more: PASS but `test_rdw_window_1245` (HT5) and `test_descend_doors_1228`, both red
  the same way on the unrepaired build.
- Fences without a display (`r2_close.txt`): `test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`,
  `test_ase_simchoice_1395`, `test_fluid_capture_1817`: PASS.
- The full regression was not run (the driver's).

### In the user's form (this part)

Their start line on a scratch copy of the workarea in a copy of their settings, a real second
xschem on the same root, keys and clicks generated, 1920x1080 and 1366x768
(`/home/analog/gbs15/R9/E/reh/logs/r2e1_*.txt`, `r2e4_*.txt`, `r2e2y_1366.txt`,
`r2e2n_1366.txt`; the simulator's copy first in the PATH, no simulation started):
- The other xschem deletes V3; Ctrl-e here: no box comes, the keyboard is on `.drw` before and
  after, no `.alert` window; this window's bench (V4 gone, V3 there, `*`); the short form
  fits the status line's label (799 of 874 px; the label is below the screen's edge at the
  user's window size, as every status line there); the whole sentence is in the Command
  window. Ctrl-x again: refused. File > Reload, `Yes`: the cell as saved. The other xschem's
  file the same throughout.
- The other xschem deletes V3 and SAVES; Ctrl-e here: this window's bench (V4 gone, V3 there,
  `*`), the sentence of the file that is gone (715 of 874 px on the status line), no box.
  File > Save here: the box `Has been changed since opening. Save anyway?` with `Yes` and
  `No`; not answered `Yes`: the cell stays as the other xschem saved it.
- File > Quit Xschem from inside the block: `Yes`: the cell holds this window's edit; `No`:
  the cell as it was and the other xschem's file there.

### For the join with item H

No `return` was added between the two places of `go_back()`, and nothing writes or touches the
level-above autosave file after the `sch_readonly[]` line of `descend_schematic()`
(`level_backup_note()` opens it for reading, before that line). The repair needed neither.
Of note for H: `level_backup_return()` now also runs when the file is gone or unreadable, and
its answer is still dropped by `go_back()`: 1 is "this window's sheet as at the way down", 0
is "the cell as saved" (`::way_up_file` is `kept` or `lost`).

### Gaps of this part

- A close from inside the block when the bench's file is gone asks nothing about the bench
  (issue 1999, Limits and Open 1; the suite's `note:` line G1). Not built: it is the counting
  of `hierarchy_modified()`, `ask_drop_unsaved()`, `xschem get unsaved_levels` and
  `unsaved_elsewhere` (item C's questions), four places and their rows.
- The ASE-L door of F5 was driven through `ase::op_cards_capture` with a state of two keys,
  not through the session window; the SKY130 door through `sky130_sch_expand` on the suite's
  fixture (no FET on it).
- With one xschem and the autosave on, a sheet with unsaved edits beside an autosave file it
  could never write (a read-only file of an earlier session) is now refused by the walks and
  the new-tab doors with the way down's sentence, where the walks refused with their own
  sentence and the new-tab doors went on (read, not driven).
- The simulator: no probe or rehearsal of this part started a simulation; none used the
  linked binary.

## The last small pass (after the closing read: N1, N2, N3, N4)

Changed, with the number of lines:
- `level_backup_held_write()` (`src/save.c`): rewritten, 28 lines and 8 of comment (it was 14
  and 4). N1: the file is made new (`open` with `O_CREAT | O_EXCL`; without `__unix__`: a
  `stat` and `fopen`), so a name that is there already is not written and no link is followed.
  N2: it writes only while the sheet on screen is the one the bytes are of. It answers 1, 0,
  -1 (nothing held), -2 (another sheet's bytes), -3 (the name is there).
- `level_backup_forget()` (`src/save.c`): 1 line (frees the name below).
- `level_backup_return()` (`src/save.c`): 1 line added in its "as saved" branch (the cell the
  held bytes are of is noted), 1 line changed (the sentence says "a new file of that name").
- `Xschem_ctx` (`src/xschem.h`): 1 field, `sch_backup_held_for[]`, after
  `sch_backup_cell_time[]`.
- the dispatcher's `backup held` arm (`src/scheduler.c`): 14 lines and 6 of comment (it was 3
  and 4): `1`, or one of four sentences.
- the suite: rows L1d (a name that is there: the file just written, the cell's own file, a
  link that leads nowhere: a sentence each time, nothing written, the link's target not made),
  L1e (after File > Open of another cell in the tab: the sentence names the sheet the bytes
  are of, no file made), L1f (the cure it names: that sheet opened in the tab again, the
  command there: written, byte for byte); one word in L1's pattern.
- issue 1999: the first Limit and Open 1 say what Ctrl-w does (it walks up, asks, and `Yes`
  keeps the edit; File > Quit Xschem and a tab's close ask nothing); the status line's cut at
  a narrow window with the reader's width (729 px needed of 677); the `held` Limit; the quoted
  sentence ("a new file"). Open 1 is not built here.

Seen red: on the binary before this pass by the reader's probes (`q1` H.3: the file
overwritten; H.5: the earlier cell's bytes written); that binary is not kept.

Runs (`/home/analog/gbs15/R9/E/r3_close.txt`, `r3_rs_*.log`): this suite 46 checks without a
display and 58 with one; `test_discard_removes_autosave_1980`, `test_quit_asks_first_1978`,
`test_way_down_refused_stays_1982`, `test_descend_refused_without_autosave_1951`,
`test_walk_keeps_unsaved_edit_1936` on both arms (each is in both lists); `test_issue_stamp`
without a display; `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. The verdicts
are in the hand-back and in `r3_close.txt`.

### For the join with item A (issue 1992: its two cases in the way down's check)

Item A changed the one condition `if(exists && !mine)` inside `if(on)` of
`descend_carry_check()`, whose body is now `carry_check(verb, walk)` here. In the joined
`carry_check()`:
- A's two lines `held = exists && !mine && backup_claimed_elsewhere(bak);` and `door = held &&
  xctx->backup_carried && !file_writable(bak);` go right after the four tests (`on`, `have`,
  `exists`, `mine`) and BEFORE this item's line for a walk, which then reads
  `if(walk && !(on && exists && !mine && !held)) return 1;`. A's condition `if(exists && !mine
  && !door)` and its branch with the words about another tab stay where A put them, inside
  `if(on)`; with `walk` set that branch is never reached, and what is left for a walk is the
  third case alone, another session's file, with its sentence (keep this item's ending "and
  its edits are then in no file").
- Fact 1: `xschem backup foreign` only reads. With `walk` set `carry_check()` must return
  before `write_backup_leaving()` on every path: the line above returns 1 for all that is not
  another session's file, and the `if(walk) { tclsetvar("walk_refused_msg", msg); return 0; }`
  before the status line returns for that one. A's `door` case (the write is tried) must
  therefore stay behind the line for a walk; a walk writes with its own `xschem backup write`
  afterwards, as it always did.
- Fact 2: one xschem with two tabs does at a quiet walk what it does today. A file another
  tab of THIS session holds (A's `held`, and `door`, which implies it) is not a reason for a
  walk to refuse: hence `&& !held` in the line for a walk. Without it `quiet_walk_refusal` and
  `newwin_foreign_refusal` would refuse in one xschem where they go on today (the walk's own
  write then goes over the other tab's sheet, as today; if it fails, `quiet_walk_refusal`
  answers its own sentence, as today).


## The join with items C and H

Made in the merged copy (branch `declutter`, eight items merged), 8 December 2026. Probes and
logs: `/home/analog/gbs15/R9/J_EC/`. The binary before the change is kept there
(`xschem.before_join`). No probe started a simulation.

### What is built

**The merged way down and up, read and driven.** git joined the three items' lines by itself
and the order is the one the three readers wrote:
- `descend_schematic()` and both arms of `descend_symbol()`: the `sch_backup_mine[]` line,
  `level_backup_note()` (it only reads the file), the `sch_readonly[]` line,
  `undo_park_level()`, the level increment, `++level_move_seq`. Nothing writes or touches the
  level-above file after `undo_park_level()`.
- `go_back()`: the decrement, `++level_move_seq`, `undo_park_leave()` after the copy of the
  file name and before the block of `int mine`, no `return` between it and
  `undo_park_back()` right after the block.
- Driven with both undo kinds on both arms (`p1_undo.tcl`, logs `p1_gui.log`,
  `p1_--nogui.log`; the two agree):
  - one xschem, Delete on the bench, a look into the block and back by `xschem go_back 1`,
    `xschem go_back 0` and the bare `xschem go_back`: `u` brings the device back, `U` takes
    it away again;
  - a real second xschem edits the bench meanwhile: this window's bench comes back from the
    kept bytes with its `*` and the sentence, the other session's file byte for byte the
    same, and the undo list is EMPTY (`u` and `U` change nothing; with two edits before the
    look, the same);
  - the second xschem saves the bench meanwhile (the file gone): the same, list empty;
  - one xschem, the file made unreadable: the bench from the kept bytes, and the list is
    BACK (`u` brings the device back): the file is the one noted, and the bytes shown are
    the bytes item H compared with the sheet at the way down;
  - `u` never showed another sheet and never a state the other session's file held.
- File > Quit Xschem after such a look, on the bench: asked once, `Schematic "tb.sch" has
  unsaved changes.`; `No` ends xschem with the other session's file, or the cell as the
  other session saved it, untouched.

**The left door (Open 1), built.** One new function and four callers:
- new `level_holds_edits(Xschem_ctx *c, int level)` (`src/save.c`, before
  `level_backup_removed_here()`; prototype in `src/xschem.h`): 1 for a level above that was
  left with its edits in this window's file when that file is still beside the cell (as it
  always counted) or is gone and the window still holds its bytes (what
  `level_backup_replaced()` answers 2 for). A file this process removed itself voids the
  bytes (`level_backup_removed_here()`), so it does not count.
- `hierarchy_modified()` (`src/save.c`): its loop asks that function; two locals gone.
- `ask_drop_unsaved()` (`src/save.c`): the loop that names the levels asks that function;
  one local gone. `OK` then forgets the bytes with the mark (the lines were there).
- the dispatcher's `get unsaved_levels` and `get unsaved_elsewhere` (`src/scheduler.c`): a
  level above asks that function; the level on screen is counted as before.
- `hierarchy_ask_head` (`src/xschem.tcl`): one condition more (a mark with no sum at either
  moment gives the plain sentence); the comments of it and of `hierarchy_unsaved_sheets`.
Nothing else changed: the roads are item C's (every sheet asked before anything is closed)
and this item's (the walk shows the bytes; the save asks when the cell on the disk changed).

What a designer sees is in issue 1999 ("A close from inside the block when the bench's file
is gone"). One xschem alone and two tabs of one xschem are as before: rows O of the suite,
and the new row O10b (a second tab saved the bench: the first tab, inside the block, counts
nothing and Quit asks nothing).

**Rows** (suite `test_level_file_of_another_session_1999`, group J, a real second xschem
whose Quit is answered `Yes`; ordered by the other process' answer file, no bare wait):
G1b (the other session counts its bench before it goes up), J0 (this window counts), J1
(Quit, Cancel; then the way up by hand shows the edit), J2 (No), J3 (Yes, Yes at the save's
question: the cell holds this window's edit), J4 and J5 (Yes, then No or Cancel at the
save's question: the Quit stops, the window on the bench with its edit), J6 (Ctrl-w:
Cancel leaves the window in the block), and on a display J7 and J8 (the close button), J9
(the box of a close: Cancel, OK), J10 (a tab's own close), J11 (Quit pressed in another
tab), O10b. Each reads the cell and the autosave files from the disk.
Seen red on the binary before the change with the suite's file as it is now, but J6 whose
Cancel was added after the first red run (`red_nogui.log`, 7 red: G1b, J0 to
J5; `red_gui.log`, 13 red: G1b, J0 to J11). O10b is green there by design.
After the change: 54 checks without a display, 72 with one (`green_--nogui.log`,
`green_gui.log`).

**Quit's look again at the join** (`p2_second_look.tcl`, `p2_gui.log`): the bench answered
`No` from inside the block, then its file removed before the look again: asked a second
time with the plain sentence, Cancel leaves all as it was and the way up shows the edit;
the file gone at the `No` and another file there at the look again: the same; nothing
changing: asked once.

**A fixture of another suite that the counting uncovered.** `test_quit_asks_first_1978` went
red on the display arm with the change (rows T6, S1, S2, S4; green on the binary before it,
`q1978_before_gui.log`, `q1978_after_gui.log`). Its `one_window` closed a tab that was still
inside a block without going up first; the close was asked about, the stand-in answered
Cancel, and the tab stayed (on both binaries). The suite's `fresh` then removed the autosave
files by hand, and from there the tab's bench counts (its file gone without xschem's doing,
its bytes held), so the next Quit asked about it. That is the behaviour built, met by a
leftover tab; the product is right and the fixture was not. `one_window` now goes up to the
top sheet before it closes a tab, as this item's own suite does. After it: 38 checks on a
display, 23 without (`q1978_fixed_gui.log`, `q1978_fixed_--nogui.log`).

### Runs

Through `tests/headless/run_suites.sh`, one at a time, private Xvfb for the display arm
(`/home/analog/gbs15/R9/merged_suites.sh`).
- The merged check, seventeen suites on both arms (`merged.txt`; the first run, before the
  fixture of the 1978 suite was repaired, is `merged_first.txt`): every line PASS but
  `test_close_other_window_1720` without a display, which is registered for the display arm
  alone and skips itself there (the script prints no verdict line for a skip).
- Nineteen more of the family and the fences on both arms (`more.txt`; the stand-in
  simulator first in the PATH): `test_hier_close_prompt`, `test_hier_walkup`,
  `test_edited_sheets_say_it_1950`, `test_ase_netlist_in_block_unsaved_1935`,
  `test_netlist_holds_window_1924`, `test_drag_abort_backup_1716`,
  `test_already_open_question_1954`, `test_ase_run_asks_at_close_1979`,
  `test_ase_campaign_form_and_close_1966`, `test_ase_campaign_stop_and_front_1946`,
  `test_ase_stopped_run_and_exit_1964`, `test_save_written_beside_and_renamed_1974`,
  `test_given_up_leaves_no_step_1977`, `test_paste_in_hand_writes_nothing_2005`,
  `test_reopen_recent`, `test_block_beside_bench_question_1961`, `test_ase_dirty`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`: every line PASS but
  `test_ase_dirty` without a display, which skips itself there.
- Not run: the other suites that name a close door or a counting getter (the large ASE-L,
  Calculator, waveform and OP annotation suites), and the full regression (the driver's).
- The build: no warning on a line this round added (the six warnings are on older lines:
  `actions.c`, `util.c`, `align_sch_pins_with_sym()` in `save.c`, `token.c`).

### Gaps I know of

- The close button and a tab's close were driven through the scripts the buttons run
  (`wm protocol . WM_DELETE_WINDOW`, `xschem exit closewindow`, `xschem ask_unsaved`) with
  stand-ins for the boxes, not by clicks, and not in the user's form (their start line and
  settings, 1366x768).
- A separate window's close button (the tabbed interface off) was not driven: it asks
  through `hierarchy_modified()` and `ask_drop_unsaved()` like row J9.
- ASE-L's readers of `xschem get unsaved_levels` and `xschem get unsaved_elsewhere`
  (`ase::unsaved_on_the_way`, `ase::block_edits_refusal`, `ase::run_elsewhere_why`,
  `ase::edited_elsewhere_say`) now see such a bench: read, not driven. One sentence of
  `ase::with_design_current` for the autosave off says the edits "are in that sheet's
  autosave file"; for this bench they are in the window's bytes.
- `xschem get edit_marks` was not changed: for such a bench the mark is the kind and the
  window's number alone.

### Findings

None of weight HIGH or MEDIUM in the merged way down and up. LOW:
- a suite whose reset closes a tab left inside a block without going up first, then removes
  autosave files by hand, and then presses Quit or reads `xschem get unsaved_elsewhere` or
  `xschem get hierarchy_modified`, now meets that tab's bench. One was found and repaired
  (`test_quit_asks_first_1978`); the suites run after it are listed under "Runs" below. A
  red of that shape in the full regression is the fixture, and the cure is the same loop.
- after a way up from kept bytes (file another session's, or gone) the undo list is empty,
  though the sheet shown is the one that was left; item H gives a list back only with the
  file it noted. Safe; in the Limits.

### What the driver must decide

- The undo list after a way up from kept bytes: empty (as merged), or given back since the
  bytes are the sheet H compared at the way down.
- Ctrl-w now asks about such a bench before the walk (it asked on the bench): it follows
  from the counting; say if the older order is wanted.
- For the joins still to come: item A changes `carry_check()` (this file's section "For the
  join with item A"); `level_holds_edits()` must stay beside `level_backup_removed_here()`'s
  callers: every new place where this process removes an autosave file needs that call, or
  a level whose edit was saved or thrown away is asked about. Item B's doors of File > Open
  and the clear ask through `hierarchy_modified()` and `ask_drop_unsaved()` and so count
  such a bench too.

### After the join's second reader (`/home/analog/gbs15/driver/verify9_JEC.md`, F1 to F4)

Made in `/home/analog/g9jec2` (all fourteen items and five joins). Logs: `f_green_*.log`,
`f_red_gui.log`, `final2.txt`, `final3.txt` in `/home/analog/gbs15/R9/J_EC/`.
- F1, built. New `level_backup_removed_in_tcl()` (`src/save.c`, 4 lines and 2 of comment,
  right after `level_backup_removed_here()`, which stays static: a tip-of-the-day proof
  names its first line). New arm `backup removed <file>` of the dispatcher
  (`src/scheduler.c`, 5 lines and 6 of comment): it calls that function and removes nothing. `xschem_recover_backup`
  (`src/xschem.tcl`, 2 lines) and `hierarchy_drop_later` (`src/xschem.tcl`, 1 line became 4)
  call it after their `file delete`, when the file is gone. Rows R1 (the close's later
  removal, both arms) and R2 (the `No` of the offer, behind its guard, whose answer is stood
  in for; display) read the telling; rows R3 and R4 are FENCES of the two guards the reader
  measured (the offer is not made while a tab holds the bench above; `xschem backup
  droppable` names no file a tab relies on): they hold without the telling too.
- F3, built. `ase::with_design_current` (`src/ase.tcl`, 17 lines added, 2 changed): the
  refusal with the autosave off ends as before when the sheet's autosave file is there, and
  says that the file is gone and the edits are held by the window when the sheet's mark
  carries no file (`hierarchy_edit_mark`). Row R5 reads the sentence, row R5b follows the
  cure it names (the autosave on, the same again: the trip is made and the bench's file is
  written anew). The sentence is quoted in issue 1999's Limits as the product prints it.
- F4. Row J5's name says what the box has (`Yes` and `No`; closed at its corner), and so
  does issue 1999. No tip-of-the-day question was added (the brief of the join said none;
  the three questions of issue 1999 stay true).
- F2, NOT built: issue 1999's Limits say it and Open 7 asks it (the stamp's count follows).
  A cure would compare device and inode where `level_backup_removed_here()`,
  `backup_note_identity()` and `backup_claimed_elsewhere()` compare paths: three functions
  and rows with a linked folder, about an hour with its second look.
- Seen red with `src/xschem.tcl` and `src/ase.tcl` as they were before this pass, in a
  share folder of their own beside the new binary (`f_red_gui.log`): R1, R2, R5; R3, R4
  and R5b green there, by design.
- Runs on the last binary, through `run_suites.sh`, both arms: this suite twice on each arm
  (57 checks without a display, 78 with one), `test_startup_quiz`,
  `test_ase_netlist_in_block_unsaved_1935`, `test_issue_stamp` (`final4.txt`);
  `test_quit_asks_first_1978`, `test_close_button_quits_1997`, `test_quit_asks_again_1998`,
  `test_discard_removes_autosave_1980`, `test_walk_keeps_unsaved_edit_1936`
  (`final5.txt`): every line PASS. One build earlier (`final3.txt`): `test_file_doors_ask_1959`,
  `test_backup_file`, `test_ase_saved_results_1705`, `test_registered_banner_1626`,
  `test_home_isolation` PASS on both arms, and `test_startup_quiz` red on both: the first
  cut had taken `static` off `level_backup_removed_here()`, whose first line a
  tip-of-the-day proof names; the wrapper cured it. `tclsh tests/headless/issue_stamp.tcl`:
  `ok (0 problems)`.
