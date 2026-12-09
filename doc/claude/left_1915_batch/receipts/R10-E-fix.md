# R10-E: two tabs of one xschem on one bench (issue 2040); one file under two spellings (issue 2041); the way up's short form (issue 2042)

Tree: `/home/analog/g10e`, on top of `70c93099c`, not committed. Probes, logs and pictures:
`/home/analog/gbs15/R10/E/`. Cards: `two-tabs-of-one-xschem-still-take-over-each-others-edits-where-two-sessions-no-longer-do`
-> `tabs`; `second-tab-through-a-linked-folder-quit-asks-and-yes-yes-writes-over-its-save` ->
`one-file`; `status-line-cuts-the-end-of-the-way-ups-short-form-in-a-narrow-window` -> `front`.
All three issue numbers are used.

## Procs and C functions changed or added (for the join)

THE LAST STATE, after the repair pass and the last pass (their own sections, "The repair pass
after the second reader" and "Last pass", say what each changed). `src/actions.c` (`go_back()`, `descend_schematic()`)
was NOT touched.

Added, `src/save.c`:
- `backup_same_file()` (static; issue 2041), before `backup_note_identity()`.
- `level_backup_same_bytes()` (static; issue 2040), before `backup_note_identity()`.
- `level_backup_taken()` (static; issue 2040), after `level_backup_removed_in_tcl()`.
- `door_carry_check()` (issue 2040, the repair pass), after `walk_carry_check()`.

Changed, `src/save.c`:
- `backup_note_identity()`: its two path comparisons ask `backup_same_file()`; in the loop of
  the levels above, three lines more (`if(c != xctx && c->sch_backup_tab[i] != 3) { ... }`).
- `level_backup_forget()`: one line (the new field is cleared).
- `level_backup_note()`: one line after the `sch_backup_cell_time[]` line
  (`if(xctx->backup_shared) xctx->sch_backup_tab[level] = 3;`).
- `level_backup_copy_to()`: one statement (the copy's `sch_backup_tab[]` is 3, or the
  original's 1 or 2).
- `level_backup_replaced()`: one line after the `level_backup_as_noted()` line
  (`if(xctx->sch_backup_tab[level] == 1) return 1;`).
- `level_backup_removed_here()`: the path comparison asks `backup_same_file()`; the one
  `level_backup_forget(c, i);` became three lines: `if(c == xctx) level_backup_forget(c, i);`
  / `else if(c->sch_backup_tab[i] == 3) c->sch_backup_known[i] = 0;` / `else
  c->sch_backup_tab[i] = 2;`.
- `write_backup()`: one line beside its `backup_carried = 0` line (`xctx->backup_shared = 0;`).
- `write_backup_leaving()`: one local and one line (the mark is kept over a leaving write).
- `load_backup_as_1()`: two locals (`shared`, `since`); two lines after the `stat(bak, &sb)`
  line (`since = ...`); two lines after `annot_show_backup_load(0);` (`shared = ...;` and
  `level_backup_taken(bak);`); three lines after its `time_last_modify` line (the way up of
  a level of the window's own keeps the cell file's time as the window knew it); before its
  `return 1;` the line `xctx->backup_shared = shared;` and the block `if(since) { ... }` that
  says the one sentence.
- `carry_check()`: its line for a walk reads `if(walk == 1 && ...)`, and one line under it is
  new, for a door (`walk == 2`).
- `level_backup_return()`: three locals (`tab`, `who`, `Who`) and six lines after `bak` is
  made; the words (`what`, `swhat`), one more sentence for a tab, and the five short forms
  with the pointer first (issue 2042). Nothing else in it: what is loaded, written, given up
  and returned is as it was.
- `backup_claimed_elsewhere()`: both path comparisons ask `backup_same_file()`; the clause of
  the levels above gained `&& (!c->sch_backup_tab[i] || c->sch_backup_tab[i] == 3)`. NAME AND
  ARGUMENTS AS THEY WERE (item T calls it).
- `backup_held_by_a_window()`: its three path comparisons ask `backup_same_file()`.
- `backup_disown_unheld()`: the comparison with the OTHER windows asks `backup_same_file()`.

Changed, `src/xschem.h`: two fields of `Xschem_ctx`: `sch_backup_tab[CADMAXHIER]` after
`sch_backup_held_for[]`, and `backup_shared` before `backup_carried`.

Changed, `src/scheduler.c` (the repair pass): the dispatcher's `backup foreign` arm (a fourth
word `door`) and its `get edit_marks` arm (one branch more, for a level whose kept bytes are
what the way up would show).

Changed, `src/xschem.tcl`: `newwin_foreign_refusal` (the repair pass: one word in one line);
`already_open_words` (the repair pass and the last pass: the box's last sentence, four
`append head` lines); `hierarchy_answer_stands` (the last pass: its one comparison of two
marks became four lines; a proc of Quit's road). New Tcl variable set by C:
`::way_up_shared_msg`.

Changed, `src/ase.tcl` (the last pass): `ase::with_design_current`, the choice of its
refusal's last clause (it reads the mark's first word).

Not changed: `descend_carry_check()`, `walk_carry_check()`, `level_holds_edits()`,
`hierarchy_modified()`, `ask_drop_unsaved()`, `remove_backup()`,
`remove_backup_file_if_owned()`, `drop_owned_backup()`, `level_backup_is_mine()`,
`load_schematic()`, `go_back()`, `descend_schematic()`; nothing in `src/actions.c` or
`src/xinit.c`; of Quit's and the close's road only `hierarchy_answer_stands`.
(`xctx->backup_carried`, which item T changes, is not read or written by this item.)

Other files: `src/startup_quiz_bank.tcl` (three questions in a topic of their own, `Two tabs
on one bench`; the last sentence of the explanation of `other-session-save-keeps-my-bench`,
which said that a second tab's save still gives the first tab the saved cell);
`tests/headless/test_tab_way_up_shows_own_bench_2040.tcl`,
`tests/headless/test_two_spellings_one_file_2041.tcl`,
`tests/headless/test_way_up_short_form_2042.tcl` (new); `tests/run_regression.tcl` (2042 in
both lists, 2040 and 2041 in `dcases` alone: two tabs need a display; each a line of its own
before the last entry; one note after the `dcases` list);
`tests/headless/test_discard_removes_autosave_1980.tcl` (row G2) and
`doc/claude/issues/1980-*.md` (one sentence); `tests/headless/test_level_file_of_another_session_1999.tcl` (the
four short forms it quotes; rows O7, O10, O10b, R2 and R4 say what two tabs do now; new rows
R4b-E2040 and G2c-E2040; the head comment); `doc/claude/issues/1999-*.md` (the quoted short forms, the paragraph
on two tabs, three Limits, Open 7 answered: the stamp's count follows);
`doc/claude/issues/2040-*.md`, `2041-*.md`, `2042-*.md` (new).

## Files changed (`git status --short`, not committed; after the last pass)

```
 M doc/claude/issues/1954-the-already-open-question-sees-sheets-open-above-and-is-asked-from-the-same-window.md
 M doc/claude/issues/1961-a-block-opened-beside-its-bench-asks-already-open.md
 M doc/claude/issues/1980-edits-thrown-away-are-not-offered-back.md
 M doc/claude/issues/1999-two-xschem-on-one-bench-the-way-up-and-the-close-look-at-the-file-of-the-level-above.md
 M src/ase.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_discard_removes_autosave_1980.tcl
 M tests/headless/test_level_file_of_another_session_1999.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2040-two-tabs-of-one-xschem-on-one-bench-a-tabs-way-up-shows-its-own-bench.md
?? doc/claude/issues/2041-one-bench-under-two-spellings-of-its-path-is-one-file.md
?? doc/claude/issues/2042-the-way-ups-short-form-begins-with-the-pointer-to-the-command-window.md
?? doc/claude/left_1915_batch/receipts/R10-E-fix.md
?? tests/headless/test_tab_way_up_shows_own_bench_2040.tcl
?? tests/headless/test_two_spellings_one_file_2041.tcl
?? tests/headless/test_way_up_short_form_2042.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as given.) Nothing was
written in another tree; `/home/analog/gopw/src/xschem` was run, not changed. No simulation
was started.

**The sections from "What is built" to "Decisions that are the user's" describe the FIRST CUT.
The last part, "The repair pass after the second reader", is the last state: it cures the
first cut's F1 (the second question at Quit), a hole the first cut made in one line of edits
(the reader's F1), the door that was not refused (the reader's F4), and adds one sentence
(the reader's F2); the cards are at its end.**

## What is built

**"Today", measured first** on the unrepaired build (`/home/analog/gopw/src/xschem`, the same
commit) on a display, through this copy's launcher (`/home/analog/gbs15/R10/E/p1.tcl`, log
`p1_before.log`, the rows in `today.md`). All three cards are as written:
- two tabs, one spelling: after the second tab's edit the first tab's way up shows the second
  tab's sheet as its own (V1 back, R1 gone, marked), nothing said; after the second tab's
  save the first tab counts nothing, Quit asks nothing, the way up shows the saved cell;
  after the second tab's close answered `OK` its file stays and the first tab's way up shows
  the sheet that was thrown away; with both tabs a level down each comes back to the sheet
  that was written last.
- the linked folder: `xschem backup mine` reads 0 in the second tab; after its save the first
  tab counts its bench, Quit asks, and the way up says `... is gone, and this xschem did not
  remove it: most likely another xschem session ...`; after its edit the way up blames
  `another xschem session that is editing this cell`.
- the short form: 729 px in the label's font, the pointer ends at 729 px, the label is 677 px
  wide (the card's two figures, on a 1920x1080 screen).

**Issue 2040 (the card `tabs`).** What the record of a level above gained is ONE field,
`sch_backup_tab[]`, which says what another tab or window of THIS process did to the level's
autosave file since this tab went down: 1 wrote a sheet of its own into it
(`backup_note_identity()`, which until now renewed the note so that the file stayed "this
session's" whichever tab wrote it), 2 removed it (`level_backup_removed_here()`, which until
now threw the note and the bytes away). Issue 1999's record (device, inode, size, time, the
bytes) is as it was: no second identity. `level_backup_replaced()` answers 1 for a file
marked 1, the existing answer 2 covers a file marked 2 (the bytes are still there), and
`level_backup_return()` does exactly what it did for another session's file, in words about
a tab. `go_back()` is not touched.

A tab that a door opened beside the bench must stay as it was (the value 3, "one line of
edits"): see "Decisions that are the user's", point 2, for why it had to be built.

**Issue 2041 (the card `one-file`).** `backup_same_file()` asks the file itself, at the three
places issue 1999 named and at the two beside them that compare the same two paths
(`backup_held_by_a_window()`: the offer of an earlier session's file was made in the second
tab for the file the first tab holds, measured, row L4; `backup_disown_unheld()`, which
stands behind the same offer).

**Issue 2042 (the card `front`).** The five short forms of `level_backup_return()` begin with
`See the Command window:`. The smaller of the card's two ways: the words are the same, in
another order, and it holds for every cell name.

## What a designer notices (measured on the changed build, display arm; `p1_after.log`, `p2_after.log`, the suites)

- Two tabs, the second opened on the bench and edited there: the first tab's Ctrl-e shows ITS
  bench (V1 gone, R1 there, `*`), the file the second tab wrote is byte for byte the same, the
  Command window has the sentence about the other tab, the status line `See the Command
  window: 'tb.sch' shows this tab's own edits; its autosave file is another tab's.` The next
  way down is refused in the words about the other tab. Both cures of the sentence, followed
  (rows T4, T5): they do what it says.
- The second tab saved the bench: the first tab, in its block, counts its bench and Quit asks
  about it; Ctrl-e shows its own bench and says that another tab removed the file; File >
  `Save` there asks `Has been changed since opening. Save anyway?`, also after one more way
  down and up (rows S1 to S4, S3b). Quit's `Yes` for that bench from inside the block: the
  save asks first; `No` there stops the Quit with nothing closed, `Yes` writes the first
  tab's sheet (rows SQ1, SQ2).
- The second tab closed with its edit thrown away: its file goes with it; the first tab's
  Ctrl-e shows its own bench (row C1). Before: the sheet that had been thrown away.
- Both tabs a level down: each comes back to its own bench (row B1).
- A door's new tab (the block opened beside the bench): as before in every measured respect
  (rows D1, D2, Q1; `p1` rows A4), and its own edit of the bench is kept (row D3).
- The linked folder: every answer is the one a single spelling gives (rows L1, L2), the
  sentences speak of a tab (L1, L3, L5), the offer `Recover unsaved changes?` is not made in
  the second tab (L4; before: `xschem backup mine` read 0 there).
- The short form: the pointer ends at 194 px of the label's font, the words up to `own
  edits;` at 468 px (`tb.sch`) and 652 px (`a_bench_with_a_long_name.sch`), the whole at 726 px; the
  label is 677 px wide in the suite's window on a 1920x1080 and on a 1366x768 screen
  (`logs/direct_2042_*.log`). Before: the whole 729 px, with the pointer at its end.

**Neighbouring states tried** (`p2.tcl`, `p2_after.log`, `p2_before.log` for the same on the
unrepaired build):
- File > Quit Xschem with tab 1 below the bench (V1 deleted) and tab 2 showing it (R1
  deleted). `Yes`, `Yes`: before, the cell held tab 2's sheet and tab 1's edit was gone with
  nothing said (its `Yes` had saved tab 2's sheet); now a third question comes (`Save
  anyway?`), and `Yes` there keeps tab 1's. `Yes` for tab 1 and `No` for tab 2: before, the
  cell held TAB 2's sheet (the one answered `No`); now tab 1's. `No`, `No`: the cell as it
  was, no file left, both builds. `No` for tab 1 and `Yes` for tab 2: now tab 1's bench is
  asked about a SECOND time after tab 2's save (finding F1).
- The autosave switched off inside the block; a third tab that edits the bench too; tab 1
  two levels down: tab 1 comes back to its own bench each time, the file as the other tab
  wrote it.
- `u` and `U` on the bench that came back from the bytes: nothing changes (the list is
  empty: issue 1999's Limit, the same as beside another session).
- An edit in tab 1 after it came up: written over tab 2's file (the sentence says so); tab 2
  still shows its own sheet and goes down with it.
- Ctrl-w's road from inside tab 1's block after tab 2 saved: asked about the bench; `No`:
  the cell stays as tab 2 saved it.
- The walk's question (`xschem backup foreign`) from tab 1's bench beside tab 2's file:
  answers nothing, as before (a walk is refused only beside another session's file).
- A second tab that opened the bench and pressed Save with NO edit: the autosave file stays
  (that save does nothing), tab 1 reads its own file, nothing said: both builds.
- The second tab edited the bench and saved it under ANOTHER NAME (`xschem saveas`): the old
  place's autosave file goes, the cell is as it was, tab 1 counts its bench and comes back
  to its own, with the sentence of the file that is gone (`p3.tcl`, rows SA, `p3_after.log`).
- A door's new tab that goes up to the bench with nothing else done: it reads the file, and
  nothing is said (`p3.tcl`, rows DR).
- Not tried: a second ASE-L session window, a campaign or a run under way (not on this path);
  `descend_symbol()`; something in hand at the way up (the way up's read is issue 1999's,
  only its words changed); a read-only sheet or library.

## Suites and how each row was seen red

New: `test_tab_way_up_shows_own_bench_2040` (display arm: 19 checks; without a display it
skips itself), `test_two_spellings_one_file_2041` (display arm: 7 checks; skips itself
without one), `test_way_up_short_form_2042` (6 checks on a display, 4 without).

Seen red on the unrepaired build (`X=/home/analog/gopw/src/xschem`, this copy's suite files
and launcher; `red.txt`, `logs/red_*.log`):
- 2040, display, with the suite's last text (`sqred.txt`): red T1 to T5, S1 to S4, S3b, SQ1,
  SQ2, C1, B1, D3 (15). Green there by design: D1, D2, Q1, Q2 (the "as before" rows; in the
  first red run, `red.txt`, Q1 was red for an expectation of mine that read the sheet after
  the next way down, corrected before the first green run).
- 2041, display: red L1, L2, L3, L3b, L4, L5 (6). Green by design: L6 (a path that ends in a
  link: another file, before and after).
- 2042: red P1 to P6 on a display, P1 to P4 without.
Row S3b (the save's question after one more way down and up) was added when the rehearsal
found the road: red on this item's own binary before the three lines of `load_backup_as_1()`
(`logs/s3b_red.log`: nothing asked, the other tab's cell written over), green after
(`logs/s3b_green.log`); on the unrepaired build the rows before it are red already.
The value 3 ("one line of edits") was never built without: rows D1 and D2 were not seen red
on a build of mine; they are green on the unrepaired build and on the last one, and say what
must not change.

The 1999 suite: its four quoted short forms follow issue 2042; rows O7, O10, O10b and R2 say
what two tabs do now (each was "as before" and is red with its old words on the new build:
not run that way); R4 is turned round and R4b-E2040 added (point 3 above).

## Runs (one suite at a time through `tests/headless/run_suites.sh`, niced; a private Xvfb for the display arm; the load was read before each start)

The 2040 suite with its last two rows (SQ1, SQ2: suite text only), on the LAST binary
(`sq.txt`): display: PASS (19 checks); display with --logdir: PASS (19 checks); no display:
skips itself.

This item's suites and the 1999 suite on the LAST binary, before those two rows (`own3.txt`):
- `test_tab_way_up_shows_own_bench_2040`: display: PASS (17 checks); no display: skips itself
- `test_two_spellings_one_file_2041`: display: PASS (7 checks); no display: skips itself
- `test_way_up_short_form_2042`: display: PASS (6 checks); no display: PASS (4 checks)
- `test_level_file_of_another_session_1999`: display: PASS (89 checks); no display: PASS (58 checks)

Three fences that read the text of the changed files, on the LAST binary (`fence3.txt`):
- `test_startup_quiz`: no display: PASS (504 checks)
- `test_snprintf_fmt_1608`: no display: PASS (48 checks)
- `test_issue_stamp`: no display: PASS (102 checks)

The same and four of the family on the display arm, one build earlier (`own2.txt`; the last
build changed the words of one sentence):
- `test_tab_way_up_shows_own_bench_2040`: display: PASS (17 checks); no display: skips itself
- `test_two_spellings_one_file_2041`: display: PASS (7 checks); no display: skips itself
- `test_way_up_short_form_2042`: display: PASS (6 checks); no display: PASS (4 checks)
- `test_level_file_of_another_session_1999`: display: PASS (88 checks); no display: PASS (57 checks)
- `test_quit_asks_first_1978`: display: PASS (38 checks)
- `test_way_down_refused_stays_1982`: display: PASS (48 checks)
- `test_discard_removes_autosave_1980`: display: PASS (41 checks)
- `test_autosave_sentence_names_the_cause_1992`: display: PASS (32 checks)

The family of the brief, that build (`fam2.txt`):
- `test_autosave_sentence_names_the_cause_1992`: display: PASS (32 checks); no display: PASS (25
  checks)
- `test_save_as_removes_old_autosave_1991`: display: PASS (13 checks); no display: PASS (12 checks)
- `test_discard_removes_autosave_1980`: display: PASS (41 checks); no display: PASS (17 checks)
- `test_quit_asks_first_1978`: display: PASS (38 checks); no display: PASS (23 checks)
- `test_way_down_refused_stays_1982`: display: PASS (48 checks); no display: PASS (41 checks)
- `test_more_sentences_in_status_line_1988`: display: PASS; no display: PASS
- `test_go_back_readonly_1905`: display: PASS (9 checks); no display: PASS (9 checks)
- `test_backup_file`: display: PASS; no display: PASS

Fences, that build (`fence2.txt`):
- `test_startup_quiz`: no display: PASS (504 checks)
- `test_snprintf_fmt_1608`: no display: PASS (48 checks)
- `test_issue_stamp`: no display: PASS (102 checks)
- `test_home_isolation`: no display: PASS (123 checks)
- `test_no_untitled_litter`: display: PASS (21 checks); no display: PASS (21 checks)

The fences, all of them on both arms, two builds earlier (`fence.txt`; the builds after it
changed `level_backup_copy_to()`, three lines of `load_backup_as_1()` and the words of one
sentence; `test_startup_quiz` without a display was red there for a proof of this item's own
question that quoted a C string broken over two lines: corrected, green in `again.txt` and
`fence2.txt`):
- `test_startup_quiz`: display: PASS (589 checks); no display: FAIL (1 red, 503 passed)
- `test_issue_stamp`: display: PASS (102 checks); no display: PASS (102 checks)
- `test_home_isolation`: display: PASS (123 checks); no display: PASS (123 checks)
- `test_ase_saved_results_1705`: display: PASS (92 checks); no display: PASS (79 checks)
- `test_registered_banner_1626`: display: PASS (10 checks); no display: PASS (10 checks)
- `test_snprintf_fmt_1608`: no display: PASS (48 checks)
- `test_ase_simchoice_1395`: display: PASS (31 checks); no display: PASS (31 checks)
- `test_fluid_capture_1817`: display: PASS; no display: PASS
- `test_no_untitled_litter`: display: PASS (21 checks); no display: PASS (21 checks)

Once more after a repair of a row (G2 of the 1980 suite) and of that proof (`again.txt`), two
builds earlier:
- `test_discard_removes_autosave_1980`: display: PASS (41 checks); no display: PASS (17 checks)
- `test_startup_quiz`: no display: PASS (504 checks)
- `test_level_file_of_another_session_1999`: display: PASS (88 checks); no display: PASS (57 checks)

With the action log on (`logdir.txt`), two builds earlier:
- `test_tab_way_up_shows_own_bench_2040`: display with --logdir: PASS (16 checks)
- `test_two_spellings_one_file_2041`: display with --logdir: PASS (7 checks)
- `test_way_up_short_form_2042`: display with --logdir: PASS (6 checks)
- `test_level_file_of_another_session_1999`: display with --logdir: PASS (88 checks)

The family, first run, two builds earlier (`fam.txt`; `test_discard_removes_autosave_1980` on a
display red for its row G2, which read the old answer: see "Decisions that are the user's",
point 3):
- `test_autosave_sentence_names_the_cause_1992`: display: PASS (32 checks); no display: PASS (25
  checks)
- `test_save_as_removes_old_autosave_1991`: display: PASS (13 checks); no display: PASS (12 checks)
- `test_discard_removes_autosave_1980`: display: FAIL (1 red, 40 passed); no display: PASS (17
  checks)
- `test_quit_asks_first_1978`: display: PASS (38 checks); no display: PASS (23 checks)
- `test_way_down_refused_stays_1982`: display: PASS (48 checks); no display: PASS (41 checks)
- `test_more_sentences_in_status_line_1988`: display: PASS; no display: PASS
- `test_go_back_readonly_1905`: display: PASS (9 checks); no display: PASS (9 checks)
- `test_backup_file`: display: PASS; no display: PASS

Waited on the load (above 14) before a start, in all: 300 s in these lists and 60 s more
before the third probe. The full regression was not run (the driver's).

Row G2c-E2040 of the 1999 suite, added last, on the unrepaired build without a display
(`red2.txt`): red there (with U2, L1, G2 and G4, whose short forms are issue 2042's, and G2d,
which reads the cell that the unasked save had written).

## In the user's form

Their start line (`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`)
on a scratch copy of the workarea inside a throwaway HOME that holds a copy of their settings
(the Tip of the day on, closed with its `Close`), keys and clicks generated, at 1920x1080 and
1366x768 (`/home/analog/gbs15/R10/E/reh/`: `sc/t1.tcl`, `logs/t1_1920.txt`, `logs/t1_1366.txt`,
`logs/t1s2_1366.txt`, `logs/t1s2_1920.txt`, `logs/t2_1366.txt`; the scaffold is the ninth
round's, item E):
- V4 deleted on `tb_bandgap` in tab 1 (a click and the Delete key), Ctrl-x into `x1`; the
  bench opened in a second tab (by the command a door runs, `xschem new_schematic create`; a
  typed command gets no `Already open` box), V3 deleted there (a click and the Delete key).
  Back in tab 1 (`xschem new_schematic switch .drw`, not a click on the tab): it counts its
  bench. Ctrl-e: no box, the keyboard on `.drw` before and after; tab 1 shows V4 gone and V3
  there, with its `*`; the file is as tab 2 left it (md5); the status line holds `See the
  Command window: 'tb_bandgap.sch' shows this tab's own edits; its autosave file is another
  tab's.`, whole (740 of 874 px; the label itself is below the screen's edge at the user's
  saved window size, by 10 px at 1920x1080 and by 322 at 1366x768: the card the user left);
  the Command window holds the sentence. Ctrl-x again: `Not going down: save in the other tab
  and Reload here, or close it and Save here.`; the file as tab 2 left it. The same at both
  screen sizes.
- The same with File > `Save` pressed in tab 2 (the menu entry): no autosave file beside the
  cell; tab 1 counts its bench; Ctrl-e: its own bench, `... its autosave file is gone.` (682
  of 874 px) and the sentence about the other tab's removal; Ctrl-x again goes down (the
  tab's autosave file is written anew); Ctrl-e again, then File > `Save` in tab 1:
  the box `Ask Save` comes up (`Schematic file: <path> Has been changed since opening. Save
  anyway?`, with `Yes` and `No`; 460x181 at +692+142 on the 1366x768 screen, in view); `No`:
  the tab keeps its edit, its `*` and its autosave file, and the cell stays as tab 2 saved
  it. On this item's own build before the three lines of `load_backup_as_1()` no box came
  there and the cell was written (`logs/t1s_1366.txt`, STEP 7): finding F3.
- ONE LINE OF EDITS, on their bench (`sc/t2.tcl`, `logs/t2_1366.txt`, 1366x768): V4 deleted
  in tab 1; `x1` opened in a new tab by the door's command (`open_sub_schematic`; the bench's
  autosave file is byte for byte the same after the new tab took and wrote it); V3 deleted
  in tab 1; the block's tab goes up: it shows the bench as tab 1 has it (V4 and V3 gone,
  `*`), nothing said. The block's tab down again, File > `Save` in tab 1 (nothing asked): the
  block's tab counts nothing, and its way up shows the saved cell, no mark, nothing said. As
  before this item.
