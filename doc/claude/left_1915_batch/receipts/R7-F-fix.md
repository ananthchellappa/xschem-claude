# R7-F: the file doors (issues 1959 and 1960)

Seventh round, item F. Copy `/home/analog/g7f` at `ec5d5d852`, nothing committed. Probes, logs:
`/home/analog/gbs15/R7/F/`. Both issue numbers are used.

## FOURTH PASS (after the landing: the `Tip of the day` came up over the box): what it changed, by full name

Copy `/home/analog/g7f`, a new clone at `b1f10213f` (the round merged), nothing committed. Probes,
logs, pictures: `/home/analog/gbs15/R7/F/p4/`. No C change: the binary is the one built at
`b1f10213f`.

- `src/startup_quiz.tcl`: `startup_quiz::launch_show` (it waits, uncounted, while a dialog holds
  a grab or the start line's offer is pending; the tries are counted only for a main window that
  is not on screen yet).
- `src/xschem.tcl`: `backup_offer_at_launch` (it notes whether a file is due:
  `::backup_offer_launch_due`); added `backup_offer_launch_pending`.
- `doc/claude/specs/startup_quiz.md`: the sentence on when the window appears.
- `tests/headless/test_file_doors_ask_1959.tcl`: band T (rows T1 to T5).
- Issue 1959 (one paragraph, Open 11). The quiz bank says nothing about when the tip comes: not
  changed.

**What decided the order before.** Two timers of the start. The offer: `backup_offer_at_launch`
schedules `backup_offer_launch_show` at 300 ms; it waits for the main window on screen, for no
grab and for nothing in hand. The tip: `startup_quiz::at_launch` schedules
`startup_quiz::launch_show` at 400 ms; it waited for the main window and for no grab, 25 tries
of 200 ms, and then showed the tip anyway. With the main window up in time the box came first
and held the grab; five seconds later the tip's tries ran out and it came up over the box. With
the main window late, whichever timer fired first after it was on screen came first.

**What decides it now.** `Tcl_AppInit()` calls the tip's `at_launch` and then
`backup_offer_at_launch`, both before any timer runs. The offer notes whether an autosave file
that can count stands beside a sheet of the start line; `backup_offer_launch_pending` is 1 from
then until the question was asked and answered (or given up after ten seconds with something
in hand). `startup_quiz::launch_show` does not show the tip while that is 1, nor while any
dialog holds a grab, and does not count those waits. So with a file due the offer is always
first and the tip comes after the answer; with no file due nothing holds the tip back.

