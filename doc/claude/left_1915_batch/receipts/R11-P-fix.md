# R11-P: the Waveform Viewer and ASE-L's rows (issues 2137, 2138, 2139, 2140)

Item P of the eleventh round, built in `/home/analog/g11p` (a linked worktree at `ce551a8a6`),
nothing committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R11/P/`.
All four issue numbers are used.
Clock (by `date`, MST): begun 23:31:34 on 2026-12-09, cut off with the session at about 00:04,
resumed at about 00:08:45, closed at 01:07 on 2026-12-10; 540 s of that were waits of the guard.
Repair pass 1: 01:55:22 to 03:16 on 2026-12-10, 2340 s of it waits of the guard.
Last pass: 03:40:13 to 04:10 on 2026-12-10, 300 s of it waits of the guard.

**Procs changed** (full names; "pass 1" marks what the repair pass after the second reading
touched):
- `src/ase_window.tcl`: `ase::ui::auto_plot` (five hunks, below), `ase::ui::value_cell` (one
  `if`), `ase::ui::result_view_changed` (two calls; the second in pass 1),
  `ase::ui::result_view_suffix` (one `if`, pass 1), `ase::ui::close` (three records dropped).
- `src/wave_viewer.tcl`: `wviewer::reload` (two hunks; the second rewritten in pass 1),
  `wviewer::select_tab` (one call), `wviewer::close_tab` (one call), `wviewer::history_step`
  (one line), and in pass 1 `wviewer::regenerate` (one call), `wviewer::forget` (one call),
  `wviewer::door_undrawn` (a seventh parameter, `only`).
- In the last pass: `wviewer::attach_raw` (one guarded call in its branch for a read that brought
  data), `wviewer::reload` (the `elseif` that took the mark off is gone), `wviewer::door_undrawn`
  (the list of `wviewer::undrawn` is asked for again with `only` set, and `only` is handed on),
  `wviewer::undrawn_say` (a sixth parameter, `quiet`), `ase::ui::reload_undrawn` (a fifth
  parameter, `quiet`, and one condition), `ase::ui::lbl_reload_sel_away` (the words of the cure).

**Procs added**: `ase::ui::nowave_note`, `ase::ui::nowave_is`, `ase::ui::nowave_follow`,
`ase::ui::nowave_seen` (issue 2137, with the namespace array `ase::ui::nowave`);
`ase::ui::viewname_note`, `ase::ui::reload_sel_gone`, `ase::ui::view_file`,
`ase::ui::viewaway_note`, `ase::ui::viewaway_is`, `ase::ui::viewaway_read` (the last pass),
`ase::ui::lbl_reload_sel_away` (issue 2139,
with the namespace dicts `ase::ui::viewname` and `ase::ui::viewaway`); `wviewer::tab_rows`
(issue 2138); `wviewer::stepping` (issue 2137). No C function changed; no build was needed (Tcl
only). `src/ase.tcl` is not changed.

## Last pass (rulings C1 to C7, `/home/analog/gbs15/R11/rulings11_P1c.md`; the closing reader's report `/home/analog/gbs15/driver/verify11_P1c.md`)

Begun 03:40:13 by `date`. Nothing is committed; `git status --short` reads 16 lines, as before
the pass. The Tcl of before this pass is kept in `/home/analog/gbs15/R11/P/pre2_src/`; the
sections below are corrected where this pass makes them untrue.

- **C1, built: the mark comes off where the selected result is READ.** The function every door
  shares is `wviewer::attach_raw`: `ase::ui::auto_plot` (the plot button and a finished run's
  plot, two calls), `ase::ui::dp_finish` (a Direct Plot), `ase::ui::pd_finish` (a Plot
  Difference), `wviewer::overlay_latest` (the key that draws the result beside what is shown)
  and `wviewer::reload` (File > `Reload`, Ctrl-R; two calls) all load through it. In its branch
  for a read that brought data it asks `ase::ui::viewaway_read` (new) with the file it read; when
  the mark stands and that file is the one the session's selection names
  (`ase::ui::view_file`), `ase::ui::viewaway_note` takes the mark off and paints the title and
  the status bar. The `elseif` of `wviewer::reload` that took the mark off is gone, so there is
  ONE place. Kept: the bars painted by something that read nothing leave the name out (the
  viewer still shows the last run); the pick; the sentence at every Ctrl-R that read something
  else (rows G2139-2 to G2139-9 as they were). **Rows G2139-10** (display, six checks) read
  `wm title` of the ASE-L window and the text of its status bar, and which file the viewer read
  last (`wviewer::attach_record`): (a) while the result is away, no name; (b) the folder back and
  the two bars painted with nothing read: still no name, the pick kept; (c) then the plot button:
  the saved result is read and both bars name it; (d) away again and back, then a Direct Plot:
  the same. Red before: (c) and (d) on the Tcl of before this pass (`pre2_src`: `{0 0}` where
  `{1 1}` is asked) and of before pass 1; (a) is pass 1's own and is green on both, red on the
  Tcl of before the round (`pre_src`: the bars went on naming `tranres`); (b) is the keep, red on
  the Tcl of before pass 1 and of before the round.
- **C2, built: with `only` set only the LINES are left out.** `wviewer::door_undrawn` asks
  `wviewer::undrawn` again at the tab door and hands `only` on as `quiet` to
  `wviewer::undrawn_say`, which hands the whole list to `ase::ui::reload_undrawn` (a fifth
  parameter, `quiet`): the rows of that list are counted for the cells' record
  (`ase::ui::nocurve_rows`) and get no line; a row the door took out itself is said; the
  viewer's own line is not said. **Row T2138-10** (display, the reader's steps U1 to U6): rows
  `lp`, `acv` (`vf(lp)`) and `trd` (`vt(div)`); the AC plot on Tab 1, a second tab with the
  transient's plot, a transient without `div` picked in Results > `Select…`, Ctrl-R on Tab 2
  (`trd` is said, its cell reads `no curve`); the click on Tab 1: `acv` leaves and is said once,
  `trd` is not said again and its cell still reads `no curve`; the same back on Tab 2 and after a
  fill of the pane. Red on the Tcl of before this pass (`wave` in the three places). T2138-9
  stays as it was.
- **C3, no code.** Issue 2137: item 4 no longer says that `U` takes both away in every case, and
  the Limits open with the two sights in a hand's steps: after `u`, a resize of the Waveforms
  window and Shift-u, the cells read `wave` beside the empty viewer; Clear All on the viewer
  that plot left empty keeps `no curve`. The comments over `ase::ui::nowave_note` and in
  `wviewer::regenerate` and the sentence of ruling R4 below are corrected the same way. Both
  sights are pinned as measured by **row C2137-9** (display, three checks; green before and
  after this pass, as a pin of what stays must be).
- **C4, built.** In both sentences of `ase::ui::lbl_reload_sel_away` "make that folder readable"
  became "check that folder's rights"; the rest is word for word. Rows G2139-1 (two checks),
  G2139-8 and G2139-9 follow the words and are red on the Tcl of before this pass; issue 2139
  and the cards below carry the new words.
- **C6.** Card P11-c5 says which cell to look at and when (the cell of `phout` between step 2
  and step 3: `wave` on a row that is not ticked becomes `no curve`; the `no curve` after step 1
  is issue 2020's). Card P11-c1 is the confirm card in the place of the closed one (the pick
  kept, the title follows what is in view; the other option: reset the selection), rehearsed in
  the user's form (`c_c1.txt`). Card P11-o2 names its recommended option and no longer ends on
  a proc and a row name.
- **The quiz**: question `wv-reload-says-the-selected-result-is-gone` has one more clause in its
  proof (the call in `wviewer::attach_raw`) and names the plot button in its `why`; 381
  questions, complete.

**After the pass** (`logs/c2.out`, `logs/c3.out`; every run PASS; no display / display / `--logdir`):

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_plot_no_row_cells_2137` | 8 | 22 | 22 |
| `test_tab_back_rows_rule_2138` | 2 | 20 | 20 |
| `test_reload_selected_gone_2139` | 14 | 38 | 38 |
| `test_replace_plot_step_2140` | 6 | 16 | 16 |
| `test_wave_sharedx_user_strip_2082` (turned) | 9 | 34 | 34 |
| `test_ase_plot_difference_1727` (turned) | 53 | 209 | 211 |
| `test_wave_overlay_latest_1780` (turned) | 167 | 801 | 801 |
| `test_startup_quiz` | 578 | 663 | not run |
| `test_issue_stamp` | 102 | 102 | not run |