- No autosave file was left in the tree by any start (the launcher's own check), and the
  tree's `git status` is this item's files alone.
Not driven in the user's form: the linked folder, Quit (the suites' rows L and SQ drive them
on the fixture), a click on a tab (`xschem new_schematic switch` was used), the menu entry of
the door (its command was called).

## Gaps I know of

- Two tabs that both SHOW the bench (neither below it) still write one autosave file in turn;
  nothing was changed there (the card is about the way up).
- A walk of the product from a second tab is not refused beside another tab's file (issue
  2040, Limits and Open 4). The tab below keeps its bytes and is told at its way up.
- A level that shared its line of edits with a door's tab stays "shared" after that tab is
  closed: a third tab that then opens the cell from the disk and edits it is read by the
  first tab's way up as before this item (issue 2040, Limits). Read in the code, not driven.
- `xctx->backup_shared` is taken off by ANY `write_backup()` call that is not a leaving write
  (every `set_modify(1)`): a tab whose mark was taken off without a real edit is treated as
  holding a bench of its own (the safe side: its bytes are kept and it is told).
- The box `Already open` through a linked folder is not put up (it compares paths; the doors
  into a second tab are item T's).
- Separate WINDOWS (the tabbed interface off) were driven for the two main roads only (`p4.tcl`,
  `p4_after.log`: the other window wrote the file; the other window saved): the same
  answers, and the sentences say `tab` there too (issue 2040, Limits).
- `drop_owned_backup()` (a sheet cleared in a tab) removes the autosave file that tab wrote
  last without asking who relies on it (older; read, not driven). A tab below with a bench
  of its own now keeps its bytes there too; a tab that shares its line of edits (3) loses
  the note, as before (issue 2040, Limits).
- The sentences `is shown as saved` (the temporary folder takes no file; no bytes kept) were
  driven in a window's words (rows P4 of the 2042 suite, L of the 1999 suite), not in a
  tab's: the same lines with another word.
- In the user's form: see "In the user's form" below for what was driven.

## Findings

### F1 LOW (new, follows from the card; Quit's road is item J's; CURED in the repair pass, ruling R2, row QN1): a second question at Quit after `No`

One xschem, tab 1 below the bench with an edit of its own, tab 2 showing the bench with
another. File > `Quit Xschem`: `No` for tab 1's bench, `Yes` for tab 2's. Tab 2's save
removes the autosave file; tab 1's bench is still held (its bytes), so the look again of
issue 1998 asks about tab 1's bench a second time; `No` again drops it, `Yes` goes on to
`Save anyway?`. Before, tab 2's save voided tab 1's bench and nothing more was asked. Issue
1999's Limits have the same for two sessions. See it: `p2.tcl`, row `N1-quit` with the
answers `no yes yes yes` (`p2_after.log` against `p2_before.log`). Not cured: the answers
are kept by Quit's Tcl road, the engine does not know them.

### F2 LOW (older, measured beside the item; gone with this item): Quit's `Yes` saved the other tab's sheet

On the unrepaired build, the same Quit answered `Yes` for tab 1's bench and `No` for tab 2's
left TAB 2's sheet in the cell (tab 1's walk up read the shared file): the sheet answered
`No` was saved and the one answered `Yes` was not (`p2_before.log`, row `N1-quit`, answers
`yes no no no`). With this item the cell holds tab 1's sheet. Named here because item J's
rows of Quit with two tabs may expect the old cell.

