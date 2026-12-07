# R5-F — fix receipt: an open Campaign form follows the analyses; the Scatter's axis labels whole; Export for Optimizer and two more entries say a failure in the session window (issue 1940)

Item F of the fifth round. Copy `/home/analog/g5f` at `69c1848f5`, nothing committed. Probes,
logs and pictures: `/home/analog/gbs15/R5/F/` (`look/` the user's form, `logs/` the suites,
`base_src/` the unrepaired Tcl as a share directory). Started 23:27 MST on 6 December 2026,
handed back 00:05 MST on 7 December 2026.

## READ THIS FIRST: four things the driver or the user must know

> Note of 7 December 2026, sixth pass: this section and the sections down to "Second pass" are the first pass as handed back at 00:05. What they say of the status word, of the lifts and of the Open list was changed by passes two to six: read "Sixth pass" for the rule as it stands. The issue file's Open list has eleven entries now.

0. **For `Re-run Point` I built one thing the answer does not name.** The button is in
   the Campaign Results window, and the answer puts the sentence in the session window.
   On 1366x768 in the user's form the session window is wholly behind the Results window,
   the form and the schematic when the button is pressed with no point selected (picture
   `look/logs/m1366_C1_norow.png`, taken before this addition: nothing in view changes).
   A sentence said out of view breaks rule 3, so the sentence now ALSO takes the place of
   the line above the table of the Results window (`ase::ui::campres_refused`), until a
   point is selected or the window is next repainted; the window is no taller. It is
   listed under "Decisions that are the user's"; to take it out, replace the three calls
   of `ase::ui::campres_refused` in `ase::ui::campres_rerun` by `ase::ui::door_refused`
   and drop the binding of `<<TreeviewSelect>>` in `ase::ui::campaign_results`.
