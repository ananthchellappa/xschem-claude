# R14-K: ASE-L's plot doors (issues 2276 and 2277)

Builder's receipt, twelfth round, third batch, second half, item K. Started 20:20:21 on 13 December
2026 (`date`), time limit 130 minutes; ended 21:48:01 (`date`), 88 minutes after the start; 300 s of them waited at the guard (five
waits of 60 s for load, `K/logs/waits`). Copy
`/home/analog/g14k` (a linked worktree at `fb0fa086e`, the landed head; the brief was written
against `c81bc62c2`); probes, logs and their outputs in `/home/analog/gbs15/R14/K/`. Nothing
committed. Both issue numbers are used. One pass, with two repairs of my own first cut inside it
(`## About my own runs`).

**A repair pass followed on 14 December** after the second reading and the driver's rulings: its
whole record is `## Repair pass`, near the end. The cards (`## Decisions that are the user's`) and
`## Join` are rewritten as they stand after it; the other sections above it are the first pass's
record and say `first cut` where the repair pass changed what they describe.

**Procs changed or added (full names). No C function is changed. No proc's argument list is
changed.**

`src/ase_window.tcl`:
- `ase::ui::dp_finish` (changed, four places): the first line `catch {ase::ui::sel_file_lift $key}`
  (issue 2277); `catch {ase::ui::dp_refused_short $key}` at the operating point's `return 0` and at
  the `return 0` of the refusal before the read (issue 2276, 1); in the loop of the refused signals
  the note `tok2276`, and after the loop the cause said once (`ase::ui::dp_nospectrum_words`,
  issue 2276, 2)
- `ase::ui::dp_refused_short_words`, `ase::ui::dp_refused_short`, `ase::ui::dp_nospectrum_words`
  (new, before `ase::ui::dp_nothing_words`)
- `ase::ui::plot_outputs` (changed, one line after its session test): `catch {ase::ui::sel_file_lift $key}`
- `ase::ui::viewname_note` (changed): the record gets a third element, 1 where the view's own
  results file was a file that could be read when the window showed the view
- `ase::ui::sel_file_away`, `ase::ui::sel_file_lift`, `ase::ui::sel_file_unlift` (new, after
  `ase::ui::viewname_note`)
- `ase::ui::reload_sel_gone` (changed, three lines at its head): asks `ase::ui::sel_file_away`
  first and gives its answer
- `ase::ui::lbl_reload_sel_away` (changed): the words for `filelink` and `fileunread`
- `ase::ui::result_view_suffix` (changed, one line): `if {$v eq {}} { catch {set v [ase::ui::heldview_is $key]} }`
- `ase::ui::heldview_before`, `ase::ui::heldview_failed`, `ase::ui::heldview_is`,
  `ase::ui::heldview_read`, `ase::ui::heldview_sel`, `ase::ui::heldview_drop` (new, after
  `ase::ui::result_view_suffix`), and the namespace variable `ase::ui::heldview`
- `ase::ui::viewaway_read` (changed, one line at its head): `catch {ase::ui::heldview_read $key $path}`
- `ase::ui::run_started` (changed, one line before its `ase::result_view_reset`):
  `catch {ase::ui::heldview_before $key 1}`
- `ase::ui::run_finished` (changed, three places): `catch {ase::ui::heldview_before $key}` before
  its `ase::result_view_reset`; `catch {ase::ui::heldview_failed $key}` at the end of the branch of
  a run that failed (not one that Stop ended); after the exit-code branches the record is dropped
  where it does not stand
- `ase::ui::close` (changed): the two records of this item go with the session

`src/ase.tcl`:
- `ase::result_view` (changed, two lines at its head): {} while `ase::viewlift($key)` exists
- `ase::result_sel_note`, `ase::result_sel_forget` (changed, one line each): `ase::ui::heldview_sel`

`src/wave_viewer.tcl`:
- `wviewer::reload`, `wviewer::overlay_latest` (changed, one line each, before their
  `reload_sel_gone` question): `::ase::ui::sel_file_lift $token`
- `wviewer::forget` (changed, one line at its end): `::ase::ui::heldview_drop $token 1`

No new call names a file of a run directory by one of the procs row SVR-D1 of
`test_ase_saved_results_1705` scans for (`ase::ui::sel_file_away` takes the selection's own path
and the name of `ase::live_rawpath`; `ase::ui::dp_nospectrum_words` takes the file from
`ase::ui::dp_finish`): that suite is green.

## What is built

(The first cut. What the repair pass added or changed: `## Repair pass`, `What each ruling became`.)