### F3 MEDIUM (older, issue 1999's own; cured here): the save's question was lost by one more way down and up

After a way up that showed the window's own bench because another xschem (or, since this
item, another tab) had saved the cell, the sentence says that File > Save asks first. It did,
right away. After one more way down and up from that bench it asked nothing, and the save
wrote the window's bench over the cell the other one had saved: the way up that reads the
window's own autosave file (`load_backup_as_1()`) took the cell file's time of that moment.
Found in the user's form (`reh/logs/t1s_1366.txt`, STEP 7: `File > Save in tab 1: (no box
came up)` and the cell written). Cured by three lines there ("Decisions that are the
user's", point 7); rows S3b (two tabs) and G2c-E2040 of the 1999 suite (a real second xschem).

## What the driver must decide

1. The two cards at Quit ("Decisions that are the user's", point 1): with `tabs` built, the
   first tab IS asked about its bench from inside its block after the second tab's save, with
   one spelling and with two; the card of issue 2041 read "nothing is asked there". Keep
   (built), or have a tab's save settle the bench for every tab again (then issue 2040 holds
   only for a second tab's EDIT, not for its save).
2. The value 3, "one line of edits in two tabs is as before" (point 2): it is more than the
   card asked for, and without it the door's new tab made Quit ask about an older copy of a
   bench that was saved.
3. `backup_claimed_elsewhere()` (item T calls it; name and arguments kept): it now answers 0
   for a tab BELOW the bench whose record says that the file holds another tab's sheet, or
   that another tab removed it, also when that tab still names the path as the one it wrote
   last; and it tells two spellings as one file. Where item T reads it to decide whether
   "another tab still holds the bench", a tab that holds its OWN bench in its bytes no longer
   counts as holding the FILE.
4. For item T's Ctrl-w in a block's tab: `xctx->sch_backup_tab[i] == 3` for a level above,
   and `xctx->backup_shared` for the sheet shown, say exactly "this tab holds nothing of its
   own here; it is another tab's line of edits". Offered, not used by this item's Tcl.
5. F1 (item J's road): the second question at Quit after `No`.
6. For the join: `write_backup()` (one line beside `backup_carried = 0`),
   `write_backup_leaving()` (two lines) and `load_backup_as_1()` (four lines) are touched
   here; item T changes when `backup_carried` goes, in the same places. The two marks are
   independent: keep both lines.
7. The quiz: three questions in a new topic `Two tabs on one bench`; one explanation of the
   topic `Two xschem on one bench` corrected (its last sentence said the opposite of issue
   2040).
8. The way up keeps the cell file's time as the window knew it ("Decisions that are the
   user's", point 7): it reaches one xschem with one tab when the cell's file was changed on
   the disk while the window was in a block (File > Save then asks). It was needed for the
   sentence's own promise to hold after one more way down and up; without it the save wrote
   over the other tab's (or the other session's) saved cell with nothing asked.
## Decisions that are the user's

1. THE TWO CARDS MEET AT QUIT. The card of issue 2041 reads "so that nothing is asked there,
   as with one spelling". That held while a second tab's save threw the first tab's edit of
   the bench away. Issue 2040 keeps that edit, so from inside its block the first tab is now
   asked about its bench at Quit, with one spelling and with two alike, and `Yes` followed by
   `Yes` at `Has been changed since opening. Save anyway?` writes the first tab's bench over
   what the second tab saved (what two sessions do since issue 1999). Built: the two
   spellings do the SAME (row L2); what they do is "asked". The alternative: nothing is
   asked, and the first tab's edit of the bench goes with the tab at Quit although its way
   up would still show it.
2. ONE LINE OF EDITS IN TWO TABS IS LEFT AS IT WAS (the value 3 of `sch_backup_tab[]`;
   `level_backup_taken()`, `xctx->backup_shared`). The card names a second tab that OPENS the
   bench. The doors that open a block in a new tab (File > `Open selected schematic in new
   window`, the Descend form's `New tab`) give the new tab the bench above its block with the
   first tab's unsaved edits: a copy, not an edit of its own. With "every tab keeps what it
   left" applied to that copy, the ordinary road bench edited -> block opened in a new tab ->
   bench edited again and SAVED in the first tab -> File > Quit Xschem asked `Schematic
   "tb.sch" has unsaved changes` for the block's tab, and `Yes`, `Yes` wrote the OLDER copy
   of the bench over the saved cell (read in the code, never built that way; rows D1 and D2
   fence it). So a tab whose bench was taken from another tab's file, with no edit of its
   own, and the tab it was taken from, are as before; a door's tab that makes an edit of its
   own on the bench is treated as the card says (row D3). The alternative: every tab keeps
   what it left, a door's tab too.
3. A tab that is closed with its edit thrown away (or saves under another name) now removes
   its own autosave file also while another tab is below that bench, when the file holds the
   closing tab's own sheet (`backup_claimed_elsewhere()`: a tab whose record says "another
   tab's sheet" does not rely on the file). Before, the file stayed and was offered at the
   next open of the bench. Row R4 of the 1999 suite was a fence of the old answer; it is
   turned round, and row R4b-E2040 keeps the fence where the tab below does rely on the file.
   Row G2 of `tests/headless/test_discard_removes_autosave_1980.tcl` (File > Open answered
   `No` in the second tab) read "the file stays for the first tab": it went red with this
   item and now reads the new answer and that the first tab still counts and shows its own
   bench; issue 1980's file has the sentence.
4. The short form: the pointer first (built), not shorter words (the card offered both).
5. The words for a tab: `this tab`, `another tab or window of this xschem`, and on the status
   line `its autosave file is another tab's`.