1. **The line of a failed Export can be behind the design's window.** Export for Optimizer
   first reaches the design (the step of issue 1933), and when another schematic window was
   the current one (the card's state, right after Load State) that step brings the design's
   window to the front. The sentence is then said in a session window that stands behind it
   where the two overlap. Measured in the user's form with the session window in front and
   holding the keyboard before the entry was invoked: on 1366x768 the design's window is on
   top afterwards and covers the line (`look/logs/q1366.txt`, line `E1`: `top of stack: .`,
   the line `in view=covered-by(.drw)`; brought to the front again it is in view, pictures
   `q1366_E1_export_crop.png` and `q1366_E1_export_front_crop.png`); on 1920x1080, where the
   two windows of the probe overlap less, the line is in view (`q1920.txt`).
   It is what Recreate does since issue 1933 (its Open 4). Not changed: raising the session
   window again is a behaviour nobody chose.
2. **A failure of these entries while a simulation of the session runs turns `Status:
   Running` into `Status: Error`** for as long as the sentence stands (`look/logs/q1366.txt`,
   lines `E2`). SECOND PASS: when the sentence is lifted while the run still goes, the
   status reads `Status: Running` again (it read `Ready`: the second reader's finding 1).
   Whether the refusal may turn `Running` into `Error` at all is the user's (issue file,
   Open 2).
3. **`COMMON.md` names a suite `test_ase_ckpt_settle_1776`; this copy has no file of that
   name** (nor one with `ckpt`, `settle` or `1776` in `tests/headless/`). Not run.

## What the user saw, and why

**A. The form.** No analysis enabled, the Campaign form open with an axis: the note says
`no analysis is enabled, so every shard would run nothing: enable one in Analyses > Choose…`
and `Run Campaign` is greyed; after Analyses > Choose…, `tran`, `Enable`, `OK` the form
still said so. Cause: the note and the refusals are asked of the bench as it is at the
asking (`ase::ui::camp_form_state` reads `ase::session_state`), but the one repaint of the
form (`ase::ui::camp_sync`) ran only from the form's own controls and from
`ase::ui::set_rundir`, which told the form by hand. Nothing else that writes the bench did.

**S. The Scatter.** The two labels of the Y axis read `6865` and `5525` for 1.16865 and
1.15525. Cause: `ase::ui::campres_scatter_draw` leaves `l = 44` pixels left of the picture
and writes the two labels right-aligned at `l - 3`; `ase::stat_fmt` gives six figures,
which are wider.

**E. The entries.** Tools > Export for Optimizer… that wrote nothing said why in the
Command window and left `Status: Ready`. Cause: `ase::ui::optexport` said both its
failures with `::ase::echo … error` alone; so did `ase::ui::campres_rerun` for a press
with no point selected and for the two refusals of the re-run, and `ase::ui::var_find`
for every sentence of a Find that could not be done.

## What changed

`src/ase_window.tcl`, **every proc changed, by full name**:

| proc | what |
|---|---|
| `ase::ui::session_changed` | one line: calls `ase::ui::camp_follow` (caught), after the Options sheet's line |
| `ase::ui::camp_follow` (new) | the open form's one repaint, `ase::ui::camp_sync`, when a form of that session is up; 0 otherwise |
| `ase::ui::campres_scatter_draw` | the left room is that of the wider Y label, never less than 44; the X labels kept apart; drawn for the width the window shows; notes that width and its rows |
| `ase::ui::campres_label_w` (new) | the width of a label in the pictures' font |
| `ase::ui::campres_scatter_room` (new) | the width of the Scatter's canvas that the window shows |
| `ase::ui::campres_scatter_fit` (new) | draws the Scatter again when the window shows less than the picture is wide |
| `ase::ui::campaign_results` | two lines: binds `ase::ui::campres_scatter_fit` to the window's `<Configure>` and `ase::ui::campres_unsay` to the table's `<<TreeviewSelect>>` |
| `ase::ui::optexport` | the refused directory and the failed export through `ase::ui::door_refused`; `ase::ui::door_done` on success |
| `ase::ui::campres_rerun` | three arms through `ase::ui::campres_refused`: no point selected, the runner's error, the re-run's refusal |
| `ase::ui::campres_refused` (new) | `ase::ui::door_refused`, and the sentence on the line above the table of the Results window |
| `ase::ui::campres_say`, `ase::ui::campres_unsay` (new) | put the sentence on that line; give the line back when it still shows the sentence |
| `ase::ui::var_find` | every sentence said with the `error` tag, and the raise, through `ase::ui::door_refused`; a refusal standing from before is taken down first; a Find that said no failure puts the status back |
| `ase::ui::status_why_up` (new) | the sentence that is up over the status bar, also before the window has drawn it |

Not changed: `ase::ui::door_refused`, `ase::ui::door_done`, `ase::ui::status_why`,
`ase::ui::camp_sync`, `ase::ui::camp_run`, `ase::ui::set_rundir` (its own call of
`camp_sync` is now a second one, harmless), and nothing in `src/ase.tcl`. No sentence of
the product was reworded.

Also: `src/startup_quiz_bank.tcl` (one question, `campaign-form-follows-analyses`, a myth;
the topic `ASE-L campaigns` now holds six, the most a topic may), `tests/run_regression.tcl`
(the suite in `dcases`, with its note), the suite and the issue file.

Why `ase::ui::status_why_up`: `ase::ui::status_why_text` answers only for a line that is
on screen (`winfo ismapped`), and Find reads the line a step of its own has just put up
before the window is drawn again. Seen as a red of row E5 on my first cut: for a design
the libraries do not have, Find's `could not reach the design window` wrote over the
step's sentence, which names the cure.

## Rows, and how each was seen red

`tests/headless/test_ase_campaign_form_follows_1940.tcl`, in `dcases` alone (every row
reads a form, a picture or the status line; with no display it prints one `skip:` line).
Red was seen by running the suite file on the unrepaired Tcl: `XSCHEM_SHAREDIR` pointing
at `base_src/` (links to the copy's `src/`, with `ase_window.tcl` and
`startup_quiz_bank.tcl` from `git show HEAD:`), log `logs/1940_gui_RED.txt`.

| row | what the user does and reads | on the code before |
|---|---|---|
| A1 | no analysis, the form open, an axis not stored, a Seed typed; a click on the Enable cell of the Analyses pane; the form | red: still the refusal, `Run Campaign` greyed |
| A2 | disabled again by the same click | holds on both (the form never left the refusal) |
| A3 | Analyses > Choose…, the Enable box, OK | red |
| A4 | the analysis deleted in the pane, one added | red |
| A5 | a state loaded with none enabled, then with one | red |
| A6 | the run directory taken away by a write of the bench and set again; Cancel; no form open | red (the refusal of the run directory did not come) |
| A7 | first pass: a change while the form's running flag was set by the row. REPLACED in the second pass by a row read from inside a campaign the form's own button starts (see "Second pass") | red |
| A8 | two sessions, each form open: each sees its own bench | red |
| S1 | the card's values on the Y axis: the four labels inside the picture | red: `{1.15525 0} {1.16865 0}` |
| S2 | values like `-1.16865e-12` on both axes, as it opens and at the window's smallest size | red: Y labels cut; at the smallest size the right X label outside the window too |
| S3 | a picture too narrow for both X labels (the suite answers for `ase::ui::campres_bounds` for this row) | red |
| S4 | short labels: the Y axis at 44 pixels | holds on both |
| S5 | the window made wider: the picture keeps its width until the next repaint | holds on both |
| S6 | made narrower again: the picture fits at once | red |
| S7 | six long-named measurements in a room of 1366x768 (the suite answers for the two room procs), opened anew, then smallest | red: the Y labels cut |
| E1 | Export into the run directory, then another directory | red: `Status: Ready`, no line |
| E2 | the card: `VBG` and `vbg`; the measurement renamed; Export again | red |
| E3 | the directory chooser cancelled: nothing said | holds on both |
| E4 | `Re-run Point` with no point (the session window and the line above the table, the window no taller), pressed twice, a point selected (the line is the run's again), pressed | red |
| E4b | the refusal on the line, then a repaint, then a click on a row | red |
| E5 | Find on a design the libraries do not have, twice; the design named again | red (the line stayed after the cure) |
| E6 | Find under a pick mode; the mode ended | red |

The rows about labels read each text of the canvas, its words and whether its box is
inside the canvas AND inside the window (the smallest window is narrower than the canvas).

## What was run

Each suite alone through `tests/headless/run_suites.sh` under `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private` (`family.sh`, `chain.sh`, `chain2.sh` in the probe folder; raw outputs
`logs/raw_<arm>_<suite>.txt`). The full regression was not run.

There were two rounds. The first (`chain.sh`, 23:51 to 23:59) ran the whole family on the code as it
was before `ase::ui::campres_refused` was added. The second (`chain2.sh`, after midnight) ran, on the
code as it is handed back, the new suite, its red run, and the part of the family that touches the
Campaign Results window and the quiz bank.

**The new suite on the code as handed back**: the display arm twice at 1920x1080, once with `AUDIT_SCREEN=1366x768x24`, and with no display (one `skip:` line, nothing checked):

```
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (22 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (22 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (22 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (0 checks)
```

On the code before (`logs/1940_gui_RED.txt`): `RESULT: 18 FAILED (4 passed)`.

**Second round, the family again where the last change reaches**, display arm then no display (`logs/last2_gui.txt`, `last2_nogui.txt`):

```
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (28 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (5 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (78 checks)
PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
```

**First round, with no display** (`logs/fam_nogui.txt`; then the quiz again after its text was shortened, and the two fences that read the registration lists):

```
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
FAIL | test_startup_quiz run 1/1 RESULT: 1 FAILED (342 passed)
PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (5 checks)
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (2 checks)
PASS | test_ase_campaign_1462 run 1/1 RESULT: ALL PASS (177 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (78 checks)
PASS | test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (3 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (184 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (72 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (89 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (38 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (0 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_suite_watchdog_1403 run 1/1 RESULT: ALL PASS (40 checks)
```

`test_startup_quiz` was red on my first cut (row A9: the explanation of the new question was longer than its budget of 420 characters); the text was shortened. `test_ase_ckpt_settle_1776`, which `COMMON.md` names, does not exist in this copy.

**First round, the display arm** (`logs/fam_gui.txt`), and `test_ase_find_var_1909` once more with an action log (`--logdir`), since its rows about the log are skipped without one:

```
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)
PASS | test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (296 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (28 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (408 checks)
PASS | test_ase_wheel_over_dropdown_1934 run 1/1 RESULT: ALL PASS (9 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (93 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (428 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (303 checks)
```

## In the user's form

Start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
from the copy, a throwaway HOME holding a copy of `~/.xschem` (without `simulations`),
`xvfb-run` with openbox, Tools > `Launch ASE-L`, Session > `Load State` `ngspice_state1`,
menus invoked, clicks and keys generated (`look/start.sh`, `look/p1.tcl`, `look/p2.tcl`,
`look/plib.tcl`; the method and the helpers are the second reader's of issue 1932). The
bench was given a run directory of the probe, `tran` to 20u and the look card's
measurement `vbg`. Logs `look/logs/n1920.txt`, `m1366.txt` (after the last change to the
Scatter; `n1366.txt` is the cut before it), `q1366.txt`, `q1920.txt`, `r1366.txt`,
`r1920.txt` (`Re-run Point`, after `ase::ui::campres_refused` was added); the code
before, `o1366.txt`. The copy of the settings (`home0/`) was removed at the end: to run
`look/start.sh` again, copy `~/.xschem` without `simulations` to
`/home/analog/gbs15/R5/F/home0/.xschem`.

| step | 1920x1080 | 1366x768 |
|---|---|---|
| no analysis, the form open, an axis added | refusal, `Run Campaign` greyed, form `943x444`, lower edge 464 | the same, lower edge 763 of 768 |
| Analyses > Choose…, `tran`, `Enable`, `OK` | no refusal, `Run Campaign` live, form `943x664`, buttons in view, lower edge 684 | the same; the form moved up to `+421+79`, lower edge 763 of 768, buttons in view |
| `tran` disabled, then enabled, by a click in the pane | refusal and greyed; then live | the same |
| Seed `500` typed, `op` enabled in the pane | the Seed field keeps `500`, the note says `seeded from 500` | the same |
| `Run Campaign`, `Results…` | Y labels `0.98589` and `0.969847` whole (x 15 to 88 and 4 to 88) | the same |
| X picked `vbg`, the window dragged to its smallest size (`342x584`) | the four labels whole inside the `326` pixels the window shows | the same |
| six long-named measurements, left open and opened anew (`1736x728`, `1342x690`), then smallest | the four labels whole | the same |
| `Re-run Point`, no point | `Status: Error`, `ase: select a point in the table first` in the session window; the same sentence on the line above the table of the Results window, one line, the window `778x728` as it was | the same in both windows, the Results window `778x690` as it was; the session window is behind the schematic there (`look/logs/r1366.txt`: `session window in view=covered-by(.drw)`), so the Results window's line is the one that is seen |
| a row clicked, `Re-run Point` | the line above the table is the run's again at the click; re-run, `Status: Ready`, line gone | the same |
| Tools > Export for Optimizer… | `Status: Error` and the card's sentence over the status bar, two lines (three in a window 620 wide), nothing written | the same |
| the measurement renamed, Export again | `ase: exported for optimizer to …`, `Status: Ready`, line gone, the files written | the same |
| Export into the run directory, then another | `Status: Error` with the sentence; then `Status: Ready` | the same |
| Outputs > To Be Saved > Select On Design, then Variables > Find in design | `Status: Error`, `ase: Find in design — Select On Design is picking on the design; end it with Esc, then ask again` | the same |
| Esc in the design's window, Find in design | the pick mode ends; Find answers, `Status: Ready`, line gone | the same (the Esc key was pressed in the 1366 run; the 1920 run ended the mode by its proc) |
| Session > Load State `ngspice_state1` behind the open form (`Discard unsaved edits of this session`, OK) | the form says the loaded bench's refusal (it names no run directory), `Run Campaign` greyed, the axis still in the table | the same |

Pictures: `look/logs/*_crop.png` (`n1920_B1_results`, `m1366_B5_six_smallest`,
`m1366_A1_form`, `q1366_E1_narrow`, `q1366_E1_export`, `q1366_E1_export_front`).

**The cures the sentences name, followed (rule 9):**
- `enable one in Analyses > Choose…`: followed by clicks; the form comes live.
- `rename one` (the Export's): the measurement renamed in the stored list, as Outputs >
  Measurements… stores it; I did not drive that dialog's fields. Export again writes.
- `choose another directory`: another directory answered; it writes. The directory chooser
  is the toolkit's own modal dialog; the probe answers for it.
- `select a point in the table first`: a click on a row, the button again; it re-runs.
- `end it with Esc, then ask again`: Esc pressed in the design's window with the keyboard
  there; the mode ends; Find again answers.
- `put its file back, or name the design in Setup > Design…` (row E5, fixture): the design
  named again in the state; Find answers and the line goes. Setup > Design… itself was not
  driven.

## What changed that nobody asked for

Measured against the code before (the same probe on `base_src`, `look/logs/o1366.txt`, and
the red run of the suite).

- **The open form changes its height when the bench changes behind it.** A refusal is one
  line, the notes of a campaign several: `943x444` to `943x664` on the user's bench, and on
  1366x768 the form is moved up to keep its buttons on the screen. Before, that happened
  only when a control of the form changed the note.
- **The form is repainted at every write of the bench while it is open**, also by its own
  `OK` and `Run Campaign` (one repaint more each) and by writes during a campaign. A
  repaint re-fills the axis table (the selected row is kept) and reads the netlist file.
- **The Scatter's picture is narrower by what the Y labels need** (left room 44 before, 89
  for `0.969847` on the user's bench).
- **A window made narrower draws the Scatter again at once; the Distribution is drawn
  again only at the next repaint, as before.** At the smallest size the Scatter is drawn
  for the 326 pixels the window shows; before it was drawn for the canvas (387) and cut.
- **After a drag narrower and back wide the Scatter is as wide as the window's last
  repaint drew it** (second pass). On my first cut it stayed as narrow as the narrowest
  the window had been (at `778` again after `342`: the picture ended at 309 of 746 pixels,
  before the change at 739) until the next repaint. A window made wider than at its last
  repaint keeps that repaint's picture, as before.
- **`Status: Error` where there was `Status: Ready`**, for each failure listed in the issue
  file, and the session window's panes are one to three lines shorter while the line
  stands (issue 1933, Open 1).
- **After one of these entries works, a status that was the green of the last run is the
  resting `Status: Ready`** (as `ase::ui::door_done` leaves it), when a line stood.
- **A Find that answers takes down the line of another entry's refusal.**
- **The line above the table of Campaign Results says the refusal of `Re-run Point`** in
  place of `The run written …`, until a point is selected or the window is repainted.
- **`Re-run Point` refused by the campaign's own checks** now also turns the status to
  Error. SECOND PASS: its sentence carries the cure (`ase::ui::camp_refusal_text`), and it
  is lifted in both windows when a write of the bench takes the cause away.
- **A click on a point of the Results table takes `select a point in the table first`
  off the session window too** (second pass), with the status back to its word.

## Decisions that are the user's

The issue file's Open list (ten after the second pass), and points 0 to 2 at the top of
this receipt. In short: the form after Load State keeps its axes (chosen; the other way fills
it anew or closes it); a failure during a run shows `Status: Error` (left as the mechanism
does it; the other way keeps `Running` and shows the line alone); `select a point in the
table first` as an Error (chosen by the answer; the other way greys the button); an answer
of Find clears another entry's line; the left X label moves left in a very narrow picture;
the Distribution is not drawn again on a resize; the line of a failed Export can be behind
the design's window the step raised (left; the other way raises the session window again);
the refusal of `Re-run Point` is also said in the Results window (added; the other way is
the session window alone).

## Neighbouring states tried (rule 10)

- Two sessions, each with its form open: each form follows its own bench (row A8).
- A run under way: the form keeps `Run Campaign` greyed and `Stop` live (row A7); a Find
  that fails during a real run (`q1366.txt`, E2).
- A state loaded behind the form: fixture (row A5) and the user's state (`m1366.txt`, D1).
- The axis editor open over the form: not tried.
- The Results window left open over a run and opened anew, one and six measurements, the
  smallest size, a window made wider and narrower (rows S2, S5 to S7; `m1366.txt`).
- `Re-run Point` with no point at the Results window's smallest size (`r1366.txt`,
  `r1920.txt`, last line): the sentence is one line there too.
- The Scatter with no numeric pair (`No statistic`): unchanged path, not driven.
- A design inside a block being edited: not tried (items of this round look after the
  trip).

## An older file (rule 11)

No stored or typed value is read differently: nothing of a state file, a session log or
the campaign's index is touched. The user's saved state `ngspice_state1` was loaded in
every probe.

## New defects met beside the item (not cured)

- **`Status: Ready` over a run that still goes** (REPAIRED in the second pass; it was
  mine, not a defect beside the item, and I had filed it here as "not driven"). The road
  the second reader drove: Netlist and Run, `Re-run Point` with no point, a Find that
  answers; the line I had added to `ase::ui::var_find` set the resting word. The same
  word was written by `ase::ui::door_done`, which my `ase::ui::optexport` calls.
- **The Distribution at the window's smallest size**: its Column picker is not shown and
  the numbers beside the picture are cut at the right (picture
  `look/logs/m1366_B5_six_smallest_crop.png`); so is the Y picker of the Scatter. Older
  (the third pass of issue 1932 set that smallest size).
- **The sentence of the Export does not say which pane holds `VBG`** (the card's option
  `look`, not chosen): on the user's bench the Measures tab shows `VBG` by Calculator and
  `vbg` by ngspice (picture `look/logs/q1366_E1_narrow_crop.png`).
- **The note's part about the seed reads the netlist on disk**, which is not a write of
  the bench: after Simulation > Netlist > Recreate, or an edit of the sheet, an open form
  keeps that part until its next repaint. Read in `ase::ui::camp_notes`; not driven.

## What is left

- The busy refusals of Export for Optimizer and `Re-run Point` (`ase::run_refuse`) and the
  two `Stop` entries with nothing running are as they were (issue file, Limits).
- Of the many other places in `src/ase_window.tcl` that say an error in the Command window
  alone, only the three entries the card names were visited.

## Files (`git status --short`)

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1940-an-open-campaign-form-follows-the-analyses-the-scatter-shows-its-axis-labels-whole-and-export-for-optimizer-says-a-failure-in-the-session-window.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R5-F-fix.md
?? tests/headless/test_ase_campaign_form_follows_1940.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I got it; it is not mine.

## Second pass (7 December 2026, 00:34 to 00:50 MST)

> Note of 7 December 2026, sixth pass: the Open numbers of this section are those of the list after this pass. Today Open 2 and 3 are still 2 and 3; its 7, 8, 9 and 10 are 6, 7, 8 and 9. "`Status: Ready` otherwise" for a lifted sentence was changed by the third pass (the bar gets back what it showed).

The second reader's report `/home/analog/gbs15/driver/verify5_F.md`: no HIGH, three MEDIUM,
three LOW. Its probe `v2.tcl` was copied to `second/` (paths changed, nothing written in
the reader's folder) and run on the code as it stood: `second/logs/v2now.txt` shows the
three (`c7` and `c8`: `Status: Ready` with the run's file still busy; `s4`: the picture
ends at x=309 of a canvas 746 wide; `a4` and `a6`: the sentence with no cure, standing
after the analysis was enabled again). The same probe after the repair:
`second/logs/v2fix.txt`: `a4`: `ase: no analysis is enabled, so every shard would run nothing: enable one in Analyses > Choose…` over the status bar and above the table (two lines there at `778`, three at `342`, the window no taller); `a6`: the analysis enabled again, the line above the table is the run's and the session window reads `Status: Ready` with no line; `s4`: the picture ends at x=739 again; `c7` and `c8`: `Status: Running` after the Find, the run's file still busy; `c11`: the run ended by itself, `Status: Ready`. The settings copy `home0/` was removed again.

**Every proc changed in this pass** (`src/ase_window.tcl`; nothing else of the product):

| proc | what |
|---|---|
| `ase::ui::status_resting` (new) | the word the status goes back to when a sentence is lifted: `running` while the session's own run (`run_id`, set by `ase::ui::run_started`, cleared by `ase::ui::run_finished`) or a campaign of its form (`ase::ui::campres_running`) is under way, else `idle` |
| `ase::ui::door_done` | one word: `ase::ui::set_status … [ase::ui::status_resting …]` where it wrote `idle`. A proc of issue 1933, not touched in my first pass; item C does not change it (read in `/home/analog/g5c`) |
| `ase::ui::var_find` | the lift after a Find that said no failure writes `ase::ui::status_resting`, not `idle` |
| `ase::ui::campres_scatter_draw` | a fourth, optional argument `width` (given by `ase::ui::campres_scatter_fit` alone); a repaint notes the width it drew for (`dlg(<key>,campres,scrw)`) |
| `ase::ui::campres_scatter_fit` | draws again whenever the room, capped at the last repaint's width, differs from the width drawn: narrower at once, and back up to the repaint's width |
| `ase::ui::campres_refused` | takes the kind of the cause (`norow`, `check` with the refusal's id, `raise`) and remembers the refusal |
| `ase::ui::campres_lift` (new) | lifts a remembered refusal of `Re-run Point` in both windows when its cause is gone |
| `ase::ui::campres_picked` (new) | the table's selection: `ase::ui::campres_lift`, then `ase::ui::campres_unsay` |
| `ase::ui::campres_rerun` | the three calls of `ase::ui::campres_refused` name their kind; the refusal of the campaign's checks is said through `ase::ui::camp_refusal_text` |
| `ase::ui::campaign_results` | the table's `<<TreeviewSelect>>` now calls `ase::ui::campres_picked` |
| `ase::ui::session_changed` | one more line: `ase::ui::campres_lift` (caught) |

Not changed in this pass: `ase::ui::optexport`, `ase::ui::camp_follow`,
`ase::ui::campres_label_w`, `ase::ui::campres_scatter_room`, `ase::ui::campres_say`,
`ase::ui::campres_unsay`, `ase::ui::status_why_up`, `ase::ui::door_refused`, the quiz bank.
For the join with item C: C rewrites the top of `ase::ui::campres_rerun` and its
`catch {ase::campaign_rerun …}`; my lines there are the three `ase::ui::campres_refused`
calls (the no-point arm, the raise arm, the refused arm).

**Finding 1, every place of my change that writes the status word.**
- Up to `Error`: `ase::ui::door_refused`, called by `ase::ui::optexport` (twice),
  `ase::ui::campres_refused` and `ase::ui::var_find` (three places). Unchanged: Open 2.
- Back down: `ase::ui::door_done` (called by `ase::ui::optexport` on success, and by the
  entries of issue 1933), the last line of `ase::ui::var_find`, and the new
  `ase::ui::campres_lift`. All three now write `ase::ui::status_resting`.
- The other way round: a sentence said during a run is lifted by one of those three, or
  by the run's own end (`ase::ui::set_status` from `ase::ui::run_finished`); none writes
  `Ready` over a run any more. Item C's `ase::ui::camp_busy_lift` writes `idle`, for its
  own sentence only.
- Under a CAMPAIGN (CORRECTED in the third pass; I had written that nothing a hand can
  do lifts a sentence there, which is wrong): Find cannot be done (`the window is busy`)
  and `Re-run Point` is greyed, but Simulation > Netlist > Display and Recreate work and
  lift. Row A7 now lifts by Display, invoked in its menu.

**Finding 2.** The fit kept one width, that of the last draw, and only ever drew narrower.
It now keeps the width of the last repaint beside it and draws for the smaller of the room
and that width.

**Finding 3.** `ase: no analysis is enabled, so every shard would run nothing: enable one
in Analyses > Choose…` (run, row E7), in the Command window, over the status bar and above
the table. Followed: the analysis enabled by a click in the pane; both lines go, `Status:
Ready`. A write of the bench that leaves the cause (a variable's value) leaves it.

**What lifts each of the three entries' sentences** (also a table in the issue file):
- Export for Optimizer: Export asked again and it writes. Not the cure alone (the row
  renamed, the reader's point e): it stands until Export is asked again.
- `Re-run Point`, `select a point in the table first`: a click on a point, in both
  windows (new in this pass for the session window); the line above the table also at the
  window's next repaint. It is not lifted by a run of the session that ends (the reader's
  `c11`): no point is selected still.
- `Re-run Point`, a refusal of the campaign's checks: a write of the bench after which
  the checks no longer make that refusal, in both windows; the line above the table also
  at a click on a point or a repaint.
- `Re-run Point`, an error of the runner: the line above the table at a click or a
  repaint; nothing asks its cause again.
- Find in design: a Find that answers or finds. Not the cure alone (Esc ending the pick
  mode).
- Over the status bar, all of them: also any other entry that uses the line and then
  works, and a run or a campaign that starts or ends.

**Rows of this pass, each seen red on my code as it stood** (the first-pass
`ase_window.tcl` kept as the share directory `pass1_src/`; log
`logs/1940_pass2_RED_on_pass1.txt`, `RESULT: 5 FAILED (20 passed)`):

| row | what the designer does and reads | on the first pass |
|---|---|---|
| R1 | Netlist and Run by its own proc, the stand-in held by a file; `Re-run Point` with no point; a Find that answers; the refusal again and a click on a point; the file taken away | red: `Status: Ready` after the Find with the run under way; `Status: Error` kept after the click |
| A7 (replaces the row that set the flag by hand) | the form's `Run Campaign` button, the stand-in held at the first point; read from inside the run: the status, two clicks in the pane, a Find that fails, a Find for a variable the session has, the lift | red: `Status: Ready` at the lift |
| S8 | the Results window repainted, dragged to its smallest width, back and narrow again: where the picture ends, the labels | red: back wide the picture ended where the narrow one did |
| E7 | a point selected, the analysis disabled in the pane, `Re-run Point`; a variable's value changed; the analysis enabled | red: no cure in the sentence; both lines and `Status: Error` after the cure |
| E4 (changed) | after the click on a point the session window's sentence is gone too | red: it stood |

The stand-in of the suite can be held: it does not end while a file is there, and the row
takes the file away when it has read what it came for. No row waits a fixed time for a run.

**Runs after the last edit of the code** (`chain3.sh`; `logs/p2own_*.txt`, `p2fam_*.txt`):

The new suite, display arm twice at 1920x1080, once with `AUDIT_SCREEN=1366x768x24`, then with no display (its one `skip:` line):

```
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (0 checks)
```

With no display (`test_issue_stamp` last, after the last edit of the issue file):

```
PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (5 checks)
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (2 checks)
PASS | test_ase_campaign_1462 run 1/1 RESULT: ALL PASS (177 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (78 checks)
PASS | test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (3 checks)
PASS | test_ase_campaign_relative_include_1929 run 1/1 RESULT: ALL PASS (34 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (184 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (72 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (89 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (38 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (0 checks)
PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_suite_watchdog_1403 run 1/1 RESULT: ALL PASS (40 checks)
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
```

The display arm:

```
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)
PASS | test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_campaign_1462 run 1/1 RESULT: ALL PASS (177 checks)
PASS | test_ase_campaign_relative_include_1929 run 1/1 RESULT: ALL PASS (38 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (296 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (28 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (408 checks)
PASS | test_ase_wheel_over_dropdown_1934 run 1/1 RESULT: ALL PASS (9 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (93 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (428 checks)
```

The full regression was not run.

**Papers.** Issue file: Part S and Part E as they are after the repairs, a table of what
lifts each sentence, Open 2 put right, Limits (Find under a campaign), the Open list now
ten: the driver's five as the user's decisions (7 the Export's line behind the design's
window, 3 the line above the table and what it loses meanwhile, 8 the grown form over the
Analyses pane, 9 the Scatter wider than its last repaint, 10 the older kept axis). The
stamp says `open=10`.

**Left.** The reader's probe was run again at 1366x768 only. (Row A7's lift called
`ase::ui::door_done` itself in this pass; since the third pass it goes by Netlist >
Display.)

## Third pass (7 December 2026, 01:11 to 01:29 MST)

> Note of 7 December 2026, sixth pass: two statements of this section no longer hold. "Over a sentence of ANOTHER entry nothing is noted … the lift is that family's": since the fourth pass the line under the sentence is noted and put back, and since the fifth these entries never lift another entry's sentence. "The netlist's sentence does not come back … It is Open 12": that entry was a defect, repaired in the fourth pass, and is in no Open list. Its "Open 11" (an entry of issue 1933 after a failed run) is Open 10 today.

The reader's second look (`verify5_F.md`, "Second look"): findings 1 to 3 hold; two new
MEDIUM (A, B) and two LOW (C, D), all in what my second pass added.

**Reproduced first on my code as it stood** (the second-pass `ase_window.tcl` kept as
`pass2_src/`): the reader's `w3.tcl` and `w1.tcl`, copied to `third/`, in the user's form
at 1366x768: `third/logs/w3pass2.txt` lines `k3` to `k6` (the line above the table reads
`ase: no analysis is enabled, …` with the session window at `Status: Ready` and stays
after clicks on points), `third/logs/w1pass2.txt` lines `S2` and `F2` (`'Status: Ready'
(#f2f2f2)` after the click, over a run that was stopped or had failed). And the new rows
on that code: `logs/1940_pass3_RED_on_pass2.txt`, `RESULT: 6 FAILED (27 passed)`.

**A. Repaired.** `ase::ui::campres_say` kept the text it found on the line as "what the
line said"; over a refusal that was the earlier refusal. Nothing is kept now but the
sentence on the line; `ase::ui::campres_unsay` writes the window's own line as the window
writes it (`ase::ui::campres_run_line` over the rows of the last repaint). A refusal over
a refusal replaces it.

**B. Repaired.** A sentence of the three entries notes the status word and its colour
when it goes up and gets them back when it is lifted; a run that starts or ends meanwhile
takes the sentence down itself (`ase::ui::set_status` always does), so a sentence that
still stands has what was noted still true. A sentence said over another of these
entries' sentences inherits what was noted for the first. Over a sentence of ANOTHER
entry (issue 1933's) nothing is noted, the bar showing that sentence's `Error`, and the
lift is that family's: `Running` under a run, else the resting `Ready`, which is what the
code before did after a failed run. That is now Open 11 of the issue file, as seen on
both trees; row B3 holds it.

**C. Corrected** in this receipt (second pass, "Finding 1") and in the issue file
(Limits). Row A7 lifts by Simulation > Netlist > Display invoked in its menu while the
stand-in is held (no race), not by calling `ase::ui::door_done`.

**Every proc changed in this pass** (`src/ase_window.tcl`):

| proc | what |
|---|---|
| `ase::ui::entry_refused` (new) | `ase::ui::door_refused`, with the status word and colour noted first (`statwas(<key>)`); passes them on over a sentence of these entries; notes nothing over another entry's sentence |
| `ase::ui::status_mine` (new) | is the sentence over the status bar one of these entries', with what the bar showed known |
| `ase::ui::status_back` (new) | takes that sentence down and puts the word and colour back |
| `ase::ui::door_done` | asks `ase::ui::status_back` first; otherwise as in the second pass |
| `ase::ui::optexport` | its two refusals through `ase::ui::entry_refused` |
| `ase::ui::campres_refused` | through `ase::ui::entry_refused` |
| `ase::ui::campres_lift` | `ase::ui::status_back` first; the family's word where nothing was noted |
| `ase::ui::var_find` | its failures through `ase::ui::entry_refused` (with the chain when it took a sentence of these entries down itself); the lift through `ase::ui::status_back` |
| `ase::ui::campres_say`, `ase::ui::campres_unsay` | keep the sentence on the line only; the line comes back as the window writes it |

Not changed in this pass: `ase::ui::status_resting`, `ase::ui::campres_rerun`,
`ase::ui::campaign_results`, `ase::ui::session_changed`, the Scatter's procs,
`ase::ui::camp_follow`, `ase::ui::door_refused`.

**Rows of this pass** (the suite now has 33 checks):

| row | what is done and read | on the second pass |
|---|---|---|
| E8 | a point selected; no analysis, the button; the run directory taken away; the button; the run directory set; the analysis enabled; the other point clicked. The status, the line over the bar and the line above the table after each | red: `no analysis is enabled` back above the table and staying |
| E8b | the other order (the checks name the run directory first, so the sentence is the same twice), then each cured in turn | red |
| E9 | `select a point` after a refusal of the checks, lifted; then the other way round | red: the earlier refusal back above the table |
| B1 | nothing run yet: a Find that fails, a Find that answers; word and colour | holds on both |
| B2 | after a run that ended well: no point, a click; an Export refused, one that writes | red: the resting grey where the green was |
| B3 | after a run that failed (the stand-in exits 1): no point and a click; a Find that fails and one that answers; an Export refused and one that writes; then an entry of issue 1933 and Netlist > Display | red: `Ready` where `Error` was |
| B4 | after a run stopped with Simulation > Stop (its own proc) | red |
| B5 | a run under way: orange `Running` back, then the run's green `Ready` | holds on both |
| A7 | the lift by Netlist > Display | holds on both |

**In the user's form, what the reader had not driven** (`third/x1.tcl`, log
`third/logs/x1.txt`, 1366x768): G, a lift after a green run: the run ended `'Status: Ready' (Green)`; a Find that fails, `'Status: Error' (red)` with its sentence; a Find that answers, `'Status: Ready' (Green)` and no line; an Export refused and then one that writes, Green again. W, two session windows (the bench's and `sky130_tests_ase/LACG/ngspice_state1` opened beside it): a Find that fails in each, both `Error` with the sentence; a Find that answers in the first: the first `'Status: Ready' (Green)`, the second still `'Status: Error' (red)` with its sentence. N, a netlist error's line (the run directory made read-only, Netlist > Recreate): `Status: Error` and the line `error deleting "<run directory>/tb_bandgap.spice": permission denied`; a Find that fails over it: Find's sentence; a Find that answers: `'Status: Ready'` in the resting colour and no line. The netlist's sentence does not come back and the green the bar showed before it is not put back: nothing is noted over another entry's sentence. Before this issue the netlist's sentence stood through both Finds. It is Open 12 of the issue file. (Older, issue 1933's door: that line is a bare Tcl error, with no `ase:` and no cure.)

The reader's two probes again on the repaired code (`third/logs/w3fix.txt`,
`w1fix.txt`): `k3` to `k7`: with the run directory set again the session window reads `Status: Ready` with no line and the line above the table is `The run written …: 2 of 2 points ran, 0 failed.`, also after clicks on points and with the analysis enabled; `e3`: a click on a point under an Export's refusal leaves the Export's sentence. `S2` and `F2`: `'Status: Error' (red)` after the click, over the stopped and the failed run; `F5`: an entry of issue 1933 and Netlist > Display after a failed run read `'Status: Ready' (#f2f2f2)`, as on the code before; `R2`, `C2`, `C4`: `Running` in orange under a run and under a campaign.

**Runs after the last edit of the code** (`chain4.sh`; `logs/p3own_*.txt`, `p3fam_*.txt`):

The new suite: the display arm at 1920x1080, with `AUDIT_SCREEN=1366x768x24`, and with no display (its one `skip:` line):

```
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (33 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (33 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (0 checks)
```

The display arm (`test_ase_recreate_own_window_1933` first; the last four are the other suites that read the status word):

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)
PASS | test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (296 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (28 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (408 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (93 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (428 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (83 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (172 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (161 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (295 checks)
```

With no display (`test_issue_stamp` last, after the last edit of the issue file):

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (2 checks)
PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (5 checks)
PASS | test_ase_campaign_1462 run 1/1 RESULT: ALL PASS (177 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (78 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (184 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (72 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (89 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (38 checks)
PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_suite_watchdog_1403 run 1/1 RESULT: ALL PASS (40 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (64 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (31 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (131 checks)
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The full regression was not run.

**Open.** Open 11 (an entry of issue 1933 after a failed run) of the issue file, with
the ten before it. (What I had listed as Open 12, a sentence of these entries over
another entry's, was not a decision but a defect of mine: repaired in the fourth pass.) Not done: the reader's probes and mine were run at 1366x768 only in this
pass; the runner's error arm of `Re-run Point` is still not driven.

## Fourth pass (7 December 2026, 01:30 to 01:38 MST)

> Note of 7 December 2026, sixth pass: "an Export that writes … else `ase::ui::door_done`" was changed by the fifth pass (`ase::ui::entry_done` lifts only a sentence of these entries). The entry this section puts in as Open 12 (Recreate's bare Tcl error) is Open 11 today.

**What it repairs.** My own drive in the third pass (`third/logs/x1.txt`, lines `N0` to
`N2`): Simulation > Netlist > Recreate into a run directory that cannot be written
(`Status: Error`, the netlist's sentence over the bar); a Find that fails over it; a Find
that answers: the resting `Status: Ready` and no line. The code before this issue kept
the netlist's sentence and its `Error` through both Finds. I had filed it as a decision
(Open 12); it is the rule of finding B applied to the line as well as the word, and it
told the user the bench was ready when its last netlist had failed.

**The rule now.** A sentence of the three entries that goes up notes the word, its colour
AND the line that stood over the status bar, and its lift puts all three back: by a click
on a point (`ase::ui::campres_lift`), a Find that answers (`ase::ui::var_find`), an
Export that writes (`ase::ui::entry_done`). One of these sentences over another of them
passes on what stood before the first. What ends that:
- a run that starts or ends (`ase::ui::set_status` takes the sentence down; what the run
  wrote stands);
- an entry of issue 1933 that works while the sentence stands (`ase::ui::door_done`:
  Recreate, Display, the highlight, a re-run that has netlisted). With no line noted
  under the sentence it puts the word and colour back as in the third pass; with
  another entry's line noted it does NOT bring that line back and lifts as it did before
  this issue (the resting `Ready`, or `Running`): a netlist error's sentence must not
  return over a netlist a Recreate has just written (row X4).

**Every proc changed in this pass** (`src/ase_window.tcl`):

| proc | what |
|---|---|
| `ase::ui::entry_refused` | notes the line that stands over the bar with the word and the colour; a fourth, optional argument `under` for the caller that has just taken that line down itself |
| `ase::ui::status_back` | puts the noted line back too |
| `ase::ui::entry_done` (new) | an entry of this issue has worked: `ase::ui::status_back`, else `ase::ui::door_done` |
| `ase::ui::door_done` | a sentence of these entries with another entry's line noted under it is lifted the family's way, the note dropped |
| `ase::ui::optexport` | its success calls `ase::ui::entry_done` where it called `ase::ui::door_done` |
| `ase::ui::var_find` | hands the line it took down to `ase::ui::entry_refused` |

Not changed in this pass: `ase::ui::campres_rerun` (its `ase::ui::door_done` after the
netlist stays: a re-run that has netlisted is an entry that wrote a netlist),
`ase::ui::campres_lift`, `ase::ui::campres_refused`, `ase::ui::status_mine`,
`ase::ui::status_resting`.

**Rows** (the suite now has 37 checks), red on the third pass's code (kept as
`pass3_src/`; `logs/1940_pass4_RED_on_pass3.txt`, `RESULT: 3 FAILED (34 passed)`):

| row | what is done and read (word, colour, line after each step) | on the third pass |
|---|---|---|
| X1 | the run directory made read-only, Recreate; a Find that fails; a Find that answers | red: `{Status: Ready} #f2f2f2`, no line |
| X2 | over the netlist's sentence: an Export refused for its directory, an Export that writes | red |
| X3 | over it: `Re-run Point` with no point, a click on a point; the line above the table too | red |
| X4 | the directory writable, a Recreate that works, then a refusal and its lift; the netlist failing again, a Find that fails over it, a Recreate that works, a refusal and its lift | holds on both: the old sentence stays away |

**In the user's form** (`third/x1.tcl` again on the repaired code, log
`third/logs/x1fix.txt`, 1366x768): `N0`: Recreate into the read-only run directory, `'Status: Error' (red)` and the line `error deleting "<run directory>/tb_bandgap.spice": permission denied`; `N1`: a Find that fails over it, Find's sentence; `N2`: a Find that answers, `'Status: Error' (red)` and the netlist's line again (it read `'Status: Ready' (#f2f2f2)` with no line). `G0` to `G4` (a lift after a green run) and `W1`, `W2` (two session windows) read as in the third pass. The settings copy `home0/` was removed again.

**Runs after the last edit of the code** (`chain5.sh`; `logs/p4own_*.txt`, `p4fam_*.txt`):

The new suite: the display arm at 1920x1080, with `AUDIT_SCREEN=1366x768x24`, and with no display (its one `skip:` line):

```
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (37 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (37 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (0 checks)
```

`test_ase_recreate_own_window_1933` and the suites that read the status word, the display arm:

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (83 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (172 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (161 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (295 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (296 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
```

The same with no display, then the quiz and `test_issue_stamp` (after the last edit of the issue file):

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (2 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (64 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (31 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (131 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (184 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The rest of the family was last run in the third pass; the full regression was not run.

**Papers.** Issue file: the Open list is twelve still. The decision I had put as Open 12
is gone (repaired); in its place, as the driver asked, the older refusal of Recreate
that is a bare Tcl error (`error deleting "…": permission denied`), as seen. Part E says
that the line comes back with the word and the colour, and when it does not.

## Fifth pass (7 December 2026, 01:39 to 01:48 MST)

> Note of 7 December 2026, sixth pass: the Open numbers of this section are today's. Its row Y4 used Find's `select a variable … first` as "a refusal of issue 1933's own"; since the sixth pass that sentence is Find's own, and Y4 uses Session > Design Window's.

**What it repairs.** What I had left as Open 4 of the issue file: a Find that answers
directly over ANOTHER entry's sentence, with none of these entries' in between, took that
sentence down, and so did an Export that wrote (through `ase::ui::door_done`). Before this
issue neither wrote the status bar: a netlist error's sentence and its `Error` stood
through a Find that answered. It is the fourth pass's defect by the shorter road, not a
decision.

**The rule now.** Find in design, Export for Optimizer and the refusals of `Re-run Point`
lift only a sentence of their own. With none of theirs standing, a Find that answers, an
Export that writes and a click on a point leave the word, the colour and the line exactly
as they are. Issue 1933's own entries lift as before (`ase::ui::door_done`, as the fourth
pass left it), and so does the `ase::ui::door_done` of `Re-run Point` after its netlist
(the driver's confirmation). The sentence the step into the design says during a Find
(`ase: cannot find the schematic of this session's design …`) counts as that Find's own
and is noted as such, so the Find that answers after the cure still lifts it (row E5).

**Every proc changed in this pass** (`src/ase_window.tcl`):

| proc | what |
|---|---|
| `ase::ui::entry_done` | `ase::ui::status_back` and nothing else (it fell back to `ase::ui::door_done`) |
| `ase::ui::var_find` | reads the word and colour before it starts; a step's sentence is noted as its own with what stood before; a Find that answers over another entry's sentence puts that sentence back as it stood (it lifted it the family's way) |

Not changed in this pass: `ase::ui::door_done`, `ase::ui::campres_lift` (it acts only on
its own sentence already), `ase::ui::optexport` (its success calls
`ase::ui::entry_done` since the fourth pass), `ase::ui::campres_rerun`.

**Rows** (the suite now has 41 checks), on the fourth pass's code kept as `pass4_src/`
(`logs/1940_pass5_RED_on_pass4.txt`, `RESULT: 3 FAILED (38 passed)`):

| row | what is done and read (word, colour, line) | on the fourth pass |
|---|---|---|
| Y1 | a netlist that cannot be written, then a Find that answers | red: lifted |
| Y2 | then an Export that writes, and a click on a point | red |
| Y3 | after a run that failed (no sentence): a Find that answers, an Export that writes, a click | holds on both: with no sentence nothing was written before either |
| Y4 | a refusal of issue 1933's own on the line (Find with no variable selected): the same three | red |

**Runs after the last edit of the code** (`chain6.sh`; `logs/p5own_*.txt`, `p5fam_*.txt`):

The new suite: the display arm at 1920x1080, with `AUDIT_SCREEN=1366x768x24`, and with no display (its one `skip:` line):

```
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (41 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (41 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (0 checks)
```

The display arm: `test_ase_recreate_own_window_1933`, the four suites that read the status word, then the rest of the family:

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (83 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (172 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (161 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (295 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (296 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)
PASS | test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)
PASS | test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
PASS | test_ase_form_buttons_in_view_1925 run 1/1 RESULT: ALL PASS (28 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (408 checks)
PASS | test_ase_real_sim_1920 run 1/1 RESULT: ALL PASS (93 checks)
```

With no display: the same five, `test_ase_find_var_1909`, the quiz, the fences, and `test_issue_stamp` last (after the last edit of the issue file):

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (2 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (64 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (31 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (131 checks)
PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (184 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_suite_watchdog_1403 run 1/1 RESULT: ALL PASS (40 checks)
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The full regression was not run.

**Papers.** Issue file: Open 4 is out and the entries after it are renumbered, so the
Open list is eleven (`open=11`): what the earlier sections of this receipt call Open 5 to
12 are now 4 to 11. Part E says that these entries lift only their own sentence. The
user's form was not driven again in this pass.

## Sixth pass (7 December 2026, 02:13 to 02:22 MST)

The reader's third look: A to D hold; one MEDIUM at the edge of the fifth pass's rule, and
LOW 2 (papers), LOW 3 (colour), LOW 4 (rows).

**Reproduced first** on the fifth-pass code (`pass5_src/`), the reader's `x4.tcl` and
`x3.tcl` copied to `sixth/`, the user's form at 1366x768: `sixth/logs/x4pass5.txt`,
`O-find-novar` (`Error/red` with `select a variable …` after the Find that answers) and
`O-export-step` (`Error` with `cannot find the schematic …` after the Export that wrote
six files); `sixth/logs/x3pass5.txt`, `L-failed-run` (red put back after a Load State had
taken it off). And the new rows on that code: `logs/1940_pass6_RED_on_pass5.txt`,
`RESULT: 2 FAILED (42 passed)`. (A slip of mine against "one heavy process at a time":
that reproduction ran in the background while I ran the suite twice by hand, for about
a minute.)

**MEDIUM 1, repaired. The rule as it stands, for Find, Export and `Re-run Point` alike:**
an entry's own sentence is every sentence the entry itself put up, by whichever proc it
went up: through `ase::ui::entry_refused`, or through issue 1933's
`ase::ui::door_refused` called by the step into the design the entry made
(`ase::ui::route_design`; noted by `ase::ui::entry_own` where the step has just refused)
or by the step inside Find (noted in `ase::ui::var_find` since the fifth pass). Find's
`select a variable … first` now goes up through `ase::ui::entry_refused`. A sentence put
up by ANOTHER entry or door is never noted and stays untouched (rows Y1 to Y4 green;
Y4 is now exactly the reader's counter-case, another door's `cannot find the schematic`).

**LOW 3, one line:** `ase::ui::status_back` leaves the colour as it is now when the bar
is no longer the red the sentence gave it (a write of the bench since, Load State, has
taken the colours off). Not covered by a row; seen in the user's form below.

**Every proc changed in this pass** (`src/ase_window.tcl`):

| proc | what |
|---|---|
| `ase::ui::entry_begin` (new) | the word, the colour and the line as the entry starts, and whether that line is one of these entries' |
| `ase::ui::entry_own` (new) | notes the sentence now standing as the entry's own, with what stood at the start |
| `ase::ui::optexport` | two lines: `ase::ui::entry_begin` before the step into the design, `ase::ui::entry_own` where that step refuses |
| `ase::ui::campres_rerun` | the same two lines (for the join with item C: they are at its `ase::ui::route_design` line) |
| `ase::ui::var_find` | its `select a variable … first` through `ase::ui::entry_refused` |
| `ase::ui::status_back` | the colour line of LOW 3 |

**Rows** (the suite now has 44 checks):

| row | what is done and read | on the fifth pass |
|---|---|---|
| Z1 | Find with no variable selected; a variable selected, Find answers: the bar as before, no sentence | red: `Error` and the sentence stay |
| Z2 | Export with the design not in the libraries (nothing written); the design named again (the sentence stands); Export writes: the bar as before | red |
| Z3 | the same for `Re-run Point` with a point selected | holds on both (its `ase::ui::door_done` lifted it) |
| Y4 (changed) | the counter-case: Session > Design Window puts up `cannot find the schematic …`; the design named again; a Find that answers, an Export that writes, a click on a point: it stays | holds on both |
| B3 (last part changed) | a refusal of issue 1933's own (that door) and Netlist > Display after a failed run: the resting `Ready` | holds on both |

**In the user's form after the repair** (`sixth/logs/x4fix.txt`, 1366x768): `O-find-novar`: Find with no variable selected `Error/red` with its sentence; a variable selected, Find answers: `Ready/#f2f2f2`, no line (it stayed `Error/red` with the sentence). `O-export-step`: Export, its step fails: `Error/red` with `ase: cannot find the schematic …`; the design named again, Export writes its six files: `Ready/#f2f2f2`, no line (it stayed `Error` with the sentence). And the reader's `x3.tcl` again (`sixth/logs/x3fix.txt`): `L-failed-run`, a run that failed, a Find that fails, Load State (`Error/#f2f2f2` with the sentence), a Find that answers: `Error/#f2f2f2`, no line (it put the red back); `L-failed-run-click` the same with a click on a point. `E-export-first`: Export's step refuses, the design named again, a Find that answers: `Ready/#f2f2f2`, no line. That is one of the three entries lifting another of the three's own sentence, as the rule above says; on the fifth pass the sentence was nobody's and stayed.

**Runs after the last edit of the code** (`chain7.sh`; `logs/p6own_*.txt`, `p6fam_*.txt`):

The new suite: the display arm at 1920x1080, with `AUDIT_SCREEN=1366x768x24`, and with no display (its one `skip:` line):

```
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (44 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (44 checks)
PASS | test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (0 checks)
```

The display arm: `test_ase_recreate_own_window_1933`, the four suites that read the status word, `test_ase_optexport`, `test_ase_window`, `test_ase_dialogs`:

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (83 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (172 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (161 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (295 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (408 checks)
```

The same with no display, then the quiz and `test_issue_stamp` (after the last edit of the issue file):

```
PASS | test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (2 checks)
PASS | test_ase_interact run 1/1 RESULT: ALL PASS (10 checks)
PASS | test_ase_persist run 1/1 RESULT: ALL PASS (64 checks)
PASS | test_ase_plot run 1/1 RESULT: ALL PASS (31 checks)
PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (131 checks)
PASS | test_ase_optexport run 1/1 RESULT: ALL PASS (70 checks)
PASS | test_ase_window run 1/1 RESULT: ALL PASS (72 checks)
PASS | test_ase_dialogs run 1/1 RESULT: ALL PASS (38 checks)
PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (343 checks)
PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The rest of the family was last run in the fifth pass; the full regression was not run.

**Papers (LOW 2).** A dated note stands at the top of each earlier section of this
receipt, saying which Open numbers it means today and which of its statements later
passes changed. The issue file states the rule once, above its table, and the table's
rows say whose sentences each entry lifts; Open 10's example no longer uses Find's own
sentence. The Open list is eleven still.
