# R14-J: the tree's own checks (issue 2275) — receipt

Item J of the third batch of the twelfth round. Test only: no file under `src/` is changed,
nothing is compiled, no proc or C function of the product is changed or added.
**A repair pass followed the second reading (rulings `/home/analog/gbs15/R14/rulings14_J1.md`,
report `/home/analog/gbs15/driver/verify14_J1.md`): it is `## Repair pass` at the end of this
file, and the sentences above it that it changed carry "(repair pass)".**
Copy `/home/analog/g14j` (a linked worktree at `fb0fa086e`), not committed. Clock (`date`):
start 15:52:51 on 13 December 2026; the limit was 130 minutes; the end is in "About my own
runs". Probes, logs and the runner scripts: `/home/analog/gbs15/R14/J/`.

**Procs and C functions of the product changed or added: none.**

Procs of the SUITES changed or added (all under `tests/headless/`):
`k_reset`, the stand-in `ciw_echo` (`test_rdw_window_1245`); `box_ms`, `box_win`, `box_why`,
`box_arm`, `box_offer_done`, `box_answer`, `box_mapped`, `box_look`, `box_late`, `box_wait`,
`box_end` in place of `box_then`, a counting wrapper of `::tk_messageBox` inside group T,
`busy_end`, and `start_both` (one argument, one switch) (`test_file_doors_ask_1959`); `um_sel` and a counting wrapper `check`
(`test_undo_move_keep_selection`); `check` (it counts its passes now) (`test_ciw`); `check`
(the same), `pc_puts_is`, and since the repair pass `pc_puts_bottom_is_tcls`, `pc_rm`
(`test_ciw_puts_capture`); since the repair pass `box_switches`, `box_answer_later`,
`box_stray`, and counting wrappers of `::backup_offer_launch_now` and
`::xschem_recover_backup` inside group T (`test_file_doors_ask_1959`); `fz_x`, `fz_y`,
`ht_wait_tip`, `ht_main`, and `ht_hover_tip` with one argument (`test_rdw_window_1245`);
`j_rm` (the new suite); `j_word`, `j_why`,
`j_rec`, `j_sel`, `j_mark_up` (the new suite).

## Cards

| card | chosen | state |
|---|---|---|
| `three-wrong-rows-of-an-unregistered-check` (D138) | `repair-and-register` | built: the three rows, the completion line, both lists |
| `test-only-checks-that-are-red-or-leave-a-file-where-no-gate-runs-them` (O41), thing 1 | `build` | built, for rows T2 to T5 (they share the wait); the miss came once in my own runs and is neither of the card's two: the product's offer ended without asking (F7) |
| the same, thing 4 | `build` | built; the fence holds it by text and by a child run |
| the same, thing 5 | `build` | built in part: the `Re-run Point` row and a campaign row are driven; the ORDER of the campaign's two calls is not seen by a row (measured: it leaves no trace) |
| the same, things 2 and 3 | looked into first | looked into; thing 2 not changed; thing 3 (the six tooltip rows on a small screen) CURED in the repair pass, R3 |
| EXTRA 1 (`test_undo_move_keep_selection`) | make registrable, register, one row | built: both lists, rows U7; U7 seen red on a build in the repair pass, R4 |
| EXTRA 2 (`test_ciw`, `test_ciw_puts_capture`) | a verdict, a `skip:`, register | built: `dcases` alone (each needs a display and the session log); row PC6 has its third leg since the repair pass, R1 |

Issue file: `doc/claude/issues/2275-*.md`, stamped `claim=partial` (four things open, the fourth the product's; "five" stood here until the last pass),
`tree=fb0fa086e` (an ancestor of `fluid-editing` in the user's tree, checked with
`git merge-base --is-ancestor`). `NUMBERING.md` is not edited; in my copy it holds no line
that names 2275. No tip-of-the-day question: nothing a designer notices changes.

Every choice I built that no card spells out is in `## Choices of mine`, one line each.

## What is built

### 1. `test_rdw_window_1245`: three rows, the completion line, both lists (D138)

Before, on today's product (a copy of the unrepaired suite, `J/before/`, run with the session
log on): `RESULT: 3 FAILED (271 passed)`, rows K7, K8, HT5 (`logs/gx_before_logdir.txt`).
The look's cut (`/home/analog/gbs15/driver/look13_LB.md`, thing 2) is what is built:

- K7: `set K7_NCIW [llength $::K_CIW]` before the row's own `xschem unselect_all`, and the
  row reads it.
- K8: `k_reset` empties the recorder AFTER its `xschem unselect_all`.
- the stand-in `ciw_echo` ends with `return`.
- HT5: the third leg read "the wide field is the same as before the key". It now has two
  legs: the wide field holds `Click a device; ESC ends (Results window)`, and it is not what
  it held before the key. The row's name and the comment above it say issue 1970's rule.
- `OVERALL: ok (<n> checks)` before `RESULT: ALL PASS`.
- `"headless/test_rdw_window_1245"` in `hcases` and in `dcases`, each before the last entry;
  the two notes of `tests/run_regression.tcl` that said why it was in no list (at
  `test_rdw_seam_1245` and at `test_rdw_keys_1245`) say the
  new state.

Seen red on a product with the fault (`J/fault/rdw_faults.tcl`: the fault put into the
running product in memory, then the repaired suite of the tree; nothing of the tree written):

| fault | red rows |
|---|---|
| A: `rdw::pick_start` says no short form (issue 1970 taken out) | HT5 alone: the wide field reads `mouse = 630 -520 - selected: 0 path: .` (`logs/gx_fault_A_logdir.txt`) |
| B: a refused key tells the Command window its sentence twice; C: a key over a device that resolved tells a line too | K7, K8 (and K4, K12, which read the same things) (`logs/gx_fault_ABC_logdir.txt`) |

As the regression starts a case (`J/g1like.sh`: from `tests/`, a relative script path,
`env PWD=<an empty folder>`; the display lane with `--logdir`, the other with `--nogui`):
display `exit=0 banner_complete=1 banner_died=0 case_failed=0`, 274 checks, the startup
folder empty; without a display the same, 216 checks, no `skip:` line.

### 2. `test_file_doors_ask_1959`, rows T2 to T5: the box's own event (O41, thing 1)

`box_then` (a timer that looked every 50 ms, 400 times, and once more `hold` ms after its
first sight) is replaced by a binding on the class of the question box (`bind Dialog <Map>`),
a look `hold` ms after the box came, a bound of 20 s (as long as the 400 looks), and a trace
on the start line's own end mark (`::backup_offer_launch_done`). The row's wait is `box_wait`
(a `vwait` on the wait's own record, ended by the look, by the offer's end or by the bound),
then `launch_wait` as before; `box_end` ends the row's wait. A miss is one of:

- `offer-ended-without-a-box at=<ms>-after-the-arm …` (the start line's offer wrote its end
  mark and no box had come; read inside that write, so the offer's conditions are as it met
  them);
- `box-came-late no-box-on-screen=<ms>-after-the-arm …`, and `came-after=<ms>ms` when the
  box comes after the bound (it is then answered);
- `box-not-in-view-at-the-look came=<ms> looked=<ms> exists=… mapped=… state=…`;
- `box-never-came door-ended=<ms>-after-the-arm …` (row T5's door returned and asked nothing);
- `box-left-standing …` (the row gave up while the box stood: it is answered). (repair
  pass: this word is gone, no path reached it; `a-second-box-came` is new, and row T6.)

A box that comes after the row has its word (after the bound, or after the end mark) is
answered by a timer and its time is added (`came-after=<ms>ms`), so nothing stands behind a
row.

The first two and the fourth carry: `offer_done`, `main_viewable`, `grab`, `ui_state` (the
three things the offer calls busy), `backup_mine`, `modified`, `backup_newer_by`, `autosave`
(what the question asks of itself before it asks), `box_calls` and `box_said` (how often the
product called its box while the row waited, and what it answered or raised) and
`on_screen` (the windows of this xschem on screen).

**THE MISS, SEEN ONCE IN MY OWN RUNS, AND IT IS NOT ONE OF THE CARD'S TWO.** In the final
batch (`logs/rs_display_test_file_doors_ask_1959_final.txt`, 16:33, the display arm, the
load at 14 to 17 from other sessions; the suite's state then: the event wait, before the
trace was added) row T2 was red:
`box-came-late no-box-on-screen=20001ms-after-the-arm offer_done=1 main_viewable=1 grab= ui_state=0`,
and the row's last element read `tb~.sch` (the file left). No box came in 20 s and THE
OFFER HAD ENDED: `backup_offer_launch_show` writes that mark after its question returns or
when it gives up after its tries. So what the old row called `box-never-seen` is, at least
this once, the product's offer ending without asking; not a late box, not a box out of view.
That run's record could not tell "gave up after forty busy tries" from "found nothing to
ask" (or a raise inside its `catch`): the trace and the fields above were added for that, so
the next miss says it. Without a switch the suite passed in every other run of mine.
Finding F7.

Seen red, with the word of each miss (the suite's three switches, the last state of the
suite, `logs/rs_*_test_file_doors_ask_1959_last_ctl_*.txt`; without a switch the suite is
green on the three arms, table below):

| switch | red rows | the word |
|---|---|---|
| `T_1959_BOX_BOUND=100` (display) | T2, T3, T4 (`3 FAILED (61 passed)`) | `box-came-late no-box-on-screen=101ms-after-the-arm offer_done=unset main_viewable=1 grab= ui_state=0 backup_mine=0 modified=0 backup_newer_by=50s autosave=1 box_calls=0 box_said= {on_screen=. (xschem [3] - tb.sch)} came-after=308ms` (row T2) |
| `T_1959_BOX_HIDE=1` (`--logdir`) | T2, T3, T4, T5 (`4 FAILED (60 passed)`) | `box-not-in-view-at-the-look came=309ms looked=6809ms exists=1 mapped=0 state=withdrawn` (row T2; T5: `came=19ms looked=2521ms`) |
| `T_1959_OFFER_BUSY=1` (display; a window of the suite holds a grab for 14 s at the starts of T2 to T4) | T2, T3, T4 (`3 FAILED (61 passed)`) | `offer-ended-without-a-box at=10311ms-after-the-arm offer_done=1 main_viewable=1 grab=.t1959busy ui_state=0 backup_mine=0 modified=0 backup_newer_by=50s autosave=1 box_calls=0 box_said= {on_screen=. (xschem [3] - tb.sch), .t1959busy (held by the suite)}` (row T2) |

**A hole of my own wait, found by the third switch and closed.** My first cut of
`T_1959_OFFER_BUSY` held its window at row T1's start too (no question is due there), and
the suite stood until the launcher's time limit (`TIMEOUT … (after 200s)`,
`logs/rs_display_test_file_doors_ask_1959_post_ctl_busy.txt`; that run printed nothing
more). What stood, by the two probes after it: the offer's chain of T1's start gave up
INSIDE row T2 and wrote the end mark (`at=2424ms-after-the-arm` in row T2 with the first
cut put back in memory, `logs/gx_ctl_busy_allstarts.txt`); the row took its word
(`offer-ended-without-a-box`) and ended its wait; T2's own chain then asked, and no part of
the row answered a box that came after the end mark. Shown alone
(`J/fault/doors_mark_then_box.tcl`: the mark written 150 ms after T2 arms, in memory):
before the cure the suite stood at `Recover unsaved changes?` with the wait's state `ended`
until the wrapper's own end at 45 s (`logs/gx_mark_then_box_before.txt`); after it T2 is red
with `offer-ended-without-a-box at=150ms-after-the-arm … came-after=311ms` and the suite
ends in 17 s, `RESULT: 1 FAILED (63 passed)` (`logs/gx_mark_then_box_after.txt`). The cure:
the state after the end mark answers a late box as the state after the bound does; the
switch acts on the starts with a question due only, and each start ends the held window of
the start before it (`busy_end`). In the suite as it runs without a switch a start's chain
ends inside its own row (`launch_wait`, and row T1 waits for the tip, which waits for the
offer).

What the old row was: `box-never-seen` in two whole runs (the private tree's run of 11
December, row T4; this tree's run of 13 December, row T3, `TEST_LESSONS.md` section 5).

### 3. `test_coordlog_precision` leaves no file; the fence holds it (O41, thing 4)

What writes the file: the CHECK. It rotates a device of `xschem_library/examples/nand2.sch`
in memory and ends unsaved; the first edit writes `nand2~.sch` (the autosave). Only with the
session log on, because without it the check dies before the edit (`loglines` opens no file).

- Before: `run_suites.sh --logdir test_coordlog_precision` in my copy: PASS, and
  `xschem_library/examples/nand2~.sch` was there afterwards (I removed it by hand).
- The fence saw it: `test_no_untitled_litter` run while the file stood was red in row
  X2217-Q2, naming the file (`logs/rs_nogui_test_no_untitled_litter_with_nand2_tilde.txt`).
- The cure, in the check: `set ::autosave_backup 0` before the load; the cell found from the
  script's own place (it named `xschem_library/examples/nand2.sch` from the working folder:
  from any other folder it loaded nothing and its rows ran on an empty sheet); one row that
  the sheet is loaded and holds a device.