6. The sibling at the offer (`backup_held_by_a_window()`, `backup_disown_unheld()`): built
   with issue 2041, two places more than the three the card sized.
7. ONE XSCHEM ALONE, ONE CORNER CHANGED: the way up of a level this window left with an edit of
   its own now keeps the cell file's time as the window knew it at the way down
   (`load_backup_as_1()`), where it took the time of that moment. So when the cell's FILE was
   changed on the disk by something else while the window was in a block, OR BEFORE THE WAY
   DOWN (after the window read it), File > Save after the way up asks `Has been changed since
   opening. Save anyway?`; it used to write over the changed cell with nothing asked (for a
   change before the way down, a save pressed WITHOUT that way down asked already: the way
   down and up used to lose the question). Found in the user's form: after a way up that showed the
   tab's own bench, the sentence promises that File > Save asks first; one more way down and
   up lost the question, and the save wrote the tab's bench over what the other tab had
   saved (row S3b, red before the line; the same road with two xschem sessions is cured by
   the same line: row G2c-E2040 of the 1999 suite). Not changed where the cell was not
   touched.

# The repair pass after the second reader (rulings `/home/analog/gbs15/R10/rulings10_E.md`)

The sections above describe the first cut; where they differ, this part is the last state (the
issue file of 2040 is rewritten to it). The reader's report: `/home/analog/gbs15/driver/verify10_E.md`.
Logs of this part: `/home/analog/gbs15/R10/E/` (`p2*.txt`, `logs/p2*`, `logs/r2*`, `ev/` for the
reader's own probes run again on the last build, `reh/logs/card_*.txt` for the cards' steps).

## What changed in this pass, by function

`src/save.c`
- `level_backup_removed_here()` (R1): a level marked 3 is no longer forgotten at a removal by
  another tab: `else if(c->sch_backup_tab[i] == 3) c->sch_backup_known[i] = 0;` (the note alone
  is void; the mark 3 and the kept bytes stay). The line for the window's own removal
  (`if(c == xctx) level_backup_forget(c, i);`) and the line `else c->sch_backup_tab[i] = 2;` are
  as they were.
- `load_backup_as_1()` (R4): one local (`since`), two lines after the `stat(bak, &sb)` line
  (is this the way up of a level marked 3 whose file no longer holds the bytes this tab
  left), and a block of twelve lines before its `return 1;` that says the one sentence
  (`statusmsg_hold()`, the Tcl variable `::way_up_shared_msg`, `ciw_echo`).
- `carry_check()` (R3): its one line for a walk reads `if(walk == 1 && ...) return 1;`, and a
  second line under it is for a door: `if(walk == 2 && !(on && exists && !mine && (!held ||
  file_writable(bak)))) return 1;`. Nothing else in it changed: the sentences, `held`, `door`,
  the write of the way down.
- new `door_carry_check()` (R3), after `walk_carry_check()`: `carry_check(verb, 2)`.

