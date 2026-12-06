# C1 — fix receipt: `Run Campaign` gets the checks of a ticked campaign; an open Campaign Results window follows the run (issue 1932)

Fourth round of the batch, agent C, items 1 and 2. Copy `/home/analog/g4c` (base
`2100f4ecc`), 6 December 2026. Probes and logs: `/home/analog/gbs15/R4/C/` (`logs/`, the
user's-form sessions in `look/`). Nothing committed. This receipt also holds what the
three receipts of agent C share: the family that was run, the sessions in the user's
form, the files. The other two: `C3-fix.md` (issue 1933), `C4-fix.md` (issue 1934).

The user's choices on the two cards. Part A: "Run Campaign always gets the checks of a
ticked campaign. The note and the refusals follow the axes, not the box; the box only says
whether Netlist and Run runs the bench as a campaign." Part B: "The open window follows
the run. When a campaign run ends, a Campaign Results window that is open shows that run's
rows."

## READ THIS FIRST: the card's last clause is not what the product does

"The box only says whether Netlist and Run runs the bench as a campaign." Netlist and Run
and Run have never run a campaign: `ase::ui::do_run` calls `ase::run`, which renders the
bench alone; nothing on that road reads the box (`/usr/bin/grep -n campaign` over the
bodies of `ase::run` and `ase::ui::do_run` finds nothing; the specification says "An
ordinary run of the bench (Run, Netlist and Run) renders the bench's own options and knows
nothing of a campaign, switched on or not"; row F5 of the new suite runs Netlist and Run on
a ticked bench: one deck, no campaign directory). The brief said not to change what
Netlist and Run does, and it was not changed. So the sentence the form now shows with the
box clear says what the product does, which is not the card's clause:

`The box is clear: Run Campaign still runs these axes, after the same checks. The box is
read only by the noise section of Choose Analyses and by Export for Optimizer; Netlist and
Run runs the bench once either way.`

What the box does in the code: it is what `ase::campaign_enabled` answers, read by
`ase::stimuli_seed_report` (the line about the campaign's points under the Tran form's
noise table), by `ase::optexport` and `ase::optexport_manifest` (the warning and the
manifest line that the campaign is exported at its nominal point), and by core's refuser
and notes, which this item now asks with the campaign judged as ticked. Whether Netlist and Run should run the
campaign when the box is ticked is the user's (issue 1932, Open 1).

## What the user saw, and why

**Part A, reproduced first** on a fixture, on the code before the change
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R4/C/base_src`; `logs/1932_gui_RED.txt`,
`1932_nogui_RED.txt`): a bench with no run directory, an axis `temp` as a design variable,
values `1 2`, the box clear. Row N2: `ase::campaign_run` answered `done`, ran two points
and left `campaign` in the directory every cell shares. Row F1: the note empty and `Run
Campaign` `normal` with the box clear, the two refusals and `disabled` with it ticked.

A thing the card does not say: **the axis editor refuses that axis.** `Add…`, Design
variable, `temp`, `1 2`, `OK`: the editor stays up with `'temp' is not a parameter in this
simulator, so sweeping it as a design variable would run every point at the same
temperature and say nothing` (`ase::ui::camp_axis_ok` asks core for the axis's refusals;
`look/cmd_b1/002.out`). The earlier reader put the axis in by a script. By hand the hole was
the other refusal: an axis the editor takes (Temperature `27 85`) on a bench with no run
directory, the box clear, `Run Campaign` live.

**The cause.** `ase::campaign_refusals` and `ase::campaign_notes` answer nothing for a
state whose campaign is switched off (`ase::campaign_enabled`). `ase::ui::camp_refusals`
and `ase::ui::camp_notes` handed them the form's state with the box as it stood, and
`ase::campaign_run` handed them the state it was given, and then ran
`ase::campaign_points` of that same state, which does not look at the switch.

**Part B.** `ase::ui::campres_refresh` was called when the window was built, on a pick of
Column, X or Y, on a key in a Spec field and after `Re-run Point`; `ase::ui::camp_run`
never called it.

## What changed

`src/ase.tcl` (three small edits; `ase::campaign_step`, `ase::run_deck` and the ngspice
adapter were not touched):

- `ase::campaign_ticked` (new, beside `ase::campaign_enabled`): the state with its
  campaign switched on when it has an axis; the state itself otherwise. Stores nothing.
- `ase::campaign_run`: its first statement is `set state [ase::campaign_ticked $state]`.
- `ase::campaign_rerun`: the same first statement.

`src/ase_window.tcl`:

- `ase::ui::camp_refusals`, `ase::ui::camp_notes`: ask with `ase::campaign_ticked` of the
  form's state.
- `ase::ui::camp_note`: with an axis and the box clear it writes a sentence into a label
  beside the box (`<form>.onwhy`, new in `ase::ui::campaign_dialog`;
  `ase::ui::lbl_camp_boxclear`, `ase::ui::camp_box_clear`, new). The note itself is the
  ticked campaign's, word for word.
- `ase::ui::camp_run`: the two refusal arms say the refusal with its cure
  (`ase::ui::camp_refusal_text`, new) through `ase::ui::door_refused` (issue 1933): Command
  window, `Status: Error`, the line over the status bar. It tells an open results window
  when the run starts and when it ends (`ase::ui::campres_follow`).
- `ase::ui::camp_step`: tells the window after each point.
- `ase::ui::campres_follow`, `ase::ui::campres_follow_ms` (new): the calls above; a point
  repaints at most once in the interval.
- `ase::ui::campres_refresh`: builds the window anew when it was the one that said no
  campaign has run; gives the table the index's columns (`ase::ui::campres_columns`, new);
  keeps the selected row; writes the line above the table (`ase::ui::campres_run_line`,
  new; labels `ase::ui::lbl_campres_running`, `ase::ui::lbl_campres_of`).
- `ase::ui::campres_rows`: while a campaign of the session runs, the rows of that run
  (`ase::ui::campres_running_rows`, `ase::ui::campres_running`, `ase::ui::campres_exit_col`,
  new); and always, a row whose exit code is `-` shows `-` after it
  (`ase::ui::campres_unrun_rows`, new), so a point that did not run shows nothing of an
  earlier run, also after a campaign that was stopped.
- `ase::ui::campaign_results`: the line `<window>.run` above the table; the picks through
  `ase::ui::campres_picks` (new, the code that was inline); the table shows 8 rows, not 9,
  so the window is as tall as it was.
- `ase::ui::campres_rerun`: issue 1933's step (see `C3-fix.md`).

**The decision the brief asked for (while a run is under way):** rows as they come, with
the line that says how far the run is. The points that have not run yet show `-` from
their exit column on, because the index on disk fills those rows from the directories of
the run before (`ase::campaign_index_row`), which would read as results. The other way
(the old rows under a line saying they are of the run before) hides a long Monte Carlo
until its end.

## Rows, and how each was seen red

`tests/headless/test_ase_run_campaign_checks_1932.tcl`, in both lists of
`tests/run_regression.tcl`. Stand-in simulator (the script of
`test_ase_campaign_gui_1464`, with an exit code a row can set). Red = the suite on the
code before the change.

| row | what it reads | on the code before |
|---|---|---|
| N1 | `ase::campaign_ticked` on four states | `invalid command name` |
| N2 | the runner by a script, box clear, the card's bench | `done`, two points run, `campaign` built in the shared directory |
| N3 | the re-run of one point, same bench | `done`, `campaign` built |
| N4 | a runnable campaign, box clear: the run's notes | ran, said no notes |
| N5 | a ticked campaign; a bench with none | holds (must not change) |
| F1 | the card's bench in the form, box ticked and cleared by a click | clear: note `{}`, Run `normal` |
| F2 | the button's proc with the box clear | `done`, `Status: Ready`, two points, `campaign bench.spice` in the shared directory |
| F3 | a runnable campaign: note with the box clear = the ticked note + the sentence; in view; wrapped | no sentence |
| F4 | a run with the box clear: the Command window, what is stored, what `OK` stores, the form opened again | no notes said, no sentence |
| F5 | Netlist and Run on a ticked bench: one deck, no campaign directory | holds (must not change) |
| R1 | Results… after a run: rows, the line, Close and the line in view | no line |
| R2 | the window left open over a second run: its rows, the line, the selection, the Spec limit, the picks | `{1k 2k} {0 0}`: the run before; selection lost |
| R3 | what it showed when that run started and after each point | the run before, three times |
| R4 | a run with another axis name and a measurement more | the old columns; `Invalid column index rload` |
| R5 | `Re-run Point` keeps the selection | selection `{}` |
| R6 | the window closed during a run | holds on both (nothing followed the run before; it guards the new calls) |
| R9 | a campaign stopped after its first point over an earlier run: the two points that did not run show `-`, not the earlier run's results files | red on the code before (the window did not follow), and red on this change without `ase::ui::campres_unrun_rows` (`premask_src`, `logs/1932_gui_R9RED.txt`) |
| R7 | the window that said no campaign has run | stayed so |
| R8 | a second session's window | red there only because the first session's window had not followed |

## What was run

`/home/analog/gbs15/R4/C/family.sh`: `run_suites.sh` one suite at a time, `env -u DISPLAY
AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, `SUITE_TIMEOUT=600`. The family was run
three times as the work went on (`logs/family_*.txt`, `family_final_*.txt`) and once more
after the last edit (`logs/family_last_*.txt`): the table at the end of this receipt.

## In the user's form

Their start line from the copy (`./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`), `xvfb-run` with
openbox, a throwaway HOME holding a copy of `~/.xschem` (settings; not `simulations`) and
`~/.spiceinit`, Tools > Launch ASE-L, Session > Load State, `ngspice_state1`. Menus
invoked by label; boxes typed key by key; buttons and the box by Enter, press, release;
drop-downs by a click on the arrow and on the row. Scripts `look/steps/`, outputs
`look/cmd_b1/`, `cmd_b2/`, `cmd_b3/`, `cmd_b4/`, pictures `look/shots/`. `~/.xschem` was copied, never written; the tree holds
no autosave file afterwards.

Four sessions: `b1` (1920x1080; `look/cmd_b1/`), `b2`, `b3` and `b4` (1366x768;
`look/cmd_b2/`, `cmd_b3/`, `cmd_b4/`). `b1` and `b2` ran while the sentence about the box
was still the last line of the note; `b3` ran the code with the sentence beside the box;
`b4` ran the last code, for the line over the status bar and Recreate (`C3-fix.md`). Two
things were added after `b3` and were not driven in the user's form: a point that did not
run shows `-` after a stopped campaign (row R9, on the fixture), and the session window
keeps its size while the line stands (driven in `b4`). Each start: 0 missing symbols; after Load State
`current=.x1.drw pointer over=.x1.drw stack_level=-1 windows=2` (the Waveforms window is the
current one: the card's state of issue 1933).

**Part A, by hand** (`b3`, `003c.out`): no run directory, `Add…`, Temperature, `27 85`, `OK`.

```
A. axis by hand, no run directory, box clear: tick=0 Run=disabled
  note 1: this bench names no run directory, so a campaign would build its shards in the directory every other cell shares
  form 943x444+0+0 OK … y=406..438 of 1366x768 IN Run … y=364..396 … IN note … y=314..358 … IN boxwhy={The box is clear: Run Campaign still runs these axes, after the same checks. The box is read only by the noise section of Choose Analyses and by Export for Optimizer; Netlist and Run runs the bench once either way.} x=304 y=6..70 of 1366x768 IN lines=3
B. ticked: tick=1 Run=disabled note={this bench names no run directory, so a campaign would build its shards in the directory every other cell shares}
F. camp_run by a script with the box clear: status=refused
  status={Status: Error} why={ase: this bench names no run directory, so a campaign would build its shards in the directory every other cell shares: set one in Setup > Run Directory…} why x=0 y=553..599 of 1366x768 IN status bar x=0 y=601..625 of 1366x768 IN session window 1047x592+0+0
```

**The card's axis** (`b1`, `003b.out`; put in by a script, as the earlier reader did, since
the editor refuses it): box clear and ticked alike `Run=disabled` and the two refusals;
`camp_run` by a script answered `status refused` with both and their cures; the shared
simulations directory was empty before and after.

**A campaign the bench can run** (`b3`, `005c.out`; run directory set, Temperature `27 27`):

```
TICKED: tick=1 Run=normal lines=4
  form 943x624+0+0 req=943x624 OK … y=586..618 of 1366x768 IN Run … y=544..576 … IN note … y=274..538 … IN boxwhy={} … lines=1
CLEAR: tick=0 Run=normal lines=4
  form 943x664+0+0 req=943x664 OK … y=626..658 of 1366x768 IN Run … y=584..616 … IN note … y=314..578 … IN boxwhy={The box is clear: …} x=304 y=6..70 of 1366x768 IN lines=3
```

Pressed with the box clear (`b1`, `008.out`): `2 of 2 done — 2 ran, 0 failed`, `stored:
enabled 0 axes {{kind temp values {27 27}}}`, the status `Status: Ready`.

**Part B, the card** (`b1`, `006.out`, `007.out`): the measurement `vbg`, Temperature `27 27`,
`Run Campaign`, `Results…`; the window left open, row 1 selected, `1.0` typed in the Spec
minimum, Seed `500`, `Run Campaign` again. What the open window showed, sampled every 0.4 s:

```
  seen 1: {The run written 2026-12-06 15:38:54: 2 of 2 points ran, 0 failed.} rows={27 0 shard-0001/tb_bandgap_ase.raw 1.16865e+00} {27 0 shard-0002/tb_bandgap_ase.raw 1.15525e+00}
  seen 2: {A campaign is running: 0 of 2 points done; a point that has not run yet shows -.} rows={27 - - -} {27 - - -}
  seen 3: {A campaign is running: 1 of 2 points done; a point that has not run yet shows -.} rows={27 0 shard-0001/tb_bandgap_ase.raw 1.17002e+00} {27 - - -}
  seen 4: {The run written 2026-12-06 15:43:50: 2 of 2 points ran, 0 failed.} rows={27 0 shard-0001/tb_bandgap_ase.raw 1.17002e+00} {27 0 shard-0002/tb_bandgap_ase.raw 1.16551e+00}
after: … selection=1 spec min=1.0 col=vbg yield={Yield: 2 of 2 (100.0 %)}
```

The four values are the card's. (The running sentence was shortened after this session to
`Running: 1 of 2 points done. A point not run yet shows -.`: the longer one was 716 pixels
wide in a line of 648 and wrapped, which moved the table when a run started.) After the
run with the box clear and the Seed emptied (`008.out`) the same window read `The run
written 2026-12-06 15:48:26: 2 of 2 points ran, 0 failed.` with `1.16865e+00` and
`1.15525e+00` again.

