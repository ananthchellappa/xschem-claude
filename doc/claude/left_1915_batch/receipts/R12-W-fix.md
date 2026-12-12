# R12-W: ASE-L's plot doors and their short forms (issues 2210, 2211, 2236)

Builder's receipt, twelfth round, second batch, item W. Started 01:10:54 on 12 December 2026
(`date`), time limit 120 minutes; ended 02:21:01 (`date`), 60 s of it waiting at the guard. The
repair pass (the section `## Repair pass`): 06:25:35 to 07:00:15 the same day (`date`); the
last pass (`## Last pass` and `## Cards` at the end): 11:39:50 to 11:59:27 (`date`). Copy
`/home/analog/g13w` (a linked worktree at the round's base
`da2c31c76`); probes, logs, the rehearsal and its pictures in `/home/analog/gbs15/R13/W/`. Nothing
committed. All three issue numbers are used. One pass.

**Procs changed or added (full names), all in `src/ase_window.tcl`. No C function is changed;
`src/wave_viewer.tcl` and `src/ase.tcl` are untouched** (true of the first two passes; the
last pass changed one line of `wviewer::open` in `src/wave_viewer.tcl` and three more procs of
`src/ase_window.tcl`: see `## Last pass`).

- `ase::ui::dp_finish` (changed, three places): the note of a result is followed where it is
  `noise` and `ase::ui::noted_noise_held` says so (issue 2210, 1); the question
  `ase::ui::dp_noise_unread` is asked before the read, its lines said, `ase::ui::dp_opened_close`,
  `return 0` (issue 2210, 2); the call `ase::ui::plot_why $key` at its end is not made while
  the short form up is issue 2236's (`ase::ui::viewaway_short_is`)
- `ase::ui::dp_noise_unread` (new, right after `ase::ui::dp_finish`): the refusal's lines before
  the read, or {}
- `ase::ui::set_status` (changed, one line at its head): `if {$what eq {running}} { catch
  {ase::ui::plot_why $key} }` (issue 2211)
- `ase::ui::viewaway_note` (changed, two lines): `ase::ui::viewaway_short $key 1` where the mark
  is set, `… 0` where it is taken off
- `ase::ui::viewaway_is` (changed): where the mark stands for another selection than the
  one now, `ase::ui::viewaway_short $key 0` before it answers 0
- `ase::ui::viewaway_read` (changed, one line): asks `ase::ui::viewaway_is` first
- `ase::ui::viewaway_short_words`, `ase::ui::viewaway_short_is`, `ase::ui::viewaway_short`,
  `ase::ui::viewaway_short_row` (new, before `ase::ui::viewaway_is`)
- `ase::ui::rsel_commit` (changed, one line, NOT in my list of owned procs: see `## Join`):
  `catch {ase::ui::viewaway_is $key}` after its `ase::ui::result_view_changed` line

No proc's argument list is changed. No new call names a file of a run directory
(`ase::ui::dp_noise_unread` takes the file from `ase::ui::dp_finish`, which already called
`ase::last_rawfile`): row SVR-D1 of `test_ase_saved_results_1705` is green.

## What is built

### Issue 2210 (card P, `build`: the first two things)