**The other windows the start opens by itself in the user's form**: the Command window (lowest
in the stacking order); the Library Manager, opened inside `Tcl_AppInit()` before any timer (the
box is raised above it since the second pass); the tip (above). The rc's alert `Unable to open
file` (a sheet named on the start line that has no file; put up at idle, holds no grab) comes
before the box, and the box is raised above it: not driven. I searched `Tcl_AppInit()` and
`cadence::open_launch_sheet` for timers, not every file the rc sources.

**The other doors of the offer (point 2).** The tip is scheduled only at a start, so it can be
due while a box of File > `Open` waits only in the first seconds of a session. The cure is
general for that: the tip waits while ANY dialog holds a grab, however long (row T5: the offer
at File > `Open`, the tip due under it). What else that changes: at a start, a dialog that
holds a grab for more than five seconds (the `Already open` question, a Tk error box, a posted
menu) is no longer covered by the tip; the tip comes when it is closed, and a grab that never
ends keeps the tip away for that session. Listed as Open 11 of issue 1959.

**Rows, and how each was seen red.** The suite run against the Tcl of `b1f10213f` as the share
directory (`p4/share_old`: `git show HEAD:src/xschem.tcl` and `HEAD:src/startup_quiz.tcl`
beside links to the other files of `src/`; the same binary), `p4/red-T-disp.log`: T2, T3, T4,
T5 red, each reading `{1 0 1}` (the tip on screen while the box waits; the box not the topmost;
the box whole on the screen), T1 green. The rows use the product's own box and the product's
own tip, switched on for these rows alone (`::startup_quiz 1`, the start made a hand's by
`as_hand_launch`: the suites run as `--pipe` sessions, in which the tip declines).
- T1 no autosave file: the offer has nothing due and the tip comes. Its time is printed as a
  note: 446 ms after the start on the Tcl of `b1f10213f`, 452 ms now.
- T2 a newer autosave file, the box left waiting 6.5 s (longer than the tip's old patience):
  no tip, the box on top and whole (its question, its text, its three buttons inside the
  screen); after Cancel the tip comes, the file is left.
- T3, T4 the same answered Yes and No after 2.5 s, with the tip's patience cut to 0.8 s for
  these two rows (`startup_quiz::launch_tries 4`) so that they need no long wait.
- T5 the offer at File > `Open`, the tip due under that box.

**In the user's form** (`p4/start.sh`: `run.sh`'s exec line through `gated_xschem.sh` on a
private Xvfb with openbox; HOME a fresh copy of the rehearsal's copy of the user's settings; a
scratch copy of the workarea `p4/wa`; the driver `p4/tip.tcl` read from the rc of that HOME, no
`--command`; `p4/look-tip.log`):
- 1366x768, Cancel: the box at 523,288..890,763 after waiting 6.5 s, the tip not on screen,
  stacking `.ciw . .libmgr .__tk__messagebox`, the Library Manager at 1,52..761,512; the tip
  103 ms after the answer at 399,358..1012,763. Picture `p4/shots/s1366cancel.png`.
- 1920x1080, Yes: the box at 1077,382..1444,857, the tip not on screen, the same stacking; the
  tip 51 ms after the answer; the bench with its `*`. Picture `p4/shots/s1920yes.png`.
- Both looks were run twice: the first time my scratch workarea had no link to
  `xschem_libs_newsym` and the bench was drawn with `MISSING SYMBOL`; with the link (the
  pictures kept) the figures of the box and of the stacking were the same.

**Not driven:** the tip already on screen when a box of another door comes (the box is raised
above our windows by `backup_offer_box_front`; by the code, not by a row); the alert of a
missing sheet together with the box; a start with two sheets and the tip; `No` in the user's
form (rows T4 and the first rehearsal cover it).

Runs of the fourth pass: `/home/analog/gbs15/R7/F/p4/p4.log` (30 runs, all pass, none timed out, none hung at a box
or at a tip): `test_file_doors_ask_1959` 63 checks with a display, 16 without, 63 with
`--logdir`, 63 at 1366x768; `test_save_unwritable_says_1960` 18 / 10, 18 with `--logdir`, 18 at
1366x768; `test_startup_quiz` 501 / 416 (the only registered suite whose name holds `quiz` or
`startup`); the fences `test_issue_stamp`, `test_home_isolation`,
`test_ase_saved_results_1705`, `test_registered_banner_1626` (with `test_startup_quiz` the five)
and `test_backup_recovery` on both arms; on the display arm ten registered suites of other
families: `test_workarea_launch_sheet_1900`, `test_pdk_launcher`, `test_ciw_interactive_load`,
`test_untitled_autosave_1486`, `test_drag_abort_backup_1716`, `test_check_and_save`,
`test_go_back_readonly_1905`, `test_op_values_stay_on_way_up_1953`, `test_ase_core`,
`test_op_annot`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`info complete` holds for `src/xschem.tcl`, `src/startup_quiz.tcl` and the suite. The scratch
workarea `p4/wa` is removed.

## THIRD PASS (closing, small): what it changed, by full name

- `src/xschem.tcl`: `backup_offer_at_launch` (the start-line offer is declined only with no
  display, `--pipe`, `--command`, or a Tcl file in place of the sheet; `-q` never reaches it:
  `Tcl_AppInit()` has ended the session before). `--script` and `--nolog` no longer decline it;
  the special case for the workarea's own rc is gone.
- `src/cadence_style_rc`: `cadence::open_launch_sheet` is as at `ec5d5d852` again (the line of
  the second pass taken out; the file has no change).
- `tests/headless/test_file_doors_ask_1959.tcl`: rows M1 (`--command`), M2 (`--pipe`), M3 (a Tcl
  file), M3b (`-q`: the order in `Tcl_AppInit()`, read from the source), M1n (no display): not
  offered; M4 (`--script <a two-line Tcl file> <sheet>`) and M4b (`--nolog <sheet>`): offered;
  M5, M6 (the script of the start line edits, or loads another sheet, at 100 ms): nothing asked,
  nothing lost; M7 to M9 as before (an answer after a change loads nothing).
- Issue 1959: the start-line paragraph, Open 9 and the new Open 10 (the reader's P2, as
  measured). Nothing else was changed.

The tree's launchers, read: `tests/headless/run_suites.sh` and `tests/headless/full_audit.sh`
give `--pipe -q` on every arm; `tests/run_regression.tcl` gives `--pipe -q` (and `--nogui` on
the no-display lane); the tcases through `tests/test_utility.tcl` give `--nogui` with `--pipe`
or `-q` (`create_save.tcl`, `netlisting.tcl`, `open_close.tcl`); `tests/headless/gated_xschem.sh`
hands on its caller's arguments, and its callers in `tests/` run a stand-in binary. None starts
xschem on a display with a sheet and none of `--pipe`, `-q`, `--command`.

Runs of the third pass: `/home/analog/gbs15/R7/F/p3.log` (28 runs, all pass, none timed out; no box came up in
any suite): `test_file_doors_ask_1959` 58 checks with a display, 16 without, 58 with `--logdir`
and 58 at 1366x768; `test_save_unwritable_says_1960` 18 / 10, 18 with `--logdir`, 18 at
1366x768; the five fences (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
`test_ase_saved_results_1705`, `test_registered_banner_1626`) and `test_backup_recovery` on both
arms; on the display arm ten registered suites of other families:
`test_workarea_launch_sheet_1900`, `test_pdk_launcher`, `test_ciw_interactive_load`,
`test_untitled_autosave_1486`, `test_drag_abort_backup_1716`, `test_check_and_save`,
`test_go_back_readonly_1905`, `test_op_values_stay_on_way_up_1953`, `test_ase_core` (696),
`test_op_annot` (493). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## SECOND PASS (after the second reader, `/home/analog/gbs15/driver/verify7_F.md`): what it changed or added, by full name

- `src/actions.c`: `ask_new_file()` (the offer after a load into the window in front, for a name
  the file dialog gave).
- `src/save.c`: `backup_is_this_sessions()` changed (it asks whether a window HOLDS the sheet);
  added `backup_held_by_a_window()` (static) and `backup_disown_unheld()`.
  `backup_claimed_elsewhere()` and its callers are as they were.
- `src/scheduler.c`: `xschem_cmds_b` (the `backup` arm: new subcommand `disown`; the comment of
  `mine`).
- `src/xinit.c`: `Tcl_AppInit()` (the call says whether `--command` was on the start line).
- `src/xschem.h`: the prototype of `backup_disown_unheld()`.
- `src/xschem.tcl`: changed `xschem_recover_backup`, `backup_offer_at_launch` (one optional
  argument), `backup_offer_launch_show`, `backup_offer_launch_now`; added `backup_offer_read`,
  `backup_offer_changed_say`, `backup_offer_box_front`, `backup_offer_launch_note`.
- `src/cadence_style_rc`: `cadence::open_launch_sheet` (one line: it notes `::launch_rc_script`).
- `src/startup_quiz_bank.tcl`: the proof of `earlier-session-edits-offered` (one more clause).
- `tests/headless/test_file_doors_ask_1959.tcl`: bands H and M, `press_close`, `fill_dialog`,
  `door_open`; `tests/headless/test_backup_recovery.tcl`: row R3b put back as it was.
- Both issue files' last state; this receipt.

What each point of the repair brief got is in the section "Second pass" below; where the text
of the first pass further down says otherwise, that section and the issue files hold.

## What I changed or added, by full name (first pass)

**C**
- `src/save.c`: changed `hierarchy_modified()`, `ask_drop_unsaved()` (the levels above are counted
  and named whatever `autosave_backup` says), `save_schematic()` (one line: its alert); added
  `backup_is_this_sessions()`, `save_failed_alert()` (static). Comments of both changed functions.
  NOT touched: `write_backup()`, `descend_carry_check()`, `load_backup_as()`, `load_backup_mine()`,
  `level_backup_is_mine()` (item W's ground).
- `src/scheduler.c`: `xschem_cmds_b` (the `backup` arm: new subcommand `mine`), `xschem_cmds_l`
  (the `load` arm: the offer after an open that makes a tab or window; the `load_new_window` arm:
  the offer in both of its branches), `xschem_cmds_g` (a comment at `unsaved_levels`).
- `src/xinit.c`: `Tcl_AppInit()` (one call, after the tip of the day's).
- `src/xschem.h`: the prototype of `backup_is_this_sessions()`.

**Tcl** (`src/xschem.tcl`)
- changed: `xschem_recover_backup`, `save_readonly_sentence`, `save_readonly_say`, `check_and_save`.
- added: `backup_offer_words`, `backup_offer_at_launch`, `backup_offer_launch_show`,
  `backup_offer_launch_now`, `save_file_unwritable`, `save_unwritable_words`, `save_unwritable_alert`.

**Quiz** (`src/startup_quiz_bank.tcl`): added `close-in-block-asks-autosave-off`,
`earlier-session-edits-offered`, `save-unwritable-names-save-as` (topic `Saving and closing`, new:
`Files` is full); amended `save-on-read-only-names-make-editable` (its question now says the file
can be written; its explanation names the other case).

**Tests**: new `tests/headless/test_file_doors_ask_1959.tcl`,
`tests/headless/test_save_unwritable_says_1960.tcl`, both registered in `hcases` and `dcases` of
`tests/run_regression.tcl` (after `test_autosave_write_checked_1952`). Changed: row B7 of
`tests/headless/test_close_other_window_1720.tcl` (it asserted the behaviour the card replaces);
rows R3b and R3c of `tests/headless/test_backup_recovery.tcl` (not registered; `full_audit.sh`
globs it).

**Issue files**: `doc/claude/issues/1959-*.md`, `doc/claude/issues/1960-*.md`
(`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`).

## "Today", measured on the unrepaired code first

- **Close, autosave off** (card true). On the unrepaired build the suite's row C4 presses the
  window's close button (`main_window_close`) one level down with the bench edited and the
  autosave off: the PROCESS ENDED with no question (`NORESULT ... exit 0 -- binary never reported`,
  `red59-disp.log`). With the autosave on the same press asked `tb.sch: UNSAVED data: want to
  exit?` (row C3, green on both codes). Ctrl-w and File > `Quit Xschem` pressed inside the block
  did ask before (their own Save question on the walk up; probe N8c, which drove Ctrl-w's proc
  `close_schematic_window`). CORRECTED in the second pass: File > `Close schematic` is NOT that
  walk; in the user's menu it runs `xschem exit`, asked nothing before and removed the bench's
  autosave file, and asks now (the second reader's L1).
- **Offer** (card true for an open that makes a tab or window and for the start line). On the
  unrepaired build `xschem load -gui` with another sheet in front asked nothing and left the file
  (rows O6 to O12 red, `red59-disp2.log`). The box already existed for an open by hand INTO THE
  WINDOW IN FRONT (`xschem_recover_backup`, called from the `load` arm); that door is as it was
  but for the new words and rules.
- **Save as / Save alert** (cards true). With the Tcl of before as the share directory
  (`/home/analog/gbs15/R7/F/share_old`, `git show HEAD:src/xschem.tcl` beside links to the other
  files of `src/`): the alert read `file opening for write failed!` at `xschem save` and at
  `xschem saveas <the sheet's own file>` (rows A1, A3 red), the sentence named Edit > Make
  Editable on a file that cannot be written (A5, S3 to S6 red), Check and Save said `Check and
  Save: read-only, NOT saved` (K1 red) (`red60--nogui.log`, `red60.disp.log`).

