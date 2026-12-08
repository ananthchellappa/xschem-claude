# R9-D: the way down: the Descend form names the file the refusal names; a `schematic` attribute that names a missing file says a sentence; a file that is not a schematic is refused

Item D of the ninth round (issues **2009** and **2010**, both used). Builder's receipt, 8 December
2026. Tree: `/home/analog/g9d` at `bf872871b`, uncommitted. Probes, logs and the unrepaired Tcl
(`before/xschem.tcl`) are in `/home/analog/gbs15/R9/D/`.

## Procs and C functions changed or added (full names)

`src/actions.c`
- changed: `get_sch_from_sym()`, `descend_no_sch_file()`
- added: `descend_sch_file_opens()`, `descend_attr_missing_words()`, `descend_not_a_schematic()`,
  `descend_attr_file_words()` (the repair pass); three file statics `descend_sch_origin`,
  `descend_sch_value` and `descend_sch_base` (the repair pass); forward declarations of `descend_refusal_say()` and
  `descend_not_a_schematic()` above `get_sch_from_sym()`

`src/xschem.tcl`
- changed: `descend_refusal_sentence`, `descend_refusal_said`, `descend_sure_refusal`,
  `hi_descend_dlg_pathupd`, `hi_descend_dialog_body` (one line: it notes the device's name in
  `::hi_descend_dlg_inst`)
- added: `descend_file_refused`, `descend_file_not_a_schematic`, `descend_text_records`,
  `hi_descend_dlg_pathtext`

`src/startup_quiz_bank.tcl`: three questions under a new topic `{The way down}` (3 of the 6 a
topic may hold; `{Hierarchy}` is full, `{Status line}` has room for one):
`descend-form-names-the-file-to-make`, `descend-attribute-missing-file-says-a-sentence`,
`descend-not-a-schematic-is-refused`. No existing question was made wrong (grep for
`view-missing`, `(missing)`, `own schematic instead`; `test_startup_quiz` green on both arms).

`tests/run_regression.tcl`: `headless/test_way_down_form_and_attribute_2009` and
`headless/test_way_down_not_a_schematic_2010`, each in `hcases` AND `dcases`, before
`test_no_untitled_litter` (`check_lists.tcl /home/analog/g9d`: terminators 2, no entry twice).

New token of `xschem get descend_error`: `not-a-schematic`. The token `view-missing` is kept.

## "Today", measured first on the unrepaired code (`/home/analog/gopw`, same commit)

Both new suites were run with `XSCHEM=/home/analog/gopw/src/xschem` through `gated_xschem.sh` (that
binary takes its own `src/xschem.tcl`: its log says `XSCHEM_SHAREDIR = /home/analog/gopw/src`).
All three cards' "Today" hold:

- form line: `.../mlib/mnos/symbol/mnos.sch  (missing)` against the refusal's
  `.../mnos/schematic/mnos.sch`; for the source `.../devices/vsource/symbol/vsource.sch  (missing)`;
- attribute: the question, then after `No` the raw line and the status sentence of two file names
  (`The copy named x9 on this sheet is set to open ... you are still on the sheet you started from.`);
  at the form's `New tab` the box `Already open`, the question, and no short form in the window
  the user is back on; at File > `Open selected schematic in new window` the status line
  `Open in new window: cannot descend into the selected instance (view-missing)`;
- not a schematic: `e` answers 1 and the window is on `{1 txt.sch}`, nothing said.

One thing the card did not say: a FOLDER under the schematic's name was already refused, as a
file that "cannot be read" (`make dirb.sch readable`).

## What is built

**Issue 2009, the form.** `hi_descend_dlg_pathtext` gives the `View:` line: the file to make
(`descend_sch_home`, the one `descend_no_sch_file()` names) with `(missing)`; for a device that is
not a block `not a block: 'V1' is a 'vsource' (Edit > Push symbol shows its symbol)`; for a
primitive cell with no schematic `no schematic: 'xp' is a primitive cell (Edit > Push symbol shows
its symbol)`; for a block whose symbol is not found `symbol not found: give 'xm' a symbol that is
there (q), or put its symbol file back` (found at my own closing read: the first cut called it
"not a block" and sent the user to Push symbol, which is refused there too; row F8). A file a
`schematic` attribute names keeps `<file>  (missing)`: it is the file the new refusal names.