**Today, measured first on the unrepaired Tcl** (this copy's binary, `git show
HEAD:src/ase_window.tcl` put in place for the run and taken out again; fixture
`tests/headless/data/dcnoise_stock_ngspice_2147.raw`, a DC sweep and the noise spectra in one
file as stock ngspice writes them):

- thing one, as the card says: with a saved result noted `noise` selected whose file holds the
  sweep too, and the session showing the sweep, `ase::ui::dp_finish $key {v(out) in}` answered
  1 and said nothing (the net drawn from the sweep), while Ctrl-R said `wviewer: reloaded nzs
  (noise)` and the plot button read noise. The same with the LAST RUN noted `noise` (not in the
  card; same rule, same answer).
- thing two, as the card says, and wider than it says: with a saved sweep in view and the last
  run read as noise the Direct Plot of two nets changed the data in view and said two more
  lines before its two refusals. AND right after Results > `Select…` of a noise result, where
  the data in view is ALREADY that result, the read still took the curve of the trace the
  strips kept from the result before (`Direct Plot: the result read is of another analysis, so
  1 trace kept on an earlier run shows it again.`, `ase: no curve for 'o' (v(out)): …`). So
  the refusal before the read is not limited to "another result in view" (card C3 below).

**Built.** (1) one condition in `ase::ui::dp_finish`: a result noted `noise` is read as noted
where `ase::ui::noted_noise_held` says its file holds a spectrum, the question the plot button
and Ctrl-R ask. (2) `ase::ui::dp_noise_unread`, asked before `wviewer::plot_keep` and
`wviewer::attach_raw`: where the result is read as noise, its file holds a spectrum, the viewer
shows data, no digital database would be attached, and EVERY signal (after the queue's own
dedupe) is one plain name that the viewer's validator refuses against the file's noise vectors
(`wviewer::validate_rpn` with `ase::noise_plot_vars`), that `ase::ui::dp_noise_words` tells `is
not in a noise result`, and that no other database of the viewer answers, the lines are said
and nothing is read. Any other case returns {} and the plot goes on as before, line for line.
The sentence the user kept in issue 2067 is said through `ase::ui::plot_unknown_words`, not
respelled anywhere.

**The third thing** (a click on a net's label) is not built and not driven: read in the code,
card O2 below.

### Issue 2211 (card P, `both-at-start`)

Today, measured: after `ase::ui::set_status $key running` the line over the ASE-L status bar
was gone and the Waveforms window's row still said `Nothing plotted: tick a spectrum row; see
the Command window`, also after the run failed. Built: one call of `ase::ui::plot_why` in
`ase::ui::set_status`, where the status becomes Running (the place Open 3 of issue 2148
named). `ase::ui::run_started`, `ase::ui::camp_run` and `ase::ui::campres_rerun` all say
Running through that proc (a row reads the three bodies).

### Issue 2236 (card N41, `build`)

Today, measured: at each of the five doors the line was said and neither status place said
anything. Built: `Selected result not read; see the Command window`, put up by the mark's own
call (`ase::ui::viewaway_note $key 1`, which `ase::ui::sel_away_say` and `wviewer::reload`
already make), through `ase::ui::plot_why`: so over the session's status bar and on the
Waveforms window's status row, at the plot button, a Direct Plot, a Plot Difference,
Alt-Shift-P and Ctrl-R. It goes with the mark (the selection read again; another selection),
at the next run's start (issue 2211's call) and at the next plot (`ase::ui::auto_plot`'s own
call). ONE RULE, as the brief asks: every short form goes up through `ase::ui::plot_why`
(`; see the Command window`), one stands at a time, and all go at the next run's start and at
the next plot.

**Why an idle call.** A Direct Plot, a Plot Difference and Alt-Shift-P edit the viewer AFTER
their line, and `wviewer::push_undo` takes a word off the row. `ase::ui::viewaway_short`
therefore asks once more at idle (`ase::ui::viewaway_short_row`: only while the mark and this
short form still stand; `after cancel` first, so one is pending at most). Control run with
that line taken out: the first rows of `W2236-2`, `W2236-3`, `W2236-4` red, the others green
(`logs/control_noidle_test_sel_away_short_form_2236.log`).

## Rows, and how each was seen red

Three new suites, each in both lists of `tests/run_regression.tcl` before
`"headless/test_no_untitled_litter"]` (`check_lists.tcl`: hcases 480 entries, dcases 445, no
entry twice, both end at the litter suite). Red on the unrepaired Tcl, both arms
(`logs/before2_gui_*.log`, `logs/before2_nogui_*.log`):

- `test_dp_noted_noise_agrees_2210` (display 21 checks, `--nogui` 3): red on the display arm
  9 (both rows of `W2210-A`; in `W2210-1` and `W2210-2` the first row, `…WITH ANOTHER RESULT IN
  VIEW` and the spectrum row; the first row of `W2210-3`), on `--nogui` its 3. The other rows
  pin what was so (`W2210-4`, the dedupe row, the Ctrl-R row). Row `W2210-5`, added after the
  Before run, is the proof that the lines did not change: the same press with the question
  taken out (a stand-in that answers {}) reads first and says the same refusals, over the
  run's own noise result, a saved one selected and a file picked by path.
  CORRECTED in the repair pass (the reader's F7): the suite AS HANDED BACK is 10 red there, not
  9: the nine, and the group `W2210-5` aborted on the code before (`can't rename
  "::ase::ui::dp_noise_unread"`: the question it takes out does not exist there).
- `test_short_forms_go_at_run_start_2211` (display 9, `--nogui` 2): red 5 and 2.
- `test_sel_away_short_form_2236` (display 29, `--nogui` 6): red 15 and 4. The rows `…THE
  FOLDER PUT BACK` were green before (nothing was ever up); with the take-down taken out of
  the repaired code 8 rows are red (`logs/control_notake_gui_*.log`: those rows at four doors,
  `W2236-A …GOES WITH THE MARK`, two of `W2236-6`, `W2236-7`).

Turned in the same change, with its reason in a comment: row `T2148-G THE WORD AT THE NEXT RUN`
of `tests/headless/test_noise_other_doors_2148.tcl` pinned the rule card 2211 replaced (`[list
{} $WHY_NS] $WHY_NS` is now `[list {} {}] {}`), and the row after it says `both places`.

`skip:` lines: each of the three suites prints one on `--nogui` (its display groups); none on
the display arm or with `--logdir`. No row of mine reads the session log.

No click is worked out from a zoom in these suites; `W2236-8` sets the Waveforms window's
width itself (`rw_width`).

## What I ran (verdict lines are `run_suites.sh`'s; logs in `/home/analog/gbs15/R13/W/logs/fin_*`)

Every run: `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private timeout 900 tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, one
at a time (`/home/analog/gbs15/R13/W/run_arm.sh`). All `PASS`, the counts are `RESULT: ALL PASS
(<n> checks)`; the last run of each suite on each arm, after the last change of the source:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_dp_noted_noise_agrees_2210` | 3 (1 `skip:`) | 21 | 21 |
| `test_short_forms_go_at_run_start_2211` | 2 (1 `skip:`) | 9 | 9 |
| `test_sel_away_short_form_2236` | 6 (1 `skip:`) | 29 | 29 |
| `test_noise_other_doors_2148` (a row turned) | 1 (2 `skip:`) | 33 | 33 |
| `test_plot_selected_gone_2188` | 5 (1 `skip:`) | 45 | 45 |
| `test_reload_selected_gone_2139` | 14 (1 `skip:`) | 41 | 41 |
| `test_noise_run_plots_2147` | 64 (4 `skip:`) | 88 | 88 |
| `test_ase_join_run_bars_forms_2188` (display only) | | 29 | 29 |
| `test_results_select_is_logged_2120` (`ase::ui::rsel_commit`) | 8 (1 `skip:`) | 8 (1 `skip:`: its log rows) | 12 |

Fences on `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz`
684 (display 769), `test_ase_saved_results_1705` 79 (display 92), `test_registered_banner_1626`
10, `test_no_untitled_litter` 21 (display 21; its `skip:` is row G1's, which only the whole
regression's lane runs), `test_wave_grid` 524, `test_ase_simchoice_1395` 31.

Found by the grep of `tests/` for the procs, the sentences and the rule changed (point 68), on
`--nogui`: `test_ase_row_other_kind_cause_2067` 8, `test_wave_other_doors_no_curve_2064` 6,
`test_ase_cosim_sentence_and_tran_wrap_1949` 8, `test_run_keyboard_stays_2121` 5,
`test_ase_plot` 31, `test_ase_plot_outputs` 131, `test_ase_interact` 10, `test_ase_core` 697,
`test_ase_preflight` 381, `test_ase_terminal_pick_1724` 272, `test_waves_gate` 33,
`test_wave_follow_at_reload_1987` 5, `test_pin_marker_1724` 81, `test_ase_window` 72. On the
display arm: `test_ase_row_other_kind_cause_2067` 15, `test_wave_other_doors_no_curve_2064` 50,
`test_run_keyboard_stays_2121` 32, `test_wave_overlay_latest_1780` 801, `test_wave_reload_1766`
43, `test_ase_plot_difference_1727` 209, `test_sod_colours_1906` 47, `test_ase_plot` 161,
`test_ase_plot_outputs` 295, `test_ase_cosim_sentence_and_tran_wrap_1949` 28.

On a 1366x768 screen under openbox (`AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`), display arm:
my three suites, all `PASS` (2236: 29, 2211: 9, 2210: 19, before its last two rows were added).

NOT run: the whole regression (the driver's), and the other suites that read
`src/ase_window.tcl` as text (84 suites name the file; the eight most likely to count a timer
or a call were run, above). The fences and the grep's lists ran before the last edit of the
source (`ase::ui::viewaway_short_row` written plainer, same behaviour); every suite of the
table ran after it on all three arms, with `test_no_untitled_litter`, `test_home_isolation`,
`test_registered_banner_1626`, `test_startup_quiz`, `test_issue_stamp` and
`test_ase_saved_results_1705` on `--nogui`. The `skip:` lines of the family's suites on
`--nogui` are their own display groups, as before this change.

## The user's form (COMMON point 1)

`/home/analog/gbs15/R13/W/reh/` (the method and helpers of item K's rehearsal, read not
copied; `start.sh` and `home0` copied from `/home/analog/gbs15/R12/K/reh/`): the user's start
line on a scratch copy of the workarea in a throwaway HOME, bench `test_ac`, Tools > `Launch
ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Netlist and Run` (the
simulator copy `/home/analog/gbs15/R9/simbin/ngspice`, `num_threads=2`), Results > `Save…`
`tranres`, Results > `Select…` `tranres`, Ctrl-R, `mv sim/saved sim/saved_away` in a terminal,
then Ctrl-R, the plot button, a Direct Plot of `out`, Alt-Shift-P, `Netlist and Run`, Ctrl-R.
1366x768 and 1920x1080 under openbox (`logs/W1366.txt`, `logs/W1920.txt`, six pictures in
`shots/`):

- after Ctrl-R, the plot button and the Direct Plot both places said `Selected result not
  read; see the Command window`; the ASE-L line is mapped and inside the screen (318,709
  1047x26 on 1366x768; 1,1021 on 1920x1080); the Waveforms row needs 551 of its 683 pixels;
- at 1366x768 the Waveforms window lies over the left part of the ASE-L line in the windows'
  own places (picture `W1366_W_s23_ctrlr.png`): its own row says the word whole;
- Alt-Shift-P read nothing (the last run already on the screen) and said nothing; at 1366x768
  the pointer was then on the plot and the row showed the readout in the word's place (Limit;
  at 1920x1080 both stood: 742 of 960 pixels);
- right after the status became `Running` neither place held the word, and neither after the
  run; Ctrl-R after the run said nothing of a result that is gone.

A second probe (`reh/sc/N.tcl`, `logs/N1366.txt`, 1366x768) sets a noise analysis through
Analyses > `Choose…` (Output `v(out)`, Input source `V4`, 10 points a decade from 1 to 1e6),
unticks the other analyses there, and adds a row `onz` (`onoise_spectrum`) through the
session's state (the probe, not a form). Real runs with the simulator:

- issue 2211: the row's Plot unticked, `Netlist and Run`: both places say `Nothing plotted:
  tick a spectrum row; see the Command window`. `Netlist and Run` again: right after the
  status became `Running` neither place holds it (`OVER THE ASE-L STATUS BAR: (no line) ;;
  WAVEFORMS ROW: 'Plot: single' ;; status: Status: Running`); after that run, which again
  plots nothing, both hold it again.
- issue 2210, the second thing, with a CLICK on the sheet: the run's result saved as `nzs`
  (Results > `Save…`), selected in Results > `Select…`, Results > `Direct Plot`, one click on
  a wire of `out`, Escape: the Command window ends `ase: cannot plot 'v(out)': unknown token
  'v(out)' (not an operator/function, number or raw variable); 'v(out)' is not in a noise
  result, which holds noise spectra and no nets or currents: the row needs a result of
  another analysis in view (select a result of another analysis in Results > Select… and
  press ~); then make the Direct Plot again`, and the viewer's strips read as before the
  press. Ctrl-R then says `viewer: reloaded nzs (noise)`.

The same probe on the code before this batch (`TREE=/home/analog/g12t`, read and run only;
`logs/N1366before.txt`; its step 0 reads `the Tcl in use holds issue 2211's call: 0`):

- issue 2211, Before: right after the status became `Running` the line over the ASE-L status
  bar is gone and the Waveforms row STILL says `Plot: single    Nothing plotted: tick a
  spectrum row; see the Command window`. After (above): `Plot: single`. That is the card's
  fault and its cure, seen in the user's form.
- issue 2210's second thing, Before: the same refusal line, the strips as before the press
  too (`THE VIEWER AS IT WAS BEFORE THE DIRECT PLOT: 1` in both logs), and the Waveforms window
  brought forward. So THIS bench does not show the harm: its only strip holds the noise
  result's own curve, and the read brings nothing else. The harm (a trace kept on another
  result takes the read result's curve) is measured in rows `W2210-3` only, red Before.

