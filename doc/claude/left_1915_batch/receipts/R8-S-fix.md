# R8-S: a disk that is full or cannot be written: the undo step checked; File > Save writes a new file, checks it and renames; the other writes say it; Save as keeps the name (issues 1973, 1974, 1975)

Eighth round, item S, night of 7 to 8 December 2026 (23:32 to 00:36). Copy `/home/analog/g8s`
at `7d7b1da00`, nothing committed. Probes and logs: `/home/analog/gbs15/R8/S/`. All three numbers
are used. A second pass followed the second reader (`/home/analog/gbs15/driver/verify8_S.md`)
and the driver's rulings (`/home/analog/gbs15/R8/rulings8_S.md`): see `## Pass 2` at the end.
A third pass followed the reader's closing read: `## Pass 3`; a fourth and last, two points of
the closing read of pass 3: `## Pass 4`. The last section is the last
state; where an earlier text differs from a later pass, the later pass holds (the list of
functions, the counts of checks, and decision 4 below are of the first pass).

## The procs and C functions changed or added, by full name

C, `src/save.c`:
- `undo_slot_on_disk()` NEW (static): is the file of an undo slot there, regular, with bytes.
- `undo_say()` NEW (static): where the three undo sentences go (stderr, the Command window; the
  status line gets the short form), with the Tcl result kept.
- `undo_write_failed()` NEW (static): a step that did not reach the disk: `delete_undo()`, the
  four engine pointers and `undo_type` to memory, the sentence once, `mem_push_undo()`.
- `push_undo_disk()` NEW (static): the old body of `push_undo()`, with the write checked
  (`ferror`, what `pclose`/`waitpid` answers, `undo_slot_on_disk()`); answers 1, 0 or -1; a
  failed file is removed.
- `push_undo()` changed: calls `push_undo_disk()`, and `undo_write_failed()` on -1.
- `pop_undo()` changed: looks at the file it would read BEFORE any pointer moves and before
  `clear_drawing()`; refuses with a sentence; its own push for a redo goes through
  `push_undo_disk()` and, when that fails, the undo is made with no redo (`no_redo`).
- `backup_last_write_failed()` NEW; `write_backup()` changed: notes whether a write was TRIED
  and failed (a static, four places); nothing else in it changes.
- `save_write_failed_alert()` NEW (static), `sheet_is_empty()` NEW (static),
  `file_holds_objects()` NEW (static), `other_write_failed_alert()` NEW (static).
- `save_schematic()` changed (rewritten between its head and the line that sets
  `current_name`): the name of a Save as is taken back on every failure and the title set only
  after the file is written; the question before an empty sheet; the part file, the checks, the
  permission bits, the rename; the in-place cases; the alert.
- `make_schematic()` changed: answers int, the write checked, a cut file removed.
- `make_schematic_symbol_from_sel()` changed: stops when `make_schematic()` answers 0, and takes
  its undo step after it.
- `create_sch_from_sym()` changed: one line (the alert).
- `save_selection()` changed: answers int, the write checked, the alert.

C, elsewhere:
- `set_modify()` (`src/actions.c`): the sentence at the first edit whose autosave failed (the
  line `if(!write_backup()) xctx->backup_ahead = 1;` is kept as it was: a quiz proof reads it).
- `saveas()` (`src/actions.c`): returns when `save_schematic()` answers 0 (no log line, no
  entry in the recent files).
- `save()` (`src/actions.c`): a caller that asked (`confirm`) gets -1, the answer of Cancel,
  when the save FAILED (`save_schematic_failed()`, NEW in `src/save.c`, a static set at the
  three failure places of `save_schematic()`); a question answered No stays 0. Its callers
  that ask: `load_file()`, `clear_schematic()`, the two load arms of the scheduler, the way
  down into an embedded symbol (`descend_symbol()`).
- `go_back()` (`src/actions.c`): `save_ok == 0` stays on the level with one line, in place of the
  second alert.
- `context_menu_action()` (the context menu's Cut) and `handle_key_press()` (the stock Ctrl-x), both in
  `src/callback.c`, and `xschem_cmds_c()`'s `cut` branch (`src/scheduler.c`): delete only when
  `save_selection(2)` answers 1.
- `src/xschem.h`: `save_selection()` now `int`; externs `backup_last_write_failed()`,
  `save_schematic_failed()`.

Tcl, `src/xschem.tcl`, all NEW, beside `save_unwritable_alert`: `save_link_target`,
`save_write_failed_words`, `save_write_failed_alert`, `save_empty_over_design_words`,
`save_empty_over_design_ask`, `autosave_failed_words`, `autosave_failed_say`,
`other_write_failed_words`, `other_write_failed_alert`. One existing proc changed:
`check_and_save` (its symbol branch says `Check and Save: symbol NOT saved` when the sheet is
still modified after `xschem save`, in place of `symbol saved` whatever happened).

Other files: `src/startup_quiz_bank.tcl` (six questions), `tests/run_regression.tcl` (three
entries in each list, before `test_no_untitled_litter`), three suites, three issue files.

## What is built

**1973, the undo step.** As the card says: a step that did not reach the disk is noticed; the
window then keeps its undo in memory and says so once; a step that is empty or missing is
refused before the sheet is cleared. Added beyond the card's words, because the card's own
reading would have dropped good steps: `u` on a full disk while the steps behind are good is
still made, from the step on the disk, with no redo for it and a sentence (the engine is not
changed in the middle of an undo). Doors driven: the click on a device, a move given up, the
netlister, `u`, `U`, an edit; both undo kinds.

**1974, the save.** Written beside, checked, renamed; the alert; Quit's Yes does not quit (it
already did not when the sheet stayed modified: `hierarchy_close`; the save now leaves it
modified); the question before an empty sheet (No is the default; never without a display, never
of a script; not for a file that holds no object); the sentence at the first edit whose autosave
failed. Measured as the card asked: the mode is kept, a linked cell file is kept.

