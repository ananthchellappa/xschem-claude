# R8-W: the way down into a block whose schematic is missing (issue 1982); the way-home sentence at three more doors (issue 1983)

**The last state is in `## Pass 2` at the end of this file** (a repair pass on the second reader's
findings): where it differs from the sections of the first pass below (its F1 and F2, the gap of
the line above the Campaign Results table, the path the sentence names), `## Pass 2` holds.

Item W of the eighth round, copy `/home/analog/g8w` (base `7d7b1da00`), not committed. Probes and
logs: `/home/analog/gbs15/R8/W/` (`logs/`, `p1_say.tcl`, `p2_form.tcl`, `p3_newtab.tcl`,
`before_share/` = the session window's Tcl before the change). Both issue numbers are used.

**Procs and C functions changed or added (full names)**

- `src/actions.c`: added `descend_refusal_say()` (static), `descend_no_sch_file()` (static), the
  file-static flag `descend_whole_ok`; changed `descend_missing_sym()` (the sentence and its short
  form for a symbol not found), `descend_schematic()` (asks `descend_no_sch_file()` when the door
  asks for the fallback; the flag around the missing-symbol guard).
- `src/xschem.tcl`: added `descend_refusal_sentence`; changed `hi_descend_finish` (the sentence in
  place of the raw line), `descend_refusal_said` (two more reasons), `hi_descend_newwin` (a refused
  way down takes its new window or tab down).
- `src/ase_window.tcl`: added `ase::ui::camp_left_above_said`; changed `ase::ui::camp_run`,
  `ase::ui::campres_rerun`, `ase::ui::optexport` (one call each).
- `src/startup_quiz_bank.tcl`: questions `descend-missing-schematic-stays`,
  `ase-way-home-campaign-doors` added; the `why` of `descend-refusal-said-once` corrected.
- Tests: new `tests/headless/test_way_down_refused_stays_1982.tcl` (both lists),
  `tests/headless/test_ase_way_home_three_doors_1983.tcl` (`dcases` alone: needs a display);
  rows changed: R5 of `test_in_hand_not_written_at_the_way_down_1956`, R27 and R28 of
  `test_descend_refusal_channel_0251` (they fenced the raw line's words); `tests/run_regression.tcl`.
- Issue files `doc/claude/issues/1982-*.md`, `1983-*.md` (stamps: `ok (0 problems)`).

## What is built

### Issue 1982

"Today", measured on the unrepaired build (`logs/1982.before.disp.log`, the first run of the new
suite): the form's road, the toolbar's road and the editor's own key `e` on a block whose schematic
file is missing all answered `load-failed` with the window at `{1 nosch.sch}` (one level down, an
empty sheet) after a box `Unable to open file`; the form's road said the raw line. A resistor, a
label and a symbol not found stayed on the sheet and said only the raw line (at the form's road).
The card's "Today" is right, and wider than it says: not only the form leaves the window down.

Now, at the doors that ask for the fallback (the form `Descend into ...` = the user's `e` and Edit >
Push schematic, the toolbar, the editor's own key and verbs, `xschem descend -fallback`, ASE-L's
way back down): `descend_no_sch_file()` refuses before anything of the path is built or written.
The window stays; token `schematic-file-missing`; the whole sentence in the Command window, the
short form in the status line (`descend_set_error` speaks it with a hold, the line
`xschem::field_say` uses; the form's road without a display says it through `xschem::field_say`).
A symbol not found and a device that is not a block say a sentence of their own (the wording is in
the issue file, copied from `logs/p1_say.after.log` and `logs/p2_form.after3.1366.log`).

Rows of `test_way_down_refused_stays_1982` and how each was seen red (first run, unrepaired
binary and Tcl): A1 A2 A3 A4 A5 A6 red (`load-failed`, `{1 nosch.sch}`, a box, the raw line);
A7 red in its first form (the window was one level down); B2 B3 C2 C3 C4 red (the raw line, the
older status words). A0, A8, B1, C1, C5, D3 are green before and after (preconditions and what
must still hold). A9 A10 (new tab), B4 (quiet walk), D1 D2 D4 (the cures followed) were added
after the repair and not seen red by a row; A9's "before" is `logs/p2_form.1920x1080x24.log`
(`windows=1->2`: the tab was left).

### Issue 1983

"Today", measured with the unrepaired `src/ase_window.tcl` (`logs/1983.before.disp.log`): C1, R1,
X1 green: the three doors DO go on from inside the block with the bench's autosave file read-only
(the points and the export are handed the netlist of the edited bench; the window is left on the
bench with the edit and its `*`): what the card said was only read is now pressed. C2, R2, X2 red:
no sentence over the status bar (only the notice of issue 1938 stood there), none in the form's
note. (C3 and R3 were red in that run only by a too wide match of mine, corrected.)

Now `ase::ui::camp_run` and `ase::ui::campres_rerun` call `ase::ui::camp_left_above_said`, which
calls issue 1957's `ase::ui::left_above_said $key 1` (the entry of issue 1940 with its `keep`: the
word stays `Running`; `ase::ui::set_status` at the end takes the line down and asks the notices
again) and writes the Campaign form's note, or the line above the table of Campaign Results
(`ase::ui::campres_say`). `ase::ui::optexport` calls `ase::ui::left_above_said $key` after its
`ase::ui::entry_done`. No new way of putting a line up; the rule of point 28 is not touched.

### What was run (last state unless said)

- `test_way_down_refused_stays_1982`: display 26 checks PASS, `--nogui` 23 checks PASS with 2 named skips
  (A6, A9 A10), `--logdir` PASS (`logs/mine.logdir2.log`; the first `--logdir` run was red: the
  rows counted every line the Command window was told; they now count the way down's own).
- `test_ase_way_home_three_doors_1983`: display 11 checks PASS at 1920x1080 and at 1366x768 under
  openbox (`logs/1983.after2.1366.log`: the form's Run button on screen under the longer note),
  `--logdir` PASS, `--nogui` PASS (2 checks, the rest a named skip).
- Family, display arm, all PASS: `test_in_hand_not_written_at_the_way_down_1956`,
  `test_descend_refused_without_autosave_1951`, `test_descend_refusal_channel_0251`,
  `test_notice_in_log_and_status_field_1970`, `test_ase_way_home_is_asked_1957`,
  `test_ase_netlist_in_block_unsaved_1935`, `test_ase_netlist_refused_in_edited_block_1937`,
  `test_cmdmode_descend_0201`, and the campaign suites of issues 1965, 1939, 1940 (form follows),
  1932, 1947, 1946, 1933, 1968 (`logs/fam2.disp.log`, `fam3.disp.log`, `fam5.disp.log`).
- Family, `--nogui`, all PASS: the same ASE-L suites and `test_autosave_written_beside_and_renamed_1958`
  (`logs/fam4.nogui.log`); `test_descend_doors_1228`, `test_descend_log_absorb`,
  `test_descend_inert_class`, `test_descend_symbol`, `test_op_annot` (`logs/fam6.nogui.log`).
- Fences on `--nogui`: see "The last step" at the end of this file.
- The form for real (`p2_form.tcl`, 1920x1080 and 1366x768): Edit > Push schematic invoked, the form
  `Descend into x9` shown with its path marked `(missing)`, OK pressed: the window on the bench,
  `*` kept, the autosave file byte for byte the same, no box, the short form in `.statusbar.1`.

### Neighbouring states tried

- A symbol in hand at the refusal (toolbar's road): it stays in hand, nothing is put down, nothing
  is written (`p2_form.tcl`, case 3).
- The form's New tab on a refused way down: see F1.
- The undo list after the refusal: `u`, `u`, `U`, `U` walk the wire and the block (row A7).
- An older scripted form: `xschem descend` with no fallback and the quiet walk are as they were
  (rows A8, B4; `test_op_annot` 486 checks).
- 1983: the ordinary trip (autosave file writable) says nothing (row N1).

## Gaps I know of

- **Not driven in the user's form** (their start line, a copy of their settings, their bench): neither
  issue. Everything is on the suites' benches and on the real form of the scratch bench.
- **The line above the table of Campaign Results at `Re-run Point`** is built and not seen: the
  stood-in campaign leaves no results, so the window has no table (row R2b is a named skip).
- **The simulator is stood in for** in the 1983 suite (`ase::campaign_run`, `ase::campaign_rerun`);
  the export is the real one (`README.txt` written).
- Not tried: a second ASE-L session window on the same bench (the other window is given no line by
  this change); a campaign under way in another session; two schematic windows; the autosave off;
  a read-only sheet; ASE-L's way back down into a block whose file went missing meanwhile
  (read: `ase::hier_redescend` raises its "stranded" sentence with the new reason, now on the bench).
- The cure "put that symbol file back and open the sheet again" was not followed; "save a new
  sheet under that name" was followed by a file copy (row D1), not through File > Save as.
- The short form for a missing file is 695 px against a status line of 677 px at the scratch
  window's width (`p2_form`): the ways out are in view, the last four words are cut.
- A9, A10, B4, D1, D2, D4 were not seen red by a row (see above).

## Findings

### F1 (mine, cured in this pass; read it again) a refused way down into a new tab left the tab

The form's `New tab` / `New window` road (`hi_descend_newwin`) never took its new window down when
the way down was refused. Before this item a missing file "went down" there (an empty sheet in the
new tab); with the refusal the tab stood on a copy of the bench (`logs/p2_form.1920x1080x24.log`,
`windows=1->2`). Cured: when nothing was opened the window or tab is taken down as
`newwin_descend_failed` does, and the short form is said again in the window the user is back on.
This also takes the tab down for a resistor, a label and a symbol not found, which left one before
(older; same cause). The road into a new tab rewrites the bench's autosave file before it goes
down (the nets' names on the wires, same objects; `p3_newtab.tcl`, the diff in `p3out/`): older,
not changed, and why row A9 reads the file for what it holds.

### F2 (older, not cured) Open in new window says the reason in the program's words

`newwin_descend_failed` (Edit > Open in new window/tab, `open_sub_schematic`): `Open in new window:
cannot descend into the selected instance (schematic-file-missing)`. The whole sentence is in the
Command window just above it on a display. See it: select the block, `open_sub_schematic`.

### F3 (older, beside the item) `test_hi_descend` has no verdict line a driver reads

`run_suites.sh` scores it `NORESULT`; its own last line is `hi_descend headless: all checks passed`
(`logs/hi_descend.nogui.log`). Not registered. Not changed.

### F4 (older, beside the item) `test_descend_symbol` times out on the display arm

Not registered on either arm. On a display it stalls after row SNW5 at a box of
`load_schematic()` (`unable to open file: .../descend_parent.sym`); the same `TIMEOUT` is in the
sixth round's logs on the base tree (`/home/analog/gbs15/R6/Ov/logs/descend_symbol_gopw.log`).
Its rows on a symbol not found pass before the stall (`logs/descend_symbol.disp.log`), and it
passes on `--nogui`.

## What the driver must decide

1. **`xschem descend` typed with no `-fallback` still goes one level down** onto the empty sheet
   (`load-failed`). The brief lists the typed verb as a door; I kept it because row A7 of
   `test_descend_doors_1228` ("the protection row") and the walks of `src/op_annot.tcl` rely on it.
   The other choice: gate on the title bit instead of the fallback, and change row A7.
2. **Decisions that are the user's** (Open list of issue 1982): a block's schematic can no longer be
   made by going down into the empty sheet at these doors; the box `Unable to open file` no longer
   comes; a label at the editor's own key and the toolbar still says nothing (the fence of
   `test_descend_inert_class`); the raw line stays for the deepest level, a failed or cancelled save
   and a symbol with no schematic view. Issue 1983: the line goes when the campaign or the point
   ends (as at `Netlist and Run`).
3. **F1** widens the item (a new tab is taken down on every refused way down): keep or narrow.
4. **Three older rows were changed** because they fenced the raw line's words (R5 of the 1956
   suite; R27, R28 of the 0251 suite).
5. **The user's form was not driven**: a look step for both issues is owed before it is called done.

## Files changed (`git status --short`)

See the end of this file.

```
 M src/actions.c
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_descend_refusal_channel_0251.tcl
 M tests/headless/test_in_hand_not_written_at_the_way_down_1956.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1982-the-way-down-into-a-block-whose-schematic-file-is-missing-stays-on-the-sheet-and-the-refusals-say-a-sentence.md
?? doc/claude/issues/1983-run-campaign-re-run-point-and-export-for-optimizer-say-the-way-home-sentence-over-the-status-bar.md
?? doc/claude/left_1915_batch/receipts/R8-W-fix.md
?? tests/headless/test_ase_way_home_three_doors_1983.tcl
?? tests/headless/test_way_down_refused_stays_1982.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed to me.)

## The last step (after the last edit, 8 December, shortly after midnight)

`--nogui`, all PASS (`logs/final.nogui.log`, `final2.nogui.log`, `final3.nogui.log`,
`final4.nogui.log`): `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
(418), `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10),
`test_suite_watchdog_1403`, `test_way_down_refused_stays_1982` (23), `test_ase_way_home_three_doors_1983`
(2, the rest a named skip), `test_in_hand_not_written_at_the_way_down_1956` (52),
`test_descend_refused_without_autosave_1951` (49), `test_descend_refusal_channel_0251`,
`test_descend_doors_1228` (31), `test_ase_way_home_is_asked_1957` (24),
`test_ase_netlist_refused_in_edited_block_1937` (22), `test_notice_in_log_and_status_field_1970` (3),
`test_op_annot` (486), `test_descend_inert_class`, `test_descend_log_absorb` (23),
`test_descend_symbol`, `test_autosave_written_beside_and_renamed_1958` (21).

Display arm, all PASS (`logs/final.disp.log`, `final3.disp.log`): `test_way_down_refused_stays_1982`
(26), `test_ase_way_home_three_doors_1983` (11), `test_in_hand_not_written_at_the_way_down_1956` (56),
`test_cmdmode_descend_0201` (130), `test_ase_way_home_is_asked_1957` (29),
`test_descend_refused_without_autosave_1951` (53), `test_notice_in_log_and_status_field_1970` (11),
`test_ase_netlist_refused_in_edited_block_1937` (25), `test_ase_netlist_in_block_unsaved_1935` (33),
`test_descend_refusal_channel_0251`.

The first run of the last step was cut by my own outer bound of 170 s after four suites (the load
average was 48); the rest was run again with a wider bound and passed. The campaign suites of
issues 1965, 1939, 1940, 1932, 1947, 1946, 1933 and 1968 (`logs/fam3.disp.log`,
`fam4.nogui.log`) ran after the change to `src/ase_window.tcl` and before the last two small
changes (`hi_descend_newwin`, the flag `descend_whole_ok`), which touch nothing they call. The full
regression was not run (the driver's).

**A closing change after that step** (two lines in `descend_missing_sym()`: the arm for a symbol
that is there and declares `type=missing` has no sentence of its own, so it clears
`::descend_refused_msg` and `::descend_refused_brief`; without that, the form's road could take
an earlier refusal's sentence for it: read in the code, no row drives that arm). Rebuilt; after
it, all PASS (`logs/last5.disp.log`, `last5.nogui.log`): display `test_way_down_refused_stays_1982`
(26), `test_descend_refusal_channel_0251`, `test_in_hand_not_written_at_the_way_down_1956` (56);
`--nogui` the same three (23, sentinel, 52), `test_descend_symbol`, `test_startup_quiz` (418),
`test_issue_stamp` (102). The other suites of the last step ran before these two lines.

## Pass 2

Repair pass of 8 December 2026, 00:53 onward, on the second reader's report
(`/home/analog/gbs15/driver/verify8_W.md`) and the driver's rulings
(`/home/analog/gbs15/R8/rulings8_W.md`). Not committed. Probes and logs of this pass:
`/home/analog/gbs15/R8/W/logs/p2.*`, `p4_already.tcl`, and `uf/` (a copy of the reader's
user-form harness, pointed at my folder: the user's start line on a scratch workarea with a copy
of their settings; `uf/logs/`, `uf/shots/`).

**Procs and C functions changed or added in this pass (full names)**

- `src/actions.c`: `descend_no_sch_file()` (F2: a file that is there and cannot be read; F3: a
  primitive cell; F7: the path that is named). Tokens added: `schematic-file-unreadable`,
  `primitive-no-schematic`.
- `src/xschem.tcl`: changed `hi_descend_newwin` (F1, F6, the box), `newwin_descend_failed` (F5),
  `open_sub_schematic` (the box: its two calls of `already_open_beside_ask`),
  `descend_refusal_said` and `descend_refusal_sentence` (the two tokens); added
  `descend_refusal_brief` (F6), `descend_sch_home` (F7), `descend_sure_refusal` (the box).
- `src/startup_quiz_bank.tcl`: question `descend-primitive-cell-says-so` added (topic `Status
  line`).
- `src/ase_window.tcl`: changed `ase::ui::campres_rerun` (the call to
  `ase::ui::camp_left_above_said` moved to after `ase::ui::camp_rerun_mark`) and
  `ase::ui::camp_left_above_said` (its `results` arm); added `ase::ui::left_above_short`.
  **For the join with items K and R:** `ase::ui::campres_say` is not changed and is no longer
  called by this item; `ase::ui::camp_rerun_mark`, `ase::ui::campres_again_line` and
  `ase::ui::campres_run_line` are not changed. What this item writes at `Re-run Point` is the
  record of issue 1965's line, `dlg(<key>,camp,rerunline)`, and the label `<results>.run`, once,
  right after `ase::ui::camp_rerun_mark $key 1 ...` in `ase::ui::campres_rerun`.
- Tests: rows U1 U2 U2b U3, P1 to P5, O1 O2 O3, N1 N2, H1 H2, Q1 to Q4, W1 added to
  `tests/headless/test_way_down_refused_stays_1982.tcl`; R2b made to run and R3 widened in
  `tests/headless/test_ase_way_home_three_doors_1983.tcl` (the stood-in campaign now leaves an
  index, written with `ase::campaign_index_write`, so Campaign Results has a table).
- Both issue files corrected.

### F1 (HIGH) repaired: only a tab or window that THIS press made is taken down

**Where the take-down sits, for the join with item N:** in `hi_descend_newwin`. (a) `set
nwin_before [llength [xschem windows]]` stands directly before `xschem schematic_in_new_window`.
(b) `set made_here [expr {[llength [xschem windows]] == $nwin_before + 1 && $new_window_path ne
{}}]` stands directly after `set new_window_path [xschem get last_created_window]` and before
`xschem copy_hierarchy`. (c) The take-down is in the block `if {!$ok && [xschem get currsch] ==
$lvl0}` after `set ok [hi_descend_finish ...]`: the three lines that switch to, clear and destroy
`$new_window_path` are inside `if {$made_here}`. A guard of item N that returns before (a) when
every place is taken leaves all three untouched and still true. (d) One more place the two
items meet: the lines `set sure 0` ... `if {!$sure && ![already_open_beside_ask]} { return 0 }`
(the box not asked before a sure refusal, below) replace the single `already_open_beside_ask`
line at the top of `hi_descend_newwin`, where item N's count "before asking" goes too: N's
guard first, then these.

With every place taken nothing is made, `$made_here` is 0 and no tab is closed (row W1: a full
house of 20, the tab made last is there, the user is on `.drw`). **What the tab made last then
holds is not this item's:** without item N's guard `xschem copy_hierarchy` and
`newwin_restore_unsaved` still write the bench into it before the way down is tried (the older
take-over the reader names; its edits are lost there as on the base tree). Row W1 reads the count
and the tab, not its content.

### F2 repaired: a schematic file that is there and cannot be read

`descend_no_sch_file()` opens the file the way the load does (`my_fopen()`); when that fails the
way down is refused before the level is pushed: token `schematic-file-unreadable`, a sentence of
its own (rows U1, U2, U2b; the cure followed, U3).

### F3 repaired: a primitive cell is not told to save a schematic

A symbol of type `primitive` whose schematic is not there: token `primitive-no-schematic`; the
sentence says what it is and names Edit > Push symbol (rows P1, P2; P3 follows it; P4 is the
tree's `sky130_stdcells/inv_1`; P5: a primitive that has its schematic goes down as before).

### F4 repaired: the line above the table at `Re-run Point`

The short form (`ase::ui::left_above_short`: the editor's own short way out, then where the window
is) is put in front of issue 1965's line, in that line's record, after the mark has written it; it
stands through a repaint and goes when the point ends, is stopped or does not start (all three
pass `ase::ui::camp_rerun_mark $key 0` -> `ase::ui::campres_again_line $key 0`). Row R2b runs at
1920x1080 and 1366x768 and reads the line on screen with the Re-run Point button on screen; R3
reads both lines gone after the point.

### F5 repaired: File > `Open selected schematic in new window` ends on the sentence

`newwin_descend_failed` reads the block's name while its window stands, takes the window down as
before, selects the block again and says the refusal's own sentence (whole, once: not again where
the editor has said it) and its short form in the window the user is back on. The line `Open in new
window: cannot descend into the selected instance (<reason>)` stays only for a reason that has no
sentence (rows O1, O2, O3).

### F6 repaired: the block selected again; the short form for every reason at that road

`hi_descend_newwin` selects the block again after the switch back and says
`descend_refusal_brief`: the sentences of this issue and, for the refusals of issues 1951 and
1956, the editor's `::descend_refused_brief` (rows N1, N2).

### F7 repaired: the path that is named

For a block of a library whose cells are folders the whole sentence names
`<library>/<cell>/schematic/<cell>.sch` (`descend_sch_home`: where `cellview_resolve` looks first,
and where the reader's File > `Save as` wrote); elsewhere the file name alone (rows H1; H2 makes
that file and goes down).

### F8, F9, F10

F8: no change; a Limits line in issue 1982. F9: the rows above. F10: both issue files corrected
(issue 1983 no longer claims a line it did not show; issue 1982's Open 7 names every refusal).

### Red first (the new rows on the first pass's code)

The first pass's `src/actions.c`, `src/xschem.tcl` and `src/ase_window.tcl` (the driver's
`/home/analog/gbs15/R8/snap_W1/`) were put in the copy, built, and both suites run on the display
arm (`logs/p2.red.pass1.disp.log`); then this pass's files were put back (md5 checked) and built
again. Red there: U1 U2 U2b U3 (`load-failed`, a box, the raw line), P1 P2 P4
(`schematic-file-missing`, "save a new sheet"), O2 O3 (the program's words, nothing selected),
N1 N2 (nothing selected, no short form), H1 (the path in the symbol's folder), W1 (a tab closed),
R2b (issue 1965's line alone). Green there and now: O1, P3, P5, H2, R3 (what must hold either way).

### The point to measure: the box `Already open` before a way down that is then refused

Measured: YES, at both doors that open a block beside its bench (the form's `New tab` / `New
window`: `hi_descend_newwin`; File > `Open selected schematic in new window` and Alt-e:
`open_sub_schematic`). `already_open_beside_ask` was their first step, so the box came, was
answered OK, and then the refusal (the user's form, `uf/logs/p2_1366.txt`: `boxes=1` at A3, A4,
A8 and P3; `logs/p4_already.log`, section `question-off`).

Repaired, small: `descend_sure_refusal` (new, `src/xschem.tcl`, reads only) answers 1 when the
way down is sure to be refused before anything is opened: the symbol's type is not a block's (a
device, a label, a symbol not found), or, with no `schematic` attribute on the block or its
symbol, the cell's own schematic file is not there or cannot be read. The two doors ask the box
only when it answers 0 (`open_sub_schematic`: both arms that ask; `hi_descend_newwin`: the
schematic view, and only the type when the form goes into a view the user chose). Everything
else is asked as before: a wrong 1 would open a tab with no question, so it says 1 only for
these. After: `boxes=0` at A3, A4, A8, P3 in the user's form at 1920x1080
(`uf/logs/p2_1920.txt`), rows Q1 Q2 Q3; a block that has its schematic is asked and gets its tab
(row Q4; `logs/p4_already.log`, section `as-built`). Red: the same probe with the question stood
in for by 0 shows the box at every refused press. Limits line in issue 1982: the box is still
asked before a refusal that is not sure beforehand (a `schematic` attribute that names a missing
file, a chosen view, the refusals of issues 1951 and 1956).

### The user's form (the reader's harness, copied to `uf/`; their start line, a copy of their settings, private Xvfb with openbox)

A trap met on the way and worth a line: the first user-form run of this pass
(`uf/logs/p3b_1366.txt`) ran on a binary that still held the FIRST pass's `actions.c`: after the
red-first run I had put this pass's files back with `cp -p`, which kept their older time stamps,
and `make` rebuilt nothing. Seen because that run still told a standard cell to save a sheet;
`touch`, rebuilt, the token checked in the binary (`strings`), and every C result below is from
runs after that. That first run's lines on F4 stand (F4 is Tcl only).

- **F3**, 1366x768 and 1920x1080 (`uf/logs/p2_1366.txt`, `p2_1920.txt`, lines `P1`, `P2`): `e`,
  OK in the form on `sky130_stdcells/inv_1`: nothing changed on the bench, no box, token
  `primitive-no-schematic`, the status line whole (745 px of 874): `Not going down: 'xinv' (inv_1)
  is a primitive cell, it has no schematic. Edit > Push symbol shows its symbol.` The way it
  names, followed: Edit > `Push symbol` shows `inv_1.sym` one level down; Ctrl-e comes back.
  The same token and status line at the end of `uf/logs/p3b_1920.txt` (lines `P.`).
- **F5**, both sizes (lines `A8`, `P3`): File > `Open selected schematic in new window` on the
  block with no schematic and on the standard cell: nothing changed on the bench (the block still
  selected), the short form whole in the status line, the sentence once in the Command window, no
  `Open in new window: cannot descend ...` line; at 1920x1080, after the question was built, no
  box.
- **F4**, 1366x768 (`uf/logs/p3b_1366.txt`, lines 36 to 47) and 1920x1080 (`uf/logs/p3b_1920.txt`,
  the same lines, read 4 s and 11 s after the press): a real campaign of two points, a real
  table. After `Re-run Point` pressed from inside the block the line above the table reads
  `File > Save first (autosave file not writable): the schematic window is left on
  'tb_bandgap.sch', not back in 'x1'. Point 1 of 2 is being run again; to stop it pick Simulation >
  Stop in the session window, or press Stop in Simulation > Campaign…`, in view, with `Re-run
  Point` and `Close` in view; after the point: `The run written ...: 2 of 2 points ran, 0 failed.`
- **F1**, 1366x768 (lines `D`): 20 tabs, the last one `untitled-18.sch*`; `e`, `New tab`, OK on
  the block with no schematic: `exists=1 windows=20 current=.drw`. The tab is not closed. It then
  shows `tb_bandgap.sch*`: the older take-over (see F1 above), item N's to stop.
- **F2**, 1366x768 (lines `B-x7`): the unreadable schematic: nothing changed, no box, the status
  line whole (679 px of 874), at the form and at the typed toolbar command.
- **F6, F7**, both sizes (lines `A3`, `A4`): nothing changed on the bench after the refused `New
  tab` and `New window` (the selection kept); the whole sentence names
  `.../sky130_tests_ase/newblk/schematic/newblk.sch`.

### Gaps I know of (pass 2)

- **The older take-over at a full house is not stopped by this item** (the ruling: item N's guard).
  Until the two are joined, the form's `New tab` at a full house writes the bench into the tab the
  user made last (its own unsaved edits are lost there, as on the base tree) and then leaves it
  open. Seen in the user's form (`uf/logs/p2_1366.txt`, lines `D1`).
- `Re-run Point` stopped by hand and a point that does not start were not pressed: both pass
  `ase::ui::camp_rerun_mark $key 0`, which takes the line above the table down (read). A second
  session window was not opened in this pass (the reader's first run had one: it shows nothing of
  the line).
- The box `Already open` is still asked before a refusal that is not sure beforehand (issue 1982,
  Limits).
- The standard cell's sentence names its symbol file's cell as the instance gives it: `(inv_1)`
  in the user's library, `(inv_1.sym)` where the instance names the file.
- Not tried in this pass: two schematic windows on one cell; a refusal one level down; the
  autosave off at the new-tab road (row N2 drives the read-only autosave file).
- The user's-form copy shows the main window's status line partly off screen at 1366x768 (the
  window places of the copy, as the reader notes): the status line texts were read from the
  widget, with its width.

### What the driver must decide (pass 2)

1. **Join with item N before landing**: `hi_descend_newwin` is changed by both (the places are
   named under F1 above, (a) to (d)); N's guard is what keeps the user's last tab's content at a
   full house.
2. **The box `Already open` not asked before a sure refusal** is new behaviour at two doors of
   issue 1961 (`hi_descend_newwin`, `open_sub_schematic`): built because the ruling asked for it
   if small; it is Open 8 of issue 1982 for the user.
3. **The words for a primitive cell** (Open 4 of issue 1982), and that Edit > Push symbol is named
   as the one thing to do there (followed in the user's form).
4. **Join with items K and R at `Re-run Point`**: this item writes `dlg(<key>,camp,rerunline)` once
   after `ase::ui::camp_rerun_mark $key 1`; `ase::ui::campres_say` is no longer used by it.
5. **A third quiz question** (`descend-primitive-cell-says-so`) was added in this pass.

### The last step of pass 2 (after the last change to code and rows; 8 December, about 01:10 to 01:18)

One run of `/home/analog/gbs15/R8/W/family2.sh`, one suite at a time (`logs/p2.family.*.log`).

Display arm, 20 of 20 PASS: `test_way_down_refused_stays_1982` (47), `test_ase_way_home_three_doors_1983`
(12), `test_in_hand_not_written_at_the_way_down_1956` (56), `test_descend_refused_without_autosave_1951`
(53), `test_descend_refusal_channel_0251`, `test_notice_in_log_and_status_field_1970` (11),
`test_ase_way_home_is_asked_1957` (29), `test_ase_netlist_in_block_unsaved_1935` (33),
`test_ase_netlist_refused_in_edited_block_1937` (25), `test_cmdmode_descend_0201` (130),
`test_block_beside_bench_question_1961` (17), `test_close_other_window_1720` (137),
`test_ase_campaign_stop_entries_1965` (30), `test_ase_campaign_while_running_1939` (22),
`test_ase_campaign_form_follows_1940` (44), `test_ase_run_campaign_checks_1932` (25),
`test_ase_campaign_says_why_1947` (17), `test_ase_campaign_stop_and_front_1946` (38),
`test_ase_recreate_own_window_1933` (10), `test_ase_run_writes_and_deletes_1968` (30).

With the action log on (`--logdir`), 3 of 3 PASS: the two suites of the item (47, 12) and the 1956
suite (56).

`--nogui`, 30 of 30 PASS and one that skips itself without a display
(`test_close_other_window_1720`): `test_way_down_refused_stays_1982` (40, named skips A6, A9 A10,
Q1 to Q4), `test_ase_way_home_three_doors_1983` (2, the rest a named skip),
`test_in_hand_not_written_at_the_way_down_1956` (52), `test_descend_refused_without_autosave_1951` (49),
`test_descend_refusal_channel_0251`, `test_descend_doors_1228` (31), `test_descend_log_absorb` (23),
`test_descend_inert_class`, `test_descend_symbol`, `test_notice_in_log_and_status_field_1970` (3),
`test_ase_way_home_is_asked_1957` (24), `test_ase_netlist_in_block_unsaved_1935` (29),
`test_ase_netlist_refused_in_edited_block_1937` (22), `test_block_beside_bench_question_1961` (3),
`test_autosave_written_beside_and_renamed_1958` (21), `test_op_annot` (486), the campaign suites of
issues 1965 (9), 1939 (13), 1940 (0), 1932 (5), 1947 (7), 1946 (18), 1933 (2), 1968 (15),
`test_suite_watchdog_1403` (40), and the fences `test_issue_stamp` (102), `test_home_isolation` (123),
`test_startup_quiz` (419), `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).

The 1983 suite also passes at 1366x768 under openbox (`logs/p2.1983.a.1366x768x24.log`, 12 checks).
`tclsh /home/analog/gbs15/R8/check_lists.tcl /home/analog/g8w`: both lists well formed, no entry
twice. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. `git status --short`: the same
13 entries as after the first pass (no file added in this pass). The full regression was not run
(the driver's). The campaign run directories of the user-form probes were removed
(`uf/run/`); the rest of `uf/` (the harness copy, logs) is kept.

## Pass 3

A last small pass of 8 December 2026, 01:37 to about 01:45, on the reader's closing read (section
`## Closing read of pass 2` of `/home/analog/gbs15/driver/verify8_W.md`: 0 HIGH, 0 MEDIUM, 5 LOW)
and the driver's five lines. Not committed. No C was touched: nothing was rebuilt. Logs:
`/home/analog/gbs15/R8/W/logs/p3.*`.

**What changed (full names)**

- `src/xschem.tcl`: `descend_sure_refusal`, one test added (C2). Nothing else in `src/`.
- `tests/headless/test_ase_way_home_three_doors_1983.tcl`: rows R4 and R5 added (C5); its stand-in
  for `ase::campaign_rerun` reads `::rerun_mode` (`done`, `stopped`, `raise`).
- `tests/headless/test_way_down_refused_stays_1982.tcl`: row W1 no longer counts the sentence; row
  W1b added, which reads what the tab made last holds (C1, for the join).
- `doc/claude/issues/1982-*.md`: two Limits lines (C2's case among those still asked; C3).

### C2 repaired, the reader's one line

`descend_sure_refusal` answers 0 when `xschem get current_dirname` is a web address (or cannot be
read): on a sheet read from the web the way down goes on, so the box `Already open` is asked as
before. Read, not driven and with no row: a probe has no network (as the reader's finding).

### C3, C4: no build

C3 is a Limits line in issue 1982 (a `schematic` attribute that names a missing file at `New
tab`: the boxes say it, the status line of the window the user is back on stays silent, the
Command window has the raw line `(view-missing)`). C4 (the older words about another xschem
session, now also in that window's status line) is a card of the driver's; nothing here.

### C5 as rows

R4: the stand-in answers `stopped`; R5: it raises. Both read, while the point "runs", the
way-home short form on the line above the table (in front of issue 1965's line) and the sentence
over the status bar, and afterwards that the line above the table holds neither (R5: it holds
why the point did not start) and that the window is on the bench with the edit and its `*`.
Seen red with the first pass's `src/ase_window.tcl` put in for one run and taken out again
(`logs/p3.red.pass1.1983.log`: R2b, R4, R5 red; the file compared equal after).

### C1: not built toward; the row for the join

Row W1 now holds with or without issue 1988's guard (it reads the answer, the count, the tab's
presence and the window the user is on; the sentence count is gone from it, because the guard
refuses before the way down is tried). Row W1b gives the tab made last a sheet of its own
(`blk.sch`) with two wires not saved, and after the press reads its sheet, its wire count and
its `*`. It runs where `hi_descend_house_full` is in the tree (item N's guard), and is a named
skip otherwise. In this copy it prints: `it held {blk.sch 4 1} and holds {tb.sch 4 1}` (the older
take-over). **At the join W1b must run and be green; if it is a skip there, the guard's proc
has another name than `hi_descend_house_full`** (read in `/home/analog/gbs15/R8/snap_N2/`).

### The last step of pass 3

Display arm, all PASS (`logs/p3.last.disp.log`): `test_way_down_refused_stays_1982` (47),
`test_ase_way_home_three_doors_1983` (14), `test_block_beside_bench_question_1961` (17),
`test_already_open_question_1954` (49), `test_descend_refusal_channel_0251`.
`--nogui`, 10 of 10 PASS (`logs/p3.last.nogui.log`): the same five (40, 2, 3, 10, sentinel),
`test_issue_stamp` (102), `test_startup_quiz` (419), `test_registered_banner_1626` (10),
`test_ase_saved_results_1705` (79), `test_home_isolation` (123). The family named
`test_way_down_already_open` in the driver's message has no suite of that name in the tree: I
took it to be the suites of the box `Already open` (issues 1954 and 1961) and ran those. The
other suites of pass 2's last step were not run again (one Tcl test and rows changed). `git
status --short`: the same 13 entries. The full regression was not run (the driver's).
