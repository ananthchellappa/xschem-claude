# R6-D: the way down from an edited sheet, and an autosave write that fails (issues 1951, 1952)

Sixth round, item D, 7 December 2026. Copy `/home/analog/g6d` at `0104ce013`, nothing committed.
Probes, logs and pictures: `/home/analog/gbs15/R6/D/` (`logs/`).

## The procs and functions changed or added (full names)

C:
- `write_backup()` (src/save.c): changed: notes `xctx->backup_ahead` (0 after a write that
  succeeded, 1 after one that failed past the open). What it writes and answers is as before.
- `load_backup_as()` (src/save.c): changed: now a wrapper of the new static
  `load_backup_as_1()`; same behaviour.
- `load_backup_as_1()` (src/save.c): NEW (static): the body of `load_backup_as()` plus the
  argument `mine` (read the file whatever the setting; with the autosave off, re-claim the file
  and clear `backup_ahead`).
- `load_backup_mine()` (src/save.c): NEW: `go_back()`'s reader.
- `descend_carry_check()` (src/save.c): NEW: the question and the three refusals.
- `level_backup_is_mine()` (src/save.c): comment only.
- `descend_symbol()` (src/save.c): changed: one call of `descend_carry_check()` (not for an
  embedded symbol).
- `set_modify()` (src/actions.c): changed: reads `write_backup()`'s answer into
  `xctx->backup_ahead`; clears it with the modified flag.
- `descend_schematic()` (src/actions.c): changed: one call of `descend_carry_check()` for the
  titled forms without bit 8; the header comment names bit 8.
- `go_back()` (src/actions.c): changed: `load_backup_mine()` in place of `load_backup_as()`.
- `xschem()` dispatcher (src/scheduler.c): NEW key `xschem get backup_ahead`.
- `Xschem_ctx` (src/xschem.h): NEW field `backup_ahead`; two externs.

Tcl:
- `ase::hier_redescend` (src/ase.tcl): changed: one word, `xschem descend -fallback -inst $n 9`
  (and its comment). Nothing else in `src/ase.tcl`, nothing in `src/ase_window.tcl`,
  `src/xschem.tcl`, `src/op_annot.tcl`.
- `src/startup_quiz_bank.tcl`: two questions added, topic `Files`
  (`descend-refused-autosave-off`, `descend-checks-autosave-write`).

Item O's function (the check of the OP annotation at the way up, `annot_show_check_root()`) is
not touched.

## The closing pass after the reader's second look (7 December, 11:31 on)

**Changed in this pass**: `descend_carry_check()` (`src/save.c`): words only (two strings for the
folder that cannot be written, the short form and the whole sentence of the foreign file). No
other C function, no proc of the product's Tcl. In the suites: `nw_unlock` (new proc of
`test_autosave_write_checked_1952`, with an `exit` trace and an unlock of earlier runs' folders),
rows F3, F3b, F4, F6 (label), F9a, F9 (new) of the 1951 suite, U3, U4, U6 of the 1952 suite.
Both issue files.

**S1, "another library".** In the user's form File > Save as is the form `Save As (schematic)`
with Library, Cell and View; it asks for no folder. The words now say `another library`:

- status line: `Not going down: File > Save as (another library), or File > Reload (folder not writable).`
  (with the autosave off: `... or File > Reload (autosave off).`)
- whole: `Descend: not going down. 'tbn.sch' has unsaved edits and its autosave file cannot be written (<folder>/nw/tbn~.sch): File > Save as, into another library that can be written (or File > Reload, which gives the edits up), then go down again. The way back up would lose the edits. The sheet is as it was.`

The form was driven once in the user's form on a scratch copy of the reader's workarea
(`/home/analog/gbs15/R6/D/cl/`, `go.sh A q_c3form3`, 1366x768; `cl/logs2/q_c3form3.A.log`), the
bench's file, folder and library made unwritable. What I saw: the bench opens read-only; Edit >
`Make Editable`; click `V4`, Delete: `tb_bandgap.sch*`, no autosave file; click `x1`, Ctrl-x:
refused, the status line holds the short form whole (89 characters, 609 of 677 pixels), the
Command window the whole sentence. File > `Save as`: the form comes up with Library
`sky130_tests_ase`, Cell `tb_bandgap`, View `schematic`, the buttons `Save`, `Legacy Xschem`,
`Cancel`, `Browse…`. Library typed `sky130_tests`, Cell typed `tb_bandgap_mine`, `Save` (the
scratch copy already held a cell of that name from the reader's run, so the form asked
`sky130_tests/tb_bandgap_mine (schematic) already exists. Overwrite tb_bandgap_mine.sch?`,
answered Yes): the form closes; the window is `tb_bandgap_mine.sch`, without `V4`, no `*`,
editable; the first file is byte for byte as it was and nothing is beside it; none of the 25
instances is without its symbol; Ctrl-x goes down into the block, Ctrl-e comes back; `u`, `u`,
`U`, `U` change nothing. Not driven by me: `Save` with what the form proposes (the reader's run:
`file opening for write failed!`, the sheet read-only again), and the `Legacy Xschem` button.