Found on the way and cured (the alert's "the unsaved edits are still in the window" was false
there): File > `New` answered Yes whose save failed cleared the sheet and removed its autosave
file (row L3b, seen red on my own first build: `t74n_before.log`). `save()` now answers as
Cancel does when the save failed. Check and Save of a symbol said `symbol saved` after a failed
save (row P6b).

**1975.** Save as keeps the name; the three other writes say what, why and the way out; and
three siblings of the same cause, cured in the same pass because the sentences would otherwise
be false: the way back up stays when its Save failed, a cut deletes nothing when its clipboard
file was not written, the schematic made from a selection leaves the selection when its file was
not written.

### "Today" measured first (point 24)

- The card's first way, user's form, real click, `/tmp` a 4 MiB tmpfs filled to 0 KiB, code
  before the cure (`/home/analog/gopw`): `logs/told.txt`: `1 the first click on a device:
  devices=0 wires=0`. Repaired (`logs/tnew.txt`): `devices=26 wires=11`, `undo_type=memory`, the
  sentence once in the status line and the Command window; three more clicks say nothing; click
  and Delete; `u` twice brings the devices back; Shift-u redoes; the Netlist command and File >
  Save leave the sheet and write the whole design.
- The card's second way, no display, the cell's folder a 64 KiB tmpfs filled to 0 KiB
  (`ns.sh`, `fulldisk.tcl`): before (`fulldisk_old.log`): `B3 File > Save: ... modified=0 ; file
  4096 bytes, 0 devices ... ends whole: 0 ... alerts: 0`. Repaired (`fulldisk_new.log`): `file
  3890 bytes, 5 devices ; byte for byte as before: 1`, `modified=1`, one alert; the sentence at
  the edit; Save as into a folder with room: whole copy. The same probe's part T (undo files on
  the full file system): before, the click gives `devices=0 wires=0` and Save a file of 74 bytes;
  repaired, the sheet stays and Save writes it.
- The two cards of 1975 are as their "Today" says (rows K1, U1, U2, M1, C1 red on the code
  before). Found beside them: the cut and the schematic made from a selection (above).

### The rows, and how each was seen red

Each suite was run on the code before the cure through that tree's own launcher
(`/home/analog/gopw/tests/headless/gated_xschem.sh --nogui --pipe -q --nolog --script <suite>`,
logs `red_1973_nogui.log`, `red_1974_nogui.log`, `red_1975_nogui.log`), then on the repaired copy.

- `test_undo_snapshot_checked_1973`: before, 17 of 24 red (A1 A3 A4 A5 A7 A8 A9 A10 B3 B4 B5 C1
  C3 C4 D3 N1 N2: the emptied sheet, by each door). Stand-in rows: all of A, B, D, N, M (a `gzip`
  first on PATH that writes nothing and answers 1 while a mark file is there; it leaves the 0-byte
  file the look measured). Rows C cut or remove the files themselves.
- `test_save_written_beside_and_renamed_1974`: before, 12 of 23 red (L1 L2 L3 L3b L4 F1 F2 F3
  F4 P6b P7 E1; row F5 was added after that run: it is the wording for a sheet with no edit,
  and on the code before it Save as simply succeeds). L1 L2 L3 L3b are red for the
  defect itself (a write that goes nowhere under a clean title, the autosave file removed, Quit
  goes on, File > New clears the sheet); stand-in: the cell's file is a link to `/dev/full`. F1
  F2 F3 F4 P6b P7 E1 are red on the
  code before because that code has no part file and no such sentence: they fence the new path
  and cannot show the old defect (the real cut file is in `fulldisk_old.log`). Stand-in: the part
  file's name is made a link to `/dev/full`, so the flush of the new file fails with "No space
  left on device". P1 to P6 are guards (green before and after). Q rows need a display.
- `test_other_writes_say_it_1975`: before, 9 of 13 red (K1 K3 and the band's abort, U1 U2 M1 C1
  C2 S1). No stand-in: real read-only files and folders.

### What ran, with the verdict lines

One suite at a time, `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suites>`; the load average was between 15 and 46 the
whole time. Logs in the probe folder.

- The three new suites on the last build and the last Tcl. `--nogui`: `ALL PASS (24 checks)`,
  `ALL PASS (24 checks)`, `ALL PASS (13 checks)`. Display arm: `ALL PASS (29 checks)`, `ALL PASS
  (29 checks)`, `ALL PASS (15 checks)`. Once with `--logdir` (rows read what the Command window
  was told): `ALL PASS (29 checks)`, `ALL PASS (29 checks)`, `ALL PASS (15 checks)`
  (`own_nogui.log`, `own_disp.log`, `own_logdir.log`).