## The rows and how each was seen red

`test_file_doors_ask_1959` (30 checks with a display, 13 without), run on the unrepaired build
before any source change:
- no display: red C2, O1, O2, O5, O13n (`red59-nogui.log`).
- display: the suite died at C4 (the close closed the editor: the defect itself). A copy with the
  close button replaced by `xschem ask_unsaved` (removed afterwards) gave red C2, C4, C7, C8, O1,
  O2, O5, O6, O7, O8, O10, O11, O12, O13, O15 (`red59-disp2.log`).
- guards, green on both: C1, C3, C9, O3, O4, O14, O16, E1. Added after the cure and not seen red:
  O9b (File > Save after Yes), O13b (two sheets on the start line). O11b (`xschem load -gui` as
  script text asks nothing when the open makes a tab) was red on my first cut, which asked there
  (`final-test_file_doors_ask_1959--logdir.out`).
`test_save_unwritable_says_1960` (18 / 10): red on the Tcl of before: A1, A3, A5, S3, S4, S5, S6,
K1, K3. Guards: A0.f, A2, A4, S1, S2, K2, W1, E1. A2b (nothing parked in the status bar's red
field) was added after my own first cut failed a family row (below). It was not run against that
first cut; a dump of the status bar on it read `file not writable: not saved` in that field.

