# 1932 — `Run Campaign` gets the checks of a ticked campaign, and an open Campaign Results window follows the run

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=6`

Two items of the fourth round of the batch `doc/claude/left_1915_batch/`, both in ASE-L's
Simulation > `Campaign…`. The user's answers of the afternoon of 6 December 2026 are quoted
under each. Part A settles Open 1 of issue 1928. Receipt:
`doc/claude/left_1915_batch/receipts/C1-fix.md`; probes and logs: `/home/analog/gbs15/R4/C/`.

## Part A. What a user did and saw

On a bench that names no run directory: Simulation > `Campaign…`, `Add…`, a design variable
called `temp` with the values `1 2`.

- With the box `Run this bench as a campaign` ticked, `Run Campaign` was greyed and the note
  under the table said `this bench names no run directory, so a campaign would build its
  shards in the directory every other cell shares` and `'temp' is not a parameter in this
  simulator, so sweeping it as a design variable would run every point at the same
  temperature and say nothing`.
- With the box clear the note was empty and `Run Campaign` was live. Pressed, it ran `2 of 2
  done — 2 ran, 0 failed` and built two points in the shared simulations directory. Both
  refusals were skipped. (Measured on the bandgap bench before and after issue 1928:
  `/home/analog/gbs15/R3/Sv/logs/f_new.txt`, `f_old.txt`; on a fixture here, rows N2, F1
  and F2 on the code before this change.)

By hand the hole was the first refusal alone. The axis editor does not take `temp` as a
design variable: its `OK` leaves the editor open with the second sentence (the earlier
measurement put that axis in by a script). An axis the editor takes, such as Temperature
`27 85`, on a bench with no run directory, the box clear: the note was empty, `Run
Campaign` was live, and the points went into the shared simulations directory.

The user's answer: "Run Campaign always gets the checks of a ticked campaign. The note and
the refusals follow the axes, not the box; the box only says whether Netlist and Run runs
the bench as a campaign."

### Why

The checks and the notes of a campaign are core's (`ase::campaign_refusals`,
`ase::campaign_notes`), and both answer nothing for a campaign that is switched off
(`ase::campaign_enabled`). The form asked them with the box as it stood, and so did the
runner (`ase::campaign_run`), which then went on to run the points of a campaign it had
just judged as absent.

### What it does now

- **With an axis in the table, the note and `Run Campaign` are the same with the box ticked
  or clear.** The refusals of a ticked campaign grey the button and stand in the note; with
  none, the note is the ticked campaign's (how many points over which axes, what seeds
  them). One reader, `ase::campaign_ticked`, answers the campaign as `Run Campaign` runs it;
  the form's note and refusals (`ase::ui::camp_refusals`, `ase::ui::camp_notes`), the
  runner and the re-run of one point (`ase::campaign_rerun`) all judge that.
- **The note names the cure of every refusal** (the close pass,
  `ase::ui::camp_refusal_line`): the sentence, a colon and what to do, in the words of
  the menus. For the user's bench: `this bench names no run directory, so a campaign would
  build its shards in the directory every other cell shares: set one in Setup > Run
  Directory…`. It used to print the sentence alone, and with the box clear that is now
  what a campaign that ran the day before meets. The line over the session window's status
  bar at a refused click is the same sentence.
- **Three cures name their door** (the third pass, in `ase::campaign_refusals`): no
  analysis enabled, `enable one in Analyses > Choose…` (was `enable at least one
  analysis`); two axes of one name, `give one of them another Column name (Edit… in
  Simulation > Campaign…)` (was `rename one of them`); a kind the simulator cannot
  deliver, `choose one of the Kind picker's own: Corner, Instance parameter, Model
  parameter, Temperature, Design variable` (it listed `corner, inst, model, temp, var`).
- **With the box clear a sentence stands beside the box**: `The box is clear: Run Campaign
  still runs these axes, after the same checks. The box is read only by the noise section
  of Choose Analyses and by Export for Optimizer; Netlist and Run runs the bench once
  either way.` (`ase::ui::lbl_camp_boxclear`, widget `<form>.onwhy`; see Open 1 for why it
  does not say what the user's answer says.) Nothing stands there while the box is ticked
  or the campaign has no axis.
- **The scripted road gets the same refusals, with their sentences.** `ase::campaign_run`
  and `ase::campaign_rerun` called with the box clear answer `status refused` and the list
  a ticked campaign gets; nothing is built. The proc behind the button (`ase::ui::camp_run`)
  does the same and now also says it in the session window: `Status: Error` and, over the
  status bar, the first refusal with its cure, for the card's bench `ase: this bench names
  no run directory, so a campaign would build its shards in the directory every other cell
  shares: set one in Setup > Run Directory…` (`ase::ui::camp_refusal_text`,
  `ase::ui::door_refused` of issue 1933).
- **A run with the box clear says what a ticked one says** in the Command window (the
  count of points, the seed of each), and its points carry what a ticked campaign's carry.
- **What is stored is the box as the user left it.** `OK` and `Run Campaign` store the
  campaign off with its axes when the box is clear; nothing is switched on behind the
  user's back.
- **Nothing changes for a ticked campaign**, and nothing for Netlist and Run or Run: they
  run the bench once, with the box ticked or clear, as they always did (row F5).

The refusals a ticked campaign gets, all of them now also `Run Campaign`'s with the box
clear (`ase::campaign_refusals`): a simulator that declares no campaign axes; no run
directory; no analysis enabled; a Seed the simulator does not honour or one spelled in
another base; an axis of a kind the simulator cannot deliver; an axis with no name, or two
with one name; an axis that cannot be sampled or has no values; the simulator's own for an
axis (ngspice: `temp` as a design variable, a name with a space, a quote or `=`); more
points than ASE-L runs; more points than the simulator has seeds.

## Part B. What a user did and saw

Simulation > `Campaign…`, `Run Campaign`, `Results…`: the window `Campaign Results` shows
the points of the run. Left open over a second run (with Seed 500 typed in between) it went
on showing the first run's `1.16865e+00` and `1.15525e+00`; closed and opened again it
showed the new run's `1.17002e+00` and `1.16551e+00`
(`/home/analog/gbs15/driver/try_cards2_rehearsal.md`, "Looks wrong", A). Nothing in the
window named a run.

The user's answer: "The open window follows the run. When a campaign run ends, a Campaign
Results window that is open shows that run's rows."

### Why

The window read the campaign's index when it was built, when a column was picked and after
`Re-run Point`; `Run Campaign` never told it.

### What it does now

- **An open Campaign Results window of the session shows the run**: when it starts, as each
  point ends (at most one repaint a second) and when it ends (`ase::ui::campres_follow`,
  called from `ase::ui::camp_run` and `ase::ui::camp_step`; the repaint is the window's one,
  `ase::ui::campres_refresh`).
- **A line above the table says whose rows these are** (`ase::ui::campres_run_line`). While
  the run is under way: `Running: 1 of 3 points done. A point not run yet shows -.` Otherwise, also for a window opened on a run of
  another day: `The run written 2026-12-06 15:43:50: 2 of 2 points ran, 0 failed.` (the time
  is that of the index file in the run directory).
- **While a run is under way the rows are that run's and never a mix**
  (`ase::ui::campres_running_rows`). When it starts the table holds the points of the
  campaign that is running, with `-` in every column after the coordinates. As points end
  they get their exit code, results file and measurements; a point that has not run yet
  keeps `-`, although its directory still holds the files of the run before. The numbers
  beside the picture and the pictures of a measurement are over the points that have run.
- **A point that did not run shows nothing of an earlier run**, also after a campaign that
  was stopped (`ase::ui::campres_unrun_rows`): a row whose exit code is `-` shows `-` in
  every column after it, in the window and in what `Export…` writes from it.
- **A run with other axes or measurements gets its own columns**
  (`ase::ui::campres_columns`): the table, its headings and the three drop-downs. A pick of
  Column, X or Y that still names a column stays; one that names a column that is gone
  takes the window's default (`ase::ui::campres_picks`).
- **`Re-run Point` is not available while a campaign of the session is running** (the close
  pass): the button is greyed from the start of the run to its end or its stop, and a
  script that calls its proc is told `ase: a campaign of this session is running, so no
  point can be re-run now: wait for it to end, or press Stop in Simulation > Campaign…,
  then press Re-run Point again`. Pressed during a run it used to netlist under the
  campaign: the campaign's next point ended with exit code 1 and the run with `Status:
  Error` (the second reader's measurement, on the build before too). The other controls
  of the window stay live during a run: `Export…` writes the rows the window shows into
  the file the user names; Column, X, Y and the Spec fields only repaint.
- **The window is never larger than the screen has room for, and the table scrolls** (the
  third pass). It was as wide as its columns: with six long-named measurements a window
  left open grew to 1533 pixels and `Close` left a 1366 screen; opened anew it was cut by
  the window manager and its right-hand columns could not be reached. Now the window has a
  largest size, the room of the screen (`ase::ui::fit_room`, and its twin for the width,
  `ase::ui::fit_room_w`; `ase::ui::campres_bounds`); inside it the table gives way and the
  line above it, the two pictures and the three buttons keep their places. A scrollbar
  stands under the table, and one beside it, while something is cut off and only then
  (`ase::ui::campres_scroll`); the columns keep their widths, so a value is scrolled to,
  never cut. A window left open over a run that brings more or wider columns is moved
  back inside the room, no further than it must (`ase::ui::campres_onscreen`). A size the
  user gives the window is kept, down to a smallest one that still shows the line, three
  lines of the table, the pictures and the buttons. With the look card's one measurement
  on a large screen the window is the size it was.
- **A column is as wide as the widest value it shows** (the close pass,
  `ase::ui::campres_fit_columns`): `1.16865e+00` showed as `1.16865e+0`. Measured in the
  table's own font, so a larger theme font gets wider columns; a column is only widened.
- **The selected point stays selected** when that point is still there, also after `Re-run
  Point` and after a pick of Column, X or Y (it used to be dropped by every repaint, so a
  second `Re-run Point` said `select a point in the table first`). The Spec fields are not
  touched.
- **A window that said `No campaign has run in this bench's run directory yet.`** becomes
  the table of the run, where it stood.