- The family on the last build (`last_nogui.log`, `last_disp.log`; after them only the words
  of the failed-write alert for a sheet with no edit, one quiz question's text and row F5
  changed, all Tcl): `test_autosave_write_checked_1952`,
  `test_autosave_written_beside_and_renamed_1958`, `test_save_unwritable_says_1960`,
  `test_file_doors_ask_1959`, `test_edited_sheets_say_it_1950`, `test_drag_abort_backup_1716`,
  `test_check_and_save`, `test_close_other_window_1720`, `test_go_back_readonly_1905`,
  `test_mem_undo_header_1914`, `test_perform_action_undo`, `test_scripted_shape_undo`,
  `test_undo_dir_fail_1725`, `test_undo_link_symbols`, `test_undo_selection`,
  `test_untitled_autosave_1486`, `test_descend_refused_without_autosave_1951`,
  `test_walks_leave_window_1916`, `test_walk_keeps_unsaved_edit_1936`,
  `test_paste_modify_flag_0244`, `test_crossview_paste`, `test_backup_file`,
  `test_no_untitled_litter`, `test_in_hand_not_written_at_the_way_down_1956` (and, `--nogui`
  only, `test_selflog_grep_guard`, `test_replay_door_1619`). `--nogui`: `RESULT: 24/24 runs
  passed (2 skipped)` (the two need a display). Display arm: `RESULT: 24/24 runs passed`.
- The wider family (names that hold `undo`, `save`, `copy`, `descend`, and suites that name a
  function I changed), last build. `--nogui` (`rest_nogui.log`): `test_copy_retarget`,
  `test_descend_doors_1228`, `test_descend_log_absorb`, `test_wave_add_graph_undo`,
  `test_wave_undo_view_1781`, `test_wave_fit_zoom_undo_1922`,
  `test_wave_empty_strip_and_undo_1945`, `test_wave_axis_undo_and_follow_1971`,
  `test_op_save_walk_keeps_mode_1926`, `test_ase_netlist_in_block_unsaved_1935`,
  `test_netlist_log`, `test_placement_preview_doors`, `test_op_values_stay_on_way_up_1953` and
  the three new ones: `RESULT: 16/16 runs passed`. Display arm (`rest_disp.log`):
  the same without `test_descend_doors_1228`, `test_netlist_log` and
  `test_placement_preview_doors`, with `test_copy_form`, `test_cmdmode_descend_0201`,
  `test_selflog_output`, `test_perform_action_redo`, `test_perform_action_undo`: `RESULT: 15/15
  runs passed`.
- Earlier builds of this pass (`fam_disp_first.log`, `reds_disp.log`, `final_disp.log`,
  `final_nogui.log`, `cs_disp.log`): the three notes of F2; `test_check_and_save` row CS18 (the
  keyboard goes back to the canvas after Esc) was red once in a batch on the display arm and
  green twice alone and again in the last display run of the family: a focus flake under load;
  `test_startup_quiz` was red twice, both mine and repaired (F1, and two new questions of type
  `mc` that I had given the kind `shipped`: they are `howto` now).
- The fences, last, `--nogui`, on the last build and the last papers (`fences_nogui.log`):
  `test_issue_stamp` `ALL PASS (102 checks)`, `test_home_isolation` `ALL PASS (123 checks)`,
  `test_startup_quiz` `ALL PASS (422 checks)`, `test_ase_saved_results_1705` `ALL PASS (79
  checks)`, `test_registered_banner_1626` `ALL PASS (10 checks)`. `tclsh
  tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The full regression was not run (the driver's).

### In the user's form (point 1), both screen sizes

`uf.sh`, `uf.tcl` (the start line on a scratch workarea, a copy of the user's settings from the
seventh round's join, menus invoked from the event loop so that they are a hand's), logs
`logs/a1366.txt`, `logs/a1920.txt`. The scratch workarea and the settings copy were removed at
the end (the disk); to rebuild them in the probe folder: `mkdir -p wa pristine logs; cp -a
/home/analog/g8s/sky130A wa/; ln -sfn /home/analog/g8s/src wa/src; ln -sfn
/home/analog/g8s/xschem_libs_newsym wa/xschem_libs_newsym; cp -a
wa/sky130A/xschem_libs/sky130_tests_ase pristine/; cp -a /home/analog/gbs15/R7/J/home0 home0`.
- the question: title `Save an empty sheet?`, 368x302, at +522+461 on 1366x768 and +1076+469 on
  1920x1080, inside the screen on both, its Yes button inside, default button `no`. Answered No:
  the file is byte for byte as before, the `*` stays. `u` after it, as the box says: 26 devices.
- the alert of a failed write: 753x186, inside the screen on both, its OK button inside; the
  text wraps at 750 px. After it: 26 devices, `*`, the file as before, the autosave file there,
  no part file. File > Save again with room: saved, mode 00644, no part file.
- Save as into a folder that cannot be written: issue 1960's alert; the title and the name stay
  `tb_bandgap.sch`.
A first cut of the question named the folder and File > Reload: 382 px tall, 5 px from the
bottom edge at 1366x768, and a cure I had not followed. Both removed.

### The cures named, followed (points 9, 37)

`u` after the question's No (26 devices back); File > Save again with room after the failed
write (saved); Save as into a folder with room after it (whole copy, rows L4 and B4 of the
probe); up again answered No after the way up stayed (row U4); File > Save after the autosave
sentence (row E3); the file writable again and cut (row C3). `Options > Undo buffer on Disk`
after space is freed (`logs/tnew.txt`, steps 10 to 12): it asks its own question (`Ok to save
undo on disk? Undo will be reset. ...`); answered Yes, the next edit writes two step files with
bytes to `/tmp` and `u` undoes it. The sentence says "with a new undo list" since then.

### Neighbouring states tried (points 10, 32)

Memory undo from the start (band M; `memredo.tcl`: the same before and after); a symbol's save
(P6); one level down in a block (band U); a read-only file in a writable folder (P4); a sheet
of a read-only folder (K1); no display (every suite, and Q1); a script (Q6). NOT tried: a second
window or tab on the same cell, a second ASE-L session window, a run or a campaign under way,
something in hand at the save, the autosave off, the Tip of the day on, the ASE-L window
minimized. The ASE-L netlist and `Netlist and Run` from inside a block on the full disk were not
driven (the netlister's own row N1/N2 is the editor's).

### What changed that nobody asked for (point 2)

Listed under "What the driver must decide" where a designer would notice. Others: a Save as that
fails no longer writes a line in the action log nor an entry in the recent files; the title is
set to a Save as's name after the write instead of before it; `save_selection()` and
`make_schematic()` check their writes; `capture_undo_ids()` runs after the step's file is closed
instead of before.

### The files (`git status --short`)

```
 M src/actions.c
 M src/callback.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1973-an-undo-step-that-did-not-reach-the-disk-is-noticed-and-never-read-back.md