- The fence: `test_coordlog_precision` joins row X2217-Q1 by name (the text row: the guard
  before the first load) and row X2217-Q3 as a child (run with a log; the library's folders
  read after it; the one file it can write is removed again when it wrote it).
- Seen red: with the guard line taken out of the check for one run (and put back), the fence
  was red in X2217-Q1 and in `X2217-Q3 test_coordlog_precision … left={xschem_library/examples/nand2~.sch}`
  (`logs/rs_nogui_test_no_untitled_litter_guard_out.txt`); the fence removed the file.

### 4. A new suite: the short form at `Re-run Point` and at `Run Campaign` (O41, thing 5)

`tests/headless/test_short_form_at_rerun_point_and_campaign_2275.tcl`, on
`way_down_fixture_1956.tcl` and `campres_fixture_2087.tcl` (the bench, the session window,
Campaign Results, the Campaign form, a stand-in simulator that holds a point); in `dcases`
alone. Without a display: one `skip:` line and the fixture's two end rows.

- J2275-R1: the mark and its short form up, `ase::ui::campres_rerun`: `done`; while the
  simulator holds the point `Status: Running` and the short form over the bar; after it
  `Status: Ready` and the short form over the bar AGAIN.
  Red with the call taken out of `ase::ui::campres_rerun` in memory (`J/fault/short_form_faults.tcl`,
  fault R): after the point the line over the bar is empty (`logs/gx_sf_fault_RC.txt`).
- J2275-C1: the same state, `ase::ui::camp_run`: while the simulator holds the first point
  `Status: Running`, no short form over the bar or on record, the selection the last run, the
  mark gone; the same after the campaign.
  Red with the reset taken out of `ase::ui::camp_run` in memory (fault X): the short form
  stands through the campaign (`logs/gx_sf_fault_X.txt`).
  **NOT red with the two calls turned** (fault C: the status word first, the reset after it):
  the row reads the same at both moments. So the ORDER, which the card names, is not seen by
  this row, and I found no moment a designer could see it: a repaint asks the mark again
  (`ase::ui::viewaway_is`) and takes the short form down. Said in the suite's header, in the
  issue's Limits and in `TEST_LESSONS.md`.

### 5. `test_undo_move_keep_selection` (EXTRA 1)