- **The window of another session** was not touched when this was built. Since issue 2088
  (the user's choice of 8 December 2026) every session window on the same run directory
  paints its Campaign Results anew at a campaign's end; row R8 reads that now. A window
  closed while the campaign runs raises nothing: the run goes to its end.

## Rows

`tests/headless/test_ase_run_campaign_checks_1932.tcl`, registered on both arms. The
simulator is a stand-in script, so no row needs a simulator or a quiet machine.

- N1 to N5, no window: the campaign as the runner judges it; a run and a re-run of one
  point refused on the card's bench, with the sentences, nothing built; a run with the box
  clear says a ticked campaign's notes; a ticked campaign and a bench with none as before.
- F1 to F5, the form: the card's bench with the box ticked and cleared by a click; the
  button's proc called with the box clear; a campaign the bench can run (the sentence in
  view, the note wrapped); what `OK` stores and what the form shows opened again; Netlist
  and Run on a ticked bench.
- F6 (the close pass): the note for eight benches, each refusal with its cure; five
  refusals at once, the note wrapped and the buttons on the screen. R10: presses in the
  window while the second of three slowed points runs. R11: every value fits its cell,
  also with the table's font four points larger. R8 also runs the second session's own
  campaign (turned by issue 2088: each run shows in both sessions' windows).
- R12 to R14 (the third pass), with the suite answering for the two room procs: six
  long-named measurements in a room of 1366x768, the window opened anew; in a room of
  1280x720, the window left open over the run that brings them; one measurement in a large
  room. Seen red on the code before the pass (`logs/third_1932_RED.txt`: `1918x683` and
  `2472x683`, no scrollbar); R14 holds on both, with the same size.
- R1 to R9, the results window: opened after a run; left open over a second run with other
  values and failing points (selection, Spec limit and picks kept); what it showed when
  that run started and after each of its points; a run with another axis name and one
  measurement more; `Re-run Point`; the window closed during a run; a campaign stopped
  after its first point over an earlier run (R9); the window that said no campaign has
  run; a second session's window.

Seen red on the code before the change (`XSCHEM_SHAREDIR` on the unrepaired Tcl,
`/home/analog/gbs15/R4/C/logs/1932_gui_RED.txt`, `1932_nogui_RED.txt`): every row but N5,
F5 and R6, which say what must not change. R9 was also seen red on this change without
`ase::ui::campres_unrun_rows` (`1932_gui_R9RED.txt`).

## Limits

- A campaign started by a script through `ase::campaign_run` is not followed by an open
  window: only the form's `Run Campaign` tells it. `Re-run Point` repaints as before.
- The axis editor's own note (the window behind `Add…` and `Edit…`) still gives a
  refusal's sentence without its cure; the Campaign form's note gives both since the
  close pass.
- Export for Optimizer after the look card fails and says so in the Command window alone
  (older; the second reader's `logs/a1920.txt`, line `BOX=1: Export`, in
  `/home/analog/gbs15/R4/Cv/`): with a measurement named `vbg` it answers `'VBG' and the
  Measurements row 'vbg' are the same name (ngspice ignores case in measurement names);
  rename one`, and the status stays `Status: Ready`.
- The scatter's axis labels are cut at the left (older, the second reader's pictures
  `logs/pa_a1920_results_crop.png`); not touched.