The counts of the tables further down are those of their own passes (2137: 19, 2138: 18, 2139:
32 on display then).
**The family on display after the pass** (`logs/fam.cf.txt`): 34 suites, 34 PASS, 3750 checks, none red:
the twelve of the brief's list (2064: 50, 2072: 29, 2021: 63, 2020: 46, 2063: 10, 2086: 51, 2085:
33, 2067: 15, `test_wave_tabs`: 174, 1987: 36, 1705: 92, 1945: 70), eighteen that call the procs
touched (1765: 274, 1766: 43, 1971: 68, 2022: 45, 2071: 43, 1734: 76, 2027: 22, 2024: 26, 1781:
50, 2043: 169, 2019: 61, 1768: 189, 2074: 19, 2023: 32, 2065: 8, 1922: 161, 1917: 125, 1927:
221), `test_ase_plot_outputs` 295, `test_wave_subwindows` 610, `test_wave_viewer` 535 and
`test_ase_saved_folder_unreadable_2070` 9. The quiz was run again on both arms after its new
clause (578, 663).

**Red on the Tcl of before this pass** (`logs/c1.out`, `XSCHEM_SHAREDIR=pre2_src`):
`test_reload_selected_gone_2139` display 6 (G2139-1 twice and G2139-8, G2139-9 for the words;
G2139-10 (c) and (d)), no display 2 (G2139-1 twice, the words); `test_tab_back_rows_rule_2138`
display 1 (T2138-10). The suites of 2137 and 2140 were not run on it (no row of theirs turns
on this pass).

**Not run in this pass**: the whole regression; the family on no display; `sigbrowser`,
`sigsearch`, `calc_plot`, `sod_rect_toggle_1907`, `home_isolation`, `registered_banner_1626`,
`wave_grid`, `no_untitled_litter` on display; the cards other than P11-c1 and the road of issue
2139 in the user's form (their logs are pass 1's, and no code of theirs changed, P11-c4's tab
door excepted: its line is row T2138-7's); every card at 1920x1080.

## Repair pass 1 (the rulings of 01:55 on 2026-12-10, `/home/analog/gbs15/R11/rulings11_P1.md`)

Begun 01:55:22 by `date`. What each ruling became; the sections below are corrected where the
pass changed what they say.

- **R1, built (the stop rule was not needed).** `ase::ui::reload_sel_gone` no longer calls
  `ase::result_view_reset`; it changes nothing. The title follows through a mark per session
  (`ase::ui::viewaway_note`, read by `ase::ui::result_view_suffix`): set by the reload that read
  something else, taken off where a read of the selection succeeds, whoever asked for it (the
  last pass, ruling C1: `ase::ui::viewaway_read`, asked by `wviewer::attach_raw`) and by
  `ase::ui::result_view_changed`. The Outputs pane is not repainted. The four roads, measured:
  1. the folder moved, Ctrl-R: the `reloaded` line of the last run, then the sentence; the title
     without `tranres`; the pick and what the dialog chose unchanged; no `ase: results:` line
     (row G2139-2);
  2. a second Ctrl-R: the sentence again (row G2139-3); the last run selected by hand, Ctrl-R:
     no sentence (row G2139-4);
  3. the last run gone too: `wviewer: nothing to reload: …; the viewer shows what it showed`
     alone, the title and the pick as they were (row G2139-7);
  4. the folder put back, Ctrl-R, no step by hand: `wviewer: reloaded tranres (tran)`, the title
     names it again (rows G2139-3 and G2139-7).