A third probe (`reh/sc/N2.tcl`, 1366x768) drives issue 2210's FIRST thing: beside the noise
analysis a DC sweep is set through Analyses > `Choose…` (`Component name` V1, 0.6 to 0.8 by
0.05), the row `onz` ticked Plot, `Netlist and Run` (the file holds `dc noise`, the viewer
shows the spectrum), Results > `Save…` as `both`, then the row's Plot unticked through the
state (the session now looks at the sweep; no run), `both` selected in Results > `Select…`,
Results > `Direct Plot`, one click on a wire of `out`, Escape, then Ctrl-R.

- Before (`TREE=/home/analog/g12t`, `logs/N2before.txt`): the Direct Plot read `both` as the
  SWEEP: a second strip `v(out)` over 0.6 .. 0.8, the strip `onz` without its curve
  (`wviewer: trace 'onz' has no curve: both (dc) holds no such signal; …`), no refusal. Ctrl-R
  then read the same result as noise (`viewer: reloaded both (noise)`, and `trace 'v(out)'
  has no curve: both (noise) holds no such signal`). The doors disagreed, as the card says.
- After (`logs/N2after.txt`): the press ends `ase: cannot plot 'v(out)': … 'v(out)' is not in
  a noise result, which holds noise spectra and no nets or currents: the row needs a result
  of another analysis in view (select a result of another analysis in Results > Select… and
  press ~); then make the Direct Plot again`, the strips read as before the press (`THE
  VIEWER AS IT WAS BEFORE THE DIRECT PLOT: 1`), and Ctrl-R says `viewer: reloaded both
  (noise)`.
- With the row `onz` still ticked Plot at the press (the first run of this probe, logs
  overwritten by the second) Before refused the net as After does: the fault needs a session
  whose own ticks say another analysis than the result's note.

## States beside the item (points 10, 32, 39)

- no display: rows `W2210-A`, `W2211-A`, `W2236-A` (nothing raised, no line, no short form
  where nothing reads);
- a campaign's point waited for, a run under way: `ase::ui::dp_finish` returns at
  `ase::ui::viewer_refused` before the new question (unchanged, not driven);
- a second ASE-L session window on the same bench: the record (`ase::ui::plotwhy`) and the
  mark are per session key, the Waveforms window is the session's own; not driven;
- an older file: nothing stored or typed is read differently; no state, log or results file
  is written by this change; a replay of a session log writes and reads the same lines (no
  new line is logged);
- `u` and `U`: the refusal before the read takes no undo point (rows read the viewer's undo
  list before and after); a Direct Plot that reads is unchanged;
- time and memory: the question before the read costs one read of the file's plot headers
  (`ase::noise_plot_vars`): 0.5 ms on an 80 MB results file (a transient of 200000 points and
  50 vectors with a noise sweep behind it), 28 MB resident (`logs/probe_time.log`, under the
  4 GB ceiling); Before made no such read at a Direct Plot whose result is not noted.

## What changed that nobody asked for

- A Direct Plot of nets over the RUN'S OWN noise result (issue 2148's case, the viewer showing
  that result) no longer reads before it refuses either: same lines (rows `T2148-DP`, `T2148-DA`
  green unchanged), but a results file written again since the viewer read it is not brought
  in view by that refused press, and a selected result out of reach is not said at it.
- The short form of issue 2147 (`Nothing plotted: …`) gives way to issue 2236's when a later
  press reads the last run in the selection's place (before, such a press left it up).
- A Direct Plot that draws no longer takes issue 2236's short form down at its end.
- A Direct Plot refused before the read does not bring the Waveforms window forward: in the
  user's form the code before this batch ended the same press with `window 5 activated:
  Waveforms test_ac ((unsaved))` in the Command window, the repaired code does not (the
  rehearsal `N`, step 8, both logs). It follows from "leaves the viewer as it was"; nobody
  asked for it by name.

## Decisions that are the user's (cards)

Confirm cards (a choice I had to make to build):

- **C1 (2210)** the LAST RUN noted `noise` is read as noted at a Direct Plot too. The card names
  a saved result; the one question the other two doors ask covers both, and Before disagreed
  in the same way. Alternative: a saved result only.
- **C2 (2210)** the refusal before the read is for a NOISE result only. A net that a result of
  another analysis does not hold still reads first (open card O1).
- **C3 (2210)** refused before the read also where the data in view is already that noise
  result (measured: after Results > `Select…` the read took the kept trace's curve).
  Alternative: read there.
- **C4 (2210)** a plot of which one signal draws reads as before (a net beside a spectrum still
  moves the viewer to the noise result).
- **C5 (2211)** built where the status becomes `Running` only. A launch refused before it
  starts leaves the word on the Waveforms window's row (the ASE-L line goes with any status
  word, issue 1933). Alternative: every status word.
- **C6 (2236)** the words: `Selected result not read`, before the card's `; see the Command
  window`. Alternative: name the result.
- **C7 (2236)** a Plot Difference says it too (through the mark every door sets).
- **C8 (2236)** it goes when another result is picked in Results > `Select…` (one line in
  `ase::ui::rsel_commit`) and at any read made after the selection changed.
- **C9 (2236)** one short form at a time, the newer one.

Open cards (not built):

- **O1 (2210, Open 2)** a refused Direct Plot over a result of ANOTHER analysis still moves the
  viewer first. Needs the vectors of each analysis before the read, the repair of a current's
  spelling (`ase::ui::repair_currents`) and the digital databases. Recommended: when it is met.
- **O2 (2210, Open 4), a LOOK by hand** the card's third thing. Read in the code only:
  `ase::ui::sod_click` asks `ase::ui::sod_terminal_at` first (a device pin within 10 units of
  the arrow; a label's pin at the same point ties in the device's favour), then
  `ase::ui::sod_net_at` (a wire, or what `xschem flylines at` resolves); a click on the BODY of
  a label's symbol is an instance hit with no net and gets `nothing to queue there — click a
  wire or a net label …`. The cure's size is one arm in `ase::ui::sod_net_at` for an instance
  that is a label (not sized by a run); the pin rule beside it is issue 2162's Open 8.
- **O3 (2236, Limit)** on a Waveforms window 683 pixels wide the word gives way to the
  pointer's readout while the pointer is on a plot (issue 1971's rule for every word there).
  A shorter word that fits beside the readout would be `Result not read; …`; not built.

What I searched before building (point 76): `/usr/bin/grep -rln` of the marks (`THE RULING IS
STILL THE USER'S`, `for me`) under `doc/claude/issues` against the subject's words (two hits,
issues 0677 and 0202, neither on this ground); `bash tests/headless/owed.sh show` (read only:
`rule` 1780, 2067, 2139, 2147, 2148, 2188 are the issues' own Open lists); issue 2148 Open 1,
2 and 6, issue 2139's open ruling, issue 2067. Kept as they are: the sentence of issue 2067
(byte for byte, by its own proc; `ase::ui::plot_why` and `ase::ui::plot_unknown_words` are
called, not changed); the title (issue 2139's ruling: no line of `ase::ui::result_view_suffix`
or `ase::ui::refresh_title` is changed); issue 1780's ruling of 2026-11-26 (a refused Direct
Plot now leaves the waveforms where they are); issue 2148 Open 2 (not built).

## Join

- **BROUGHT UP TO DATE IN THE REPAIR PASS** (each point is marked `repair pass` below; the
  procs of mine that the first list did not name here: `ase::ui::viewaway_note`,
  `ase::ui::viewaway_is`, `ase::ui::viewaway_read`, with `ase::ui::rsel_commit`,
  `ase::ui::set_status` and `ase::ui::dp_finish`; new in the repair pass:
  `ase::ui::plot_why` (one line) and `ase::ui::plot_why_left` (new)).
- **`ase::ui::viewaway_note`, `ase::ui::viewaway_is`, `ase::ui::viewaway_read`** (mine, changed
  in the first pass; nobody else changes them today): `viewaway_note` calls
  `ase::ui::viewaway_short $key 1` where it sets the mark and `… 0` where it takes it off;
  `viewaway_is` calls `ase::ui::viewaway_short $key 0` before it answers 0 for a mark whose file
  is not the selection's; `viewaway_read` asks `ase::ui::viewaway_is` right after its first
  guard. A merged copy keeps the three calls: rows `W2236-A …GOES WITH THE MARK`, `W2236-6 A
  CHANGE OF THE SELECTION` and the rows `…THE FOLDER PUT BACK` are red without them.