?? doc/claude/issues/1974-file-save-writes-a-new-file-beside-the-cell-checks-it-and-only-then-renames.md
?? doc/claude/issues/1975-the-other-writes-say-what-was-not-written-and-a-save-as-that-fails-keeps-the-name.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R8-S-fix.md
?? tests/headless/test_other_writes_say_it_1975.tcl
?? tests/headless/test_save_written_beside_and_renamed_1974.tcl
?? tests/headless/test_undo_snapshot_checked_1973.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as I got it; not mine.)

## Gaps I know of

- The question and the alerts were not driven with the Tip of the day on, the ASE-L window
  minimized, or a second window (points 35, 39).
- Save as through its FORM was not driven (the command the form ends in was).
- An open IN PLACE answered Yes whose save fails goes through the same `save()` answer as File >
  New and was not driven (a row of mine drove `xschem load <file>`, which never asks; removed).
- After the move to memory a click on a device leaves an undo step that shows nothing: the
  memory engine did this before (`memredo_gopw.log`, the look's part D). Item U's ground.
- On a real ext4 disk a window's first step may fail at the folder (issue 1725's path): not
  measured, as in the look.
- A cut step file that is not empty is not detected before it is read (the editor's own failed
  writes are removed, so it would take another program).
- A save that fails after it began drops the selection (as every save does).
- The emergency save rescues disk undo only: a window moved to memory has none.
- `u` on a full disk with good steps behind says its "cannot be redone" sentence at every such
  `u` (it answers a key the user pressed; the move to memory is said once).

## Findings

### F1 (mine, repaired in the pass): an older quiz proof read a line I had restructured
`test_startup_quiz` row A15 (`descend-checks-autosave-write`) reads `if(!write_backup())
xctx->backup_ahead = 1;` in `src/actions.c`. The line is back as it was.

### F2 (not a finding of the product; for the driver's reading of the display arm)
- `test_descend_doors_1228` answers `RESULT: 1 FAILED (0 passed)` on the display arm BY DESIGN
  (its head: it refuses a display and is registered in `hcases` alone). I ran it there by name;
  on `--nogui` it passes.
- `test_cmdmode_descend_0201` row DS8i (a real left click selects a device) was red once in the
  first display-arm run (load average 46) and green on the rerun (130 checks): a flake of a real
  click under load, at this copy's commit; not reproduced.
- `test_wave_empty_strip_and_undo_1945`: `TIMEOUT (after 200s)` in the first display-arm run
  under that load; rerun alone at a load average of about 35: `ALL PASS (70 checks)`
  in about 165 s (its limit is 200 s). It does not save and does not call `xschem undo`.

## What the driver must decide

1. The way back up answered Save now STAYS on the level when the save failed (before: a second
   alert and up all the same). The card asked for the words; the stay is what makes the first
   alert's "the unsaved edits are still in the window" true. Alternative: words only.
2. A cut whose clipboard file cannot be written deletes nothing; the schematic made from a
   selection leaves the selection when its file cannot be written. Alternative: as before, with
   the sentence reworded.
