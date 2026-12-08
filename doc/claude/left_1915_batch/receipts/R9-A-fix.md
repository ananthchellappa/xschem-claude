# R9-A: the autosave file and the hidden file of a save: the cell's bits, no link followed, gone after a Save as, sentences that name the cause that holds; `xschem save` answers a script (issues 1990, 1991, 1992, 1993)

Ninth round, item A, 8 December 2026 (11:11 to 12:21). Copy `/home/analog/g9a` at `bf872871b`,
nothing committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R9/A/`. All four numbers
are used. A second reader read the first pass, and a repair pass followed: the last section,
`## Repair pass`, is the last state.

## The procs and C functions changed or added, by full name

C, `src/save.c`:
- `part_open_new()` NEW (static): makes the hidden file new (what stands under the name is
  removed, then `open` with `O_CREAT|O_EXCL|O_NOFOLLOW`); `priv` 1 makes it the owner's alone.
  Holds the suites' stand-in for a disk that fills (`::part_file_full_for_test`).
- `part_is_ours()` NEW (static): is the hidden name still the file `part_open_new()` made.
- type `Part_id` NEW; field `id` NEW in `Beside_write`.
- prototypes of `lstat`, `fchmod`, `fchown` NEW at the head of the file (the feature set the
  file is compiled with declares none of them).
- `backup_last_write_why()` NEW, `backup_last_write_sys()` NEW, `backup_failed()` NEW (static),
  `backup_why_of()` NEW (static): the measured cause of an autosave write that failed.
- `write_backup()` changed: the cell's bits on the hidden file and on a file written in place;
  the hidden file through `part_open_new()` and `part_is_ours()`; every way out that fails notes
  its cause. What is written, when, and which file is this window's are as before.
- `beside_open()` changed: the hidden file through `part_open_new()`; its group and bits are
  asked and given through the descriptor (`fstat`, `fchown`, `fchmod`), no longer through the name.
- `beside_close()` changed: `part_is_ours()` before the hidden file is read back, given its last
  bits or renamed.
- `save_schematic()` changed: after a Save as that worked, `remove_backup_file_if_owned()` for
  the old place's autosave file.
- `descend_carry_check()` changed: one condition (a file that cannot be written and that another
  window or tab of this session holds goes to the branch of a write that fails).

C, `src/actions.c`: `set_modify()` changed (hands the cause to Tcl in `::autosave_failed_why` and
`::autosave_failed_sys`); `saveas()` changed (answers `int`: 1 written, 0 not).
C, `src/scheduler.c`: `xschem_cmds_s()` changed (the `save` and the `saveas` arm answer 1 or 0).
C, `src/xschem.h`: the declarations of `saveas()`, `backup_last_write_why()`,
`backup_last_write_sys()`.

Tcl, `src/xschem.tcl`: `autosave_failed_words` changed (two optional arguments, four causes),
`autosave_failed_short` NEW, `autosave_failed_say` changed (reads the two variables; its one
argument is as it was).
Tcl, `src/action_registry.tcl`: `menu_action_logged` changed (the 1 or 0 of a save pick is not
mirrored into the Command window).
`src/startup_quiz_bank.tcl`: five questions added after `autosave-failed-says-once`.

Suites: four new, registered in `hcases` and `dcases` before `test_no_untitled_litter`
(`test_autosave_mode_and_new_hidden_file_1990`, `test_save_as_removes_old_autosave_1991`,
`test_autosave_sentence_names_the_cause_1992`, `test_xschem_save_answers_1993`). Changed:
`test_save_written_beside_and_renamed_1974`, `test_other_writes_say_it_1975`,
`test_quit_asks_first_1978` (the stand-in), `test_backup_file` (one row).

## What is built

Each card's "Today" was measured first on the unrepaired code (`/home/analog/gopw`, the same
commit): `p1.tcl`, `p1-before.log` against `p1-after.log`. All six held.

| card | today, measured | now |
|---|---|---|
| mode | cells of mode 600, 640, 664, 755: the autosave file 644 every time | the cell's bits (600, 640, 664, 755) |
| link | a link under the hidden name of a save: the file it led to held the sheet, the cell was a link; the same for the autosave file's hidden name | that file byte for byte as it was; the cell and the autosave file are plain files |
| Save as | the old place's autosave file stayed (also a symbol, one level down, `untitled~.sch`) | gone, when this window's own |
| sentence | a read-only autosave file: `(the disk is full, or the folder takes no file)` | `... could not be written: tb~.sch in <folder> is read-only. ...` |
| doors | `Not going down: save the other session and Reload here, or close it and Save here.` | `Not going down: File > Save first (autosave file not writable).` |
| `xschem save` | no display: the netlist folder's name after a save that worked, the alert's words after one that failed; a display: nothing | 1 or 0 |

**Issue 1990, the mode.** In `write_backup()`: when a plain file stands under the cell's name,
the hidden file is made 0600, gets `(cell bits & 0777) | owner read and write` through its
descriptor before a byte is written, and keeps them through the rename. A cell of mode 444 (made
editable): 644, so that the next edit can write it. No cell file: the bits any new file gets.
Owner and group untouched. Written in place: the bits where the file is the user's own.

**Issue 1990, the link.** `part_open_new()` for the save (`beside_open()`: File > Save, Save as,
Make schematic from symbol, the schematic made from a selection) and for the autosave file
(`write_backup()`). The name carries this process' number, so removing what stands there
keeps issue 1958's rule; a hidden file of a process that lives is left (row L4). A folder
there: refused as a file that cannot be made, nothing removed (row L5).
**The cell itself a symbolic link:** not touched; issue 1974 keeps the link and writes beside
the file it leads to (rows P1, P2, P2b of its suite pass).

**The stand-in.** Not four checks but eleven places in three suites planted a link to
`/dev/full` under a hidden name (rows F1 to F5, T1, P3b, P6b, D1, E1, E2, E5 of the suite of
issue 1974; M2, M3 of 1975; J3a, J3b of 1978), two a link that leads to itself (F3b, E4), and
one a link to a scratch file to read the hidden file's bits (P3c). They now use:
`set ::part_file_full_for_test <the hidden file's name>`, which `part_open_new()` answers by
turning that one file's descriptor to `/dev/full`, once: the flush fails with "no space" at the
same call. F3b and E4: a folder under the hidden name (the open answers "File exists"). P3c: a
read trace on the stand-in's variable reads the file's bits at the moment it is made.

