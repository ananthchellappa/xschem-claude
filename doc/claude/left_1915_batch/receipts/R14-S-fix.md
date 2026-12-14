# R14-S: the start line's question about an earlier session's unsaved work is not given up, and a first edit does not write over that work (issues 2290, 2291)

Item S of the third batch of the twelfth round (second half). Builder's receipt; nothing is
committed. Base: `ccf25d3e2` (the merge copy's head); the issue stamps name `fb0fa086e`. Probes,
logs, pictures: `/home/analog/gbs15/R14/S/`. The card: `autosave-offer-lost-at-start-when-is-it-repaired`;
chosen on the round's decisions page; answered OK there on 13 December 2026.

**Procs and functions changed or added (full names):**

- changed: `write_backup()` (`src/save.c`); the branch `backup` of the dispatcher in
  `src/scheduler.c` (one sub-command more, `xschem backup answered`);
  `::backup_offer_launch_show`, `::xschem_recover_backup` (`src/xschem.tcl`).
- added: `backup_answer_note()`, `backup_aside_due()`, `backup_aside_write()`,
  `backup_aside_same()`, `backup_keep_aside()`, `backup_aside_say()` and the static
  `backup_aside_name` (`src/save.c`); three fields of `Xschem_ctx` (`backup_answered_known`,
  `backup_answered_st`, `backup_answered_nsec`, `src/xschem.h`); `::backup_offer_launch_left`,
  `::autosave_aside_words`, `::autosave_aside_short`, `::autosave_aside_say` (`src/xschem.tcl`).
- tests: new `tests/headless/test_start_offer_not_given_up_2290.tcl`, registered in both lists of
  `tests/run_regression.tcl`; one setting each in `tests/headless/test_fluid_rotate_body_route_0130.tcl`
  and `tests/headless/test_fluid_sibling_pin_backbone_short_0098.tcl` (the autosave off before
  their first load: both edit a fixture of the tree and are not registered).
- papers: `doc/claude/issues/2290-*.md`, `doc/claude/issues/2291-*.md`, two questions in
  `src/startup_quiz_bank.tcl` (topic `Earlier unsaved work`, new), this receipt, the look card
  `/home/analog/gbs15/R14/S/S_look.md`.

## Last small pass

After the closing reading (`/home/analog/gbs15/driver/verify14_S2.md`) and the driver's rulings on
it (`/home/analog/gbs15/R14/rulings14_S3.md`, Y1 to Y11). Same copy, nothing committed. Clock:
06:58:23 to 07:17:20 on 14 December 2026 by `date`; the guard never held a start of this pass.
**Where this section and the ones below differ, this one is the state.**

### What each ruling became

- **Y1 built.** The refusal's sentence (`::autosave_failed_words`, the causes `keep-*`) names the
  cure that keeps the earlier work first and says what the save does. As the product says it
  (row `S2291-A22`, the names taken): `'tb.sch': the autosave file tb~.sch in <folder> holds
  unsaved work this window was never asked about (an earlier session's, or another session's
  that has this sheet open) and no copy of it could be made beside it (the name
  tb_unsaved_<date>_<time>.sch and its numbered ones (_2 to _99) are all taken by other
  files), so it is left as it is and this edit and the later ones are not autosaved. To keep
  that work, move tb~.sch away first (its work is then kept, and the next edit is autosaved
  again). File > Save ends this too, but the save removes tb~.sch and the work in it.` Status
  line (`::autosave_failed_short`): `Autosave file not written: it holds earlier unsaved work.
  Move it away to keep that; File > Save removes it.` The block comment of issue 2291 in
  `src/save.c` and the Limit of issue 2291 say what a save does ("No EDIT destroys that work.
  A real save still removes the file and the work in it"). Rows: `A22c` (the file read between
  the save and the next edit: gone; the order of the two cures; the words) and `A17b`.
- **Y2 built, as one condition** (`$why eq {keep-folder}`, where the words are made, in both
  procs). In the folder that takes no new file: `... are not autosaved. To keep that work, copy
  tb~.sch into another folder first (it cannot be moved away from this one). File > Save writes
  the sheet in place and tb~.sch stays through the save; the next edit after the save writes
  over it.` Status line: `Autosave file not written: it holds earlier unsaved work. Copy it
  elsewhere to keep that, then File > Save.` **One thing here is mine and the driver's to
  strike**: the ruling names "File > Save writes in place; the file cannot be moved away"; I
  added the copy into another folder, because Y1 asks for the cure that keeps the earlier work
  first and in that folder it is the only one (the file was read there: an unreadable one has
  the cause `keep-unread`). The copy itself was not forced by a row. Row `A17b`: the save
  answers 0 there, the file read between the save and the next edit is as it was, the edit
  after it writes over it.
- **Y3 built.** One comparison more in the last test of `backup_aside_due()`: `st_ctime` and
  its nanoseconds (`backup_stat_cnsec()`, new, under the same `#if` as `backup_stat_nsec()`)
  against the stored `xctx->backup_answered_st`; no new field. Rows `A27` (written again in
  place) and `A28` (answered No, which removes the file, then a file of the same name, length
  and second). The Limit of issue 2291 says what else moves the change time.
- **Y4 not built, as ruled.** The Limit is corrected; the pin row is `S2291-A15b` (it says in
  its name that it is a pin and names the open card); Open 6 of issue 2291 and card 10 below.
- **Y5 not built, as ruled.** The state is named rightly in the Limit of issue 2291, in the
  comment of `backup_aside_due()`, in the Gap of the repair pass below and in the bullet *Which
  file*; Open 7 and card 11.
- **Y6 NOT built: a Limit** of issue 2291 with the reader's row
  `way-down-with-no-copy-possible-names-taken`. Where the way down chooses its words
  (`carry_check()`, the arm `exists && !mine && !door`, not `held`) the case can be told by one
  test (`xctx->backup_said_why` begins with `keep-` and `xctx->backup_said_path` is this file),
  but words that are true there need the folder cause apart from the others (Y1's cures are
  not Y2's), which is a second condition, and a new short form there is measured in pixels by
  rows P* of `test_descend_refused_without_autosave_1951`. So it is the Limit.
- **Y7: a Limit** of issue 2291 with the reader's row `off-then-on`. Nothing built.
- **Y8 done**: `## Cards` below (twelve; the two-xschem card with the save's removal is card
  10, the keyboard guard's card 9); the Limit of the change time; the Limit "Where the sentence
  of a kept file is seen, and the refusal's"; the bullet *Which file*; the Gap about
  `keep-long` closed with the reader's words; the Join.
- **Y9 done**: no pass or ruling label is left in a line of mine in `src/save.c`,
  `src/xschem.tcl` or the suite (by `git diff -U0` and a grep of the added lines for `repair
  pass`, `ruling`, `(T<n>)`, `second reading`, `first build`: nothing). The labels of the same
  kind in both issue files went too. Labels in lines that are not mine (issues 1982, 2171 and
  others) are untouched.
- **Y10**: nothing changed.
- **Y11: no `rmdir` was run, because both folders were already gone** when I came to them:
  `tests/headless/.scratch/_suitecwd_3062890` and `_suitecwd_3100210` answer `No such file or
  directory`. I did not remove them by hand; the harness's own sweep of folders of dead runs
  (`scratch.tcl`, named in `tests/headless/suite_cwd.sh`) is what takes such folders, and my
  first suite run of this pass went through it. I did not see them go.
- `remove_backup()` in `save_schematic()` is untouched.

### Rows red first

Written first and run on the copy as it stood (the build of 04:41, the sentence and the test of
the repair pass): `logs/y_red_nogui_*`, `logs/y_red_display_*` in `/home/analog/gbs15/R14/S/`.

| row | on the copy as it stood | after |
|---|---|---|
| `S2291-A27` written again in place, same length, same second | `{{} 0}`: written over, nothing kept | kept |
| `S2291-A28` answered No, then a file of the same name, length and second | `{{} 0}` | kept |
| `S2291-A17b` the folder: the sentence, the file between the save and the next edit | the words `{0 0 1 0}` (no copy named, "move tb~.sch away" said); the measures `0 1 {1 0 0}` already as now | green |
| `S2291-A22c` the names taken: the order of the cures, the words, the file between | `{0 0 0 1}`: the file gone at the save, File > Save named first, "the next edit then writes over" said | green |
| `S2291-A15b` the pin | green (it pins what the code does) | green |

`A28` was red in both runs; whether the new file had the removed one's inode number is a
`note:` line of the row that `run_suites.sh` does not carry into its log, so I did not read it.

### What I ran (the rebuilt copy; each suite once, one at a time, behind the guard)

One serial `make -C src` (rc 0, no warning; `logs/y_make.txt`), `src/xschem` of 07:08:05. Every
start with `env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t14/s`, niced, through
`/home/analog/gbs15/R14/S/suites.sh`; the guard held none of them (`wait=0s` on every line).

| what | arm | verdict | log |
|---|---|---|---|
| `test_start_offer_not_given_up_2290` | `--nogui` | ALL PASS (30 checks), 4 `skip:` lines (the rows that need a display) | `logs/y_after_nogui_*` |
| the same | display | ALL PASS (46 checks) | `logs/y_after_display_*` |
| the same | `--logdir` | ALL PASS (46 checks) | `logs/y_after_logdir_*` |
| the same | display, `AUDIT_SCREEN=1366x768x24` | ALL PASS (46 checks) | `logs/y_1366_display_*` |
| the family, the 29 suites of the repair pass's display run (`work/y_fam_list.txt`) | display | 29 of 29 PASS | `logs/y_chain.txt`, `logs/y_fam_display_*` |
| the fences: `test_issue_stamp` (102), `test_startup_quiz` (768), `test_no_untitled_litter` (28, 2 skips), `test_selflog_grep_guard` (392), `test_rdw_seam_1245` (49), `test_snprintf_fmt_1608` (48), `test_ase_saved_results_1705` (85), `test_registered_banner_1626` (10), `test_home_isolation` (123), `test_fluid_capture_1817` (1 skip) | `--nogui` | 10 of 10 PASS | `logs/y_chain.txt`, `logs/y_fence_nogui_*` |
| `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14s` | | terminators 2, hcases 552, dcases 532, dups 0, quiz complete=1 questions=571, strays 0 | |
| `tclsh tests/headless/issue_stamp.tcl` | | `ISSUE-STAMP: ok (0 problems)` (issue 2291 now `open=7`) | |

The family was not run on `--nogui` or `--logdir` in this pass, nor the watch runs of the
repair pass (which suites' files the product keeps aside): the comparison this pass adds makes
a file kept where it was written over, never the other way.

The copy after all runs: `git status --short` 12 lines (the same twelve files); `git diff
--stat` 8 files; no `*_unsaved_2*`, `*~.sch` or `*~.sym` in the copy; `tests/headless/.scratch`
and `/home/analog/t14/s` empty (their owners removed them); the newest `/tmp/Xschem.log*` is
still `Xschem.log.3` of 13 December 19:49:04. No `kill`, no TaskStop, nothing committed.


### What is not done

- The whole regression (not mine to run).
- Y6 and Y7 are Limits, Y4 and Y5 cards: nothing built for them.
- The copy into another folder that the folder's sentence names was not forced by a row, nor
  the move away that the other sentence names (the closing reader measured the move; a rename
  by a computed path is not for a suite of mine).
- The look card `/home/analog/gbs15/R14/S/S_look.md` was not typed again: none of its steps
  meets the refusal's sentence.
- The new words were not looked at in the user's form (their length in the status line at the
  user's window width was not measured in pixels; in letters both short forms are shorter than
  the one they replace).

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify14_S1.md`) and the driver's rulings on
it (`/home/analog/gbs15/R14/rulings14_S1.md`, T1 to T10). Same copy, nothing committed. Clock:
04:31:06 to 05:07 on 14 December 2026 by `date`; the guard never held a start of this pass.
**Where this section and the ones below differ, this one is the state**; the lines below that
the pass made untrue are corrected in place (the sentences of "What is built", the table's
line R6, decisions 4 and 7, the Join).

### What each ruling became

- **T1, built as ruled.** `backup_aside_due()`: "newer than the cell's file" is asked of the
  cell's time as this window read it (`xctx->time_last_modify`, the figure `callback()`
  compares with); where the window has none (0) the file's time on the disk, as before. One
  `if` block; nothing that feeds the field is touched (stop rule not reached). Row `S2291-A13`
  stands and passes. Rows: `S2291-A20b` (the reader's T2: the time of now, one event, no
  edit), `S2290-B10` (the reader's T3: the question due and waiting, the window minimized, the
  time of now, one event), `S2291-A25` (the same comparison on both arms: the time of now,
  then a script's edit); `S2291-A20` stays beside them.
- **T2, not built.** Issue 2291's Limit on two xschem now carries the reader's measurement
  (rows H1c, H1a of its probe). No row.
- **T3, nothing built.** Issue 2291 (Limits, "Where the sentence of a kept file is seen") and
  the look card (its second paragraph and step 3) say where the sentence is seen at 768 and
  1080 rows with the saved 1307x1040 window, and that a screen that holds the window whole
  shows the status line.
- **T4, built as ruled: one way.** Wherever `backup_keep_aside()` makes no copy, the earlier
  file is left as it is and `write_backup()` refuses this edit's write through the new
  `backup_aside_refused()`: on the road in place (a folder that takes no new file) before
  anything is opened, on the road of a file that is not this window's after the hidden file
  was removed. The cause is noted where the copy fails (`keep-taken`, `keep-unread`,
  `keep-long`, `keep-folder`, `keep-full`, `keep-other`) and said by the sentence every
  refused autosave write has (`autosave_failed_say`), once for the file and the cause:
  `'tb.sch': the autosave file tb~.sch in <folder> holds unsaved work this window was never
  asked about (an earlier session's, or another session's that has this sheet open) and no
  copy of it could be made beside it (<cause>), so it is left as it is and this edit and the
  later ones are not autosaved until you File > Save the sheet (the next edit then writes over
  that file) or move tb~.sch away (its work is then kept).` The causes as said: `the folder
  <folder> takes no new file (it is read-only)`; `the name tb_unsaved_<date>_<time>.sch and
  its numbered ones (_2 to _99) are all taken by other files`; `that file cannot be read (the
  system says: Permission denied)`; `the copy's name would be too long`; `the disk is full, or
  a quota stops the write`; `the copy could not be written (the system says: ...)`. Status
  line: `Autosave file not written: it holds earlier unsaved work that could not be copied.
  File > Save, or move it away.` A copy cut short leaves no half file (row `S2291-A26`). Row
  `S2291-A17` is TURNED, with its reason in a comment above it; `S2291-A22` is the row for
  `_100` (ninety-nine names taken: no hundredth file, a second edit refused and silent),
  `A22b` the cure by File > Save, `A23` the file that cannot be read.
- **T5, papers.** Issue 2290 (Limits and Open 2) and decision 7 below read "at the first try,
  busy or free", with the reader's row E9.
- **T6, rows.** `S2291-A24`: a cell's name with a blank (`my cell.sch` gives `my
  cell_unsaved_<date>_<time>.sch`). No row for two xschem.
- **T7, papers and the look card.** Issue 2291's "all covered" now names the shapes that were
  measured and says which one the first build lost; its Limits gain what T4 leaves, the place
  of the sentence (T3) and the same-second case. The figures: `git diff --stat` at 05:01: 8
  tracked files, 428 insertions, 4 deletions; four untracked files (the suite, two issue
  files, this receipt). The look card has the reader's three corrections (the tip's `Close`
  and a click on the sheet before Alt+F5; the status line only on a screen that holds the
  window; "make this copy once") and was typed whole once at 1366x768 and once at 1920x1080.
- **T8, built as ruled; the stop rule not reached; and a measurement that the driver should
  read.** `backup_offer_box_keyboard` (new), called by one line of `backup_offer_box_front`
  where the box is brought in view: when the keyboard is in another window of xschem it is
  given to the box's default button (plain `focus`: nothing is taken from another program),
  and `xschem_recover_backup` gives it back to that window when the box goes. Nothing of the
  box's words or buttons is touched. Row `S2290-B11` forces the cause (another window asks
  for the keyboard right after the box was made, which drops Tk's pending request) and was
  red: the keyboard stayed in that window for as long as the box stood. **But in the user's
  form the keyboard reaches the box by itself**: on the base build (`reh/logs/pb.txt`) and on
  the copy before this pass (`p0`) it is in the Library Manager's list at the box's first
  sight, which is what the reader read (its line is written at that instant), and on `Cancel`
  0.1 s later and for as long as the box stands; after the answer it is back in the list.
  After the pass the same (`p1` 1366x768, `p2` 1920x1080, `p3`). So on the measured start
  line this changes nothing a user can see; it guards the order of events the row forces.
- **T9, T10.** Decision 4 is rewritten below as T4 has it; the others stand. The gate is the
  driver's.

### Procs and functions changed in this pass (full names)

- `src/save.c`: changed `backup_aside_due()`, `backup_keep_aside()`, `backup_aside_say()` (one
  argument now), `write_backup()`; added `backup_aside_refused()`, the statics
  `backup_aside_wanted` and `backup_aside_why`, a forward declaration of `backup_why_of()`.
- `src/xschem.tcl`: changed `::autosave_failed_words`, `::autosave_failed_short`,
  `::autosave_aside_words`, `::autosave_aside_short`, `::autosave_aside_say`,
  `::backup_offer_box_front`, `::xschem_recover_backup`; added `::backup_offer_box_keyboard`.
- `tests/headless/test_start_offer_not_given_up_2290.tcl`: row `S2291-A17` turned; rows
  `S2291-A20b`, `A22`, `A22b`, `A23`, `A24`, `A25`, `A26`, `S2290-B10`, `B11` added; the helper
  `failed`.
- Papers: both issue files, the look card, this receipt. Not touched in this pass:
  `src/xschem.h`, `src/scheduler.c`, `src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`,
  the two fluid suites. One serial `make` (rc 0, no warning in `save.c`; `src/xschem` 2126712
  bytes).

### Rows red first

The rows were written before any product change and run on the copy as it stood
(`logs/red_nogui_*.txt`, `logs/red_display_*.txt`):

- `--nogui`: 4 FAILED (20 passed): **A17** (the earlier file written over, the old sentence),
  **A22** and **A23** (the write was refused, but the sentence gave the system's word, "File
  exists" and "Permission denied", in place of the cause and named no cure for the file),
  **A25** (nothing kept).
- display: 7 FAILED (33 passed): the same and **A20b** (nothing kept), **B10** (`{{1 1 1 0} {}
  0 0}`: marked changed, the offer ended, nothing kept), **B11** (`{.kb.lb {0 0} .kb.lb 1}`:
  the keyboard not in the box 0.7 s after it came).
- Passing there, as they should: `A22b` (the cure) and `A24` (the blank held already: a
  coverage row). `A26` was written after the rebuild: seen red against the base build only
  (`logs/base3_nogui_*.txt`, 14 FAILED there), not on the copy as it stood.

### What I ran, by arm (the rebuilt copy; each suite once, one at a time, behind the guard)

- The suite `test_start_offer_not_given_up_2290`: `--nogui` ALL PASS (25 checks, four `skip:`
  lines for the display rows), display ALL PASS (41), `--logdir` ALL PASS (41)
  (`logs/rep3_<arm>_*.txt`).
- The family, `--nogui` (`logs/chain_r2.txt`): `test_file_doors_ask_1959` (16),
  `test_backup_recovery`, `test_backup_file`, `test_discard_removes_autosave_1980` (17),
  `test_level_file_of_another_session_1999` (58), `1958` (21), `1952` (34), `1992` (25), `1990`
  (32), `2099` (15), `2076` (13), `test_untitled_autosave_1486` (13),
  `test_descend_untitled_preserve`, `2005` (97), `1977` (152), `1996` (17), `1994` (3), `2029`
  (11), `1995` (13), `test_drag_abort_backup_1716` (75), `2174` (22),
  `test_fluid_rotate_body_route_0130` (7), `test_raw_read_dispatch` (139),
  `test_in_hand_not_written_at_the_way_down_1956` (53),
  `test_descend_refused_without_autosave_1951` (49): all PASS.
- The family, display (`logs/chain_r3.txt`): `1959` (64), `1980` (41), `1994` (94), `1999`
  (89), `1716` (113), `1977` (181), `1996` (35), `2005` (100), `2029` (57), `1995` (32), `2041`
  (15), `test_statusmsg_hold_0248` (7), the two fluid suites (3, 7), `test_backup_recovery`,
  `test_backup_file`, `1486` (13), `1958` (21), `2099` (16), `2076` (15), `2174` (22),
  `test_context_menu_log` (8), `test_gesture_end_log` (32), `1952` (36), `1992` (32), `1990`
  (32), `test_descend_untitled_preserve`, `test_close_other_window_1720` (137),
  `test_no_untitled_litter` (29): all PASS.
- The family, `--logdir` (`logs/chain_r4.txt`): `test_context_menu_log` (8),
  `test_gesture_end_log` (32), `1959` (64), `1980` (41), `1999` (89), `1716` (114), `2041` (15),
  `1952` (36), `1990` (32), `1992` (32), `test_no_untitled_litter` (29), the two fluid suites
  (7, 3): all PASS.
- The fences, `--nogui`: `test_issue_stamp` (102), `test_startup_quiz` (768),
  `test_no_untitled_litter` (28), `test_selflog_grep_guard` (392), `test_rdw_seam_1245` (49),
  `test_snprintf_fmt_1608` (48), `test_ase_saved_results_1705` (85),
  `test_registered_banner_1626` (10), `test_home_isolation` (123), `test_fluid_capture_1817`:
  all PASS. After the last edit of the issue files: `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: `terminators: 2`, `dups=0`, `quiz:
  complete=1 questions=571`, `stray entries outside the lists: 0`.
- Item J's text of `test_file_doors_ask_1959` (`4b0bd7121`) on the rebuilt copy, display:
  `OVERALL: ok (66 checks)` (`logs/jtext2_display.txt`).
- The user's form, off screen: the corrected look card whole at 1366x768 (`reh/logs/` f1, f2,
  f3) and at 1920x1080 (g1, g2, g3); plain starts for the keyboard (pb on the base build, p0
  before the pass, p1, p2, p3 after). A first pass of the card (c1, c2, c3) is void: see
  "what changed" below.
- After all runs: `git status --porcelain` 12 lines (the same 8 changed and 4 new files); no
  `*_unsaved_2*`, no `*~.sch`, no `*~.sym` in the copy; `tests/headless/.scratch` empty; the
  newest `/tmp/Xschem.log*` is still `Xschem.log.3` of 13 December 19:49:04; the rehearsal's
  ten `Xschem.log*` in my temp folder `/home/analog/t14/s` removed by their literal names.
- Not run: the whole regression; the family's suites beyond those named.

### What changed that nobody asked for

- **The sentence "could not be kept ... so it is no longer on the disk" is gone from the
  product** (`autosave_aside_words`, `autosave_aside_short`): after T4 it can never be true.
- **T8 serves every door of the box**, not the start line alone: the box is put up by one
  proc for all of them. It acts only when the keyboard is in another window of xschem; at
  the other doors the box has it already (the family's suites of issue 1959, 1994, 2029 and
  J's text pass).
- **The keyboard is given back with `focus -force`** to the window the box took it from, as
  the Library Manager takes it itself; Tk's own way back runs first and is then overruled
  only in that case.
- **T1 reaches one case more than the reader's**: a sheet's file that another program saved
  with new content after this window read it, with an earlier autosave file newer than the
  sheet as read and older than that save: kept aside at this window's first edit (before:
  written over as an older file).
- **While the write is refused, every later edit writes the hidden file, tries the copy again
  and removes the hidden file** (up to ninety-nine names looked at): as it was for the taken
  names since the first build; now also in a folder that takes no new file (there nothing is
  written at all).
- **The look card's copy line is `cp -rp`**, beyond the sentence the reader asked for: typed
  as it was, the copy and step 1 fell into one second in my harness and the card asked
  nothing and kept nothing (runs c1 to c3; a hand that pastes the two lines at once would
  meet the same). With `-p` the copy keeps the bench's own time.
- Rows beyond the ruled ones: `A22b` (the cure), `A23` (unreadable), `A25` (T1 on both arms),
  `A26` (cut short).
- **While the write is refused the way down from the edited sheet is refused too** (read in
  the code: the way down writes the autosave file again and needs it), as after every refused
  autosave write, until File > Save. In a folder that takes no new file the first build wrote
  the file in place and went down.

### Does the changed comparison keep a file a suite did not plant? And one finding

The watch of the first pass (`probes/trace_family.tcl`: a line at every kept-aside sentence)
run again on the rebuilt copy, display, nine suites (`logs/trace2_display_*.txt`): all pass;
`1999` says the sentence once (before U7), `1980` once (before J5c), `2005` once (before R4),
`1959` once (before M7): each over a file the suite planted as another session's, as before
the pass; `2099`, `1977`, `1486`, `2029`, `1994` never. No keep of a suite's own file.

**F9 (LOW, from the first build's rule, not from this pass; not built):** in that run the
base's text of `test_file_doors_ask_1959` kept NOTHING at its row M5 (an edit before the
timer), where the first pass's run had kept the file. Measured with a watch on the files the
suite plants (`probes/trace_plant.tcl`, `logs/trace_plant1.txt`): the file planted for M5 has
the inode (1719172, given out again after the suite deleted the file of M4b), the size (439)
and the whole-second time of the file that M4b had answered Yes about one row before, in the
same second: for `backup_aside_due()` it is the file the question was answered about, and
the edit writes over it. This is the second reading's H8e in the shape of a test: only a time
set by hand (`file mtime`, no nanoseconds) on bytes of the same size in the same second does
it. One field more in the noted identity (the file's change time, which no `file mtime` can
set) would end it; nobody ruled it and I did not build it. The row M5 itself passes either
way (it does not look for a kept file).

### Gaps of this pass

- T1 where the window has no time of the cell: that is after a QUIET walk (`xschem go_back 2`:
  the hierarchy walks, the operating point's walk, the cell view dialog) and after `xschem load
  -noundoreset`, not after a hand's way down and up, which notes the time (corrected in the
  last small pass; I had named the state wrongly). There the file's time on the disk is asked,
  as before, and a sheet's file given the time of NOW before the first edit loses the earlier
  work (the closing reader's probe `/home/analog/gbs15/R14/Sv/c2/t1.tcl`, rows Q). Not built:
  a card (see `## Cards`).
- The cause `keep-long`: CLOSED by the closing reader, who forced it on this build on both
  roads (a name of 240 letters on the road in place, of 230 on the road of the hidden file):
  the sentence's cause reads `the copy's name would be too long`
  (`/home/analog/gbs15/driver/verify14_S2.md`, its table of causes). `keep-full` and a disk
  that is really full: not forced.
- T8: no real key was sent to the box; in the user's form no difference could be shown (see
  T8 above); "another program has the keyboard" was not forced.
- `A26` not seen red on the copy as it stood.
- The look card: a real click on the sheet cannot be made on this machine (stand-in); the
  sentence's place in the Command window's view at 1366x768 is the reader's reading, at
  1920x1080 mine.
- The whole regression; the system that is not Unix.

## What is built

**Issue 2290, the question is not given up.** `::backup_offer_launch_show`: while a file is due
(`backup_offer_launch_pending`) a busy try is no longer counted out. The first tries come as
before (250 ms apart), after them one try a second, until the main window is viewable, no
dialog holds a grab and the editor's state holds nothing but the selection's bit. A try ends
the trying, unasked, when `::backup_offer_launch_left` (new) finds nothing left to ask about:
no window or tab of the start line still shows its sheet at the top level, unedited, with a
newer autosave file beside it. A selection alone is not busy (`ui_state & ~8`). With no file
due the tries are counted as before and the offer ends by itself. The tip of the day already
waited on `backup_offer_launch_pending` with no count (`startup_quiz::launch_show`, unchanged),
so it now waits as long as the question is due and comes after the answer.

**Issue 2291, the fail safe.** One place, `write_backup()`, where every edit writes the
autosave file. Before this session's sheet goes into a file that `backup_aside_due()` names,
`backup_keep_aside()` copies that file's bytes into a NEW file beside the cell and
`backup_aside_say()` has `::autosave_aside_say` say one sentence (status line with `-hold`,
Command window, the terminal with no display).

- *Which file*: exists, plain, not empty; not this window's own (`xctx->backup_owned`, by the
  file, not the spelling); not held by a window or tab of this session; newer than the cell's
  time AS THIS WINDOW READ IT (`xctx->time_last_modify`; the file's time on the disk where the
  window holds none: after a quiet walk and after `xschem load -noundoreset`), or the cell has
  no file; and the question was not answered in this window about the file as it stands
  (`xschem backup answered` notes the file's device, inode, size, time of writing and, since
  the last small pass, time of change at the answer; a file written after the answer is
  another file). Cancel, No and Yes are each an answer.
- *The name*: `<cell>_unsaved_<YYYYMMDD>_<HHMMSS><ext>`, the date and time of the autosave file
  itself; `_2` to `_99` when the name is taken by other bytes; a file of that name with the same
  bytes is taken as the copy. Made with `O_CREAT|O_EXCL|O_NOFOLLOW`, the mode of the autosave
  file, never written over, removed by nothing.
- *The sentences* (copied from the product's output, `logs/roads_after.txt`):
  status line `Earlier unsaved work kept as tb_unsaved_20261214_001506.sch (File > Open)`;
  Command window `'tb.sch': this edit replaced the autosave file tb~.sch, which held unsaved work
  this window was never asked about (an earlier session's, or another session's that has this
  sheet open). That work was kept first, as <folder>/tb_unsaved_20261214_001506.sch: File > Open
  that file to see it. Nothing removes it but you.` (The first build had a second sentence
  for a folder that takes no new file, "could not be kept ... no longer on the disk": gone
  with the repair pass, where nothing is written over when no copy can be made.)

### "Today" and after: the six roads, each forced

One probe, `/home/analog/gbs15/R14/S/probes/roads.tcl`, run on a private display 1366x768 with a
window manager, once on the code before (binary and Tcl of `/home/analog/g14trunk`, at the base;
`logs/roads_before.txt`) and once on my build (`logs/roads_after.txt`); both rc 0. The bench is
`tb.sch` (V1 and R1) with an earlier session's `tb~.sch` beside it (R1 only, no V1). "Lost"
means: after the first edit `tb~.sch` holds this session's sheet, the earlier bytes are in no
file of the folder, and nothing was said.

| road | before | after |
|---|---|---|
| control: nothing held | box at 300 ms; answered Cancel; the edit replaces the file (as the box says) | the same |
| R1 another dialog holds a grab 12 s | offer ended by itself at 10309 ms, no box then or later; first edit: **lost** | box at 12320 ms, right after the grab went; Yes gives the earlier work |
| R2 main window minimized 12 s | ended at 10346 ms, no box; **lost** | box at 12332 ms, after the window was shown; Yes gives the earlier work |
| R3 a device selected, left selected | ended at 10330 ms, no box, also after the selection was dropped; **lost** | box at 301 ms |
| R2e minimized, an edit after 2 s | **lost**; the offer went on for 10320 ms | kept as `tb_unsaved_<date>_<time>.sch`, the sentence said; the offer ended at once (2053 ms), nothing asked later |
| R4 a `--pipe` start (never offers) | **lost** | kept, said |
| R5 an edit before the first try | **lost** | kept, said; the offer ended at its first try with no box |
| R6 the hunt's road IN THE FORCED SHAPE: the sheet's file moved by ONE SECOND (still older than the earlier work), the pointer moves once | sheet marked changed with no edit, its autosave written: **lost** | kept, said |
| the same road in the shape of real use: the file given the time of NOW (second reading, rows T2, T3; mine `S2291-A20b`, `A25`, `S2290-B10`) | **lost** | first build: **lost**; since the repair pass: kept, said |

So on the code before, the earlier session's edits did NOT survive on the hunt's road either.

**What a try costs** (`logs/roads_after.txt`, lines `COST`; Tcl's `time`, the machine at a load
of about 8): one look at what is left to ask about 9.1 microseconds, the three busy tests 0.7,
a whole busy try with the window minimized 12.9. One a second while the window is away.

### The rows, and how each was seen red

Suite `tests/headless/test_start_offer_not_given_up_2290.tcl`: group A (issue 2291, both arms),
group B (issue 2290, the display), group C (a second xschem started as a hand starts one, its
window minimized 15 s). On my build: `--nogui` ALL PASS (19 checks; four `skip:` lines: A3,
A19 with A20, group B, group C, which need a display), display ALL PASS (32 checks), `--logdir`
ALL PASS (32 checks); each arm run again after the last change of the suite's text
(`logs/after3_<arm>_test_start_offer_not_given_up_2290.txt`).

Seen red with the SAME suite text on the binary and Tcl of the code before
(`XSCHEM=/home/analog/g14trunk/src/xschem`, logs `logs/before*_test_start_offer_not_given_up_2290.txt`):

- `--nogui` (`logs/before2_nogui_*.txt`, 9 failed, 7 passed): **A1** (nothing kept, the file
  holds this session's sheet), **A2** (nothing said), the stop of group A at A5 (the kept file
  it reads is not there: A5, A6 behind it), the stop of the group of A7 and A8 (the same
  file), **A10** (a file written after the answer: not kept), **A13b** (a sheet with no file),
  **A16** (the child with no display: nothing kept, nothing on its standard error), **A17** (no
  sentence in a folder that takes no new file), **A18** (the way down). That run was made
  before row A21 was added.
- display, the suite's last text (`logs/before2_display_*.txt`, 19 failed, 11 passed): the
  same and **A19** (`load_new_window`), **A20** (the hunt's road: the file's time moved, the
  pointer moved once), **A3** (the status line holds the pointer's readout, not the
  sentence), **B2** (a device selected: no box, `{8 {} 0 1 0}`), **B4** (minimized: the offer
  ended inside its counted tries and nothing was asked when the window was shown), **B5** (no
  try past the counted ones), **B6** (minimized and an edit: nothing kept), **B7** (a grab),
  **B8** (the tip came without the question), **C1** (the real start minimized for 15 s: no
  box after the window was shown).

Rows that pass on both (controls, as they should; eleven on the display): A4 (it reads the
kept NAME only: a fence on the name), A9 (answered Cancel: nothing kept), A11 (Yes), A12 (No),
A13 (older file), A14 (own file), A15 (autosave off), A21 (this session's own two-level work),
B1 (nothing held), B3 (a symbol in hand for less than the counted tries), B9 (no file due:
counted as before).

### The family and the fences on the three arms

One suite at a time behind the guard, `tests/headless/run_suites.sh`, private display. Logs:
`/home/analog/gbs15/R14/S/logs/after_<arm>_<suite>.txt`; the verdict lines: `logs/chain_*.txt`.

- `--nogui`: `test_file_doors_ask_1959` (16), `test_backup_recovery`, `test_backup_file`,
  `test_discard_removes_autosave_1980` (17), `test_level_file_of_another_session_1999` (58),
  `test_autosave_written_beside_and_renamed_1958` (21), `test_autosave_write_checked_1952` (34),
  `test_autosave_sentence_names_the_cause_1992` (25), `test_autosave_mode_and_new_hidden_file_1990`
  (32), `test_edit_beside_other_tabs_file_2099` (15), `test_one_set_of_words_second_tab_2076` (13),
  `test_untitled_autosave_1486` (13), `test_descend_untitled_preserve`,
  `test_paste_in_hand_writes_nothing_2005` (97), `test_given_up_leaves_no_step_1977` (152),
  `test_in_hand_given_up_when_sheet_replaced_1996` (17), `test_doors_ask_before_sheet_goes_1994` (3),
  `test_typed_reload_and_clear_ask_2029` (11), `test_unreadable_file_is_not_loaded_1995` (13),
  `test_drag_abort_backup_1716` (75), `test_refusal_line_comes_down_2174` (22),
  `test_fluid_rotate_body_route_0130` (7, twice): all PASS. Skipped whole by the launcher on
  this arm (display suites): `test_two_spellings_one_file_2041`, `test_context_menu_log`,
  `test_gesture_end_log`, `test_statusmsg_hold_0248`, `test_fluid_sibling_pin_backbone_short_0098`.
  The `skip:` lines inside the passing suites are their own display rows (read: none is new).
- display: `test_file_doors_ask_1959` (64), `test_discard_removes_autosave_1980` (41),
  `test_doors_ask_before_sheet_goes_1994` (94), `test_level_file_of_another_session_1999` (89),
  `test_drag_abort_backup_1716` (113), `test_given_up_leaves_no_step_1977` (181),
  `test_in_hand_given_up_when_sheet_replaced_1996` (35), `test_paste_in_hand_writes_nothing_2005`
  (100), `test_typed_reload_and_clear_ask_2029` (57), `test_unreadable_file_is_not_loaded_1995` (32),
  `test_two_spellings_one_file_2041` (15), `test_statusmsg_hold_0248` (7),
  `test_fluid_sibling_pin_backbone_short_0098` (3, twice), `test_backup_recovery`, `test_backup_file`,
  `test_untitled_autosave_1486` (13), `test_autosave_written_beside_and_renamed_1958` (21),
  `test_edit_beside_other_tabs_file_2099` (16), `test_one_set_of_words_second_tab_2076` (15),
  `test_refusal_line_comes_down_2174` (22), `test_context_menu_log` (8), `test_gesture_end_log` (32),
  `test_autosave_write_checked_1952` (36), `test_autosave_sentence_names_the_cause_1992` (32),
  `test_autosave_mode_and_new_hidden_file_1990` (32), `test_descend_untitled_preserve`: all PASS.
- `--logdir`: `test_context_menu_log` (8), `test_gesture_end_log` (32), `test_file_doors_ask_1959`
  (64), `test_discard_removes_autosave_1980` (41), `test_level_file_of_another_session_1999` (89),
  `test_drag_abort_backup_1716` (114), `test_two_spellings_one_file_2041` (15),
  `test_autosave_write_checked_1952` (36), `test_autosave_mode_and_new_hidden_file_1990` (32): all PASS.
- fences, `--nogui`: `test_issue_stamp` (102), `test_startup_quiz` (768, after F4's cut),
  `test_registered_banner_1626` (10), `test_no_untitled_litter` (28), `test_selflog_grep_guard`
  (392), `test_rdw_seam_1245` (49), `test_fluid_capture_1817`, `test_snprintf_fmt_1608` (48),
  `test_home_isolation` (123), `test_ase_saved_results_1705` (85): all PASS.

**Does any suite's OWN work get kept aside?** The family's suites were run once more on the
display arm, each directly (whole output kept, `logs/trace_display_<suite>.txt`) under a watch
that prints a line every time the product says the sentence (`probes/trace_family.tcl`,
`trace.sh`). Ten suites: seven say it never (`1994`, `2029`, `2099`, `2076`, `2041`, `1486`,
`1977`); three say it, five times in all, and each time over a file the suite had planted as
ANOTHER session's and that was never asked about: `test_discard_removes_autosave_1980` before
its row J5c ("a file an earlier session left ... then this window's first edit");
`test_level_file_of_another_session_1999` before its row U7 (the other, live xschem's file, at
this window's next edit); `test_file_doors_ask_1959` before M5 (a script's edit before the
timer), before M7 (an edit under the standing box) and in T2 (F8). No suite's own file was
kept aside. Row `S2291-A21` of my suite pins the plain case (an edit at the top, the way down,
two edits in the block, the way up, an edit at the top: nothing kept, nothing said).
Five more under the same watch: `test_drag_abort_backup_1716`,
`test_in_hand_given_up_when_sheet_replaced_1996`, `test_descend_untitled_preserve`,
`test_backup_recovery` say it never; `test_paste_in_hand_writes_nothing_2005` says it once,
before its row R4 ("the copy PUT DOWN is the first edit", over the earlier session's file it
planted). All fifteen suites pass under the watch but for F8's one row.

**Item J's own text of `test_file_doors_ask_1959.tcl`** (commit `4b0bd7121` of
`/home/analog/g14j`, read into `/home/analog/gbs15/R14/S/logs/J_1959.tcl`; nothing written
there) run on my build under the suite's name and place (`probes/run_j1959.tcl`): display
`OVERALL: ok (66 checks)`, `--nogui` `OVERALL: ok (16 checks)` with its two `skip:` lines
(`logs/jtext_display.txt`, `logs/jtext_--nogui.txt`).

### Registration, the lists, the quiz, the stamps

- `tests/run_regression.tcl`: `"headless/test_start_offer_not_given_up_2290"` before
  `"headless/test_no_untitled_litter"` in BOTH lists (the suite passes on `--nogui` with its
  display rows as `skip:` lines, and on the display).
- `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14s` (00:37 on 14 December):
  `terminators: 2 (want 2)`, both lists end in `test_no_untitled_litter`, `dups=0`,
  `quiz: complete=1`, `stray entries outside the lists: 0`.
- Two questions in `src/startup_quiz_bank.tcl`, before `descend-refused-autosave-off`:
  `earlier-work-question-not-given-up` (true/false) and `earlier-work-kept-aside` (four
  answers), each with a proof over the product's own procs. `test_startup_quiz` on `--nogui`:
  first run 1 FAILED (row `A9`, my question 262 characters against 240: F4); after the cut
  ALL PASS (768 checks).
- Issue files `doc/claude/issues/2290-*.md` and `2291-*.md`, each with its stamp line
  (`tree=fb0fa086e`, an ancestor of the public tree's head). `test_issue_stamp` on `--nogui`:
  ALL PASS (102 checks), run again after the last edit of the stamp lines.
  I did not edit `doc/claude/issues/NUMBERING.md` (the round's driver holds the numbers).

### The look card, each step run as typed

`/home/analog/gbs15/R14/S/S_look.md`, five steps in the user's form (`./sky130A/run.sh <bench>
--norecent ...` from the tree's root, on a scratch copy of one bench). Rehearsed off screen
with `reh/run.sh`: the card's own lines (`reh/typed.sh`) on my build, a private display with
openbox, a home of my own with a copy of the user's settings (the tip of the day on), a
watching script that only reads and presses the box's buttons. Records `reh/logs/<tag>.txt`,
pictures `reh/shots/`.

| run | screen | what was typed | seen |
|---|---|---|---|
| mk1 | 1366x768 | step 1 (`--command '... delete ; exit'`) | ended in 2 s; `tb_bandgap~.sch` beside the bench, without `x1` |
| a1 | 1366x768 | step 2 (`--tcl 'after 1 {wm iconify .} ; after 20000 {wm deiconify .}'`) | at 3, 12 and 19 s: window away, no box, no tip, the offer due; box at 20799 ms, whole on screen; Cancel: bench with `x1`, unmarked; the tip 0.13 s after the answer |
| a2 | 1366x768 | step 2, answered Yes | box at 20763 ms; Yes: no `x1`, 25 devices, `*` in the title; the tip after the answer |
| a3 | 1366x768 | step 3 (`--command '... delete'`), then step 4 | no box; the tip at 0.85 s; the status label holds the short sentence; the Command window holds the long one; folder: bench, `tb_bandgap~.sch`, `tb_bandgap_unsaved_20261214_013235.sch`; File > Open of the kept file: a second tab, 25 devices, no `x1`, unmarked |
| b1 | 1920x1080 | step 2 | box at 20748 ms, whole on screen; Cancel; the tip after |
| b3 | 1920x1080 | step 3, then step 4 | as a3; the SAME kept file (the second run finds the first copy by its bytes and makes no `_2`) |

Two things the rehearsal showed, both now in the card: **the status line is not on the screen
at either size** (the user's saved main window is 1307x1040; the label sits at y 1099), so the
card goes by the Command window's line; and the sentence is not the Command window's LAST
line (the edit's own `xschem delete` and a `window ... activated` line follow it).
The rehearsal's starts wrote their log as `Xschem.log.<n>` in my own temp folder
(`TMPDIR=/home/analog/t14/s`), not in `/tmp`.

### The copy after all runs

At 02:51 on 14 December, after the last run:

    $ git status --porcelain
     M src/save.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/xschem.h
     M src/xschem.tcl
     M tests/headless/test_fluid_rotate_body_route_0130.tcl
     M tests/headless/test_fluid_sibling_pin_backbone_short_0098.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2290-the-start-lines-question-about-an-earlier-sessions-unsaved-work-is-not-given-up.md
    ?? doc/claude/issues/2291-an-earlier-sessions-autosave-file-that-was-never-asked-about-is-kept-aside-before-the-first-edit-writes-over-it.md
    ?? doc/claude/left_1915_batch/receipts/R14-S-fix.md
    ?? tests/headless/test_start_offer_not_given_up_2290.tcl

`find . -name '*_unsaved_2*'` (outside `.git`): nothing. `find . -name '*~.sch' -o -name
'*~.sym'`: nothing. So no run of mine left a kept-aside file or an autosave file in the copy.

## Gaps I know of

- **The whole regression was not run** (not mine to run). Of the suites that spell an autosave
  file's name (172 by my grep, `/home/analog/gbs15/R14/S/fam_spelling.txt`) I ran the 27 named
  above, the eleven that name the box `Recover unsaved changes?` among them
  (`fam_recover.txt`), each on the arms it has.
- **Rows A5 to A8 were not each seen red**: they read the first kept file, and on the code
  before their group stops where that file is not there (each stop is a counted FAIL). A4
  cannot go red by this change (it fences the kept name against an autosave name).
- **Row B3 (a symbol in hand) passes on the code before too**: the symbol is in hand for less
  than the counted tries. Past the counted tries I forced a grab and a minimized window (B4,
  B7, B8, C1), not a thing in hand; the test is one line for all three.
- Of the things in hand only a symbol being placed was forced. "On another desktop" and "mapped
  late by the window manager" were not forced: they reach the code as a main window that is not
  viewable, which the minimized window is.
- **Read in the code, not forced**: no room on the disk for the copy; two xschem alive on one
  sheet; an empty autosave file; this session's own thrown-away edits (issue 1959, Open 10)
  kept aside at a later scripted edit; F7's two roads; the branch of `backup_aside_write()`
  for a system that is not Unix (compiled nowhere here).
- `doc/claude/TEST_LESSONS.md` was read in the parts my rows touch (the box stand-in, `vwait`
  holds, `skip:` lines, registration), not whole.
- The look card was rehearsed off screen on a private display with a window manager, at both
  sizes; the user's own screen and Windows X server were not used. Step 1 was run at 1366x768
  only (it shows nothing to look at for longer than its two seconds); the card's `rm -rf ~/l14s`
  lines were not run (my scratch bench is under my own folder).
- `Xschem_ctx` has three fields more: the build here was a whole one from a fresh configure
  (every object compiled against the new header).

## Findings

### F1 On the code before, the hunt's road loses the earlier session's work with no edit made (older, HIGH)

Measured (`logs/roads_before.txt`, line `R6`): the sheet's file gets another time on the disk
(a `touch`, a checkout, a save by another program), the pointer moves once over the window:
`callback()` marks the sheet changed, `set_modify(1)` writes the autosave file, and the earlier
session's `tb~.sch` holds this window's sheet. No edit was made, nothing was said, and the
offer that was still due then found nothing to ask about. After: the earlier bytes are kept
aside first and the sentence is said (`roads_after.txt`, `R6`; row `S2291-A20`). The mark
itself (a sheet called changed because its file's time moved) is as it was and is not mine.

### F2 Every start that asks nothing lost that work at its first edit (older, HIGH; the card's own subject)

`--pipe`, `--command`, a script's `xschem load` / `load_new_window`, the way down: measured lost
on the code before (roads R4, R5; rows `S2291-A1`, `A13b`, `A16`, `A18`, `A19` red there). All go
through `write_backup()`, so the one place covers them.

### F3 A consequence for the tree's own tests and tools: an edit of a fixture that has a stale, newer autosave file beside it now leaves a `<cell>_unsaved_<date>_<time>` file there (mine, to watch at the gate)

That is the fail safe doing its work, but in a test it is litter in the tree. I found two
suites that edit a fixture of the tree in place with the autosave on
(`test_fluid_rotate_body_route_0130`, `test_fluid_sibling_pin_backbone_short_0098`, neither
registered) and switched the autosave off in them before their first load; both pass twice.
After all my runs the copy holds no such file (see "The copy after all runs"). I did not run
the whole regression: **after it, `git status --porcelain` and
`find tests xschem_library -name '*_unsaved_2*'` should both show nothing new.** (A kept file
is not covered by the tree's `.gitignore`, whose `*~.sch` covers autosave files only, so
`git status` shows one.) The one stale autosave file I saw in a tree,
`tests/results/.actionlogs/nand2~.sch` in `/home/analog/g14trunk`, is planted by
`test_context_menu_log`, which switches the autosave off as `test_gesture_end_log` does: no
edit writes there, so nothing is kept there (both read; both pass here on the display and
`--logdir` arms).

### F4 My quiz question was over its length budget (mine, repaired)

`test_startup_quiz` row `A9`: `earlier-work-kept-aside.q=262` against 240. Shortened to 217;
re-run: see "Registration".

### F5 The first text of my suite stopped its group A at the first missing file (mine, repaired)

On the code before, row A4 reads the kept file and the whole group stopped there, so A9 to A20
were not reached. Group A is now one group per section, and each later section is
reached on the code before.

### F6 The tip of the day now waits as long as the question does (a consequence, LOW)

`startup_quiz::launch_show` (issue 1959, unchanged) waits with no count while
`backup_offer_launch_pending`. Before this item that ended after ten seconds at the latest; now
it lasts until the question was asked or nothing is left to ask about. A window that is never
shown gets neither (row `S2290-B8` measures the order: the question first, the tip after its
answer). Named in issue 2290, Open 3.

### F8 The base's text of `test_file_doors_ask_1959` failed once in my copy, in row T2, on the clock's tick that item J's text already cures (older, a flake; not from my change)

Under the watch run (display, 01:37 on 14 December, the machine at a load of 10 to 15):
`T2 ... -> {{1 1} box-never-seen 1 tb~.sch}`, 1 FAILED (63 passed); the same text passed 64 of
64 under `run_suites.sh` on the display and `--logdir` arms an hour before. The cause is in
the suite's text at my base: its `earlier` sets the bench FILE's time again after the load,
from a clock read anew; when a second passes between the two reads the file's time moves, the
next event in the window marks the sheet changed (the hunt's road, F1) and the offer finds
an edited sheet: no box. Item J's text (`4b0bd7121`) sets only the autosave file's time
(`file mtime $::TBB [expr {[file mtime $::TB] + $age}]`). What my change alters in that
moment: the earlier file is kept aside and said, where it was written over in silence; the
row is red either way. The cause is my reading of the two texts and of the watch's line (the
sentence was said inside T2, which scripts no edit); I did not force the tick again. J's text
on my build: 66 of 66 on the display, once.

### F7 A copy can be made and not said, on two rare roads (mine, LOW, read in the code)

When the copy is made and the write that follows it does not touch the autosave file
(`part_bytes_in_place()` answers 0, or the open in place fails), `write_backup()` returns on
its failure road before the sentence. The earlier file is then as it was, the copy stands
beside it with the same bytes, and the next edit takes that copy as the one it would make
(`backup_aside_same()`) and says the sentence then. Nothing is lost; not forced by a row.

## What the driver must decide

1. Whether the nine choices under "Decisions that are the user's" go to the user as cards, and
   which of them the standing delegation covers. The four I would put first: Cancel counts as
   an answer (1); the kept file's name and place, which a design repository's `git status`
   shows (2); a folder that takes no new file (4); the pace (6).
2. At the gate: after the whole regression, `git status --porcelain` and
   `find tests xschem_library -name '*_unsaved_2*'` (F3). A hit means a suite edits a fixture
   that has a stale autosave file beside it; the cure is in that suite, as in the two here.
3. Whether the two unregistered fluid suites should rather copy their fixture than switch the
   autosave off (I took the smaller change).
4. The look card's steps 2 and 3 type `--tcl` and `--command` on the start line to take the
   window off the screen and to edit before a question (a hand cannot be that fast). If the
   user's form must be free of them, step 2 becomes "start, minimize within a quarter second",
   which cannot be rehearsed as typed. And: with the user's saved window size the status
   line was under the screen's edge at 1366x768 and at 1920x1080, so on such a screen the one
   sentence is seen in the Command window only. Whether that is enough for "says where" is a
   question for the look.
5. F6: the tip of the day never comes for a window that is never shown. Left as it follows.

## Decisions that are the user's

Built as the narrower reading each time; the other way is named, none is built.

1. **Cancel counts as an answer.** After Cancel the first edit replaces the file with nothing
   kept, as the box says in its own words. The other way: keep the file aside after Cancel
   too (and take that sentence out of the box).
2. **The kept file's name and place**: `<cell>_unsaved_<date>_<time><ext>` beside the cell,
   where File > `Open` and a design repository's `git status` show it. The other ways: a hidden
   name, or a folder of its own.
3. **A sheet with no file yet** (an untitled sheet): an earlier session's `untitled~.sch` is
   kept aside like any other, since the question asks about such a file too (row `S2291-A13b`).
   The other way: only beside a sheet that has a file.
4. **Where no copy can be made** (a folder that takes no new file among the causes): the
   earlier file is left as it is and this edit's autosave write is refused, with one sentence
   (CHANGED by the repair pass, ruling T4; rows `S2291-A17`, `A22`, `A23`, `A26`). The other
   way, as first built for that folder: write over it and say that the work is gone.
5. **Nothing removes a kept file** (the brief's word). The other way: offer it at the next
   start, or remove it at the save that follows.
6. **The pace after the first ten seconds: one try a second** (the brief's reading of "costs
   nothing a user can notice"; measured cost above). The other ways: four a second as in the
   first ten seconds, or the window's own event of being shown.
7. **A sheet that is a level down, or replaced, at the first try, busy or free, is not asked
   about** and the offer ends (an edit there keeps the file aside). Not as before for a script
   that goes down and up again while the question waits (the second reading's row E9: before
   it was still asked at the top inside the ten seconds). The other way: go on until
   the start line's sheet is in front again.
8. **A window that is never shown never gets its tip of the day** (F6). The other way: the tip
   stops waiting after its old patience.
9. Not mine and not built: the box's own words; whether closing a tab asks (issue 2050); the
   mark of a sheet as changed when its file's time moves (F1's cause); issue 1959's Open 10
   (thrown-away edits leave their autosave file), which now end kept aside when a script
   opens that sheet again and edits it.

## Cards

Each choice of this item as a card for the user's page: what was asked, what was chosen, the
other options, how to undo. The numbers 1 to 8 are the ones of "Decisions that are the user's"
below, where the rows are named; 9 to 12 came with the passes.

1. **Cancel counts as an answer.** Asked: is a file the user answered Cancel about still "never
   asked about"? Chosen: no; the first edit replaces it with nothing kept, as the box says.
   Other: keep it aside after Cancel too and take that sentence out of the box. Undo: drop the
   last test of `backup_aside_due()` (the answered file) and the line `xschem backup answered`
   in `xschem_recover_backup`; rows `S2291-A9`, `A12` turn.
2. **The kept file's name and place.** Asked: where does the earlier work go? Chosen:
   `<cell>_unsaved_<date>_<time><ext>` beside the cell. Other: a hidden name; a folder of its
   own. Undo: the name is made in one place, `backup_keep_aside()`.
3. **A sheet with no file yet.** Asked: is an earlier `untitled~.sch` kept too? Chosen: yes, as
   the question asks about it. Other: only beside a sheet that has a file. Undo: in
   `backup_aside_due()` answer 0 where the cell's file is not there; row `A13b` turns.
4. **Where no copy can be made.** Asked: what happens to the earlier file when its copy cannot
   be made? Chosen: it is left, this edit's autosave write is refused, one sentence names the
   cause, the cure that keeps the work first, and what File > Save does. Other: write over it
   and say the work is gone. Undo: `backup_aside_refused()` and its calls in
   `write_backup()`; rows `A17`, `A17b`, `A22`, `A22c`, `A23`, `A26` turn.
5. **Nothing removes a kept file.** Asked: who removes it? Chosen: only the user. Other: offer
   it at the next start; remove it at the save that follows. Undo: nothing to undo (no code
   removes it).
6. **One try a second after the first ten seconds.** Asked: how often is a waiting question
   tried? Chosen: once a second. Other: four a second; the window's own event of being shown.
   Undo: the one `after 1000` of `backup_offer_launch_show`.
7. **A sheet a level down, or replaced, at a try is not asked about.** Asked: does the question
   wait for the start line's sheet to come back? Chosen: no, the offer ends (an edit there
   keeps the file aside). Other: go on until that sheet is in front again. Undo:
   `backup_offer_launch_left` answers what is left; rows of group B turn.
8. **A window that is never shown never gets its tip of the day.** Asked: does the tip wait as
   long as the question? Chosen: yes (unchanged code, a consequence). Other: the tip stops
   waiting after its old patience. Undo: none of mine; `startup_quiz::launch_show`.
9. **The keyboard guard of the box** (kept as built by the driver's ruling). Asked: who has the
   keyboard when the box is put up while another window of xschem asked for it? Chosen: the
   box's default button, and the keyboard goes back to that window when the box goes. Other:
   leave it to Tk, as before (in the user's form Tk gives it a tenth of a second later on
   every build). Undo: the line `catch {backup_offer_box_keyboard $w}` in
   `backup_offer_box_front`, the proc `backup_offer_box_keyboard`, and the lines of
   `::backup_offer_kbd_was` in `xschem_recover_backup`; row `S2290-B11` goes with them.
10. **A session that removes or writes over an autosave file it did not write** (NOT built; the
    two-xschem card and the save's removal are one card). Asked: may a real save remove, or a
    later edit write over, an autosave file this window did not write? Today: a save removes
    the file by its name, whoever wrote it (with the autosave off an earlier session's file
    goes at that save with nothing said: row `S2291-A15b` PINS it; after a refused write the
    sentence says it first), and of two xschem on one sheet each keeps the other's file aside
    once and never again (rows H1a, H1c of `/home/analog/gbs15/R14/Sv/probes/hunt.tcl`). Other:
    a save leaves, or keeps aside, a file this window did not write; "this window's own" by
    what the file is, not by its name. Undo: nothing built; the pin row turns when it is.
11. **A sheet read by a quiet walk holds no time of its file** (NOT built). Asked: after
    `xschem go_back 2` or `xschem load -noundoreset`, against which time is the earlier work
    compared? Today: the file's time on the disk, so a file given the time of NOW before the
    first edit loses the earlier work (`Sv/c2/t1.tcl`, rows Q). Other: a quiet walk notes the
    time as a hand's way down does. Undo: nothing built.
12. **The answered file is known by its change time too** (built on the driver's ruling).
    Asked: is a file of the same inode, size and second the file that was answered about?
    Chosen: not when its change time moved. Other: as before (such a file was written over).
    Cost: a chmod, a rename or a link of the answered file makes it kept aside once more.
    Undo: the two lines of `st_ctime` in `backup_aside_due()` and `backup_stat_cnsec()`; rows
    `S2291-A27`, `A28` turn.

## Join

- **Item J's suites are not touched**: `tests/headless/test_file_doors_ask_1959.tcl` and
  `test_rdw_window_1245.tcl` are as at the base in my copy. My rows are in my own suite. J's
  fence `test_no_untitled_litter` is untouched and stays the last entry of both lists.
  J's text of `test_file_doors_ask_1959` (`4b0bd7121`) passes on my build on both arms (66 and
  16 checks); the base's text of it, which my copy holds, has the flake of F8.
- `tests/run_regression.tcl`: one entry in each list, on the line before
  `"headless/test_no_untitled_litter"]`. Another item's entry at the same place joins as two
  lines; run `check_lists.tcl` after the join.
- `src/xschem.tcl`: `backup_offer_launch_show` is rewritten whole (comment and body), with the
  new `backup_offer_launch_left` after it; one line in `xschem_recover_backup` (after its test
  that the window and the sheet are still the ones asked about); three procs
  `autosave_aside_*` before the comment `# issue 1975:`. An item that also changes
  `backup_offer_launch_show` meets mine there.
  **Since the repair pass also**: in `autosave_failed_words` one block before its `switch` (the
  causes `keep-*`, with its own `return`) and in `autosave_failed_short` three lines at its
  head; `autosave_aside_words` and `autosave_aside_short` lost their arm for an empty
  `$aside`; **in item J's ground (issue 1959's box)**: one line in `backup_offer_box_front`
  (`catch {backup_offer_box_keyboard $w}` after `place_inside_screen`), the new proc
  `backup_offer_box_keyboard` after it, and in `xschem_recover_backup` one line before the
  box (`set ::backup_offer_kbd_was {}`) and five after `after cancel $::backup_offer_front_id`.
  If J's commit changes `backup_offer_box_front` or the lines around the box's call, the two
  meet there: keep J's lines and add mine after `place_inside_screen` and after the `after
  cancel`.
- `src/save.c`: a forward declaration beside `backup_claimed_elsewhere`; one block of new
  functions before the comment of issue 1974 ("did the last write_backup() TRY..."); in
  `write_backup()` two variables (`aside`, `norefuse`), one line after the folder tests, one
  line on the road in place, the call of `part_bytes_in_place()` and its arms, one line in the
  failure arm of the hidden file, one line before the return. **Since the repair pass**: a
  forward declaration of `backup_why_of()` and two statics (`backup_aside_wanted`,
  `backup_aside_why`) at the head of the block; `backup_aside_refused()` right after
  `backup_failed_once()`. What a merged `write_backup()` must keep now: one
  `backup_aside_due(`; two `backup_keep_aside(bak)`, the first followed by `return
  backup_aside_refused(bak, errno)` (the road in place, before anything is opened), the second
  inside the call of `part_bytes_in_place()` with its arm `norefuse = 0`; `if(!norefuse)
  return backup_aside_refused(bak, werr);` AFTER `xunlink(part)` and before the older
  `return backup_failed(...)`; `backup_aside_say(name)` (one argument now) as the last line
  before `return ok`. `backup_aside_due()` reads `xctx->time_last_modify`: a merged
  `load_schematic()`, `load_backup_as()` or save that stops setting that field would bring the
  second reading's F1 back (rows `S2291-A20b`, `A25`, `S2290-B10` go red then).
  **Since the last small pass**: `backup_stat_cnsec()` right after `backup_stat_nsec()` (the
  change time's nanoseconds, the same `#if`), and two lines more in the last test of
  `backup_aside_due()` (`st_ctime` and `backup_stat_cnsec()` against the stored
  `backup_answered_st`; no new field). The block of new functions holds, in this order:
  `backup_answer_note()`, `backup_aside_due()`, `backup_aside_write()`, `backup_aside_same()`,
  `backup_keep_aside()`, `backup_aside_say()`; a merge that drops one of them does not link.
  In `src/xschem.tcl`: the block `keep-*` of `autosave_failed_words` now makes `$cure` (one
  `if` for `keep-folder`) before its `return`; `autosave_failed_short` has one `if` for
  `keep-folder` before the one for `keep-*`; `::autosave_aside_say` is the proc
  `backup_aside_say()` calls and must come with it.
- `src/xschem.h`: three fields after `backup_said_why`, one prototype after
  `backup_disown_unheld`. `src/scheduler.c`: `answered` after `disown` in the branch `backup`.
- `src/startup_quiz_bank.tcl`: two entries before `descend-refused-autosave-off`.
- No new source file: `src/Makefile.in` is untouched. No golden file changed.
- A quiz proof or a row elsewhere that pins the old spelling of the busy test
  (`ui_state] ne {0}`) or of the call `part_bytes_in_place(part, bak`: none found by grep in
  `tests/` and the bank.

## About my own runs

- Clock: started 23:17:06 on 13 December 2026; the last run ended 02:51 on 14 December, the
  hand-back follows it (by `date`). **The guard held my starts three times, 9120 s in all by
  its own lines** (`logs/guard_first.txt`, `logs/guard.txt`): 1920 s before my first start
  (the whole regression then running), 3480 s under the hold of the landing's gate that went
  up at 00:32:05 (its third run, until 01:31), and 3720 s under the hold of its fourth run
  (01:39:37 to 02:41). Four more waits of 60 or 120 s were for the machine's load (360 s).
  During the holds I read, wrote the papers and started nothing; with the papers written
  then, my working time is under the 120 minutes.
- Every build, suite and xschem start went through `sh /home/analog/gbs15/R14/ok_to_run.sh &&
  nice -n 15 ionice -c 3 ...`, one process tree at a time, on a private Xvfb
  (`env -u DISPLAY AUDIT_DISPLAY=private`), with `TMPDIR=/home/analog/t14/s`; the suites
  through `tests/headless/run_suites.sh`, the probes through `tests/headless/gated_xschem.sh`.
  One `./configure` and one serial `make` (rc 0, binary `src/xschem` 2126624 bytes; the
  warnings in `make.log` are the older ones, none in `save.c`). No whole regression.
- The code before was run from MY copy's launcher with `XSCHEM=/home/analog/g14trunk/src/xschem`
  (that binary reads its own `xschem.tcl`); nothing was written in `/home/analog/g14trunk`.
- Four of my foreground chains ran past the harness's limit of three minutes (three of them
  because the guard held them) and were moved to the background by it; each was the only
  thing running, and I started nothing until it had ended. No `kill` of any kind, no
  `TaskStop`; no sub-agent. A watch on my first chain's log ended by its own time limit.
- Nothing of mine wrote, moved or removed a `/tmp/Xschem.log*` (every start has `--nolog` or
  `--logdir <a temp folder of the launcher>`): the newest there is `Xschem.log.3` of
  13 December 19:49:04, before my start. The rehearsal's five starts in the user's form (no
  `--nolog`) wrote `Xschem.log` and `Xschem.log.1` to `.5` in MY temp folder
  `/home/analog/t14/s`; I removed those six by their literal names at the end.
- `/tmp/xschem_emergencysave_*` folders: none removed by me.
- My probes and the suite delete nothing by a path they work out: each bench is made new in a
  folder of its own (the suite's under `test_scratch`, which the suite's own ending removes as
  a whole; the probes' under `/home/analog/gbs15/R14/S/work/`, left there).
- Left on the disk, mine: `/home/analog/gbs15/R14/S/` (probes, logs, the rehearsal's scratch
  bench, homes and pictures; 3.4 MB at 02:51). `/home/analog/t14/s` is empty.
- Not committed. No `git stash`, `reset` or `checkout`.