3. The steps before a failed undo write are dropped (the card's words). `u` on a full disk with
   good steps behind still works, without a redo: built beyond the card.
4. (First pass; changed in the second.) A file of another user, a file with a second name, and
   a folder that takes no new file were saved IN PLACE: a full disk could still cut those. Now
   only a folder that takes no new file (and a file that is not a plain file) is written in
   place; see `## Pass 2`.
5. The question is asked of a hand only (`typed_by_hand`): a script, also one that is sourced
   from the Command window, saves the empty sheet unasked.
6. `src/save.c` and `src/actions.c` are also touched by other items of the round (U, Q): the
   functions are listed at the top.
7. A Yes whose save FAILED now stops File > New, an open in place and the way down into an
   embedded symbol, as Cancel does (before: they went on as after No). Item Q is about the
   questions at a quit: `hierarchy_close` is not changed here.

## Pass 2

8 December 2026, 01:10 to 01:38. After the second reader's report and the driver's rulings; the
one rule: the new save is never worse for the file than the save before it. Nothing committed.
New probes and logs: `/home/analog/gbs15/R8/S/p2_*`, `logs/p2*.txt`. The comparand for the new
rows is a build of the FIRST pass's state (a clone in the probe folder with the reader's copies
of the first pass's diffs applied, configured and built; removed at the end).

### The procs and C functions changed or added in this pass, by full name

C, `src/save.c`:
- `Beside_write` (a struct) and `beside_open()`, `beside_close()` NEW (static): the road of a
  write that goes beside the file, in one place. What `save_schematic()` did inline in the
  first pass, with the rulings' rules.
- `save_schematic()` changed: opens through `beside_open()`, closes through `beside_close()`;
  `No` at the empty-sheet question sets the failed mark (value 2); after a write in place that
  failed it takes the file's new time (not for a Save as).
- `save_schematic_failed()`: unchanged code, wider meaning (1 failed, 2 the question declined).
- `save_write_failed_alert()` changed: two more arguments (was there a file; the errno).
- `make_schematic()`, `create_sch_from_sym()` changed: write through `beside_open()` and
  `beside_close()`.
- `save_selection()` changed: one line, removes the file whose write failed.
C, `src/actions.c`: `saveas()` changed (asks the form to take its folders away when the save
answered 0; clears the form's note when it wrote). `save()` is NOT changed in this pass.
Tcl, `src/xschem.tcl`: `save_write_failed_words`, `save_write_failed_alert` (two more
arguments, optional), `save_empty_over_design_ask` (one line: `::cli_opt_pipe`),
`other_write_failed_words` (one more kind, `schematic_cut`), `other_write_failed_alert`,
`autosave_failed_say`, `save_unwritable_alert` (issue 1960's: one line each for the terminal),
`save_say_terminal` NEW.
Tcl, `src/save_as_form.tcl`: `save_as_cellview_dialog` (one line), `saveform::save` (two
lines), `saveform::missing_dirs` NEW, `saveform::drop_made_dirs` NEW.
`src/startup_quiz_bank.tcl`: no new question; two proofs follow the code's new text, one
explanation gains the `--pipe` and File > New sentences.
`write_backup()`, `remove_backup_if_owned()` and `save()` are untouched in this pass.
Files (`git status --short`): the first pass's list and ` M src/save_as_form.tcl`.

### Per ruling

- **F1 REPAIR, done.** `beside_open()`: after a failed open of the part file only `EACCES`,
  `EPERM`, `EROFS`, `ENAMETOOLONG` go in place; with a file under the name anything else is
  refused (`refused = 2`), with the alert of a failed write, and nothing is touched. With NO
  file under the name nothing can be cut, so it still goes in place, except `ENOSPC`/`EDQUOT`
  (the alert then says `No file was made.`). An answer that is neither "no space" nor a quota
  is said in the system's words. Row **F3b** (a STAND-IN for the errno, said in the suite: the
  part name is a link that leads to itself, `ELOOP`). The real thing, the reader's `ino.tcl`
  in a namespace (`p2_ns.sh ... ino`, a 64 KiB tmpfs with 12 inodes, `0 KiB free, 0 inodes
  free`): first pass `file 4096 bytes (was 3727), byte for byte as before: 0`; now `file 3727
  bytes (was 3727), byte for byte as before: 1 ; ends whole: 1`, `modified=1 alerts=1`.
- **F2 REPAIR, done.** The part file is given the saved file's group right after it is made,
  before anything is written (`chown`, then the mode at the end). Where that cannot be done
  the FILE ITSELF STAYS: the sheet is still written to the part file, and its bytes are then
  put into the old file (same inode, same group). Rows **G1** (a group of the user other than
  the first: owner, group, mode 0640 read after the save) and **G2** (a folder with the
  set-group-id bit, a file with the first group). The "cannot be done" case for real
  (`p2_grp.sh`: inside a user namespace the file's group is not mapped, `chown` fails): first
  pass `analog:adm` -> `analog:analog`, a new inode; now `analog:adm`, the same inode, saved.
  The reader's table, `kinds.tcl`, once more (`p2_kinds.log`): 31 kinds, and the whole log is
  line for line the before tree's with the inode numbers masked (mode, owner, group, links,
  content, the answer of the save), but for one new line, the autosave sentence on the
  terminal in the read-only folder kind (F10).
- **F3 REPAIR, done as recommended.** `beside_close()`: when the new file is whole and the
  `chmod` or the `rename` fails, the part file is read back, removed, and its bytes are
  written in place, checked as a write in place is; no alert when that works. Row **F6** (a
  STAND-IN for the failed rename: the place the link asker names is a folder). The real
  thing, the reader's `bm.tcl` (`p2_ns.sh ... bm`, a file that is a mount point): first pass
  `modified=1 alerts=1 ; saved lines 0`; now `modified=0 alerts=0 ; saved lines 1`.
- **F4 REPAIR, done.** `No` at `Save an empty sheet?` marks the save as not made; `save()`
  already answered -1 for that mark, so File > New and the open in place stop; Quit and the way
  back up read the `*` and stop as before (the way down into an embedded symbol cannot meet the
  question: an empty sheet has no instance; Close schematic offers no save: the closing read). Rows
  **N1**, **N2** (display arm: the window keeps its name, the emptied sheet, its `*` and its
  autosave file; `u` twice brings the devices back in that window) and Q3. The reader's
  `q3.tcl` in the user's form at 1366x768 (`logs/p2q3.txt`): N2 now `title='xschem [3] -
  tb_bandgap.sch*'` (first pass: `untitled.sch`), N3 `u` 25 then 26 devices in that window; the
  rest of that log is line for line the reader's. A CARD for the user (the other reading: go on).
- **F5 REPAIR, done.** `save_empty_over_design_ask` answers `yes` when `::cli_opt_pipe` is
  true. Row **Q7**; the suite's by-hand rows now clear that variable for their own step. The
  reader's `pp.tcl` (`p2_pp.log`): no box, `modified=0`, the file 74 bytes, as before the item.
- **F6 REPAIR, done.** After a write in place of this window that failed, the window takes the
  file's new time. Row **L2b**. The reader's `hl2.tcl`: `asked at the second save: {}`. And
  that probe's first step changed with F2's road: a cell with a second name on a full disk is
  no longer cut (`file 3727 bytes, as before: 1 ; second name 3727 bytes`), row **P3b**.
- **F7 REPAIR, done.** For a name that had no file the alert says `No file was made.` (row
  **F4b**). The form notes the folders it is about to make (`saveform::missing_dirs`) and
  `saveas()` has them removed when the save answered 0, deepest first, each with a plain `file
  delete` (an empty folder only; never `-force`). Row **D1** (display arm; the form's own
  steps without its window). The reader's `f.tcl` through the real form on a full library
  (`logs/p2f.txt`, row B1): `No file was made.`, `newcell:  dirs` empty (first pass: both
  folders stayed).
- **F8 REPAIR, done.** `save_selection()` removes the file whose write failed. Row **C4**
  (stand-in: the clipboard file is a link to `/dev/full`).
- **F9 REPAIR, done on the same road.** `create_sch_from_sym()` and `make_schematic()` write
  through `beside_open()`/`beside_close()`. Rows **M2**, **M3**.
- **F10 REPAIR, the words.** `save_say_terminal`: with no display the sentence goes to stderr
  on one line (the failed write, the three other writes, the failed autosave, and issue 1960's
  alert). Row **T1** (the arm without a display). What `xschem save` answers a script is NOT
  changed.
- **F11 REPAIR.** Issue files 1974 and 1975 say the last state: the group, what goes in place
  and what does not, the full disk that is not "a folder that takes no new file", the words by
  case, the cards.

The scratch copies of this pass are removed (the disk). To rebuild them in the probe folder:
the workarea and the settings copy as said under "In the user's form" above; the first pass's
build: `git clone /home/analog/g8s g1; cd g1; git apply /home/analog/gbs15/R8/Sv/save_c.diff
/home/analog/gbs15/R8/Sv/other_c.diff /home/analog/gbs15/R8/Sv/xschem_tcl.diff; ./configure;
make -C src`.

### The new rows, seen red on the first pass's build

`p2_red_*_{nogui,disp}.log`: 1974 suite: L2b F4b F3b F6 T1 (no display) G1 G2 red on both arms
that run them, Q7 N1 N2 red on the display arm; 1975 suite: M2 M3 C4 red on both arms. NOT seen
red: **D1** (the first pass's build has no `saveform::missing_dirs`, so the row skips there; the
first-pass behaviour is the reader's `f.tcl` row B1) and **P3b** (added after that run; on the
first pass that kind was written in place, so the stand-in would not fail there: the red is the
reader's `hl2.tcl`, 4096 bytes under both names).

### What ran on the last build

- The three suites: `--nogui` `ALL PASS (24 checks)`, `ALL PASS (32 checks)`, `ALL PASS (16
  checks)`; display arm `ALL PASS (29 checks)`,
  `ALL PASS (40 checks)`, `ALL PASS (18 checks)`; `--logdir` `ALL PASS (29 checks)`, `ALL PASS (40 checks)`,
  `ALL PASS (18 checks)`.
- The 13 family suites the reader ran: `--nogui` (`p2_all_nogui.log`, with the three above)
  `RESULT: 15/15 runs passed (1 skipped)` (the one needs a display); display arm
  (`p2_all_disp.log`, with the three and the two suites of the Save as form) `RESULT: 18/18 runs passed`.
- The five fences, last, `--nogui`: `test_issue_stamp` `ALL PASS (102 checks)`,
  `test_home_isolation` `ALL PASS (123 checks)`, `test_startup_quiz` `ALL PASS (422 checks)`,
  `test_ase_saved_results_1705` `ALL PASS (79 checks)`, `test_registered_banner_1626` `ALL PASS
  (10 checks)` (`p2_fences.log`); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`. The load average was 35 to 48 during the last runs.
- The reader's probes against the repair: `ino.tcl`, `bm.tcl`, `hl2.tcl` (`p2_ns.sh`),
  `kinds.tcl`, `pp.tcl`, `q3.tcl` and `f.tcl` in the user's form at 1366x768 (`p2_uf.sh`, a
  copy of the reader's launcher with my folder): each as said above.

### Beyond the rulings (the driver's to keep or take out)

1. A file with a second name, a file of another user and a file whose group cannot be given
   are no longer written straight in place: the sheet goes to the part file first and its
   bytes are put in place only when it is whole (`Beside_write.keep`). It is what makes "a
   disk that is full never goes in place" hold for those kinds; the file, its owner, group
   and names are as with a write in place.
2. `make_schematic()` (the schematic made from a selection) takes the same road as F9's.
3. Issue 1960's alert goes to the terminal too when there is no display.

### Left, and why

- **The autosave file has F1's defect and is NOT changed** (`write_backup()`, issue 1958: every
  failure to make its part file goes in place). Probe `bak_ino.tcl` through `p2_ns.sh ... ino`:
  `edits on the full disk: autosave file 4096 bytes, as after the first edit: 0, ends whole: 0`;
  the sentence of the failed autosave is said. The cure is the same four errno names at its
  `fopen(part, "w")`. Left because the rulings keep `write_backup()` to what a ruling needs
  (items A, Q, U meet it at the join). In issue 1974: Limits and Open 8.
- A part NAME that is already there as a symbolic link is written through (the suites' stand-ins
  use exactly that). Nothing makes such a link but a hand; an exclusive create would close it and
  take the stand-ins with it. Not changed.
- An access list or an extended attribute is not carried to a new file (no tool here to
  measure). In issue 1974, Limits.
- An open IN PLACE through the File > Open form answered Yes then No was not driven by me (the
  same `save()` answer as File > New, which was); the second reader drove it in the closing
  read, with Ctrl-o, Quit, Ctrl-q and the way back up.
- `xschem save` still answers a script nothing when the save failed (ruling F10: a card).
- The full regression was not run (the driver's).

## Pass 3

8 December 2026, 01:49 to 02:00. After the reader's closing read of pass 2 (section `## Closing
read of pass 2` of `/home/analog/gbs15/driver/verify8_S.md`) and the driver's six points. Nothing
committed. Probes and logs: `/home/analog/gbs15/R8/S/p3*`, `bak_ino.tcl`, `bak_foreign_big.tcl`,
`c6.tcl`. The comparand is the build as handed back after pass 2: every probe and every new row
was run on it BEFORE the first change of this pass (`p3red_*.log`, `p3_red74*.log`).

### The C functions changed or added in this pass, by full name (no Tcl changed)

`src/save.c` only:
- `part_bytes_in_place()` NEW (static, above `write_backup()`): the bytes of a whole part file
  into the file itself. It is the block that stood at the end of `beside_close()`.
- `beside_close()` changed: calls it (no change of what it does).
- `write_backup()` changed, in three places, none at the function's end: the declaration of
  `keep`; the lines from `exists = !stat(bak, &sb);` to the open of the part file; one block
  right after the checks of the stream (before the `if(beside)` of the rename). From `if(!ok)
  dbg(0, "write_backup(): the write of %s failed\n", bak);` to the closing brace nothing is
  touched.
- `beside_open()` changed: the `chmod` beside the `chown`.
- `save_schematic()` changed: two lines in its failure branch (a new name that was cut).

### Per point

- **C2 REPAIR, the whole cure.** (1) At `fopen(part, "w")` only `EACCES`, `EPERM`, `EROFS`,
  `ENAMETOOLONG` go in place; anything else leaves the autosave file untouched, sets
  `backup_write_failed` and `xctx->backup_ahead` and answers 0, so the sentence is said and the
  way down is refused. (2) An autosave file that is there and is not this window's takes the
  road of `keep`: the sheet to the part file, and `part_bytes_in_place()` only when it is
  whole; it is never renamed over (issue 1958's rule). After a good copy the tail of the
  function runs as it did (the file is this window's from then on); a copy that fails half way
  takes the tail's way of a write in place that failed.
  Rows **E4** (this window's autosave file; a STAND-IN for the errno: the part name leads to
  itself), **E5** (another session's file, the part name leads to `/dev/full`: that file byte
  for byte), **E6** (the next edit with room: the same inode, this window's content). Red as
  handed back: E4 E5 E6 on both arms.
  For real, in a namespace (`p2_ns.sh`): `bak_ino.tcl` (no inode, no block): as handed back
  `autosave file 4096 bytes, as after the first edit: 0, ends whole: 0`; now `3742 bytes, as
  after the first edit: 1, ends whole: 1`, the sentence said. `bak_foreign_big.tcl` (the
  reader's `bak_foreign.tcl` with a first edit of 1200 characters, larger than the page that
  emptying the file frees): as handed back `autosave file 4096 bytes, as it was: 0, ends whole:
  0`; now `3759 bytes, as it was: 1, ends whole: 1`, `backup_ahead=1`, the sentence said. The
  reader's own `bak_foreign.tcl`: the other session's file as it was.
- **C4 REPAIR.** `beside_open()`: the part file gets the saved file's permission bits right
  after it is made, beside the `chown` (in that order: a `chown` can clear bits); the `chmod`
  before the rename stays. Row **P3c**: a stand-in that stops between the two: a file with a
  second name never reaches the rename, and a part name that leads to a scratch file leaves
  that file to be read: mode `00600` (as handed back: `00644`).
- **C6 REPAIR.** `save_schematic()`: `if(bw.cut && !bw.exists) xunlink(schname);` and the
  alert is told that nothing is cut, so it says `No file was made.` No row: a new name written
  in place cannot be made to fail by a stand-in. For real (`c6.tcl`, a Save as to a new name
  of 251 bytes on a full 64 KiB tmpfs): as handed back `the new name is there: 1 0` with
  `INCOMPLETE`; now `the new name is there: 0`, `No file was made.`, the window keeps its name.
- **C1, kept as built.** One Limits sentence in issue 1974 (a process that takes the freed
  room between the removal of the part file and the write into the file; said).
- **C3, no build.** One Limits line and Open 8 in issue 1974 (a part name planted as a link).
- **C5, the papers.** Issue 1974: Open 1 (another user's file goes to the part file first),
  Open 7 and the text of the question (the embedded-symbol door cannot meet it; Close offers
  no save), Limits (room for a second copy; a folder that takes no new file on a full disk).
  This receipt: the two places of `## Pass 2` that named the embedded-symbol door.

### What ran on the last build

- The three suites: `--nogui` `ALL PASS (24 checks)`, `ALL PASS (36 checks)`, `ALL PASS (16
  checks)`; display arm `ALL PASS (29 checks)`, `ALL PASS (44 checks)`,
  `ALL PASS (18 checks)`; once more with `--logdir`: 29, 44 and 18 checks, all pass
  (`p3_own_nogui.log`, `p3_own_disp.log`, `p3_own_logdir.log`).
- The autosave suites: `test_drag_abort_backup_1716`,
  `test_autosave_written_beside_and_renamed_1958`, `test_file_doors_ask_1959` (the recovery
  offer at a load), `test_backup_recovery` (the recovery offer's own; not registered),
  `test_autosave_write_checked_1952`, `test_backup_file`, `test_untitled_autosave_1486`,
  `test_in_hand_not_written_at_the_way_down_1956`, `test_walk_keeps_unsaved_edit_1936`,
  `test_descend_refused_without_autosave_1951`, `test_no_untitled_litter`,
  `test_edited_sheets_say_it_1950`, `test_save_unwritable_says_1960`, `test_check_and_save`,
  `test_close_other_window_1720`, `test_go_back_readonly_1905`, `test_undo_dir_fail_1725`,
  `test_ase_op_cards_on_edited_bench_1938`. `--nogui` (`p3_all_nogui.log`, with the three):
  `RESULT: 20/20 runs passed (1 skipped)` (the one needs a display). Display arm
  (`p3_all_disp.log`): `RESULT: 21/21 runs passed`.
- The table of file kinds once more against the before tree (`p3_kinds.log`): 31 kinds; with the
  inode numbers masked the whole log is line for line the before tree's but for one line, the
  autosave sentence on the terminal in the read-only folder kind (as in pass 2).
- The five fences, last, `--nogui`: `test_issue_stamp` `ALL PASS (102 checks)`,
  `test_home_isolation` `ALL PASS (123 checks)`, `test_startup_quiz` `ALL PASS (422 checks)`,
  `test_ase_saved_results_1705` `ALL PASS (79 checks)`, `test_registered_banner_1626` `ALL PASS
  (10 checks)` (`p3_fences.log`); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`.

### Left

- The autosave file's part file is made with the bits of any new file, as the autosave file
  itself always was: a cell of mode 0600 has an autosave file of mode 0644 on the before tree
  and now (`bakmode.tcl`, both trees: `cell 00600 ; autosave file 00644`). Older, not in a
  ruling; not changed. A question for the user if the cell's bits should hold for it.
- C1 and C3 as the driver ruled (Limits; C3 a card).
- The full regression was not run (the driver's).

## Pass 4

8 December 2026, 02:06 to 02:12. The reader's closing read of pass 3 (section `## Closing read
of pass 3` of `/home/analog/gbs15/driver/verify8_S.md`): its points (a) to (f) hold; two LOW
made by pass 3, both repaired here, and nothing else. Nothing committed. Logs:
`/home/analog/gbs15/R8/S/p4*`. The comparand is the build as handed back after pass 3: the
reader's two probes and the two new rows were run on it before the change (`p4red_*.log`,
`p4_red74*.log`).

### The C functions changed or added, by full name (`src/save.c` only; no Tcl)

- `unlink_made()` NEW (static, above `other_write_failed_alert()`): removes what a write in
  place made under a new name: the name, or for a symbolic link the file it leads to.
- `save_schematic()`, `make_schematic()`, `create_sch_from_sym()` changed: one call each
  (`unlink_made(schname)` in place of `xunlink(schname)`).
- `beside_open()` changed: one line (the early `chmod` adds the owner's read and write bits).
`write_backup()` is not touched in this pass.

### Per point

- **D1 REPAIR, the reader's cure in this tree's way.** `realpath()` is not declared under this
  build's feature macros (nor `lstat()`, `readlink()`: the first pass met it), so the link is
  asked of Tcl as `beside_open()` asks it (`save_link_target`), after the write, when the file
  the link leads to is there: that file is removed and the link stays; a plain name is
  removed as before; a link that still leads nowhere removes nothing. The three places.
  Row **P2b** (the stand-in used for a failed write: the place the link leads to appears, as a
  link to `/dev/full`, at the moment the save asks about the link, so the write through the
  link fails at its flush): as handed back the cell's link is `gone`; now it is a link and
  leads where it led. The stand-in cannot show the cut file going (what it plants is not a
  file the save made); that is the reader's `dl.tcl` in a namespace (`p2_ns.sh ... full`): as
  handed back `the link is there: 0 ; the target: 4096 bytes`; now `the link is there: 1 ; the
  target: none`, the alert `No file was made.`
- **D2 REPAIR, the reader's line.** `beside_open()`: `chmod(part, bits | S_IRUSR | S_IWUSR)`
  right after the part file is made; the `chmod` before the rename gives the exact bits, and
  a file that itself stays keeps its own. Row **P3d** (a file with a second name made 0200
  while open: saved, bits still `00200`, both names hold the edit); row P3c still holds
  (`00600` for a cell of mode 0600). The reader's `wo.tcl`: as handed back `modified=1 alerts=1
  ; saved lines 0`; now `modified=0 alerts=0 ; saved lines 1`.

### What ran on the last build

- The three suites: `--nogui` `ALL PASS (24 checks)`, `ALL PASS (38 checks)`, `ALL PASS (16
  checks)`; display arm `ALL PASS (29 checks)`, `ALL PASS (46 checks)`, `ALL PASS (18 checks)`
  (`p4_own_nogui.log`, `p4_own_disp.log`). The two new rows red as handed back on both arms.
- The table of file kinds against the before tree (`p4_kinds.log`): 31 kinds, line for line
  the before tree's with the inode numbers masked, but for the one line of the autosave
  sentence on the terminal (as in passes 2 and 3).
- The five fences, last, `--nogui`: `test_issue_stamp` `ALL PASS (102 checks)`,
  `test_home_isolation` `ALL PASS (123 checks)`, `test_startup_quiz` `ALL PASS (422 checks)`,
  `test_ase_saved_results_1705` `ALL PASS (79 checks)`, `test_registered_banner_1626` `ALL PASS
  (10 checks)` (`p4_fences.log`); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`.
- Not rerun in this pass: the family and the autosave suites (the change is three calls and
  one line in `src/save.c`, outside `write_backup()`); the full regression (the driver's).