`src/scheduler.c`
- the dispatcher's `backup foreign` arm (R3): with a fourth word `door` it asks
  `door_carry_check()`; without it, `walk_carry_check()` as before.
- the dispatcher's `get edit_marks` arm (R2): one branch before the branch of a level above:
  for a level whose kept bytes are there and whose mark in `sch_backup_tab[]` is 1 or 2, the
  mark is `kept <window number> <sum of the kept bytes>` and no longer of the file.

`src/xschem.tcl`
- `newwin_foreign_refusal` (R3): its one `xschem backup foreign {Open in new window}` gained
  the word `door`.
- `already_open_words` (a finding of this pass, below): the second sentence of the box
  `Already open`, three `append head` lines became four (and two lines of comment).

Suites: `tests/headless/test_tab_way_up_shows_own_bench_2040.tcl` (rows T3b, D4 to D7, QN1 to
QN3 new; D2 and Q1 read the new sentence's variable too). `src/startup_quiz_bank.tcl`: one
question more, `door-tab-one-line-of-edits` (the one sentence of R4; the topic `Two tabs on
one bench` holds four). Papers: issue 2040 (R6), issue 2042 (the new short form), issues
1954 and 1961 (the quoted sentence of the box), this receipt.

## The rulings, one by one

- **R1, built.** One line: a level of one line of edits stays one through a save's removal.
  Rows D4 (the first tab saves and edits again; the block's tab's Ctrl-e, then the first
  tab's own next way down and up), D5 (Ctrl-w `Yes` in the block's tab: no alert, the tab
  closes, the cell holds what the first tab's sheet shows), D6 (the other way round; then the
  block's tab's own next way down and up). Rows D1, D2, D3, Q1 and R4b-E2040 of the 1999
  suite hold. The reader's own probes on the last build (`ev/ev3_pass2.log` U1,
  `ev/ev5_pass2.log` X1, `ev/ev8_pass2.log` Z1): the block's tab shows the bench as the first
  tab has it, `way_up_file` is empty, Ctrl-w `Yes` closes the tab with one question and the
  cell as the first tab's sheet shows it.