**The results window on the small screen** (`b2`, `006.out`, the final layout): `window
664x728+700+15 Close … y=725..757 of 1366x768 IN line … y=35..59 … IN`. With the line added
on top of nine rows (`b1`, `006.out`) the window was `664x756`: 24 pixels more than a
1366x768 screen has under a title bar.

**Issue 1934** (`b1` and `b3`, `009.out`; the pointer warped over the drop-down, button 5
twice, button 4 once):

```
WHEEL over mode of sens (form scrolls=0): 'DC' -> 'DC' ; widgets on screen 29 -> 29 ; tags=AseFitWheel .ase4.chana.form.mode ; form 789x456+0+0 OK … y=418..450 of 1366x768 IN
WHEEL over sweep of ac (form scrolls=0): 'dec' -> 'dec' ; widgets on screen 31 -> 31 ; tags=AseFitWheel .ase4.chana.form.sweep ; form 789x524+0+0 OK … y=486..518 of 1366x768 IN
WHEEL over the plot destination: 'Replace' -> 'Replace'
WHEEL over Column of Campaign Results: 'vbg' -> 'vbg'            (b1)
Down on Sweep: list open=1
  Down, Return in the list: Sweep='oct'
```

Campaigns of two points took 26 to 28 s when the machine was quiet and 240 s twice while
other sessions simulated.