- **`ase::ui::plot_why`, repair pass** (the proc is issue 2147's; one line of mine after the
  `wviewer::status_note` call): it reads `[dict get $::wviewer::windows $key win_path]` and
  binds `<Leave>` on that window, once, with `+`, to `ase::ui::plot_why_left $key` (the last
  pass: a percent sign in the key doubled, `[string map {% %%} …]`).
  `ase::ui::plot_why_left` (new, right after `ase::ui::plot_why`) AS THE LAST PASS LEFT IT:
  it reads the row's own note `::wviewer::stnote($key)` and calls `wviewer::status_note`,
  nothing else of the viewer (the label read and the write through `wviewer::status_noted`
  are out: no row needed them, and the suites and the rehearsal with the real pointer hold
  without them). What the join reads together with NA's pass in `src/wave_viewer.tcl`: the
  drawing window is still `win_path` in `wviewer::windows`; nothing binds `<Leave>` on it
  afterwards WITHOUT `+`; the row's note is still `stnote($token)` and `wviewer::status_note`
  still writes it and refreshes the row. Rows `W2236-8 A ROW TOO NARROW …` (it reads the
  binding itself), `W2236-10` (the note) and `W2236-11` are red if one of these moves.
- **`src/wave_viewer.tcl`: no change of mine in the first two passes; ONE line in the last
  pass (the `<Motion>` binding in `wviewer::open`, below).** The call `wviewer::status_note` is made from
  `ase::ui::viewaway_short_row` and (as before) from `ase::ui::plot_why`. Item NA: what the
  join reads together is `wviewer::status_note` and `wviewer::push_undo` (an edit takes the
  word off the row; my rows `W2236-2` to `W2236-4` are red if a door's edit comes after the
  idle call, or if `wviewer::status_note` stops putting a word on `$top.wvstatus.l`). If NA's
  pass makes `wviewer::delete_items` or `wviewer::clear_all` take the row's word, that is the
  existing rule (the next edit takes it) and the suite does not press those keys.
- **`ase::ui::rsel_commit`** (not in my list): ONE line, right after `if {$now ne $was} { catch
  {ase::ui::result_view_changed $key} }`: `catch {ase::ui::viewaway_is $key}` with its
  four-line comment. The grep after a merge: `/usr/bin/grep -n -A5 'if {$now ne $was} { catch
  {ase::ui::result_view_changed $key} }' src/ase_window.tcl` must show that call inside the
  same `if {$how ne {refused}}` block.