- **R2, built in the engine, not in Quit's road.** Quit's Tcl is untouched. What tells Quit's
  look again that a sheet above changed (`xschem get edit_marks`) is, for a level whose file
  another tab of this xschem wrote or removed and whose bytes this tab keeps, taken from
  those bytes: the other tab's `Yes` removes the file, the mark stays, and the `No` stands.
  Rows QN1 (`No`, `Yes`: two questions, xschem ends, the cell holds tab 2's bench), QN2
  (`Yes`, `No`), QN3 (`Yes`, `Yes`, `Yes`): the `yes-...` roads as before the pass. The
  reader's table on the last build: `ev/ev1_pass2.log`, scenarios `C-one-quit-both-unsaved-*`
  (`no-yes-no-no` and `no-yes-yes-yes` both end after two boxes with tab 2's bench).
  Not reached: when tab 2 made its edit with the autosave OFF (it wrote no file, tab 1's
  level is still marked 0 when the save removes the file), the `No` is asked again, as in
  the first cut.
- **R3, built.** The door asks the way down's guard with a mode of its own. Row T3b (the
  reader's `ev6.tcl` Y1; `ev/ev6_pass2.log`): no tab is made, the tab is on its bench, the
  other tab's file is byte for byte the same, the sentence is the way down's about the other
  tab. The Descend form's `New tab` and `New window` (`hi_descend_newwin`) ask the same proc:
  read, not driven. Kept out on purpose: a file that cannot be written (the corner of item
  T's card `second-tab-two-corners-…`: there the door is as before the pass).
- **R4, built** (what the note already knew gave it: the kept bytes against the file). Rows
  D7 (the reader's `ev2.tcl` D6 road: the thrown-away edit comes back, and it is said), D2,
  D4, D6 (said), Q1 (a tab that wrote the same sheet again: nothing said).
- **R5, measured: as before; nothing built; defect card E7.** The reader's logs of both
  builds agree (`/home/analog/gbs15/R10/Ev/ev1_before.txt` and `ev1_after.txt`, scenario
  `B-two-quit-after-tab2-saved-yes-no-no`: after `Save anyway?` `No` the tab is on its bench
  with its edit, `mod=1`, and `beside:` is empty on Before and on After). It is issue 1999's
  way up from the kept bytes, which writes nothing ("they are in no file now"); the same for
  two xschem sessions (row J4 of the 1999 suite's road). In the user's form:
  `reh/logs/card_E1.txt`, STEP 5.
- **A finding of this pass, cured (not in the rulings): the box `Already open` said what issue
  2040 made untrue.** Met at the first step of the cards' rehearsal. The box read `... When
  one of them goes down into a block and comes back up, it shows the edits the other one made
  last, and its own can be gone, with nothing said.` Since issue 2040 a tab that comes back
  up shows its own bench, or says that the bench comes back with another tab's edits; its
  own is never gone unsaid. The box now reads `Two tabs or windows on one sheet do not keep
  their unsaved edits apart: only one of them can keep the sheet. When one of them goes down
  into a block and comes back up after the other one edited the sheet, the Command window
  says whose edits it then shows.` The rest of the box (its head, `To be safe, edit this
  sheet in one of them only.`, `OK opens it all the same. Cancel opens nothing.`) is as it
  was. Measured at 1366x768 under openbox in the user's form: 367x422 at +522+346, `OK`
  pressed by its button (before: 366x442 at +522+326); `reh/logs/card_E2a.txt`. The quotes in
  issues 1954 and 1961 follow. No suite pinned the words.
- **R6, papers.** Issue 2040: "For such a pair ..." says what holds now; Open 3 names both
  consequences; Limits gained the Quit's two questions, the tab left with its edit in no
  file, and where the sentence is said. This receipt's point 7 names the change before the
  way down.

## For the join with J and T

Named line by line; none of it is in Quit's or the close's Tcl road.

- **Item J (Quit, the close).** In the repair pass no line of `quit_xschem`, `quit_ask_all`,
  `quit_carry`, `hierarchy_ask`, `hierarchy_answer_stands`, `hierarchy_ask_head`,
  `hierarchy_carry_saves`, `hierarchy_carry_drops`, `hierarchy_close` or
  `close_schematic_window` was changed (the LAST PASS changed five lines of
  `hierarchy_answer_stands`: see "Last pass"). What J's
  road READS changed in one place: `xschem get edit_marks` (`src/scheduler.c`, the `get
  edit_marks` arm of the dispatcher). Between the branch `if(l == ctx->currsch) { ... "edits
  %d %u %d" ... }` and the `else {` of a level above, one `else if` branch of ten lines:
  `else if(ctx->sch_backup_copy[l] && (ctx->sch_backup_tab[l] == 1 || ctx->sch_backup_tab[l]
  == 2)) { ... my_snprintf(mark, S(mark), "kept %d %u", ctx->window_number, sum); }`. The mark
  of every other level is what it was (`edits ...`, `file <n> <sum> <stamp>`, `file <n> ?
  <stamp>`, `file <n>`). `hierarchy_ask_head` compares the first two words of a mark and then
  the third: a `kept` mark compared with a `file` mark gives the plain sentence. J's rows of
  Quit with two tabs on one bench: `No` for the tab below and `Yes` for the other is two
  boxes again (as before this item); `Yes` for the tab below and `No` for the other leaves
  the tab below's bench in the cell (before this item: the other tab's, the builder's F2).
- **Item T (the door, Ctrl-w in a block's tab, the words at the way down from a second tab).**
  - `newwin_foreign_refusal` (`src/xschem.tcl`): one line, `catch {set theirs [xschem backup
    foreign {Open in new window} door]}` (the word `door` is new). T's card `already-open-is-
    asked-at-doors-that-are-then-refused` moves this refusal before the box: move the line as
    it is.
  - `carry_check()` (`src/save.c`): the line `if(walk && !(on && exists && !mine && !held))
    return 1;` became `if(walk == 1 && !(on && exists && !mine && !held)) return 1;` and the
    line under it is new: `if(walk == 2 && !(on && exists && !mine && (!held ||
    file_writable(bak)))) return 1;`. T's `held` and `door` lines above them, the three cases
    inside `if(on)` and their sentences are untouched. With `walk == 2` the body is entered
    for another session's file (as a walk) and for a file another tab holds that CAN be
    written; the `door` case (`backup_carried` and a file that cannot be written) never
    reaches the body with `walk == 2`, so nothing is written for a door here either. T's
    corner (the door from a second tab whose file cannot be written, which is refused with
    `File > Save first (autosave file not writable)` today) is not changed by this pass.
  - `door_carry_check()` (`src/save.c`) and the fourth word `door` of `xschem backup foreign`
    (`src/scheduler.c`) are new.
  - `load_backup_as_1()` (`src/save.c`): T changes when `backup_carried` goes (the line
    `xctx->backup_carried = ...`). This item's lines in that function are: the local `shared`
    and the local `since`; two lines after the `stat(bak, &sb)` line (`since = ...`); two
    lines after `annot_show_backup_load(0);` (`shared = ...;`, `level_backup_taken(bak);`);
    three lines after the `time_last_modify` line; and before `return 1;` the line
    `xctx->backup_shared = shared;` followed by the block `if(since) { ... }`.
    `xctx->backup_carried` is not read or written by this item.
  - `backup_claimed_elsewhere()`: as in the first cut (its answer for a tab below that holds
    its own bench in its bytes is 0). Not changed in this pass.
  - For T's Ctrl-w in a block's tab: after R1 a level marked 3 keeps its mark through the
    other tab's save, so `xctx->sch_backup_tab[i] == 3` still says "this tab holds nothing of
    its own above its block" after a save in the other tab. Ctrl-w `Yes` there, after the
    other tab saved and edited again, saves the bench as the other tab has it and closes the
    tab (row D5); before this pass it was stopped by an alert.
  - `already_open_words` (`src/xschem.tcl`; the doors into a second tab are T's): the three
    lines `append head "\n\nTwo tabs or windows on one sheet do not keep their unsaved edits
    apart. "` / `append head "When one of them goes down ... it shows the edits "` / `append
    head "the other one made last, and its own can be gone, with nothing said."` are replaced
    by four `append head` lines with the new sentence (and two comment lines above them).
    The line with `went down from it into a block` (a tip-of-the-day proof names it) and the
    two lines after the sentence are untouched.
- `write_backup()`, `write_backup_leaving()`: as in the first cut, not changed in this pass.

## Rows of this pass and how each was seen red

The 2040 suite has 27 checks on a display now (it skips itself without one).
- On the unrepaired build with the suite's last text (`r2red.txt`, `logs/r2red_*.log`): red T1
  to T5, T3b, S1 to S4, S3b, SQ1, SQ2, C1, B1, D2, D3, D4, D6, D7, QN2, QN3; green D1, D5,
  QN1, Q1, Q2. D2, D4, D6 and D7 are red there for the one sentence alone (their sheets are
  what the rows expect: as before).
- D4, D5, D6, QN1 and T3b are about what the FIRST CUT made or left: its binary was not kept,
  so their red is the reader's, on that binary: `/home/analog/gbs15/R10/Ev/ev3_after.log` U1
  and `ev8_after.log` Z1 (the words of a loss), `ev5_after.log` X1 (`Close stopped.`),
  `ev1_after.txt` `C-one-quit-both-unsaved-no-yes-no-no` (three boxes), `ev6_after.log` Y1
  (the door went through and wrote). The same probes, copied unchanged into
  `/home/analog/gbs15/R10/E/ev/` and run on this pass's build (`ev/ev*_pass2.log`), give:
  the bench as the other tab has it and no word of a loss (U1, Z1); one question, the tab
  closed, the cell as the first tab's sheet (X1 `yes`); two boxes and tab 2's bench (C
  `no-yes-...`); the door refused, two tabs, the other tab's file with its own bytes (Y1);
  the sentence on the D6 road.
- D5 and QN1 are green on the unrepaired build by design (before the item these roads were
  right).

## Gaps of this pass

- R2 does not reach the corner where the other tab made its edit with the autosave OFF (the
  `No` is asked again there): read in the code, not driven.
- The Descend form's `New tab` and `New window` at R3's state: the same proc, read, not
  driven.
- The one sentence of R4 is said at a walk's way up too (Quit's, Ctrl-w's, ASE-L's trip from
  a door's tab while the other tab edits the bench): once per way up; not driven with ASE-L.
- The first cut's binary was not kept: the rows that guard against it were not seen red on
  it by me (see above).
- The cards' steps were run off screen at 1366x768 only. (Their first form ended with a
  command that restored the bench in the tree; since the last pass every card works on a
  scratch copy and names no such command.)

## Runs of this pass (every suite the first cut ran, once per arm, one at a time, on the pass's build; `run_suites.sh`, niced, a private Xvfb)

This item's suites and the 1999 suite (`p2own.txt`):
- `test_tab_way_up_shows_own_bench_2040`: display: PASS (27 checks); no display: skips itself
- `test_two_spellings_one_file_2041`: display: PASS (7 checks); no display: skips itself
- `test_way_up_short_form_2042`: display: PASS (6 checks); no display: PASS (4 checks)
- `test_level_file_of_another_session_1999`: display: PASS (89 checks); no display: PASS (58
  checks)

The family (`p2fam.txt`):
- `test_autosave_sentence_names_the_cause_1992`: display: PASS (32 checks); no display: PASS (25
  checks)
- `test_save_as_removes_old_autosave_1991`: display: PASS (13 checks); no display: PASS (12
  checks)
- `test_discard_removes_autosave_1980`: display: PASS (41 checks); no display: PASS (17 checks)
- `test_quit_asks_first_1978`: display: PASS (38 checks); no display: PASS (23 checks)
- `test_way_down_refused_stays_1982`: display: PASS (48 checks); no display: PASS (41 checks)
- `test_more_sentences_in_status_line_1988`: display: PASS; no display: PASS
- `test_go_back_readonly_1905`: display: PASS (9 checks); no display: PASS (9 checks)
- `test_backup_file`: display: PASS; no display: PASS

The fences (`p2fence.txt`):
- `test_startup_quiz`: display: PASS (589 checks); no display: PASS (504 checks)
- `test_issue_stamp`: display: PASS (102 checks); no display: PASS (102 checks)
- `test_home_isolation`: display: PASS (123 checks); no display: PASS (123 checks)
- `test_ase_saved_results_1705`: display: PASS (92 checks); no display: PASS (79 checks)
- `test_registered_banner_1626`: display: PASS (10 checks); no display: PASS (10 checks)
- `test_snprintf_fmt_1608`: no display: PASS (48 checks)
- `test_ase_simchoice_1395`: display: PASS (31 checks); no display: PASS (31 checks)
- `test_fluid_capture_1817`: display: PASS; no display: PASS
- `test_no_untitled_litter`: display: PASS (21 checks); no display: PASS (21 checks)

With the action log on (`p2logdir.txt`):
- `test_tab_way_up_shows_own_bench_2040`: display with --logdir: PASS (27 checks)
- `test_two_spellings_one_file_2041`: display with --logdir: PASS (7 checks)
- `test_way_up_short_form_2042`: display with --logdir: PASS (6 checks)
- `test_level_file_of_another_session_1999`: display with --logdir: PASS (89 checks)

Suites on the roads this pass touched (Quit's look again, the close, the doors; `p2extra.txt`):
- `test_quit_asks_again_1998`: display: PASS (34 checks); no display: PASS (11 checks)
- `test_close_button_quits_1997`: display: PASS (15 checks); no display: PASS (0 checks)
- `test_close_other_window_1720`: display: PASS (137 checks)
- `test_already_open_question_1954`: display: PASS (49 checks); no display: PASS (10 checks)
- `test_block_beside_bench_question_1961`: display: PASS (17 checks); no display: PASS (3
  checks)
- `test_alt2_new_tab_and_menu_keys_1981`: display: PASS (41 checks); no display: PASS (6 checks)
- `test_walk_keeps_unsaved_edit_1936`: display: PASS (160 checks); no display: PASS (110 checks)

After the reworded sentence of the box `Already open` (Tcl only; `p2last.txt`):
- `test_already_open_question_1954`: display: PASS (49 checks); no display: PASS (10 checks)
- `test_block_beside_bench_question_1961`: display: PASS (17 checks); no display: PASS (3
  checks)
- `test_startup_quiz`: display: PASS (589 checks); no display: PASS (504 checks)
- `test_issue_stamp`: no display: PASS (102 checks)
- `test_tab_way_up_shows_own_bench_2040`: display: PASS (27 checks)
- `test_two_spellings_one_file_2041`: display: PASS (7 checks)
- `test_home_isolation`: no display: PASS (123 checks)

After the pass's tip-of-the-day question (`p2quiz.txt`):
- `test_startup_quiz`: display: PASS (590 checks); no display: PASS (505 checks)

Waited on the load (above 14) before a start, in all: 0 s. The full regression was not run
(the driver's).

## What the driver must decide after this pass

1. R2 is built in the engine's `get edit_marks` (ten lines of `src/scheduler.c`), not in
   Quit's Tcl: say if it should move into item J's road instead (then: a `No` stands in
   `hierarchy_answer_stands` when the level is still counted and only its file went).
   Its corner with the autosave OFF in the other tab is not reached.
2. R3 refuses the door only where its write would go over the other tab's file (the file can
   be written). The same door beside a file that cannot be written is left as it is, to item
   T's card `second-tab-two-corners-…`; say if the two should be one rule here.
3. R4's sentence is said at every way up that meets it, a walk's too (once per way up).
4. R5: as before on both builds, nothing built; defect card E7.
5. The cards E1 to E7 are under `## Cards`, each with its steps run as written at 1366x768.
6. Suites beside the first cut's list, run because this pass touches their roads:
   `test_quit_asks_again_1998`, `test_close_button_quits_1997`, `test_close_other_window_1720`,
   `test_already_open_question_1954`, `test_block_beside_bench_question_1961`,
   `test_alt2_new_tab_and_menu_keys_1981`, `test_walk_keeps_unsaved_edit_1936`.
7. An own finding of this pass, cured: the box `Already open` said "its own can be gone, with
   nothing said", which issue 2040 made untrue; four lines of `already_open_words`
   (`src/xschem.tcl`, on item T's side of the tree) say the new truth. Say if the words
   should be item T's to choose.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_E2.md`: 0 HIGH, 1 MEDIUM, 4 LOW),
rulings `/home/analog/gbs15/R10/rulings10_E2.md` (S1 to S5). Tcl and papers only: no C line
changed, the binary is the repair pass's (21:30). Neither STOP rule was reached. Logs:
`/home/analog/gbs15/R10/E/` (`p3.txt`, `logs/p3_*`, `reh/logs/card3_*.txt`).

**What changed, by proc.**
- `hierarchy_answer_stands` (`src/xschem.tcl`; Quit's and the close's road, item J's): its one
  line `if {[hierarchy_edit_mark $win $level] ne [dict get $old mark,$level]} { return 0 }`
  became four lines and three of comment: `set now ...`, `set was ...`, and `if {$now ne $was
  && !([lsort [list [lindex $was 0] [lindex $now 0]]] eq {file kept} && [llength $was] > 2 &&
  [llength $now] > 2 && [lrange $was 1 2] eq [lrange $now 1 2])} { return 0 }`. Nothing else
  on that road.
- `ase::with_design_current` (`src/ase.tcl`): where it chose the last clause of its refusal
  by the mark's length, it reads the mark's first word first (`set mk ...`, one `if` arm for
  `kept` with its clause; the arm of a mark shorter than three words is as it was).
- `already_open_words` (`src/xschem.tcl`): the box's last sentence, in the same four `append
  head` lines.
- Suite: `tests/headless/test_tab_way_up_shows_own_bench_2040.tcl`, rows T3c, T3d, M1, QN4,
  QN5 (32 checks on a display). Papers: issue 2040, issues 1954 and 1961, the cards.

**S1, built** (four lines of code; every row of `test_quit_asks_again_1998` green on both arms). A
`No` stands while what the tab holds is what it held: `file <n> <sum> ...` and `kept <n>
<sum>` with the same n and sum are the same answer (either one noted, the other read; the
sum is of the same bytes: the tab's own file at its `No`, the bytes it kept afterwards). Rows
QN4 (tab 2 edited the bench first, autosave on) and QN5 (tab 2 edited with the autosave off):
`No` then `Yes` gives two questions, xschem ends, the cell holds tab 2's bench, no autosave
file is left. Seen red on the repair pass's build before the four lines
(`logs/p3_red_pass2build.log`: three questions and xschem not ended, both rows). QN1 to QN3
hold.

**S2, built.** The refusal's last clause for a bench the tab holds in its own bytes: `...
Nothing was changed: that sheet's edits are held by this window (its autosave file is
another tab's, or gone), and your own way up shows them.` Row M1 (the reader's M1 road), red
on the repair pass's build (it said `the edits are in that sheet's autosave file`, with no
file there). Every reader of the mark (`/usr/bin/grep -n 'edit_marks\|hierarchy_edit_mark'
src/*.tcl src/*.c`):
- `hierarchy_edit_mark` (`src/xschem.tcl`): the one caller of `xschem get edit_marks`; n.a.
  (it hands the mark on).
- `hierarchy_ask` (`src/xschem.tcl`): notes the mark beside a `No`; n.a.
- `hierarchy_answer_stands` (`src/xschem.tcl`): compares the whole mark; since this pass it
  follows the first word for the pair `file` / `kept`.
- `hierarchy_ask_head` (`src/xschem.tcl`): follows the first word (two kinds of mark give the
  plain question).
- `ase::with_design_current` (`src/ase.tcl`): followed the length; follows the first word now.
- `src/startup_quiz_bank.tcl` (a proof names the arm and the proc): n.a.
- `src/scheduler.c`, the `get edit_marks` arm: the writer.

**S3, driven; nothing to build beyond a row.** In the user's key set Ctrl-x is
`cadence::descend_into_inst`, which runs `xschem descend -fallback`: no form, the way down
itself, refused at R3's state by the way down's own guard (row T3). Its doors:
- Ctrl-Shift-x, `cadence::descend_into_inst_newwin_ro`, runs `hi_descend target=new_window
  mode=readonly`, which goes through `hi_descend_newwin` and so through
  `newwin_foreign_refusal`, the proc File > `Open selected schematic in new window` asks:
  the same guard. Row T3c drives `hi_descend target=new_window mode=readonly` and
  `target=new_tab` at R3's state: no window or tab is made, the other tab's file is byte for
  byte as it was, the same sentence. Green on the repair pass's build already.
- Ctrl-Shift-N, `cadence::open_inst_sch_readonly`, runs `xschem schematic_in_new_window force
  window` itself: another call, and it writes no autosave file. Row T3d (a fence): the
  window opens on the block and the other tab's file is as it was. So no defect card E9.
  (Driven by the commands those keys run, on the suite's fixture; not by the keys in the
  user's form.)

**S4.** (a) Issues 1954 and 1961 quote the box as the product prints it; the remark about the
older sentence stands after the quote. (b) The box's last sentence is now `When one of them
comes back up from a block while the autosave file holds edits the other one made meanwhile,
the Command window says whose edits it shows.` (as many words as before). It promises a
sentence exactly where one is said: another tab's sheet in the file (the tab shows its own
edits and says so) and one line of edits with edits made since (it says that they are another
tab's); it promises nothing where the reader found the product rightly silent (the other tab
saved, edited with the autosave off, or edited before this tab went down). No suite and no
quiz question reads the words. The box at 1366x768 under openbox in the user's form, `OK`
pressed by its button both times: 366x482 at +522+286 with the long head (`... which went
down from it into a block and now shows bandgap.sch.`; its lower edge is the screen's), and
366x442 at +522+326 with the short head (`reh/logs/card3_E1.txt`, `card3_E2a.txt`). (c) The cards: see `## Cards`; each works on a scratch copy of
the bench's folder made in a second terminal, none names `git checkout` or File > `Reload`
as a way to drop edits in the tree, none netlists. All ten were run again as written at
1366x768 with the user's key set after the box's last words (`reh/logs/card3_*.txt`).

**S5, nothing built.** Card `Confirm E10` and one Limits line in issue 2040 with the same
words: the sentence is said once, at the first way up that meets the other tab's edits, and
that way up can be a tool's own trip.

**Runs of the last pass** (once per arm, one at a time, `run_suites.sh`, niced, a private Xvfb; the binary of the repair pass, the Tcl of this pass):

The suites the rulings name and one more that reads `ase::with_design_current` (`p3.txt`):
- `test_quit_asks_again_1998`: display: PASS (34 checks); no display: PASS (11 checks)
- `test_tab_way_up_shows_own_bench_2040`: display: PASS (32 checks); no display: skips itself
- `test_two_spellings_one_file_2041`: display: PASS (7 checks); no display: skips itself
- `test_way_up_short_form_2042`: display: PASS (6 checks); no display: PASS (4 checks)
- `test_level_file_of_another_session_1999`: display: PASS (89 checks); no display: PASS (58
  checks)
- `test_close_other_window_1720`: display: PASS (137 checks); no display: skips itself
- `test_already_open_question_1954`: display: PASS (49 checks); no display: PASS (10 checks)
- `test_block_beside_bench_question_1961`: display: PASS (17 checks); no display: PASS (3
  checks)
- `test_startup_quiz`: display: PASS (590 checks); no display: PASS (505 checks)
- `test_ase_netlist_in_block_unsaved_1935`: display: PASS (33 checks); no display: PASS (29
  checks)
- `test_issue_stamp`: no display: PASS (102 checks)

Waited on the load (above 14) before a start, in all: 0 s. The full regression was not run
(the driver's).

**What the driver must decide after the last pass.**
1. S1 is in `hierarchy_answer_stands`, a proc of Quit's road (item J's): four lines of code, named
   above. Item J's copy has the proc as it was; the join keeps these lines.
2. S3: the user's doors were driven by the commands their keys run, on the suite's fixture
   (rows T3c, T3d), not by the keys Ctrl-Shift-x and Ctrl-Shift-N in the user's form.
3. The cards now copy the bench's folder alone (`~/r10try_e`), not the workarea; the block
   `x1` is then the tree's own, read-only, and is only read.

## Cards

Each with the steps as the user types them: their start line, their keys (Delete; Ctrl-x goes
down into the selected block; Ctrl-e goes up; Ctrl-w closes the tab), menus by their labels,
and a command typed in the Command window where no menu entry does it. The devices are those
of `tb_bandgap` (the sources `V4`, `V3`, `V1`; the block `x1`). EVERY CARD WORKS ON A SCRATCH
COPY OF THE BENCH'S FOLDER, made in a second terminal: no file of the tree is edited or
saved, no card netlists or simulates, and no card asks for a command that drops edits in the
tree. Every card's steps were run as written, off screen in the user's form at 1366x768 with
their key set (`/home/analog/gbs15/R10/E/reh/sc/cards.tcl`, `reh/start3.sh`, one start per
card, logs `reh/logs/card3_<name>.txt`: `E1`, `E1link`, `E2a`, `E2b`, `E3`, `E4`, `E5`, `E6`,
`E6b`, `E10`); what a card says is seen is what the log holds. Card E6c has no steps for a
hand and was not run; card E7 is read off the run of E1. The names E8 and E9 are not used
(the rulings kept them for two defect cards that were not needed).
Steps common to the cards:

- **S0 (the scratch copy and the start).** In a second terminal: `cd` to the root of the
  tree, then `mkdir -p ~/r10try_e && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_e/`
  and `./sky130A/run.sh ~/r10try_e/tb_bandgap/schematic/tb_bandgap.sch`. If the Tip of the
  day comes up, press its `Close`. The bench shown is the copy's; the block `x1` is the
  tree's and is only read. For a card's next start make the copy anew (`rm -r ~/r10try_e`
  first); when done, `rm -r ~/r10try_e`.
- **S1.** Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
  Click the block `x1` and press Ctrl-x: the block opens (`bandgap.sch (read-only)`).
- **S2 (the bench in a second tab).** In the Command window type
  `xschem new_schematic create {} $env(HOME)/r10try_e/tb_bandgap/schematic/tb_bandgap.sch`
  and press Enter. The box `Already open` comes (the bench is open in the first tab, which
  went down from it): press `OK`. A second tab `tb_bandgap.sch` comes in front, with `V4` on
  it.

### Confirm E1: two tabs on one bench, each tab is asked about its own bench at Quit (one spelling of the path and two alike)

What it does now: with the bench open in two tabs, each with an edit of its own, File > `Quit
Xschem` asks about each tab's bench. After the second tab saved the bench, the first tab's
`Yes` is stopped by `Has been changed since opening. Save anyway?`; `No` there stops the Quit
with nothing closed, `Yes` there writes the first tab's bench over what the second tab
saved. The card of issue 2041 read "nothing is asked there, as with one spelling"; with
issue 2040 chosen the first tab keeps its edit, so one spelling asks, and two spellings ask
alike. Before: with one spelling nothing was asked and the first tab's edit went with the
tab; with two spellings it was asked, and the way up blamed another xschem session.
Steps:
1. S0, S1, S2.
2. In the second tab click `V3` and press Delete, then File > `Save`: the title has no `*`.
3. Click the first tab (it shows `bandgap.sch (read-only)`). File > `Quit Xschem`: the box
   `Ask Save` reads `Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes before
   quitting?`. Press `Yes`: a second box reads `Schematic file: <path>/tb_bandgap.sch` / `Has
   been changed since opening.` / `Save anyway?`, with `Yes` and `No`. Press `No`: xschem
   stays, both tabs open; the first tab is on its bench, `tb_bandgap.sch*`, `V4` gone and
   `V3` there; the cell on the disk is as the second tab saved it.
4. File > `Quit Xschem` again, `Yes`, and `Yes` at `Save anyway?`: xschem ends; the cell
   holds the first tab's bench (no `V4`, `V3` there).
5. The same with a second spelling (a new start, S0 and S1): in the second terminal `ln -s
   tb_bandgap/schematic ~/r10try_e/lnk`; in S2 type
   `xschem new_schematic create {} $env(HOME)/r10try_e/lnk/tb_bandgap.sch` (the box `Already
   open` does not come for this spelling). Every box of the Quit and every answer is the
   same.

### Confirm E2: a tab that a door opens beside the bench is one line of edits with the first tab

What it does now: File > `Open selected schematic in new window` gives the new tab the bench
above its block with the first tab's unsaved edits. The two tabs are one line of edits, as
before issue 2040: the block's tab comes up to the bench as the first tab has it, a save in
one of them is the other's too, and nothing more is asked at Quit. New: one sentence where
the bench comes back with edits the other tab made since. Its two consequences: (a) as
built, an edit made in the door's tab and thrown away at its close still comes back in the
first tab (now said); (b) the other choice, every tab keeps what it left: a save in one tab
would leave the other asked at Quit about a bench that is saved, and `Yes`, `Yes` would
write an older bench over it.
Steps:
1. S0. Click `V4`, Delete. Click the block `x1`; File > `Open selected schematic in new
   window`, and `OK` if the box `Already open` comes: a second tab shows `bandgap.sch`.
2. Click the first tab; click `V3`, Delete.
3. Click the second tab (`bandgap.sch`) and press Ctrl-e: the bench comes back as the first
   tab has it (`V4` and `V3` gone, `*`); the status line reads `See the Command window: 'tb_bandgap.sch'
   comes back with another tab's edits.`, and the Command window `Going up: 'tb_bandgap.sch'
   comes back with the edits that another tab or window of this xschem has made to it since
   this tab went down.`
4. The thrown-away edit (a new start, S0): click `V4`, Delete; click `x1`, File > `Open
   selected schematic in new window`; click the first tab, click `x1`, Ctrl-x; click the
   second tab, Ctrl-e (the bench, `V4` gone); click `V1`, Delete; Ctrl-w, and `No` at `Save
   changes before closing?`: the tab closes (its `tb_bandgap~.sch` stays beside the cell: the
   first tab relies on it). In the first tab press Ctrl-e: the bench comes back with `V4` AND
   `V1` gone, `*`, and the same sentence.

### Confirm E3: a tab below the bench that holds its own bench is not a holder of the autosave file

What it does now: a second tab that edited the bench and is closed with that edit thrown
away removes its autosave file, also while the first tab is inside a block below that bench
with an edit of its own; the first tab comes back to its own bench and is told that another
tab removed the file. Before: the file stayed "for the first tab", and the first tab's way
up showed the sheet that had just been thrown away as its own.
Steps:
1. S0, S1, S2. In the second tab click `V3`, Delete.
2. Ctrl-w in the second tab, and `No` at `Save changes before closing?`: the tab closes; no
   `tb_bandgap~.sch` is left beside the cell.
3. In the first tab press Ctrl-e: the bench shows `V4` gone and `V3` THERE, `*`; the status
   line reads `See the Command window: 'tb_bandgap.sch' shows this tab's own edits; its
   autosave file is gone.`

### Confirm E4: one tab alone is asked at File > Save when the cell's file changed on the disk meanwhile

What it does now: the way up to a sheet the tab left with an edit keeps the cell file's
time as the tab knew it. So when the cell's file was changed on the disk while the tab was
inside a block (or before it went down, after it read the cell), File > `Save` after the way
up asks `Has been changed since opening. Save anyway?`. Before: it wrote over the changed
file with nothing asked. Nowhere else is anything new asked of one tab alone.
Steps:
1. S0, S1.
2. In the second terminal: `touch ~/r10try_e/tb_bandgap/schematic/tb_bandgap.sch`.
3. Ctrl-e: the bench, `tb_bandgap.sch*`, `V4` gone. File > `Save`: the box `Ask Save` reads
   `... Has been changed since opening.` / `Save anyway?`. Press `No`: nothing is written,
   the edit and its `*` stay.

### Confirm E10: the one sentence about another tab's edits is said once, at the first way up that meets them

What it does now: in one line of edits (a door's tab and the tab it was opened from), a bench
that comes back with edits the other tab made since is said once: `Going up: 'tb_bandgap.sch'
comes back with the edits that another tab or window of this xschem has made to it since this
tab went down.` (status line: `See the Command window: 'tb_bandgap.sch' comes back with
another tab's edits.`). It is said at the first way up that meets those edits, and that way
up can be a tool's own trip (ASE-L's netlist from inside the block goes up to the bench and
comes back down), after which your own Ctrl-e says nothing more: the trip's way down noted
the bench anew. Nothing is built for that; the same words are in issue 2040's Limits.
Measured for the tool's trip by the reader's probe (`/home/analog/gbs15/R10/Ev/c1_pass.txt`,
R4b), not by a hand.
Steps (the "once", by hand):
1. S0. Click `V4`, Delete. Click the block `x1`; File > `Open selected schematic in new
   window`, and `OK` at the box `Already open`: a second tab shows `bandgap.sch`.
2. Click the first tab; click `V3`, Delete.
3. Click the second tab and press Ctrl-e: the bench, `V4` and `V3` gone, `*`, and the status
   line reads `See the Command window: 'tb_bandgap.sch' comes back with another tab's edits.`
4. Click `x1`, Ctrl-x, and Ctrl-e again: the same bench, and nothing is said this time (the
   status line shows the pointer's place).

### Open E5 (not built): the two questions of one Quit about one cell in two tabs read the same

With the bench open in two tabs, each with an edit of its own, File > `Quit Xschem` asks
twice in the same words, `Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes
before quitting?`. The tab in front is the only hint of which bench is meant, and for a tab
that is inside a block that view is its block. Since issue 2040 each answer goes to the
sheet it was asked about, so the words matter more. Suggestion: name the tab in the question
(Quit's road is item J's).
Steps:
1. S0, S1, S2. In the second tab click `V3`, Delete. Click the first tab.
2. File > `Quit Xschem`: the first box is about the FIRST tab's bench (the first tab is in
   front, showing `bandgap.sch`). Press `No`: the second box has the same words and is
   about the SECOND tab's bench (the second tab is in front). Press `Cancel`: nothing is
   closed and nothing was dropped.

### Defect E6 (older, not built): a sheet cleared in a door's tab removes the autosave file the first tab relies on

Steps: S0; click `V4`, Delete; click `x1`, File > `Open selected schematic in new window`;
click the first tab, click `V3`, Delete, click `x1`, Ctrl-x; click the second tab, Ctrl-e;
in the Command window type `xschem clear` and press Enter, and `No` at `save file?`: the
second tab shows an empty `untitled.sch` and no `tb_bandgap~.sch` is left beside the cell. Click the first tab
and press Ctrl-e: the bench comes back as SAVED, `V4` and `V3` on it, no `*`, nothing said:
its two edits are gone. The same before issue 2040.

### Defect E6b (older, not built): `xschem clear` typed inside a block asks nothing although the bench above holds unsaved edits

Steps: S0, S1; in the Command window type `xschem clear` and press Enter: the window is
cleared with no question (it shows an empty `untitled.sch`), and the bench's autosave file
`tb_bandgap~.sch` is removed; the edit of the bench (`V4` deleted) is gone. The same before issue 2040. (The menu entry was
not driven.)

### Defect E6c (older, not built): `Has been changed since opening` compares whole seconds

A save in a second tab within the same second as the first tab's save writes over it with
nothing asked. Only a script is that fast; no steps for a hand. The reader's probe:
`/home/analog/gbs15/R10/Ev/ev4.tcl`, scenario V3.

### Defect E7 (older, by ruling R5; not built): after a Quit stopped at `Save anyway?` `No` the tab's edit is in no file

Steps: those of card E1, 1 to 3. After `No` at `Save anyway?` the first tab stands on its
bench with its edit and its `*`, and there is no `tb_bandgap~.sch` beside the cell: the edit
is in the window alone until the next edit or way down writes the file; a crash there loses
it. The way up's sentence says "they are in no file now". The same before issue 2040 with
two spellings of the path, and with two xschem sessions since issue 1999.