## A finding made by this pass, and its repair

My first cut sent the alert's sentence through `xschem::notify -short ...`. That parks the short
form in the status bar's red field (`.statusbar.12`), which then takes 188 pixels from the status
line: row P1 of `test_autosave_write_checked_1952` went red on the display arm (the short forms
of that issue's refusals no longer fit; green with the unrepaired build). Now the sentence goes to
the Command window through `ciw_echo`, as the refusals of the way down do, and nothing is parked;
row A2b holds it. Check and Save's new branch parks the same short form as the Save doors of
issue 1950 do on that sheet (`read-only: not saved`), no new one.

A second one: the first cut asked on every `xschem load -gui` that makes a tab. ASE-L's own open
of the design window (`ase::ui::design_window`) is such a call and is not a door of issue 1954's
list; a box could have come up inside an ASE-L step. The new-tab road now asks only under the
mark of a hand (`already_open_by_hand`) or a reopen flag, the rule of the `load_new_window` arm;
row O11b holds it. The road into the window in front asks on `-gui` alone, as it always did.

## In the user's form

Their start line off screen (`run.sh`'s own command: `--script sky130A/cadence_style_rc` with the
sheet in `XSCHEM_WORKAREA_SHEET`, through `gated_xschem.sh`, no `--pipe`; a throwaway HOME, NOT a
copy of their settings), an autosave file put beside the bench of my copy and removed afterwards,
the product's own box read and pressed by a driver given as `--command`
(`look_start.tcl`, `look-start.log`):
- 1920x1080: box `Recover unsaved changes?` 300 ms after the launch, 367x475 at 1181,213. Yes:
  title `xschem [3] - tb_bandgap.sch*`, the file there (now this window's).
- 1366x768 (openbox): box at 373,189, buttons ending at y=656. Cancel: sheet as saved, file
  there. No: sheet as saved, file gone.
- The first cut's words stood 722 pixels tall (buttons ending at y=755 of 768): the words were
  cut and split into the box's question and its detail.
Not done in their form: the close button on the bandgap bench (driven on the suite's fixture
through `main_window_close`, the handler of that button), File > Open through its file dialog
(driven as `xschem load -gui`), and the Save as FORM (driven as `xschem saveas <file>`; the alert
itself was put up for real and measured at 1366x768: 726x169, `OK` ending at y=513).

## Cures named, followed

- `File > Save then keeps them` (the box's Yes): row O9b: saved, the cell's file holds the edits,
  the mark and the autosave file gone.
- `File > Save as, and choose another Library`: row W1: the copy is written, the window shows it,
  unmarked and editable, the first file as it was.
- Cancel at the close: rows C5, C6: the level, the block, the file as they were; the way up gives
  the bench with its edit and its `*`.

## Neighbouring states tried (`probe_neigh.tcl`, `probe-neigh.log`, at 1366x768)

- two levels down, the top edited; the top and the middle edited: the close asks and names them.
- a block reached by the way down beside a newer foreign file: nothing asked, the block as saved;
  the first edit in the block replaces the file (as before).
- a sheet whose file is read-only on the disk, Yes at the offer: the sheet comes EDITABLE with
  its `*`; File > Save answers with the new alert.
- a symbol with a newer `blk~.sym`: offered, Yes gives it marked.
- the bench edited in one tab, opened by hand in a second: the `Already open` question, no offer.
- the autosave off: no offer (row O16); a script, `--pipe`, no display: nothing asked (O3 to O5,
  O6n, O13n, C4n).
- something in hand at the launch: the question waits (by the code: `xschem get ui_state`); not
  driven.
- Save as into ANOTHER folder that cannot be written (`probe_saveas2.tcl`): the alert, and the
  window has taken the new name, read-only, no file there (as before; see Decisions).
Not tried: a second ASE-L session window, a campaign under way, `Re-run Point` under way, a tab's
close button and a second window's own close with the autosave off beyond row B7 of
`test_close_other_window_1720` (a second window, the level above and the one on screen edited).

## The order of the questions at each close door (for the join with item Q)

- the main window's close button (`main_window_close`): `campaign_close_ask` (issue 1946's box
  while a campaign runs), then `xschem exit closewindow`, inside which the UNSAVED question is
  asked. I changed neither proc; only what `hierarchy_modified()` answers.
- a tab's close, a second window's close (`destroy_tab()`, `destroy_window()`): the UNSAVED
  question, as before, now also with the autosave off.
- File > `Close schematic` (the user's menu: `xschem exit`) and the tab menu's Close: the UNSAVED
  question alone; it now comes with the autosave off too (before: nothing, and at File > `Close
  schematic` the bench's autosave file was removed). CORRECTED in the second pass.
- Ctrl-w, and File > `Quit Xschem` pressed inside the block: `hierarchy_close` walks up and asks
  its Save question per edited level, as before. Not changed. File > `Quit Xschem` pressed in
  ANOTHER tab asks the UNSAVED question about this one (`quit_ask_others`), now with the
  autosave off too.

## Decisions that are the user's

1. **Three answers in the box** (Yes, No, Cancel; Cancel the default and what Enter gives), where
   the old box had Yes and No. Why: a file of another session that is still open cannot be told
   from one left behind, and neither Yes nor No is safe then. The other way: two answers.
2. **An older autosave file is left where it is.** The old proc removed it with nothing said at an
   open by hand into the window in front. The brief: never remove such a file without the user's
   answer. The other way: remove as before.
3. **No offer with the autosave off.** The old box came up there; its Yes did nothing
   (`xschem load_backup` reads no file then) and its No removed the file. The other way: offer,
   and read the file on the user's Yes.
4. **No offer for a file whose sheet a window of this session holds** (on screen with its edits,
   or on its way up), nor over a sheet that is marked. RULED in the second pass: a file this
   session wrote for a sheet no window holds any more IS offered (my first rule, "a file this
   session wrote", shut out the Alt-2 road).
5. **OK at the close with the autosave off removes the autosave file of the level above** (it is
   named now, and OK drops what is named, the ruling of 2026-11-28). Row B7 of
   `test_close_other_window_1720` asserted the opposite and was changed.
6. **`xschem exit` typed or in a script, with a display, not forced,** asks in that state now, as
   it does with the autosave on. `xschem get hierarchy_modified` answers 1 there.
7. **Check and Save**: the cure is named only where the file cannot be written (the card's
   `disk`); on a read-only sheet whose file can be written its line is the old one (the card's
   `also` was not chosen, the brief's line "Check and Save names the cure too" read as: for this
   cause).
8. **At the start line** every window the launch opened is asked about, the one in front last;
   another window is brought in front only when a counting file stands beside its sheet. RULED
   in the second pass: nothing with a script or a command on the start line. My reading of
   `--script`: the workarea's own rc is not a script (it is how `run.sh <sheet>` opens the
   sheet; it says so itself in `cadence::open_launch_sheet`); any other `--script` is.
   `--rcfile` and `--tcl` are not counted as scripts.
9. The alert says to choose a library; it does not pick one.
10. **ASE-L's own open of the design window is not asked** when it makes a tab or window (not a
    door a hand uses by issue 1954's list); when it reuses an empty window in front it asks, as
    before this issue. The other way: mark that open as a hand's.

## Defects met beside the item (not cured)

- File > `Close schematic` / File > `Quit Xschem` from inside a block: Cancel at the Save question
  leaves the window one level further up than it was (probe N8c: two levels down, the middle
  sheet edited, Cancel: the window is on the middle sheet). As before; the brief's "Cancel leaves
  everything as it was" does not hold at these two doors.
- `save_schematic()` takes the new name before it opens the file: Save as into a folder that
  cannot be written leaves the window under a name with no file (`probe_saveas2.tcl`).
- A sheet read from its autosave file comes editable although the cell's file is read-only on the
  disk (`load_backup_as()`, item W's ground; probe N1).
- The raw `file opening for write failed!` stays at `make_schematic()`, `create_sch_from_sym()`,
  `save_selection()` and the way up answered Save (`go_back()`).

- `CLAUDE.md` of the copy is over its own limit of 40,000 characters (`wc -c`); not touched.
- Row C4 of the new suite presses the main window's close button: if the cure is lost the editor
  closes and the suite ends there (scored as a death, not as one red row).

## What is left

- A look on the user's own screen at the box and the alert (pixels are theirs).
- The doors not driven one by one: the recent list, the Library Manager's Open, the file
  chooser, a tab's close button with the autosave off.
- A copy of the user's settings was not used for the look.

## Second pass: what each point of the repair brief got

**1. H1, File > `Open` asked nothing: DONE.** `ask_new_file()` loads into the window in front
with `open_in_new_window` off and never reached the offer. It now calls `xschem_recover_backup`
after that load, only for a name the file dialog gave and with a display; the Save question for
a marked sheet in front and the `Already open` question keep their places before the load.
Rows H6 to H15 invoke the File menu's `Open` entry, Ctrl-o (`xschem callback ... 111 ... 4`),
the toolbar's Open and the `+` tab's button, FILL THE REAL DIALOG `Load file` (the name typed
into its entry, `OK` pressed), with `open_in_new_window` 0 and 1, then press Delete and read
the autosave file from disk: Yes then Delete: the file holds the earlier session's edit and this
one (H7, H14); Cancel then Delete: the first edit replaces the file, as the box says (H9); No:
the file is removed (H10). Red on the unrepaired build (`red59-pass2-disp.log`): H6, H7, H8,
H10, H11, H12, H13, H14.

**2. H2, the Alt-2 road: DONE as ruled.** `backup_is_this_sessions()` now answers through
`backup_held_by_a_window()`: a window shows the sheet marked and wrote the file last, or has the
sheet on its way up with its edits in the file. Rows H2.f, H2 (the road, then the recent list's
own command: offered, Yes gives the bench without the source), H4, H5 (a sheet a window holds,
on screen or on its way up: the `Already open` question only, the file untouched; rows B4 to B6
of `test_close_other_window_1720` pass unchanged). Row R3b of `test_backup_recovery` is back to
its form of before my first pass and passes.
A thing found on the way and repaired: on that road the first window still named the bench's file
as its own; cleared later, it REMOVED the file under the tab that had taken it (row H3 was red
on the first run of this pass: `{} nofile`). The offer now makes such a window give the file up
before it asks (`xschem backup disown`, `backup_disown_unheld()`), only for a file no window
holds.

**3. M1, the box under the Library Manager: DONE for this box.** `backup_offer_box_front` raises
the box once it is on screen and moves it inside the screen when it reaches past an edge. Row
H16 puts the Library Manager over the window, lets the PRODUCT'S OWN box come up and reads the
stacking order (red with the raise taken out: `{0 1 1}`; green at 1366x768 and 1920x1080). The
start line off screen with the windows placed as the reader found the user's
(`look_start2.tcl`, `look-start2.log`): at 1366x768 the order is `.ciw . .libmgr
.__tk__messagebox`, the box at 524,288..891,763, its buttons at y 727..755; at 1920x1080 the
box at 524,382..891,857, on top. No general rule was written.

**4. M2, the start line is for a hand: DONE as ruled.** (NARROWED in the third pass, see the
top: `--script` and `--nolog` no longer decline.) In this pass `backup_offer_at_launch` declined
with `--pipe`, `--command`, a Tcl file in place of a sheet, `--nolog`, and `--script` unless it
was the workarea's rc. It notes what every window shows (`backup_offer_launch_note`); at the timer
`backup_offer_launch_now` asks only about a window that still shows that sheet at the top level,
and `xschem_recover_backup` not about an edited one. The answer is checked against the sheet and
the FILE'S CONTENT as it was when the question was asked: changed, nothing is loaded and nothing
removed, and it is said. Rows M1 to M3 (declined), M4 (the user's start line: asked at the
timer), M5 (an edit at 100 ms: nothing asked), M6 (another sheet loaded at 100 ms: nothing
asked), M7 (an edit under the box, then Yes), M8 (the file written by another session under the
box, then Yes), M9 (the way out M8's sentence names, followed: File > Open again asks again and
Yes gives the file as it is now). The sentences, as the product prints them:

> 'tb.sch' was edited while the question 'Recover unsaved changes?' stood, so its autosave file no longer holds the edits that were offered. Nothing was loaded: the sheet is as it was, with the edit made meanwhile.

> 'tb.sch': its autosave file changed while the question 'Recover unsaved changes?' stood (another session wrote it), so it no longer holds the edits that were offered. Nothing was loaded and nothing was removed. Open the sheet again (File > Open) to be asked about the file as it is now.

A consequence the driver should know: a rehearsal that gives its driver as `--command` (mine of
the first pass, the reader's `go.sh`) is no longer offered anything at the start line. Mine now
comes from an rc file (`--rcfile <throwaway>/.xschem/xschemrc`, one option off the user's line).

**5. L1 DONE** (the issue file names File > `Close schematic`, the tab menu's Close and File >
`Quit Xschem` from another tab as cured; the order of the questions is corrected above).
**L2 DONE**: the close button is pressed with the editor's end stood in for (`press_close`):
on the unrepaired build row C4 is red, `{0 {} 1}` (nothing asked, the editor would have ended),
and the suite goes on (`red59-pass2-disp.log`: 34 red, a verdict).

**6. L3, L4 and the two older things: in the Open lists** (issue 1959, Open 2, 3, 6; issue 1960,
Open 2).

Not done in this pass: File > `Reload` as a door of the offer (not asked for; named in the
issue's Limits); a row for `Open last closed` and `Open most recent`; two xschem processes at
once.

## Runs of the second pass (the last state)

Everything through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, one at a time. A serial rebuild
(`nice -n 15 ionice -c 3 make -C src`) before the last runs compiled nothing: the binary is the
tree's. Logs: `/home/analog/gbs15/R7/F/p2.log` (the whole family, both arms) and `p2b.log` (after
the last source change: the late-answer sentence by its cause, rows M7 to M9, the quiz proof).
The load average was above 30 throughout; no suite timed out.

`p2.log`, display / no display:

| suite | display | no display |
|---|---|---|
| `test_file_doors_ask_1959` | ALL PASS; `--logdir` ALL PASS (56 checks) | ALL PASS (16) |
| `test_save_unwritable_says_1960` | ALL PASS (18); `--logdir` ALL PASS (18) | ALL PASS (10) |
| `test_backup_recovery` | ALL PASS | ALL PASS |
| `test_close_other_window_1720` | ALL PASS (137) | self-skips (no X) |
| `test_op_annot` | ALL PASS (493) | ALL PASS (486) |
| `test_ase_core` | ALL PASS (696) | ALL PASS (696) |
| `test_edited_sheets_say_it_1950` | ALL PASS (33) | ALL PASS (12) |
| `test_descend_refused_without_autosave_1951` | ALL PASS (53) | ALL PASS (49) |
| `test_autosave_write_checked_1952` | ALL PASS (36) | ALL PASS (34) |
| `test_already_open_question_1954` | ALL PASS (49) | ALL PASS (10) |
| `test_ase_campaign_stop_and_front_1946` | ALL PASS (38) | ALL PASS (18) |
| `test_op_values_stay_on_way_up_1953` | ALL PASS (27) | ALL PASS (25) |
| `test_drag_abort_backup_1716` | ALL PASS (112) | ALL PASS (74) |
| `test_untitled_autosave_1486`, `test_ciw_interactive_load`, `test_check_and_save`, `test_go_back_readonly_1905`, `test_raw_read_dispatch` | ALL PASS | ALL PASS |
| `test_backup_file`, `test_backup_hidden`, `test_readonly`, `test_hier_close_prompt`, `test_workarea_launch_sheet_1900`, `test_pdk_launcher` | ALL PASS | ALL PASS |
| fences `test_issue_stamp` (102), `test_home_isolation` (123), `test_ase_saved_results_1705` (92 / 79), `test_registered_banner_1626` (10) | ALL PASS | ALL PASS |
| `test_startup_quiz` | 1 FAILED in `p2.log`: row A15, MY new clause of the proof of `earlier-session-edits-offered` was a call broken over two lines; repaired; ALL PASS (467) in `p2b.log` | the same; ALL PASS (382) in `p2b.log` |

`p2b.log` (after the last source change), both arms: the two new suites (56 / 16 and 18 / 10, and both with `--logdir`: 56, 18), `test_startup_quiz`
(467 / 382), `test_backup_recovery`, `test_workarea_launch_sheet_1900`, the fences
`test_issue_stamp`, `test_home_isolation`, `test_ase_saved_results_1705`,
`test_registered_banner_1626`; display only: `test_close_other_window_1720` (137),
`test_already_open_question_1954` (49): ALL PASS, every one. After that a comment above
`backup_offer_words` was brought up to date; `p2c.log` reran the two new suites on both arms
and `test_startup_quiz`, `test_home_isolation` without a display.

The new rows at 1366x768 as well: `AUDIT_SCREEN=1366x768x24 ... test_file_doors_ask_1959`: ALL
PASS (row H16 measures the box over the Library Manager there).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Runs of the first pass

Everything through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, one at a time (private Xvfb 1920x1080,
openbox). Logs: `/home/analog/gbs15/R7/F/final.log`, `final2.log` (the last pass), `fam-*.log`.
The load average was 30 to 38 throughout; no suite timed out.

After the LAST source change (`final2.log` and the three runs of the 1959 suite before it):

| suite | display | no display |
|---|---|---|
| `test_file_doors_ask_1959` | ALL PASS (30 checks); `--logdir` ALL PASS (30) | ALL PASS (13) |
| `test_save_unwritable_says_1960` | ALL PASS (18) | ALL PASS (10) |
| `test_check_and_save` | ALL PASS (21) | ALL PASS (15) |
| `test_already_open_question_1954` | ALL PASS (49) | ALL PASS (10) |
| `test_ciw_interactive_load` | ALL PASS (12) | ALL PASS (12) |
| `test_workarea_launch_sheet_1900` | ALL PASS | ALL PASS |
| `test_backup_recovery` | ALL PASS | (pass before the last change) |
| `test_untitled_autosave_1486` | ALL PASS (13) | (before) |
| `test_drag_abort_backup_1716` | ALL PASS (112) | (before) |
| `test_close_other_window_1720` | ALL PASS (137) | self-skips (no X) |
| fences `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (382), `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10) | | ALL PASS |

Before the last source change (it narrowed one arm of `xschem load -gui`, nothing else), green
on both arms (`final.log`): `test_edited_sheets_say_it_1950` (33 / 12),
`test_descend_refused_without_autosave_1951` (53 / 49), `test_autosave_write_checked_1952`
(36 / 34), `test_hier_close_prompt`, `test_backup_recovery`; display only:
`test_op_values_stay_on_way_up_1953` (27), `test_startup_quiz` (467),
`test_ase_campaign_stop_and_front_1946` (38), `--logdir test_save_unwritable_says_1960` (18).
Earlier still, green and not rerun (`fam-nogui.log`, `fam-disp.log`): `test_backup_file`,
`test_backup_hidden`, `test_readonly`, `test_go_back_readonly_1905`, `test_raw_read_dispatch`,
`test_pdk_launcher`, `test_ase_campaign_stop_and_front_1946` (no display, 18),
`test_paste_modify_flag_0244`, `test_selflog_grep_guard`, `test_perform_action_reset_inst_prop`.

After that only comments in `src/xschem.tcl` changed (two figures taken out); rerun green on
both arms: the two new suites, `test_edited_sheets_say_it_1950`; display:
`test_autosave_write_checked_1952`; no display: the five fences (`final3.log`).

There is no `test_lib_readonly_1777` in the tree under that name; not run. `test_op_annot` and
`test_ase_core` (they name `load_backup` in passing) were not run. The full regression is the
driver's.

`git status --short` (after the second pass `src/actions.c` and `src/cadence_style_rc` are
modified too):

```
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_backup_recovery.tcl
 M tests/headless/test_close_other_window_1720.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1959-...md
?? doc/claude/issues/1960-...md
?? doc/claude/left_1915_batch/receipts/R7-F-fix.md
?? tests/headless/test_file_doors_ask_1959.tcl
?? tests/headless/test_save_unwritable_says_1960.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as I got it.)