- **R2, built.** `ase::ui::reload_sel_gone` tells a part that is not there (`gone`) from a folder
  on the path that is there and cannot be searched or listed (`unread`); the pick stays in both.
  The two sentences (`ase::ui::lbl_reload_sel_away`, then what was read), word for word:
  - the folder of the session's saved results (issue 2070's state and words):
    `wviewer: the folder of the saved results, <folder>, cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)`
  - another folder on the result's path (the saved result's own):
    `wviewer: the folder <folder> cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)`
  Rows G2139-8 and G2139-9 (the reader's `G2` and `G9`), each with the rights given back and
  the next Ctrl-R reading `tranres` again; G2139-1 holds the question's answers on both arms.
  The sentence for a part that is gone is unchanged.
- **R3, not built**: cards P11-o1 and P11-o2 below, with hand steps.
- **R4, built.** ONE call where every change of a tab's waveforms goes through: the first
  statement of `wviewer::regenerate` after its window check asks `ase::ui::nowave_seen`, which
  drops the mark of the plot with no row and fills the cells when the viewer is no longer the
  empty one that plot left. Not while `wviewer::history_step` is at work (`wviewer::stepping`):
  `u` brings the waveforms back with `wave`, and `U` right after it the empty viewer with
  `no curve`, as before the pass (corrected in the last pass: with a resize of the Waveforms
  window between the two keys the `U` leaves `wave` beside the empty viewer; ruling C3, issue
  2137's Limits, row C2137-9). And one call at the
  window's close: the last statement of `wviewer::forget`. Rows C2137-8, the reader's three
  sights, each cell read as the pane shows it with no fill asked in between, and a fourth for a
  change that puts no waveform in.
  By hand at 1366x768 (`reh/logs/p1_r4.txt`; S0, a run, the three `Plot` boxes unticked): the
  plot button: one empty strip, the cell of `phout` reads `no curve`; Graph > `Add Trace...`,
  `v(plus)`, `OK`: `wave` at once; Graph > `Clear All`: `wave`; the plot button again: `no
  curve`; File > `Close Window` of the Waveforms window: `wave` at once.
- **R5**: one line in issue 2137's Limits. **R7**: one line in issue 2138's Limits.
- **R6, built.** `wviewer::door_undrawn` has a seventh parameter, `only`; `wviewer::tab_rows`
  passes it, and the door then says the rows taken out now and nothing a second time. Row
  T2138-9 turned (the phase is not said again; its cell still reads `no curve`), T2138-1 pins
  the call. (The last pass, ruling C2: only the LINES are left out; the cells' record is told
  of every waveform with no curve, row T2138-10.)
- **R8**: the cards under "Decisions that are the user's" have their hand steps from S0 and the
  log of their rehearsal at 1366x768; issue 2139's Limits name a folder that cannot be read,
  issue 2137's follow R4 and R5.
- The quiz question `wv-reload-says-the-selected-result-is-gone` turned with R1: its
  explanation says that the selection stays, and its proof holds that
  `ase::ui::reload_sel_gone` has no `ase::result_view_reset`, the mark and the sentence.
- **Red on the Tcl of before this pass** (`/home/analog/gbs15/R11/P/pre1_src`, the two files
  rebuilt to the blob ids the reader's diffs name, `c39689ba2` and `26c7bd435`;
  `logs/pre1.txt`): `test_plot_no_row_cells_2137` display 3 (C2137-8 three times), no display
  none; `test_tab_back_rows_rule_2138` no display 1 (T2138-1), display 2 (T2138-1, T2138-9);
  `test_reload_selected_gone_2139` no display 10, display 20; `test_replace_plot_step_2140`
  none (not changed).
- **The suites after the pass** (`/home/analog/gbs15/R11/P/final3.sh`, logs `logs/fam.h?.txt`;
  every start behind the guard, which held them for minutes at a time: the load stood above 14):

  | suite | no display | display | `--logdir` |
  |---|---|---|---|
  | `test_plot_no_row_cells_2137` | 8 checks | 19 | 19 |
  | `test_tab_back_rows_rule_2138` | 2 | 18 | 18 |
  | `test_reload_selected_gone_2139` | 14 | 32 | 32 |
  | `test_replace_plot_step_2140` | 6 | 16 | 16 |
  | `test_wave_overlay_latest_1780` (turned in the first pass) | 167 | 801 | 801 |
  | `test_wave_sharedx_user_strip_2082` (turned) | 9 | 34 | 34 |
  | `test_ase_plot_difference_1727` (turned) | 53 | 209 | 211 |

  All pass. `test_startup_quiz` 578 and `test_issue_stamp` 102 pass without a display. On the
  no-display arm ten suites of the family also ran on the pass's last source and pass
  (`logs/fam.gn.txt`: `test_wave_other_doors_no_curve_2064` 6,
  `test_append_plot_undo_2072` 4, `test_reload_row_with_no_curve_2021` 19,
  `test_row_legend_and_value_cell_2020` 27, `test_wave_is_empty_names_saved_2063` 5,
  `test_wave_undo_row_rule_2086` 4, `test_wave_undo_follows_view_2085` 10,
  `test_ase_row_other_kind_cause_2067` 8, `test_wave_tabs` 56,
  `test_wave_follow_at_reload_1987` 5).
  After the rehearsal the family ran on the display arm (`logs/fam.hf.txt`): 35 of 35 pass
  (4506 checks): the 12 of the brief's family, `test_ase_plot_outputs` 295, `test_wave_viewer`
  535, `test_wave_subwindows` 610, the 18 other suites found by the grep, `test_startup_quiz`
  663 and `test_issue_stamp` 102.
  And without a display (`logs/fam.hm.txt`): 31 suites, 30 pass (2289 checks), `test_calc_plot`
  skips itself there: the 18 other suites found by the grep, the 8 large viewer and plot suites,
  `test_home_isolation`, `test_registered_banner_1626`, `test_wave_grid`,
  `test_no_untitled_litter`. `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11p`
  and `tclsh tests/headless/issue_stamp.tcl` answer as before the pass (lists unchanged, no
  problem).
- **Not run after the pass**: on the display arm `test_wave_sigbrowser`, `test_wave_sigsearch`,
  `test_calc_plot`, `test_sod_rect_toggle_1907`, `test_home_isolation`,
  `test_registered_banner_1626`, `test_wave_grid`, `test_no_untitled_litter` (all eight ran
  without a display); with `--logdir`
  only the seven suites of the table; the whole regression (the driver's); the cards at
  1920x1080; cards 2137 and 2140 in the user's form again (their roads are as in the first
  rehearsal).
- **The clock and the guard**: the pass ran from 01:55:22; the guard held my starts 16 times, 2340 s in all
  (`logs/waits.txt`, the lines after the first six; the load stood at 14 to 18).
  Two background runs of mine were ended early with TaskStop while they stood in the guard, no
  suite cut (`final2.sh` at 02:15, to run the suites in the order the hand-back needs;
  `final3.sh` at 02:35, when its second part was found to use a probe whose helper `try`
  shadowed Tcl's own command: one rehearsal run was lost and run again). No `kill`.
- `git status --short` in the copy: 16 lines before the pass and 16 after (no file added).

## What is built

| card (answer) | issue | what a designer sees now |
|---|---|---|
| `after-the-plot-button-with-no-row-ticked-…` (`cells`) | 2137 | after a plot that found no row ticked and left the Waveforms window with nothing in it, the Value cells that read `wave` read `no curve` (issue 2020's words); `wave` again at the next plot that draws a row, and when `u` in the viewer brings the waveforms back |
| `row-on-a-viewer-tab-that-is-not-in-front-…` (`tab`) | 2138 | back on a tab (its button, or the tab in front closed), the rows of another analysis than the result in view leave that tab and are said once with their cure; their cells read `no curve`; a switch with nothing to take out says nothing; no undo step |
| `saved-result-selected-then-its-folder-moved-…` (`say`) | 2139 | Ctrl-R reads the last run and says `wviewer: the selected result 'tranres' is gone: <what is missing> is no longer in <folder>; the last run was read instead: <file> (<analysis>)`; the ASE-L title stops naming the saved result while it is out of reach; the selection stays, the line is said at every such Ctrl-R, and the folder put back is read again by the next Ctrl-R; a folder that is there and cannot be read is said as that (pass 1) |
| `under-replace-a-plot-that-takes-none-…` (`step`) | 2140 | the plot button's plot into a viewer that is up and holds none of ASE-L's rows is one undo step: the card's steps end on the empty strip at one `u` |

Each issue file has What a user did and saw, What it does now, Limits and Open:
`doc/claude/issues/2137-*.md`, `2138-*.md`, `2139-*.md`, `2140-*.md`
(`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`).

### How each is built (the smallest change found)

- **2137.** A mark per session, `nowave(key)`: `ase::ui::auto_plot` sets it at the end of its
  branch for no row to draw, where a viewer is up (`ase::ui::nowave_note $key 1`), and takes it
  off once a plot has its rows in (`… 0`). `ase::ui::value_cell` shows `no curve` for a `wave`
  cell while `ase::ui::nowave_is` holds: the mark is there AND the session's viewer is up AND no
  tab of it holds a waveform (asked of the model when the cell is filled, so a `u`, a hand plot
  or a state read back cannot leave `no curve` beside a curve after the next fill).
  `wviewer::history_step` asks `ase::ui::nowave_follow` after `u` and `U`, which fills the cells
  again where the mark stands.
- **2138.** `wviewer::tab_rows` is ONE call, `wviewer::door_undrawn $token {} {} 1 1` (the rule
  a Direct Plot asks: `ase::ui::reload_refuse` with the strips folded first; `same` 1: silent
  with nothing taken out). `wviewer::select_tab` and `wviewer::close_tab` (its branch where the
  tab in front is closed) call it last, after their own line and log line. No new call site of
  `wviewer::regenerate`.
- **2139** (as it stands after pass 1). `ase::ui::result_view_changed` notes the saved folder
  and name it paints (`ase::ui::viewname_note`). `wviewer::reload` asks
  `ase::ui::reload_sel_gone` before `wviewer::reload_source`: with the session's view on the
  last run, the file the view named not to be found, and that file in the folder last painted,
  it answers `{name what dir why}` and CHANGES NOTHING (`why` is `gone`, or `unread` where the
  first folder on the path that is there cannot be searched or listed). After a read the reload
  says `ase::ui::lbl_reload_sel_away`'s sentence and what was read instead, and marks the
  session (`ase::ui::viewaway_note $token 1`): `ase::ui::result_view_suffix` leaves the saved
  result's name out of the title and the status bar while the mark stands for that selection.
  A read of the selection that succeeds takes the mark off, at the one load every door shares
  (`wviewer::attach_raw` asks `ase::ui::viewaway_read`); so does
  `ase::ui::result_view_changed` (any change of the selection). With nothing read the reload
  returns before any of it.
- **2140.** In `ase::ui::auto_plot`, before the destination's `switch` (left as it was): under
  `Replace`, in a viewer that was up before the press, at the plot button (not a finished run),
  where the target subwindow holds none of ASE-L's traces (`wviewer::owned_in`, the test
  `wviewer::owned_clear` makes), the step is taken with `wviewer::plot_undo_open` right after
  the switch, and closed after the rows with `wviewer::plot_undo_close` (given back when the
  plot drew nothing) and marked by the rule of the step under `Append` right above it:
  `wviewer::plot_step_mark` where the plot kept the analysis in view (`u` puts the sheet back
  exactly), `wviewer::replace_step_mark` where it put another analysis in view.

### "Today", measured first (COMMON point 24)

Each card's Today is reproduced by my suites on the Tcl of before
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R11/P/pre_src`, the three changed files from
`git show HEAD:`): `{1 1 wave {}}` back on the tab (2138), `reloaded` of the last run alone under
a title with `tranres` (2139), `{wave wave}` beside `{{}}` (2137), one `u` to `{{lp div}}`
(2140). The table of red rows is under "Rows" below. The user's form: "The rehearsal" below.

### The rehearsal (the user's form, off screen)

(The first build's rehearsal. After repair pass 1 card 2139's road was pressed again, with the
second Ctrl-R, the folder put back and a folder without rights: `reh/logs/p1_c2139.txt`, under
P11-c3 below; card 2138's again: `p1_c2138.txt`, under P11-o3. In the table below, the last
column of row 2139 is the first build's: its second Ctrl-R and its selection by hand are no
longer what the tree does.)

Each card's steps were run as typed: the four terminal lines of
`/home/analog/gbs15/R11/P/reh/typed/lines_ac.txt` (a scratch workarea `~/r11try_wa` with a copy
of `sky130A`, then `./sky130A/run.sh …/test_ac/schematic/test_ac.sch --norecent --netlist_path
~/r11try_wa/sim`) in a throwaway HOME with a copy of the user's settings, on a private Xvfb with
openbox, ngspice through the link the earlier rounds used (`/home/analog/gbs15/R9/simbin`). The steps are pressed by
`reh/sc/cards_p11.tcl` (menus by their labels, the `Plot` and `Enable` boxes, the plot button,
Results > `Save…` and `Select…`, File > `New Tab`, the tab's button, Ctrl-R, `u`, `U`, Alt+F5),
with the helpers of the earlier rounds read from their folders. Twelve starts: each card at
1366x768 and at 1920x1080 on this tree, and at 1366x768 on the tree of before the round
(`/home/analog/g11o`, read only). Logs `reh/logs/c21NN_{1366,1920,today}.txt`, pictures
`reh/shots/`. Every start ended with exit 0, no probe error, nothing new or changed in the
tree's `sky130A`, no autosave file.

| card | the tree of before (1366x768) | this tree (1366x768 and 1920x1080, the same) |
|---|---|---|
| 2137 | the three `Plot` boxes unticked, `tranres` selected, plot button: `ase: no waveform output has Plot ticked`, one empty strip, the cell of `phout` reads `wave` | the same line and strip; the cell reads `no curve` (picture `c2137_1366_c2137.png`); `u` brings `out minus` back and the cell reads `wave`; a row ticked and the plot button: `wave` |
| 2138 | AC plot of `out minus gain` and `phout` on Tab 1; File > `New Tab`; `tranres` selected, Ctrl-R; Tab 1 clicked: `gain` (`vf(out)`) is drawn from the transient (1008 points, 0.910089 .. 0.910277), its cell reads `wave`, only `wviewer: tab 'Tab 1'` is said | back on Tab 1 the legend reads `{out minus} phout`, nothing is drawn under `gain`, its cell reads `no curve`, and after `wviewer: tab 'Tab 1'` the lines `ase: no curve for 'gain' (vf(out)): …` and `ase: no curve for 'phout' (ph(out)): …` are said; to Tab 2 and back: the two tab lines alone; `u`: `out minus`, both cells `no curve` |
| 2139 | `tranres` selected (title `… test_ac — tranres (unsaved) *`), `mv sim/saved sim/saved_away` in another terminal, Ctrl-R: `wviewer: reloaded test_ac_ase.raw (ac) (3 traces …)` alone; the title still names `tranres`, after a second Ctrl-R too | Ctrl-R: `ase: results: last run.`, the `reloaded` line, then `wviewer: the selected result 'tranres' is gone: saved is no longer in <workarea>/sim; the last run was read instead: test_ac_ase.raw (ac)`; the title reads `… test_ac (unsaved) *`; a second Ctrl-R says the `reloaded` line alone; the folder moved back, `tranres` selected again by hand, Ctrl-R: `reloaded tranres (tran)`, the title names it |
| 2140 | run (plot of `out minus`), the boxes unticked and the plot button (empty strip), `out` ticked and the plot button, `u`: `out minus` (undo list `0 1`); a second `u` changes nothing | `u`: the empty strip (undo list `1 1`); a second `u`: `out minus`; `U`: the empty strip |

**Where the keyboard is, and which window is in front** (read with `focus` and `wm stackorder`
at the steps below; the same at both sizes, and the same on the tree of before at every step):
- before the first step: the keyboard on the ASE-L window, which is in front;
- after the run, the boxes clicked or a result selected in the ASE-L window (2137 step 5, 2139
  step 5): the keyboard on the Waveforms window, the ASE-L window in front;
- after the plot button (2137 step 7; 2140 steps 4 and 5) and after File > `New Tab`: the
  keyboard on the Waveforms window, which is in front;
- after Ctrl-R, after the click on the tab's button, after `u`: the keyboard on the Waveforms
  window's canvas, that window in front.
No step of the four cards moves the keyboard or a window differently from before.

**The windows at 1366x768**: main window 1307x1040+51+30 (the user's stored size, taller than
the screen, as before); ASE-L 1047x546+317+162; Waveforms 683x652+60+60; Results > `Select…`
673x743+0+0, its lower edge at 763 of 768; Results > `Save…` 666x232+698+511; the box `Save
State?` at Quit 477x156+466+487. At 1920x1080: Waveforms 960x918+60+60, `Select…` 673x752 with
its lower edge at 1075 of 1080. None of these is made or placed by this item.

## Rows (four suites, registered in `hcases` and `dcases` before `test_no_untitled_litter`)

| suite | rows | red on the Tcl of before (`logs/pre.txt`) |
|---|---|---|
| `test_plot_no_row_cells_2137` | C2137-1 to -4 both arms, -5 to -7 display | no display: 2 checks (C2137-1 twice); display: 5 (C2137-1 twice, C2137-5 twice, C2137-7) |
| `test_tab_back_rows_rule_2138` | T2138-1 both arms, -2 to -9 display | no display: T2138-1 (no such proc); display: 8 (T2138-1, -2 twice, -3, -4, -6, -7, -9) |
| `test_reload_selected_gone_2139` | G2139-1 both arms, -2 to -7 display | no display: 7 (G2139-1, no such proc); display: 14 (those 7, G2139-2 three times, -3, -4, -6, -7) |
| `test_replace_plot_step_2140` | U2140-1 to -4 both arms, -5 to -8 display | no display: 2 (U2140-1 twice); display: 7 (U2140-1 twice, -5 twice, -6, -7, -8) |

Rows that are controls (green before and after, on purpose): C2137-2, C2137-3, C2137-4, C2137-6
(the Limits), T2138-5, T2138-8, G2139-5, U2140-2, U2140-3, U2140-4, the second half of U2140-6.
`skip:` lines: on `--nogui` each of the four suites prints one line naming its display rows
(C2137-5 to -7, T2138-2 to -9, G2139-2 to -7, U2140-5 to -8); none on the display arm and none
on `--logdir`. No row of mine reads the session log (nothing of this item
writes a log line); the four suites were still run once with `--logdir`.

### The suites and their arms (the last pass, on the last code: `/home/analog/gbs15/R11/P/final.sh`, logs `logs/fam.f?.txt`)

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_plot_no_row_cells_2137` | 8 checks | 15 | 15 |
| `test_tab_back_rows_rule_2138` | 2 | 18 | 18 |
| `test_reload_selected_gone_2139` | 8 | 21 | 21 |
| `test_replace_plot_step_2140` | 6 | 16 | 16 |

- **No display**: 50 suites, 49 pass (3415 checks), none red; `test_calc_plot` skips itself
  there (`no X: Plot needs a real waveform viewer window`). The 50: mine, the 12 of the brief's
  family, 20 found by a grep for the procs I changed, the 8 large viewer and plot suites, the 6
  fences (`test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 578,
  `test_registered_banner_1626` 10, `test_wave_grid` 520, `test_no_untitled_litter` 21).
- **Display** (a private Xvfb with openbox): 38 of 38 pass in the last pass (3431 checks): mine,
  the family, the 20, `test_issue_stamp`, `test_home_isolation`; among them
  `test_wave_overlay_latest_1780` 801, `test_wave_tabs` 174, `test_append_plot_undo_2072` 29,
  `test_wave_undo_row_rule_2086` 51, `test_wave_sharedx_user_strip_2082` 34. The 8 large suites
  and the other four fences ran on the display once, on the same source files (unchanged since
  00:28:50), before the last pass: `test_startup_quiz` 663, `test_registered_banner_1626` 10,
  `test_wave_grid` 774, `test_no_untitled_litter` 21, `test_ase_plot_outputs` 295,
  `test_wave_subwindows` 610, `test_wave_viewer` 535, `test_calc_plot` 133,
  `test_wave_sigbrowser` 373, `test_wave_sigsearch` 250, `test_sod_rect_toggle_1907` 36, all
  pass (`logs/fam.g2.txt`); `test_ase_plot_difference_1727` was 6 red there, its rows were
  turned (below), and it passes at 209 (`logs/fam.t1.txt`).
- **`--logdir`**: 8 of 8 pass (1112 checks): mine, `test_append_plot_undo_2072` 31,
  `test_wave_overlay_latest_1780` 801, `test_wave_sharedx_user_strip_2082` 34, `test_wave_tabs`
  176.
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11p`: `hcases` 395, `dcases` 351,
  no duplicate, two terminators, the quiz bank complete with 381 questions and no duplicate id.
- The whole regression was not run (the rules leave it to the driver).
- The guard made my starts wait six times, 540 s in all (`logs/waits.txt`). One run was cut
  off by the session's interruption at about 00:04 (`test_wave_overlay_latest_1780`, exit 137)
  and was run again. I stopped no process.

**Rows turned in other suites, with their reason in the same change** (COMMON point 68):
- `test_wave_overlay_latest_1780`, three rows OV34 (the release by the plot button; the two
  rows on fixture `ov34y4`): the fixture's first plot is the plot button into a viewer emptied
  by Clear All, and the release plot finds the rows deleted by hand: both are steps now. The
  walk of the first row is two presses longer (`{v(vb) {} IN {IN OUT} {}}`), and what the step
  that holds IN and OUT shows is read while it is on screen; the counts of the other two are one
  more. Their claims (what is kept, which run a step comes back on) are unchanged.
- `test_wave_sharedx_user_strip_2082`, row V2082-10: its list of step marks reads `plot replace
  plot replace-live` where it read `replace plot replace-live`: the fixture's first press of the
  plot button, into a viewer that holds a trace added by hand and none of ASE-L's rows, is a
  step now, named a plot's (it kept the transient in view).
- `test_ase_plot_difference_1727`, six rows (GG2, GG4, GG10, GG14, GG15, GG17; display arm; the
  suite is green at 209 checks on the Tcl of before and was 6 red on mine): their helper
  `gg_clear_tilde` is Graph > `Clear SubWin` and then the plot button under `Replace`, the card's
  case with another emptying. One press of `u` crossed both and the rows counted it; now the
  first press takes the plot off and the next undoes the clearing. GG2, GG4, GG10: the count of
  presses reads 2. GG14, GG15: a third press of `u` (and of `U`), with what the second press
  shows (the cleared subwindow) added to the row. GG17: two presses. Their claims (which
  difference comes back, what its bar reads, what is said once) are unchanged.

## Join

**The last pass, for whoever changes the same procs.** `wviewer::attach_raw` has one new line, the
last of its branch `if {[wviewer::dget $att n 0] > 0}`, after `wviewer::one_point_say`: a guarded
call of `ase::ui::viewaway_read`. `wviewer::reload` lost three lines (the `elseif` after the
block that says the selected result is gone). `wviewer::undrawn_say` and
`ase::ui::reload_undrawn` each have one more optional last parameter, `quiet`, 0 for every
caller but `wviewer::door_undrawn`; a branch that adds a parameter to either must keep both.
`ase::ui::value_cell` and `ase::ui::auto_plot` are as pass 1 left them.

**For G (issue 2121, `g11g`).** No new caller of `ase::ui::kbd_back`, `ase::ui::run_started`,
`ase::ui::auto_plot_idle` or `wviewer::open`. No branch of mine brings a window forward or takes
the keyboard (`ase::ui::viewaway_note` repaints the title and the status bar's text with
`ase::ui::refresh_title` and `ase::ui::refresh_status`, which raise and focus nothing). In `ase::ui::auto_plot` my hunk 1 sits ABOVE the line
`if {![wviewer::open $key]} { return }`, at the end of the branch for no row to draw, with the
`op` branch and the `wasup` and `ase::ui::viewer_refused` lines between them; hunk 0 sits below
it, after the `was2072` lines; none touches the line itself or the two after it.

**For T (issue 2146, parts 2 and 3) and S.** Every hunk, by proc:
- `ase::ui::auto_plot` (`src/ase_window.tcl`), five hunks:
  0. right after the two `was2072` lines (before `if {$run} {`): `set was2140 {}` and
     `if {$dest eq {replace} && $wasup && !$run} { catch {set was2140 [wviewer::dget
     [wviewer::attach_db_of $key] type {}]} }` (the analysis in view before this plot's load);
  1. in the branch `if {![llength $rows]} {`, right before its last `return`:
     `catch {ase::ui::nowave_note $key 1}` (after the `door_undrawn` call of issue 2064);
  2. right after `set ut2072 {}`: a comment, `set ut2140 {}`, `set none2140 0` and an `if
     {$dest eq {replace} && $wasup && !$run} { catch { … wviewer::owned_in … } }` block; THE
     `switch -exact -- $dest` IS UNCHANGED (the quiz question `ase-replace-keeps-hand-plots`
     proves on its line `replace   { wviewer::owned_clear $key }`: keep that line's text);
     right after the switch: `if {$none2140} { catch {set ut2140 [wviewer::plot_undo_open $key]} }`;
  3. right after `catch {ase::ui::nocurve_note $key $nocv_}` (the rows are in):
     `catch {ase::ui::nowave_note $key 0}`;
  4. right after the `if {$ut2072 ne {}} { … }` block: its twin `if {$ut2140 ne {}} { catch {
     if {[wviewer::plot_undo_close $key $ut2140]} { … replace_step_mark or plot_step_mark … } } }`
     (the same test of `$was2140` against the analysis in view now).
  If T adds a second plotting road for a noise result inside this proc, hunks 0, 2 and 4 belong
  to the road that calls `wviewer::owned_clear`; hunk 3 after any road that has its rows in. If
  T changes which analysis the load reads, `was2140` must still be read BEFORE that load.
- `ase::ui::plot_outputs`: not changed.
- `ase::ui::value_cell` (for S): one statement added as the FIRST line inside
  `if {$t eq {wave}} {`: `if {[ase::ui::nowave_is $key]} { return [ase::ui::lbl_value_nocurve] }`
  (the quiz question `ase-out-no-row-ticked-cells-read-no-curve` proves on that text).
- `ase::ui::result_view_changed`: one statement before its `return $v`:
  `catch {ase::ui::viewname_note $key $v}`; and (pass 1) one right after
  `dict set viewpainted $key $v`: `catch {ase::ui::viewaway_note $key 0 0}`.
- `ase::ui::result_view_suffix` (pass 1): its first statement,
  `if {[ase::ui::viewaway_is $key]} { return {} }` (the quiz question
  `wv-reload-says-the-selected-result-is-gone` proves on that text).
- `ase::ui::close`: after `catch {unset reloadout($key)}`: the three records dropped.
- `wviewer::reload` (`src/wave_viewer.tcl`), two hunks: (1) after the `busy` refusal and before
  `set src [wviewer::reload_source $token]`: `set gone2139 {}` and the guarded call of
  `::ase::ui::reload_sel_gone`; (2) right after `wviewer::log_action [list wviewer::reload
  $token]` and before `catch {wviewer::follow_moved $token $was}`: the `if {[llength $gone2139]
  == 4} { … }` block (pass 1; its `elseif` went in the last pass) that says the sentence with
  `[wviewer::db_label $rf $type]` and calls `::ase::ui::viewaway_note $token 1`
  (the quiz proof holds two of its texts: keep `; the last run was read instead:
  [wviewer::db_label $rf $type]` and `catch {::ase::ui::viewaway_note $token 1}`). If T
  changes which analysis `$type` is for a noise result, the line follows it by itself; if T
  adds a road on which the reload reads another file than `reload_source` answered, the test
  `g_live` (is `$rf` the session's own results file) decides between "the last run was read
  instead" and "<file> was read instead".
- `wviewer::regenerate` (pass 1): one statement right after
  `if {![dict exists $windows $token]} { return 0 }`: the guarded call of
  `::ase::ui::nowave_seen $token`, not while `wviewer::stepping` answers 1.
- `wviewer::forget` (pass 1): the same call as its last statement before `return {}`.
- `wviewer::door_undrawn` (pass 1): a seventh parameter `{only 0}`; where it was
  `catch {set dead [wviewer::undrawn $token]}` it is `if {!$only} { catch { … } }`. The
  other callers, which pass fewer arguments, are as they were.
- `wviewer::select_tab`, `wviewer::close_tab`: `catch {wviewer::tab_rows $token}` as the last
  statement before `return 1` (in `close_tab`: of the branch that thaws another tab).
- `wviewer::history_step`: one line after `catch {wviewer::step_rows $token $sr_was}`. Its NAME
  is read by `wviewer::stepping` (`string match *history_step` over the callers): a rename
  takes that test with it.
- `src/startup_quiz_bank.tcl`: two entries after `wv-u-does-not-draw-a-row-of-another-analysis`
  (topic `Waveform viewer reload`, now 5), two after `wv-append-plot-is-an-undo-step` (topic
  `Plot destinations`, now 3); one sentence added to the `why` of `ase-out-value-cell-no-curve`.
- `tests/run_regression.tcl`: four lines in each list, before `test_no_untitled_litter`.

**For every item whose rows or look cards count `u` presses**: the plot button under `Replace`
into a viewer that is up and holds none of ASE-L's rows (after Clear All or Graph > `Clear
SubWin`, after the rows were deleted by hand, after the plot button with no row ticked, on a new
tab or subwindow) is one more step than before. A fixture that opens the viewer by hand and then
presses the plot button gains one step at its head. Seen so in three suites (above); the search
for others: every `test_*.tcl` under `tests/headless` that presses the plot button and reads the
undo list or presses `u` is in the lists I ran (`/home/analog/gbs15/R11/P/lists.sh`).

## Decisions that are the user's

Every card starts from **S0**, typed in a terminal at the root of the tree, then two presses:

    rm -rf ~/r11try_wa
    mkdir -p ~/r11try_wa && cp -r sky130A ~/r11try_wa/
    ln -s "$PWD/src" ~/r11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_wa/xschem_libs_newsym
    cd ~/r11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r11try_wa/sim

`Close` on the Tip of the day; Tools > `Launch ASE-L`. The bench `test_ac` has the analyses
`op`, `ac`, `tran` enabled and the Outputs rows `out`, `minus` and `phout` (`ph(out)`), all with
`Plot` ticked. "The plot button" is `~` at the right of the ASE-L window. Each card was pressed
off screen at 1366x768 in a throwaway HOME (`reh/typed.sh`, probe `reh/sc/cards_p11b.tcl`); its
log is `/home/analog/gbs15/R11/P/reh/logs/<name>.txt`.

### Open (two sensible behaviours; the narrower one is built)

**P11-o1 (issue 2140): the plot that OPENS the Waveforms window is no undo step.** Recommended:
`leave`.
1. S0. Simulation > `Netlist and Run`: the Waveforms window opens with `out minus`.
2. `u` with the pointer over the Waveforms window.
Seen today (`p1_o1.txt`): after step 1 the undo list reads `0 0`; `u` changes nothing (`out minus`
stays), and `U` after it changes nothing.
- `leave` (built): there is no sheet before that plot to go back to.
- `step`: `u` would show the Waveforms window with one empty strip, and `U` the plot again.

**P11-o2 (issue 2140; meets issue 1780, `rule 1780` in the user's queue): a finished run's plot
into a viewer that holds none of ASE-L's rows is no undo step.**
1. S0. Simulation > `Netlist and Run`: `out minus`.
2. Click the `Plot` boxes of `out`, `minus` and `phout` (all unticked); the plot button: one
   empty strip.
3. Click the `Plot` box of `out` (ticked). Simulation > `Netlist and Run`: the run's own plot
   draws `out`.
4. `u` with the pointer over the Waveforms window; then `U`.
Seen today (`p1_o2.txt`): step 2 says `ase: no waveform output has Plot ticked` and leaves one
empty strip; step 3 draws `out`; `u` shows `out minus`, the plot of before the emptying (the undo
list reads `0 1`): one press went back across the run's plot and the emptying; `U` shows `out`.
- `leave` (built, as before): a run's plot takes no undo step where it finds none of ASE-L's
  rows to take out. Issue 1780's rule stands whole: such a plot leaves the redo list as it was
  and keeps the run that list was made on, so a net plotted by hand and taken out with `u`
  before the run still comes back with `U` after it, on the run it showed.
- `step`: each plot is one `u` at this door too: step 4 would end on the empty strip of step 2.
  It gives up issue 1780's rule there: a step clears the redo list, so the `U` after the run no
  longer brings back what was undone before it, and the run kept for that list is let go.
Recommended: `leave`, until the question of issue 1780 that the user kept is answered.

**P11-o3 (issue 2138): the tab switch is no undo step.**
1. S0. Outputs > `Add Output`: Name `gain`, Expression `vf(out)`, `Plot` ticked, `OK`.
2. Simulation > `Netlist and Run`. Results > `Save…`, name `tranres`, `OK`.
3. Click the `Enable` box of `tran` (unticked); the plot button: the AC plot, `out minus gain`
   and `phout`.
4. File > `New Tab` in the Waveforms window. Results > `Select…`, the row `tranres`, `Select`.
   Ctrl-R in the Waveforms window.
5. Click `Tab 1`: `gain` has left the strip, its cell reads `no curve`, one line names it.
6. `u` with the pointer over the Waveforms window.
Seen (`p1_c2138.txt`): at step 4 the Ctrl-R says `ase: no curve for 'phout' (ph(out)): …`; at step
5, after `wviewer: tab 'Tab 1'`, ONE line, `ase: no curve for 'gain' (vf(out)): Cannot plot
vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results >
Select and press ~ to plot the AC rows`; the legend reads `{out minus} phout`, both cells `no
curve`. To `Tab 2` and back: the two tab lines alone. Step 6: the undo list reads `0 1`, the
strips are those of the step before (`out minus` on one strip), and `gain` is not back.
- `no` (built): a tab switch is navigation; `u` goes to the step before it.
- `yes`: one `u` on that tab would put `gain` back, until the next switch takes it out again.

**P11-o4 (issue 2138, finding F2): the X of a strip on a tab that was not in front.**
1. Steps 1 to 3 of P11-o3.
2. Graph > `Axes…` on the first strip: X from `10` to `100000`, `OK`.
3. Step 4 of P11-o3, then click `Tab 1`.
Seen (`p1_o4.txt`): after step 2 the first strip reads X `1 .. 5` on its logarithmic axis (10 to
100000); back on `Tab 1` it holds `out minus` on X `0 .. 1e-07`, linear: the typed X is gone, and
`gain` has left.
- `as it stands` (built, older, issue 1987): at the Ctrl-R every strip of every tab that holds
  a waveform takes the X of the analysis in view; the typed X is lost on the tab that was not
  in front.
- `at the Ctrl-R`: the rows of another analysis leave every tab at the Ctrl-R itself, so such
  a strip keeps a typed X as on the tab in front (a larger change of issue 2021's rule).

**P11-o5 (issue 2139, finding F3): the other doors with the saved result out of reach.**
1. S0. Simulation > `Netlist and Run`. Results > `Save…`, name `tranres`, `OK`.
2. Click the `Enable` box of `tran`; the plot button. Results > `Select…`, `tranres`, `Select`.
3. In another terminal: `mv ~/r11try_wa/sim/saved ~/r11try_wa/sim/saved_away`.
4. The plot button (in place of Ctrl-R).
Seen today (`p1_o5.txt`): the plot button plots the last run (`{out minus} phout`) and says nothing
about the selected result; the title goes on reading `… test_ac — tranres (unsaved) *` until the
next Ctrl-R.
- `leave` (built): only Ctrl-R and File > `Reload` say the sentence; the card names Ctrl-R.
- `say there too`: the plot button, Alt-Shift-P and a Direct Plot say the same sentence.

**P11-o6 (issue 2137): a viewer that holds only waveforms plotted by hand.**
1. S0. Simulation > `Netlist and Run`.
2. Graph > `Add Trace...` in the Waveforms window: `v(plus)`, `OK`.
3. Click the `Plot` boxes of `out`, `minus` and `phout` (all unticked); the plot button.
Seen (`p1_o6.txt`): after step 2 the strip holds `out minus v(plus)`; step 3 says `ase: no waveform
output has Plot ticked`, `v(plus)` stays alone, and the cell of `phout` reads `wave`.
- `wave` (built: "when nothing is in the viewer"): the hand's waveform stays, and the cells
  read `wave`.
- `no curve`: the cells read `no curve` whenever none of ASE-L's own waveforms is in the viewer.

### Confirm (a choice I had to make to build at all)

**P11-c1 (issue 2139; in the place of the card that ruling R1 closed): with the selected result
out of reach the pick is kept, and the title follows what is in view.**
1. S0. Simulation > `Netlist and Run`. Results > `Save…`, name `tranres`, `OK`.
2. Click the `Enable` box of `tran`; the plot button. Results > `Select…`, `tranres`, `Select`.
   The title of the ASE-L window ends `— tranres (unsaved) *`.
3. In another terminal: `mv ~/r11try_wa/sim/saved ~/r11try_wa/sim/saved_away`. Ctrl-R in the
   Waveforms window. Look at the title bar of the ASE-L window and at its status bar.
4. In the terminal: `mv ~/r11try_wa/sim/saved_away ~/r11try_wa/sim/saved`. The plot button.
   Look at the two bars again.
Seen (`c_c1.txt`, pressed off screen at 1366x768 after the last pass): after step 2 the title
reads `Analog Sim Environment test_ac — tranres (unsaved) *` and the status bar `State:
(unsaved) — tranres`. Step 3: `wviewer: reloaded test_ac_ase.raw (ac) …`, then `wviewer: the
selected result 'tranres' is gone: saved is no longer in ~/r11try_wa/sim; the last run was read
instead: test_ac_ase.raw (ac)`; the title reads `Analog Sim Environment test_ac (unsaved) *`
and the status bar `State: (unsaved)`. Step 4: the plot button draws `out minus` from the
transient of `tranres`, and the two bars read `… test_ac — tranres (unsaved) *` and `State:
(unsaved) — tranres` again; a Ctrl-R after it says `wviewer: reloaded tranres (tran)` alone.
In Results > `Select…` nothing was pressed after step 2.
- `keep` (built): nothing is deselected. While the result is away the two bars do not name it,
  and every Ctrl-R says that it is gone and what was read instead; once it is in reach again the
  first door that reads it (Ctrl-R, the plot button, a Direct Plot) shows it and the two bars
  name it again, with no step by hand.
- `reset`: the Ctrl-R that finds the result gone selects the last run. The title then needs no
  rule of its own, and the result that came back must be selected again in Results > `Select…`.

**P11-c2 (issue 2139): a file picked by path that is gone is said at Ctrl-R too.**
1. S0. Simulation > `Netlist and Run`.
2. In another terminal: `cp ~/r11try_wa/sim/test_ac_ase.raw ~/r11try_wa/sim/other.raw`.
3. Results > `Select…`, the path of `other.raw` typed in its field, `Select`. Ctrl-R in the
   Waveforms window.
4. In the terminal: `rm ~/r11try_wa/sim/other.raw`. Ctrl-R, twice.
Seen (`p1_c2.txt`): step 3 says `wviewer: reloaded other.raw (ac) …`; at step 4 each Ctrl-R says
`wviewer: reloaded test_ac_ase.raw (ac)` and `wviewer: the selected result 'other.raw' is gone:
other.raw is no longer in ~/r11try_wa/sim; the last run was read instead: test_ac_ase.raw (ac)`.
The other option: only a saved result is said, and a picked file that is gone reads the last run
without a word at Ctrl-R, as before the round.

**P11-c3 (issue 2139): the words of the two sentences**, and where they are said.
1. Steps 1 to 3 of P11-o5, then Ctrl-R in the Waveforms window, twice.
2. In the terminal: `mv ~/r11try_wa/sim/saved_away ~/r11try_wa/sim/saved`. Ctrl-R.
3. In the terminal: `chmod 000 ~/r11try_wa/sim/saved/*/test_ac`. Ctrl-R.
4. In the terminal: `chmod 755 ~/r11try_wa/sim/saved/*/test_ac`. Ctrl-R.
Seen (`c_c2139.txt`, pressed again after the last pass for the new words; `~` stands for the
throwaway HOME): step 1, each Ctrl-R: `wviewer: reloaded
test_ac_ase.raw (ac) …`, then `wviewer: the selected result 'tranres' is gone: saved is no longer
in ~/r11try_wa/sim; the last run was read instead: test_ac_ase.raw (ac)`; the title reads `Analog
Sim Environment test_ac (unsaved) *` (it read `… test_ac — tranres (unsaved) *`). Step 2: `wviewer:
reloaded tranres (tran)`, the title names `tranres` again. Step 3: `wviewer: reloaded
test_ac_ase.raw (tran)`, then `wviewer: the folder of the saved results,
~/r11try_wa/sim/saved/sky130_tests_ase/test_ac, cannot be read, so the selected result 'tranres'
was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead:
test_ac_ase.raw (tran)`; the title without `tranres`. Step 4: `wviewer: reloaded tranres (tran)`,
the title with it. The words are mine to confirm: "is gone: <what> is no longer in <folder>", "the
folder of the saved results, <folder>, cannot be read, so the selected result '<name>' was not
read: check that folder's rights, then press Ctrl-R again", "the folder <folder> cannot be read,
so …" for another folder on the path, and the endings "; the last run was read instead: <file>
(<analysis>)" and "; <file> (<analysis>) was read instead".

**P11-c4 (issue 2138): the tab in front closed asks the rule for the tab that comes to the
front** (the card says "coming back to a tab").
1. Steps 1 to 4 of P11-o3.
2. File > `Close Tab` in the Waveforms window (Ctrl-W), with `Tab 2` in front.
Seen (`p1_c4.txt`): `wviewer: closed tab 'Tab 2' (1 left)`, then `ase: no curve for 'gain'
(vf(out)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC
analysis in Results > Select and press ~ to plot the AC rows`; `Tab 1` shows `{out minus} phout`,
nothing is drawn under `gain`, both cells read `no curve`; the keyboard is on the Waveforms
window's canvas. The other option: only a click on a tab asks the rule.

**P11-c5 (issue 2137): a finished run's plot with no row ticked gives the same cells as the
plot button.**
1. S0. Simulation > `Netlist and Run`.
2. Click the `Plot` boxes of `out`, `minus` and `phout` (all unticked).
3. Simulation > `Netlist and Run`.
Which cell to look at, and when: the Value cell of `phout`, between step 2 and step 3. After
step 1 it reads `no curve` already, and that is issue 2020's rule, not this card's: the row is
ticked and the run's plot gave it no curve. After step 2 it reads `wave` (the row is not ticked,
so issue 2020's rule no longer speaks). The sight of this card is the change at step 3: `wave`
becomes `no curve` on a row that is NOT ticked, beside a Waveforms window with one empty strip.
Seen (`p1_c5.txt`): after step 1 `phout` reads `no curve`; after step 2 `wave`; after step 3
the Waveforms window holds one empty strip and the cell reads `no curve`; the cells of `out` and
`minus` keep their figure (`910.1m`) throughout. After that run the keyboard is on the main window and the
Waveforms window in front, as after every run on this tree. The other option: only the plot
button's plot with no row gives `no curve`.

### What changed that nobody asked for (against the Tcl of before)

1. At the plot button's new step the redo side goes, as at every step (2140).
2. At Ctrl-R with the selected result out of reach the title and the status bar stop naming it
   (2139); nothing else of the session window is repainted, and the selection is not touched.
3. Three rows of `test_wave_overlay_latest_1780`, one of `test_wave_sharedx_user_strip_2082` and
   six of `test_ase_plot_difference_1727` count one more step (above).
4. The `why` of the quiz question `ase-out-value-cell-no-curve` gained a clause.

## Gaps I know of

- **2140 at a finished run's plot** and **at the plot that opens the viewer**: not built (P11-o1,
  P11-o2): after a RUN into an emptied viewer one `u` still goes back two plots.
- **2139 at the other doors** (P11-o5).
- Not driven in the user's form: issue 2139's saved result's own folder moved out of `saved`
  or without rights of its own (rows G2139-2 and G2139-8 only; the rehearsal moved the whole
  `saved` folder, as the card does, and took the rights of the folder of the saved results),
  and the last run gone too (row G2139-7 only); issue 2140 beside a waveform plotted by hand and
  across analyses (rows U2140-6 to -8 only). Driven by hand in pass 1 (the cards below): the
  tab closed with File > `Close Tab`, a file picked by path, a finished run's plot with no row,
  a waveform added by hand. Pass 1's cards were pressed at 1366x768 only. The user's own X
  server was not used (a private Xvfb with openbox, as the rules ask).
- Not driven: a second ASE-L session window on the same bench (each has its own viewer, cells and
  selection; read from the code, written in the Limits); a campaign under way; a block one level
  down; a replay of a session log of the cards' roads (the item writes no log line; the tab
  switch's and the reload's own lines replay the rule, and the suites ran with `--logdir`); a
  state saved before this change (nothing stored is read differently; nothing new is stored).
- Time and memory: not measured by a probe. `ase::ui::value_cell` gains one array lookup per
  cell; while the mark of issue 2137 stands it walks the viewer's strips once per `wave` cell.
  Since pass 1 every `wviewer::regenerate` asks `wviewer::stepping` (a walk over the callers)
  and one array lookup; every paint of the ASE-L title asks `ase::ui::viewaway_is` (one dict
  lookup).

## Findings

### F1 MEDIUM (the card's defect at a second door, not built): a finished run's plot into a viewer with none of ASE-L's rows is no undo step
After the plot button with no row ticked (an empty strip), a row ticked and a RUN: the run's
plot draws the row; one `u` goes back to the plot of before the emptying. A step there collides
with issue 1780's rule (a run's plot that takes no point leaves the redo side and keeps the run
for it: `wviewer::hold_manual`'s `redo` test; rows OV34). With the step taken at both
doors (tried, then taken back): five OV34 rows were red, and in the row of a run's plot into an empty viewer the redo
step was gone while two results stayed loaded and one copy kept (`{1 0}` beside `{1 2}`).
Cure: the step at the run's door too, with `hold_manual`'s test following it; small in code,
the rows of that rule to turn.
See it: `test_replace_plot_step_2140` row U2140-6, second half.

### F2 LOW, older (issue 1987's follow, seen through the card): a strip on a tab that is not in front loses a typed X range at Ctrl-R
Row T2138-4 holds both: `{0 {} {}}` on the tab that was not in front, `{1 10 100000}` on a tab
in front. The row is still on its strip when the tabs follow the analysis in view.

### F3 LOW, older: with the saved result's folder gone, the plot button, Alt-Shift-P and a Direct Plot read the last run without a word
The title follows only at the next Ctrl-R. The plot button has a line for a picked FILE that is
gone (`ase::ui::lbl_plot_picked_gone`), none for a saved result's folder.

### F4 LOW (new with the step of issue 2140, pinned): the empty strip that `u` brings back keeps the X it had
The AC plot emptied, the session set to its transient, a row ticked and the plot button, then
`u`: the empty strip comes back with the AC's logarithmic X while the transient is in view
(`{{}} 1`, exactly as it stood before the plot). Nothing is drawn on it; `U` and the plot button
pressed again both draw the row on the linear X. Row U2140-8 holds all of it; issue 2140, Limits.

## What the driver must decide

1. P11-o2 (ruling R3: open, not built): the run's door of issue 2140, which meets issue 1780's
   rule of the kept run and the redo list.
2. P11-o1 (open, `leave` recommended): the plot that opens the viewer is no step.
3. The merge: ten rows of three other features' suites were turned for the new step (1780: 3,
   2082: 1, 1727: 6); a later item whose rows press the plot button into an emptied viewer and
   then count `u` needs the same turn.
4. P11-o3 to P11-o6 and P11-c1 to P11-c5 are cards for the user's page, each with its hand steps
   and the log of its rehearsal under "Decisions that are the user's". P11-c1 is the confirm card
   that took the place of the one ruling R1 closed (the pick kept, the title follows what is in
   view; the other option: reset the selection).