## What changed that nobody asked for

Measured in the sessions above and by the suite on the code before; where the code before
was not driven in the user's form it says so.

- **The Campaign form with the box clear and an axis** now shows the notes of the campaign
  (it showed an empty note) and the sentence beside the box, so it is taller than it was:
  `943x664` against `943x624` ticked on the bandgap bench (the code before was not driven
  there; its note was empty with the box clear, so that form was shorter than the ticked
  one). Toggling the box moves the rows under it by the two extra lines of the sentence.
- **`Run Campaign` is greyed with the box clear** wherever it is greyed with it ticked
  (asked for).
- **A run by a script with the box clear now says the campaign's notes** in the Command
  window (asked for: the checks; the notes come with them).
- **The Campaign Results window**: a line above the table; 8 rows shown where there were 9;
  the same height (`664x728`). The selected row is kept by every repaint (it was dropped
  by a pick of Column, X or Y, a key in a Spec field and `Re-run Point`).
- **A refused `Run Campaign` click** says the cure after the sentence and turns the status
  to `Status: Error` with the line over the status bar (it said the sentence in the Command
  window alone).
- Nothing for a ticked campaign: `test_ase_campaign_gui_1464`, `test_ase_campaign_1462` and
  `test_ase_campaign_tick_needs_axis_1928` pass unchanged on both arms.

