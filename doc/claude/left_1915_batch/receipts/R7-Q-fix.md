# Seventh round, item Q: receipt (issues 1966 and 1967)

Built in `/home/analog/g7q` on `ec5d5d852`, not committed. Probes, logs and pictures:
`/home/analog/gbs15/R7/Q/` (`sc/form.tcl`, `sc/close.tcl`, `sc/boxes.tcl`, `logs/`, `shots/`).
Both issue numbers are used: 1966 (three cards) and 1967 (one card).

## Procs and C functions changed or added (full names)

Changed:
- `ase::ui::campaign_dialog` (src/ase_window.tcl): one call added, `ase::ui::fit_arm $w {4 5}`.
- `ase::campaign_step` (src/ase.tcl): one line added after `ase::campaign_live_point $idx $id`.
- `main_window_close` (src/xschem.tcl): `xschem exit closewindow` is run only if `session_close_ask` agrees.
- `setup_tabbed_interface` and `build_widgets` (src/xschem.tcl): the script each gives to
  `wm protocol . WM_DELETE_WINDOW` for the tabbed interface off: the same one line. Row CB1b
  drives the script `setup_tabbed_interface` installs; the copy in `build_widgets` (the same
  text, installed when the main window is built with the tabbed interface off) was not driven.
- `scheduler()` (src/scheduler.c): a new arm of `xschem get`, `close_ends`.
- the block `if {[info exists has_x]}` of src/xschem.tcl: one `bind Dialog <Map>` line.

Added:
- `session_close_ask`, `box_asks_above`, `box_asks_top` (src/xschem.tcl).
- `ase::ui::close_ask_sessions` (src/ase_window.tcl).
- `ase::campaign_supply_told` (src/ase.tcl).

No argument list was changed. `ase::ui::line_back`, `ase::ui::line_stands`, `ase::ui::nocards_show`
and the entries of issue 1940 are untouched: the supply's line for a point is one more moment at
which the existing record is taken and `ase::ui::nocards_show` is asked.

### The closing pass (pass 3, after the reader's "Closing read of pass 2")

Changed in this pass:
- `ase::ui::ask_save_close` (src/ase_window.tcl): the box is a transient of the window
  `ase::ui::askclose_master` names, not always of the session window.
- `ase::ui::prompt_all_on_quit` (src/ase_window.tcl): sets and clears `ase::ui::askclose_over`
  around its questions; nothing else of it changed (its raise of the session window stays).
- `ase::ui::close_ask_sessions` (src/ase_window.tcl): sets and clears `ase::ui::askclose_over`;
  its loop is now `ase::ui::close_ask_each`.