**Issue 2276 (card O25), both things.**
1. A Direct Plot refused BEFORE the read puts up the short form `Direct Plot: nothing plotted; see
   the Command window` over the ASE-L status bar and on the Waveforms window's status row, through
   `ase::ui::plot_why` (the short form of issues 2147 and 2236: no new widget, the same rule for
   when it goes). Its line in the Command window is as before. Two refusals before the read: nets
   over a noise result (`ase::ui::dp_noise_unread`, the card's measured case) and a session that
   shows the operating point alone (measured by me: `out/before_p23.txt`, `DP OP-net`).
2. A saved result noted `noise` whose file holds no spectrum: after the line of each refused
   signal ONE sentence says the cause and the cure (`ase::ui::dp_nospectrum_words`). The cure was
   followed (the last run's sweep picked in Results > Select, the Direct Plot again: drawn).

**Issue 2277 (card W42), both things.**
1. `ase::ui::reload_sel_gone` answers for the FILE too (`ase::ui::sel_file_away`: gone, a link to
   nowhere, without rights; the folder standing), and Ctrl-R, the plot button, a Direct Plot and
   Alt-Shift-P read the last run and say Ctrl-R's sentence with the file's name. How the read is
   made: `ase::result_view` answers {} for the session while the door's own proc works
   (`ase::ui::sel_file_lift`), so every file question inside the door (`ase::last_rawfile`,
   `ase::last_vcdfiles`, the Values the plot button fills) is the last run's, exactly as with the
   folder gone; the sentence, the mark, the title and issue 2236's short form are then the code
   issue 2188 built, unchanged. The lift is tied to the door's frame (the unset of a local
   variable), so a `return` or an error anywhere in the door ends it.
2. After a run that FAILS both bars name the saved result again while the Waveforms window holds
   its curves (`ase::ui::heldview_*`). The name comes off at the launch as at every launch; the
   failed end puts it back; it goes at a read of other curves, at a selection, when the Waveforms
   window closes, at the next launch.

Today, measured first on the unrepaired code (`out/before_p1.txt`, `out/before_p23.txt`): the
card's `Today` holds in every cell I drove. Two things the card does not say, for the file without
rights: a Direct Plot said nothing at all, and Alt-Shift-P said `Every waveform in this window
already shows the result in view (tranres (tran)). There is nothing else to overlay.`

What the brief names and I found changed by the first half: nothing on my road (the procs the
brief lists are as it describes them at `fb0fa086e`).

## Cards

| card | chosen | built | issue |
|---|---|---|---|
| `a-direct-plot-that-is-refused-says-so-in-the-command-window-alone` (O25) | `build` | (1) and (2); the card's "left beside them" is left; a third place for the short form, the schematic window's status line, polite (rulings R5 and V3) | 2276 |
| `older-where-the-saved-results-own-file-is-out-of-reach-four-doors-say-four-other-sentences-after-a-run-that-fails-the` (W42) | `build` | (1) at six doors (the card's four, a Plot Difference by ruling R6, Ctrl-click on the plot button by ruling V2), three kinds, also for a result selected after its file went (R4, at the doors); the Value column and the Select form follow what the bars name (R1 to R3, V1); (2) the run that fails, and the run that Simulation > `Stop` ends (R7) | 2277 |

## Rows, and how each was seen red

Red = the same binary and the same suites with the unrepaired Tcl of `/home/analog/g14wb/src` as
share directory (`K/rs.sh <arm> <suite> before`; logs `K/logs/*.before.*.log`).

- `tests/headless/test_sel_file_away_2277.tcl` (new, both lists): as the suite stands, 39 of 65
  rows red on the display arm (21:19:56), 8 of 9 without a display. Green on Before, as controls:
  the rows `the file as it was again, the door again` (all but Alt-Shift-P's for the file without
  rights), `K2277-6` (the older sentences), `K2277-7` (a Plot Difference), `the read that replaces
  the curves`, `what is not changed`, and the `no background error` rows.
- `tests/headless/test_dp_refused_short_2276.tcl` (new, both lists): as the suite stands, 12 of 24
  red on the display arm (21:19:08), 3 of 4 without a display. Green on Before as controls: `it
  goes at a Direct Plot that draws`, the cure followed, the result that holds a spectrum,
  `K2276-5` (a refusal after the read). Row `K2276-6` (issue 2236's short form stays) is green on
  Before too; its proof is `out/after_t5.txt`, lines `GUARD`: the same scene with the guard of
  `ase::ui::dp_refused_short` taken out in memory shows the Direct Plot's own short form in both
  places, and with the guard issue 2236's stays.
- Rows TURNED, each with its reason in a comment beside it (they pinned the rule a card replaced;
  seen red on my code before the turn, `K/logs/family_gui_1.txt`):
  - `G2139-1` and `G2139-5` of `test_reload_selected_gone_2139` (the file alone removed: "the
    reload is told nothing", "issue 2064's line as before, nothing read"): now the answer with
    `filegone`, and the last run read with Ctrl-R's line.
  - the last row of `W2210-3` of `test_dp_noted_noise_agrees_2210` (an earlier door's short form
    goes and "both places are clear"): now the Direct Plot's own short form stands in both. The
    row also puts the earlier form up as the product's doors do (the one before taken down first).
  - `JA-T6` of `test_ase_join_run_bars_forms_2188`: label and comment only. It said "a build of
    that card turns this row"; it stays green because its scene has no Waveforms window, and the
    row now says so.

## What I ran (each behind the guard, one at a time, `TMPDIR=/home/analog/t14/k`)

All through `K/rs.sh` (one suite on one arm: `sh /home/analog/gbs15/R14/ok_to_run.sh`, then
`TMPDIR=/home/analog/t14/k AUDIT_SCREEN=<screen> nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>`) and `K/run.sh`
(one probe through `tests/headless/gated_xschem.sh --pipe -q --nolog --script`, `timeout 400`,
the same guard, display and TMPDIR). The verdict lines are in `K/logs/batch_<arm>_<n>.txt` and
`K/logs/stage2.txt`, each suite's log in `K/logs/<suite>.<arm>.<before|after>.<screen>.log`.
The full regression was not run (the driver's).

| what | arm | ended (`date`) | result |
|---|---|---|---|
| the family, the fences and the suites a grep for the changed procs' names found: 29 suites | display | 21:06:28 | 29 of 29 `ALL PASS` |
| the same 29 | `--logdir` | 21:17:42 | 29 of 29 `ALL PASS` |
| the same 29, run again after my last edit of a source file | `--nogui` | 21:23:02 | 28 `ALL PASS`, 1 `SKIP`: `test_ase_join_run_bars_forms_2188` skips itself with no X, by its own design |
| the two new suites at 1366x768 | display | 21:18:37 | `ALL PASS` (24 checks), `ALL PASS` (65 checks) |
| the two new suites with the unrepaired Tcl | display, `--nogui` | 21:19:56 | red, as `## Rows` says |
| 37 more registered suites: the 15 that name one of the short form's or the view's procs, the 21 that call `ase::ui::dp_finish`, and `test_ase_plot_row_cure_2023` (`K/out/list3.txt`) | display | 21:28:04 | 37 of 37 `ALL PASS` |
| the same 37 | `--nogui` | 21:29:02 | 30 `ALL PASS`, 7 `SKIP` (suites that skip themselves with no X: `test_ase_log_seam_0207`, `test_cmdmode_descend_0201`, `test_select_label_text_1904`, `test_sod_colours_1906`, `test_sod_pick_no_select_0204`, `test_sod_rect_1902`, `test_sod_take_back_1903`) |
| the same 37 | `--logdir` | 21:34:51 | 37 of 37 `ALL PASS` |
| `tclsh tests/headless/issue_stamp.tcl`, after my last edit of an issue file | - | 21:34:54 | `ISSUE-STAMP: ok (0 problems)` |
| the 46 other registered suites that call a proc I changed (`ase::ui::run_finished`, `ase::ui::plot_outputs`, `wviewer::reload`, `wviewer::overlay_latest`, `wviewer::forget`, `ase::result_sel_note`, …; `K/out/not_run.txt`, named so before I ran them) | display | 21:41:21 | 46 of 46 `ALL PASS` |
| the same 46 | `--nogui` | 21:42:55 | 46 of 46 `ALL PASS` |
| the four of the 46 whose rows on the session log skipped on the display arm (`test_append_plot_undo_2072`, `test_form_stays_above_2272`, `test_results_select_is_logged_2120`, `test_run_key_log_line_2125`) | `--logdir` | 21:45:53 | 4 of 4 `ALL PASS`, no `skip:` line |

So: the 29 and the 37 on three arms, the 46 on two (four of them on `--logdir` as well), 112
suites in all, no red, no timeout. The `skip:` lines of the 37 and the 46 on the display arm are
`REF12` of `test_ase_cosim` (a fixture of the user's own folder that is not there) and the rows
on the session log of the four suites above. How the lists were made: `/usr/bin/grep -l` over `tests/headless/test_*.tcl` for the
names of the procs I changed or call (`result_view_suffix`, `result_view_reset`, `viewaway`,
`viewname`, `reload_sel_gone`, `sel_away_say`, `dp_noise_unread`, `lbl_reload_sel_away`,
`plot_why`, `status_why`, then `ase::ui::run_finished`, `ase::ui::run_started`, `rw_finished`,
`result_sel_note`, `result_sel_forget`, `ase::result_view`, `wviewer::forget`, `dp_finish`,
`plot_outputs`, `overlay_latest`, `wviewer::reload`).

The 29, with the checks on the display / `--logdir` / `--nogui` arm:
`dp_refused_short_2276` 24/24/4; `sel_file_away_2277` 65/65/9; `dp_noted_noise_agrees_2210`
25/25/3; `sel_away_short_form_2236` 44/44/6; `plot_selected_gone_2188` 45/45/5;
`ase_join_run_bars_forms_2188` 29/29/skip; `reload_selected_gone_2139` 41/41/14;
`noise_run_plots_2147` 88/88/64; `action_pos_2162` 97/99/86; `startup_quiz` 833/833/748;
`ase_saved_results_1705` 98/98/85; `registered_banner_1626` 10/10/10; `ase_simchoice_1395`
31/31/31; `fluid_capture_1817` pass/pass/pass (it prints no count); `wave_grid` 782/782/525;
`short_forms_go_at_run_start_2211` 9/9/2; `ase_cosim_sentence_and_tran_wrap_1949` 28/28/8;
`wave_other_doors_no_curve_2064` 50/50/6; `pin_marker_1724` 151/151/81;
`typed_reload_and_clear_ask_2029` 57/71/11; `wave_reload_1766` 43/43/8; `ase_plot_outputs`
295/295/131; `ase_plot_difference_1727` 209/211/53; `noise_other_doors_2148` 33/33/1;
`wave_overlay_latest_1780` 801/801/167; `sod_rect_toggle_1907` 36/36/23; `issue_stamp`
102/102/102; `home_isolation` 123/123/123; `no_untitled_litter` 29/29/28.

`skip:` lines, read in every log. On the display and `--logdir` arms none is a row of mine: the
rows of `test_action_pos_2162`, `test_ase_plot_difference_1727` and
`test_typed_reload_and_clear_ask_2029` that need the session log (they run on `--logdir`, which
is why three counts are higher there), the double click on a locked device of
`test_action_pos_2162` (runs with no display), and row G1 of `test_no_untitled_litter` (it is
about the full regression's cases). With no display my two suites say one line each: `K2276-1 to
K2276-6 need a display`, `K2277-1 to K2277-7 and K2277-F need a display`; the other suites' rows
that need a window skip there as before.

Earlier runs of the same pass, kept for the record: the family on the display before I turned
the three rows (`K/logs/family_gui_1.txt`: `W2210-3`, `G2139-1`, `G2139-5` red, the rest green);
a first `--nogui` batch at 20:51:19 (`K/logs/batch_nogui_1.txt`: `test_startup_quiz` row A9 red,
an option of my question over the length the bank allows; shortened, green since).

Probes (outputs in `K/out/`): `before_p1`, `before_p23` (today, on the unrepaired code);
`after_p1`, `after_p2`, `after_p23`, `after_t2`, `after_t3`, `after_t3b`, `after_t4` (after, and
the states beside the item); `after_t5`, `before_t5` (the cost, the proof of row `K2276-6`).

## The states beside the item that I tried

| state | what it did |
|---|---|
| the file gone, a link to nowhere, without rights x Ctrl-R, the plot button, a Direct Plot, Alt-Shift-P | the last run read, the one line, bars without the name, the short form in both places, the pick kept; the file back: the saved result read and named (`out/after_p1.txt`, rows `K2277-1` to `-4`) |
| the same x a Plot Difference | as before, nothing read, its own sentence (row `K2277-7`) |
| the file gone and no last run | each door's older sentence, nothing else moved (row `K2277-6`) |
| a saved result selected when it already had no file | not called gone (row `K2277-A`) |
| a second ASE-L session window (another session) | untouched by a door and by a failed run in the first (`out/after_t4.txt`, `TWO`) |
| no display | nothing read, nothing said, nothing raised, no lift left (rows `K2277-A`, `K2276-A`) |
| a door that raises; a door inside a door | the lift ends with the outer door's frame (row `K2277-A`) |
| `u`, `U` after a Direct Plot that read the last run in the file's place | the net out, the net back; bars and short form not moved (`out/after_t4.txt`, `UNDO`) |
| `u`, `U` after a Direct Plot refused before the read | nothing taken back; the viewer's own note on its row (`u: nothing to undo`), the line over the session's bar stays (`UNDO2`) |
| a run that fails: the plot button, Ctrl-R, a Direct Plot after it (no last run on disk) | the name stays; Ctrl-R reads the saved file again (`out/after_t2.txt`, `A`) |
| a second failing run; a run that ends well; the next launch | named again; not named, the last run read; the name off for the run (rows `K2277-F`) |
| a selection after the failed run (the last run; the saved result again) | the bars follow the selection (rows `K2277-F`) |
| the Waveforms window closed before or after the failed run | neither bar names it (row `K2277-F`) |
| a run that Stop ended | as before: `Status: Stopped`, no name (`out/after_t4.txt`, `STOP`) |
| the folder moved away, or the file gone, before the run fails | as before: no name (row `K2277-F`) |
| 1366x768 | both new suites green there (`K/logs/*.1366x768x24.log`) |
| NOT tried: `Re-run Point`, a campaign under way, Load State, a state from an older file, the user's start line and settings | see `## Gaps I know of` |

## What changed that nobody asked for (Before against After)

1. With the file out of reach the PLOT BUTTON fills the Values from the last run at that press
   (as it does with the folder gone); before it filled nothing (`ase: no results …`). (First cut:
   I wrote here that a later repaint of the pane reads the saved folder again. The second reader
   measured that Ctrl-R after the file is back did not, nor the Select form opened and closed.
   The repair pass made the column follow what the bars name: `## Repair pass`.)
2. With the file out of reach Ctrl-R now reads, so it writes its line `wviewer::reload <session>`
   into the session log, as after every reload that read; before it read nothing and logged none.
   Alt-Shift-P with the file gone reads too and logs `wviewer::overlay_latest <session>` (the
   second reader's F10).
3. With the file WITHOUT RIGHTS a Direct Plot said nothing and Alt-Shift-P said that every
   waveform already showed the result in view; both now read the last run and say the sentence.
4. A Direct Plot refused before the read replaces an earlier door's short form (`Nothing plotted:
   …`) by its own; before, both places were left clear (the turned row of `W2210-3`).
5. A session that shows the operating point alone gets the short form too (the card's measured
   case is the noise result).
6. After a failed run Ctrl-R (which reads the saved file again from the viewer's own record) now
   happens under bars that name that result; before, under bars that named none.
7. The time of the changed questions, per call, 2000 calls each on the fixture session, before
   against after (`out/before_t5.txt`, `out/after_t5.txt`; the machine was loaded, so take the
   size and not the digits): `ase::result_view` 24 against 29 microseconds;
   `ase::ui::result_view_suffix` 39 against 40; `ase::ui::reload_sel_gone` with the file there 24
   against 58 (it asks the disk for the file now), with the file gone 23 against 30.
   `ase::ui::reload_sel_gone` is asked once at a door's press (the four doors and
   `ase::ui::pd_finish`), `ase::ui::result_view_suffix` at a repaint of the two bars;
   `ase::result_view`, which many readers ask, gained one `info exists`.

## Decisions that are the user's

(As they stand after the repair pass. The driver's rulings R1 to R8,
`/home/analog/gbs15/R14/rulings14_K1.md`, decided K-O1, K-O2 and K-O4 and changed K-C7 and K-C8;
each of those five says below what was made of it, the other option, and how to undo it.)

Decided by the rulings, built in the repair pass (to CONFIRM with the user):
- **K-O1 -> R6: a Plot Difference is the fifth door.** With the selected result's file out of reach
  it reads the last run and says the sentence, as the four others. Other: as it was (it read
  nothing and said `… the session's results file is gone; run again …`, untrue while a last run
  exists). Undo: take out `catch {ase::ui::sel_file_lift $key}` at the top of `ase::ui::pd_finish`
  and before the first `ase::last_rawfile` of `ase::ui::plot_difference`, and the line
  `if {!$pread} { catch {ase::ui::sel_away_inview $key $gone2188} }`; rows `K2277-7`.
- **K-O2 -> R7: a run that Simulation > `Stop` ended keeps the name**, as a run that fails. Other:
  it keeps none (as before). Undo: take out `catch {ase::ui::heldview_failed $key}` in the stopped
  branch of `ase::ui::run_finished`; the last row of `K2277-F`.
- **K-O4 -> R5: the refused Direct Plot's short form has a third place**, the status line of the
  schematic window that holds the design. Other: the two places alone. Undo: take out the first
  line of `ase::ui::dp_refused_short` (`catch {ase::ui::dp_refused_field $key}`); row `K2276-7`.
  Where each of the three is in view in the user's window places: the table in issue 2276.
- **K-C7 -> R4: which saved result had a results file is read in its own record** (`result.meta`,
  `files`), so a result selected AFTER its file went is answered for by the doors, and one saved
  from a run that failed (its record names no results file) is not called gone. Other (a): only a
  result this window showed with its file there (the first cut). Other (b): every saved result
  whose file is not there. Undo to (a): take out the line with `lsearch -exact [ase::state_get $m
  files]` in `ase::ui::sel_file_away`; band `K2277-S` and one row of `K2277-A`.
- **K-C8 -> R1 to R3: the door still lifts the session's view for its press, and the Value column
  and the Select form now follow what the bars name** (the last run's figures while a door has
  read the last run; the named result's once it is read again; nothing filled by a press that
  reads nothing). The folder's older case (issues 2139, 2188) follows the same rule now. Other:
  only the curves' file is swapped and the Values stay the saved folder's whatever is in view.
  Undo: take out the head of `ase::ui::results_refill` (the lines with `valfill_held` and
  `valfill_lift`), the line with `valfill_soon` in `ase::ui::viewaway_note`, the line with
  `valhold_on` in `ase::ui::plot_outputs` and the three lines with `rsel_away_words` in
  `ase::ui::rsel_preview`; band `K2277-V`.

Open cards (not built):
- **K-O3 a refusal AFTER the read** (another analysis, an expression) has no short form and still
  moves the viewer: the card leaves it (issue 2210, Open 2). Unchanged.
- **K-O5 (new; R7's second half, the reader's F6): a run that ENDS WELL and draws nothing** (the
  operating point alone) takes the saved result's name off both bars while its curves stay in the
  Waveforms window with plain legends. The ruling's stop rule: built only if one call of the
  labelling that exists does it. It does not (`wviewer::plot_keep` labels for a read that follows;
  with no read `wviewer::hold_settle` gives the names back). Options: as it is; the curves that
  stay get the result's label at the run's end (a labelling made for a run that reads nothing).
- **K-O6 (new; R4's stop rule): the selection itself of a result whose file is already gone** says
  `Selected r27: it has no results file, only its log.` and both bars name it over the last run's
  curves until the first door is pressed. The selection's code is `ase::ui::rsel_commit`, a
  neighbour item's proc, so the repair stops at the doors. Options: as it is; the selection says
  the door's sentence and takes the name off at once. (How the second could be built without
  that proc: at idle after `ase::result_sel_note`, where `ase::ui::heldview_sel` already hooks the
  selection's change, ask `ase::ui::sel_away_inview`. Not done: the sentence would need other
  words there, `the last run is in view` in the place of `was read instead`, and I did not
  measure which rows of the tree select a saved folder whose results file was deleted.)
- **K-O7 (new, not ruled): after a run that fails the Value column says `Run failed (exit 1); see
  the log` under the saved result's name, and after a stopped run it is empty** (the bars name the
  result again while its curves stay; measured in the user's form, `u9a.txt` step 10, `u10a.txt`
  step 7). Options: as it is (the column is the run's); the column holds the named result's
  figures while its name stands.

Confirm cards (a choice I had to make to build; COMMON.md point 115):
- **K-C1 the words `Direct Plot: nothing plotted`** (the card says "a short form"). Other: `Nothing
  plotted` alone, as the second reader suggested.
- **K-C2 the operating point alone says it too** (the other refusal before the read at this door).
  Other: the noise result alone.
- **K-C3 where issue 2236's short form stands, it stays** and the Direct Plot's is not put up
  (nothing was read, it is still true, and it names the Command window). Other: the newer one
  takes its place.
- **K-C4 the cause of the noise result with no spectrum is ONE sentence after the lines**, once
  for the Direct Plot. Other: a tail on each signal's line.
- **K-C5 its words** (`… nothing was read from the selected result 'tot': it is noted noise and
  its file holds no noise spectrum, so the signals were looked for in what the Waveform Viewer
  showed. Pick a result that holds them in Results > Select, then make the Direct Plot again`).
- **K-C6 a link that leads to no file and a file without rights have words of their own** (`… is
  a link to a file that is not there`, `the file … cannot be read … check that file's rights, then
  press Ctrl-R again`). Other: `is no longer in` for all three (untrue of two).
- **K-C9 after a failed run the name is put back only where a saved result was named at the launch
  (or selected while the run went) with its file in reach.** Other: wherever the viewer holds a
  saved result's file.
- **K-C10 the name goes at ANY selection in Results > Select** (the bars follow the selection
  again). Other: only at a read.
- **K-C11 a second run that fails names the saved result again.** Other: the first failed run only.
- **K-C12 the name goes when the Waveforms window is closed.** Other: it stays until the next read.
- **K-C13 (new; R8, the reader's F7) the words of a press that read nothing**: `ase: the selected
  result 'r27' is gone: … ; nothing was read in its place, the Waveform Viewer shows what it
  showed`, after the door's own sentence, at the plot button and at a Direct Plot (the last run
  failed, is the operating point alone, or there is none). Other: no line (the door's sentence
  alone, true and silent about the result the bars name). Undo: take out the lines with
  `sel_away_unread_say` in `ase::ui::plot_outputs` (two) and `ase::ui::dp_finish` (two); rows
  `K2277-A` (no display), `K2277-6`, `K2277-V`.
- **K-C14 (new; R3) the Select form's sentence while a door has read the last run**: `The selected
  result 'r27' was not read (its file tb_bandgap_ase.raw is no longer in its folder): the last run
  is in view.` Other words; or the older `Using tb_bandgap_ase.raw.`. Undo: the three lines with
  `rsel_away_words` in `ase::ui::rsel_preview`; three rows of `K2277-V`.
- **K-C15 (new; R1) the plot button chooses its rows on the column as it stood** while the
  selected result is out of reach and nothing has read the last run yet: the press fills nothing
  before its read (so that a press that reads nothing leaves the column), and fills once it has
  read. Other: fill first as before, and put the column back where the press read nothing. Undo:
  the line with `valhold_on` in `ase::ui::plot_outputs` (the rows of `K2277-V` where the press
  reads nothing then turn red).
- **K-C16 (new; R6) the ENTRY of a Plot Difference lifts too**, not `ase::ui::pd_finish` alone:
  with the file gone the entry refused with `ase: Plot Difference — no simulation results yet`
  before the finish was reached. One line more than the ruling names. Undo: the line
  `catch {ase::ui::sel_file_lift $key}` of `ase::ui::plot_difference`; the entry's row of `K2277-7`.
- **K-C17 (new; R4) a door that finds the last run already in the Waveforms window** (the result
  was selected after its file went, so nothing of it was ever read) says the sentence and takes
  the name off all the same, with the words `the last run was read instead`. Other: silent there
  (the bars go on naming a result whose curves are not in view). Undo: the four lines with
  `sel_away_inview` (`ase::ui::plot_outputs`, `ase::ui::dp_finish`, `ase::ui::pd_finish`,
  `wviewer::overlay_latest`); band `K2277-S` for the four doors that are not Ctrl-R. Where the
  words are not true of the press (the viewer holds an older run's curves): issue 2277's Limit
  on a run that ends well and draws nothing (ruling V4, not built).
- **K-C18 (the last pass; rulings V1 and V2) Ctrl-click on the plot button is the sixth door, and
  while the bars name no result every refill of the column reads the last run**, also once the
  file or the folder is back. Other: the click as it was (`ase: no results; run a simulation
  first` with the file gone; the saved folder read again with the file back). Undo: the two
  `catch` lines at the top of `ase::ui::evaluate_outputs`, and put the line `if {[llength
  [ase::ui::sel_file_away $key]] != 4} { return 0 }` back as the second line of
  `ase::ui::valfill_lift`; four rows of `K2277-V`.
- **K-C19 (the last pass; ruling V3) the third place is polite**: a line the schematic window
  still holds is left standing. Other: written over it. Undo: `-polite` out of
  `ase::ui::dp_refused_field` (and out of the tip's proof); one row of `K2276-7`.

What I searched before building (COMMON.md point 76): `/usr/bin/grep -rln` under
`doc/claude/issues` for `THE RULING IS STILL THE USER'S`, `for me`, `saved result.*out of reach`,
`title follows`, `Re-run Point`; issue 2139's `## Open` (its open point 1 is built by issue 2188;
the kept question is the title after a `Re-run Point` with the saved result out of reach, N card
63); `tests/headless/owed.sh show` and `list` (read only: no entry on issues 2139, 2188, 2210,
2236, 2147 or 2162). Nothing of the kept question is built: `ase::ui::campres_rerun` is not
touched, and after a failed run a saved result that is out of reach is as before (K-C9).

## Join

(Whole, as it stands after the repair pass.)

- Files: `src/ase_window.tcl`, `src/ase.tcl`, `src/wave_viewer.tcl`, `src/startup_quiz_bank.tcl`,
  `tests/run_regression.tcl`, two new suites, three suites with turned rows, two new issue files,
  issues 2188 and 2210 (their open points marked built, the stamps' `open=` counts lowered).
- Every hunk of mine carries a comment `issue 2276` or `issue 2277` (the repair pass's say `the
  repair pass`). After a merge:
  - `/usr/bin/grep -c 'sel_file_lift \$' src/ase_window.tcl src/wave_viewer.tcl` must say 5 and 2
    (4 and 2 before the last pass): one call at the top of each door, before the door's first
    `ase::last_rawfile` and before its `reload_sel_gone` question (`ase::ui::plot_outputs`,
    `ase::ui::dp_finish`, `ase::ui::pd_finish`, `ase::ui::plot_difference`,
    `ase::ui::evaluate_outputs`; `wviewer::reload`, `wviewer::overlay_latest`);
  - `ase::ui::evaluate_outputs` (the last pass) begins, right after its session test, with that
    lift line and a `catch` that asks `ase::ui::valhold_on` under the plot button's own condition
    (`ase::ui::plot_picked_gone` answers nothing and `ase::ui::reload_sel_gone` answers); both
    stay before its `ase::run_failed`. `ase::ui::plot_outputs` calls it, so the two are nested
    there (the counters take it);
  - `ase::ui::valfill_lift` (the last pass) asks `ase::ui::viewaway_is` alone: no question of the
    disk any more;
  - `/usr/bin/grep -n 'heldview_before' src/ase_window.tcl` must show one call right before the
    `ase::result_view_reset` of `ase::ui::run_started` (with `1`) and one right before the reset of
    `ase::ui::run_finished`; `heldview_failed` sits in `ase::ui::run_finished` TWICE: in the branch
    of a stopped run (after its `ase::echo`) and in the branch of a run that failed (after
    `results_refill`);
  - `ase::ui::results_refill` begins with the two questions `valfill_held` (answer the stored
    results, fill nothing) and `valfill_lift`; whoever rewrites that proc keeps them first;
  - `ase::ui::viewaway_note` ends with `if {$on || ($was && $paint)} { catch
    {ase::ui::valfill_soon $key} }`; whoever adds a way for the mark to come off calls
    `ase::ui::viewaway_note $key 0` and gets the refill with it;
  - `ase::ui::plot_outputs` asks `ase::ui::plot_picked_gone` BEFORE `ase::ui::valhold_on` (a file
    picked by path that is gone is no saved result: its Values are the session's own run's);
  - `ase::ui::rsel_preview` asks `ase::ui::rsel_away_words` right after its `Pick a result`
    branch, before the resolver;
  - `ase::ui::dp_refused_short` begins with `catch {ase::ui::dp_refused_field $key}`;
    `ase::ui::dp_refused_field` writes with `-hold -polite -win` (the last pass), and the tip
    `direct-plot-refused-short-form` quotes that line in its proof;
  - `wviewer::overlay_latest`: an `elseif` arm with `::ase::ui::sel_away_inview` after the
    `if {!$shows}` block that says `sel_away_say`.
- Neighbours: D's procs (`ase::ui::rsel_commit`, `ase::ui::rsel_replay`, `ase::ui::rsel_dialog`,
  `ase::ui::run_line_logged`, `ase::ui::log_action`) are not changed; the selection's change is
  hooked in `ase::result_sel_note` and `ase::result_sel_forget` (`src/ase.tcl`) so that
  `ase::ui::rsel_commit` needs no line, and the Select form's new line is hooked in
  `ase::ui::rsel_preview` (not on D's list; if D's item changes that proc, my three lines sit
  between its `Pick a result` branch and its call of the resolver). H's and I's procs of
  `src/wave_viewer.tcl` are not changed (`wviewer::reload`, `wviewer::overlay_latest`,
  `wviewer::forget` get one line each, `wviewer::overlay_latest` one arm more). J's suite
  `test_sel_away_short_form_2236` is not changed.
- If D changes `ase::ui::run_started` or `ase::ui::run_finished`: my lines are anchored on their
  `catch {ase::result_view_reset $key}` lines and, for the stopped run, on the line
  `if {$_fn ne {}} { catch {::ase::echo $_fn} }` of the stopped branch.
- `ase::ui::close` forgets the session's hold and cancels its pending refill (three lines).
- Registration: two lines in each list of `tests/run_regression.tcl`, before
  `"headless/test_no_untitled_litter"]`.
- Quiz: four questions after `selected-result-not-read-short-form`: `direct-plot-refused-short-form`
  and `failed-run-title-names-saved-result-in-view` (topic `Status rows`, 4 of 6 with them),
  `direct-plot-noise-result-no-spectrum-cause` and `selected-result-file-gone-doors-read-last-run`
  (topic `ASE-L plot refusals`, 6 of 6 with them: the topic is FULL). Each proof quotes lines that
  are this item's alone; the repair pass added five quoted lines (`dp_refused_field` twice, the
  `sel_file_lift` line of `ase::ui::pd_finish`, the `lsearch` line of `ase::ui::sel_file_away`, the
  `valfill_soon` line of `ase::ui::viewaway_note`).
- Papers a neighbour may need: the look cards and tips that say `after Ctrl-R, the plot button, a
  Direct Plot, a Plot Difference and Alt-Shift-P alike` (the tip `selected-result-not-read-short-form`)
  are true for the folder and, since the repair pass, for the FILE too. Issue 2139's comment `The
  Outputs pane is not repainted here` is gone from the code: after Ctrl-R with the folder gone the
  Value column is the last run's now. A suite of a neighbour that reads the Value column, the
  Select form's line or the schematic window's status line right after a door read the last run
  in a result's place, or after a refused Direct Plot, will see the new values.

## Gaps I know of

(The first cut's list. Since then the second reader drove the item in the user's form and wrote
the look card, and the repair pass typed the card again three times; the stand-in failed run was
made truer. The repair pass's own gaps: `## Repair pass`, `Gaps of the repair pass`.)

- **Not driven in the user's form** (their start line, a copy of their settings, a real run on
  `tb_bandgap`): everything is measured on the suites' fixture session (`ase_rows_lib.tcl`), on
  1920x1080 and 1366x768 under openbox. Where the short form is in the user's window places I
  take from the second batch's rehearsal of the same two widgets (K-O4). No look card is typed.
- `Re-run Point`, a campaign under way, Load State and a state saved by older code are not
  driven; the change touches none of their procs, and `ase::result_sel_note` /
  `ase::result_sel_forget` only drop a name kept after a failed run. Where one of them ends in
  `ase::ui::run_finished` with a run that failed, or presses one of the four doors with the
  selected result's file out of reach, it gets this item's rules as any run and any press do
  (for the file, exactly what it already gets with the folder gone). I did not follow their
  roads to the end to see which of them do.
- The real failed run is stood in for by `ase::ui::run_started` with a made-up run id and
  `ase::ui::run_finished` with exit code 1 (the earlier reader's method); no simulator ran. In
  the fixture `ase::run_failed` answers nothing (no log), so the plot button after the failed run
  says `ase: no results; run a simulation first` where a real one says the failure's sentence.
- The Waveforms row with the pointer ON a plot at 683 pixels (the readout wins the row) is issue
  2236's Limit, not measured again for the new words.
- A Windows build is not tried (`file attributes -permissions`, links): the question uses
  `file type`, `file exists`, `file readable`.
- No older file is read differently: nothing stored or typed is parsed anew (no state, no log
  line added or reworded); not replayed.

## Findings

### F1 LOW, older, on the item's road: the plot button after a failed run in the fixture
See the third gap: not a product fault, a fixture limit; named so that a reader does not take
`ase: no results; run a simulation first` after a failed run for the product's words.

### F2 LOW, older, beside the item: `/tmp/xschem_emergencysave_*`
20812 such folders before my first start (20:22:58), 20873 at 21:43:12. The 61 new ones came in
three bursts: 55 at 20:30 (cells `tb` and `blk`), 1 at 20:40 (`tb_bandgap`), 5 at 21:36:22 to
21:36:24 (`blk` four times, `tb` once). The binary makes one when a signal ends it
(`sig_handler`, `undo_park_emergency`), in `/tmp` whatever `TMPDIR` says. No run of mine was
ended by a signal or timed out (every one has exit code 0 or 1 and its `RESULT:` line; no
`FATAL: signal` in `K/logs`). My probes and the two new suites use the cell `tbrw`; several of
the tree's suites I ran use cells `blk` and `tb`, and the suite whose text makes such folders
by design (`test_undo_kept_across_a_look_2008`) is not among the 112. The third burst fell while my
batch ran `test_form_stays_above_2272` on the display arm; that suite ends no xschem by its
text, and I could not attribute the burst further (other sessions run suites on this machine).
I removed none.

### F3 MEDIUM (the repair pass): with R5 built, on a 1366x768 screen none of the three places is in view right after the refused Direct Plot
Measured in the user's form (`/home/analog/gbs15/R14/K/reh/logs/u9a.txt`, the lines `STEP 12`):
the line over the ASE-L status bar is 99% under the schematic window, the Waveforms row 100%, and
the schematic window's own status line, which holds the words, is at the screen's rows 1069 to
1090: the window is 1040 high in the user's window places, taller than that screen. At 1920x1080
(`u9b.txt`) the two older places show the words to the left of the schematic window and the third
is cut by the screen's lower edge. The table is in issue 2276. Nothing is untrue; the ruling
asked to say what is true.

## About my own runs

- No `kill`, `pkill` or `killall`. No run of mine timed out or was ended from outside.
- Every xschem of mine was started by `K/rs.sh` or `K/run.sh` (the spellings above): never on the
  user's screen, always behind the guard, niced, with `TMPDIR=/home/analog/t14/k`; the batches
  ran their suites one after another, and I started no second tree beside one.
- The guard made me wait five times, 60 s each, for load (`K/logs/waits`); no HOLD stood.
- Two repairs of my own first cut, both found by my own probes and by no suite of the tree: (1) the record of the failed run was dropped at once, because I had hooked the drop
  into `ase::ui::result_view_changed`, which the launch's own reset calls (the hook now sits in
  `ase::result_sel_note` and `ase::result_sel_forget`, and drops only a name that stands);
  (2) the name stayed on the bars after a selection of the last run and after the Waveforms
  window was closed (`out/after_t3.txt`, `out/after_t4.txt`): `ase::ui::heldview_sel` and the
  line in `wviewer::forget`; rows of `K2277-F` hold both.
- Two rows of my own suite were wrong at first and were corrected, not the product: `K2276-A`
  asked for the totals result "selected as dc" (that selection is refused), `K2276-2` read the
  file in view after the last selection instead of before it.
- One of my quiz options was longer than the bank allows (row A9 of `test_startup_quiz`, red in
  my first `--nogui` batch); shortened.
- My first `--nogui` batch ran before my last source edit (the line in `wviewer::forget`), so I
  ran the whole list again with no display after it; the display and `--logdir` batches ran
  after that edit.
- Once I waited with a bare `sleep 20` in the foreground; after that every wait was a bounded
  loop (one of them was moved to the background by the harness after 180 s and ended by itself).
- `/home/analog/g14wb`: `git status --short` prints nothing at the end. Three probes
  (`before_p1`, `before_p23`, `before_t5`) were started from it so that its own Tcl and test
  libraries were the ones read, and its harness made and took away its own entry under
  `tests/headless/.scratch` there (a folder git ignores; it is empty, its time is 21:20:00).
  Nothing else in that copy is newer than my start. I did not remove that folder: I cannot say
  that I made it.
- `/tmp/Xschem.log*`: the newest times are those I read before my first start (`13 08:49:50`,
  `13 13:31:45 .2`, `13 19:49:04 .3`): none of my starts wrote one.
- Autosave files (`*~.sch`, `*~.sym`) in my copy: 0 before, 0 at the end. `/home/analog/t14/k`
  is empty at the end (the harness removed what it made; I deleted nothing there).
- The probes' scratch `K/sc/` (5 MB) is left as it is: nothing of it was deleted. Inside the
  probes and the two new suites every rename and delete goes through one helper that refuses a
  path outside the run's own scratch folder (`k_in`, `sf_in`, `ds_in`).
- Nothing committed, nothing stashed; `NUMBERING.md` not edited (issues 2276 and 2277 are to be
  recorded there by the driver).

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify14_K1.md`: 3 HIGH, 4 MEDIUM, 4 LOW)
and the driver's rulings R1 to R8 (`/home/analog/gbs15/R14/rulings14_K1.md`). Started 00:38:21 on
14 December; a whole regression of another tree held the machine from 00:32 (the guard slept; I
wrote meanwhile). Nothing committed.

### What each ruling became

- **R1 built** (the reader's F1 and the folder's older twin). The mark coming off puts the named
  result's figures back in the Value column (`ase::ui::viewaway_note` asks
  `ase::ui::valfill_soon`); a press of the plot button that reads nothing fills nothing
  (`ase::ui::valhold_on` for the press, `ase::ui::valfill_held` asked by
  `ase::ui::results_refill`). For the result's FILE and for its FOLDER.
- **R2 built** (F4). Every door that reads the last run fills the column from the last run: the
  mark going on asks the same refill, and the refill reads the last run while the mark is on
  (`ase::ui::valfill_lift`). Issue 2139's comment `The Outputs pane is not repainted here` is
  replaced by the rule.
- **R3 built** (F5). `ase::ui::rsel_away_words`, asked by `ase::ui::rsel_preview`: one sentence in
  the Select form's line while the mark is on, for the three kinds of a file out of reach and the
  folder's two.
- **R4 built at the doors; the stop rule held at the selection** (F2). `ase::ui::sel_file_away`
  reads the saved folder's own record (`result.meta`, `files`). The selection's own sentence and
  the bars right after the selection are not changed: that code is `ase::ui::rsel_commit`, the
  neighbour item D's proc (card K-O6). One thing the road needed beyond the question: a door that
  finds the last run already in view reads nothing, so `ase::ui::sel_away_inview` says the
  sentence and sets the mark there (card K-C17).
- **R5 built** (F3). `ase::ui::dp_refused_field`: the short form also in the status line of the
  schematic window that holds the design, held as the editor holds a line to be read. The table
  measured in the user's window places at both screen sizes is in issue 2276.
- **R6 built** (K-O1). One line at the top of `ase::ui::pd_finish`, AND one before the first
  `ase::last_rawfile` of `ase::ui::plot_difference`: the mode's entry refused before the finish was
  reached (card K-C16).
- **R7: the stopped run built; the run that ends well and draws nothing NOT built** (the stop
  rule: not one call of the labelling that exists). Card K-O5, a Limit in issue 2277.
- **R8**: F7 built (`ase::ui::sel_away_unread_say`, at the plot button and at a Direct Plot: the
  last run failed, is the operating point alone, or there is none); F8 built (the stand-in failed run now leaves no results file and
  writes the log's footer, so `ase::run_failed` answers as after a real one; K-C10's `Last run`
  row reads what the reader measured); F9 run (below); F10 papers corrected (below).

### Procs changed or added in the repair pass (full names)

No C function is changed. No proc's argument list is changed.

`src/ase_window.tcl`:
- `ase::ui::results_refill` (changed, its head): answers the stored results and fills nothing
  while `ase::ui::valfill_held`; lifts the view for itself while the mark is on
  (`ase::ui::valfill_lift`)
- `ase::ui::sel_file_away` (changed): asks the saved folder's record (`ase::saved_meta`, `files`);
  the window's own record of a view shown with its file there still counts
- `ase::ui::valhold_on`, `ase::ui::valhold_off`, `ase::ui::valfill_held`, `ase::ui::valfill_lift`,
  `ase::ui::valfill_soon`, `ase::ui::valfill_now`, `ase::ui::sel_away_inview`,
  `ase::ui::sel_away_unread_say` (new, after `ase::ui::sel_file_unlift`), and the namespace array
  `ase::ui::valhold`
- `ase::ui::viewaway_note` (changed, one line at its end): `ase::ui::valfill_soon` where the mark
  goes on, and where it comes off with a repaint
- `ase::ui::plot_outputs` (changed): `ase::ui::plot_picked_gone` asked before the Values;
  `ase::ui::valhold_on`; the line of a press that read nothing, at its early return and after the
  plot; `ase::ui::sel_away_inview`
- `ase::ui::dp_finish` (changed, three lines): that line at the operating point's `return 0` and in
  the branch with no results file; `ase::ui::sel_away_inview` after a load that read nothing
- `ase::ui::dp_refused_short` (changed, its first line), `ase::ui::dp_refused_field` (new)
- `ase::ui::pd_finish` (changed): the lift at its top; `ase::ui::sel_away_inview`
- `ase::ui::plot_difference` (changed, one line): the lift before its first `ase::last_rawfile`
- `ase::ui::run_finished` (changed, one line): `ase::ui::heldview_failed` in the stopped branch
- `ase::ui::rsel_preview` (changed, three lines), `ase::ui::rsel_away_words` (new)
- `ase::ui::close` (changed, three lines): the hold and the pending refill go with the session
- comments: issue 2139's `The Outputs pane is not repainted here` replaced by the rule; the
  header of `ase::ui::sel_file_away` rewritten

`src/wave_viewer.tcl`: `wviewer::overlay_latest` (changed, one `elseif` arm:
`::ase::ui::sel_away_inview`).

`src/startup_quiz_bank.tcl`: three of my four questions (`direct-plot-refused-short-form`,
`selected-result-file-gone-doors-read-last-run`, `failed-run-title-names-saved-result-in-view`).

Tests: the two new suites only (rows added and turned; no other suite of the tree is changed in
the repair pass). Papers: issues 2276 and 2277 rewritten where the rulings changed them, a note in
issues 2139 and 2188 (the Value column), this receipt, the look card
`/home/analog/gbs15/R14/K/K_look.md`.

### The rows, red first

Every new or turned row was run first on the copy AS IT STOOD before the pass: the same binary and
the same test files with a shadow share folder (`/home/analog/gbs15/R14/K/asis`: the four Tcl files
I change, copied at 00:38:47 before the first edit, and links to every other file of `src`),
through `K/rs.sh <arm> <suite> asis` (`XSCHEM_SHAREDIR`). Logs `K/logs/*.asis.*.log`.

| suite | arm | as it stood | after the pass |
|---|---|---|---|
| `test_sel_file_away_2277` | display | 30 of 110 red | 110 pass |
| `test_sel_file_away_2277` | no display | 2 of 10 red | 10 pass |
| `test_dp_refused_short_2276` | display | 1 of 26 red | 26 pass |
| `test_dp_refused_short_2276` | no display | 0 of 4 red (no new row there) | 4 pass |

The 30: `K2277-A` the record names the file (1); `K2277-7` a Plot Difference, three kinds, and its
entry (4); `K2277-6` the line of the plot button and of a Direct Plot where nothing was read (2);
`K2277-S` the result
selected after its file went, five doors (5); `K2277-V` 17: for the FILE and for the FOLDER each
the plot button with the two cures (1), the four other doors (4), the failed last run (1), the
operating point alone (1), and the Select form's line for the three kinds (3); `K2277-F` the
stopped run (1). Without a display: `K2277-A` twice (the plot button's line, the record). The 1:
`K2276-7`, the third place. (The figures are the last run's, 03:43, after one row of `K2277-6`
and one of `K2277-V` were widened for a Direct Plot that reads nothing; the first run at 01:32 had
29 red of 110, the Direct Plot's row of `K2277-6` not yet among them.)

Green on both sides, and meant to be: the controls (a record that names no results file, in
`K2277-A` and `K2277-S`; the Select form's line with no mark), the fixture row of `K2277-V`, and
the rows of `K2277-F` that the reader's F8 asked to correct (the stand-in failed run now leaves no
results file and a log that says `exit 1`; `Last run` picked after it selects nothing): those
measure the same product on both sides, on a truer fixture.

No row of the three suites turned in the first pass (`test_reload_selected_gone_2139`,
`test_dp_noted_noise_agrees_2210`, `test_ase_join_run_bars_forms_2188`) had to be turned again.

### What I ran in the repair pass

Each start behind the guard, niced, one process tree at a time, `TMPDIR=/home/analog/t14/k`,
through `K/rs.sh` (one suite on one arm by `tests/headless/run_suites.sh`), `K/banner.sh`,
`K/run.sh` or `K/reh/start.sh`. The verdict lines are in `K/logs/rp_*.txt`, the suites' logs in
`K/logs/<suite>.<arm>.<asis|after>.<screen>.log`.

| what | arm | verdict |
|---|---|---|
| the two new suites, as the tree stood (red first) | display, no display | the table above |
| the two new suites, after | display 1920x1080 | 110 and 26 pass |
| the two new suites, after | display 1366x768 | 110 and 26 pass |
| the two new suites, after | `--logdir` | 110 and 26 pass |
| the two new suites, after | no display | 10 and 4 pass (one `skip:` line each: the display bands) |
| the three suites turned in the first pass | display, `--logdir`, no display | 41, 25, 29 pass on the first two; 14, 3 pass and one self-skip without a display |
| the family, my 112 of the first pass, once | display | 112 of 112 pass (`K/logs/rp_after_gui_FAM.txt`) |
| the 29 nearest of them | no display | 28 pass, one self-skip (`test_ase_join_run_bars_forms_2188`: no X) |
| the reader's F9: the registered suites that call `ase::ui::close` and nobody ran | display | 53 of 53 pass (`K/logs/rp_after_gui_F9.txt`) |
| the fences `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_no_untitled_litter` | no display (`test_startup_quiz`, `test_ase_saved_results_1705` and `test_no_untitled_litter` also in the family's display run) | 6 of 6 pass (102, 123, 748, 85, 10, 28 checks) |
| the regression's own start line for the two registered suites (`K/banner.sh`) | `--nogui --pipe -q --nolog --script`; a display with `--pipe -q --logdir` | four starts: exit 0, one whole line `OVERALL: ok (N checks)` (4, 26, 10, 110), `RESULT:` after it, no death marker; after `RESULT:` only the binary's own `free_rawfile(): clearing data` lines (`K/banner/`) |
| `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14k` | | `hcases: 533 entries … dups=0`, `dcases: 513 entries … dups=0`, `quiz: complete=1 questions=551`, `stray entries outside the lists: 0` |
| `tclsh tests/headless/issue_stamp.tcl` | | `ISSUE-STAMP: ok (0 problems)` |

All 228 runs of this pass on the repaired copy exit 0; none says `TIMEOUT`, `FATAL: signal` or
`WATCHDOG`. `skip:` lines (rows that did not run): 9 of the 112 and 9 of the 53 print some on the
display arm, their own rows that need `--logdir` or `--nogui` (`N2162-R1`, for one); the two new
suites print one each without a display (the display bands) and none with one.

F9's list: `/home/analog/gbs15/R14/Kv/not_by_builder_registered.txt` holds 56 names; less the three
the reader ran (`test_ase_view`, `test_ase_final`, `test_ase_launch`) that is 53, the reader's 47
among them. All 53 are registered for the display arm (45 of them for both); each ran once there.

In the user's form (their start line, a copy of their settings, a private display under openbox;
the second reader's harness with my folder): the look card typed as written at 1366x768,
1920x1080 and 2560x1440 (`K/reh/logs/u9a.txt`, `u9b.txt`, `u9c.txt`: 193 lines each, no probe
error), and beside the card at 1366x768 (`u10a.txt`, 250 lines, no probe error): the result
selected after its file went (the plot button, then Ctrl-R), a run that Simulation > `Stop` ended,
the plot button and a Direct Plot where the last run is the operating point alone. What they
showed is in the look card, in issue 2276's table and in issue 2277's Limits.

The cost of what the pass put on roads that are walked often (`K/t6.tcl`, `K/out/after_t6.txt`):
with a saved result selected, its file there and no mark, the two questions at the head of
`ase::ui::results_refill` take 0.3 and 0.5 microseconds per call (the whole refill of the fixture's
one row 620), `ase::ui::rsel_away_words` 0.6, `ase::ui::reload_sel_gone` 75 (asked once at a
door's press; 58 in the first pass on another load). While the mark is on: `ase::ui::valfill_lift`
60, `ase::ui::rsel_away_words` 73, the whole refill 1909 (it reads the last run). The machine was
loaded: take the size, not the digits.

### What changed that nobody asked for (the repair pass)

1. **The folder's older case follows the new rule too** (ruled, R1 and R2; wider than this item's
   file). With the saved result's FOLDER gone, after Ctrl-R, a Direct Plot, a Plot Difference or
   Alt-Shift-P the Value column now says the last run's figures (it kept the saved result's, issue
   2139's stated Limit); after the folder is back and a door reads the result, its own again (it
   kept the last run's after a plot-button press). Issues 2139 and 2188 carry a note.
2. **The plot button fills nothing before its read** while the selected saved result is out of
   reach and no door has read the last run yet (card K-C15): its rows are chosen on the column as
   it stood. It filled first (first cut and, for the folder, since issue 2188).
3. **One more fill of the column at idle** each time the mark goes on (every press of a door that
   reads the last run in the result's place, the repeats included) and when it comes off.
4. **While the mark is on a refill of the column reads the last run.** (As I first wrote it this
   point named Ctrl-click on the plot button and "every refill, whoever asks", not driven. Driven
   by the closing reader it was untrue twice: with the file gone the click refused with `ase: no
   results; run a simulation first`, and with the file back it read the saved folder under bars
   that named no result. The last pass repaired both, rulings V1 and V2, with rows: `## Last
   pass`. A tab that comes to the front and the other refills that are no door's stay not driven.)
5. **A door that finds the last run already in view** (the plot button, a Direct Plot, a Plot
   Difference, Alt-Shift-P; the selected result out of reach, no mark yet) says the sentence and
   sets the mark (card K-C17). Built for R4's road; by the code it holds for the folder's case too
   (not driven there).
6. **One more line at the plot button and at a Direct Plot** where nothing was read (card K-C13),
   for the file and for the folder; the plot button says it without a display too.
7. **The Select form's line** changes while the mark is on, for the folder's case too.
8. **The schematic window's status line** takes a held line at a refused Direct Plot: what stood
   there (a held line of another matter included) is replaced for its reading time.
9. **The entry of a Plot Difference** no longer refuses with `no simulation results yet` while the
   selected result's file is gone and a last run exists (card K-C16).

### Gaps of the repair pass

- R4 at the selection itself, and R7's second half: not built (cards K-O6, K-O5).
- The folder's case of items 4 and 5 above, `Re-run Point`, a campaign and Load State: not driven.
- Row `K2276-7` reads the status label of the window the editor starts on, with
  `ase::ui::annot_design_win` stood in for (the fixture's design is in no library, so no window
  "holds" it); the real question is driven in the user's form (the rehearsals below), where the
  schematic window's line held the words.
- The hold of that line against the pointer's own readout (issue 0248's rule) is not driven by a
  row: the row writes the next line by script. In the rehearsal a click on the sheet gave the
  line back to the readout.
- The stand-in for a run's end is still a stand-in (`ase::ui::run_started` with a made-up id and
  `ase::ui::run_finished`); since the repair pass it leaves no results file and writes the log's
  footer, so `ase::run_failed` answers as after a real run. A real failed run was driven in the
  user's form (the look card's step 10, rehearsals `u9a` to `u9c`).
- A Windows build is not tried.

### About my own runs in the repair pass

- Clock (`date`): started 00:38:21, the last run ended 03:46:32, this section written at 03:47:33. The
  guard held my starts 7082 s of that in twelve waits (`K/logs/waits`): 2040 s and 3721 s for two
  whole regressions of another tree (00:57 to 01:31, 01:41 to 02:43), the rest for load, which
  stood near 14 while the family ran (02:48 to 03:32). I wrote while the first hold stood and
  mostly waited through the second.
- No `kill`, `pkill` or `killall`. No run of mine timed out or was ended from outside (no
  `TIMEOUT`, no `FATAL: signal` in the logs of this pass).
- Every start by `K/rs.sh`, `K/banner.sh`, `K/run.sh` or `K/reh/start.sh`: a private display,
  behind the guard, niced, `TMPDIR=/home/analog/t14/k`. The starts were queued in five chains
  (`K/chainA.sh` to `K/chainE.sh`), detached with `setsid nohup`, each start after the one before;
  chains C, D and E waited for the chain before them by a file. Chain C's wait for chain B is a
  loop with no bound of its own (my slip; it ended when chain B wrote its file); the waits of D
  and E are bounded. No process of mine is left.
- After the first runs I changed three things, and everything named in the table above ran
  after them except where said: a wrong issue number in a comment (0248, not 1970); a Direct Plot
  that finds no results file says the line too (`ase::ui::dp_finish`, 01:51:45, with one row of
  `K2277-6` and one of `K2277-V` widened: red first again at 03:43); the last sentence of one tip
  (02:02). The family, the fences, the start lines, the two new suites on every arm and the three
  turned suites ran after 02:48; the rehearsals `u9a` and `u9b` ran at 01:37 to 01:41, before the
  second of these (their road has no Direct Plot without a results file), `u10a` and `u9c` after.
- While writing the papers I damaged this receipt once: two insertions of mine were anchored on
  a heading's words where the text also mentions that heading, so a block was doubled and a
  finding landed in the first paragraph. Found by reading the list of headings, repaired, and the
  doubled block compared equal to its original before it was dropped.
- The rehearsals copy the workarea `sky130A` of my copy (18 MB) and the second batch's kept copy
  of the user's settings into a throwaway home in my own folder (`K/reh/home.<name>`), as the
  second reader's harness does. I removed the four homes afterwards, each by its whole literal
  path, and the four `Xschem.log*` files the rehearsals wrote into `/home/analog/t14/k`, each by
  its whole literal path; that folder is empty. Inside the probes the one file that is moved away
  and back goes through a helper that refuses any path outside the run's own home (`kin`).
- Left in my folder `/home/analog/gbs15/R14/K/` (18 MB): `asis/` (the shadow share folder of the
  red-first runs: four copies and links), `reh/` (the probes, their logs and 18 pictures),
  `banner/`, `logs/`, `out/`, `sc/`, the scripts. Nothing of it was deleted.
- `/home/analog/g14k`: `git status --short` 16 lines (the first pass's 15 and issue 2139), HEAD
  `fb0fa086e`, no stash, 0 autosave files, `tests/headless/.scratch` empty. `/home/analog/g14wb`:
  status clean; nothing of this pass ran from it.
- `/tmp/Xschem.log*`: the newest is still `13 19:49:04 .3`: none of my starts wrote one.
  `/tmp/xschem_emergencysave_*`: 1767 now (20873 at the end of my first pass): somebody else
  swept them; I removed none.
- Nothing committed, nothing stashed; `NUMBERING.md` not edited; `ase::ui::campres_rerun` and the
  neighbours' procs not touched.

## Last pass

After the closing reading (`/home/analog/gbs15/driver/verify14_K2.md`: none HIGH) and the driver's
rulings V1 to V6 (`/home/analog/gbs15/R14/rulings14_K3.md`). Started 05:07:35 on 14 December.
Three hunks in `src/ase_window.tcl`, one quoted line in `src/startup_quiz_bank.tcl`, five rows.
Nothing committed.

- **V1 built as ruled.** `ase::ui::valfill_lift` asks the mark alone (its question of the disk is
  gone): while the mark stands every refill through `ase::ui::results_refill` reads the last run,
  also once the file or the folder is back. The mark still goes only with a read of the
  selection. The rows of `K2277-V` are kept; two new ones (file, folder).
- **V2 built as ruled.** Two `catch` lines at the top of `ase::ui::evaluate_outputs`: the doors'
  lift, and the plot button's hold under the plot button's own condition. With the file gone the
  click no longer says `ase: no results; run a simulation first` while a last run stands: once a
  door has read the last run it evaluates the last run; before any door it fills nothing. Two
  new rows (file, folder), the click made on the strip's button as the user's press reaches it.
- **The stop rule held**: nothing but those two places. `ase::ui::set_rundir`, the plot button's
  refill for a file picked by path, a tab that comes to the front: not touched, not driven; named
  as a Limit in issue 2277 (by the code they fill through `ase::ui::results_refill` too).
- **One thing the ruled build leaves**: before any door the click says NOTHING (it fills nothing
  and returns): no line tells that the result is out of reach, where the plot button says one.
  A line there needs the click told apart from the plot button's own call of the same proc: more
  than the lift and the hold, so not built. A Limit in issue 2277.
- **V3 built as ruled.** `ase::ui::dp_refused_field` writes with `-hold -polite -win`; issue 2276
  says so and has a confirm point for the third place (`open=5`); one row in `K2276-7`; the tip's
  proof quotes the new line.
- **V4 not built, as ruled**: the words `was read instead` at a press that read nothing are in
  issue 2277's Limit on a run that ends well and draws nothing, as the closing reader measured.
- **V5 papers**: the `## Cards` table; the two untrue sentences (issue 2277's Limit on Ctrl-click,
  "What changed (the repair pass)" 4); the Limit of K-O6 says what was measured; K-C13 to K-C17
  have their undo; K-C18 and K-C19 are the last pass's two.

**Rows red first**, on the copy as it stood before this pass (shadow share folder
`/home/analog/gbs15/R14/K/asis2`: `src/ase_window.tcl` and `src/startup_quiz_bank.tcl` copied at
05:10 before the first edit, links to every other file; `K/rs.sh <arm> <suite> asis2`), display
arm: `test_sel_file_away_2277` 4 red of 114, the four new rows, each for the closing reader's
measured reason (the saved figure 499.9m under bars that name no result after the file or the
folder is back and the click; `ase: no results; run a simulation first` at the click with the
file gone; with the folder gone and no door pressed, the last run's 999.8m under the name);
`test_dp_refused_short_2276` 1 red of 27 (the held line replaced). After: 114 and 27.

**In the user's form** (`K/reh/U11.tcl`, log `K/reh/logs/u11a.txt`, 1366x768, no probe error): the
file gone and Ctrl-R, then Ctrl-click: nothing said, the last run's figures; the file back,
Ctrl-click: the bars name no result, the last run's curves, the column the last run's (VBG 1.18,
TEMPERAT 85; before this pass `r27`'s); Ctrl-R: `r27` named, its figures; `r27` selected after
its file went, Ctrl-click: nothing said, the column stays empty, the bars name `r27`; the
refused Direct Plot over the operating point alone: the three places hold the words, the polite
third among them.

**The runs after the pass** (each behind the guard, niced, `TMPDIR=/home/analog/t14/k`, one after
another; `K/logs/rp_*_F.txt`, `rp_*_G*.txt`):

| what | arm | verdict |
|---|---|---|
| the two new suites | display 1920x1080; no display | 114 and 27 pass; 10 and 4 pass |
| the two new suites | `--logdir`; display 1366x768 | 114 and 27 pass; 114 and 27 pass |
| the three turned suites | display, `--logdir`, no display | 41, 25, 29 pass on `--logdir` and (in the family's run) on the display; 14, 3 pass and one self-skip (no X) without a display |
| the family, the 112, once | display | 112 of 112 pass (`K/logs/rp_after_gui_GFAM.txt`; `test_startup_quiz` 833, `test_ase_plot_outputs` 295, the one suite of the tree that presses the evaluate-only door) |
| the regression's own start line for the two new suites | as `hcases` and as `dcases` | four starts: exit 0, one whole line `OVERALL: ok (N checks)` (4, 27, 10, 114), no death marker (`K/banner/`) |
| `check_lists.tcl`; `issue_stamp.tcl` | | `terminators: 2 (want 2)`, `hcases: 533 … dups=0`, `dcases: 513 … dups=0`, `quiz: complete=1 questions=551`, `stray entries outside the lists: 0`; `ISSUE-STAMP: ok (0 problems)` |

All 126 runs of this pass on the repaired copy exit 0; none says `TIMEOUT`, `FATAL: signal` or
`WATCHDOG`. No source or suite changed after 05:12:21, before the first of them.

About my own runs in this pass: clock 05:07:35 to 06:51:32 (`date`); the guard held my starts 4680 s
for a whole regression of another tree (05:13:48 to 06:31), during which I wrote the papers and
then waited. Two chains (`K/chainF.sh`, `K/chainG.sh`), detached, one start after another, chain
G's wait for chain F bounded; no `kill`; every start a private display behind the guard, niced.
The rehearsal's home `K/reh/home.u11a` and its `Xschem.log` in `/home/analog/t14/k` removed by
their whole literal paths (that folder is empty); no process left. `/home/analog/g14k`: `git
status --short` 16 lines (as before this pass: every file it changed was changed already), HEAD
`fb0fa086e`, no stash, 0 autosave files; `/home/analog/g14wb` clean; `/tmp/Xschem.log*` newest
still `13 19:49:04`. New in my folder: `K/asis2/` (the shadow share folder of this pass's
red-first runs), `K/reh/U11.tcl` and its log.

## What the driver must decide

(After the repair pass. The first cut's list is answered by the rulings R1 to R8. The last pass,
rulings V1 to V5, changed points 3 and 5 only in this: the third place is polite now, and two
more choices stand to confirm, K-C18 (the sixth door; the refill while the mark stands) and K-C19
(polite). One thing the last pass leaves for a ruling: Ctrl-click on the plot button before any
door says nothing where the plot button says that the selected result was not read.)

1. **K-O6 (R4's stop rule held):** the selection itself of a result whose file is already gone is
   as it was (`ase::ui::rsel_commit` is item D's proc); the doors answer from the first press.
2. **K-O5 (R7's second half, not built):** a run that ends well and draws nothing leaves the saved
   result's curves unlabelled under bars that name no result. A card.
3. **R5 on the small screen (finding F3 below):** the third place is built and holds the words,
   and at 1366x768 in the user's window places none of the three is in view right after the
   refused Direct Plot (the schematic window is taller than that screen).
4. **K-O7 (not ruled):** after a run that fails the Value column says `Run failed (exit 1); see
   the log` under the saved result's name; after a stopped run it is empty under that name.
5. **K-C15, K-C16, K-C17:** three choices the rulings' roads needed (the plot button fills nothing
   before its read; the entry of a Plot Difference lifts too; a door that finds the last run
   already in view says the sentence).
6. **At the join:** `NUMBERING.md` is to record 2276 and 2277; the quiz topic `ASE-L plot refusals`
   is full; issues 2139 and 2188 carry a note of the changed rule (issue 2139 is one more changed
   file than the first cut had); the cards to put before the user are K-O3, K-O5, K-O6, K-O7 (open)
   and K-C1 to K-C6, K-C9 to K-C17 plus the five the rulings decided (confirm).