One slip against the batch's rule of one heavy process at a time: the 1932 suite was started
while the campaign of session `b2` was still running (about half a minute of overlap).

## Decisions that are the user's

1. **What the box is for** (the section at the top; issue 1932, Open 1).
2. **The sentence shown beside the clear box**: its words and its place. The first cut
   put it last in the note; there it read as part of a refusal and made the form 100
   pixels taller, which a 1366x768 screen has no room for under the notes of a campaign
   (`look/cmd_b2/005c.out`). Beside the box it costs the height of the lines it wraps to.
3. **Rows as they come while a run is under way**, with `-` for the points not run yet.
   Other way: the rows of the run before under a line that says so.
4. **The line above the table**: its words, and a run named by the time its index was
   written.
5. **The table of Campaign Results shows 8 rows, not 9**, so that the window is no taller
   with the line. Other way: 9 rows and a window 24 pixels taller, whose Close button is
   then under the lower edge of a 1366x768 screen.
6. **A refused click on `Run Campaign` says so in the session window** (`Status: Error`,
   the line over the status bar) and gives the cure after the sentence.

## New defects met beside the item (not cured)

- **The note of a refused campaign does not name the cure.** Each refusal carries one
  (`set one in Setup > Run Directory…`, `use a Temperature axis instead`); `ase::ui::camp_note`
  prints the sentence alone. To see it: a bench with no run directory, `Campaign…`, an
  axis. It is the ticked campaign's note, so it was left as it is.