- `ase::ui::fit_elastic` (src/ase_window.tcl, issue 1925's rule): the 40 pixels a stretching
  row keeps are `fit(<top>,floor)` when a dialog sets it; 40 for every dialog that does not.
- `ase::ui::campaign_dialog` (src/ase_window.tcl): one line, `fit(<form>,floor)` 120.
- `ase::campaign_supply_told` (src/ase.tcl): the cure of Variables > Edit… is taken out of the
  sentence of a point whose text is the axis's.

Added in this pass:
- `ase::ui::askclose_door`, `ase::ui::askclose_master`, `ase::ui::close_ask_each`, and the
  variable `ase::ui::askclose_over` (src/ase_window.tcl).

No argument list changed (four suites stand in for `ase::ui::ask_save_close {key}`: the master
is handed over in a variable for that reason). No C in this pass.

**The closing pass, point by point**

1. **P1, the box with the session window minimized: repaired, at the close button and at File >
   `Quit Xschem`.** At those two doors the `Save State?` box belongs to the window the designer
   pressed in (`xschem get topwindow`), never to a window that is not showing; at the session
   window's own close it belongs to the session window as before. So it shows with the session
   window minimized, withdrawn, covered, or on another desktop (the last two not measured by
   me: the reader measured "covered" on pass 2; another desktop was not tried by anybody).
   Rows CB6 (one session minimized, close button), CB7 (the same, Quit), CB8 (two sessions,
   both minimized, close button: one box each; No, then Cancel), CB9 (the two at Quit), CB10
   (No at both: xschem ends once). Each row reads that the box is mapped, whole on the screen
   and holds the keyboard, what its answer did, and that the session windows are still
   minimized and unsaved. Seen red on the pass-2 code before the repair: all five read `UNSEEN`
   (`logs/p3_1966_pass2code.log`). Both sizes: the suite at 1920x1080 and at 1366x768. `Yes`
   (the Save State form) with a minimized session window has no row and was not tried.
2. **P5, only the cure that works: repaired.** For a point whose text is the axis's the line
   reads `… so the default bridge models of the co-simulation use 1.8 V. For this point the text
   is the value of a campaign axis: write plain numbers in the axis (Simulation > Campaign…,
   Edit…).` Row SP5 now also reads that `Variables > Edit` is not in it. A sentence about the
   `vsupply` of the .state file is kept word for word (it is not about the axis); no row.
3. **P2, where the scrolling starts: done, in two lines of issue 1925's rule and one of the
   form.** The row of the table gives lines down to 120 pixels (two rows and its three buttons)
   instead of 40. Measured again at 1366x768 (`logs/short3_1366.txt`, and 18 to 24 lines in
   `logs/lines3_1366.txt`): see the figures below. Every other dialog keeps 40.
4. **P3 and P4: in the Open list of issue 1966 (Open 8 and 9), as the reader measured them.**

**What ran in the closing pass (its last step)**, chain `/home/analog/gbs15/R7/Q/final3.sh`, one
process at a time; verdict lines in `/home/analog/gbs15/R7/Q/logs/p3_*.txt`:

- the two new suites: display at 1366x768: `PASS`, 25 and 11 checks; `--logdir`: `PASS`, 25 and
  11; display at 1920x1080: `PASS`, 25 and 11; `--nogui`: `PASS`, 2 and 6.
- the family and the five fences on the display arm, 30 suites (the list of the second pass,
  and `test_ase_rundir_1704` and `test_ase_simchoice_1395`, which stand in for
  `ase::ui::ask_save_close`): 30 `PASS`.
- the same 30 on `--nogui`: 28 `PASS`; `test_close_other_window_1720` and `test_ase_dirty` skip
  themselves without a display.
- the fences ran after the last change to a file of the tree but this receipt; the stamp check
  again at the end: `ok (0 problems)`.
- no C changed, so no rebuild. NOT run: the full regression (the driver's);
  `test_ase_simdlg_0937`, which also stands in for `ase::ui::ask_save_close`.
- No suite timed out or was rerun.

### The second pass (after the second reader's report, `/home/analog/gbs15/driver/verify7_Q.md`)

Changed in this pass:
- `box_asks_top` (src/xschem.tcl): raises only while a window of xschem holds the keyboard;
  otherwise it looks again 300 ms later for as long as the box is up.
- `ase::campaign_supply_told` (src/ase.tcl): a point whose supply text is not the session's
  keeps its record under the session's text, with one more sentence.
- `ase::ui::campaign_dialog` (src/ase_window.tcl): a `<Configure>` binding of the form and a
  bind tag `AseCampTableWheel` on the table of the axes.
- `ase::ui::close_ask_sessions` (src/ase_window.tcl): the session window is no longer raised.

Added in this pass:
- `ase::campaign_supply_axis_cure` (src/ase.tcl).
- `ase::ui::camp_fit_follow_later`, `ase::ui::camp_fit_follow`, and the array
  `ase::ui::campfit` (src/ase_window.tcl).

No shared proc of issue 1925's rule (`ase::ui::fit_*`) was changed in the second pass (the
closing pass changed `ase::ui::fit_elastic`), and none of the one rule of the status bar. No C
in this pass.

## The second pass, point by point

1. **M1, a box over another program: repaired, with the limit cured.** `box_asks_top` raises a
   box at its map only when `focus -displayof` says a window of xschem holds the keyboard. A
   box that came while another program had it stays where the window manager put it, and
   `box_asks_top` looks again every 300 ms while the box is up: it is raised once when xschem
   holds the keyboard again. Rows: BX1, BX2 (the box above the form, xschem holding the
   keyboard), BX3 (another program, a second process `wish` whose window reports its own
   visibility, holds the keyboard; an `Alert` of xschem from a timer at that window's place: the
   other window stays unobscured), BX4 (the other program gone, the form clicked: the waiting
   Alert comes above the form). Seen red: BX3 and BX4 with the first cut's rule put back in
   memory (`/home/analog/gbs15/R7/Q/sc/firstcut_bx.tcl`, log `logs/p2_firstcut_bx.log`: BX3 read
   `VisibilityPartiallyObscured`, 2 failed of 20). BX3 is green on the build before the round
   too (the box stayed under there), as it should be.
   NOT measured in your form: the reader's eight steps D1 to D8 again on this rule (the reader
   measured this very rule in memory: `Qv/logs/nwN.txt`), and the Windows X server.
   Issue 1966 and the quiz question `box-that-asks-comes-above` now name the class (the
   editor's own dialogs too) and say the raise takes the keyboard from nobody while a box may
   take it itself (L5).
2. **M2, a campaign whose axis is VDD: repaired.** The record of a point whose supply text is
   not the session's was ended by `ase::cosim_supply_why` at once. `ase::campaign_supply_told`
   now keeps such a record under the session's text (so a change of the text in the window still
   ends it) and adds a sentence that names the axis as the place of the cure
   (`ase::campaign_supply_axis_cure`). The line then stands as long as the deck of the point
   that runs, and at the end of the last point, got the default bridges; a point whose deck does
   not (plain numbers in the axis) ends it. Decision 8 of the first cut is withdrawn. Rows SP5
   (both arms), SP6 (the cure followed: plain numbers in the axis, no line), SW5 (the form's
   Run Campaign: the line names `'2.5V'` while the second point runs and stands at the end with
   `Status: Ready`). Seen red on the first cut before the repair (`logs/p2_1967_firstcut.log`:
   SP5 and SW5). NOT driven with the real simulator in your form (the reader's `cs2.tcl` bench
   is in the reader's folder; the rows use the stand-in simulator).
3. **M3, the seed row while the form scrolls: repaired.** `ase::ui::camp_fit_follow` wraps the
   seed row's sentence to the room its row has in the frame the rows scroll in, only while the
   form scrolls; the form's scrollbar is not a Tab stop; the wheel over the table of the axes
   is the table's (the tag `AseCampTableWheel` stops the event before the form's binding).
   Measured in your form at both sizes (`logs/short_1366.txt`, `logs/short_1920.txt`), dragged to
   380 lines and to 600x420: the sentence is on two lines, as wide as its text asks, its right
   edge 46 pixels left of the scrollbar (19 at 600 wide); nothing cut but the rows that scroll;
   the four buttons whole; the Tab order while it scrolls is the order as opened (no scrollbar
   in it); three notches over the note move the rows by 120 lines, three over the table move
   the form by 0; the drag given back: one line again. Pictures:
   `shots/short_1366_short380.png` (opened: the sentence reads `…unless the bench sets a` /
   `seed`), `shots/short_1366_narrow.png`, `shots/short_1920_short380.png`,
   `shots/short_1920_narrow.png` (the last three not opened). Rows CF5, CF6, and CF3 now reads
   the sentence back on one line. Seen red on the first cut: CF5, CF6
   (`logs/p2_1966_firstcut.log`).