**Issue 1991.** In `save_schematic()`, after the file is written and only when the name
changed: `remove_backup_file_if_owned()` (issue 1980's test, not a second one).

**Issue 1992.** `write_backup()` notes `file`, `folder`, `full` or `other` and the errno at the
call that failed; `autosave_failed_words` words it. The errno of a write inside the sheet's
writing is taken only when it says "no space" or a quota (another call may have set it since);
the flush and the close are asked right away; a cause that is not known is not said. The doors: in `descend_carry_check()` a
file that is not this window's is taken for another session's unless it cannot be written and
another window or tab of this session holds it (`backup_claimed_elsewhere()`); that case takes
the existing refusal of a write that failed, whose words already name the file and File > Save.

**Issue 1993.** `xschem save`: 1 when `save()` answered 1 (written, or nothing to write), else
0. `xschem saveas`: what `saveas()` answers. A read-only sheet raises as before.
Callers that read the answer today: none in `src/*.tcl`; in `tests/` only `catch {xschem save}
r` forms that read whether it raised (the suites of 1950, 1954, 1959, 1960, `test_readonly`,
`test_save_reload_copy_selflog`): all pass. Siblings: `xschem saveas` cured (same cause); a
symbol's save is the same command; `make_sch`, `make_sch_from_sel`, `make_symbol`, `copy`, `cut`
answer what they answered (listed in the issue file).

### Rows, and how each was seen red

Red = the suite run with `XSCHEM=/home/analog/gopw/src/xschem` (the unrepaired binary and its
Tcl), no display; logs `red-*.log`.

- 1990 (24 checks): red M1-0600, M1-0640, M1-0664, M1-0755, M2, M3, M4, M10, L1, L2, L3 (and
  group S, whose stand-in is not there, and the fixture's closing row E2, which finds the
  bench's file changed by what the link did). Guards, green before and after: M5 to M9, L4, L5.
  L6 and L7 (the hidden name swapped for a link while the sheet is written, by a trace on the
  variable the product asks right after it has made the file) were added last and were not run
  on the code before: its hidden file is not asked about, so the swap cannot be staged there.
  They were seen red on mutant 4.
  L4 and L5 cannot be red on the code before; M2 was also seen red on mutant 2 below, L1 L2 L3
  L5 on mutant 1.
- 1991 (12 checks, 13 with a display): red A1, A2, A3, A5, A6. Guards K1 to K4: K2 and K4 seen
  red on mutant 3.
- 1992 (20 checks): red W1, W2, W4, W4b, W5, W7, D1, D3. Guards: W3, W3a, W3b, W6 (the ways
  out), D2, D4, D5, D8, D6, D7. W4b (a sheet of more than 200 000 bytes on the stand-in) is red
  there only because the stand-in is not there; it guards the rule of which errno is taken.
- 1993 (17 checks): red S1 to S7, A1 to A3, group C, on both arms (`red-*-gui.log` too). S8
  is a guard. G1 and G2 (the File menu tells the Command window no 1) are green on the code
  before as well, measured on both arms: nothing was answered there.

Mutants of my own copy, each built, run and taken out again (`mut/`; `save.c` compared equal to
the saved copy afterwards):
1. every write in place (the cures of 1958 and 1974 off): the stand-in's rows red again:
   E1 E4 E5 F1 F2 F3b F4 F4b F5 P3b P3c P6b P7 T1 of 1974; M2 of 1975; group J of 1978;
   L1 L2 L3 L5 M2 of 1990.
2. the hidden file made with the bits any new file gets: P3c of 1974 and M2 of 1990 red.
3. the Save as removes the old place's file whoever wrote it: K2 and K4 of 1991 red.
4. `part_is_ours()` answers yes always: L6 and L7 of 1990 red. L6 got `{1 00644 link 0 0 0 0 0
   {}}`: the file the link leads to had taken the cell's bits, the link stood in the cell's
   place, and the save was called good. L7: the autosave file was the link.

### A really full file system

`full/run.sh` (a small tmpfs inside `unshare -Urm`, the method of the seventh round), both
kinds: no room for a byte (`bytes.log`) and no room for a name (`names.log`). Both: the edit
makes no autosave file and leaves no hidden file; the sentence reads `... could not be written
in <folder>: the disk is full, or a quota stops the write. ...`; `xschem save` answers 0, the
cell is byte for byte as it was, the `*` stays; `xschem saveas` into a place with room answers
1; with room again `xschem save` answers 1.

### In the user's form (`reh/`: the start line, a copy of the settings, the Tip of the day on)

At 1920x1080 and at 1366x768, devices deleted with a click and the Delete key, menus invoked by
label. The last state of the code and of the words: `logs/f1_1366.txt`, `logs/f2_1366.txt`
(1366x768, the whole item and the second start). Before the second way out of the read-only
sentence was reworded, with the same outcomes otherwise: `logs/a1_1920.steps0to3.txt`,
`logs/a3_1920.txt`, `logs/a2_1920.txt` (1920x1080), `logs/a1_1366.txt`, `logs/a2_1366.txt`.
- the bench made mode 600, V4 deleted: `tb_bandgap~.sch 00600`;
- the autosave file made read-only, V5 deleted: the Command window's sentence names
  `tb_bandgap~.sch ... is read-only`; status line `Autosave file is read-only: File > Save.`;
  the next edit says nothing more; File > Save: saved, the file gone; the next edit has a new
  autosave file of mode 600;
- read-only again, x1 clicked, key `e`, the form `Descend into x1` (New tab and OK in view on
  both screens), `New tab`, OK: the box `Already open` (OK), then the refusal: status line `Not
  going down: File > Save first (autosave file not writable).`, the Command window names the
  file, no word of another session, one tab, the bench as it was;
- File > `Open selected schematic in new window`: the same box, the same refusal;
- File > Save, then the form's `New tab` again: a second tab on `bandgap.sch`;
- V1 deleted, File > Save as through the form (Save and Cancel in view on both screens),
  Library `sky130_tests`, a new cell: saved; nothing beside the old cell;
- a second start by the start line on the same home: no box `Recover unsaved changes?`.
  The same two steps on the unrepaired code (`logs/b3_1920.txt`, `logs/b2_1920.txt`): the file
  stays, and the second start shows that box.

The ways out the sentences name, followed right after the failure: File > Save (rows W3, D5,
and above); "make that file writable, and the next edit writes it" (row W3b); "make that file
and its folder writable, then go down again" at the door (row D8); File > Save for a folder
that takes no file (row W6, the cell's own file writable).

### States beside the item that were tried

- a block one level down: Save as there removes the block's old file, the bench's stays and the
  way up reads it (rows A3, A4);
- a second tab on the same bench: its file stays at a Save as in the first (row K4, display);
- another session's file: left at a Save as (K2); still refused in the words about another
  session at the way down, writable or read-only (D6, D7);
- the autosave off: `write_backup()` returns before anything of this, as before;
- a read-only sheet: `xschem save` raises as before (S8); a cell of mode 444 made editable (M7, M8);
- a sheet of a folder that takes no file (W5, W6); a really full file system (above);
- no display: every suite on the `--nogui` arm; the Command window's sentence goes to the
  terminal there, as before;
- an autosave file written before this change (mode 644 beside a cell of mode 600): read as
  before, and written in place with the cell's bits at the next edit (M10);
- something in hand: nothing here writes or reads the sheet at a new moment (the removal at a
  Save as is a delete after the save);
- ASE-L windows, a campaign, `Re-run Point`: nothing of this item is said or written there.

## Gaps I know of

- **The status line at the user's saved window size.** In the user's form the main window
  opens 1307x1040; its status line is 10 px below the screen edge at 1920x1080 and 322 px below
  it at 1366x768 (measured in every step of `reh/logs/a1_*.txt`). Both short forms of this item
  are said there. The whole sentences are in the Command window. It is the subject of the card
  `status-line-below-the-screen-edge-at-the-saved-window-size`, which the user left.
- **The family was not run whole.** 47 suites on both arms (list: `fam/list.txt`), chosen as
  the suites that drive a Save as with an autosave file, read the save's answer, or the
  sentences of the way down. 162 suite files mention one of those words; the others were not
  run (the ASE-L, Waveform Viewer and Calculator suites among them).
- **The link under the autosave file's own name** is still followed by a write in place (issue
  1990, Limits and Open 4). Read, with a probe named there; not driven.
- **A swap in the instant between the check and the putting in place** (issue 1990, Limits).
- **When `part_is_ours()` says no at a save**, the alert is the one of a write that failed and
  names a full disk; that cause does not hold there. The alerts of a save were left by the
  user's answer on `failed-write-alerts-name-two-causes-and-cannot-tell-which`.
- **The first try of the rehearsal's door step was wrong and is not quoted**: its timer pressed
  the form's OK before `New tab` (the way down in the same window), and its second start read a
  home the Save as step had not reached (`logs/*.first-try.txt`). The detector of the second
  start was then tried on a known positive (the unrepaired code).
- **Windows**: `part_open_new()` falls back to the plain open there; not built or run.

## Findings

### F1 (beside the item, not cured): two tabs of one session, the file writable but not the tab's own
An edit made in a second tab while the autosave is off, the autosave on again, the way down
from that tab: refused in the words about another xschem session; it is another tab. Read in
`descend_carry_check()`, not driven. Issue 1992, Open 3.

### F2 (beside the item, not cured): the way down's own refusal does not take the measured cause
`descend_carry_check()` words a failed write from the cell's file and folder (`autosave file
not writable`, `make that file and its folder writable`), also on a full disk. The cause is now
at hand (`backup_last_write_why()`). Issue 1992, Open 4.

### F3 (existing, seen while rehearsing): at the doors the box `Already open` comes before a refusal
The box is asked and answered OK, and then the way down is refused (both doors, both screens).
`descend_sure_refusal` is sure only for a block or a file that is not there.

### F4 (existing, seen while rehearsing): File > `Open selected schematic in new window` leaves a `0` in the Command window after a refusal
The menu mirrors what `open_sub_schematic` answers (`reh/logs/a1_1920.steps0to3.txt`, step 3).

## What the driver must decide

1. **The stand-in is a door in the product** (`::part_file_full_for_test` in `part_open_new()`),
   because a link can no longer stand in and a suite cannot mount a file system from inside the
   editor. Alternative: take those rows to a namespace run outside the regression.
2. **Decisions that are the user's** (each in its issue file's Open list): a cell of mode 444
   gets 644; the umask is not asked; execute bits are copied; `untitled~.sch` goes at a Save
   as; an unedited sheet answers 1; a read-only sheet still raises; the File menu shows no 1.
3. **What changed that nobody asked for** (measured against the code before):
   - a link that leads to itself under the hidden name used to refuse the save; it is removed
     now and the save is made;
   - an earlier session's autosave file that an edit takes over gets the cell's bits;
   - the words of the autosave sentence changed for every cause, not only for the read-only
     file, and the short form differs for a folder and for another cause;
   - `xschem save` typed in the Command window shows 1 or 0;
   - a pick of File > Save whose save fails told the Command window its sentence twice (once
     as the sentence, once as what the command had left as its answer); it tells it once
     (`p3-before.log`, `p3-after.log`). A pick that saves tells it nothing, before and after.
4. **`src/startup_quiz_bank.tcl`:** five questions under four new topics (`File permissions`,
   `Save as`, `Read-only files` twice, `Scripts`); `Autosave` and `Files` are full. No question
   for the link: a designer does not see it.
5. **`test_backup_file`:** one row read the autosave file after a Save as; it reads it before
   now, and a row checks that the file is gone after.

## What ran, with the verdict lines

The last run, on the last state (after the last change to the code and to the sentences),
one suite at a time, `run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, the display
arm first (private Xvfb, 1920x1080, openbox), then `--nogui` with the fences at the very end
(`fam/verdict-last-gui.txt`, `fam/verdict-last-nogui.txt`):

| suite | with a display | without a display |
|---|---|---|
| `test_autosave_mode_and_new_hidden_file_1990` | PASS: ALL PASS (22 checks) | PASS: ALL PASS (22 checks) |
| `test_save_as_removes_old_autosave_1991` | PASS: ALL PASS (13 checks) | PASS: ALL PASS (12 checks) |
| `test_autosave_sentence_names_the_cause_1992` | PASS: ALL PASS (20 checks) | PASS: ALL PASS (20 checks) |
| `test_xschem_save_answers_1993` | PASS: ALL PASS (17 checks) | PASS: ALL PASS (17 checks) |
| `test_save_written_beside_and_renamed_1974` | PASS: ALL PASS (46 checks) | PASS: ALL PASS (38 checks) |
| `test_other_writes_say_it_1975` | PASS: ALL PASS (18 checks) | PASS: ALL PASS (16 checks) |
| `test_quit_asks_first_1978` | PASS: ALL PASS (38 checks) | PASS: ALL PASS (23 checks) |
| `test_backup_file` | PASS: ALL PASS | PASS: ALL PASS |
| `test_autosave_written_beside_and_renamed_1958` | PASS: ALL PASS (21 checks) | PASS: ALL PASS (21 checks) |
| `test_autosave_write_checked_1952` | PASS: ALL PASS (36 checks) | PASS: ALL PASS (34 checks) |
| `test_save_unwritable_says_1960` | PASS: ALL PASS (18 checks) | PASS: ALL PASS (10 checks) |
| `test_undo_snapshot_checked_1973` | PASS: ALL PASS (29 checks) | PASS: ALL PASS (24 checks) |
| `test_discard_removes_autosave_1980` | PASS: ALL PASS (41 checks) | PASS: ALL PASS (17 checks) |
| `test_way_down_refused_stays_1982` | PASS: ALL PASS (48 checks) | PASS: ALL PASS (41 checks) |
| `test_more_sentences_in_status_line_1988` | PASS: ALL PASS | PASS: ALL PASS |
| `test_fluid_capture_1817` | PASS: ALL PASS | PASS: ALL PASS |
| `test_ase_simchoice_1395` | PASS: ALL PASS (31 checks) | PASS: ALL PASS (31 checks) |
| `test_issue_stamp` | PASS: ALL PASS (102 checks) | PASS: ALL PASS (102 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) |
| `test_startup_quiz` | PASS: ALL PASS (545 checks) | PASS: ALL PASS (460 checks) |
| `test_ase_saved_results_1705` | PASS: ALL PASS (92 checks) | PASS: ALL PASS (79 checks) |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |

22 of 22 on each arm. No suite timed out; none was rerun. After it rows L6 and L7 were added to
`test_autosave_mode_and_new_hidden_file_1990` (24 checks, PASS on both arms, `final-*.log`),
and one line was added to
`test_autosave_sentence_names_the_cause_1992` (the fixture's folder is made writable again
after group W whatever a row left); that suite was run again on both arms (20 checks, PASS
twice), and `test_issue_stamp`, `test_registered_banner_1626`, `test_home_isolation` once more
without a display (PASS).

Before it, on an earlier state of this pass (before the second way out of the read-only
sentence was reworded, before the rule of which errno is taken, before rows W3a, W3b, W4b and
D8): 47 suites on both arms (`fam/list.txt`, `fam/verdict-nogui.txt`, `fam/verdict-gui.txt`):
47 of 47 with a display; 45 of 47 without, the other two skip themselves there
(`test_close_other_window_1720`, `test_selflog_output`: `SKIP`, nothing ran). No red.
`test_autosave_sentence_names_the_cause_1992` and `test_xschem_save_answers_1993` once more
with the action log on (`run_suites.sh --logdir`): 20 and 17 checks, PASS.

Two reds on the way, both mine and repaired: `test_backup_file` (a row read the autosave file
after a Save as; it reads it before now) and `test_startup_quiz` (a new option was longer than
the budget; and the proof of `autosave-written-beside` names a line of `write_backup()` that I
had rewritten: the line is as it was again).

## Files changed (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_backup_file.tcl
 M tests/headless/test_other_writes_say_it_1975.tcl
 M tests/headless/test_quit_asks_first_1978.tcl
 M tests/headless/test_save_written_beside_and_renamed_1974.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1990-the-autosave-file-takes-the-cells-permission-bits-and-the-hidden-file-of-a-write-is-made-new-with-no-link-followed.md
?? doc/claude/issues/1991-a-save-as-that-worked-removes-the-autosave-file-of-the-old-place.md
?? doc/claude/issues/1992-the-autosave-sentence-names-the-cause-that-holds-and-the-new-tab-refusal-names-the-file.md
?? doc/claude/issues/1993-xschem-save-and-saveas-answer-a-script-1-or-0.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-A-fix.md
?? tests/headless/test_autosave_mode_and_new_hidden_file_1990.tcl
?? tests/headless/test_autosave_sentence_names_the_cause_1992.tcl
?? tests/headless/test_save_as_removes_old_autosave_1991.tcl
?? tests/headless/test_xschem_save_answers_1993.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as it was given; it is not
of this item.

## Repair pass (after the second reader), 8 December 2026, 12:50 to 13:18

The second reader's report: `/home/analog/gbs15/driver/verify9_A.md` (0 high, 3 medium, 3 low);
the rulings: `/home/analog/gbs15/R9/rulings9_A.md`. Nothing committed. Logs of this pass:
`/home/analog/gbs15/R9/A/p2/` and `fam/*p2*`. Where this section differs from the text above,
this section holds (the list of functions, the counts of checks, the Gaps about the link under
the autosave file's own name, findings F1 and F2 of the first pass, which are built now).

### What this pass changed, by full name

C, `src/save.c`:
- the prototypes of `lstat`, `fchmod`, `fchown` at the head of the file are GONE.
- `name_lstat()`, `name_stat()`, `name_is_link()` NEW (static, unix only): what stands under a
  name with a link not followed, asked of Tcl (`Tcl_FSLstat`, `Tcl_FSStat`).
- `backup_give()` NEW (static, unix only): the cell's group and bits for an autosave file that
  was written in place; only for a plain file of this user that no link leads to.
- `backup_failed_once()` NEW (static), `backup_last_write_repeat()` NEW: a cause that was said
  for this file and still holds is not said again after each save.
- `part_open_new()` changed (new arguments: the file to be like, the bits, `nogroup`): the
  group and the bits are given inside it, by `chown()` and `chmod()` right after
  `part_is_ours()`; where the group cannot be given, the group's and the others' bits are left
  off; the suites' stand-in is asked last.
- `part_is_ours()` changed: asks Tcl (no `lstat`).
- `write_backup()` changed: the cell's group; the causes `link` and `dir`; nothing written in
  place while a link stands under the autosave file's name; a link that leads to a file and is
  not this window's stays; everything of the unix world inside `#ifdef __unix__`.
- `beside_open()` changed: makes the hidden file through `part_open_new()` with the saved
  file's group and bits; its own `fstat`/`fchown`/`fchmod` block is gone.
- `load_backup_as_1()` changed: notes `xctx->backup_carried`.
- `descend_carry_check()` changed: three cases for a file that is not this window's (the
  door's own tab; another tab of this session with edits of its own; another session), and the
  measured cause (`backup_last_write_why()`) for a full disk, a link, a folder.
- `load_schematic()` changed: one line (what was said is forgotten when a sheet is opened).
C, `src/actions.c`: `set_modify()` changed (asks `backup_last_write_repeat()`).
C, `src/xschem.h`: field `backup_carried` NEW in `Xschem_ctx`; the declaration of
`backup_last_write_repeat()`.
Tcl, `src/xschem.tcl`: `autosave_failed_words` changed (the causes `link` and `dir`; the words
about what a save removes only where the folder can be written), `autosave_failed_short`
changed (`link`, `dir`).

### The findings, what was done, and the row that was red before

Each finding was reproduced on the first pass's code through the new rows, which follow the
reader's steps (the first pass's `save.c`, `actions.c` and `xschem.tcl` put back, built, run,
taken out again: `p2/red1-*.log`). That was done AFTER the repair was written, not before it.
The reader's own probes were then run on this pass's code (`p2/q1.log`, `q2`, `q6`, `q8`,
`q9`, `q10`).

| finding | built | rows, red on the first pass's code |
|---|---|---|
| F1 the group | the autosave file takes the cell's group as the save's hidden file does; where it cannot be given, the group's and the others' bits come off | G1, G2 of the suite of 1990 |
| F2 a link under the autosave file's own name | not followed, in place or by rename; a link to a file standing there at the first write stays, nothing written through it, the sentence names it; File > Save takes it away; bits and group never through a link | N1, N2, N3, N4 of 1990 (N5 and N6 are guards; they and L1 were red there too, as what N1 to N4 had done to the other file and the cell on that code) |
| F3 a second tab with an edit of its own | refused in words about the other tab; the door's own tab keeps the first pass's words | D9, D10 of 1992 (display); D1 to D8 green |
| F4 (a) | the words `(the save removes that file ...)` only where the folder can be written | W8 of 1992 |
| F4 (b) | a folder under the autosave file's name: its cause, said once (again when the sheet is opened anew); a link to a folder: the link's cause | W10 of 1992 |
| F4 (c) | the way down's refusal takes the measured cause for a full disk, a link, a folder | W9 of 1992 |
| F5 | see below | (no row: a build matter) |
| F6 | P3c reads the bits while the file is written (a cell of mode 0640: 0640, where the file is made 0600); issue 1990 says the group, the link that leads to the cell, the bits through a link | P3c of 1974 |

The whole of F2 was built, not the least.

### F5: which calls, and why

The build has no `-std` flag (`CFLAGS=-pipe -O2 ...`), and `config.h` defines `_XOPEN_SOURCE`
with no value; under it the C library declares what POSIX of 1990 has, and not `lstat`,
`fchmod`, `fchown` (the first pass met that as a compile error and wrote the three prototypes
by hand). No `.c` file of the tree raises the feature level, and `xschem.h` names one only for
`fdopen` and `popen`. So this pass uses no call the build does not declare: `open`, `chown`,
`chmod`, `unlink`, `stat`, `fstat`; and the one question POSIX of 1990 cannot ask, what stands
under a name without following a link, goes to Tcl (`Tcl_FSLstat`, in Tcl 8.4 to 8.6, which
the tree links and already asks about links: `save_link_target`). The price: the group and
the bits go by the name right after a look, not through the descriptor (issue 1990, Limits).
`mode_t` and the `S_I...` names stand only inside `#ifdef __unix__`; the other branch makes the
hidden file with `fopen` as before this item. Windows was not built (issue 1990, Limits).

### What changed in this pass that nobody asked for

- the tab words are also said for the first pass's finding F1 (a second tab whose edit was made
  with the autosave off): row D10;
- where the group cannot be given, the hidden file of a SAVE has the group's and the others'
  bits off for the time of the write (it had the cell's bits under the user's own group); the
  saved file itself is kept in place as before;
- a link to a folder under the autosave file's name is said as a link;
- the sentence for a link or a folder under the autosave file's name is said once per opening
  of the sheet.

### Gaps of this pass

- **No row for "the group cannot be given".** It needs a cell in a group the user is not in
  (another user's file). Read in `part_open_new()` and `backup_give()`, not driven.
- **No row for the look before the group and the bits inside `part_open_new()`.** Rows L6 and
  L7 swap the name through the stand-in's variable, which is now asked after they are given;
  a swap between the making and the giving cannot be staged from a suite.
- **The ways out of the tab sentence:** one was followed (the reader's steps: a save in the
  second tab does what the sentence says); File > Reload in the other tab and the close of
  the other tab were not.
- **The first runs of this pass** (four of my suites, twice, and the reader's six probes) were
  started before the simulator's copy was put in front of the path. None of them names or
  starts a simulator (looked for `ngspice` in their text and the fixture's: nothing). Every
  run after that had `PATH=/home/analog/gbs15/R9/simbin:$PATH`, checked in the same shell.
- **The user's form in this pass:** one script at 1366x768 on this pass's last state (`reh/sc/a4.tcl`,
  `reh/logs/g4_1366.txt`; the start line, a copy of the settings, clicks and the Delete key, the
  simulator's copy in front of the path): the bench made `640` in the group `users`, V4 deleted:
  the autosave file is `640 users`; a link under the autosave file's name that leads to the
  bench itself, V5 deleted: the Command window names the link, the status line reads `Autosave
  file not written, a link stands under its name: File > Save.`, the bench's checksum is the
  same before and after, the link stands; File > Save: saved, the link gone; the next edit has
  a plain autosave file `640 users`; the autosave file read-only, the Descend form's `New tab`:
  the box `Already open`, then the first pass's refusal; File > Save and `New tab` again: a
  second tab. Not driven in the user's form: the second tab with an edit of its own (rows D9,
  D10 and the reader's steps on the fixture), the full disk, the folder under the name, 1920x1080.
  The short forms are below the screen edge there as before (322 px).

### What ran in this pass, with the verdict lines

The last run of this pass, on its last state, one suite at a time, `run_suites.sh` with `env -u
DISPLAY AUDIT_DISPLAY=private`, `PATH=/home/analog/gbs15/R9/simbin:$PATH` (the first line of each
verdict file says what a run would find as `ngspice`: the copy), the display arm first, then
`--nogui` with the fences at the very end (`fam/verdict-p2-gui.txt`, `fam/verdict-p2-nogui.txt`):
my four suites, the three I changed, `test_backup_file`, the reader's eleven, eight more that
drive the way down, two tabs or the doors, and seven fences.

| suite | with a display | without a display |
|---|---|---|
| `test_autosave_mode_and_new_hidden_file_1990` | PASS: ALL PASS (32 checks) | PASS: ALL PASS (32 checks) |
| `test_save_as_removes_old_autosave_1991` | PASS: ALL PASS (13 checks) | PASS: ALL PASS (12 checks) |
| `test_autosave_sentence_names_the_cause_1992` | PASS: ALL PASS (25 checks) | PASS: ALL PASS (23 checks) |
| `test_xschem_save_answers_1993` | PASS: ALL PASS (17 checks) | PASS: ALL PASS (17 checks) |
| `test_save_written_beside_and_renamed_1974` | PASS: ALL PASS (46 checks) | PASS: ALL PASS (38 checks) |
| `test_other_writes_say_it_1975` | PASS: ALL PASS (18 checks) | PASS: ALL PASS (16 checks) |
| `test_quit_asks_first_1978` | PASS: ALL PASS (38 checks) | PASS: ALL PASS (23 checks) |
| `test_backup_file` | PASS: ALL PASS | PASS: ALL PASS |
| `test_autosave_write_checked_1952` | PASS: ALL PASS (36 checks) | PASS: ALL PASS (34 checks) |
| `test_autosave_written_beside_and_renamed_1958` | PASS: ALL PASS (21 checks) | PASS: ALL PASS (21 checks) |
| `test_discard_removes_autosave_1980` | PASS: ALL PASS (41 checks) | PASS: ALL PASS (17 checks) |
| `test_edited_sheets_say_it_1950` | PASS: ALL PASS (33 checks) | PASS: ALL PASS (12 checks) |
| `test_file_doors_ask_1959` | PASS: ALL PASS (63 checks) | PASS: ALL PASS (16 checks) |
| `test_more_sentences_in_status_line_1988` | PASS: ALL PASS | PASS: ALL PASS |
| `test_no_untitled_litter` | PASS: ALL PASS (21 checks) | PASS: ALL PASS (21 checks) |
| `test_readonly` | PASS: ALL PASS | PASS: ALL PASS |
| `test_save_unwritable_says_1960` | PASS: ALL PASS (18 checks) | PASS: ALL PASS (10 checks) |
| `test_undo_snapshot_checked_1973` | PASS: ALL PASS (29 checks) | PASS: ALL PASS (24 checks) |
| `test_way_down_refused_stays_1982` | PASS: ALL PASS (48 checks) | PASS: ALL PASS (41 checks) |
| `test_descend_refused_without_autosave_1951` | PASS: ALL PASS (53 checks) | PASS: ALL PASS (49 checks) |
| `test_already_open_question_1954` | PASS: ALL PASS (49 checks) | PASS: ALL PASS (10 checks) |
| `test_in_hand_not_written_at_the_way_down_1956` | PASS: ALL PASS (56 checks) | PASS: ALL PASS (52 checks) |
| `test_block_beside_bench_question_1961` | PASS: ALL PASS (17 checks) | PASS: ALL PASS (3 checks) |
| `test_alt2_new_tab_and_menu_keys_1981` | PASS: ALL PASS (41 checks) | PASS: ALL PASS (6 checks) |
| `test_close_other_window_1720` | PASS: ALL PASS (137 checks) | SKIP: it skips itself without a display (nothing ran) |
| `test_ase_way_home_is_asked_1957` | PASS: ALL PASS (29 checks) | PASS: ALL PASS (24 checks) |
| `test_walk_keeps_unsaved_edit_1936` | PASS: ALL PASS (160 checks) | PASS: ALL PASS (110 checks) |
| `test_fluid_capture_1817` | PASS: ALL PASS | PASS: ALL PASS |
| `test_ase_simchoice_1395` | PASS: ALL PASS (31 checks) | PASS: ALL PASS (31 checks) |
| `test_ase_saved_results_1705` | PASS: ALL PASS (92 checks) | PASS: ALL PASS (79 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |
| `test_startup_quiz` | PASS: ALL PASS (545 checks) | PASS: ALL PASS (460 checks) |
| `test_issue_stamp` | PASS: ALL PASS (102 checks) | PASS: ALL PASS (102 checks) |

34 of 34 with a display; 33 of 34 without, and the one other skips itself there. No red, no
suite timed out, none was rerun. Nothing in `src/`, `tests/`, the issue files or the quiz bank
was changed after this run.

### Files changed after this pass (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_backup_file.tcl
 M tests/headless/test_other_writes_say_it_1975.tcl
 M tests/headless/test_quit_asks_first_1978.tcl
 M tests/headless/test_save_written_beside_and_renamed_1974.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1990-the-autosave-file-takes-the-cells-permission-bits-and-the-hidden-file-of-a-write-is-made-new-with-no-link-followed.md
?? doc/claude/issues/1991-a-save-as-that-worked-removes-the-autosave-file-of-the-old-place.md
?? doc/claude/issues/1992-the-autosave-sentence-names-the-cause-that-holds-and-the-new-tab-refusal-names-the-file.md
?? doc/claude/issues/1993-xschem-save-and-saveas-answer-a-script-1-or-0.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-A-fix.md
?? tests/headless/test_autosave_mode_and_new_hidden_file_1990.tcl
?? tests/headless/test_autosave_sentence_names_the_cause_1992.tcl
?? tests/headless/test_save_as_removes_old_autosave_1991.tcl
?? tests/headless/test_xschem_save_answers_1993.tcl
```

## Third pass (after the closing read), 8 December 2026, 13:34 to 13:49

The closing read (`/home/analog/gbs15/driver/verify9_A.md`, "Closing read of the repair pass")
found F1, F3, F4, F6 closed, F5 closed as ruled, and one new MEDIUM made by the repair of F5
(R1: the group and the bits went by the NAME after a look, and a second process that swaps the
name for a link got them given to a file elsewhere). Nothing committed. Logs: `p3/`, `race/`,
`fam/*p3*`. Where this section differs from the sections above, this section holds: the
section `F5: which calls, and why` of the repair pass is replaced by what follows.

### What this pass changed, by full name

C, `src/save.c`:
- its head: `#define _POSIX_C_SOURCE 200809L` before `#include "xschem.h"`, inside `#if
  defined(__unix__) && !defined(__APPLE__)`. It declares `fchown`, `fchmod`, `ftruncate`,
  `lstat` and makes `O_NOFOLLOW` real (0400000; it was not defined at the build's own level).
  `make -C src`: `save.c` prints the one warning it printed before (`assignment discards
  'const' qualifier`) and no other. Apple is left out because its headers declare all of it
  without a macro and hide things when one is set; not built there.
- `part_open_new()` changed: `fchown(d, ...)` and `fchmod(d, ...)` on the descriptor it holds;
  no look by name, no `chown`/`chmod` by name.
- `backup_give()` REMOVED (it gave by the name).
- `part_bytes_in_place()` changed (three new arguments): for the autosave file's own name the
  file is opened once with `O_WRONLY|O_NOFOLLOW`, looked at with `fstat` (a plain file), cut
  with `ftruncate`, given the cell's group and bits through the descriptor where it is this
  user's, and written; for a save in place it goes by the name as before (a cell that is a
  link is the user's own arrangement).
- `write_backup()` changed: the write in place (a folder that takes no new file) opens the
  autosave file once with `O_WRONLY|O_CREAT|O_NOFOLLOW`, `fstat`, `ftruncate`, `fchown`,
  `fchmod`, `fdopen`; a link there answers the cause `link`; the file that is not this
  window's goes through `part_bytes_in_place()` with no link followed.
- `beside_open()` changed: the bits it asks for are the saved file's exact bits (the owner's
  read and write bits added only where the bytes are read back, `w->keep`).
- `beside_last_bits()` NEW (static): the last exact bits of a save, `fchmod` on the stream
  before it is closed, only when the stream's descriptor is the plain file that was made.
  Called by `save_schematic()`, `make_schematic()`, `create_sch_from_sym()` (one line each).
- `beside_close()` changed: its `chmod(w->part, ...)` by the name is gone.
- `backup_failed_once()`, `write_backup()`, `load_schematic()` changed: what was said is
  remembered per window (R4).
C, `src/xschem.h`: fields `backup_said_path`, `backup_said_why` NEW in `Xschem_ctx`.
`name_lstat()`, `name_is_link()`, `part_is_ours()` stay, for looks alone: the look at the head
of `write_backup()` that words the sentence, and the look before a rename.

Nothing in `src/save.c` gives a group or bits, or writes bytes, by a name after a look any
more (`grep` for `chmod(` and `chown(` in the file finds only `fchmod` and `fchown`).

### The check with the reader's swap harness

Copied to `race/` (the scratch and the logs in my folder; the reader's `head.tcl` is read
where it is), 60 seconds at each of the three places against this build, xschem and the
swapping process only:

| place, the name swapped | writes tried, made | swaps | the file elsewhere: bits changed | group changed | bytes replaced | the link itself put in place |
|---|---|---|---|---|---|---|
| a save, `.tb.sch.<pid>.part` | 115340, 51 | 280772 | 0 | 0 | 0 | the cell 3 times, the autosave file 0 times |
| the autosave file, `.tb~.sch.<pid>.part` | 94234, 6473 | 364230 | 0 | 0 | 0 | the cell 0 times, the autosave file 548 times |
| an autosave file that is not this window's, written in place, `tb~.sch` | 19312, 19312 | 9745 | 0 | 0 | 0 | the cell 0 times, the autosave file 0 times |

After each run the file elsewhere was `00600 analog` with its own bytes (`race/logs/race-save.log`,
`race-autosave.log`, `race-give.log`, lines `M race` and `M after`). The last column is the
swap between the last look and the rename (Gaps below): the link stands under the name, and
nothing was given or written to the file it leads to. The same harness on the state before
this pass is the reader's measurement (bits 1, 41, 21 times; group 3, 1404, 3 times; bytes
13951 times at the third place).

### R2, R3, R4

R2: `O_NOFOLLOW` is real now (above). R3 (the two lines of `xschem.h` that never take effect):
not touched, a card. R4: one memory per window (two fields of the context).

### Gaps of this pass

- A swap between the last look and the rename can still put the link itself under the cell's
  or the autosave file's name (the reader's table: "the cell became a link"). Nothing is given
  or written to what it leads to by that write. A look after the rename that removes what is
  not the editor's file was weighed and not built: on a file system whose file numbers are
  not steady it would remove a good save. Issue 1990, Limits.
- No new row: with the descriptor calls there is nothing a suite can stage (the reader's
  words); rows L6, L7, N1 to N6, G1, G2, P3c stand. The race harness is the check.
- The user's form was not driven again in this pass.

### What ran in this pass, with the verdict lines

The last run of this pass, on its last state (the build of 13:39:48, the same the race check
ran against), one suite at a time, `run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`
and `PATH=/home/analog/gbs15/R9/simbin:$PATH` (the verdict file's first line: `ngspice` is the
copy), the display arm first, then `--nogui`, the fences near the end (`fam/verdict-p3.txt`,
`fam/arms-p3.txt`): my four suites, the three I changed and `test_backup_file` on both arms;
the reader's eleven on the arms `tests/run_regression.tcl` registers them for; seven fences
without a display. `test_readonly` is on neither of the two lists; it was run without a
display, after the fences (it leaves nothing in the tree).

| suite | with a display | without a display |
|---|---|---|
| `test_autosave_mode_and_new_hidden_file_1990` | PASS: ALL PASS (32 checks) | PASS: ALL PASS (32 checks) |
| `test_save_as_removes_old_autosave_1991` | PASS: ALL PASS (13 checks) | PASS: ALL PASS (12 checks) |
| `test_autosave_sentence_names_the_cause_1992` | PASS: ALL PASS (25 checks) | PASS: ALL PASS (23 checks) |
| `test_xschem_save_answers_1993` | PASS: ALL PASS (17 checks) | PASS: ALL PASS (17 checks) |
| `test_save_written_beside_and_renamed_1974` | PASS: ALL PASS (46 checks) | PASS: ALL PASS (38 checks) |
| `test_other_writes_say_it_1975` | PASS: ALL PASS (18 checks) | PASS: ALL PASS (16 checks) |
| `test_quit_asks_first_1978` | PASS: ALL PASS (38 checks) | PASS: ALL PASS (23 checks) |
| `test_backup_file` | PASS: ALL PASS | PASS: ALL PASS |
| `test_autosave_write_checked_1952` | PASS: ALL PASS (36 checks) | PASS: ALL PASS (34 checks) |
| `test_autosave_written_beside_and_renamed_1958` | PASS: ALL PASS (21 checks) | PASS: ALL PASS (21 checks) |
| `test_discard_removes_autosave_1980` | PASS: ALL PASS (41 checks) | PASS: ALL PASS (17 checks) |
| `test_edited_sheets_say_it_1950` | PASS: ALL PASS (33 checks) | PASS: ALL PASS (12 checks) |
| `test_file_doors_ask_1959` | PASS: ALL PASS (63 checks) | PASS: ALL PASS (16 checks) |
| `test_more_sentences_in_status_line_1988` | PASS: ALL PASS | PASS: ALL PASS |
| `test_no_untitled_litter` | PASS: ALL PASS (21 checks) | PASS: ALL PASS (21 checks) |
| `test_save_unwritable_says_1960` | PASS: ALL PASS (18 checks) | PASS: ALL PASS (10 checks) |
| `test_undo_snapshot_checked_1973` | PASS: ALL PASS (29 checks) | PASS: ALL PASS (24 checks) |
| `test_way_down_refused_stays_1982` | PASS: ALL PASS (48 checks) | PASS: ALL PASS (41 checks) |
| `test_fluid_capture_1817` | not registered there, not run | PASS: ALL PASS |
| `test_ase_simchoice_1395` | not registered there, not run | PASS: ALL PASS (31 checks) |
| `test_ase_saved_results_1705` | not registered there, not run | PASS: ALL PASS (79 checks) |
| `test_home_isolation` | not registered there, not run | PASS: ALL PASS (123 checks) |
| `test_registered_banner_1626` | not registered there, not run | PASS: ALL PASS (10 checks) |
| `test_startup_quiz` | not registered there, not run | PASS: ALL PASS (460 checks) |
| `test_issue_stamp` | not registered there, not run | PASS: ALL PASS (102 checks) |
| `test_readonly` | not registered there, not run | PASS: ALL PASS |

44 runs, 44 PASS (18 with a display, 26 without). No suite timed out; none was rerun. Nothing
in `src/`, `tests/`, the issue files or the quiz bank was changed after this run.

### Files changed after this pass (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_backup_file.tcl
 M tests/headless/test_other_writes_say_it_1975.tcl
 M tests/headless/test_quit_asks_first_1978.tcl
 M tests/headless/test_save_written_beside_and_renamed_1974.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1990-the-autosave-file-takes-the-cells-permission-bits-and-the-hidden-file-of-a-write-is-made-new-with-no-link-followed.md
?? doc/claude/issues/1991-a-save-as-that-worked-removes-the-autosave-file-of-the-old-place.md
?? doc/claude/issues/1992-the-autosave-sentence-names-the-cause-that-holds-and-the-new-tab-refusal-names-the-file.md
?? doc/claude/issues/1993-xschem-save-and-saveas-answer-a-script-1-or-0.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-A-fix.md
?? tests/headless/test_autosave_mode_and_new_hidden_file_1990.tcl
?? tests/headless/test_autosave_sentence_names_the_cause_1992.tcl
?? tests/headless/test_save_as_removes_old_autosave_1991.tcl
?? tests/headless/test_xschem_save_answers_1993.tcl
```

## Last small pass (papers only), 8 December 2026, 14:02 to 14:04

After the second closing check (`/home/analog/gbs15/driver/verify9_A.md`, notes S1 to S3): no
code changed. Issue 1990's Limits now say the whole of the swap between the last look and
the rename (the cell is a link to the other file, the save answers 1 and takes the `*` off;
no more than a person with write access to the folder can do after a save), say the race
measurement as one dated sentence that names the two log folders and quotes no figure, and
say that the fallback `#define O_NOFOLLOW 0` leaves a file written in place without that
guard on a unix whose headers lack the flag (no `#error`: such a build goes on).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `test_issue_stamp` on
`--nogui`: PASS, 102 checks.

## The join with item E (issue 1999), 8 December 2026, 14:06 to 14:25

The copy `/home/analog/g9jae` (nine items merged; item A on top). Probes and logs:
`/home/analog/gbs15/R9/J_AE/` (`pr/*.tcl`, `pr/run.sh`, `logs/`, `merged.txt`; the binary of
the merge before this change is kept there as `xschem.unrepaired`). Changed: `carry_check()`
(`src/save.c`: three lines moved, one condition, comments), the comment over
`walk_carry_check()`, rows J of `tests/headless/test_autosave_sentence_names_the_cause_1992.tcl`,
the papers of issues 1992 and 1999. No Tcl of the product, no quiz question.

### What is built

**The merge's one textual conflict** (the sentence for another session's file): read against
item E's own copy with `diff` of the two functions: the whole sentence is item E's, the brace
is item A's `if(held) { ... } else { ... }`. Row J6 reads its ending as the product says it.

**The walk's line.** As merged, the line for a walk stood before item A's two tests, so a
walk never knew `held` or `door`. Now, in `carry_check()`:

```c
  mine = have && !strcmp(bak, xctx->backup_owned);
  held = exists && !mine && backup_claimed_elsewhere(bak);
  door = held && xctx->backup_carried && !file_writable(bak);
  if(walk && !(on && exists && !mine && !held)) return 1;
```

and inside `if(on)` item A's `if(exists && !mine && !door) { ... if(held) ... else ... }` is as
it was. With `walk` set the function returns at that line for everything but another
session's file, and for that one at `if(walk) { tclsetvar("walk_refused_msg", msg); return 0; }`:
no path of `xschem backup foreign` reaches `write_backup_leaving()`.

| ruling | what was driven | before this change (the merge) | now |
|---|---|---|---|
| (a) `xschem backup foreign` only reads | the tab a door opened (edits carried, the file read-only): the question, then the way down (`pr/b.tcl` state `door`, row J5) | the question tried the write, answered `This command: not going down ... cannot be written`, and took the tab's mark off: the next way down spoke of another tab | answers nothing, the file byte for byte, nothing said; the next way down says `Not going down: File > Save first (autosave file not writable).` |
| (b) one xschem, two tabs, a quiet walk | `pr/b.tcl`: three states of a second tab (its own edit and the file writable; its own edit and the file read-only; the tab a door opened) times the guard, the traversal, `op_annot::save_cards`, `sky130_sch_expand`, `ase::op_cards_capture`, Alt-e with the block selected and with nothing selected; on `/home/analog/gopw` and here, the lines compared (`logs/b-before.M`, `logs/b-after.M`) | every walk refused in item A's words about the other tab (or, in the door state, about the file), and both Alt-e forms refused | line for line what `/home/analog/gopw` gives at all seven doors in all three states: the walk goes and writes the second tab's sheet into the file where it can be written; where it cannot, the walk's own sentence. The only lines that differ from `gopw` are item A's own: the words of the user's way down, and the door's refusal with a block selected |
| (c) another session's file | rows W0 to W7 of the suite of issue 1999 (a real second xschem), rows J6 and J7 here | refused, nothing written (already so) | the same |
| (d) the user's way down | rows D1 to D10 and J2 | item A's words (already so) | the same |

**Rows** (suite of issue 1992, group J; J1 to J5 need a display and print one `skip:` line
without): J1 the question from a second tab with an edit of its own; J2 the way down from it,
still in the words about the other tab; J3 a quiet walk from it is not refused and writes
that tab's sheet; J4 the same with the file read-only: the walk's own sentence; J5 the tab a
door opened: the question writes and says nothing and the next way down names the file; J6
and J7 another session's file, writable and read-only. Seen red: the suite run on the display
arm with `xschem.unrepaired` in place of the binary (`logs/1992-gui-unrepaired.log`): J1, J3,
J4, J5 FAIL (4 FAILED, 28 passed); J2, J6, J7 pass on both binaries (they hold what the merge
already did).

**The other meeting places, driven** (nothing found wrong):
- `save_schematic()` (`pr/s.tcl`, both trees): Save as with this window's autosave file: gone;
  with another session's file under the name: it stays, byte for byte; from a bench that came
  back from this window's own bytes beside another session's file (item E's way up): the copy
  holds this window's edit and that file stays; `untitled~.sch`: gone. The suite of issue 1991
  passes on both arms (K2, K4 in it).
- `write_backup()` (`pr/w.tcl`, both arms alike): a cell made `640 users`: the autosave file is
  `640 users`; a look into the block and back: the file is the same bytes, nothing is said at
  the way up, `u` brings the deleted source back and `U` takes it away. A copy of the block in
  hand at the way down: not written, not on the sheet after the way back. The block cut and in
  hand: written, on the sheet after the way back. In both in-hand cases `u` after the look
  changes nothing: item H empties the list when something is in hand at the way down (its
  rows H1, H2); the join that adds rows for a cut block across a look owns that.
- `set_modify()`: read against items A's and G's own copies: the merged function is the two
  changes side by side, in two different branches. The suites of issues 2005 and 1992 pass.
- `menu_action_logged` (`pr/m.tcl`, display): the File menu's entry `Save` (`Ctrl+S`, command
  `menu_action_logged {xschem save}`) invoked: saved, the autosave file gone, the Command
  window told nothing; the same command typed answers 1.
- `saveas()` returns `int` now: item B has hunks at `saveas()` and `save()`; for its join.

**The build**: `save.c` prints the one warning it printed before the round (`assignment
discards 'const' qualifier`), no other.

**The merged check** (`/home/analog/gbs15/R9/J_AE/merged.txt`): 20 suites on both arms, 40
lines, 40 PASS.
After the papers, on `--nogui`: `test_issue_stamp` (102 checks), `test_registered_banner_1626`
(10), `test_ase_saved_results_1705` (79): PASS; `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

### Gaps I know of

- (b) was compared on the fixture's bench, by commands (`traversal`, `op_annot::save_cards`,
  `sky130_sch_expand`, `ase::op_cards_capture`, `open_sub_schematic`), not by clicks in the
  user's form.
- The second tab is made with `xschem new_schematic create`, the door's tab with `xschem
  load_backup`, which is what `newwin_restore_unsaved` calls.
- Nothing was run in `/home/analog/g9a` or `/home/analog/g9e` (read only).

### Findings

### JF1 LOW (item A's own, not made by the join): a walk tried in the tab a door opened changes the words of its next way down

`write_backup()` takes the mark `xctx->backup_carried` off at its head, before it knows
whether it can write. In the tab a door opened beside a read-only file, a walk (the
traversal) is refused in the walk's own words, as before the round; its `xschem backup write`
has taken the mark off, and the next way down from that tab is refused in the words about
the other tab, where it said `File > Save first (autosave file not writable)` before the walk
(`pr/c.tcl`, `logs/c-after-gui.log`). The same line stands in `/home/analog/g9a`. Written into
issue 1992's Limits. A cure would take the mark off only after a write that worked.

### JF2 LOW (item A's own): the door pressed in a SECOND tab

With the first tab's file read-only and a second tab that holds an edit of its own, Alt-e
with a block selected from the second tab is refused with `Not going down: File > Save first
(autosave file not writable).` (the new tab took the first tab's sheet from the file and is
in item A's `door` case), where the way down from that second tab itself speaks of the other
tab. `pr/b.tcl`, lines `held-ro newtab-block`. Not changed here: the brief's (d) names the
doors with no other holder.

### What the driver must decide

Nothing. JF1 and JF2 are notes for the user's Open 4 of issue 1992 (what a second tab is told).