- The Campaign form itself does not scroll. With seven refusal lines at once, which only a
  script reaches, it is `943x744` and its `OK` and `Cancel` are 38 pixels under a 1280x720
  screen (the second reader, `/home/analog/gbs15/R4/Cv/second/logs/s1280.txt`, `R2 five at
  once`); by hand two refusals at once are reachable (`943x524`) and fit both screens.
- The index file on disk (`campaign/index.tsv`) is core's and is as before: after a
  campaign that was stopped, a point that did not run has `-` as its exit code and, where
  its directory holds an earlier run, that run's results file and measurements, under a
  header that says `a '-' in exit or raw means that point produced nothing`. The window
  and its `Export…` show `-`; the file was left as it is (receipt, "New defects"; the
  second reader reproduced it on the user's bench, `/home/analog/gbs15/R4/Cv/logs/f1920.txt`
  and `fo1920.txt`: `shard-0003 27 - shard-0003/tb_bandgap_ase.raw 9.84638e-01` after a run
  with Seed 500 stopped at its first point). A script or a spreadsheet that reads the file
  must go by the `exit` column.

## Open (the user's to decide)

1. **What the box is for.** The answer card says "the box only says whether Netlist and Run
   runs the bench as a campaign". In the product Netlist and Run and Run never run a
   campaign: they run the bench once whether the box is ticked or not (`ase::run`; row F5;
   the specification says so under "there are two kinds of run"). So the sentence in the
   form says what the product does. The box is read by the noise section of Choose Analyses
   (its line about the campaign's points) and by Export for Optimizer (its warning that the
   campaign is exported at its nominal point). To decide: Netlist and Run runs the campaign
   when the box is ticked (new work: a run door that starts the campaign and shows its
   progress), or the box goes, or it stays as it is with this sentence.