**Issue 2009, the attribute.** In `get_sch_from_sym()` the refusal is said through
`descend_refusal_say("view-missing", ...)`: the whole sentence in the Command window, the short
form (the way out first) in the status line; `descend_refusal_sentence`, `descend_refusal_said`
know the token, so `hi_descend_finish` says no raw line, and `hi_descend_newwin` and
`newwin_descend_failed` say the short form in the window the user is back on (issue 1982's one
way; nothing new was written beside it). Three wordings (`descend_attr_missing_words()`): the
attribute on the block with the cell's own schematic there (`correct or clear`), with the cell's
own not to be opened (`correct`), the attribute on the symbol (`set 'schematic' on 'xs' (q)`).
Where the cell's own schematic cannot be opened the question is not asked and
`descend_sure_refusal` answers 1, so neither `Already open` nor the question comes first.

**Issue 2010.** `descend_no_sch_file()` refuses a file that is there, can be read and is not a
schematic (`not-a-schematic`), with the sentence and its short form; `descend_sure_refusal` knows
it (no `Already open` first). The test (`descend_not_a_schematic()`; in Tcl
`descend_file_not_a_schematic`): a folder, or a plain file that holds something and in which NO
line begins as a record of the loader does (after the repair pass: a letter of the loader alone
on its line counts, and the file is read on, up to 16 MiB). An empty file, a header alone,
comments alone, an older sheet with no header line, a sheet with words or a byte order mark
before its first record go down as before. Where the attribute names the file, the sentence
says so (the repair pass, F2).

The sentences as the product prints them are in the two issue files (copied from the runs).

## Rows, and how each was seen red

`tests/headless/test_way_down_form_and_attribute_2009.tcl` (36 checks on a display, 16 without) and
`tests/headless/test_way_down_not_a_schematic_2010.tcl` (34 and 29), counts after the repair pass. Red runs on the unrepaired
build: `s2009_gui_RED.log` (17 FAILED), `s2009_nogui_RED.log`, `s2010_gui_RED.log` (12 FAILED),
`s2010_nogui_RED.log` (9 FAILED), in `/home/analog/gbs15/R9/D/`. Row F8, added later, was seen red the
same way (`s2009_f8_RED.log`: the form named `.../colib/nosuchsym.sch  (missing)`).

- Red by what the product did: F1, F1b, F2, F3, F6 (the form's label, read from the form itself
  on a display), A1b, A1c, A2, A4b, A5, A6, B1, B1b, B2, B3, B4, S1; T1 to T8, D1 (other reason and
  words), A1 of 2010.
- Red only because a proc of the cure is not there (weak): group F without a display
  (`hi_descend_dlg_pathtext`), group S of 2010 (`descend_file_not_a_schematic`). The same things are
  red by behaviour on the display arm (F rows) and in rows T1 to T5 without one.
- Green before and after (guards of what must stay): F4, F5, A1, A3, A4, A7, B5, B6, C1 to C3, S2,
  K1, K2 of 2009; E1 to E5, E4b, U1, K1 of 2010. C1, C2 of 2010 and L1 were not reached on the
  unrepaired build (their group aborted or the way down went).
- Added after the red runs, so NOT seen red: B6 (2009), U1 and L1 (2010), and the entries of table
  S1 added with the wider test.

## What I ran, with the verdict lines

**Fences and family, the last step, after the last change of code and of the suites** (12:44 to
12:51 on 8 December; `run_suites.sh` under `env -u DISPLAY AUDIT_DISPLAY=private`, one suite after
another through `nice -n 15 ionice -c 3`; load average about 11). No `TIMEOUT`, no `FAIL`, nothing
was rerun.

- `--nogui` (`final2_nogui.log`): **22 of 22 PASS**: my two (16 and 21 checks),
  `test_way_down_refused_stays_1982`, `test_more_sentences_in_status_line_1988`,
  `test_descend_newwin_return`, `test_ase_way_home_three_doors_1983`, `test_descend_views`,
  `test_descend_refusal_channel_0251`, `test_descend_inert_class`,
  `test_descend_refused_without_autosave_1951`, `test_in_hand_not_written_at_the_way_down_1956`,
  `test_ase_way_home_is_asked_1957`, `test_already_open_question_1954`, `test_descend_doors_1228`,
  and the fences `test_startup_quiz`, `test_home_isolation`, `test_issue_stamp`,
  `test_registered_banner_1626`, `test_ase_saved_results_1705`, `test_ase_simchoice_1395`,
  `test_fluid_capture_1817`, `test_no_untitled_litter`.