4. **L7, the stacking after a Cancel: repaired.** `ase::ui::close_ask_sessions` no longer raises
   the session window; the box comes to the top by itself. Row CB1 now reads the stacking of
   xschem's windows before the close and after the Cancel (the same) and that the main window
   is still above the session window. Seen red on the first cut. Decision 6 of the first cut
   is gone with it. NOT measured: two session windows (the reader's C3) after this change.
5. **L4, L6: corrected.** Issue 1966 and the quiz question `close-button-asks-save-state` say
   that a script's `xschem exit` is not asked `Save State?` (on a display it still asks about
   the sheet and waits). Row SP4 is red on the build before the round; the list below is
   corrected.
6. **Into the Open list of issue 1966:** the two `Save State?` boxes that read alike (Open 6;
   with the session window no longer raised, nothing says which session is meant), and the
   older removal of the autosave file at File > `Quit Xschem` (Open 7).

**How many text lines the note takes at 1366x768 before the form scrolls** (the LAST state,
after the closing pass; the form 943 wide, the note wrapping at 600 pixels): with one axis the
note holds 14 text lines and the table of the axes has its full 144 lines of height. With the
notice about the OP cards (18 text lines) the table is 79 high; at 19 lines 59 (two rows and
`Add…`, `Edit…`, `Delete` whole). **From 20 text lines the form scrolls**: the table is whole
again (144) and the note scrolls. `OK`, `Cancel`, `Run Campaign` and `Stop` are whole at every
count. So one more line in the note (item R's) on top of the notice leaves a table 59 high and
no scrolling; two more make the form scroll. (On the second pass the form scrolled only from
24 lines, with the table down to its heading from 21 and its three buttons cut at 23.)

## Today, measured first on the unrepaired code (my copy before the change, the user's form)

Start line through `gated_xschem.sh` on a private Xvfb with openbox, a throwaway HOME made from a
copy of the settings, Tools > `Launch ASE-L`, Load State `ngspice_state1`, `tb_bandgap`.

- **Form, 1366x768** (`logs/formT_1366.txt`): with one axis and the notice the form asks 943x744
  and stands with its inside from 20 to 764: `OK` ends at 758 of 768, in view by 10 lines. The
  rehearsal's 943x764 (cut by 10) is the same form with one more text line in the note; the run
  `logs/boxesA_1366.txt` has that note (three values on the axis) and asks 943x764. Dragged to 420
  lines high: `OK` and `Cancel` are out of the form by 106 lines, `Run Campaign` and `Stop` by 64.
  So the card's "Today" holds, and the drag is the larger failure.
- **Box under the form, 1920x1080** (`logs/closeT_1920.txt`, step C1): with no campaign at all, the
  sheet edited and the form clicked last, the close button's `tb_bandgap.sch: UNSAVED data: want
  to exit?` is second from the top of the stacking, under `.ase4.camp`, its `Cancel` covered by the
  form's table. The card's "Today" holds, and it needs no campaign.
- **Close button, unsaved session** (same log, C5): `OK` at the editor's question ends xschem with
  the session's title still `(unsaved) *`. No `Save State?`. Holds.
- **Supply line**: not driven in the user's form on a co-simulation bench (see "What is left").
  On the suite's fixture the unrepaired build leaves the record empty after a campaign and after
  a point run again (rows SP1, SP3, SW1, SW3 red).

## What changed, and why it was so

1. **The form's buttons** (card `campaign-form-buttons-cut-at-1366-with-notice`). The Campaign
   form was never given to issue 1925's rule: its note grows by whole sentences and the form
   followed. `ase::ui::campaign_dialog` now arms `ase::ui::fit_arm` with the rows of
   `Run Campaign`/`Stop`/progress/`Results…` and of `OK`/`Cancel` as the rows that stay.
   After, at 1366x768 (`logs/boxesA_1366.txt`): with the notice 943x699, inside 20 to 719, `OK` and
   `Cancel` end at 713, `Run Campaign` and `Stop` at 671, the table of the axes 79 lines high; the
   same while the campaign runs and after it; dragged to 380: the four buttons whole inside, the
   note and the three buttons under the table scroll; the drag given back: 699 again; four rows in
   the table: buttons as before. No notice (as opened, and one axis): unchanged from before.
   At 1920x1080 (`logs/boxesA_1920.txt`): with the notice 943x764, inside 267 to 1031, `OK` ends
   at 1025 of 1080, the table at its full 144 lines; dragged to 380: the four buttons whole.
   Pictures: `shots/boxesA_1366_notice.png`, `_short.png`, `_ran.png`, `_four.png`.
2. **A box above the form** (card `unsaved-data-box-under-the-campaign-form`). The window manager
   maps a new window under the window that holds the keyboard when the two are not of one family;
   the editor's box is a transient of the main window, the form is not. `box_asks_above` (bound to
   `<Map>` of the class `Dialog`) raises such a box once when it is mapped (since the second
   pass only while xschem holds the keyboard: point 1 of the second pass, above).
   Every box that can open with the form in front, measured with the form clicked last
   (`logs/boxesA_1366.txt` and `logs/boxesA_1920.txt`, B1 to B8; `logs/closeA_1920.txt`): the editor's question, `Alert`,
   `Ask Save` (also what File > `Open` asks on an edited sheet), a `tk_messageBox` titled
   `Already open`, `Save State?`, the box of issue 1946: each is the top window, its button in
   view. While a campaign runs, with `ase::ui::camp_front` called while the box is up (B7, B8): the
   box stays above the form. Pictures `shots/boxesA_1366_box1.png` and following.
   Not driven: the real `Already open` door (a box of the same call with that title was), the
   file browser of File > `Open` on a clean sheet, the Save State browser.
3. **The close button** (card `close-button-with-unsaved-ase-session`). `main_window_close` went
   straight to `xschem exit closewindow`. It now asks `session_close_ask` first, which asks
   `ase::ui::close_ask_sessions` when `xschem get close_ends` says this close ends xschem.
   THE ORDER at the close button after the change (`logs/closeA_1920.txt`): the box of a running
   campaign; `Save State?`; the editor's `UNSAVED data: want to exit?`. Measured: Cancel at
   `Save State?` (C1), No then Cancel at the editor's (C2), `Let it finish` (C3), `Stop it and
   close` then Cancel at `Save State?` (C4): after each the tab, the title with its star, the edit
   (V4 gone), the autosave file, the session window with `(unsaved) *` and the form are as before.
   No then OK (C5): xschem ends. With item F: its new question is asked inside `xschem exit
   closewindow` (F changed `hierarchy_modified()`, not `main_window_close`), so after `Save State?`.
   File > `Quit Xschem` is untouched (editor's question for the pressed window, `Save State?`, the
   other sheets).
4. **The supply's line** (card `supply-sentence-silent-for-campaign-points`). Only
   `ase::ui::run_started` took the deck's sentence for its window. `ase::campaign_step` now calls
   `ase::campaign_supply_told` when the point's simulator has started: the session of the campaign
   under way takes the record and `ase::ui::nocards_show` is asked. When it goes up: while the
   first point runs. What it says: the sentence of issue 1949, word for word. When it ends: the
   window's next run (each point's deck says it again or not), a Load State, a change of the
   supply's text. The form does NOT show it (row SW2); see the decisions.

## Rows, and how each was seen red

Red was seen by running the new suites with the unrepaired build:
`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh <suite>` (that binary reads its
own Tcl; nothing is written in that tree). Logs `logs/s1966_red_disp.log`, `logs/s1967_red_disp.log`,
`logs/s1967_red_nogui.log`.

`test_ase_campaign_form_and_close_1966` (20 checks on a display after the second pass, 2 without):
- red on the unrepaired build: CE1, CE2, CE3 (no `close_ends`, no `session_close_ask`), CF2 (the
  form dragged short), CF2b (the wheel over the short form), CF4 (the note grows where the room
  ends 30 lines under the form), BX1 (a `tk_messageBox` under the form), BX2 (`xschem
  ask_unsaved` under the form), CB1 and CB1b (no `Save State?`, xschem ended; the tabbed
  interface on and off), CB2 and CB3 (the editor's question alone).
- green on both: CF1, CF3 (the form as opened, the drag given back), CB4 (no session: no
  question), CB5 (nothing in the background).
- BX1 and BX2 need a window manager that maps a new window under the one with the keyboard
  (openbox, the default of `run_suites.sh`); with none they hold on the code before too.

`test_ase_campaign_supply_line_1967` (8 checks on a display, 4 without):
- red on the unrepaired build: SP1, SP3, SP4 (both arms), SW1, SW3. (The first version of
  this receipt listed SP4 as green on both; its second half, a script's campaign of the state
  a session holds, is new behaviour and red there.)
- green on both: SP2 (a plain VDD), SW2 (the form's note), SW4.
- the second pass added SP5, SP6 and SW5 (11 checks on a display, 6 without).
- SW3 runs the point again through `ase::campaign_rerun` with the session window open and reads
  the window's line; the button `Re-run Point` of Campaign Results was not pressed.

## What ran, and the verdicts

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`
(private Xvfb 1920x1080, openbox), one suite at a time; the verdict lines are in
`/home/analog/gbs15/R7/Q/logs/family_nogui.txt`, `family_disp.txt`, `family_logdir.txt` and
`family_fences.txt`, each suite's output in `logs/fam_<arm>_<suite>.log`. Every line is `PASS`
unless said.

- `--nogui`: the two new suites (2 and 4 checks, the display rows `skip:`),
  `test_ase_campaign_1462`, `_gui_1464`, `_relative_include_1929`, `_tick_needs_axis_1928`,
  `_while_running_1939`, `_form_follows_1940`, `_stop_and_front_1946`, `_says_why_1947`,
  `test_ase_cosim_sentence_and_tran_wrap_1949`, `test_ase_op_cards_on_edited_bench_1938`,
  `test_window_opens_inside_screen_1955`, `test_ase_window`, `test_ase_core`,
  `test_ase_status_bar_says_it_1948`, `test_ase_form_buttons_in_view_1925`,
  `test_ase_run_campaign_checks_1932`, `test_ase_wheel_over_dropdown_1934`,
  `test_netlist_holds_window_1924`, `test_ase_number_readers_1941`. `test_close_other_window_1720`
  and `test_ase_dirty` skip themselves without a display (`SKIP`, nothing ran).
- the display arm: the same list, 23 suites, all `PASS` (the new suites 16 and 8 checks;
  `test_close_other_window_1720` 137, `test_ase_dirty` 41, `test_window_opens_inside_screen_1955`
  36, which copies the class binding of `Dialog` onto `Toplevel` and still holds).
- `--logdir` (the action log on): the two new suites, `PASS` (16 and 8).
- the fences, LAST, `--nogui`, after the last change to a file of the tree but this receipt:
  `test_issue_stamp` (102), `test_startup_quiz` (383), `test_home_isolation` (123),
  `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10), and the two new suites.
- NOT run: the full regression (the driver's).
- Two false starts of my own runner `family.sh`, neither a suite's: it exited 2 after its last
  verdict line of the first `--nogui` batch (I edited the script while it ran; all 27 verdicts
  were written), and once before any suite ran (a relative path for its result file); the batch
  was started again.
- The machine's load average was about 30 throughout; no suite timed out.

### What ran in the second pass (its last step), and the verdicts

Chain `/home/analog/gbs15/R7/Q/final2.sh`, one process at a time; verdict lines in
`/home/analog/gbs15/R7/Q/logs/p2_*.txt`, each suite's output in `logs/fam_<arm>_<suite>.log`.

- a serial rebuild, `nice -n 15 make -C src`: rc 0 (no C changed in this pass).
- the two new suites: display at 1366x768 (`AUDIT_SCREEN=1366x768x24`, the log's own line says
  that screen): `PASS`, 20 and 11 checks; `--logdir`: `PASS`, 20 and 11; display at 1920x1080:
  `PASS`, 20 and 11; `--nogui`: `PASS`, 2 and 6.
- the family and the fences on the display arm, 28 suites (the list of the first pass and the
  five fences): 27 `PASS` and ONE RED OF MY OWN: `test_startup_quiz`, row A9, the explanation of
  my question `ase-cosim-supply-line-campaign-points` was 459 characters (budget 420) after the
  sentence this pass added. Shortened to 418; `test_startup_quiz` and the other four fences run
  again on the display arm afterwards: all `PASS` (`logs/p2_fences_disp2.txt`, 468 checks for
  the quiz).
- the family and the fences on `--nogui`, 28 suites: 26 `PASS`, and `test_close_other_window_1720`
  and `test_ase_dirty` skip themselves without a display. Its five fences ran after the quiz was
  shortened; `test_startup_quiz` once more on `--nogui` after everything: `PASS` (383).
- `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`, after the last edit of an issue file.
- One false start of my own in this pass: an edit of `src/xschem.tcl` left a closing brace too
  many and xschem did not start (`NORESULT` for both suites, no row ran); removed, and the suites
  run again before anything else.
- NOT run: the full regression (the driver's).
- No suite timed out (the load average was not read in this pass).

## Decisions that are the user's

1. The close button asks `Save State?` BEFORE the editor's question; Quit asks it after the
   editor's question about the pressed window. Alternative: the editor's question first (it needs
   `xschem ask_unsaved`, whose OK removes the autosave file before xschem is sure to end).
2. `No` at `Save State?` closes nothing at the close button (the session windows go when xschem
   ends); at Quit it closes them at once. Alternative: as Quit.
3. `Save State?` only when the close ends xschem. A close that closes a tab asks as before.
4. A box of the class `Dialog` is raised when it maps while xschem holds the keyboard (property
   dialogs of the editor are of that class too), with or without a Campaign form open; one that
   comes while another program holds the keyboard waits under it (the second pass, as ruled).
5. The form is held to the room of the screen by issue 1925's rule: 48 lines are left at the
   bottom for a panel, the table of the axes gives lines first, and a form that has grown past the
   room is moved up. Alternatives: a shorter notice; a note that wraps at the form's width.
6. (gone in the second pass: the session window is not raised any more.)
7. The Campaign form does not repeat the supply's sentence. Alternative: in its note too.
8. (withdrawn in the second pass: the line stands for such a point, with the axis named.)
9. A script's campaign of the state a session holds puts that session's line up.

## What changed that nobody asked for

- The Campaign form now has the bindings of `ase::ui::fit_arm` (wheel, focus, click, configure):
  the wheel scrolls a form that is shorter than its rows; a field that takes the keyboard is
  brought into view.
- A form that grew past the room is moved up by what is missing (issue 1925's rule).
- Decisions 4 and 9 above.
- (second pass) While the form scrolls the seed row is one text line taller.

## States beside the item

- a campaign under way: the form (F5), the boxes (B7, B8), the close button (C3, C4): as written.
- the Waveforms window open beside the one tab: `close_ends` is 1 and `Save State?` is asked (C1).
- a second tab: `close_ends` 0 in both (row CE3); the close button then closes a tab and asks no
  `Save State?`. Not driven in the user's form after the change.
- the autosave off: the boxes run (`boxes.tcl` sets it off); the autosave on: the close run. The
  autosave file was neither written nor removed by any step of mine (read from disk at each step).
- no display: both suites on `--nogui`; `ase::ui::close_ask_sessions` and `session_close_ask`
  answer 1 without a window; `ase::campaign_supply_told` asks the window code under a `catch`.
- a second ASE-L session window at the close button: not tried by me; the second reader drove
  it on the first cut (two unsaved sessions: one `Save State?` each, then the editor's question,
  all as it was after each Cancel). Not driven again after the second pass.
- the session window MINIMIZED when the close button or Quit asks: the box was never shown (the
  reader's P1); cured in the closing pass (point 1 at the top).
- The wheel over the table's own scrollbar (`.ax.sb`) still moves the table AND the form while
  the form scrolls; only the table itself was given the tag (row CF6 turns the wheel over the
  table).
- NOT tried: `Re-run Point` under way at the close;
  something in hand at the close (my change reads and writes no sheet); a block one level down;
  a read-only sheet; a run directory that cannot be written.
- COMMON point 30: `ase::ui::close_ask_sessions` waits in `ase::ui::ask_save_close` (a grab, no
  busy mark on any window); `main_window_close` switches back to the window that was current
  after a Cancel, as before. A script that switches the tab while that box is up was not tried.

## New defects seen beside the item (not cured)

- File > `Quit Xschem`: `No` at `Save State?` closes the session windows, and a `Cancel` at a
  later question leaves them gone (the rehearsal's finding; the close button no longer does this).
- `ase::cosim_supply_take` takes what the LAST deck rendered said. A deck of a simulator whose
  renderer never calls `ase::cosim_supply_keep` leaves an older record in place; a run of such a
  window could take another window's sentence when both hold the same supply text. Read in the
  code, not measured; it is the same for a plain run since issue 1949.

## A blemish the first cut made (CURED in the second pass, point 3 above)

While the form scrolls (dragged shorter than its rows, or a note longer than the table of the
axes can give lines for), the scrollbar of issue 1925's rule stands over the last characters of
the seed row's sentence: `…unless the bench sets a see` (picture `shots/boxesA_1366_short.png`,
one of the two pictures I opened; the other is `shots/boxesA_1366_notice.png`). Nothing is
lost but the letters; the row is as wide as the form. The rule wraps a sentence of the pinned
rows (`ase::ui::fit_sentence`); the seed row is a frame of the scrolled rows and was not given
a cure. At 1366x768 with the notice the form does not scroll, so it is not seen there.

## What is left

- The supply's line was not driven by me in the user's form on the co-simulation bench with VDD
  `3.3V` from the menus (the card's own steps); the second reader drove it on the first cut with
  the real simulator (a campaign of two points, `Re-run Point` pressed, the cure typed: as the
  issue file says). The second pass's repair for an axis over VDD is covered by rows SP5, SP6
  and SW5 on the fixture with a stand-in simulator, and was NOT driven with the real one.
- The form with TWO notices: the form has one notice of its own (OP cards); the supply's line is
  not shown in it, so there is no second one. The note with four refusal lines was measured (F9).
- The pictures were taken; I opened three of them (named where they are cited).

## Files changed (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1966-the-campaign-form-keeps-its-buttons-in-view-a-box-that-asks-comes-above-it-and-the-close-button-asks-save-state.md
?? doc/claude/issues/1967-the-supply-sentence-of-a-co-simulation-goes-up-for-a-campaigns-points-and-for-re-run-point.md
?? doc/claude/left_1915_batch/receipts/R7-Q-fix.md
?? tests/headless/test_ase_campaign_form_and_close_1966.tcl
?? tests/headless/test_ase_campaign_supply_line_1967.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as I was given it. `src/scheduler.c`
is C: the copy was rebuilt with `nice -n 15 make -C src` (rc 0, no warning).
The probes' run directories in my probe folder were removed (simulator output); logs and pictures stay.