- **After a campaign that was stopped, `campaign/index.tsv` gives the points that did not
  run the values of an earlier run.** `ase::campaign_index_row` reads the results file and
  the measurements from the point's directory whenever it exists, also for a point whose
  exit code it writes as `-`. The file's own header says `a '-' in exit or raw means that
  point produced nothing`. Measured by row R9 (its MEASURE line: `a results file named for
  each point = 1 1 1` after a run stopped at its first point). It was on this item's path
  (an open window that follows a run would have shown those rows as results), so the
  WINDOW and its `Export…` now show `-` for such a point; the FILE is core's index writer
  and was left: a reader of `index.tsv` by hand still meets it. The cure there is one
  condition in `ase::campaign_index_row` (no results file and no measurement for a point
  whose exit code is empty).
- **The axis editor's refusal is said in its note only.** `OK` on an axis core refuses
  leaves the editor open with the sentence in its note line and in the Command window;
  seen with `temp` as a design variable. Not a defect of this item; noted because the
  card's bench cannot be made by hand.

## What is left

- A campaign started by a script through `ase::campaign_run` is not followed by an open
  window (there is no form to tell it).
- Nothing else of the two items.

## Files (`git status --short`)

```
 M doc/claude/issues/1928-a-campaign-ticked-on-with-no-axis-is-stored-on-and-shown-off.md
 M doc/claude/specs/ase_l.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1932-run-campaign-gets-the-checks-of-a-ticked-campaign-and-an-open-results-window-follows-the-run.md
?? doc/claude/issues/1933-netlist-recreate-reaches-the-sessions-own-design-window.md
?? doc/claude/issues/1934-the-mouse-wheel-over-a-drop-down-of-an-ase-l-form-changed-its-value.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/C1-fix.md
?? doc/claude/left_1915_batch/receipts/C3-fix.md
?? doc/claude/left_1915_batch/receipts/C4-fix.md
?? tests/headless/test_ase_recreate_own_window_1933.tcl
?? tests/headless/test_ase_run_campaign_checks_1932.tcl
?? tests/headless/test_ase_wheel_over_dropdown_1934.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed
over and is not this agent's. `src/ase.tcl` and `src/ase_window.tcl` are Tcl read at start:
nothing was built. `doc/claude/issues/NUMBERING.md`, `CLAUDE.md` and the owed ledger were
not touched; nothing in `~/.xschem` was written (the sessions ran on a copy). No autosave
file is in the copy (`git status --short --ignored | /usr/bin/grep '~'`: nothing). The four
tip-of-the-day questions: `campaign-run-follows-axes`, `campaign-results-follow-run`,
`ase-recreate-own-design-window`, `ase-wheel-leaves-dropdowns` (row A15 of
`test_startup_quiz` holds each proof). The specification: four sections in
`doc/claude/specs/ase_l.md` after the one of issue 1928. Issue 1928: its Open 1 is marked
settled by issue 1932 and its stamp reads `open=3`.

`doc/claude/TEST_LESSONS.md` was not read in full before the suites were written; one trap
it records was met and repaired (a spy that renames a proc out of its namespace makes
`variable` resolve elsewhere: two rows of the first run of the 1932 suite read 0 for that
reason).