**S2, the truth about two sessions.** No order of saving keeps both sessions' edits in the file.
As printed:

- status line: `Not going down: save the other session and Reload here, or close it and Save here.`
- whole: `Descend: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) is not this session's: another xschem session is editing this cell and has unsaved edits of its own. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this window's edits), or close the other session without saving and then File > Save here. A save here while the other session is open removes its autosave file, and its edits are then lost on its own way back up. Nothing was changed.`

Rows: F3 reads the new words, F3b that the old order and the words `keeps both edits` and `safe`
are not in the sentence, F4 the short form, P1 its pixels. F9 follows the first choice (the other
session's sheet in the file, its autosave file gone, File > Reload here: this window shows that
sheet, its own Delete given up, no `*`; down and up), F6 the second (that file gone, File > Save
here). Both in one process on the fixture: the two real processes are the reader's measurement,
not repeated by me.

**S6, the leftover.** `tests/headless/.scratch/_autosave_write_checked_1952_3359053` made writable
and removed. The suite now gives the folder its mode back at every `exit` (a trace on `exit`:
its own end, the watchdog's exit, any death that still runs Tcl) and, at its start, opens the
same folder of every earlier run of this suite that still stands, so the scratch sweep can take
it. Measured for the second half: a
planted folder `_autosave_write_checked_1952_999999/nw` in mode 555 with a file in mode 444 was
755 and 644 after one run of the suite and went with a plain `rm -rf`. The first half (the
trace on `exit`) was not run under a kill; a kill that runs no Tcl leaves the folder for the next
run to open. `git status --short --ignored tests/headless` shows no scratch folder at hand-back.

**Papers**: issue 1952 (ASE-L's way home: the bench comes back read-only; a disk that fills takes
another road, not measured; how the Save as way out was followed: the typed command in the
suites, the form in this pass), issue 1951 (the two-session truth in Limits; Open 8: no menu
entry or box carries the autosave setting; Open 9: the question about a newer autosave file
comes neither on the start line nor at File > Open). `issue_stamp.tcl`: ok (0 problems).

**The rows of this pass, and how each was red**: on the build before this pass's change of
words (the repair pass's binary, run before the rebuild was not kept): not run against it. The
rows compare the product's strings, and the strings of the repair pass are in `rp/said1366_*.out`
(`another folder`, `save or close the other xschem session of this cell first`, `Save or close
that session first`): F3, F3b, F4, U3, U4, U6 ask for other strings than those. F9 follows a way
out and is green on any build that refuses.

**The last step.** `make -C src`: nothing rebuilt (0 files compiled: the binary was built
from this source at the start of the pass, when `save.c` alone was compiled). One suite at a
time; `rp/w_*.txt`.

| suite | no display | display 1920x1080 | display 1366x768 |
|---|---|---|---|
| `test_descend_refused_without_autosave_1951` | ALL PASS (49 checks) | ALL PASS (53 checks) | ALL PASS (53 checks) |
| `test_autosave_write_checked_1952` | ALL PASS (34 checks) | ALL PASS (36 checks) | ALL PASS (36 checks) |
| `test_backup_file` | ALL PASS | ALL PASS | not run |
| `test_drag_abort_backup_1716` | ALL PASS (74 checks) | ALL PASS (112 checks) | not run |
| `test_ase_netlist_in_block_unsaved_1935` | ALL PASS (28 checks) | ALL PASS (32 checks) | not run |
| `test_walk_keeps_unsaved_edit_1936` | ALL PASS (110 checks) | ALL PASS (160 checks) | not run |
| `test_ase_netlist_refused_in_edited_block_1937` | ALL PASS (22 checks) | ALL PASS (25 checks) | not run |
| `test_ase_op_cards_on_edited_bench_1938` | ALL PASS (26 checks) | ALL PASS (28 checks) | not run |

The fences, last, without a display: `test_issue_stamp` ALL PASS (102 checks), `test_home_isolation`
ALL PASS (123 checks), `test_startup_quiz` ALL PASS (353 checks), `test_ase_saved_results_1705`
ALL PASS (79 checks), `test_registered_banner_1626` ALL PASS (10 checks). After them only two
runs of the two new suites at 1366x768 for the pixel notes and the planted folder
(`rp/close1366_*.out`: ALL PASS, 36 and 53 checks) and this receipt.

The short forms of this pass in pixels of the 677 the line has (rows P1, 1366x768): `...Save as
(another library), or File > Reload (autosave off).` 567; `...(folder not writable).` 609; `save
the other session and Reload here, or close it and Save here.` 587.

## The repair pass after the second reader (7 December, 10:44 on; `/home/analog/gbs15/driver/verify6_D.md`)

Probes and logs of this pass: `/home/analog/gbs15/R6/D/rp/`.

**Changed in this pass**: `descend_carry_check()` (`src/save.c`), and nothing else in C or in the
product's Tcl. Two tip questions' words (`src/startup_quiz_bank.tcl`, `descend-checks-autosave-write`).
Suites: `test_descend_refused_without_autosave_1951` (rows S3e, F3, F3b, F4, F6, F6a, F6b, F8, N6b
changed or new; groups R and P new), `test_autosave_write_checked_1952` (W5, W6 changed; groups U
and P new), `test_drag_abort_backup_1716` (row G8b new). Both issue files rewritten to the last
state.

**1. The short forms (M1).** The editor's own window is 1110 pixels wide on a 1366x768 and on a
1920x1080 screen (`rp/M1.tcl`: `winfo reqwidth .`; no minimum size is set, so that width is the
smallest a window has unless a hand shrinks it); the fields left of the status line take 433
pixels, the line has 677. Each refusal now puts a short form there, the way out first, and the
whole sentence in the Command window. As printed, with the pixels the suites measure with the
line's own font at that width (rows P1 of both suites; `rp/said1366_*.out`):

| case | short form | pixels of 677 |
|---|---|---|
| autosave off | `Not going down: File > Save first, or type set autosave_backup 1.` | 458 |
| autosave off, read-only sheet | `Not going down: Edit > Make Editable, then File > Save, or type set autosave_backup 1.` | 618 |
| autosave off, folder not writable | `Not going down: File > Save as (another library), or File > Reload (autosave off).` | 567 |
| another session's file | `Not going down: save the other session and Reload here, or close it and Save here.` | 587 |
| write failed | `Not going down: File > Save first (autosave file not writable).` | 427 |
| write failed, folder not writable | `Not going down: File > Save as (another library), or File > Reload (folder not writable).` | 609 |

(The three rows with "library" and "the other session" are the closing pass's words and
pixels.) A window dragged narrower than 1051 pixels cuts the longest of them (618 + 433);
nothing was done for that. The Command window is still not raised.

**2. Every way out named works in the case it is said in (M2, L2).** `descend_carry_check()`
asks whether a save can work: the sheet's file (or, for a sheet never saved, its folder) not
writable, or the sheet read-only in the editor. Followed in rows on the suites' fixture, on both arms and
at 1366x768, through what the menu entries themselves run: Edit > Make Editable is
`toggle_readonly` (the entry's command), File > Save is `xschem save`, File > Reload is
`action_reload` with its question `Are you sure you want to reload?` answered OK on the display
arm (`xschem reload` with no display), File > Save as is `xschem saveas <file>`, which is the
entry's command past its file dialog (the dialog itself was not driven):

- *Read-only sheet with an edit, the autosave off* (group R of the 1951 suite). Control R3: File >
  Save alone answers `schematic is read-only`. Way out 1 (R4): Edit > Make Editable, File > Save,
  down, up: the saved file is without the device, the sheet too, no `*`, no autosave file. Way
  out 2 (R6): `set autosave_backup 1`, down (the autosave file written, without the device), up:
  the sheet without the device, read-only as it was left, flagged (printed as a note: 1); the
  saved file still holds the device.
- *Folder that cannot be written* (group U of the 1952 suite; skipped with a `skip:` line for a
  user who can write there all the same). U1: the sheet opens read-only; made editable and edited
  it has its `*`, no autosave file, `backup_ahead` 1. U2: the way down refused. U5 (control): File >
  Save changes nothing (the `*` stays, the file holds the device; on a display the editor's alert
  comes up and is answered). U6: with the autosave off the same ways out, and the setting is not
  named. Way out 1 (U7): File > Save as into a folder that can be written: the window is the copy,
  without the device, no `*`; down and up show it; the copy on disk is without the device; the
  sheet in the first folder is byte for byte as it was and nothing was written beside it. Way out
  2 (U8): File > Reload: the device is back and the `*` gone (the edit given up, as the sentence
  says); down and up; the file as it was.

**3. The foreign-file sentence (M3)**: reworded (what the file is; a save here named only with
its cost). `move that file away` is no longer named: it costs the other session its edit the
same way. The repair pass's "safe order" (save or close the other session, then save here) was
measured by the second reader with two xschem processes and overwrites what the other session
saved; the closing pass replaced it with the choice that exists (see the closing pass).
Followed (F6, F6b, F8, F9). The two measurements of
the reader are in issue 1951's Limits, and the user's question in its Open 1. The autosave is not
changed.

**4. ASE-L's own way home (H1): LEFT, not built.** It is not small. The reader's steps end with
the bench read-only and not flagged BEFORE the way home is reached (the trip's way up reads the
read-only autosave file, and `load_schematic()` takes the mode from the file it reads), so asking
`descend_carry_check()` at the way home changes nothing by itself: the sheet is not flagged and
the question returns at its first line. It takes four things together: the mode of a sheet read
from its autosave file must follow the cell's file (`load_backup_as_1()`), which also changes the
user's own Ctrl-e in that state; `ase::hier_redescend` asked like the user's own way down;
`ase::with_design_current` must not give the block's read-only mode to the bench the trip ended
on (it runs `xschem set readonly $ro` whether or not the trip came home: read in its body); and
ASE-L's sentence over its status bar by the entries of issue 1940, with rows on the fixture of
the suite of issue 1938 and the trips of issues 1935 to 1938 measured again. Two of the four are
in `src/ase.tcl`, which other items of the round change. Nothing of it was
changed. Issue 1952, Limits and Open 2.

**5. Only what was measured (L3, L4).** "A full disk" is gone from the tip question and from the
sentence (it says `cannot be written`); the write-failed sentence ends `The sheet is as it was.`
(the autosave file may have been cut by the check's own write on a disk that fills: read, not
run). The other two still end `Nothing was changed.`: nothing is written on those roads.

**6. Row G8b (L1)** of `test_drag_abort_backup_1716`: the flagged sheet beside the foreign file,
down by a form that is not asked (`xschem descend -fallback -inst x1 9`), `xschem go_back`: level
0, not flagged, the cell's wires, the foreign file untouched (what G8 guarded).
Seen red on a build with the ownership comparison taken out of `level_backup_is_mine()` (`return
1;` in a scratch copy of the first cut, removed again): G8b was the ONE red row of the suite
there, `{1 1 0 1 13 0}` against `{1 1 0 0 11 1}` (the foreign file adopted: flagged, two wires
more, the file rewritten), and G8 stayed green, which is the reader's L1 (`rp/mut_1716.log`).

**The rows of this pass, and how each was red.** Two builds beside the copy, both suites run against
each with `XSCHEM=<binary> tests/headless/run_suites.sh --nogui <suite>`:

- **The first cut** (the copy's C with `descend_carry_check()` as the second reader read it,
  rebuilt in a scratch folder and removed again; `rp/first_*.log`). 1951 suite: 6 FAILED, 35
  passed: group S3 aborted at S3e (no short form to read), F3, F3b, F4, N6b, R2. 1952 suite: 5
  FAILED, 25 passed: W5, group W aborted at W6, U3, U4, U6. Green there, because the first cut
  already refused and these rows follow a way out or read the sheet and the files: R1, R3 to R6,
  F6, F6a, F6b, F8, U1, U2, U5, U7, U8.
- **The code before the round** (`base/`, as in the first pass; `rp/base_*.log`). 1951 suite: 26
  FAILED, 11 passed (R1, R2, R4, R5, R6 and F3b among them). 1952 suite: 27 FAILED, 3 passed (U1
  to U8 among them).
- The pixel rows P1 need a display and were not run against either older build; the first cut
  put the whole sentence in the status line (at the editor's own width: 94 characters of it, as
  the reader measured).
- Stalls on the way: the first cut of row U5 (File > Save in the folder that cannot be written)
  timed out on the display arm (`TIMEOUT ... (after 300s)`): the editor's alert box. The row now
  answers it. N6b in its first form went red on the new code (it read the verb in the status
  line, which now holds the short form).

**The last step.** After the last change to C, to the product's Tcl and to the suites; one suite
at a time; `rp/z_*.txt` (per suite `rp/z_<set>_<suite>.log`).

| suite | no display | display 1920x1080 | display 1366x768 |
|---|---|---|---|
| `test_descend_refused_without_autosave_1951` | ALL PASS (47 checks) | ALL PASS (51 checks) | ALL PASS (51 checks) |
| `test_autosave_write_checked_1952` | ALL PASS (34 checks) | ALL PASS (36 checks) | ALL PASS (36 checks) |
| `test_drag_abort_backup_1716` | ALL PASS (74 checks) | ALL PASS (112 checks) | not run |
| `test_backup_file` | ALL PASS | ALL PASS | not run |
| `test_ase_netlist_in_block_unsaved_1935` | ALL PASS (28 checks) | ALL PASS (32 checks) | not run |
| `test_walk_keeps_unsaved_edit_1936` | ALL PASS (110 checks) | ALL PASS (160 checks) | not run |
| `test_ase_netlist_refused_in_edited_block_1937` | ALL PASS (22 checks) | ALL PASS (25 checks) | not run |
| `test_ase_op_cards_on_edited_bench_1938` | ALL PASS (26 checks) | ALL PASS (28 checks) | not run |
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (48 checks) | ALL PASS (78 checks) | not run |
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) | not run |
| `test_untitled_autosave_1486` | ALL PASS (13 checks) | ALL PASS (13 checks) | not run |
| `test_netlist_holds_window_1924` | ALL PASS (17 checks) | ALL PASS (133 checks) | not run |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) | not run |
| `test_ase_core` | ALL PASS (696 checks) | not run | not run |
| `test_close_other_window_1720` | not run (it needs a display) | ALL PASS (137 checks) | not run |

Both new suites were run once more on the three arms after their last edit (the two ways out
through the menu entries' own procs): the same verdicts (`rp/y_*.txt`).

The fences, last, on the arm without a display: `test_issue_stamp` ALL PASS (102 checks);
`test_home_isolation` three times, ALL PASS (123 checks) each time (row H2b, red once for the
reader, was not red in any of the three, nor in a fourth run below); `test_startup_quiz` ALL PASS (353 checks);
`test_ase_saved_results_1705` ALL PASS (79 checks); `test_registered_banner_1626` ALL PASS (10
checks). The five fences were run once more after the suites' last edit, as the very last
step: the same five verdicts (`rp/x_fences.txt`). Not run again in this pass: the wider set of
suites that go down (first pass), and the full regression (the driver's).

## What the user saw and why

See the two issue files. In short: `descend_schematic()` and `descend_symbol()` left a sheet
flagged modified whatever `level_backup_is_mine()` answered, and `go_back()` read the autosave
file through `load_backup_as()`, which declines while the setting is off. With the setting off
no file was written (shape 3), an edit made while it was off was in no file (shape 2), a file
written before it was switched off was not read (shape 1), and a write that failed left an older
file that still counted as this window's (issue 1952).

## What changed

1. **The question before the sheet is left** (`descend_carry_check()`), asked by the titled forms
   of `descend_schematic()` and by `descend_symbol()` when the sheet is flagged modified:
   - autosave on, no file or this window's file: the file is written afresh and the write is
     checked; a failed write refuses (`autosave-write-failed`);
   - autosave on, a file this window did not write beside the cell: refuses
     (`foreign-autosave-file`); nothing is written;
   - autosave off, this window's file holds the sheet (not ahead of it): goes down, writes nothing;
   - autosave off, otherwise: refuses (`unsaved-not-carried`).
   The whole sentence goes to the Command window (`ciw_echo ... error`) and to
   `::descend_refused_msg`; the status line (`descend_set_error()`) gets a short form with the way
   out first, also in `::descend_refused_brief` (repair pass). No box.
2. **The way up** (`go_back()`) reads a file the descend noted as this window's whatever the
   setting says.
3. **The flag** `xctx->backup_ahead`, `xschem get backup_ahead`.

### How a hand is told from a script ("or asks", 1952)

It is not: nobody is asked. The refusal is a sentence and the command's answer `0`, so nothing can
block. Fenced by row Q1 (the answer comes back under a script) and Q2 (display arm: the list of
windows and the grab are the same before and after the refusal) of
`test_autosave_write_checked_1952`. The box is listed under the user's decisions.

### Every caller, and what each does now

`descend_schematic()`:
- `callback()` and the right-click menu's handler in `src/callback.c` (`descend_schematic(0, 1, 1,
  1)`, three sites: the `e` key of the key handler, and the two descend entries of the right-click
  menu): asked. Ctrl-x in the user's profile ends in the same function (measured: `d_3`).
- `xschem descend [-fallback] [-inst <name>] [n] [flags]` (`xschem()`): asked when `flags` has bit
  1 and not bit 8, which is the default. So: typed in the Command window, the toolbar's Push
  schematic, `hi_descend_finish` (the `e` key and Edit > Push schematic, through the descend
  dialog's logic), `open_sub_schematic` (in the NEW window or tab, on the sheet that window
  holds), `descend_hierarchy`, `wviewer::hier_walk` and `ase::ui::var_find_walk` (the Waveform
  Viewer's and ASE-L's "go to this sheet"): asked; refused, they report their own "not opened".
- `op_annot`'s walk (`xschem descend $n 2`), `hier_traversal` (`xschem descend 1 6`): NOT asked,
  as before; they have `quiet_walk_refusal`.
- `ase::hier_redescend` (`... 9`): NOT asked, as before; `ase::with_design_current` has its gate.

`descend_symbol()`: `src/callback.c` (two sites: the `i` key, the right-click entry), `xschem descend_symbol`
(toolbar, Edit > Push symbol, `hi_descend_finish` for a symbol view): asked, except for an
embedded symbol (its own save question, as before).

`go_back()`: every caller (`xschem go_back [n]`, Ctrl-e, BackSpace, the trips) now reads a level
noted as carried from this window's file with the autosave off too. A trip that parks the
autosave at 0 does so only when no level on its way is noted (`ase::with_design_current`:
`!$carry && $heldsheet eq {}`; `op_annot::_park_backup`: the sheet not modified), so the trips read
what they read before; the family suites below say so.

`load_backup_as()`: `xschem load_backup` (`ase::with_design_current`, `quiet_walk_back`,
`newwin_restore_unsaved`, crash recovery): unchanged, still declines with the autosave off.

`write_backup()`: `set_modify()`, `xschem backup write`, `descend_carry_check()`: same answer.

## The rows, and how each was seen red

The code before the cure was built beside the copy
(`/home/analog/gbs15/R6/D/base/src/xschem`: `src/` of the copy with `save.c`, `actions.c`,
`scheduler.c`, `xschem.h`, `ase.tcl` from `git show HEAD:`), and both suites were run against it
with `XSCHEM=<that binary> tests/headless/run_suites.sh --nogui <suite>`:

- `test_descend_refused_without_autosave_1951`: 25 rows red on the old code
  (`logs/1951_base_nogui.log`): S3a S3b S3d S3e S3f S3g and the group's abort at the Save (the
  window was in the block), S1a S1c S1d and its abort, S2a S2b, F1 F2 F3 F4 F5 F6 F7 and its
  abort, N6 N6b N7 N8. Green there, as controls: S3c, S1b, N1, N2, N3, N4, N5, N9, N10, E1 (what must
  go on as before).
- `test_autosave_write_checked_1952`: 22 rows red on the old code (`logs/1952_base_nogui.log`):
  W1 to W9a and the group's abort, D1 D2 D3, A1 to A6, Q1, K3 K4. Green there: K1, K2, E1.
- The display-only rows C1, C2 (1951) and Q2 (1952) were not run against the old binary.
- Changed rows of existing suites: **G8/G8n of `test_drag_abort_backup_1716`** (the card
  `descend-foreign-autosave-file`: it asked for the edit gone; now refused, edit and file kept)
  and **the control of S4 of `test_ase_netlist_refused_in_edited_block_1937`** (it measured "the
  way up alone reads the saved sheet with the autosave off": `{1 0}`; now `{0 1}`, the edit kept).
  Both went red on the new code before they were changed (`logs/family_nogui.txt`, first run of
  1937: `1 FAILED`; G8 was changed before its first run).

## What was run in the first pass, both arms (`run_suites.sh`, private Xvfb, 1920x1080, openbox)

(The last step of the repair pass is in its own section above; the numbers below are the first
pass's and are kept for the record.)

Verdict lines in `logs/family_nogui.txt` and `logs/family_disp.txt` (per suite: `logs/fam_<arm>_<suite>.log`).

Last pass, after the last build (the fences last):

| suite | no display | display |
|---|---|---|
| `test_descend_refused_without_autosave_1951` | ALL PASS (38 checks), 2 `skip:` | ALL PASS (40 checks) |
| `test_autosave_write_checked_1952` | ALL PASS (25 checks), 1 `skip:` | ALL PASS (26 checks) |
| `test_drag_abort_backup_1716` | ALL PASS (73 checks) | ALL PASS (111 checks) |
| `test_ase_netlist_refused_in_edited_block_1937` | ALL PASS (22 checks) | ALL PASS (25 checks), on the build before |
| `test_issue_stamp` | ALL PASS (102 checks) | not run |
| `test_home_isolation` | ALL PASS (123 checks) | not run |
| `test_startup_quiz` | ALL PASS (353 checks) | not run |
| `test_ase_saved_results_1705` | ALL PASS (79 checks) | not run |
| `test_registered_banner_1626` | ALL PASS (10 checks) | not run |

The family, on the build before the sentences' last wording (the C logic the same):

| suite | no display | display |
|---|---|---|
| `test_backup_file` | ALL PASS | ALL PASS |
| `test_ase_netlist_in_block_unsaved_1935` | ALL PASS (28 checks) | ALL PASS (32 checks) |
| `test_walk_keeps_unsaved_edit_1936` | ALL PASS (110 checks) | ALL PASS (160 checks) |
| `test_ase_op_cards_on_edited_bench_1938` | ALL PASS (26 checks) | ALL PASS (28 checks) |
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (48 checks) | ALL PASS (78 checks) |
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) |
| `test_untitled_autosave_1486` | ALL PASS (13 checks) | ALL PASS (13 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (17 checks) | ALL PASS (133 checks) |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) |
| `test_close_other_window_1720` | SKIP (no X) | ALL PASS (137 checks) |
| `test_no_untitled_litter`, `test_paste_modify_flag_0244`, `test_shape_draw_gate`, `test_ase_core`, `test_opa_engine` | ALL PASS | not run |
| `test_fluid_editing`, `test_ase_window` | not run | ALL PASS (28 checks), ALL PASS (392 checks) |

One stall on the way: the first cut of row K1 of the 1952 suite timed out on the display arm
(`TIMEOUT ... (after 200s)`): its own fixture (a folder read as a sheet puts up a box). The row
now removes the folder first. No suite of the family went red for the cure except the two rows
named above, which measured the old behaviour.

**Every other suite that goes down** (a grep over `tests/headless/test_*.tcl` for `xschem
descend`, `descend_symbol`, `hi_descend`, `descend_hierarchy`), one at a time, after the last
build: on the arm without a display 60 pass, none fails or times out, and 13 give no verdict
there (7 skip themselves for want of a display, 6 print no banner). Those 13 on the display arm:
9 pass; 4 print no banner on either arm (`test_hi_descend`, `test_context_menu_descend_refusal_0249`,
`test_context_menu_log`, `test_cadence_descend_newwin_ro`: none of them is registered in
`tests/run_regression.tcl`). Those 4 were run through `gated_xschem.sh` against the new and the
old binary: the same exit code, line count and pass/fail lines in both (`logs/unreg_*`).
The lists: `logs/family_nogui.txt` from the line `every other suite`, `logs/family_disp.txt`
from the line `the 13 suites`.

Not run: the full regression (the driver's), and the suites that do not go down.

## In the user's form (their start line, a copy of their settings, keys and clicks generated)

`start.sh`, `P2.tcl` (the fifth round's look steps, pointed at this copy), `P4.tcl`; logs
`logs/d_*.log`, pictures `logs/d3_refused_1920.png`, `logs/d3_refused_1366.png`.

- Shape 3 (`d_3`): `set autosave_backup 0` typed, click `V4`, Delete, click `x1`, Ctrl-x: the
  bench stays, `tb_bandgap.sch*`, no autosave file, no dialog; the Command window gets the
  sentence as an error line. (First cut: the status line showed the whole sentence up to the
  window's edge; that held both ways out only in the rehearsal's 1500-pixel window, and at the
  editor's own width it ended `File > Sa`, as the second reader measured. The status line now
  has the short form: see the repair pass.)
- Way out 1 (`d_3s`): File > Save, Ctrl-x goes down, Ctrl-e: the bench without `V4`, no `*`.
- Way out 2 (`d_3a`): `set autosave_backup 1` typed, Ctrl-x goes down (the file written, without
  `V4`), Ctrl-e: without `V4`, with `*`; File > Save writes it and the file is gone.
- Shape 1 (`d_1`): Ctrl-e with the autosave off: without `V4`, with `*`; the autosave file's
  time is the same before and after (nothing written).
- Shape 2 (`d_2`): the file at Ctrl-x holds neither `V4` nor `V5`; Ctrl-e: both gone, `*`.
- The other doors from the edited bench with the autosave off (`d_doors`, `d_dialog`):
  - Ctrl-x: refused (above). `xschem descend` typed in the Command window: refused, `0`, the
    sentence in the Command window.
  - `e` and Edit > Push schematic open the descend dialog (`Descend into x1`). OK with `Current
    window`: refused; the Command window holds our sentence and then the dialog's own line
    `hi_descend: cannot descend into x1 (unsaved-not-carried)`.
  - The dialog with `New tab` and with `New window`: a new tab or window opens on the block; the
    first tab keeps the bench with its edit and its `*` (the new one reads the saved bench above
    the block: it is a second view, nothing leaves the first). As before the cure.
  - Edit > Push symbol: refused, the sentence starts `Descend symbol: not going down.`
  - `V1` and `x1` selected, Ctrl-x: nothing happens, as before (the first selected instance is the
    source, which is not a block).
  - In the user's profile `i` opens Create Instance and Alt-e says `already at top level`: they
    are not ways down there.
  - A double click was not tried.
- With the autosave on again (the second way out): Ctrl-x into `x1`, Ctrl-x into the block inside
  it, Ctrl-e, Ctrl-e: the bench without `V4`, with its `*`. `u` three times and `U` three times
  after that change nothing (the way up clears the undo list, as before the cure: issue 1935,
  Limits).
- The dialog with `New tab` while the autosave is on opens the block in a new tab; closing that
  tab from a script then waits on the close question of issue 1720 (the bench above it holds
  unsaved edits), which stopped the probe there. Edit > Push symbol with the autosave on was
  therefore not driven in the user's form; row N7 of the suite covers it.
- Not tried: a read-only bench with an edit made before it was made read-only; a run under way;
  a state loaded from an older file (nothing stored is read differently).

## What changed that nobody asked for

1. The doors that use the titled form are refused too (list above): the descend dialog, the
   toolbar, "go to this sheet" of the Waveform Viewer and of ASE-L's Find, `descend_hierarchy`.
2. With the autosave on, every user's way down from an edited sheet writes the autosave file
   once more (the same bytes when the last edit was written; its time changes).
3. A sheet flagged modified by something other than an edit of the user (a tidy-up at load)
   counts as edited: with the autosave off it is refused, with it on its file is written at the
   way down where none was before.
4. After the way up of shape 1 the window owns the file again, so a later No at a close removes it.
5. `xschem descend` reads a new bit (8) in its last word; `xschem get backup_ahead`;
   `::descend_refused_msg`.
6. The foreign-file refusal also fires for a file another WINDOW of this session wrote.

## Decisions that are the user's

They are written as Open entries in the two issue files; none is built.

1. **No box** (1952's "or asks"): a refusal with a sentence. The other: a box with `Save and go
   down` / `Cancel` where a hand is there (issue 1952, Open 1).
2. **Should this session stop writing over an autosave file it did not write**, at the price of
   having no autosave of its own until it is saved (issue 1951, Open 1; the reader's M3).
3. **ASE-L's own way home is not asked** (the reader's H1; issue 1952, Limits and Open 2): left,
   with what it takes.
4. **Closing the window from inside a block with the autosave off closes with no question**
   (issue 1951, Open 4; run by the second reader, the same before the round).
5. **ASE-L's sentence** "any way up reads it from its saved file" (`ase::with_design_current`) is
   stricter than the truth now; the driver corrects its words at the join (issue 1951, Open 5).
6. **The Command window is not raised** by a refusal (issue 1951, Open 6), **nothing shows "ahead
   of its file"** before the way down is tried, and a failed write can leave a cut file (issue
   1952, Open 3 and 4).
7. Whether the sentence about another session's file should name a save here at all (issue 1951,
   Open 7).

## New defects met beside the item (not cured)

- With a FOLDER standing where a sheet's autosave file should be, a way back up that reads the
  level from "its file" reads the folder as a sheet and, on a display, puts up a box (met while
  writing row K1: `xschem descend 1 2`, then `xschem go_back 2`). The same on the old code. Only a
  quiet walk can get there now (the user's own way down is refused first).
- At 1366x768 the rehearsal's own fixed window size (`wm geometry . 1500x900`) puts the status
  line below the screen; not the product's doing. The product's own size was measured in the
  repair pass (1110 pixels wide on both screens).
- On a display, File > Save on a sheet whose file cannot be written puts up the editor's alert
  (`file opening for write failed!`); a suite that saves there stalls unless it answers the box
  (the first cut of row U5 timed out on the display arm; it now answers it with a bound).

Older defects the second reader met, named here for the driver and not cured (its report has the
logs): one `U` more than there is to redo, with a block selected, adds a wire; on the start line
a newer autosave file of an earlier session is not offered and the first edit replaces it; with
no file writable at all (a file size limit on the editor's process) the next click empties the
sheet; after ASE-L's trip with a read-only autosave file the bench comes back read-only.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/descend_hierarchy_in_memory.md
 M doc/xschem_man/developer_info.html
 M src/actions.c
 M src/ase.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_ase_netlist_refused_in_edited_block_1937.tcl
 M tests/headless/test_drag_abort_backup_1716.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1951-with-the-autosave-off-the-way-down-from-an-edited-sheet-is-refused-and-names-the-two-ways-out.md
?? doc/claude/issues/1952-the-way-down-writes-the-autosave-file-and-checks-it-and-the-editor-remembers-a-sheet-that-is-ahead-of-its-file.md
?? doc/claude/left_1915_batch/receipts/R6-D-fix.md
?? tests/headless/test_autosave_write_checked_1952.tcl
?? tests/headless/test_descend_refused_without_autosave_1951.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.)
`src/Makefile.in` is not touched; no new source file. The copy's `src/xschem` is built from this
state. The bench of the tree used by the rehearsal is as committed and no autosave file is
left beside it (`git status --short sky130A` is empty).

## What is left

- **Built and measured**: the three refusals, each with a short form in the status line that fits
  the editor's own window and the whole sentence in the Command window; the ways out named per
  case and each followed; the two corrections; the flag; both suites on both arms and at
  1366x768, registered.
- **Not built**: ASE-L's own way home (the reader's H1): left, see the repair pass; a box; the
  close from inside a block; anything that raises the Command window.
- **Not followed on the bandgap bench with keys and the menus**: the ways out of the read-only
  sheet and of the folder that cannot be written were followed on the suites' fixture, through
  the procs and commands the menu entries run (see the repair pass, point 2); File > Save as's
  file dialog was not driven. The autosave-off refusal and its two ways out were driven with
  keys and menus on the bandgap bench in the first pass; the short form was not driven again
  there.
- **Not measured**: a disk that fills (issue 1952, Limits).
- **For the join**: `src/ase.tcl` changes one word in `ase::hier_redescend`; `go_back()`,
  `descend_schematic()` and `set_modify()` in `src/actions.c` are touched (item O changes the OP
  annotation check at the way up: not the same lines, the same file). The repair pass touched
  `descend_carry_check()` alone in C.
- The unrepaired build used for the red runs is kept at `/home/analog/gbs15/R6/D/base/` for the
  second reader; remove it when the item is closed.