- display (`final2_gui.log`): **23 of 23 PASS**: my two (34 and 24 checks), the same family and
  fences but `test_descend_doors_1228` (it runs only without a display), and
  `test_verb_noun_descend_0200`, `test_cmdmode_descend_0201`.
- with the action log (`run_suites.sh --logdir`, `final2_logdir.log`): my two, PASS (34, 24).
- 1366x768 under openbox (`AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`, `final2_gui1366.log`): my
  two, PASS (34, 24).
- After that only the text of one `skip:` line of the first suite changed; it was run again on
  both arms (`final3_nogui_2009.log`, `final3_gui_2009.log`: 16 and 34, PASS).
- Coverage: without a display the first suite does not run F7, A1 to A6, B1 to B3, B6, S1, S2,
  C1 to C3 and the second not T6 to T8; each is named in a `skip:` line and runs on the display arm.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `check_lists.tcl /home/analog/g9d`: both lists end at `test_no_untitled_litter`, no entry twice,
  the quiz bank complete.
- Not run: the full regression (the driver's).

**The user's form** (`start.sh`, `form.tcl`, logs `logs/f1920.txt` and `logs/f1366.txt`): the
user's start line on a scratch copy of `sky130A`, a copy of the settings copy of the eighth
round's rehearsal, the Tip of the day up and closed by its Close, blocks placed in memory, each
clicked, `e`, the form read and `OK` pressed, at 1920x1080 and 1366x768 (the 1366x768 run was
repeated at the last state; `logs/f1366_first.txt` is the earlier one):

- x9 (`newblk`, a cell folder with a symbol alone): the form's line
  `.../sky130_tests_ase/newblk/schematic/newblk.sch  (missing)`; refusal as issue 1982's.
- V1: the form's line `not a block: 'V1' is a 'vsource' (Edit > Push symbol shows its symbol)`.
- x8 (`bandgap_opamp`, `schematic=nothere.sch`): the question, `No`: the short form whole in the
  status line (682 px of 874 and of 867), the sentence once, no raw line. The file looked for is
  `<the folder xschem was started in>/nothere.sch`. With the form's `New tab`: `Already open`
  (OK), the question (No), no tab left, the short form in the bench's status line. `Yes`: one
  level down in `bandgap_opamp.sch`, Ctrl-e back.
- x7 (`newblk`, `schematic=nothere.sch`): no box at all at `OK` and at `New tab`; short form whole.
- xt (`txtblk`, whose schematic file is a text): refused at `OK` and at `New tab` (no box, no tab);
  short form whole (721 px).
- Every form had `OK` in view at both sizes. Undo: after a Delete by hand and three refusals, `u`
  brought the deleted source back at the first press and changed nothing more; `U` took it away
  again: a refusal is no step.

**Cures followed** (COMMON point 9), right after the refusal, in the suites: clear the attribute
(C1), correct it (C2, C3), an attribute of the block's own over the symbol's (S2), the attribute
set to a schematic and a schematic put in the file's place (C1, C2 of 2010), Edit > Push symbol
for the source (F2b). Each went down.

**Neighbouring states tried**: one level down inside a block (L1); with an unsaved edit and its
autosave file (every refusal row compares the file's bytes and what stands beside the cell);
1366x768; the action log on; no display (the attribute's refusal is made only on a display: the
fallback is taken unasked, rows A7, B5); a file written before the change (E4: an older sheet
with no header line is read as it was).

## The simulator (COMMON.md, point 53, given while this item was closing)

The item needs no simulation. A bare `ngspice` in this shell is the link `~/.local/bin/ngspice`
into the user's ngspice tree, so whether a run of mine had started it was MEASURED, not argued:
a wrapper named `ngspice` (`/home/analog/gbs15/R9/D/countbin/ngspice`: it writes a line, then hands
on to the permitted copy in `/home/analog/gbs15/R9/simbin`) was put first on PATH and every suite
I had run was run once more, alone, on each arm (`count_runs.sh`, `count_runs.log`), then the
user's form with the simulators of MY settings copy pointed at the wrapper.

- **Starts counted: 0** in every suite on both arms (25 without a display, 26 with one) and 0 in
  the user's form. So no earlier run of mine started the linked binary.
- The method was tried on a case known to be positive: under `gated_xschem.sh`, `auto_execok
  ngspice` answers the wrapper, and one `ngspice --version` (the permitted copy) wrote one line
  (`p_path.tcl`, `ngspice_calls.log`). The launchers do not reset PATH for a suite.
- `start.sh` now puts `/home/analog/gbs15/R9/simbin` first on PATH, AND rewrites the simulator
  entries of its own settings copy (finding F3).

## The repair pass after the second reader (rulings `/home/analog/gbs15/R9/rulings9_D.md`)

The reader's report is `/home/analog/gbs15/driver/verify9_D.md` (0 HIGH, 1 MEDIUM, 5 LOW). Each
finding was reproduced first: the new rows were added to the two suites and run on the build as
the reader had it (`/home/analog/gbs15/R9/D/pass2/RED_*.log`), and each was red there.

**Functions and procs changed in this pass**

- `src/actions.c`: `descend_not_a_schematic()` rewritten; `get_sch_from_sym()` (the arm for a view
  picked in the form; the note of where the file comes from); `descend_no_sch_file()` (the
  attribute's words). Added: `descend_attr_file_words()`, and three file statics
  `descend_sch_origin`, `descend_sch_value`, `descend_sch_base` (written at the end of
  `get_sch_from_sym()`, read by `descend_no_sch_file()` and `descend_attr_file_words()`, which
  `descend_schematic()` reaches right after it).
- `src/xschem.tcl`: `descend_file_not_a_schematic` rewritten; `descend_text_records` added;
  `descend_text_not_a_schematic` (added by the first cut) is gone.
- The quiz bank and the registration lists are not touched by this pass.

**F1 (MEDIUM), repaired.** A line begins as a record also when a letter of the loader stands
alone on it (the loader passes over line ends), and the file is read on past 64 KiB until a line
says it; a file of more than 16 MiB with no such line is not judged and goes down as before. In
both tests. Rows `split`, `split-b`, `split-c`, `late`, `late-b`, `late-c` of the second suite
(red before: refused at `OK` and at `New tab`), and row S1's table (the lone letters `N`, `v`,
`K` now count; a split sheet; a sheet after 78 KiB of other lines; 84 KiB of prose is still
refused; a record after 80 KiB of comment lines). The reader's table of odd files was run
against this copy (`pass2/p_table_nofifo.tcl`, the named pipe left out; `pass2/table_pass2.log`):
of its 238 rows the 12 of `split` and `late` at the six doors that refused now go down (1 device
and 1 wire; 3 devices and 2 wires) and the other 226 read as in the reader's After table
(`pass2/tab_reader.txt` against `pass2/tab_mine.txt`); 48 rows are still refused as not a schematic.

**F2 (LOW), repaired.** Where the block's (or its symbol's) `schematic` attribute names a text,
a folder or a file that cannot be read, the sentence says that the attribute names it; the short
form is `correct or clear 'schematic' on '<block>' (q)` (`or clear` only where the cell's own
schematic can be opened), for an unreadable file with `make <file> readable` first. Rows A1
(rewritten), A2 (the cure `clear it`, followed: it goes down at once), A3 (a folder), A4 (a file of
mode 000), A5 (the cell's own schematic missing: clearing is not named). The symbol's wording
has no row.

**F3 (LOW), repaired** (one line of `get_sch_from_sym()`): a view picked in the form whose file is
gone, with the cell's own schematic missing too, is refused with the file the form's line named
(`view-missing`, `Not going down: pick another view of 'x7' in the form. gone_view.sch is not
there.`). The cell's own view picked in the form keeps the sentence of issue 1982. Rows V1 (red
before: the refusal named `nosch.sch`) and V2 (a guard, green before) of the first suite, on a
display.

**F4 (LOW).** Rows A4 (first suite) and T7 (second) say what they hold (the level, the sheet,
the devices, the wires, the `*`); one Limits line in each issue file. The older write of the
autosave file at a refused `New tab` is not touched.

**F5 (LOW).** A Limits line in each issue file with the reader's measures; nothing built.

**F6 (LOW).** Issue 2009: the limit about the startup folder (it holds for `colib/gone.sch` too)
and a line for an attribute worked out by Tcl. Issue 2010: the loader's rule in place of "each on
a line of its own".

**The reader's point 4.** Issue 2010's Limits name the three doors of a hand that go down by the
verb with no fallback (`wviewer::hier_walk`, `ase::ui::var_find_walk`, `descend_hierarchy`). Not built.

**A red of my own in this pass, repaired before the last step.** The first try of F2 asked the
cell's own schematic with a third call of `get_base_sch_from_sym()`; row E8 of
`test_descend_doors_1228` holds that helper to its two calls and went red in the family run
(`pass2/first_try/fin_fam_nogui.log`: 33 PASS, 2 SKIP, 1 FAIL). The one call in `get_sch_from_sym()`
now stands before its `if(!file_exists)` and its answer is kept in the file static
`descend_sch_base` for `descend_attr_file_words()`; the run was stopped (my own job, by its
process group), the binary built again and the whole last step run anew.

**Not changed** (rulings `stays`, `CARD`, `CONFIRM CARD`): the question kept where `Yes` has a
sheet to open; how wide "not a schematic" is, beyond F1; the older defects beside the item.

**Runs of this pass**: the last step, after the last change of code (13:52 to 13:57 on 8 December;
`run_suites.sh` under `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, one suite
after another, started with the absolute path of this copy and a check of the folder; logs in
`/home/analog/gbs15/R9/D/pass2/`). No `FAIL`, no `TIMEOUT`, nothing rerun.

- my two suites, 3 times without a display (`fin_mine_nogui.log`): 6 of 6 PASS (16 and 29 checks);
  3 times on a display (`fin_mine_gui.log`): 6 of 6 PASS (36 and 34 checks); at 1366x768 under
  openbox (`fin_mine_1366.log`): PASS (36, 34); with the action log (`fin_mine_logdir.log`): PASS
  (36, 34).
- the reader's family without a display, its 34 suites and the fences `test_ase_simchoice_1395`
  and `test_fluid_capture_1817` beside them (`fin_fam_nogui.log`): 34 PASS, 2 that skip themselves
  for want of a display (`test_calc_refusal_ciw`, `test_cmdmode_descend_0201`), 0 red. The fences
  of COMMON.md are among them (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_no_untitled_litter`).
- the reader's family on a display, its 16 registered suites, my two and `test_no_untitled_litter`
  (`fin_fam_gui.log`): 19 of 19 PASS. `test_hi_descend`, the seventeenth of the reader's list, is
  not registered and prints no banner (finding F2 of the first pass); not run again.
- the reader's table of odd files at the last build (`table_pass2.log`): 238 rows, the 12 of
  `split` and `late` go down, the other 226 as in the reader's After table, 48 still refused as
  not a schematic; a refusal is no step of the undo list.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: both
  lists end at `test_no_untitled_litter`, no entry twice.
- Not run again in this pass: the user's form (`start.sh`, `form.tcl`); the full regression (the
  driver's). No step of this pass starts a simulation; the linked ngspice: 0 times.
- Coverage without a display, second suite: T6 to T8 and the rows `split-c`, `late-c` need one;
  first suite: V1, V2 beside those named before.

## What changed that nobody asked for (against the unrepaired code)

1. A folder under the schematic's name: token `schematic-file-unreadable` became
   `not-a-schematic`, and the words say it is a folder (issue 2010, Open 2).
2. The attribute's file missing AND the cell's own not to be opened: no question any more; before,
   `Yes` led to the refusal of the cell's own file and `No` to `view-missing`.
3. `descend_sure_refusal` answers 1 also for an attribute whose file is there and cannot be read
   (a sibling of the same rule: `Already open` was asked before that sure refusal).
4. The form's line for a device that is not a block shows words in place of a path, also where a
   file of that name exists.
5. A view picked in the form whose file is gone, with the cell's own not to be opened: no
   question; `descend_no_sch_file()` names the file.

## Decisions that are the user's

They are the Open lists of the two issue files (2009: five; 2010: four). The two that weigh most
are under "What the driver must decide".

## Gaps I know of

- ASE-L's way home (`ase::hier_redescend`) through a block whose attribute names a missing file or
  whose file is not a schematic was not driven; its suites (`test_ase_way_home_three_doors_1983`,
  `test_ase_way_home_is_asked_1957`) are green on both arms.
- Not driven: the form's `New window` (the same proc as `New tab`, `hi_descend_newwin`); File >
  `Open selected schematic in new window` in the user's form (rows A5, B3, T8 drive the proc);
  a second tab or a second ASE-L session window on the same bench; a read-only sheet; a campaign
  under way.
- The wording for a view picked in the form whose file went away has no row.
- The form's line does not mark a file that is there and cannot be read or is not a schematic.
- The brief names `test_descend_newwin_refusal_1773` and `test_dblclick_seed_1767`: no such files
  in this tree. Run in their place: `test_descend_newwin_return`, `test_hi_descend`,
  `test_cadence_descend_newwin_ro`, `test_context_menu_descend_refusal_0249`.

## Left after the closing read of the repair pass (papers only; no code in this last pass)

The closing read (`/home/analog/gbs15/driver/verify9_D.md`, section "Closing read of the repair
pass") found F1 to F6 and the reader's point 4 closed, and left two LOW notes, both in corners of
very large files. They are NOT repaired; issue 2010's Limits name them as the reader measured
them. **N1**: `descend_not_a_schematic()` and `descend_file_not_a_schematic` disagree for a text
sized between 16 MiB and 16 MiB + 64 KiB with no record line (the C test does not judge it and
the way down goes; the Tcl test asks its limit once per part read and says "refused"), so
`descend_sure_refusal` leaves the box `Already open` out before a tab that is then made. **N2**:
`descend_file_not_a_schematic` is slow on a large file with no line end (15 MiB on one line:
about 8 s at `New tab` and Alt+E against 0.35 s at `e`; just over the limit about 13 s more
before the way down goes).

## Findings

### F1 LOW: after `Yes` at the question the status sentence is cut (older; not cured)

`... This cell's own schematic file is bandgap_opamp.sch. Opened the cell's own schematic
instead.` measures 1402 px in a label of 874 (1920x1080) and 867 (1366x768): `logs/f1920.txt`,
`logs/f1366.txt`, the last `go x8` block. It is the minted sentence of `descend_view_missing_sentence()`
(issue 0979, ruling D5-4), which rows C3 and E3 of `test_descend_doors_1228` hold; the same cause
as the `No` sentence this item replaced. Not changed: it is the road the card kept.

### F2 LOW: three descend suites that are not registered print no banner (older)

`test_hi_descend`, `test_cadence_descend_newwin_ro`, `test_context_menu_descend_refusal_0249`:
`NORESULT` under `run_suites.sh` on both arms; the last has one `FAIL` line on a display. Their
output is the same on this build and on the unrepaired one (`un_*_mine*.log`, `un_*_before*.log`).

### F3 MEDIUM (for the other agents' rehearsals, not a defect of the product): the settings copy names the link by its absolute path

`/home/analog/gbs15/R8/reh/b/home0/.xschem/ase_simulators` registers five simulators (`v_50`, `v_52`,
`ng_w_stb`, `ver_53`, `v_54`), each as `/home/analog/.local/bin/ngspice`: the link into the user's
ngspice tree. A `PATH=/home/analog/gbs15/R9/simbin:$PATH` line does not redirect an absolute path,
so a rehearsal that uses that copy of the settings AND runs a simulation reaches the linked binary
whatever PATH says. Seen by reading the file (`grep -n ngspice` on it); not by running one. My
`start.sh` rewrites those entries in its own throwaway copy to the copy in `simbin`.

## What the driver must decide

1. **The question is kept where `Yes` has a sheet to open** (COMMON points 18 and 24: it worked
   cleanly); the brief says the attribute's refusal is sure, with no box. To drop the question:
   in `get_sch_from_sym()` take the `if(base_ok) { ... ask_save ... }` arm out (and rows A1, A3,
   A4, S1, C1, C2 of the suite, the issue file and the second quiz question follow).
2. With 1 kept, at the form's `New tab` `Already open` still comes before the question.
3. F1: the cut sentence after `Yes`: leave, or shorten the minted sentence (two rows of
   `test_descend_doors_1228` hold it).
4. "Not a schematic" is narrow on purpose (no line begins as a record): issue 2010, Open 1.
5. F3: every rehearsal that copies `home0` and runs a simulation needs its copy's
   `ase_simulators` rewritten (one `sed` line, in my `start.sh`); the PATH line alone is not enough.