2. **The words of the sentence** shown beside the clear box, quoted above, and its place
   (the first cut had it as the last line of the note; it read as part of a refusal
   there and made the form 100 pixels taller on a 1366x768 screen).
3. **While a run is under way the window shows the run's rows as they come.** The other
   way: keep the rows of the run before until the end, under a line that says they are of
   the run before. Chosen because a long Monte Carlo is watched while it runs, and the
   points not run yet are plain to see (`-`).
4. **The line above the table**, its words, and that it names a run by the time its index
   was written. The window is as tall as it was: the table shows eight rows where it
   showed nine. The other way: nine rows and a window one line taller, whose Close button
   is then under the lower edge of a 1366x768 screen (measured: `664x756` against
   `664x728`).
5. **A refused click says so in the session window** (`Status: Error` and the line over
   the status bar), not only in the Command window. Reachable by a script, or when the
   bench changes between the note and the press: the button is greyed while a refusal
   stands.
6. **The other run doors while a campaign runs** (older, both builds; the second reader's
   `/home/analog/gbs15/R4/Cv/second/logs/t1920.txt`, `to1920.txt`). Netlist and Run is not
   refused: both go on to their end, the ordinary run netlisted under the campaign. A
   script's `ase::ui::camp_run` during a run starts a second campaign inside the first and
   the outer one ends `Status: Error`. Run is refused and the form's `Run Campaign` is
   greyed. `Re-run Point` is refused since the close pass. To decide: refuse Netlist and
   Run and a second campaign while one runs (with the sentence `Re-run Point` has), or
   leave them.