## The family, last runs

After the last edit of the product (the session window keeps its size while the line over
its status bar stands): `logs/family_last_gui.txt`, `family_last_nogui.txt`,
`family_last_gui_1366.txt`, each suite alone through `run_suites.sh`. Each cell: the verdict
and the number of checks. An empty cell in the last column: not run on that screen.

| suite | no display | display 1920x1080 | display 1366x768 |
|---|---|---|---|
| `test_ase_recreate_own_window_1933` | PASS 2 | PASS 9 | PASS 9 |
| `test_ase_run_campaign_checks_1932` | PASS 5 | PASS 19 | PASS 19 |
| `test_ase_wheel_over_dropdown_1934` | PASS 0 | PASS 8 | PASS 8 |
| `test_ase_campaign_gui_1464` | PASS 78 | PASS 164 | PASS 164 |
| `test_ase_campaign_tick_needs_axis_1928` | PASS 3 | PASS 10 | PASS 10 |
| `test_ase_window` | PASS 72 | PASS 392 |  |
| `test_ase_dialogs` | PASS 38 | PASS 408 |  |
| `test_ase_interact` | PASS 10 | PASS 83 |  |
| `test_ase_conv_gui_1460` | PASS 45 | PASS 105 |  |
| `test_ase_netlist_display` | PASS 5 | PASS 6 |  |
| `test_ase_design_window_ro_1761` | PASS 1 | PASS 6 |  |
| `test_ase_form_buttons_in_view_1925` | PASS 0 | PASS 26 | PASS 24 |
| `test_ase_real_sim_1920` | PASS 89 | PASS 93 |  |
| `test_ase_trnoise_gui_1467` | PASS 19 | PASS 65 |  |
| `test_ase_pane_dividers_1737` | PASS 9 | PASS 75 |  |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 |  |
| `test_ase_persist` | PASS 64 | PASS 172 |  |
| `test_ase_plot` | PASS 31 | PASS 161 |  |
| `test_ase_final` | PASS 82 | PASS 82 |  |
| `test_ase_log_seam_0207` | not registered for this arm (it prints `SKIP` there) | PASS 49 |  |
| `test_ase_hier_plot_0168` | PASS 31 | PASS 31 |  |
| `test_op_save_walk_keeps_mode_1926` | PASS 45 | PASS 70 |  |
| `test_walks_leave_window_1916` | PASS 151 | PASS 212 |  |
| `test_netlist_keeps_selection_1923` | PASS 146 | PASS 159 |  |
| `test_calc_measure` | PASS 507 | PASS 507 (not registered for a display) |  |
| `test_calc_pick` | not registered for this arm | PASS 177 |  |
| `test_sod_pick_no_select_0204` | not registered for this arm | PASS 75 |  |
| `test_wave_sigbrowser_i1315` | PASS 89 | PASS 192 |  |
| `test_ase_campaign_1462` | PASS 177 | PASS 177 |  |
| `test_startup_quiz` | PASS 336 | PASS 421 |  |
| `test_issue_stamp` | PASS 102 | PASS 102 |  |
| `test_ase_core` | PASS 695 | PASS 695 |  |
| `test_cmdmode_descend_0201` | not registered for this arm (it prints `SKIP` there) | PASS 130 |  |
| `test_op_dump_altshow` | PASS 71 | PASS 71 |  |
| `test_ase_final_gf180` | PASS 35 | PASS 35 |  |
| `test_ase_simreg_0931` | PASS 118 | not registered for a display |  |
| `test_calc_selector_names` | PASS 139 | not registered for a display |  |

No suite timed out; none was red. Which arm a suite is registered for was read from the two
lists of `tests/run_regression.tcl`; `test_calc_measure` and `test_wave_sigbrowser_i1315`
without a display are in `logs/family_last2_nogui.txt`. `test_calc_selector_names` is registered for
the arm with no display alone; started once on a display by mistake it answered `1 FAILED
(138 passed)`, its fixture row PK11, which asserts that `winfo` is absent "on this arm" and
fails on any display (`logs/family_extra_gui.txt`); not a row about this change.
`ase_design_window` names a touched proc and is a helper, not a suite. Earlier rounds of
the same family, on the code before the last three edits: `logs/family_nogui.txt`,
`family_gui.txt`, `family_gui_1366.txt`, `family_final_*.txt` (all pass). The full regression
was not run: it is the driver's.
