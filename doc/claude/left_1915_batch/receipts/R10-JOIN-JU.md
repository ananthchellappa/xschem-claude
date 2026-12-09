# Tenth round, join J_UR: the form, its boxes, the key (items U and R; issues 2068 to 2070, 2078 to 2081)

9 December 2026. Copy `/home/analog/g10z6` (a linked worktree, detached at `cf5f918c0`, the
merge copy's head with the joins of the tabs, the undo and the Waveform Viewer). Probes and
logs: `/home/analog/gbs15/R10/JU/` (`pre/` the suites before any change, `j2/` the rows of
the key, `s1.log` and `s_mut.log` the band, `final*/` the last runs). Every stacking and
keyboard row was measured on the display arm's private Xvfb at 1920x1080 **with openbox
live** (`AUDIT_WM=openbox`; the suite prints it), by `wm stackorder` and `focus -displayof`.

## What met

- R's raise (`ase::ui::ciw_front`) brings the Command window in front and puts every session
  window's question box (`<session window>.confirm`, `ase::ui::confirm`) back above it. The
  box starts with the keyboard on its `OK` (`Delete`, `Overwrite`); R's binding makes Return
  on `Cancel` cancel. U takes the busy mark off the window that got the key (`callback()`),
  paints the status label from the record of the tab in front (`statusmsg_front_paint()`),
  and leaves the tab in view and the editor by the pointer at a run's end
  (`ase::ui::annot_front_back`, `ase::ui::back_to_pointer_win`).
- Before the join: every suite of U and R green on its arms (12 runs, `pre/verdicts.txt`).
  Nothing was red, and no row drove the two items together.

## What was found

1. **The road that must never happen was not met.** After each of the three refusals of the
   run key (a run under way; `the editor is busy`; the run's own check with the session window
   minimized, issue 2013), with a box of the session up and without, the keyboard is on the
   sheet and not in the box; a Return typed then runs nothing and the box stays up. The same
   where the Command window is mapped a second time (which gives it the keyboard) and the box
   is raised after it. With two tabs the same holds in the tab that is not the bench's;
   neither tab is left marked, each record holds its own line, the label reads the line of the
   tab in front. The end of a run with the other tab in front moves no window and no keyboard.
2. **An older fault at the meeting place, cured (Confirm JU1).** The two entries of the
   schematic window's menu bar that pass their window, Tools > `Netlist and Run (ASE-L)` and
   Tools > `Show in Signal Browser`, pass the canvas `.drw`, which with tabs is also the name
   of the window's FIRST tab. Chosen with the second tab in front: the first tab came in
   front, `Netlist and Run` was asked of the first tab's bench (during its run: `a simulation
   is already running`; with no run under way it starts one), and `Show in Signal Browser`
   brought up the first tab's browser in a new window. The run KEY typed in the same tab is
   asked of the tab in front. Every other menu of the main window already acts on the tab in
   front (`main_window_current`, issue 1720, the user's ruling of 28 November).
3. **No tab shows another tab's sentence.** The new status-line sentences of items A, D, E and
   H, each said by its real door in one tab, are in that tab's record, painted there again
   after a visit to the other tab, never shown in the other tab, and the other tab's own line
   (for one row: the sentence item D says in the tab in FRONT about another tab's form) is not
   lost. Items B and C add no call of a status-line writer (`statusmsg`, `statusmsg_hold`,
   `xschem statusmsg`, `xschem::field_say`): their sentences are boxes, the Command window and
   the terminal (read in the added lines of picks `bfa094a6e` and `7221b690b`).

## What was changed (by proc)

- `ase::menu_win` (new, `src/ase.tcl`, before `ase::show_in_browser_for_current`): `.drw`
  stands for the sheet the schematic window shows (`xschem get drw_front_win`); any other
  window is answered as given.
- `ase::ui::run_for_current` (`src/ase_window.tcl`): a window given by the caller (the menu
  entry's `.drw`) goes through `ase::menu_win` AT THE GESTURE; the key gives none and takes
  the current window, as before. `ase::ui::run_for_window`, the work at idle, is NOT changed
  (R's busy arm, its switch): it is given the tab by name. A first cut put the line in
  `ase::ui::run_for_window` and row RK8b of `test_ase_run_key_1764` went red (the key
  pressed in the first tab, another tab current before the work starts: the work must still
  be the pressed tab's); moved, RK8b is green again.
- `ase::show_in_browser_for_current` (`src/ase.tcl`): the same line.
- `src/startup_quiz_bank.tcl`: one question, `run-entry-with-tabs-asks-tab-in-front` (topic
  `Run key on the sheet`, now 4 of 6), after R's block. No other question touched.
- `tests/headless/test_wave_sigbrowser_digital.tcl`, row **FD70c**, TURNED (see "A red of the
  merge" below).
- No C. No proc of `ase::ui::ciw_front`, `ase::ui::confirm`, `ase::ui::confirm_over`,
  `ase::ui::confirm_drop`, `ase::ui::kbd_back`, `ase::ui::back_to_pointer_win`,
  `ase::ui::run_finished`, `ase::ui::annot_refresh_after_run`, `ase::run_ciw_raise`,
  `statusmsg_hold()`, `callback()` or the tab functions of `src/xinit.c` was changed: read
  whole, measured, left.

## A red of the merge, item U's, found here: row FD70c

`test_wave_sigbrowser_digital` (display arm; registered) read `1 FAILED (81 passed)` on the
base commit's own Tcl (`digital_base.log`: this copy's binary with `XSCHEM_SHAREDIR` on a
`git archive` of `cf5f918c0`), so before any line of the join: `FD70c (0314) a REFUSED context
restore still hands the borrowed semaphore back ... -> {0 0} (exp {0 1})`. Item U changed
`wviewer::leave_ctx` for issue 2078 (the borrowed count goes back only when the restore
landed, because the key's end now lowers the window that got the key) and this older row of
issue 0314 was not in U's set. No report or receipt names it (`/usr/bin/grep -l FD70c` over the
receipts, the readers' reports and the rulings: nothing). Turned: the row keeps its name and
its ticket and expects `{0 0}`, with a comment that says issue 2078 turned it and why. The
product is not changed.

## The rows, and how each was seen red

`tests/headless/test_ase_run_key_refused_keyboard_2068.tcl` (display arm; 13 checks before,
21 now; without a display the two `skip:` lines name the new rows):

| row | what it pins | how it was seen red |
|---|---|---|
| J1 | the older refusal (issue 2013), without and with a box where the Command window is: Command window above the sheet, box above it, keyboard on the sheet and not in the box, a Return typed then runs nothing, the box still up | stand-in M1 (`j2/mut2.log`): a raise that gives the keyboard to the box it puts back above: `{1 1 1 1 0 1 1 0}`, the Return RAN the box's command |
| J2 | the same for `the editor is busy` (the menu entry) | M1, the same value |
| J3 | the same for the key during a run, and with a box where the plain raise does not show (the second map) | M1, the same value, all three |
| J4 | two tabs, the editor busy, the entry asked in the other tab, a box up: as J2, and the other tab stays in view, the label reads its line, both tabs unmarked, each record its own | M1: `{1 1 0 1 1 0}` |
| J5 | the run key typed in the other tab during the bench's run, a box up: answered (no session for that sheet), keyboard on the sheet, tab in view, marks, records, the run goes on | stand-in M3 (an answer that goes to the first tab first): the tab in view `.drw`, the label the bench's line |
| J6 | the run ends with the other tab in front, a box up over the sheet: `wm stackorder .` the same before and after, the keyboard on the sheet, the box up and unanswered, tab in view, editor, label, marks, records | stand-in M2 (an end that raises the Command window with the keyboard): `1 1 0 0 …` |
| J7 | Tools > `Netlist and Run (ASE-L)` chosen with the other tab in front, the editor idle: asked of the tab in front, which stays in view; no window comes or goes | RED ON THE MERGED CODE (`j2/red_before_cure.log`): the tab in view `.drw`, the Command window `a simulation is already running for bench_ase.raw` |
| J8 | the same for Tools > `Show in Signal Browser` | RED ON THE MERGED CODE: the tab in view `.drw`, a window `.x2` came up |

The stand-ins are a probe (`/home/analog/gbs15/R10/JU/mut_2068.tcl`), not in the tree. Row D1
of the suite is red in that probe's run because the probe's copy of the raise names the
older one: the probe's own.

`tests/headless/test_status_label_follows_tab_2079.tcl` (display arm; 7 checks before, 12
now), band S, one table of {item and issue, sentence, door}:

| row | sentence (as the product said it) | door |
|---|---|---|
| S A-2028 | `Move given up, as Escape does: the file is saved from the sheet as drawn` | a move in hand (key `m`), then `xschem save` |
| S D-2038 | `Opened the cell's own schematic, blk.sch: 'schematic' on 'x9' names gone.sch, which is not there.` | `xschem descend -fallback`, the question answered Yes |
| S D-2039 | `Search: no instance 'xnone' on tb.sch; the walk ends here and nothing was selected.` (the other tab's line there: `Go to the tab of tb.sch and go down again: nothing was opened (another tab came in front).`, `hi_descend_other_tab_say`) | `descend_hierarchy xnone.m3` |
| S E-2042 | `See the Command window: 'tb.sch' shows this window's own edits; its autosave file is not this window's.` | Delete, down, the autosave file written by something else, `xschem go_back 1` |
| S H-2048 | `Undo: nothing to take back after going down and up: a sheet below, or its file, was changed.` | Delete, down, an edit saved below, up, `xschem undo` |

Each reads `{1 1 1 1 1 1 1}`: said; shown; the other tab showed its own record and nothing of
the sentence; the other tab's new line stood there; back in the first tab label and record
read the sentence; the other tab still reads its line; and the first tab again. All five are
green on the merged code (U's paint is what makes them so). Seen red with the three
`statusmsg_front_paint();` calls of `src/xinit.c` taken out and the binary rebuilt
(`s_mut.log`): every S row `{1 1 0 1 0 1 0}` (the other tab showed the first tab's sentence
as its own; back in the first tab the label read the other tab's line), rows L1 to L6 red
too. The source was put back (`git status` clean for `src/xinit.c`) and the binary rebuilt
before anything else ran.

## What was run

`run_suites.sh [--nogui]`, `env -u DISPLAY AUDIT_DISPLAY=private AUDIT_WM=openbox
SUITE_TIMEOUT=400`, `nice -n 15 ionice -c 3`, one at a time, the load read before each start
(two waits of 60 seconds, both before one suite of the first of the two last runs:
`waits.txt`). One build at the start (`make.log`, rc 0); two more around the one C stand-in
of band S (`make_mut.log`, `make_back.log`), the source put back before the second.

Before any change (`pre/verdicts.txt`): the 12 runs of U's and R's suites, all PASS.

The last run, on the tree as committed (`final2/verdicts.txt`, 42 runs, every one PASS):

| suite | without a display | display arm (1920x1080, openbox) |
|---|---|---|
| `test_key_mark_own_window_2078` | | PASS (31) |
| `test_netlist_lacks_said_at_run_end_2011` | PASS (4) | PASS (15) |
| `test_run_end_back_to_pointer_window_2081` | | PASS (8) |
| `test_run_end_keeps_tab_in_view_2080` | | PASS (7) |
| `test_status_label_follows_tab_2079` | | PASS (12) |
| `test_ase_results_box_over_dialog_2069` | PASS (1) | PASS (14) |
| `test_ase_run_key_refused_keyboard_2068` | PASS (2) | PASS (21) |
| `test_ase_saved_folder_unreadable_2070` | PASS (5) | PASS (9) |
| `test_startup_quiz` | PASS (570) | PASS (655) |
| `test_issue_stamp` | PASS (102) | |
| `test_home_isolation` | PASS (123) | |
| `test_ase_run_key_1764` | PASS (4) | PASS (18) |
| `test_ase_run_key_minimized_ciw_2013` | PASS (2) | PASS (13) |
| `test_ase_status_bar_says_it_1948` | PASS (8) | PASS (48) |
| `test_ase_run_says_no_netlist_1984` | PASS (2) | PASS (18) |
| `test_ase_campaign_while_running_1939` | PASS (13) | PASS (22) |
| `test_wave_sigbrowser_0315`, `_0318`, `_0319`, `_i12`, `_keys` | PASS (16, 5, 24, 40, 25) | PASS (28, 17, 35, 126, 49) |
| `test_wave_sigbrowser_digital` | PASS (26) | PASS (82), with FD70c turned |
| `test_ase_cosim` | PASS (342) | PASS (342) |
| `test_close_other_window_1720` | | PASS (137) |
| `test_registered_banner_1626` | PASS (10) | |

The run before it (`final/verdicts.txt`, made while the papers were still being written) had
three non-PASS, each understood: `test_startup_quiz` on the display arm (`D41 ... {373} (exp
{372})`: the bank got its new question while the suite was running; green on the frozen
tree), `test_ase_run_key_1764` on the display arm (row RK8b, the first cut of the cure, see
above), `test_wave_sigbrowser_digital` on the display arm (row FD70c, see above).

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z6`: `terminators: 2 (want 2)`,
`hcases: 391 ... dups=0`, `dcases: 343 ... dups=0`, both ending with
`test_no_untitled_litter`, `quiz: complete=1 questions=373 dups=`; topic `ASE-L saved results`
holds six, its cap. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

The siblings of FD70c, looked for (`sweep/verdicts.txt`, display arm): the twelve other
registered suites that drive `wviewer::leave_ctx` (`test_wave_modes`,
`test_wave_sigbrowser_i14`, `test_wave_sigsearch`, `test_wave_grid`,
`test_wave_expr_reattach_1734`, `test_results_select`, `test_op_annot`, `test_annot_show_menu`,
`test_ase_plot_difference_1727`, `test_calc_pick`, `test_calc_skeleton`, `test_calc_plot`): all
PASS. FD70c was the only row of them that still read the old rule.

## What was not reached

- The user's own X server: every row is openbox's. A window manager that gives the keyboard
  to a window it raises is the one road left to a Return in a box (Open JU2).
- A real menu click (the menu posted, then the entry): rows J7 and J8 call the entries'
  commands as the menu bar holds them (`ase::ui::run_for_current .drw`,
  `ase::show_in_browser_for_current .drw`).
- The menu entry chosen in one tab and another tab in front before the work starts at idle
  (row RK8b's shape, which is driven for the key only).
- Whether other older rows outside the suites run here read U's `wviewer::leave_ctx` the old
  way: FD70c was met only because that suite calls a proc of the cure. The full regression
  of the merge copy will tell.
- The other variants of each writer in band S (copy, paste and placement given up; the netlist
  door; the way up's three other short forms; `u`'s four other reasons): one door per writer
  was driven with tabs.
- A run's end that plots (the editor on a Waveforms window, the pointer in the sheet) with a
  box up: row J6's bench plots nothing; U's own rows P1 to P7 and T1c cover the plot.
- The end of a run with tab 2 holding a level BELOW the bench (a session found from depth).

## Confirm cards

### Confirm JU1: with tabs, Tools > `Netlist and Run (ASE-L)` and `Show in Signal Browser` are asked of the tab in front

Before (measured on the merged code, 1920x1080, openbox): two tabs, the bench with its ASE-L
session in the first, another sheet in the second and in front. Tools > `Netlist and Run
(ASE-L)`: the first tab comes in front and its bench is run (during its run: `a simulation
is already running`). Tools > `Show in Signal Browser`: the first tab comes in front and its
browser comes up. The run key in the same tab: `'<sheet>' is not under a registered library`,
the tab stays.
Built: both entries are asked of the tab in front, as the key is and as every other menu of
the main window is (issue 1720). The tab in view stays in view.
If the user wants the old way back: take `set win [ase::menu_win $win]` out of
`ase::ui::run_for_current` and `ase::show_in_browser_for_current`;
rows J7 and J8 and the quiz question `run-entry-with-tabs-asks-tab-in-front` go with it.

## Open cards

### Open JU2: a box of a session starts with the keyboard on `OK`, and the raise puts it back above

Measured (openbox): the raise gives the keyboard to no window, so a Return after a refused key
goes to the sheet. With a raise that gives the keyboard to the box (stood in for), the Return
runs the box's command: `Delete`, `Overwrite`. Options: (1) the box starts with the keyboard on
`Cancel` (R's card Open R6, recommended there for another reason): then a Return in the box
cancels by whatever road the keyboard came; (2) leave, and look on the user's X server (issue
2068, Open 1, now with the box). Recommendation: (1). Not built: R's ruling RP4 left the
keyboard's start as it is, and the choice is the user's.

### Open JU3: the way up's short form says `this window's` in the first tab of a window with tabs

Measured (band S): in the first tab the sentence reads `'tb.sch' shows this window's own
edits; its autosave file is not this window's.` Not measured in a second tab. Options: say
`tab` wherever the schematic window shows tabs; leave. It is item E's sentence (issue 2042)
and the tabs' join's place; no recommendation beyond asking there.