- the completion line (the count is kept in the suite: `we_result` of
  `tests/headless/wireedit/fixtures.tcl` is the whole wire-edit family's and is not changed);
- `set ::autosave_backup 0`; `scratch.tcl` sourced (the watchdog; a scratch folder);
- both lists; `test_undo_move_keep_selection 1` in the guarded list of
  `test_no_untitled_litter` (row S1 by text, and run again there as a child);
- rows U7 (with the undo on the disk and in memory): a symbol sheet whose pins show their
  names; the text `A` selected, `xschem move_objects 0 40`, `xschem undo`, then one `xschem
  redo` and `xschem undo` more. Disk: `{text A 2}` before, `{text A 5}` after (the id is
  another one, the text is the same pin's name, it is the one selected object). Memory:
  `{text A 8}` before and after.
- As the regression starts a case: both lanes `banner_complete=1 case_failed=0`, 26 checks,
  the startup folder empty (before: `banner_complete=0 … startupfiles=1`, the reader's
  measurement in `/home/analog/gbs15/driver/verify13_WE2.md`, F6).
- **U7 is not seen red.** (repair pass: it IS now, on a build with the fall-back's line for
  texts taken out: R4.) The fall-back it holds is C (`pop_undo_keep_selection()`); no
  xschem was built with it taken out. What the row has instead: on the disk the id after the
  undo is another one than before, so no id of before can have selected the text.
- **Not done of point 111**: the row reads WHAT is selected (the text's string) and does not
  then act on it; no command reads a text's place, and a second move would only be read by
  the string again.

### 6. `test_ciw`, `test_ciw_puts_capture` (EXTRA 2)

- each: `scratch.tcl` and `arm_need.tcl` sourced, `arm_need <suite> {display log}` before the
  first Tk command; a count of the checks; `OVERALL: ok (<n> checks)` and `RESULT: ALL PASS
  (<n> checks)`; both names in the callers' list of `test_arm_need_2239` (its rows N- and L-
  start each on the arms it cannot run on);
- `test_ciw`: the two files of the tree it reads are found from the script's place (they
  were named from the working folder; from `tests/` the check died);
- `test_ciw_puts_capture`: the line that began `FATAL:` is a row (PC0) and a `RESULT:` line;
  its file is in its scratch folder (it was `/tmp/ciw_pc_<pid>.txt`); row PC6's second leg
  compares what `::puts` is after a typed line with what it was before. It asked for Tcl's
  own command; with `scratch.tcl` sourced `::puts` is the watchdog's wrapper, and the leg was
  red for that reason alone (seen: `RESULT: 1 FAILED (10 passed)`). (repair pass: that
  comparison alone was a weaker claim; the row has a third leg, R1.)
  The turned leg seen red: `J/fault/ciw_capture_fault.tcl` (after a typed line the product
  hands `puts` back inside one more wrapper): `FAIL: PC6 …`, `RESULT: 1 FAILED (10 passed)`.
- in `dcases` alone. As the display lane starts a case: `test_ciw` 50 checks, `test_ciw_puts_capture`
  11, each `banner_complete=1 case_failed=0`, the startup folder empty. As the other lane
  starts it: `RESULT: SKIP (no X: …)`, which is no completion: hence `dcases` alone.

## Looked into, nothing changed (O41, things 2 and 3)

**Thing 3, the six tooltip rows of `test_rdw_window_1245` at 1366x768: the check, by its
places.** (repair pass: cured, R3; what follows is the look before the cure.) Red there in 3 runs of 3 (the look's one, my two: the display and `--logdir`), the
same six every time: FZ11, FZ17, FZ18, HT9, HT12, HT15; green at 1920x1080. A probe that
changes nothing (`J/probe_tips.tcl`: a reader hung on `balloon_show` and on the suite's
`ht_hover_tip`) printed where each widget stood when its tip was asked for:

| row group | at 1366x768 | at 1920x1080 |
|---|---|---|
| FZ (the `aA` button of the Results window, the window put at `+1000+500` or `+600+<foot>`) | button at 1787,929 / 1387,739 / 1787,916: past the screen; pointer stopped at 1365,767 or 1365,753 over `.rdw.p.t`; no tip. With the window at `+0+0` in the same run: pointer over the button, tip up | button at 1787,929 / 1387,1051: on the screen, pointer over it, tip up |
| HT (the status field `.statusbar.10`, the main window made `600x761`) | field at a height of 820, below the screen's 768; pointer stopped at 767 over `.drw`; no tip | field at 749,952, pointer over it, tip up |

`balloon_show` shows no tip for a pointer that is not over the widget (its first line), which
is right. The rows' places are a larger screen's. Cure, by row: FZ11, FZ17, FZ18: the two
`wm geometry .rdw +1000+500` and the `+600` of the foot case worked out from `winfo
screenwidth`; HT9, HT12, HT15: the main window's height no more than the screen's less the
frame. About ten lines in three helpers and a run at both sizes: half an hour. Not built
(the card: looked into first; the regression's screen is 1920x1080, so the registration
stands).

**Thing 2a, `test_file_menu_log.sh`: the check's fixture is of an older product; six rows
never print.** A copy with one more `puts` (`J/fml/test_file_menu_log_probe.sh`): the line
that fails, "-gui load logs resolved file once", gives `xschem load -gui` the file its first
step has just loaded into the same window; the step added NO line to the log (`new` is
empty). After its third step (File > `Save`) the first xschem prints nothing more:
`process-1: 1 failed / 3 ok (want 9)`, so steps 4 to 7 (save-as, reload, clear, the log
sourced) are not checked at all. Its stand-ins are `load_file_dialog`, `save_file_dialog`
and `alert_`; the doors ask other things now (issue 1954's "already open", the save-as
road). Product or check, by row: step 2 is a question (should a `-gui` load of the file
already in the window write a line? today it writes none) that I do not decide; steps 4 to 7
are the check's (it stands somewhere its stand-ins do not reach; not traced). Size: a look of
its own, one to two hours. Nothing changed.

**Thing 2b, `test_descend_symbol` on a display: the check; it stands at an `Alert` box.**
A probe that changes nothing (`J/probe_descend_symbol.tcl`: a timer that lists the windows
on screen every 4 s): from the first tick to the timeout the windows are `.` and `.alert
[Alert]`, the last row printed is SNW5. The next step, SNW6 (`xschem symbol_in_new_window`
with nothing selected), raises the product's `alert_` box; without a display `alert_`
returns at once and the suite passes. The check stands in for `ask_save` only. Cure: a
stand-in for `alert_` that notes the sentence and returns (as `test_descend_doors_1228` got
in issue 2217), the completion line, and a work folder of its own (finding F3): half an
hour with the three arms. Nothing changed.

## Suites, three arms, the last state

Every start: `tests/headless/run_suites.sh [--nogui|--logdir] <suite>` in my copy, off screen
(`env -u DISPLAY AUDIT_DISPLAY=private`, a private Xvfb, 1920x1080x24, openbox), behind the
guard, niced, one at a time (`J/rs.sh`). The load of the machine was 10 to 17 throughout
(other sessions).

**The batch of 72 runs** (`J/final.sh`, 16:27 to 16:50, `logs/final.txt`; my suites, their
family, the fences):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_rdw_window_1245` | PASS 216 | PASS 274 | PASS 274 |
| `test_file_doors_ask_1959` (its state at 16:33) | PASS 16 | **FAIL 1 of 64** (row T2: the miss, finding F7) | PASS 64 |
| `test_coordlog_precision` (in no list) | NORESULT (no session log: as before) | NORESULT (the same) | PASS (its line has no count) |
| `test_short_form_at_rerun_point_and_campaign_2275` | PASS 2 | PASS 6 | PASS 6 |
| `test_undo_move_keep_selection` | PASS (26 by its completion line) | PASS (26) | PASS (26) |
| `test_ciw` | SKIP | PASS 50 | PASS 50 |
| `test_ciw_puts_capture` | SKIP | PASS 11 | PASS 11 |
| `test_no_untitled_litter` | PASS 30 | PASS 31 | PASS 31 |
| `test_arm_need_2239` | PASS 18 | PASS 25 | PASS 25 |
| `test_rdw_seam_1245` | PASS 49 | PASS 49 | PASS 49 |
| `test_rdw_keys_1245` | SKIP | PASS 107 | PASS 107 |
| `test_sel_away_short_form_2236` | PASS 6 | PASS 44 | PASS 44 |
| `test_audit_classifier` | PASS 75 | PASS 75 | PASS 75 |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_startup_quiz` | PASS 744 | PASS 829 | PASS 829 |
| `test_ase_saved_results_1705` | PASS 85 | PASS 98 | PASS 98 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_suite_watchdog_1403` | PASS 40 | PASS 40 | PASS 40 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_fluid_capture_1817` | PASS (its line has no count) | PASS (its line has no count) | PASS (its line has no count) |
| `test_regression_concurrency_1476` | PASS 70 | PASS 70 | PASS 70 |
| `test_selflog_grep_guard` | PASS 392 | PASS 392 | PASS 396 |
| `test_descend_doors_1228` | PASS 31 | PASS 33 | PASS 33 |

Two cells are not PASS, and a third thing is said:

- `test_file_doors_ask_1959`, display: row T2 red, once. It is the miss the card is about,
  seen in my own run (thing 2 above, finding F7), not a fault of the change. The suite was
  changed after that run (the record at the offer's end, the third switch, the late box
  answered); **its last state**, `J/post2.sh`, 17:05 to 17:10, `logs/post2.txt`:
  `--nogui` PASS 16, display PASS 64, `--logdir` PASS 64; and before the last cure, at 16:55,
  display PASS 64 and `--logdir` PASS 64 (`logs/post.txt`). Without a switch the suite
  passed in every run of mine but that one.
- `test_coordlog_precision` without the session log ends with no verdict, on both arms, as it
  did before the item (it needs the log; it is in no list; the fence runs it with one).
- `test_undo_move_keep_selection` and `test_fluid_capture_1817` print a `RESULT:` line with
  no count (the wire-edit fixture's); the first one's count is in its completion line.

**As the regression starts a case** (`J/g1like.sh`, `logs/post.txt`, `logs/post2.txt`; every
line `exit=0 banner_complete=1 banner_died=0 case_failed=0 startupfiles=0`):

| suite | without a display (`hcases`) | display lane (`dcases`) |
|---|---|---|
| `test_rdw_window_1245` | 216 checks | 274 |
| `test_undo_move_keep_selection` | 26 | 26 |
| `test_file_doors_ask_1959` (last state) | 16 (two `skip:` lines) | 64 |
| `test_arm_need_2239` | 18 (one `skip:`) | 25 |
| `test_no_untitled_litter` | 23 (nine `skip:` lines) | 32 |
| `test_short_form_at_rerun_point_and_campaign_2275` | not in that list | 6 |
| `test_ciw` | not in that list | 50 |
| `test_ciw_puts_capture` | not in that list | 11 |

**One test home for ten suites in the lane's order** (one `run_suites.sh --logdir` call:
the four entries before mine in `dcases`, mine, the last entry; `logs/seq_onehome.txt`):
`test_wave_emptied_undo_plot_2270` 43, `test_wave_emptied_zoom_door_2271` 40,
`test_form_stays_above_2272` 51, `test_opa_mismatch_sigma_2282` 73, `test_rdw_window_1245`
274, the new suite 6, `test_undo_move_keep_selection` PASS, `test_ciw` 50,
`test_ciw_puts_capture` 11, `test_no_untitled_litter` 31: ten PASS.

**After the door suite's last change** the fences that read the suites' text were run again
without a display (`logs/post2.txt`): `test_no_untitled_litter` 30 (and 31 on a display),
`test_home_isolation` 123, `test_selflog_grep_guard` 392, `test_registered_banner_1626` 10,
`test_suite_watchdog_1403` 40: all PASS. And, because the batch's runs without a display
were earlier than my last write to `tests/run_regression.tcl` (16:33:50) and to the issue
file, once more without a display (`logs/last2.txt`, 17:13 to 17:16):
`test_regression_concurrency_1476` 70, `test_audit_classifier` 75, `test_arm_need_2239` 18,
`test_issue_stamp` 102 (and 102 on a display): all PASS; and the four other fences of my
list that read every suite's text (`logs/last3.txt`, 17:16 to 17:17): `test_startup_quiz`
744, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817` PASS, `test_rdw_seam_1245` 49.
The fences were not run again on a display or with the log after the door suite's last
change (17:04:40), `test_no_untitled_litter` and `test_issue_stamp` on a display excepted.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (after the last edit
of the issue file). `/home/analog/gbs15/R14/check_lists.tcl /home/analog/g14j`: `hcases: 533
entries`, `dcases: 516 entries`, `dups=0` twice, `stray entries outside the lists: 0`.

Not run: the whole regression (the driver's).

## What changed that nobody asked for

Measured against the suites of `fb0fa086e` (`git diff --stat`: ten files changed, two new):

- `test_file_doors_ask_1959`: rows T2, T3 and T5 wait as T4 does (one proc was shared); a
  miss answers the box; the old timer's 20 s is now a bound from the row's arm; inside group
  T the product's box is called through a wrapper that counts the calls (taken off at the
  group's end); three switches in the environment (`T_1959_BOX_BOUND`, `T_1959_BOX_HIDE`,
  `T_1959_OFFER_BUSY`), each printing a `note:` line when set.
- `test_rdw_window_1245`: HT5's name says another thing (it named the old rule).
- `test_coordlog_precision`: the cell is found from the script's place; one more row (the
  sheet is loaded); its header's run line names the launcher.
- `test_no_untitled_litter`: row X2217-Q1's name gained a name; the row that removes a
  child's file removes `examples/nand2~.sch` too; one more child, one more guarded suite
  (so one more `N<i>` row at the end of its list).
- `test_arm_need_2239`: two callers more, so four rows more on a display.
- `test_ciw`: the two files it reads are found from the script's place; its `RESULT:` line
  carries the count.
- `test_ciw_puts_capture`: a row PC0 where a `FATAL:` line stood; its file in the scratch
  folder; PC6's second leg turned; its old last line (`PASS: ciw puts-capture (0
  failure(s))`) is KEPT, because `tests/headless/full_audit.sh` passes the suite on that
  line by name (found by a grep of `tests/` for the lines I had replaced; my first cut had
  dropped it).
- `test_undo_move_keep_selection`: `scratch.tcl` is sourced (the watchdog; `puts` is then
  the watchdog's wrapper in that suite); the header's run line names the launcher.
- `tests/run_regression.tcl`: seven entries and five notes; two older notes respelled (at
  `test_rdw_seam_1245` and at `test_rdw_keys_1245`).
- `doc/claude/TEST_LESSONS.md`: section 5, two bullets changed, five added.

Nothing a designer sees.

## Choices of mine (each one line: asked, chosen, the other option)

1. Thing 5's rows: asked "rows in `test_sel_away_short_form_2236`, or in a campaign suite";
   chosen a NEW suite on the campaign fixture (K edits 2236 at the same time, and that
   suite's library and the campaign fixture each define `check`, `group` and the counters);
   the other option: a campaign fixture inside 2236.
2. Thing 5, the state: chosen the mark's own call (`ase::ui::viewaway_note`) on a selection
   the suite notes; the other option: a saved result made, selected and moved away, and a
   reading door (needs a results file of the session and a viewer; rows W2236-1 to W2236-5
   do that).
3. Thing 5, the campaign row: the card asks for "the order of the campaign run's reset";
   chosen a row that holds the reset itself and a written limit for the order (it leaves no
   trace); the other option: no campaign row.
4. Thing 1: the card names row T4; chosen all four rows that share the wait (T2 to T5);
   the other option: T4 alone, with two waits in one group.
5. Thing 1, the bound: chosen 20 s from the row's arm (as long as the 400 looks it
   replaces); the other option: the product's own give-up (its forty tries).
6. Thing 1: a miss answers the box that stands (so no row leaves one); the other option:
   leave it and let the suite end at its time limit.
7. Thing 4: `test_coordlog_precision` is NOT registered; it is held by the fence (text row
   and child run); the other option: `arm_need` and a `dcases` entry of its own (Open 3).
8. Thing 4: the cell is found from the script's place (not asked; the fence's child starts
   it from another folder, where the old path loaded nothing).
9. D138, HT5: two legs (which sentence; not what stood before) where the look's cut had one.
10. EXTRA 1: the count for the completion line is kept in the suite; the other option: the
    fixture's `we_result` prints it (it is the wire-edit family's, about fifty files).
11. EXTRA 1: the U7 road by `xschem move_objects` (both arms) where the reader's probe
    pressed `m`; the other option: keys on a display, display arm only.
12. EXTRA 2: `test_ciw_puts_capture` row PC6 turned (before and after) because the watchdog
    wraps `puts`; the other option: not to source `scratch.tcl` there (no watchdog).
13. EXTRA 2: both in `dcases` alone; `hcases` would hold a `RESULT: SKIP`, which is no
    completion.

## Decisions that are the user's

None built. Open in the issue file: the six tooltip rows on a small screen (Open 1); whether
a `-gui` load of the file already in the window writes a line (inside Open 2).

## Findings

### F1 LOW, older (a check): `test_file_menu_log.sh` hides six rows behind its one red line
Above, thing 2a. Steps: `sh tests/headless/test_file_menu_log.sh` off screen; read
`process-1: 1 failed / 3 ok (want 9)`.

### F2 LOW, older (a check): `test_descend_symbol` stands at an `Alert` box on a display
Above, thing 2b. Steps: `tests/headless/run_suites.sh test_descend_symbol`: TIMEOUT.

### F3 LOW, older (a check): `test_descend_symbol` works in `/tmp/b6_descend_symbol_work`
A folder of a fixed name in the `/tmp` every session shares (it ignores `TMPDIR`); two runs
at once write over each other, and my one probe run wrote it (see "About my own runs").

### F4 LOW, older (a check): `test_coordlog_precision` named its cell from the working folder
From any folder but the tree's root it loaded nothing (`xschem load` of a file that is not
there gives an empty sheet and no error) and ran on an empty sheet. Cured here (thing 4).

### F5 LOW (papers): a comment in `tests/headless/full_audit.sh` and one in `test_audit_classifier.tcl` quote `test_coordlog_precision.tcl:62`
The line moved with my change; no row reads either comment. Not touched (neither file is
on my item's road).

### F6 LOW, older (the product, not on my road; not followed): a `-gui` load of the file already in the window writes no line in the session log
Seen in thing 2a's probe. Whether that is wanted (a replay then has nothing to do, which is
right if the load did nothing) is not measured here.

### F7 MEDIUM, older, the product, NOT UNDERSTOOD: the start line's offer of an autosave file can end without asking
Seen once (thing 2 above): on a display, the machine busy, a start with a newer autosave
file beside the sheet; no question box came and the offer's end mark was written; the file
stayed (the row read it there). Nobody is told, and a designer who starts on a busy machine
is then not asked; that File > `Open` on the sheet asks is held by the suite's rows H6 to
H13 and was not measured after this miss. Steps: `tests/headless/run_suites.sh test_file_doors_ask_1959` while the
machine's load is high, several times; a red row T2, T3 or T4 prints the record. It is the
likely cause of the two older `box-never-seen` (not proved). MEDIUM because it is the
product's and silent; it would be LOW if the record shows the offer's own forty tries met a
busy window every time (that is its written rule). Not followed further: test only.

(repair pass: the second reader forced the roads on which the product does this and measured
the loss; its F1, HIGH on its scale; the driver's card, not built here.)

(the hunt for T7: the miss SEEN in this suite is understood now. It was the suite's own
fixture, which stamped the bench's file again after the window had loaded it; when the
clock's second turned between, the editor marked the sheet as changed and the offer asked
nothing. Forced and cured, see `## The hunt for T7`. The product's rule behind it is one of
the reader's roads and stays the driver's card.)

### F8 LOW, older (checks; found in the repair pass, point 117): helpers of suites delete over a `glob` of a folder they name by a variable
`fresh` of `test_file_doors_ask_1959` (`file delete -force` over `glob -directory $::scratch
*~*`), and the fixtures `way_down_fixture_1956.tcl` and `campres_fixture_2087.tcl` delete by
names they worked out. Each folder comes from `test_scratch`, which is never empty today;
none is guarded as point 117 asks. Not mine, not touched. The three deletes my item wrote
are guarded (Repair pass).

## Gaps I know of

- U7 not seen red (C) (repair pass: seen red, R4); the selection not acted on after it is
  read.
- The order of the campaign's two calls: no row (measured: no trace).
- The new suite reads no Waveforms window.
- `test_file_menu_log.sh`: where its first xschem stands after step 3 is not traced.
- `test_coordlog_precision` without the session log still ends with no verdict.
- `TEST_LESSONS.md` was read in its section 5 whole and the other sections by their
  headlines, not whole.
- The suites were not run with a second copy at once (point 57), nor in the whole
  regression (the driver's); the display lane's one shared home (point 97) is shown by one
  sequence of ten suites, not by the whole lane. `test_rdw_window_1245` sets its own window size in its section HT.
- No look step, no rehearsal in the user's form: nothing a designer sees changes.

## Join

- `tests/run_regression.tcl`: `hcases` gains, before its last entry,
  `"headless/test_rdw_window_1245"` and `"headless/test_undo_move_keep_selection"`;
  `dcases` gains `"headless/test_rdw_window_1245"`,
  `"headless/test_short_form_at_rerun_point_and_campaign_2275"`,
  `"headless/test_undo_move_keep_selection"`, `"headless/test_ciw"`,
  `"headless/test_ciw_puts_capture"`. Run `/home/analog/gbs15/R14/check_lists.tcl` after the
  pick (in my copy: `hcases: 533`, `dcases: 516`, no entry twice, none outside a list).
- `tests/headless/test_arm_need_2239.tcl`: two lines in its `callers` list (`test_ciw`,
  `test_ciw_puts_capture`); another item that adds a caller adds its own line there.
- `tests/headless/test_no_untitled_litter.tcl`: one line in `guarded`
  (`test_undo_move_keep_selection 1`), one in `q_children` (`test_coordlog_precision`), one
  name in the removal loop behind row X2217-Q3 (`foreach q_cell {Q1 nand2}`: the one
  autosave file a child can write into the tree's examples folder; another item that adds
  a child with a file of its own adds its cell's name there), the
  name in row X2217-Q1's test and title. A suite registered by another item that edits its
  untitled sheet adds its own line to `guarded`.
- `tests/headless/test_sel_away_short_form_2236.tcl` is NOT touched (K's). Its row
  `W2236-6 ...AND AFTER A Re-run Point HAS RUN` still reads the call in the proc's body and
  says "no row here drives a campaign": true of that suite; the driven row is J2275-R1.
  If K respells the call in `ase::ui::campres_rerun` or the words of the short form, the new
  suite's `SHORT` and its row J2275-F follow (`ase::ui::viewaway_short_words`).
- G owns rows K7 and K9 of `test_replayed_quit_box_takes_keyboard_2227`: not touched.
- If the whole regression is red in `test_rdw_window_1245` in the display lane's shared home,
  the stop rule of the look holds: take its two entries out again and leave the rows' cure in.
- `doc/claude/TEST_LESSONS.md`, section 5: two bullets changed (the suite's registration;
  the flake of 13 December, with one sub-bullet added), five added at the section's end.
- `tests/headless/test_file_doors_ask_1959.tcl`, group T: `box_then` is gone. An item that
  adds a row there takes the new wait (`box_arm <answer> <hold>`, `box_wait`, `box_end`),
  and a start that has a question due is `start_both 1`.

## About my own runs

- **Clock** (`date`): start 15:52:51, this section written at 17:17:09, 13 December 2026. The
  guard (`ok_to_run.sh`) held my starts for 901 s in all (60, 300, 61 s before the batch;
  360 s inside it; 60 s in the follow-up; 60 s before one probe), so about 15 minutes of
  the time between the two clocks were waits.
- **One process tree at a time, every start behind the guard, niced, with a time limit, off
  screen** (a private Xvfb; `DISPLAY` taken out of the environment of every start). No bare
  `./src/xschem`. The whole regression was not run. No `kill`, no commit, no `git stash`,
  `git reset` or `git checkout -- .`. Nothing written in another tree; `NUMBERING.md` not
  edited.
- **Two starts of mine ran into their time limit.** (1) The probe of `test_descend_symbol`
  on a display, 45 s, at 16:24 to 16:25: that is the thing looked into (it stands at a box).
  (2) The first cut of my switch `T_1959_OFFER_BUSY`, 200 s (`run_suites.sh`'s limit), at
  16:51 to 16:54: a hole of my own wait, described and closed in thing 2. A third start was
  ended by its own wrapper after 45 s (`J/fault/doors_mark_then_box.tcl`, before the cure:
  intended).
- **`/tmp/Xschem.log*`**: ten files, the newest `Xschem.log.2` of 13 December 13:31:45, before
  my first start and at the end; none written, moved or deleted by me.
- **Autosave files (`*~.sch`, `*~.sym`) in my copy**: 0 at the start, 0 at the end. In
  between `xschem_library/examples/nand2~.sch` stood twice: after the unrepaired
  `test_coordlog_precision` run with a log (on purpose: the "before"; I removed it by its
  full path), and after the fence's run with the guard taken out (the fence removed it).
- **`/tmp/xschem_emergencysave_*`**: 132 folders `…_tb_*` dated 15:55:52 to 15:57:02, with
  135 folders `/tmp/xschem_web_*` in the same three minutes. Not mine by what I can tell: the
  runs of mine live then were `test_rdw_window_1245` and its fault copies, which load no
  sheet `tb`, and my runs of the door suite (whose sheet is `tb`) went on until 17:10 and no
  such folder is dated after 15:57:02. None removed.
- **`/tmp/xschem_web_*`**: single folders dated at 16:24, 16:25, 16:29, 16:39, 16:48, 16:51,
  17:10 and 17:17 at the last read (a second one of 17:10 was gone seven minutes later, so
  not every such folder is a dead session's). Those of 16:24, 16:25 and 16:51 fit my two
  starts that ran into their limit (a session ended from outside is the likely maker of a
  folder that stays); those of 16:29, 16:39, 16:48 and 17:10 fit my four runs of
  `test_suite_watchdog_1403`, which ends its children on purpose (by the time only; not
  followed); the one of 17:17 I cannot place. None removed (the rule).
- **`/tmp/b6_descend_symbol_work`** (dated 16:25:12) was written by the tree's
  `test_descend_symbol`, which my probe started once: the check's own folder of a fixed name
  (finding F3). It is outside my two folders; I did not remove it (every session shares the
  name).
- **`/home/analog/t14/j`** is empty. The 45 s limit of the probe left
  `xvfb-run.TTRzNj/Xauthority` there; I removed the file and the folder by their full paths.
  No process of that probe was left (`ps`).
- **Refused by the harness**: one command line of mine that began with `sleep 45;` (a wait
  before a read). I waited with a bounded loop on my own log's end line, as its message says.
  Nothing else was refused.
- `git status --short | wc -l` in my copy: 13 (ten files changed, three new: the issue file,
  this receipt, the new suite).

## What the driver must decide

1. The six tooltip rows on a small screen: the rows' places corrected (half an hour, test
   only) or the limit left (issue 2275, Open 1). (repair pass: corrected, R3.)
2. `test_file_menu_log.sh` and `test_descend_symbol`: cure the checks in a later item, or
   leave them in no list (findings F1 to F3).
3. `test_coordlog_precision`: a list entry of its own or the fence alone (choice 7).
4. Rows U7 without a red: accept, or have one xschem built with the fall-back taken out.
   (repair pass: built, red, put back: R4.)
5. Finding F7 (the product: the start line's offer ended without asking, once, on a busy
   machine): a look of its own at `backup_offer_launch_show` and `xschem_recover_backup`, or
   wait for the next red row, which now carries the offer's conditions.
6. Row J2275-C1 does not see the order of the campaign's two calls (choice 3): accept the
   written limit, or drop the row.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify14_J1.md`: 1 HIGH that is the
product's, 1 MEDIUM of the item, 7 LOW) the driver's rulings
(`/home/analog/gbs15/R14/rulings14_J1.md`, R1 to R7) were built in the order they give:
R1, R2, R3, R4, R6, R5. TESTS ONLY as before: `git -C /home/analog/g14j diff --stat -- src/`
is empty at the end (R4 changed one line of `src/select.c`, built, and put it back). Not
committed. COMMON.md point 117 was read before any row or probe was written.
Clock (`date`): start 18:43:19 on 13 December 2026; the end is in "About the repair pass's
runs" below.

### R1 (the reader's F2, MEDIUM): row PC6 of `test_ciw_puts_capture` has its third leg

The turned second leg ("`::puts` is the command it was before a line was run") is kept, and
a third leg asks what the row asked before the item, one level down: the command UNDER the
watchdog's wrapper (`::__wd_real_puts`, `tests/headless/scratch.tcl`) has no Tcl body, read
before the first typed line and after (`pc_puts_bottom_is_tcls`; without the wrapper the
same is asked of `::puts` itself).

- Red on the reader's state (`J/fault/pc6_global_capture.tcl`: a capture of `puts` standing
  before the suite's first line, never taken away, under another name than the product's;
  then the tree's suite, `--logdir`): `ok: PC6 ::puts is the command it was before …` (the
  weak leg passes, as the reader measured) and
  `FAIL: PC6 under the suite's wrapper `puts` is Tcl's own command … {before after} = 0 0`,
  `RESULT: 1 FAILED (11 passed)` (`logs/gx_r1_pc6_capture.txt`).
- Green without it: 12 checks on a display and with the log; without a display SKIP.
- The lesson in `TEST_LESSONS.md` teaches the strong form now (ask the command under the
  wrapper; "the same as before" alone is the weaker claim).

### R2 (F3): every state of the doors' wait answers a box that stands

(The last pass: this section's "names every such box" did not hold for a box that REPLACED
the row's own, because the wait told a box by its path alone; see `## Last pass`, M2.)

`box_mapped` of `test_file_doors_ask_1959` had arms for `armed`, `late` and `ended`. It has
one for every state now: `seen` (another window than the row's own box), and a `default`
arm for `answered`, `late-answered` and `off`. A box nobody waits for (`box_stray`) is
answered with Cancel by a timer that nobody cancels (`box_answer_later`), the row under way
gets the word `a-second-box-came at=<ms>-after-the-arm wait-state=<state> title=<title>`
(so it is red), and a new row **T6** names every such box of the group, also one that came
between two rows. `box_answer` presses the button asked for and, on a box of another kind
that has no such button, the first button it has.

**The reader's probe is a row: T7** ("a product that asks twice in one start"). For that one
start the question's own proc asks again after an answer that left the file; the row reads
`{both scheduled; a second question was asked; the look and the word; boxes nobody waited
for; the row's own bound had to answer; a box standing; the file; the tip came afterwards}`
and wants `{1 1} 1 {0 1 1 a-second-box-came} 1 0 {} tb~.sch 1` (it waits for the tip as rows
T2 to T4 do, so no tip window is left behind the row). It is BOUNDED by a timer of its own: a
box that still stands 9 s after the arm is answered by the row itself and the row is red
for it. The four switches are off for this row (it brings its own fault).

- **T7 red first**, on the wait as it was before this pass (`J/fault/doors_no_arm_for_a_second_box.tcl`:
  the tree's suite with the body of the wait's `default` arm taken out in memory): `FAIL: T7 …
  -> {{1 1} 1 {0 1 1} 0 1 {} tb~.sch 1}`: the second question was asked, the row has no
  word, and ITS OWN BOUND HAD TO ANSWER; the suite ends by itself in 32 s, `RESULT: 1 FAILED
  (65 passed)` (`logs/gx_f4_no_arm.txt`; the same before the row waited for the tip,
  `logs/gx_r2b_no_arm.txt`). With the arm: `ALL PASS (66 checks)`.

- Before (the reader's run, `Jv/logs/gx_doors_second_box.txt`): the second box stood with
  the wait's state `answered` until the start's own limit (rc 124 at 75 s).
- After, the same fault with the path written out (`J/fault/doors_second_box.tcl`: inside
  group T the offer asks a second time after EVERY Cancel; bounded by an exit of its own at
  70 s, which it did not need; run before row T7 was written): the suite ends by itself in
  23 s, `RESULT: 3 FAILED (62 passed)`:
  T2 `{0 1 1 a-second-box-came at=6816ms-after-the-arm wait-state=answered {title=Recover
  unsaved changes?}}`, T5 the same at 2516 ms, T6 both (`logs/gx_r2_second_box.txt`). With
  row T7 in the suite the same fault gives `4 FAILED (62 passed)`: T2, T5, T6 and T7 (its
  own start is then asked three times), 25 s (`logs/gx_f3_second_box.txt`).
- The word `box-left-standing` is gone: no path reached it (a row's own box is always
  answered by its look before the row goes on). The net stays without a word: a row that
  ended while its box waited would have it answered.

### R3 (F4, F5): the six tooltip rows of `test_rdw_window_1245` hold on both screens

- **Places from the screen.** FZ11, FZ17 (`fz_park_bottom`), FZ18: the Results window goes
  to `+[fz_x 1000]+[fz_y 500]` and `+[fz_x 600]+…`: the place asked for, or as far as the
  screen allows (`screenwidth - width - 12`, `screenheight - height - 60`). HT9, HT12, HT15
  (and the other rows of section HT that set the main window): `ht_main <width>`: the height
  is 761 where
  the screen has room and the screen's less 80 where it has not, and the window stands at
  `+0+0` (the reader's cut).
- **FZ18's last leg asserts the product's own rule.** `balloon_show` puts a pointer-anchored
  tip 20 px right of the pointer; where it does not fit there, its right-hand edge 20 px
  left of the pointer, never left of the screen's edge. The leg works out which applies
  from the MEASURED pointer, tip and screen width and asserts that one; the first word of
  the leg (and a `note:` line) says which: `fits-right-of-the-pointer` at 1920 columns,
  `mirrored-left-of-the-pointer` at 1366. No shorter tip, no skipped leg.
- **The wait is on the tip.** `ht_hover_tip` and row HT15 call `ht_wait_tip`: it ends when
  the tip's window is there; with no tip when no show is queued any more and the old wait
  (1650 ms) is over (the leg "after the mode ended the same gesture gives no tip"); and at
  8 s. Where a tip was owed and none came it prints what it saw. (HT9 calls `balloon_show`
  itself and waits for no delay: its red was the place alone.)
- **Both screens, the display arm, three runs each** (`logs/r3runs.txt`):
  `AUDIT_SCREEN=1366x768x24`: 274, 274, 274 (and a fourth before them; and 274 with the
  log); `1920x1080x24`: 274, 274, 274 (and a fourth). Every row green.
- **Red** (`J/fault/rdw_tip_faults.tcl`, the fault in memory, then the tree's suite, at
  1366x768):
  - M, the mirror 40 px (not 20) left of the pointer: `FAIL: FZ18 …`, `RESULT: 1 FAILED
    (273 passed)` (`logs/gx_r3_fault_M_1366.txt`); FZ18 alone.
  - L, the tip comes after 2600 ms (the product's delay is 1000): `RESULT: ALL PASS (274
    checks)` (`logs/gx_r3_fault_L_1366.txt`): the rows wait on the tip. A fixed count of
    about 2 s could not have met it.
  - N, no tip on a status field: HT9, HT12, HT15 red, each wait saying `note: HT no tooltip
    on .statusbar.10 after 1651 ms (a show still queued: 0; the pointer is over
    <.statusbar.10>; the field stands at 345,747 on a screen 1366x768)`
    (`logs/gx_r3_fault_N_1366.txt`).
  - The unrepaired rows at 1366x768: six red (the first pass's logs and the reader's).
- Issue 1655 has a dated sentence under its "not stable" line.

### R4: rows U7 red on a build; the arm-need rows and the fence's leg red in the copy

All in `J/r4.sh`, `logs/r4.txt`; every file changed for it was copied first and put back
from that copy by its whole path.

- **U7.** The line `case xTEXT: …` of the statement under "FALLBACK (rare)" taken out of
  `pop_undo_keep_selection()` (`src/select.c`; `git diff --stat -- src/`: `1 file changed, 1
  deletion(-)`), `make -C src` (guarded, niced, serial; one file compiled; the binary's md5
  begins `928319486e3c`): `test_undo_move_keep_selection` `RESULT: 3 FAILED` without a
  display and on one, the three rows the reader named:
  `FAIL: U7(disk) after undo the name of pin A is STILL the one selected object (after {})`,
  `FAIL: U7(disk) ...and after the redo, and after the undo once more … (redo {} undo {})`,
  `FAIL: U7(disk) ...and its id is ANOTHER ONE than before the undo … before 2 after )`;
  every `U7(memory)` row and U1 to U6 green (`logs/gx_r4_out_rows.txt`).
  Put back: `git diff --stat -- src/` empty, `cmp` with the copy: the same file; `make`: one
  file compiled, the binary's md5 begins `915c92a1b860`, the same as before the change;
  the suite `ALL PASS` on both arms.
- **`test_arm_need_2239`, its two new callers.** The line `arm_need … {display log}` taken
  out of `test_ciw.tcl` and `test_ciw_puts_capture.tcl`: without a display `3 FAILED (15
  passed)`: T1, N-test_ciw, N-test_ciw_puts_capture; on a display `5 FAILED (20 passed)`:
  those and L-test_ciw, L-test_ciw_puts_capture. Put back: 18 and 25.
- **The fence's leg "left a file".** The guard line taken out of
  `test_coordlog_precision.tcl`: `test_no_untitled_litter` `RESULT: 2 FAILED`: X2217-Q1 (by
  text) and `X2217-Q3 test_coordlog_precision ran, passed, and left no autosave file in the
  tree's library (left={xschem_library/examples/nand2~.sch} child said: RESULT: ALL PASS)`.
  The fence removed the file itself, through its removal that now refuses any other path
  (below); `/home/analog/g14j/xschem_library/examples/nand2~.sch` was not there after the
  run, so I had nothing to remove. Put back: 30 checks, PASS.

### R6 (F8): a miss's record explains itself

`box_why` holds, in the order the product asks: the three "busy" things; then what
`backup_offer_launch_now` asks first: `front=` (the window in front), `sheet_noted=`,
`sheet_shown=`, `same_sheet=`, `level=`; then `now_calls=`, `now_said=` and `recover_calls=`,
`recover_said=` (inside group T `backup_offer_launch_now` and `xschem_recover_backup` are
called through counting wrappers: the same answer, the same raise; the product calls the
first under a `catch`, so a raise in it was invisible); then the file's conditions, the
box's calls, the windows, and `switches=` when a switch is set.

- `box-never-came` has its switch: `T_1959_ASK_NOTHING=1` (the question's own proc answers
  "nothing to ask" at once). Rows T2 to T4:
  `offer-ended-without-a-box at=300ms-after-the-arm offer_done=1 main_viewable=1 grab=
  ui_state=0 front=.drw sheet_noted=tb.sch sheet_shown=tb.sch same_sheet=1 level=0
  now_calls=1 now_said=0 recover_calls=1 {recover_said=0 by the switch} backup_mine=0
  modified=0 backup_newer_by=50s autosave=1 box_calls=0 box_said= {on_screen=. (xschem [3] -
  tb.sch)} switches=T_1959_ASK_NOTHING=1`; row T5: `box-never-came door-ended=2ms-after-the-arm
  … recover_calls=1 {recover_said=0 by the switch} …`; `RESULT: 4 FAILED (62 passed)` in
  the suite's last state.
  So "asked nothing" (near 300 ms, the question's proc called once and answered 0) reads
  apart from "gave up" (near 10300 ms, no call at all).

### R5 (F7): papers

- "three notes respelled" was two (at `test_rdw_seam_1245` and `test_rdw_keys_1245`):
  corrected in section 1 and in "What changed that nobody asked for".
- The proc list at the top has the two `check` procs and the procs of this pass.
- `## Join` names the fence's removal loop.
- The four `T_1959_*` switches steer a REGISTERED suite: said in the suite's header, in its
  group T, in issue 2275 and in `TEST_LESSONS.md`; and the word of a red row names a
  switch that is set (`switches=`), so a variable left in a shell shows in the verdict.
- Row H16 keeps its own poll (`see_box`, another helper than rows T2 to T5 had: it reads
  the stacking order with the Library Manager): named as a Limit in issue 2275, not turned.
- The words "fall-back by place" (the reader's F6): the code takes the object at the same
  POSITION in its list; respelled in the suite, in the note of `tests/run_regression.tcl`
  and in issue 2275.

### Beside the rulings: point 117 in the suites of this item

Three deletes that my item wrote go through a helper that refuses any path but its own
named file: the fence's removal of a child's autosave file (`test_no_untitled_litter`: the
tree's root not empty and absolute, the file exactly `<root>/xschem_library/examples/<Q1 or
nand2>~.sch`, a plain file), `j_rm` of the new suite (its two files of the stand-in
simulator under its scratch folder), `pc_rm` of `test_ciw_puts_capture` (its one file). The
fence's guarded removal ran in R4 (it removed `nand2~.sch`). Not touched, older and not
mine: `fresh` of `test_file_doors_ask_1959` deletes with `-force` over a `glob` of its
scratch folder (`$::scratch`, from `test_scratch`); the fixtures' own deletes.

### R7: not built

F1 (the product's offer), F6 (the product: a pin's name selected with another object),
F9 (`test_coordlog_precision` stays the fence's child); row J2275-C1 as it is.

### The suites after the repair pass

Every start as before: `tests/headless/run_suites.sh [--nogui|--logdir] <suite>` in my copy, off
screen (a private Xvfb, 1920x1080x24 where no size is named, openbox), behind the guard,
niced, one at a time. The batch (`J/final2.sh`, `logs/final2.txt`): 76 runs through the
launcher, ended 19:20:55; the guard held it 0 s.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_rdw_window_1245` | PASS 216 | PASS 274 | PASS 274 |
| `test_file_doors_ask_1959` (its last state, with row T7: `logs/final4.txt`; in the batch, before T7: 16, 65, 65) | PASS 16 | PASS 66 | PASS 66 |
| `test_coordlog_precision` (in no list; the fence's child) | NORESULT (no session log: as before) | NORESULT (the same) | PASS (its line has no count) |
| `test_short_form_at_rerun_point_and_campaign_2275` | PASS 2 | PASS 6 | PASS 6 |
| `test_undo_move_keep_selection` | PASS (26 by its completion line) | PASS (26) | PASS (26) |
| `test_ciw` | SKIP | PASS 50 | PASS 50 |
| `test_ciw_puts_capture` | SKIP | PASS 12 | PASS 12 |
| `test_no_untitled_litter` | PASS 30 | PASS 31 | PASS 31 |
| `test_arm_need_2239` | PASS 18 | PASS 25 | PASS 25 |
| `test_rdw_seam_1245` | PASS 49 | PASS 49 | PASS 49 |
| `test_rdw_keys_1245` | SKIP | PASS 107 | PASS 107 |
| `test_sel_away_short_form_2236` | PASS 6 | PASS 44 | PASS 44 |
| `test_audit_classifier` | PASS 75 | PASS 75 | PASS 75 |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_startup_quiz` | PASS 744 | PASS 829 | PASS 829 |
| `test_ase_saved_results_1705` | PASS 85 | PASS 98 | PASS 98 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_suite_watchdog_1403` | PASS 40 | PASS 40 | PASS 40 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_fluid_capture_1817` | PASS (its line has no count) | PASS (its line has no count) | PASS (its line has no count) |
| `test_regression_concurrency_1476` | PASS 70 | PASS 70 | PASS 70 |
| `test_selflog_grep_guard` | PASS 392 | PASS 392 | PASS 396 |
| `test_descend_doors_1228` | PASS 31 | PASS 33 | PASS 33 |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |

Not PASS: `test_coordlog_precision` without the session log (no verdict, as before the item
and as the reader's F9 says; it stays the fence's child, R7); the two Command-window checks
and `test_rdw_keys_1245` without a display (their `skip:`).

**The door suite's four switches** (the last state, with row T7, which runs with the
switches off; `logs/rs_*_test_file_doors_ask_1959_f4_ctl_*.txt`; the words are those of the
batch's runs, `…_f2_ctl_*`, which read the same but for the milliseconds):

| switch | red rows | the word (row T2) |
|---|---|---|
| `T_1959_BOX_BOUND=100` (display) | T2, T3, T4: `3 FAILED (63 passed)` | `box-came-late no-box-on-screen=100ms-after-the-arm offer_done=unset … now_calls=0 … recover_calls=0 … switches=T_1959_BOX_BOUND=100 came-after=309ms` |
| `T_1959_BOX_HIDE=1` (`--logdir`) | T2 to T5: `4 FAILED (62 passed)` | `box-not-in-view-at-the-look came=307ms looked=6808ms exists=1 mapped=0 state=withdrawn switches=T_1959_BOX_HIDE=1` |
| `T_1959_OFFER_BUSY=1` (display) | T2, T3, T4: `3 FAILED (63 passed)` | `offer-ended-without-a-box at=10309ms-after-the-arm offer_done=1 main_viewable=1 grab=.t1959busy ui_state=0 front=.drw sheet_noted=tb.sch sheet_shown=tb.sch same_sheet=1 level=0 now_calls=0 now_said= recover_calls=0 recover_said= … switches=T_1959_OFFER_BUSY=1` |
| `T_1959_ASK_NOTHING=1` (display) | T2 to T5: `4 FAILED (62 passed)` | `offer-ended-without-a-box at=300ms-after-the-arm … now_calls=1 now_said=0 recover_calls=1 {recover_said=0 by the switch} … switches=T_1959_ASK_NOTHING=1`; T5 `box-never-came …` |

Rows T6 and T7 are green under each of the four.

**The 8 registered suites with the regression's own start line on their lanes** (`J/g1like.sh`:
from `tests/`, a relative script path, `env PWD=<an empty folder>`; `--nogui` for `hcases`,
`--logdir` for `dcases`; the rule of `tests/banner_rule.tcl`); every line
`exit=0 banner_complete=1 banner_died=0 case_failed=0 startupfiles=0`:

| suite | `hcases` start | `dcases` start |
|---|---|---|
| `test_rdw_window_1245` | 216 checks, no `skip:` | 274 |
| `test_undo_move_keep_selection` | 26 | 26 |
| `test_file_doors_ask_1959` (its last state) | 16, two `skip:` | 66 |
| `test_arm_need_2239` | 18, one `skip:` | 25 |
| `test_no_untitled_litter` | 23, nine `skip:` | 32 |
| `test_short_form_at_rerun_point_and_campaign_2275` | not in that list | 6 |
| `test_ciw` | not in that list | 50 |
| `test_ciw_puts_capture` | not in that list | 12 |

**One test home for ten suites in the lane's order** (`logs/seq_onehome_f2.txt`): the four
entries before mine (43, 40, 51, 73 checks), `test_rdw_window_1245` 274, the new suite 6,
`test_undo_move_keep_selection` PASS, `test_ciw` 50, `test_ciw_puts_capture` 12,
`test_no_untitled_litter` 31: ten PASS.

**`test_rdw_window_1245` at the two screen sizes**: under R3 above (on the display arm three
runs of three at each size after the rows' last change and one at each before it, one with
the log at 1366x768; all 274).

**After the batch** the door suite got row T7 (the reader's probe made a row), and T7 its
wait for the tip. Its runs since (`logs/final3.txt`, `logs/final4.txt`, each the suite's
state of that time; the last is final4): three arms 16 / 66 / 66 (twice), the regression's
start lines 16 and 66, the four switches (table above), T7 red on the old wait. The fences
that read the suites' text were run again without a display after the last change:
`test_no_untitled_litter` 30, `test_home_isolation` 123, `test_selflog_grep_guard` 392,
`test_registered_banner_1626` 10, `test_suite_watchdog_1403` 40 (final4); and after the
change before it also `test_startup_quiz` 744, `test_ase_simchoice_1395` 31,
`test_fluid_capture_1817` PASS, `test_regression_concurrency_1476` 70, `test_arm_need_2239`
18, `test_issue_stamp` 102, and `test_no_untitled_litter` 31 on a display (final3): all
PASS. The other fences were not run again on a display or with the log after row T7.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (issue 2275's stamp
reads `open=4`; issue 1655 has one dated sentence more and its stamp is as it was).
`check_lists.tcl`: `hcases: 533 entries`, `dcases: 516 entries`, `dups=0` twice, `stray
entries outside the lists: 0` (the pass adds no entry). `git diff --stat`: 11 files changed
(the ten of the first pass and issue 1655), three new; `git diff --stat -- src/`: empty; the
binary's md5 begins `915c92a1b860`, as before R4.

Not run: the whole regression (the driver's).

### Choices of the repair pass that the rulings do not spell out

1. R1: where the watchdog's wrapper is absent the third leg asks `::puts` itself; the other
   option: a red row when the wrapper is missing.
2. R2: a box nobody waits for is answered with Cancel (it changes nothing), whatever the
   row's answer; the other option: the row's own answer.
3. R2: TWO new rows (66 checks on a display): T6 names every box of rows T1 to T5 that
   nobody waited for; T7 is the reader's probe made a row, with a bound of its own (9 s) and
   the switches off. The ruling asks for "a row from the reader's probe"; the other option
   for T6: only the word in the row under way (a box between two rows then has no row).
4. R2: the word `box-left-standing` taken out (no path reaches it), the net kept without a
   word; the other option: keep the word.
5. R6: a fourth switch, `T_1959_ASK_NOTHING`, forces `box-never-came` (the ruling offered a
   switch or the word's removal).
6. R6: two more counting wrappers inside group T and `switches=` in every word of a miss;
   the other option: read only variables, which cannot see a raise under the product's
   `catch`.
7. R3: `ht_wait_tip` ends with no tip when no show is queued and 1650 ms are over, and at
   8 s; the other option: one fixed bound for both legs (the "no tip" leg would then cost
   the bound every run).
8. R3: the main window is also put at `+0+0` (the reader's cut), not only made lower.
9. R4: the one line `case xTEXT:` was taken out (the least the ruling names), not the
   whole statement.
10. Point 117: the three guarded deletes above (not asked by a ruling); the older delete in
    `fresh` not touched.

### About the repair pass's runs

- **Clock** (`date`): start 18:43:19, this section written at 19:44:10, 13 December 2026. The
  guard held my starts 241 s in all (60 s before R1's first run, 61 s inside the six runs
  of R3, 60 s in the check of the folders, 60 s before the door suite's last runs), so four
  minutes of the time between the two clocks were waits. The machine's load at my starts: 6 to 15.
- **One process tree at a time**, every build, suite and xschem start behind the guard,
  niced, under a time limit, off screen (`env -u DISPLAY AUDIT_DISPLAY=private`), serial
  `make`. No `kill`, no commit, no `git add`, no `git stash`, `git reset` or `git checkout`.
  Nothing written outside `/home/analog/g14j`, `/home/analog/gbs15/R14/J/` and my temp
  folder. No start of mine ran into its time limit in this pass.
- **Two builds** (R4): `make -C /home/analog/g14j/src` with one line of `src/select.c` out
  (one file compiled, 2 s) and with the file put back from the copy made first (the same);
  `src/select.c` is the pristine file again (`cmp`, and `git diff --stat -- src/` empty) and
  the binary has the checksum it had before.
- **Files of the tree changed for a red and put back** (R4), each from a copy made first in
  `J/r4/`, by whole paths: `src/select.c`, `tests/headless/test_ciw.tcl`,
  `tests/headless/test_ciw_puts_capture.tcl`, `tests/headless/test_coordlog_precision.tcl`.
  The fence's run with the guard out wrote `xschem_library/examples/nand2~.sch` and the
  fence removed it; I removed nothing by hand in this pass.
- **Deletes (point 117)**: no probe or script of this pass deletes anything. The three
  deletes inside suites that my item wrote refuse any path but their own named file
  (above).
- **`/tmp/Xschem.log*`**: ten files; the newest is `Xschem.log.3` of 13 December 18:00:07,
  before this pass's first start and at its end (the second reader names it as another
  session's); none written, moved or deleted by me.
- **Autosave files (`*~.sch`, `*~.sym`) in my copy**: 0 at the start of the pass, 0 at the
  end.
- **`/tmp/xschem_emergencysave_*`**: 194 folders `…_tb_*` and `…_blk_*` are dated inside
  this pass, in four bursts of one shape (five folders, then some forty at two a second):
  19:01:53 to 19:02:25, 19:04:11 to 19:05:57, 19:37:00 to 19:39:09, 19:40:30 to 19:41:59.
  They hold the bench of the door suite's family (read, not touched). NOT MINE by three
  measurements: `J/emg.sh` (read only: the folders dated from a run's start to its end are
  counted) gave none for the new suite, the door suite (with the log and on a display),
  `test_no_untitled_litter`, `test_arm_need_2239` and `test_rdw_window_1245`; my batch of
  19:27 to 19:35 ran the same starts as the one of 19:36 to 19:43 and no folder is dated
  inside it; and the fourth burst came while my runs were `test_home_isolation`,
  `test_selflog_grep_guard` and `test_registered_banner_1626` without a display. Another
  session's runs of that family, as the 132 of the first pass were. None touched.
- **`/tmp/xschem_web_*`, `/tmp/xschem_undo_*`**: xschem makes them itself and ignores
  `TMPDIR`. Dated inside this pass: the web folders of the four bursts above (about two
  hundred), single ones at other minutes, and seven undo folders. Some are most likely
  sessions of my runs that a suite ended on purpose (`test_suite_watchdog_1403` ran five
  times; the fences start children); the names do not tell mine from other sessions'. None
  removed (the rule).
- **`/home/analog/t14/j`** is empty. `/tmp/b6_descend_symbol_work` is as the first pass
  left it (16:25:12); nothing of this pass started that check.
- **Refused by the harness**: nothing in this pass.
- `git status --short | wc -l` in my copy: 14 (eleven files changed, three new).

### What the driver must decide (repair pass)

1. The older delete over a `glob` in `fresh` of `test_file_doors_ask_1959` (and the
   fixtures' deletes): bring them under point 117 in a later item, or leave them.
2. Row H16's poll: turn it to the box's event later, or keep the Limit.
3. F1, F6, F9 of the reader: as R7 says, not built here.

## Last pass

Begun 20:18:40 MST on 13 Dec 2026 (`date`), after `/home/analog/gbs15/R14/rulings14_J3.md`
(M1 to M4) and the closing reader's report `/home/analog/gbs15/driver/verify14_J2.md` (its
probes and logs in `/home/analog/gbs15/R14/Jv/c2/`, read, two probes copied into
`/home/analog/gbs15/R14/J/fault/`, nothing changed there). Tests only: `git diff --stat --
src/` is empty. Logs of this pass: `/home/analog/gbs15/R14/J/logs/` (names with `lp`), the
start-line runs in `/home/analog/gbs15/R14/J/gate/logs/` (tag `lp`); the three batches are
`lp1.sh`, `lp2.sh`, `lp3.sh` in my folder.

### M1 (the reader's F2, MEDIUM, made by the repair pass): the wait answers a tip that stands

`ht_wait_tip` of `test_rdw_window_1245` read the tip the moment its window existed. It now
answers a tip only when the tip has stood `HT_SETTLE` = 650 ms without a break, inside the
same 8 s bound. A tip that went is no tip: the count starts again with the next one, and the
wait ends with no tip when none stands, no show is queued and the old wait is over. Where a
tip was owed the `note:` says how often a tip came and went.

- The figure: 650 ms is what the old fixed wait gave the tip after the product's 1000 ms
  delay, so nothing the old wait caught passes now; the reader's fault is at 300 ms.
- RED FIRST. The reader's fault V (the tip of a status field destroyed 300 ms after it
  came), my copy `fault/rdw_tip_taken_away.tcl`, in memory, on the display arm at
  1920x1080: `RESULT: 2 FAILED (272 passed)`: HT12 `{1 0 1 {0 0 0}}`, HT15 `{… 1 0}`, each
  with `note: HT no tooltip stands on .statusbar.10 after 1671 ms (a tip came and was gone
  again before it had stood 650 ms: 1 time(s); …)` (`logs/gx_lp_rdw_V_1920.txt`). The same
  fault on the wait as the repair pass left it: `RESULT: ALL PASS (274 checks)` (the reader's
  `Jv/c2/logs/gx_rdw_V_1920.txt`).
- GREEN on the product as it is, display arm: 1366x768 `ALL PASS (274 checks)` 3 runs of 3;
  1920x1080 `ALL PASS (274 checks)` 3 runs of 3; `--nogui` 216; `--logdir` 274.

### M2 (F1, MEDIUM): BUILT. A box is told by its path and by its creation

It was small: 22 lines of code of the suite (`test_file_doors_ask_1959`, group T).

- `box_id {w}`: the pair of the path and the X window id (`winfo id`), new with every
  creation. The row keeps it for its own box; `BOX_PENDING` and every timer's answer
  (`box_answer_later`, `box_answer`) are kept for one pair, so a timer presses only the box
  it was set for.
- State `seen`, a `<Map>` of another pair: the box is a stray (named, T6, Cancel). If it has
  the row's own PATH it took the place of the row's own box (Tk destroyed that one): the
  look is cancelled, the row's word is `the-rows-own-box-was-replaced came=<ms>` and the
  stray's word, and the row's wait ends.
- State `armed`: a box that does not show the question's title (`::BOX_TITLE`) is not the
  row's own: a stray, named, Cancel; the row goes on waiting, its own box gets its look and
  its own answer, and the row's word keeps the stray's word (so the row is red).
- The look's miss (`box-not-in-view-at-the-look`) carries the row's stray words too.

RED FIRST, with the reader's probe (`fault/doors_stray_reader.tcl`, a copy; boxes raised
from the test's side, in memory), display arm; "before" is the reader's log of the same
start in `Jv/c2/logs/`:

| the stray box | before (the reader) | now | log |
|---|---|---|---|
| while the row's own stands, same parent, the question's shape | T2, T5, T6 GREEN; in T3, T4 the stray got Yes / No; `2 FAILED (64 passed)` | T2, T3, T4, T5 red with `the-rows-own-box-was-replaced … a-second-box-came … wait-state=seen title=jc2 stray T<n>`, T6 names the four, each stray answered `<cancel>`; `5 FAILED (61 passed)` | `gx_lp_stray_seen_shape.txt` |
| the same, another shape | T6 green; `4 FAILED (62 passed)` | the same five rows, the same words; `5 FAILED (61 passed)` | `gx_lp_stray_seen.txt` |
| before the row's own (T3, T4) | the stray got the row's Yes / No, the product's own box was the one named | the stray is named (`wait-state=armed title=jc2 stray T3`) and gets `<cancel>`; the row's own box gets its look `0 1 1` and its answer (T3 `0 1 1`: the edits are in; T4: the file is removed); T3, T4, T6 red by the word; `3 FAILED (63 passed)` | `gx_lp_stray_armed.txt` |
| after the row's own had its answer, and between rows (T1 to T5) | five strays, T6 had four entries (one of them the product's own box) | T6 names the five strays (two `between-rows`), T2, T3, T4 red by the word; `4 FAILED (62 passed)` | `gx_lp_stray_answered.txt` |
| while the row's own stands, ANOTHER parent (T2, T3, T5) | T7 red `{0 1 1}`, 0 boxes named: a timer left by row T5 pressed row T7's box; `5 FAILED (61 passed)` | T7 GREEN; T2, T3, T5, T6 red; `4 FAILED (62 passed)`, twice | `gx_lp_stray_seen_other.txt`, `gx_lp_stray_seen_other2.txt` |

What is NOT closed, and the suite's comment, issue 2275 and `TEST_LESSONS.md` say so in
one sentence (a LIMIT): a box that comes BEFORE the row's own and shows the question's
very title is taken for the row's own and gets the row's answer; the product's own box is
then the one named. Read, not driven.

A thing seen beside it (Tk's, not xschem's, no finding): two boxes that stand at once share
Tk's one answer variable, so the Cancel given to a stray is also what the product's question
reads. A row whose own box was replaced therefore ends as a Cancel (T3 `1 0 1`, T4 the file
left), whatever answer the row had asked for.

### Beside M2: ROW T7 WAS RED TWICE IN THIS PASS, AND THE CAUSE IS NOT FOUND

(FOUND afterwards: the suite's fixture, see `## The hunt for T7`. What follows is the last
pass's record as it was written.)

Row T7 (built in the repair pass, R2) was red in 2 of the 35 runs of this pass in which it
could be read, both times with the same value, `{{1 1} 1 {0 1 1} 0 0 {} tb~.sch 1}` (a
second question "was asked", the look read a whole box, and NO second box was named, none
stood, the row's own 9 s timer did not have to answer):

1. 20:36, the regression's own display start line, no switch: `RESULT: 1 FAILED (65
   passed)` (`gate/logs/t1d_test_file_doors_ask_1959_lp.txt`).
2. about 20:47, display, `T_1959_BOX_BOUND=100` (rows T2 to T4 red by the switch, and T7):
   `RESULT: 4 FAILED (62 passed)` (`logs/gx_lp4_note_bound.txt`).

Green in the other 33: among them 7 runs with a trace of the net (`logs/gx_lp_trace_*.txt`:
the window ids of successive boxes all differ; the product asked twice and the second box
was named each time), 4 with the start line, 6 plain display runs, 2 `--logdir`.

What I did about it, and what it does NOT prove. By reading I found one way to that value:
the row doubled the FIRST call of the question's proc that answered 0 while the file stood,
whether or not that call had shown a box, so a call that asks nothing before the row's own
question uses the doubling up. FORCED (`fault/doors_t7_early_call.tcl`: one call with
autosave off before the row's start): the row as it was gives the very value, `1 FAILED (65
passed)` (`logs/gx_lp_t7_nothing_before.txt`). The row now doubles only a call that SHOWED
its box and prints a `note:` for a call that asked nothing (4 lines); the same fault then:
`ALL PASS (66 checks)` with the note (`logs/gx_lp_t7_nothing_after.txt`). BUT red 2 came
AFTER that change and printed no such note: so that way is not what happened there, and
probably not in red 1 either. The value says the box the look read was the SECOND call's
and the first call's box was never seen by the net; what ended the first box is not known.
The two red runs kept no trace; three traced runs with the same switch were green.

Before this pass the row was green in every run I know of (mine and the closing reader's),
except under the reader's fault of another parent, where it gave the same value. So I
cannot say whether M2 made this or uncovered it; by reading I find no path of M2 to it.
It stands as a flake of a registered suite, about one run in seventeen here: the decide
list has it first.

### M3 (F4, LOW): the switches say themselves on a pass, and each sentence is true

- `t1959_note` (the suite's top, every arm): whenever any variable `T_1959_*` is in the
  environment the suite prints ONE `note:` line that names every one of them with what it
  does; a name or a value that steers nothing is named as that. The four single notes of
  group T are gone. Driven: `T_1959_BOX_BOUND=60000 T_1959_TYPO=1`, display:
  `note: T_1959 THE ENVIRONMENT STEERS THIS RUN (group T, the display arm; a verdict of this
  run is not the tree's): T_1959_BOX_BOUND=60000 [the wait for a box ends after 60000 ms,
  not 20000: reddens no row, and a box later than 20 s PASSES]; T_1959_TYPO=1 [steers
  nothing …]` and `RESULT: ALL PASS (66 checks)` (`logs/gx_lp_note_bound_long.txt`);
  `T_1959_BOX_HIDE=1` on `--nogui`: the line, and `ALL PASS (16 checks)` (group T does not
  run there; `logs/gx_lp_note_nogui_hide.txt`).
- "Reddens T2 to T5" is said switch by switch in the suite's header, issue 2275 and
  `TEST_LESSONS.md`, each driven in this pass on the display arm (`logs/rs_display_
  test_file_doors_ask_1959_lp_sw_*.txt`):

| the variable | what it does | rows red | verdict |
|---|---|---|---|
| `T_1959_BOX_BOUND=100` | the wait for a box ends before the product asks | T2, T3, T4 (`box-came-late`) | `3 FAILED (63 passed)` |
| `T_1959_BOX_BOUND=60000` | a longer bound | none; a box later than 20 s passes; only the note says so | `ALL PASS (66 checks)` |
| `T_1959_BOX_HIDE=1` | the box is taken off the screen 200 ms after it came | T2, T3, T4, T5 (`box-not-in-view-at-the-look`) | `4 FAILED (62 passed)` |
| `T_1959_OFFER_BUSY=1` | a window of the suite holds a grab while the offer tries | T2, T3, T4 (`offer-ended-without-a-box`) | `3 FAILED (63 passed)` |
| `T_1959_ASK_NOTHING=1` | the question's own proc answers "nothing to ask" | T2, T3, T4 (`offer-ended-without-a-box`), T5 (`box-never-came`) | `4 FAILED (62 passed)` |

  The `note:` line is in the suite's own output (the case's log of a regression run).
  `run_suites.sh` prints the verdict and the `skip:` lines only, so its one-line verdict
  does not show it: see the decide list.

### M4 (F3, F5, F6, LOW)

- F3: a one-line cure was there. `pc_top0` of `test_ciw_puts_capture` reads, at the suite's
  first read, whether `::puts` itself is the watchdog's wrapper (its body calls
  `::__wd_real_puts`) or, without the wrapper, Tcl's own command; it is a part of PC6's
  third leg (12 checks as before). RED FIRST with the reader's probe (a capture put over the
  wrapper behind the suite's `arm_need` line; my copy `fault/pc6_over_wrapper_reader.tcl`),
  `--logdir`: `FAIL: PC6 … {over-the-wrapper-clean before after} = 0 1 1`, `RESULT: 1 FAILED
  (11 passed)` (`logs/gx_lp_pc6_over.txt`); the row before this pass: `ALL PASS (12 checks)`
  (the reader's `Jv/c2/logs/gx_pc6_over.txt`). LIMIT, in words: a capture whose own body
  names `::__wd_real_puts` passes the leg.
- F5: this receipt's `## Cards` says four things open (it said five); the third `U7(disk)`
  row's label ends "it is selected again by its position in the list of texts" (it said
  "the place selected it").
- F6: a LIMIT in the comment above the fence's removal (`test_no_untitled_litter`, behind
  row X2217-Q3): the removal knows the file by its name and by "it did not stand before the
  child", never by its maker; an xschem of the other lane or a person editing
  `examples/Q1.sch` or `nand2.sch` with autosave on in the same seconds loses that autosave
  file. Read, not driven; not built.

### The suites after the last pass

Batches `lp1.sh` (20:24 to 20:26), `lp3.sh` (20:31 to 20:36), `lp4.sh` (20:45 to 20:52,
after the suite's last two edits: the row T7 and the one figure of the bound).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_rdw_window_1245` | PASS 216 | PASS 274, 3 of 3 at 1366x768 and 3 of 3 at 1920x1080 | PASS 274 |
| `test_file_doors_ask_1959` | PASS 16 | PASS 66, 3 of 3 (`lp4_d1` to `lp4_d3`; before the last two edits 3 of 3 too) | PASS 66 |
| `test_ciw_puts_capture` | SKIP (needs a display) | PASS 12 | PASS 12 |
| `test_undo_move_keep_selection` | PASS | PASS | PASS (26 checks by its completion line) |
| `test_no_untitled_litter` | PASS 30 | PASS 31 | PASS 31 |

Suites that read the suites' text, `--nogui`, after the last edit: `test_no_untitled_litter`
30, `test_home_isolation` 123, `test_selflog_grep_guard` 392, `test_registered_banner_1626`
10, `test_suite_watchdog_1403` 40; before it also `test_audit_classifier` 75 and
`test_arm_need_2239` 18 (`--nogui`) and 25 (display).

The 8 registered, with the regression's own start line (`g1like.sh`; each `exit=0
banner_complete=1 banner_died=0 case_failed=0 startupfiles=0` unless said):

| suite | headless line | display line |
|---|---|---|
| `test_rdw_window_1245` | 216 | 274 |
| `test_undo_move_keep_selection` | 26 | 26 |
| `test_file_doors_ask_1959` | 16 | RED ONCE (T7, above), then 66 four times of four (`lp_again1` to `3`, `lp4`) |
| `test_arm_need_2239` | 18 | 25 |
| `test_no_untitled_litter` | 23 | 32 |
| `test_short_form_at_rerun_point_and_campaign_2275` | not in that list | 6 |
| `test_ciw` | not in that list | 50 |
| `test_ciw_puts_capture` | not in that list | 12 |

`check_lists.tcl`: hcases 533, dcases 516, dups=0, stray entries 0, the fence last in both.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### Choices of the last pass that the ruling does not spell out

1. M1, the settle figure. Asked: "you choose the figure, at least the 300 ms". Chosen:
   650 ms, the time the old fixed wait gave the tip. The other option: 300 ms (a tip that
   goes at 301 ms passes), or more (every tooltip wait of the suite pays it).
2. M1, a tip that came and went. Chosen: the wait goes on for a next tip inside the bound
   and ends with "no tip" when the old wait is over and no show is queued. The other
   option: end at once.
3. M2: built, not written as a Limit. Chosen identity: the path and `winfo id`, and the
   title before the row's own box came. The other options: a count of the calls through
   the suite's counting wrapper (it does not see a box made without `tk_messageBox`, as the
   reader's are), or the words of the box alone (a stray of the question's shape has them).
4. M2, a row whose own box was replaced: its wait ends at once with the word and the look
   is cancelled. The other option: keep the look, which then reads and answers the stray.
5. M3: the one line stands at the suite's top on every arm and names every `T_1959_*`,
   also one that steers nothing; the four single notes are gone. The other option: keep
   them and add the line in group T (the display arm only).
6. M4/F3: the cure is a part of the third leg (the count stays 12). The other option: a row
   of its own (13 checks), or a Limit.
7. Row T7's doubling (not in the ruling; the row was red in this pass). Chosen: the row
   doubles only a call that showed its box (4 lines), the gap shown forced; it did NOT
   explain the reds seen. The other option: leave the row untouched.
8. The bound of group T's wait is one figure (`BOX_BOUND0`) for the wait and for the note's
   words. The other option: the figure written twice.

### About the last pass's runs

- Clock: begun 20:18:40, the last run ended 20:53:30, this section written 20:54:49 (`date`).
  The ruling gave 40 minutes of my own work; the guard's waits seen in the batches' logs
  are 120 s. The time went over the T7 red (traces, the forced gap, the re-runs).
- Every start went through `rs.sh`, `gx.sh` or `g1like.sh` (the guard, `nice -n 15 ionice
  -c 3`, off screen, `TMPDIR=/home/analog/t14/j`, a `timeout`), one process tree at a time.
  No `kill`. Nothing was refused by the harness.
- No file under `src/` changed (`git diff --stat -- src/` empty; the binary's md5 begins
  `915c92a1b860` as before). Nothing committed. `git status --short | wc -l` = 14.
- `/tmp/Xschem.log*`: the newest is `Xschem.log.3` of 19:49:04, before this pass began; no
  autosave file in the copy; `/home/analog/t14/j` is empty.
- Deletes: none by a computed path. The probes of this pass delete nothing; the two copies
  of the reader's probes are in `fault/` (`doors_stray_reader.tcl`,
  `pc6_over_wrapper_reader.tcl`), and `fault/doors_suite_t7_before.tcl` is the suite as it
  stood before the T7 change, for the forced red, in my folder only.

### What the driver must decide (last pass)

0. ROW T7 IS A FLAKE OF A REGISTERED SUITE (2 reds in 35 runs here, cause not found; see
   above). Asked: nothing, it came up beside M2. Chosen: left in, said here and in issue
   2275. The other options: take row T7 out until a traced red explains it (ruling R2 of
   the repair pass asked for the row), or one more pass that runs the suite with the trace
   (`fault/doors_trace.tcl`) until a red is caught.
1. M3: the `note:` line is in the suite's output, not in `run_suites.sh`'s one-line verdict
   nor in `results.log` (both carry `skip:` lines only). Chosen: a `note:` as ruled. The
   other option: a `skip:`-shaped line, which the regression's verdict would carry and
   count in `skips=`.
2. M2's Limit (a stray with the question's very title before the row's own): a line of the
   next batch's list, or left as said.

## The hunt for T7

Begun 20:56:04 MST on 13 Dec 2026 (`date`), after `/home/analog/gbs15/R14/rulings14_J4.md`
(DECIDE 0 of the last pass). END (a): THE CHECK. The red of row T7 was the suite's own
fixture, a race with the clock's second; it is forced, cured in the suite, and it explains
the older miss of rows T2 to T4 too (finding F7's observation). Tests only: `git diff
--stat -- src/` is empty. Logs: `/home/analog/gbs15/R14/J/logs/` (`gx_hunt_*`, `gx_tick_*`,
`gx_turn_*`, `hunt_batch.txt`, `hunt_green.txt`, `rs_*_hg_*`), start-line runs in
`/home/analog/gbs15/R14/J/gate/logs/` (tag `hg_s*`).

### The 80 runs: no red was caught

`hunt.sh`: the door suite on the display arm with the trace on (`fault/doors_trace2.tcl`:
every `<Map>` of a Dialog, every call and answer of the box, of the question's proc and of
`backup_offer_launch_now`, every write of Tk's answer variable, every destroy of a box,
the timers at the arm), one run at a time through the guard. Runs 2 to 81: 80 runs, 40
plain and 40 with `T_1959_BOX_BOUND=100` (the second red of the last pass had it): ROW T7
GREEN IN 80 OF 80 (`logs/hunt_batch.txt`). With the 7 traced runs of the last pass: 87
traced runs, no red; untraced in the last pass: 2 reds in 28.

Run 1 is not counted: my own probe stalled it. The first cut of the trace called a proc of
group T from its write trace on Tk's answer variable before group T had made that proc; a
write trace that raises makes the write fail, so the box of row H16 never got its answer
and the run ended at its 400 s `timeout` (nothing was killed). The trace's procs are under
a `catch` since then.

### The cause, found by reading and then forced

The traces of the green runs gave the row's order of events; the cause came from reading
what can make the question's proc answer 0 without a box on its SECOND call. Of its five
conditions only one can change while the first box stands: `xschem get modified`.

- `fresh` stamps the bench's file (`[clock seconds] - 100`) and loads it. `earlier` then
  stamped THE SAME FILE AGAIN from the clock (`$now - 100`) and the autosave file beside it.
- When the clock's second turns between the two calls, the file on the disk is one second
  newer than the window loaded it.
- The editor's `callback()` compares, at every event of the window, the file's time on the
  disk with the one it loaded, and marks the sheet as changed when they differ.
- `xschem_recover_backup` does not ask about a sheet that is marked.

In rows T2 to T4 the mark comes before the start line's offer asks (the start removes the
tip of the row before, the window gets an event): `offer-ended-without-a-box`, the offer
ended and asked nothing. That is the miss of row T2 seen once in the first pass and filed
as finding F7, "not understood". In row T7 no tip stands at the start, so the first
question comes; the sheet is marked while its box stands; the row's second question then
finds an edited sheet and shows no box: `{{1 1} 1 {0 1 1} 0 0 {} tb~.sch 1}`, the value of
both reds. The chance is the share of a second that `fresh` takes after its stamp.

FORCED FROM THE TEST'S SIDE, twice over:

1. The stamp one second later (`fault/doors_tick.tcl`, `J_TICK_ROWS`): for T7 the very
   value, `RESULT: 1 FAILED (65 passed)`; the trace reads `modified=0` at the first call,
   `modified=1` when its box has gone, and the second call answers 0 with NO call of the
   box (`logs/gx_tick_T7.txt`). For T2, T3, T4: each `offer-ended-without-a-box at=30xms`,
   `3 FAILED (63 passed)` (`logs/gx_tick_T234.txt`).
2. THE RACE ITSELF (`fault/doors_turn.tcl`, `J_TURN_ROWS`): between `fresh` and `earlier`
   the probe waits, serving no event, until `clock seconds` has changed.
   - the suite as it was (`fault/doors_suite_before_hunt_cure.tcl`, a copy in my folder),
     the turn for T2 and T7: the bench's file stamped `…756` then `…757`; T2
     `offer-ended-without-a-box … recover_said=0 backup_mine=1 modified=1`, T7
     `{{1 1} 1 {0 1 1} 0 0 {} tb~.sch 1}`; `RESULT: 2 FAILED (64 passed)`
     (`logs/gx_turn_before.txt`).
   - the suite as it is, the turn for T2, T3, T4 and T7: the bench's stamp is the same
     before and after `earlier` in each; `RESULT: ALL PASS (66 checks)`
     (`logs/gx_turn_after.txt`).

WHAT IS NOT PROVEN, AND THE FIGURES. That the two reds seen were this race is an inference:
no red run kept a trace, the forced race gives their very value, and no other way to that
value was found by reading (the question's proc has five conditions; the other four cannot
change between its two calls). The window measured in one run (`fault/doors_window.tcl`,
`logs/gx_window_1.txt`): 2 to 8 ms from the stamp of `fresh` to `earlier` for each of the 32
pairs, so the turn alone reddens row T7 in about one run of 200. Seen: 2 reds in the 115
runs of the last pass and the hunt together (87 of them traced, none red), and rows T2 to
T4, which the same turn reddens, missed once today outside the forced faults and the
switches (row T2 in the first pass) in about 250 runs of the suite. Chance allows that
about one time in five for T7 alone and less with T2 to T4 counted; the window was not
measured in the red runs and may have been wider there. So A SECOND WAY TO THE SAME VALUE
IS NOT EXCLUDED. For that case the row now says what it met: when its second question
shows no box it prints `note: T7 THE SECOND QUESTION SHOWED NO BOX (it answered <r>):
modified= backup_mine= backup_newer_by= autosave=` (seen under the forced race:
`modified=1 backup_mine=1 backup_newer_by=100s`, `logs/gx_turn_note.txt`), so a red of
this row in a whole regression names its condition in the case's log.

### What changed in the suite

`tests/headless/test_file_doors_ask_1959.tcl`, proc `earlier` (2 code lines): the bench's
file keeps the time `fresh` gave it, and the autosave file is stamped `$age` seconds from
THAT time (`[file mtime $::TB] + $age`); its comment says why. Row T7's forced second
question prints the `note:` above when it shows no box (7 lines, print only; no row's
verdict reads it). Every call of `earlier` in
the suite follows a `fresh` on the same line (35 of them; in 14 the bench itself is the
sheet loaded). And one comment of row
T7 is corrected (the gap its doubling had was forced, never seen; the red that was seen is
the fixture's). Rows T1 to T7 are otherwise as built; T7 STAYS a counted row (66 checks on
a display): its red is explained and cured, so it is not moved to a probe.

The same proc in a sibling: `test_paste_in_hand_writes_nothing_2005` stamps only the
autosave file (`earlier_file`); no other suite stamps a loaded file again (searched:
`file mtime` with `clock seconds` under `tests/headless/`).

### The suite after the cure

`hunt_green.sh` (21:35 to 22:00), on the suite with the fixture's cure, each run through the
guard, the batch set to stop at the first run that is not green (`logs/hunt_green.txt`):

| what | runs | result |
|---|---|---|
| display arm (`run_suites.sh`) | 40 in a row | 40 of 40 `ALL PASS (66 checks)` |
| `--logdir` | 5 | 5 of 5 `ALL PASS (66 checks)` |
| the regression's own display start line | 10 | 10 of 10 (`exit=0 banner_complete=1 banner_died=0 case_failed=0`, 66 checks) |
| `--nogui`; the headless start line | 1; 1 | `ALL PASS (16 checks)`; 16, `case_failed=0` |

Suites that read the suites' text, `--nogui`: `test_no_untitled_litter` 30,
`test_home_isolation` 123, `test_selflog_grep_guard` 392, `test_registered_banner_1626` 10,
`test_suite_watchdog_1403` 40.

THE SUITE'S LAST STATE (the `note:` of row T7's second question added at 22:02),
`hunt_last.sh` (22:02 to 22:08, `logs/hunt_last_state.txt`): the regression's own display
start line 10 OF 10 green (66 checks each); display arm 3 of 3 `ALL PASS (66 checks)`;
`--logdir` 66; `--nogui` 16; the headless start line 16. `check_lists.tcl`: hcases 533,
dcases 516, dups=0, stray entries 0, the fence last in both. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

With the race forced on the suite as it is (`logs/gx_turn_after.txt`, before the note was
added): rows T2, T3, T4 and T7 green, 66 checks.

### Beside the task: what the product does there (a finding, not repaired)

The product's side of the same road, in a user's words: a designer opens a cell that has a
newer autosave file from a session that died. If the cell's file gets another time on the
disk before the question `Recover unsaved changes?` has come (another tool rewrites or
touches it), the sheet shows as changed at the next thing the designer or the window does,
the question never comes, and nobody is told. In the forced run the record of row T2 read
`backup_mine=1` and the autosave file 100 s newer than the sheet: this window had written
the autosave file again by then. Whether the dead session's edits were still in it I did
NOT read. Door: the start line (`xschem cell.sch`); File > `Open` was not driven. Steps:
`J_TURN_ROWS=T2` with `fault/doors_turn.tcl` on `fault/doors_suite_before_hunt_cure.tcl`,
then read `tb~.sch`. It is one of the roads the second reader measured for finding F7 (the
driver's card); issue 2275's Open 4 is reworded to it.

### Choices of the hunt that the ruling does not spell out

1. Half of the 80 runs carried `T_1959_BOX_BOUND=100`. Asked: the suite with the trace on.
   Chosen: alternate, because one of the two reds had the switch (row T7 puts the switches
   off for itself). The other option: 80 plain runs.
2. No red was caught and the cause was found by reading and forcing. Asked: say from the
   traces which it is. Chosen: end (a), because the forced race gives the very value of
   both reds on the suite as it was and green on the suite as it is. The other option: end
   (c), row T7 out of the counted rows.
3. The cure is in the fixture (`earlier`), not in row T7. The other option: let row T7
   stamp its own files; the race would stay in rows T2 to T4 and in every other row that
   loads the bench before `earlier`.
4. Two of the 40 display runs (the first two) ran before a change of one comment in the
   suite (21:36:02, no code); I did not start the 40 again.
5. The `note:` of row T7's second question was added AFTER the 40 + 5 + 10 runs (22:02,
   print only, on a branch a green run does not take). Asked: the suite's last state green
   10 of 10 with the start line. Chosen: those 10 again on the last state, with 3 display
   runs and one `--logdir`; the 40 in a row and the 5 `--logdir` are of the state before
   the note. The other option: no note, and a next red of the row unexplained again.

### About the hunt's runs

- Clock: begun 20:56:04, the last run ended 22:08:27, this section written 22:09 (`date`).
  The ruling gave 40 minutes of my own work. The hunt's 80 runs ended 21:32, the cause was
  forced by 21:33 and cured by 21:35; the 55 runs end (a) asks for and the 16 of the last
  state took until 22:08. Guard waits seen in the logs: 180 s.
- Every start went through `gx.sh`, `rs.sh` or `g1like.sh` (the guard, `nice -n 15 ionice
  -c 3`, off screen, `TMPDIR=/home/analog/t14/j`, a `timeout`), one process tree at a time.
  No `kill`: the one stalled run (run 1, my probe's fault) ended at its own `timeout`.
  Nothing was refused by the harness.
- That stalled run left its `xvfb-run` folder in my temp folder
  (`/home/analog/t14/j/xvfb-run.fQDJ3v`, one `Xauthority` file, no process on it): removed
  by its path written out. `/home/analog/t14/j` is empty.
- No file under `src/` changed (`git diff --stat -- src/` empty; the binary's md5 begins
  `915c92a1b860`). Nothing committed. `git status --short | wc -l` = 14.
- `/tmp/Xschem.log*`: the newest is `Xschem.log.3` of 19:49:04, before this pass; no
  autosave file in the copy.
- Probes of the hunt, all in `/home/analog/gbs15/R14/J/fault/`, none deletes a file:
  `doors_trace2.tcl` (the trace), `doors_tick.tcl` (the stamp one second later),
  `doors_turn.tcl` (the race itself), `doors_window.tcl` (the window measured),
  `doors_suite_before_hunt_cure.tcl` and `doors_suite_last_with_old_earlier.tcl` (the
  suite's text with the old `earlier`, for the reds).

### What the driver must decide (the hunt)

1. END (a) rests on a forced race and a reading, not on a caught red (above, "What is not
   proven"). Chosen: T7 stays a counted row, cured at the fixture, and prints its condition
   if it is red that way again. The other option: end (c), T7 out of the counted rows.
2. The product's side (above, "Beside the task"): a card, or left with finding F7's.