- **`ase::ui::set_status`** (mine; WA changes `ase::ui::do_run` and the run's lines): my line is
  the first of the body, before `if {![dict exists $wins $key]} { return }`. The quiz proof of
  `nothing-plotted-goes-at-the-next-run` and row `W2211-A` quote it whole: `if {$what eq
  {running}} { catch {ase::ui::plot_why $key} }`.
  Repair pass, ruling 2, MOVED IN THE LAST PASS (its ruling 1): ONE more statement, now right
  after `catch {ase::ui::nocards_show $key}` (it must come after `ase::ui::status_why $key {}`,
  which takes any line over the status bar down, AND after `ase::ui::nocards_show`, so that a
  notice owed for a run has the line; it is inside the part that needs the session window):
  `if {$what eq {running}} { catch {if {[ase::ui::viewaway_is $key]} { ase::ui::viewaway_short
  $key 1 }} }`. The order a merged body must show: the line of issue 2211 FIRST, then the
  `wins` guard, `ase::ui::status_why $key {}`, `catch {ase::ui::nocards_show $key}`, this
  statement, `ase::ui::refresh_status $key`. Row `W2236-6 ...A NOTICE OWED FOR THE RUN HAS THE
  LINE` is red if the statement stands above `nocards_show`; the quiz proofs quote the line of
  issue 2211 and this statement, each whole, and hold.
  It leans on TWO run doors putting the selection back before the status changes, each in its
  own proc: `ase::ui::run_started` calls `ase::result_view_reset` BEFORE its
  `ase::ui::set_status $key running`, and `ase::ui::camp_run` makes its own reset before its
  own `ase::ui::set_status $key running` (WA changes `ase::ui::do_run`; neither proc is in its
  diff today). NO ROW SEES EITHER ORDER: row `W2236-6 A RUN'S START TAKES BOTH` makes the two
  calls itself, and the suite has no campaign fixture at hand for `ase::ui::camp_run`. Real
  runs see them: a plain run in `reh/logs/W2a1366.txt` step 27 (both places clear right after
  `Running`), a campaign in the closing reader's `C1366.txt` step 4.
- **`ase::ui::campres_rerun`, last pass (NOT in my list; nobody else changes it today)**: one
  call right after `catch {ase::ui::set_status $key [expr {$bad ? {fail} : {ok}}]}` inside the
  block `if {[dict get $res status] in {stopped done}}`: `catch {if {[ase::ui::viewaway_is
  $key]} { ase::ui::viewaway_short $key 1 }}`, with its four-line comment. Row `W2236-6 ...AND
  AFTER A Re-run Point HAS RUN` reads exactly those lines in the proc's body; the quiz proof of
  `selected-result-not-read-short-form` reads the call.
- **`ase::ui::pd_finish`, last pass (NOT in my list; nobody else changes it today)**: one
  statement before its last `return 1`, after `catch {ase::ui::plot_unseen_say $key $had}`:
  `if {![ase::ui::viewaway_short_is $key]} { catch {ase::ui::plot_why $key} }`. Rows `W2236-9`
  (red without it) and `W2236-4` (issue 2236's own word stays at a Plot Difference).
- **`src/wave_viewer.tcl`, last pass: ONE LINE OF MINE, in `wviewer::open`** (ruled; NA's
  diff does not touch the line): `bind $wp <Motion> "+[string map {% %%} [list
  wviewer::status_refresh $token]]"` (it was `"+[list wviewer::status_refresh $token]"`). Row
  `W2236-11` is red without it (the readout at a motion, for a key with a percent sign). The
  same proc holds four more bindings of that shape, LEFT as ruled: `<ButtonRelease>`
  (`wviewer::readout_refresh $token`), `<Configure>` (`wviewer::on_configure $token`),
  `<FocusIn>` on the toplevel (`wviewer::retitle $token`) and `<Destroy>` on the toplevel
  (`wviewer::forget $token`).
- **`ase::ui::dp_finish`**: three hunks. The order the merged proc must show: `[ase::ui::
  noted_noise_held $key [ase::last_rawfile $key]]} { set sim_t $nt_ }` inside the `if {$pf eq
  {}}` block; then `set pre2210 [ase::ui::dp_noise_unread $key $pf $rf $sim_t $vcds $queue]`
  AFTER `if {$pf ne {}} { set vcds {} }` and BEFORE `catch {set kept [wviewer::plot_keep`
  (row `W2210-A` and the quiz proof read that order); the last line before `return 1` is `if
  {$attached && ![ase::ui::viewaway_short_is $key]} { catch {ase::ui::plot_why $key} }`.
  Repair pass, rulings 1 and 4: the question is asked only `if {$gone2188 eq {}}` (so `set
  gone2188 [ase::ui::reload_sel_gone $key]` must stay BEFORE it, as it is), and the refusal's
  block begins with `if {![ase::ui::viewaway_short_is $key]} { catch {ase::ui::plot_why $key}
  }` before its lines are said. Rows `W2210-6` and the last row of `W2210-3`.
- **Quiz**: three questions before the `This quiz` block: `direct-plot-agrees-on-a-result-
  noted-noise` (topic `ASE-L plot refusals`, 4 of 6 with it), `nothing-plotted-goes-at-the-
  next-run` and `selected-result-not-read-short-form` (a new topic `Status rows`, 2). All
  three are multiple choice (row A11's share of false statements is not moved).
- **Issue files of others changed**: issue 2148 (three sentences added: the defect bullet,
  the short form's Limit, Open 3 answered; stamp `open=6` to `open=5`, `stamped=2026-12-12`)
  and issue 2188 (Open 4 `BUILT in issue 2236`; stamp `open=6` to `open=5`). `tclsh
  tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **The older look card** `look-with-the-selected-saved-result-out-of-reach-the-plot-button-
  says-so-and-the-ase-l-title-stops-naming-it` (`/home/analog/gbs15/R12/cards/
  try_cards13.final.json`): its `today` says "an open card asks for a short form in view":
  that is built now. Its step 5 stays true and gains a sight: OLD "… SEE: the title bar and
  the status bar of the ASE-L window no longer name `tranres` …; the Command window ends with
  …". NEW, added after it: "Over the ASE-L status bar and on the status row of the Waveforms
  window: `Selected result not read; see the Command window`." Step 6 (the folder back, the
  plot button again) gains: "the short form is gone from both places."
- **A look card for issue 2236** (typed by the rehearsal's probe `reh/sc/W.tcl` from a fresh
  start, both screens): the older card's steps 1 to 4, then "click into the Waveforms window
  and press Ctrl-R. SEE: the status row of the Waveforms window reads `Plot: single
  Selected result not read; see the Command window`, and the same words stand in a line over
  the status bar of the ASE-L window (in your window places the Waveforms window may lie over
  part of that line). Then Simulation > `Netlist and Run`: both are gone as the run starts."
  REPAIR PASS, what holds at 1366x768 (typed once more by `reh/sc/R2.tcl`, both screens): the
  card as written holds on both. Added after its SEE, for a 1366 pixel screen: "Move the
  mouse onto the plot: the row shows the pointer's place instead (`Plot: single    x: …    y:
  …`); move it off the plot, onto the status row: the words are back. On a 1920 pixel screen
  the words and the pointer's place stand side by side."
- **Other suites' rows changed in the repair pass**: `tests/headless/test_noise_other_doors_2148.tcl`,
  row `T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS TRACES` (turned: it reads the row right after
  the edit, before any event is served, then makes the pointer leave and reads the word back).
  `src/startup_quiz_bank.tcl`: the last sentence of the tip
  `selected-result-not-read-short-form` gains `(not at a Re-run Point)`; its proofs are
  untouched.
- **Issue files changed in the repair pass**: 2210 (Limits, Rows, Open 2 and 4 with what the
  second reader drove, a new Open 6; stamp `open=5` to `open=6`), 2236 (What it does now 3, 6
  and 7, Rows, Limits), 2211 (the exception, two Limits), 2148 (one sentence). Issue 2188's
  file is NOT changed: what it promises of a Direct Plot holds again in every cell.

## About my own runs

- The guard waited once, 60 s (the first run).
- ONE RUN OF MINE TIMED OUT: a first try at the Before rehearsal, through a folder of links to
  this copy's `src` with the Tcl of the commit before in it (`/home/analog/gbs15/R13/W/srcb`),
  wrote no line and ended at its 380 s `timeout` (exit 124, `logs/xschem_N1366before.out` was
  overwritten by the second try). I did not look for the cause; no autosave file stood in the
  tree and nothing was left running. It is a fault of my arrangement, not a finding on the
  product. The Before rehearsals were then made on `/home/analog/g12t` and ran to their end.
- Three calls ran longer than the tool's foreground time and were moved to the background by
  the harness (the final display-arm batch, the try that timed out, one bounded wait);
  nothing else was started until each had ended.
- Two controls and the Before runs put another `src/ase_window.tcl` in place for the run
  (`/home/analog/gbs15/R13/W/before/ase_window.tcl` is `git show HEAD:src/ase_window.tcl`); each
  was followed by `cmp` against the kept repaired copy.
- The probe's 80 MB file was made in my folder and removed. The rehearsal's throwaway homes
  are removed by `start.sh`.
- Autosave files (`*~.sch`, `*~.sym`, `.scratch` left out) in `/home/analog/g13w`: 0 at the
  start, 0 at the end. The suites' Before is this copy with the Tcl of the commit before;
  `/home/analog/g12t` was run three times (the Before rehearsals, home and workarea in my
  folder) and not written: `git status --porcelain` there gives no line after them, and no
  autosave file.

## Gaps I know of

- All three issues are driven in the user's form with real runs (above); in the rehearsals the
  spectrum row and its Plot box are set through the session's state, not clicked, and the plot
  button was not pressed on the result of issue 2210's first thing (Ctrl-R was).
  A run that really FAILS was not made (the suites' failing run is made through the state).
- The Direct Plot in the suites is `ase::ui::dp_finish` with the picked signals, as the mode's
  end calls it; the rehearsals' Direct Plots are clicked on the sheet.
- The rehearsal's bench does not show issue 2210's harm Before (its one strip holds the noise
  result's own curve): the Before/After of the second thing rests on rows `W2210-3`. That the
  refused press no longer brings the Waveforms window forward is seen in the rehearsal only;
  no row holds it.
- A campaign and `Re-run Point` are proved by the bodies of `ase::ui::camp_run` and
  `ase::ui::campres_rerun` (they call `ase::ui::set_status $key running`), not driven.
- A second ASE-L session window, a detached tab and a run under way were not driven.
- `ase::ui::dp_noise_unread` asks the validator with a lower-cased list and the fold on; a
  results database loaded as case-distinguishing was not tried (it can only make the question
  answer {} more often, which is the road of before).

## Findings

None of an older fault on the item's road beyond the cards above (O1, O2).

## What the driver must decide

1. **C3 and C2 (2210)**: the refusal before the read is built for a noise result only, and
   also where the data in view is already that result (the measured harm is there too). O1 is
   the wider case, not built.
2. **C1 (2210)**: the last run noted `noise` is read as noted at a Direct Plot too (the card
   names a saved result).
3. **C5 (2211)**: the one call is made where the status becomes `Running` only.
4. **C6 (2236)**: the words `Selected result not read; see the Command window`.
5. **C8 (2236) and the join**: one line added to `ase::ui::rsel_commit`, which is not in my
   list of owned procs.
6. **C7, C9 (2236), C4 (2210)**: a Plot Difference says the short form too; one short form at
   a time; a plot with one signal that draws reads as before.
7. **O2**: the card's third thing is a look by hand; **O3**: the word against the pointer's
   readout on a narrow Waveforms window.
8. Issues 2148 and 2188: I changed their Open lists and stamps (`open=6` to `open=5` each).

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_W1.md`) and the rulings
(`/home/analog/gbs15/R13/rulings13_W.md`). Started 06:25:35 on 12 December 2026 (`date`), 75
minutes. Product code: `src/ase_window.tcl` only (`src/wave_viewer.tcl` untouched). The code
handed back first is kept as `/home/analog/gbs15/R13/W/ase_window.after.tcl`, the repaired
one as `ase_window.repair.tcl`; the code before the item is `/home/analog/g12t` (run through
`XSCHEM=/home/analog/g12t/src/xschem` with this copy's suites; not written).

Procs changed or added in this pass (full names): `ase::ui::dp_finish` (two statements),
`ase::ui::set_status` (one statement), `ase::ui::plot_why` (one line), `ase::ui::plot_why_left`
(new).

### The rulings

1. **F1: BUILT.** In `ase::ui::dp_finish` the question before the read is asked only `if
   {$gone2188 eq {}}`. With the selected result out of reach the Direct Plot reads the last
   run as it did before the item: the sentence of issue 2188 (its card was "answered by the
   user on 2026-12-10 with its recommendation", as issue 2188's file says),
   the mark, the title and issue 2236's short form in both places, then the refusal. The
   viewer moves in that cell (issue 2210's Limits say so). No new sentence. Issue 2188's file
   holds again as written and is not changed; the tip `selected-result-not-read-short-form`
   holds for a Direct Plot again (its last sentence gained a clause for ruling 2).
2. **F3: BUILT, one statement** in `ase::ui::set_status`, right after `ase::ui::status_why $key
   {}`: `if {$what eq {running}} { catch {if {[ase::ui::viewaway_is $key]} {
   ase::ui::viewaway_short $key 1 }} }`. It stands after that call and not right after the
   take-down at the proc's head, because that call takes every line over the status bar down:
   put before it, the word would be on the Waveforms row and not over the bar.
3. **F2: BUILT, ten lines** (nine of the new proc `ase::ui::plot_why_left`, one in
   `ase::ui::plot_why` that binds it to `<Leave>` of the viewer's drawing window; no line in
   `src/wave_viewer.tcl`). The row's word is kept in one place, the record
   `ase::ui::plotwhy($key)`: on `<Leave>` the word goes on the row again where the record
   stands (issue 2236's while `ase::ui::viewaway_is` answers), and where the stale readout
   would still win the row is written as `Plot: <mode>    <word>`. Nothing runs while the
   pointer is on the plot: `test_wave_axis_undo_and_follow_1971` is green on the three arms
   (68, 68, 30), no row of it turned. ONE ROW OF ANOTHER SUITE TURNED (see "not foreseen").
4. **F4, the standing word: BUILT, one statement** at the head of the refusal's block in
   `ase::ui::dp_finish`: `if {![ase::ui::viewaway_short_is $key]} { catch {ase::ui::plot_why
   $key} }`. Issue 2236's word is spared while its mark stands (nothing was read). **F4, the
   rest: NOT BUILT** (the driver's card); issue 2210 has it as Open 6 and in its Limits.
5. **F5, F6: NOTHING BUILT.** PAPERS: issue 2210's Open 2 (O1) and Open 4 (O2) say what the
   second reader drove. F6 is not in an issue file (the driver's card).
6. **F7, F8: PAPERS AND ROWS.** The figure (10, with group `W2210-5`) is corrected under
   "Rows, and how each was seen red"; `## Join` names `ase::ui::viewaway_note`,
   `ase::ui::viewaway_is`, `ase::ui::viewaway_read`; the look card of issue 2236 says what
   holds at 1366x768. Row `W2211-3` is as it was.
7. **Point 105: BUILT.** `reh/start.sh` sets `TMPDIR=/home/analog/t13/w`, `reh/runsh.sh`
   carries `--logdir /home/analog/gbs15/R13/W/reh/xlogs`, `run_arm.sh` sets the same `TMPDIR`
   for every suite and no longer runs a suite when the guard refuses. No `rm` is left in a
   script of mine: a rehearsal's home is made once and LEFT (see "About this pass's runs").
8. **C1 to C9: kept**, nothing changed.

### Rows added or turned, and how each was seen red

Display arm; "handed back" = this copy with `ase_window.after.tcl` in place (logs
`logs/handed_gui_*`), "before" = `/home/analog/g12t`'s binary and Tcl (logs `logs/g12t_gui_*`).

| row | handed back | before the item |
|---|---|---|
| `W2210-6 THE SELECTED RESULT OUT OF REACH, THE LAST RUN A NOISE RUN, A DIRECT PLOT OF A NET` | red: `{1 0 0 1 0 1}` (no line, no mark, the title names the result) | GREEN (the item took it away) |
| `W2210-6 ...and the short form of issue 2236 is in both status places` | red `{{} {}}` | red `{{} {}}` (no short form existed) |
| `W2210-3 A SHORT FORM AN EARLIER DOOR LEFT … GOES AT A DIRECT PLOT REFUSED BEFORE THE READ` | red: both places kept `Nothing plotted: …` | red: the line over the bar kept it, the row lost it |
| `W2236-6 THE STATUS BECOMES Running WHILE THE SELECTED RESULT IS STILL NOT READ` | red: both places empty, the mark 1 | red (no short form existed) |
| `W2236-8 A ROW TOO NARROW FOR THE WORD AND THE POINTER'S READOUT TOGETHER` | red: after the pointer left `x: 5.132m    y: 509.6m`, no binding | red |
| `W2236-8 ...AFTER f AND AFTER u` | red: the readout, and `u: nothing to undo    x: …` | red |
| `W2236-8 ...and once the selected result is read again … no word back` | green (pins) | green |
| `W2236-6 A RUN'S START TAKES BOTH` (the old row with the selection put back first, as `ase::ui::run_started` does) | green | red (no short form) |
| `W2236-A ...AND AT THE NEXT RUN'S START` (moved to the group's end, the selection put back first) | green | red |
| `T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS TRACES` (TURNED, issue 2148's suite) | red at its new last element on both (nothing brings the word back) | red likewise |

Ruling 3 names "a row of 683 pixels in the user's fonts". In the suite's fonts the word and
the readout fit together at 683 pixels, so the rows of `W2236-8` make the row too narrow by
measure (the word's own width and 40 pixels) and say so in their name; 683 pixels in the
user's fonts is the rehearsal below. The pointer is put on the plot with generated `<Motion>`
events and taken off with a generated `<Leave>`; the rehearsal moves the real pointer.

The whole suites on the code before the item (display): `test_dp_noted_noise_agrees_2210` 12
red of 24, `test_short_forms_go_at_run_start_2211` 5 red of 9, `test_sel_away_short_form_2236`
18 red of 33. On the code handed back: 3 red of 25 and 3 red of 33.

### Not foreseen by the rulings

- **Ruling 3 turned one row of issue 2148's suite**, `T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS
  TRACES`, which said that the Waveforms row drops `Nothing plotted: …` at the viewer's own
  edit. It does; and with ruling 3 the word comes back when the pointer leaves the plot, as
  the ruling's own words have it ("the same for the other short forms the row carries"). On
  the test display a REAL leave is delivered there: the pointer rests at the screen's middle,
  under the Waveforms window, and the Direct Plot's end changes the windows' order (traced:
  one call of `ase::ui::plot_why_left`, the pointer at 960,540). I turned the row to read the
  row before any event is served (the word is off) and then to make the pointer leave (the
  word is back). Recommendation: keep; it is the ruling's rule, seen at a neighbour.
- **A `<Leave>` is also what a window change under a resting pointer gives**, not only a
  mouse that moves: a designer whose pointer rests over the plot while another window comes in
  front of it gets the word back on the row then. Recommendation: keep (the word is owed).
- **After a `Re-run Point` has RUN, the line over the ASE-L status bar goes** with the status
  word that ends the run, as every line there does (issue 1933's rule); the Waveforms row
  keeps the word. Ruling 2 names the start. Recommendation: leave it; the alternative (the
  word up again at every status word while the mark stands) would write over a refused
  door's sentence. Row `W2236-6 THE STATUS BECOMES Running …` pins both halves.
- **With the session window closed the statement of ruling 2 is not reached** (it needs the
  line it writes to). No door I know starts a `Re-run Point` there. In issue 2236's Limits.
- **The tip's last sentence** ("… and at the next run") was no longer whole after ruling 2: it
  gained "(not at a Re-run Point)" (a longer clause went over the explanation's budget of
  420 characters: row A9 of `test_startup_quiz` was red once, in this pass, and is green).

### What I ran after the last change of the product code (verdict lines are `run_suites.sh`'s; logs `/home/analog/gbs15/R13/W/logs/rp_*`, `fin6_*`)

Every run: `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
TMPDIR=/home/analog/t13/w AUDIT_DISPLAY=private timeout 900 tests/headless/run_suites.sh …`,
one suite at a time. All `PASS` but the one self-skip named below.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_dp_noted_noise_agrees_2210` | 3 (1 `skip:`) | 25 | 25 |
| `test_short_forms_go_at_run_start_2211` | 2 (1 `skip:`) | 9 | 9 |
| `test_sel_away_short_form_2236` | 6 (1 `skip:`) | 33 | 33 |
| `test_noise_other_doors_2148` | 1 (2 `skip:`) | 33 | 33 |
| `test_plot_selected_gone_2188` | 5 | 45 | 45 |
| `test_ase_join_run_bars_forms_2188` | SKIP (its own: no X) | 29 | 29 |
| `test_reload_selected_gone_2139` | 14 | 41 | 41 |
| `test_noise_run_plots_2147` | 64 (4 `skip:`) | 88 | 88 |
| `test_results_select_is_logged_2120` | 8 | 8 (1 `skip:`) | 12 |
| `test_wave_axis_undo_and_follow_1971` | 30 | 68 | 68 |
| `test_wave_overlay_latest_1780` | 167 | 801 | 801 |
| `test_startup_quiz` | 684 | 769 | 769 |
| `test_issue_stamp` | 102 | 102 | 102 |

The one that is not green: `test_ase_join_run_bars_forms_2188` on `--nogui` skips itself
(`RESULT: SKIP (no X: the ASE-L session window and its forms)`); the same line on the code
before the item (`logs/g12t_nogui_test_ase_join_run_bars_forms_2188.log`).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`:
hcases 480, dcases 445, no entry twice, the quiz complete with 487 questions.

On a 1366x768 screen under openbox (display arm): 2210 25, 2211 9, 2236 33, 2148 33, 2147 88,
1971 68, all `PASS`. The second reader's 47 family suites (the list of
`/home/analog/gbs15/R13/Wv/logs/batchG.out`), display arm, because ruling 3 binds a new event on
the Waveforms window: 47 `PASS`, 2332 checks (`logs/fam_verdicts.txt`); not run on the other
two arms.

### The user's form, typed once more (the start line, their settings, openbox; real runs)

My copies of the second reader's probes, shortened (`reh/sc/R2.tcl`, `reh/sc/RN2.tcl`), and
the first pass's `reh/sc/W.tcl`; records `reh/logs/R2a1366.txt`, `R2a1920.txt`, `RN2a1366.txt`,
`W2a1366.txt`. The Command window's title in each: `xschem CIW -
/home/analog/gbs15/R13/W/reh/xlogs/Xschem.log`.

- 1366x768, the look card of issue 2236 (`R2a1366`, steps 5 to 7): after Ctrl-R the row reads
  `Plot: single    Selected result not read; see the Command window`; the pointer on the plot:
  `Plot: single    x: 44.83n    y: 910.2m`; the pointer on the status row, off the plot: the
  words again (they were not, in the reader's record of the code handed back); after a wheel
  notch, and after the key `f` with the pointer off the plot: the words.
- 1920x1080 (`R2a1920`): the words and the pointer's place together on the plot; the words
  alone off it.
- Ruling 1 (`RN2a1366`, step 8): a transient saved and selected, a noise run, the saved folder
  moved away, Results > `Direct Plot`, one click on a wire of `out`, Escape: `wviewer: the
  selected result 'tranres' is gone: saved is no longer in …/sim; the last run was read
  instead: test_ac_ase.raw (noise)`, then the refusal; the words in both places; the title
  `Analog Sim Environment test_ac (unsaved) *`; the mark 1.
- Ruling 4 (`RN2a1366`, steps 11 and 12): a run that plots nothing leaves `Nothing plotted:
  tick a spectrum row; see the Command window` in both places; a Direct Plot of label clicks,
  refused before the read: `OVER THE ASE-L STATUS BAR: (no line) ;; WAVEFORMS ROW: 'Plot:
  single'` (the reader's records: both kept it on the code handed back; the line kept it
  before the item).
- A plain run's start with issue 2236's word up (`W2a1366`, step 27): right after the status
  became `Running`, and after the run, both places are clear.
- NOT typed: a `Re-run Point` (ruling 2): rows only, as the ruling allows.

### About this pass's runs

- Every start went behind the guard, one process tree at a time; the guard never made me
  wait. No build (Tcl only). No `kill`. Nothing timed out.
- `/tmp/Xschem.log*` (read only): ten files, the newest `12 04:53:52` (`Xschem.log.8`) before
  my first start and after my last. No start of mine wrote there: suites ran with
  `TMPDIR=/home/analog/t13/w` (empty at the end), rehearsals with that and `--logdir
  /home/analog/gbs15/R13/W/reh/xlogs` (four logs there).
- No `rm` in a script of mine any more, so the four rehearsal homes are LEFT:
  `/home/analog/gbs15/R13/W/reh/home.R2a1366`, `home.R2a1920`, `home.RN2a1366`,
  `home.W2a1366` (a copy of `sky130A` each; the folder `reh` holds 77 MB in all).
- The family batch of 47 suites was started in the background by me; while it ran I edited
  papers and made one bounded wait, and started nothing else.
- `src/ase_window.tcl` was replaced by the code handed back first for three suite runs
  (the rows' reds) and put back each time, `cmp` against `ase_window.repair.tcl` after.
- `tests/headless/test_noise_other_doors_2148.tcl` carried two trace lines of mine for two
  runs (to find what brought the word back) and was restored from a kept copy, `cmp` after,
  before its row was turned.
- One row was red by my own edit and repaired in the pass: `A9` of `test_startup_quiz` (the
  tip's explanation was 446 characters of 420).
- `/home/analog/g12t` was run (its binary and its Tcl, through `XSCHEM=`) for the reds and
  not written: `git status --porcelain` there 0 lines, autosave files 0.
- Autosave files (`*~.sch`, `*~.sym`, `.scratch` left out) in `/home/analog/g13w`: 0 at the
  start and 0 at the end. `git status --porcelain`: 13 lines (6 changed, 7 new), as before
  the pass.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify13_Wc.md`) and its rulings
(`/home/analog/gbs15/R13/rulings13_W_last.md`). Started 11:39:50 on 12 December 2026 (`date`),
50 minutes. Tcl only, no build. Product code: `src/ase_window.tcl`, and ONE line in
`src/wave_viewer.tcl` (ruled). The code of the repair pass is kept as
`/home/analog/gbs15/R13/W/ase_window.repair.tcl`, the last pass's as `ase_window.last.tcl`
and `wave_viewer.last.tcl`.

Procs changed in this pass (full names): `ase::ui::set_status` (the statement moved),
`ase::ui::pd_finish` (one statement), `ase::ui::campres_rerun` (one call),
`ase::ui::plot_why` (the binding's script), `ase::ui::plot_why_left` (one test in, two
statements out), `wviewer::open` (the `<Motion>` binding's script).

### The rulings

1. **F1: BUILT.** The statement in `ase::ui::set_status` stands below `catch
   {ase::ui::nocards_show $key}`. Row `W2236-6 ...A NOTICE OWED FOR THE RUN HAS THE LINE` (the
   closing reader's controls N6 and N7: a stand-in of `ase::ui::runstale_why` gives the cause).
   The `## Join` sentence is rewritten; the quiz proofs that quote the first line of the body
   hold (the line is where it was), and one proof now quotes the statement itself.
2. **D2 / F2: BUILT.** Ruling 3's width is kept, and `ase::ui::pd_finish` takes the short form
   of a plot that is not made down where it draws (one statement before its last `return 1`;
   issue 2236's own word is spared while its mark stands, as in `ase::ui::dp_finish`). Rows
   `W2236-9` (the closing reader's pc4 road). A trace added by hand: the Limit, as it was.
3. **D1: BUILT, one call at one place**: in `ase::ui::campres_rerun`, right after the status
   word of a point that ran or was stopped: `catch {if {[ase::ui::viewaway_is $key]} {
   ase::ui::viewaway_short $key 1 }}`. NO ROW DRIVES IT: the suite has no campaign fixture at
   hand, so row `W2236-6 ...AND AFTER A Re-run Point HAS RUN` reads the statement in the proc's
   body, and the proof of the tip reads it too. The tip `selected-result-not-read-short-form`
   keeps its clause "(not at a Re-run Point)", which is whole now (both places say it at the
   point's start and after its end), with two proofs more.
4. **D3: NOT BUILT, as ruled.** One Limit line in issue 2236.
5. **F3: BUILT.** `ase::ui::plot_why_left` returns where the row's own note
   (`::wviewer::stnote($key)`) is neither empty nor the owed word. Rows `W2236-10` (the closing
   reader's pc1 B1 and B2: the note of `u`, the note of Keep Selected Only, its line said once
   in all) and the turned second half of `W2236-8 ...AFTER f`.
6. **F4: BUILT, two bindings.** The `<Leave>` binding's script in `ase::ui::plot_why` and the
   `<Motion>` binding's script in `wviewer::open` are made with `[string map {% %%} …]`. Row
   `W2236-11` (the closing reader's pc3 keys). `wviewer::open` holds four more bindings of that
   shape, LEFT: `<ButtonRelease>`, `<Configure>`, `<FocusIn>` and `<Destroy>` (named in `## Join`).
7. **F5: BUILT, the two statements are out** of `ase::ui::plot_why_left` (the label read and
   the write through `wviewer::status_noted`): every row holds without them. The `## Join`
   sentence names what the proc now leans on and the rows that are red if it moves.
8. **F6: PAPERS; the row through `ase::ui::camp_run`: NOT MADE** (no campaign fixture at hand
   in the suite: the `## Join` says that no row sees either run door's order). Issue 2236's
   "What it does now 3" and the `## Join` name both run doors; `## Cards` below; issue 2236's
   Open 5 to 10 hold the same cards; the look card's steps are in issue 2236's file; the words
   about issue 2188's sentence are the issue file's.
9. **F7: NOT BUILT, as ruled.** One Limit line in issue 2236.
10. **`test_rdw_window_1245` row HT5: LEFT**, not run by me.

### Rows added or turned, and how each was seen red

Display arm, on the code of the repair pass (`ase_window.repair.tcl` and the committed
`src/wave_viewer.tcl` in place for one run, both put back and `cmp`-checked;
`logs/prev_gui_test_sel_away_short_form_2236.log`: 7 red of 44):

| row | on the code of the repair pass |
|---|---|
| `W2236-6 ...A NOTICE OWED FOR THE RUN HAS THE LINE` | red: the line was the short form, the notice not shown |
| `W2236-6 ...AND AFTER A Re-run Point HAS RUN` | red (the body holds no such call) |
| `W2236-8 ...AFTER f` (second half turned) | red: the leave replaced the note of `u` |
| `W2236-9 A PLOT DIFFERENCE THAT DRAWS TAKES IT DOWN FROM BOTH PLACES` | red: the line kept `Nothing plotted: …`, the row said it again at the leave |
| `W2236-9 A PLOT DIFFERENCE THAT DRAWS NOTHING TAKES NOTHING DOWN` | green (pins) |
| `W2236-10 A NOTE SAID ON THE ROW AFTER THE WORD WENT UP STAYS …` | red |
| `W2236-10 ...AND THE NOTE OF Keep Selected Only` | red: the note replaced, the line said 2 times |
| `W2236-10 ...and once the note has gone by its own rule …` | green (pins) |
| `W2236-11 A PERCENT SIGN IN A SESSION'S KEY` | red for the three keys: no readout at a motion, no word at a leave |

### What I ran after the last change of the product code (logs `/home/analog/gbs15/R13/W/logs/lp_*`)

Every run: `sh /home/analog/gbs15/R13/ok_to_run.sh`, then `nice -n 15 ionice -c 3 env -u DISPLAY
TMPDIR=/home/analog/t13/w AUDIT_DISPLAY=private timeout 900 tests/headless/run_suites.sh …`
(the runner's own bound on the xschem start is shorter and inside), one suite at a time; the
runner prints the `TMPDIR` it sets. All `PASS` but the one self-skip.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_dp_noted_noise_agrees_2210` | 3 | 25 | 25 |
| `test_short_forms_go_at_run_start_2211` | 2 | 9 | 9 |
| `test_sel_away_short_form_2236` | 6 | 44 | 44 |
| `test_noise_other_doors_2148` | 1 | 33 | 33 |
| `test_plot_selected_gone_2188` | 5 | 45 | 45 |
| `test_ase_join_run_bars_forms_2188` | SKIP (its own: no X) | 29 | 29 |
| `test_reload_selected_gone_2139` | 14 | 41 | 41 |
| `test_noise_run_plots_2147` | 64 | 88 | 88 |
| `test_results_select_is_logged_2120` | 8 | 8 | 12 |
| `test_wave_axis_undo_and_follow_1971` | 30 | 68 | 68 |
| `test_wave_overlay_latest_1780` | 167 | 801 | 801 |
| `test_wave_keep_selected_2161` | 7 | 84 | 90 |
| `test_ase_replace_keeps_1765` (names `ase::ui::pd_finish`) | 78 | 274 | 274 |
| `test_ase_saved_results_1705` (names it) | 79 | 92 | 92 |
| `test_wave_follow_at_reload_1987` (names it) | 5 | 36 | 36 |
| `test_wave_grid` (names it) | 524 | 781 | 781 |
| `test_wave_made_strip_x_2027` (names it) | 9 | 22 | 22 |
| `test_wave_other_doors_no_curve_2064` (names it) | 6 | 50 | 50 |
| `test_wave_undo_row_rule_2086` (names it) | 4 | 51 | 51 |
| `test_ase_plot_difference_1727` (the Plot Difference's own) | 53 | 209 | 211 |
| `test_startup_quiz` | 684 | 769 | not asked |

### The user's form on the last pass's code (the start line, their settings, openbox, 1366x768; real runs)

- A REAL `Re-run Point` (`reh/sc/RC2.tcl`, my copy of the closing reader's probe; record
  `reh/logs/RC2l1366.txt`, step 6): with the short form up, right after the status became
  `Running` both places say it; right after the status word that ends the point the line is
  down for that moment; AFTER the `Re-run Point` the line over the ASE-L status bar reads
  `Selected result not read; see the Command window` again and the Waveforms row says it; the
  mark 1. Step 4, a real campaign: both clear. Step 7, a plain run: both clear.
- The look card with the real pointer (`reh/sc/R2.tcl`, record `reh/logs/R2l1366.txt`, steps 5
  to 7): the words after Ctrl-R; the pointer's place on the plot; the words again with the
  pointer on the status row, after a wheel notch and after the key `f`: as before the two
  statements went out of `ase::ui::plot_why_left`.
- NOT typed at 1920x1080 in this pass, and no notice with a real cause (a stand-in in the row).

Also run, display arm, because `ase::ui::campres_rerun` gained a call: the twelve suites that
drive a `Re-run Point` (`logs/lpc_gui_verdicts.txt`): 12 `PASS`, 397 checks. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
/home/analog/gbs15/R13/check_lists.tcl /home/analog/g13w`: hcases 480, dcases 445, no entry
twice, the quiz complete with 487 questions, no stray entry.

### About the last pass's runs

- Every start behind the guard, one process tree at a time (three batches of suites ran in the
  background, one after another, while I wrote papers and made counted waits; nothing was
  started beside them). No build. No `kill`, no signal. Nothing timed out. The guard never made
  me wait.
- `/tmp/Xschem.log*` (read only): the newest file `12 04:53:52` (`Xschem.log.8`) before my
  first start and after my last. Suites ran with `TMPDIR=/home/analog/t13/w` (empty at the
  end); the two rehearsals with that and `--logdir /home/analog/gbs15/R13/W/reh/xlogs`.
- `/tmp/xschem_emergencysave_*` and `/tmp/xschem_web_*`: I removed none and looked at none;
  some on the machine are of my starts and the names do not tell them apart.
- LEFT IN PLACE (mine, no `rm`): two more rehearsal homes,
  `/home/analog/gbs15/R13/W/reh/home.RC2l1366` and `home.R2l1366`, beside the four of the
  repair pass.
- `src/ase_window.tcl` and `src/wave_viewer.tcl` were replaced for ONE suite run by the code
  of the repair pass (the rows' reds) and put back, `cmp` after against the kept copies.
- After the last suite runs one COMMENT of `ase::ui::dp_finish` was reworded (it named the
  user); the quiz and my three suites were run once more after it (below).
- Autosave files (`*~.sch`, `*~.sym`, `.scratch` left out) in `/home/analog/g13w`: 0 at the
  start and 0 at the end. `git status --porcelain`: 14 lines (7 changed, 7 new):
  `src/wave_viewer.tcl` is the new one.

## Cards

The choices of the repair pass and of the last pass that no card of the batch's page asked.
The same six are Open 5 to 10 of issue 2236.

- **W-D2. Asked:** which words on the Waveforms row come back when the pointer leaves the plot.
  **Chosen:** every short form the row carries while its record stands (`Nothing plotted: …`
  too), and a Plot Difference that draws takes that word down. **Other options:** issue 2236's
  word alone; or as chosen, and a trace added by hand takes the word down too. **To undo:** the
  test of `ase::ui::viewaway_short_is` in `ase::ui::plot_why_left` made a condition of the whole
  proc; the statement in `ase::ui::pd_finish` can stay.
- **W-D3. Asked:** does a window that comes in front of a resting pointer, a menu or a grab
  count as leaving. **Chosen:** yes, nothing built against it (a Limit). **Other option:** only
  a pointer that moved off the plot. **To undo:** nothing to undo.
- **W-D1. Asked:** what the ASE-L window says after a `Re-run Point` has run while the result
  is still not read. **Chosen:** the short form over the status bar again. **Other option:**
  the line goes with the status word and the Waveforms row alone says it. **To undo:** the one
  call in `ase::ui::campres_rerun` taken out.
- **W-F1. Asked:** who has the line over the status bar while a `Re-run Point` runs, a notice
  owed for the run or the short form. **Chosen:** the notice; the Waveforms row says the short
  form. **Other option:** the short form. **To undo:** the statement in `ase::ui::set_status`
  moved above `ase::ui::nocards_show`.
- **W-F3. Asked:** a note of the row's own against the owed word at a leave. **Chosen:** the
  note stays until its own rule takes it. **Other option:** the owed word first. **To undo:**
  the second `return` of `ase::ui::plot_why_left` taken out.
- **W-T2148. Asked:** row `T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS TRACES` of issue 2148's
  suite. **Chosen:** turned to say both halves. **Other option:** the row as it was, with W-D2's
  first other option. **To undo:** the row's last element and its `event generate` taken out.


## The driver's own check (after the last pass), 12:16 on 12 December

Read by the driver: the last pass's diff (`ase::ui::set_status`, the end of `ase::ui::pd_finish`,
`ase::ui::plot_why` and its `<Leave>` binding, `ase::ui::plot_why_left`, the one call in
`ase::ui::campres_rerun`, the `<Motion>` binding in `wviewer::open`, the two tips' proofs). Tcl only:
nothing to build.
Run by the driver in this copy, one start at a time, each on the `--nogui` arm, a private display and
`--logdir`, with a temp folder of its own: the item's three suites (`test_sel_away_short_form_2236`,
`test_short_forms_go_at_run_start_2211`, `test_dp_noted_noise_agrees_2210`), the suite it changed
(`test_noise_other_doors_2148`), the family of the plot doors and the saved results
(`test_plot_selected_gone_2188`, `test_ase_join_run_bars_forms_2188`, `test_reload_selected_gone_2139`,
`test_noise_run_plots_2147`, `test_results_select_is_logged_2120`, `test_ase_saved_results_1705`,
`test_ase_plot_difference_1727`, `test_ase_window`), the viewer's suites on the item's road
(`test_wave_axis_undo_and_follow_1971`, `test_wave_overlay_latest_1780`, `test_wave_keep_selected_2161`,
`test_ase_replace_keeps_1765`, `test_wave_follow_at_reload_1987`, `test_wave_grid`,
`test_wave_made_strip_x_2027`, `test_wave_other_doors_no_curve_2064`, `test_wave_undo_row_rule_2086`), the
`Re-run Point` family (`test_ase_campaign_rerun_running_dash_1985`, `test_ase_rerun_point_keeps_rows_2017`,
`test_ase_rerun_point_bench_words_2018`, `test_ase_rerun_point_empty_folder_2016`,
`test_ase_campres_above_form_after_point_2087`, `test_ase_campres_dash_count_2135`) and the fences
(`test_selflog_grep_guard`, `test_startup_quiz`, `test_issue_stamp`, `test_no_untitled_litter`,
`test_home_isolation`, `test_registered_banner_1626`). Every run said PASS except one:
`test_ase_join_run_bars_forms_2188` skips itself on the `--nogui` arm (it needs the ASE-L window and its
forms; it passes on the two display arms). The stamp check said ok; the lists hold no stray entry. No
session log was written outside the temp folder and no autosave file was left in the copy.
Not run by the driver: the whole regression (it runs once, in the merge copy, before the landing); a
rehearsal in the user's form, `Re-run Point` among it (it follows the landing).
