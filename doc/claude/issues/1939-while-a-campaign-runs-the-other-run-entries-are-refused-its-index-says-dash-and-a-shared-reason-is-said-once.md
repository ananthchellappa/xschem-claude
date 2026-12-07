# 1939 — While a campaign runs the other run entries are refused; its index file says `-` for a point that did not run; a reason many failed points share is said once

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=12`

Item C of the fifth round of the batch `doc/claude/left_1915_batch/`: three things in ASE-L's
campaign runner (Simulation > `Campaign…`), chosen by the user on the late evening of
6 December 2026. They settle Open 6 and the last Limit of issue 1932 and Open 2 and 8 of
issue 1929. Receipt: `doc/claude/left_1915_batch/receipts/R5-C-fix.md`; probes and logs:
`/home/analog/gbs15/R5/C/`.

## Part 1. The other run entries while a campaign runs

### What a user did and saw

A campaign of four points was running. Simulation > `Netlist and Run`, pressed after its
second point, was not refused: the bench was netlisted under the campaign (that netlist
carried no device operating-point cards: the walk into the blocks answered "busy") and its
simulator ran beside the points. `Run` asks the same check and was not refused either. The
form's `Run Campaign` is greyed during a run, but the Campaign form closed and opened again
shows it live, and a script can call it: a second campaign then ran inside the first, which
could not go on until the inner one had ended, and ended `Status: Error`. The other way
round, `Run Campaign` pressed while an ordinary run was under way started nothing and said
so in the Command window alone.

The user's answer: "Refuse Netlist and Run, Run and a second campaign while one runs. With a
sentence like the one a script gets for `Re-run Point`, said in the session window as well
(`Status: Error` and the line over the status bar)."

### Why

`ase::ui::run_busy` asks whether a run is writing the session's own results file, and the
points of a campaign write files of their own, so the two run entries saw nothing in their
way. That a campaign was under way was known only to the Campaign form (a flag of its own,
set back when the form is opened again), not to core and not to another session.

### What it does now

- **Core knows what holds the stack** (`ase::campaign_live_begin`, `ase::campaign_live_end`,
  written only by `ase::campaign_run` and `ase::campaign_rerun` around their own points), and
  one proc says who is refused (`ase::campaign_blocking`). THE RULE (the third pass):
  while a campaign, or a point being run again, is under way in this xschem, every entry
  of every session window is refused, whatever its bench or its run directory: `Netlist
  and Run` (the menu entry, the `N&>` button, the run key), `Run`, Simulation > Netlist >
  `Recreate`, Tools > `Export for Optimizer…`, a second `Run Campaign`, `Re-run Point`,
  and for a script `ase::netlist`, `ase::run`, `ase::run_existing` and `ase::run_deck`.
  Only a point's own run is let through. The first two passes refused the campaign's own
  session and a session with the same run directory; a second session window of the SAME
  bench with another run directory could still press `Netlist and Run`, and that run was
  netlisted while the one editor was busy with the campaign: the Command window said `ASE
  op cards: the netlist expands x1 into block "bandgap" but the walk could not descend
  into it (busy); no cards emitted below it`, `This is a DEFECT … those devices have no
  save cards and will render blank` (measured in the user's form by the second reader and
  again here, before the repair).
- **Each entry says its sentence in the session window**: `Status: Error`, the sentence over
  the status bar, and the same sentence in the Command window (`ase::ui::camp_busy`, through
  `ase::ui::door_refused`). As the product prints them:
  - `ase: a campaign of this session is running, so Netlist and Run starts nothing now: wait for it to end, or press Stop in Simulation > Campaign…, then press Netlist and Run again`
  - `ase: a campaign of this session is running, so Run starts nothing now: wait for it to end, or press Stop in Simulation > Campaign…, then press Run again`
  - `ase: a campaign of this session is running, so a second campaign cannot start now: wait for it to end, or press Stop in Simulation > Campaign…, then press Run Campaign again`
  - `ase: a campaign of this session is running, so no netlist can be written now: wait for it to end, or press Stop in Simulation > Campaign…, then ask for the netlist again`
  - `Re-run Point` keeps the sentence issue 1932 gave it, now in the session window too.
  - From another session, of the same bench or of another: `ase: a campaign of another session (<library>/<cell>/<state>) is running in <run directory>, so Netlist and Run starts nothing now: wait for it to end, or press Stop in that session's Simulation > Campaign…, then press Netlist and Run again`.
  - While one point is run again (`Re-run Point`): `ase: a point of this session's campaign is being run again, so Run starts nothing now: wait for it to end, then press Run again`.
- **Tools > `Netlist and Run (ASE-L)` of the schematic window** says the `Netlist and Run`
  sentence (`ase::ui::run_for_window`); while a point is waited for the Command window
  comes forward with it as well.
  During a campaign it said `ase: the editor is busy; Netlist and Run was not started.
  Press the key again.`.
- **The run KEY (Ctrl-Alt-Shift-R) says nothing while a point is waited for**, as before:
  nothing starts, then or when the campaign ends, and nothing is said. The key does not
  reach ASE-L then: the editor's table marks this chord idle-only (issue 1764: "the command
  netlists, and a netlist started from inside another callback that is still running is
  not one"), and an idle-only chord is skipped while the editor is busy, which it is for
  as long as a point's simulator is waited for (measured: the key generated on the
  schematic window with the editor's busy count at 1 said nothing and left `Status:
  Running`). In the short moment between two points (busy count 0) the key does arrive,
  and is refused with the `Netlist and Run` sentence and `Status: Error` (measured once).
  Not changed here (Open 9).
- **The Campaign form opened, or picked again, while a campaign of the session runs is that
  campaign's** (the second pass; `ase::ui::campaign_dialog`, `ase::ui::camp_form_running`,
  `ase::ui::camp_progress_now`): it shows the point that runs (`point 2 of 4 — running
  (temp=27)`), `Run Campaign` greyed and `Stop` live, and after Stop or Cancel `point 2 of
  4 — running   (temp=27)   stop asked`. A stop that was asked for stays asked for whatever
  is opened after it. It used to read `not running` with `Run Campaign` live and `Stop`
  greyed, and opening it took the stop back.
- **The campaign is the campaign's, not the window's** (the third pass; `ase::ui::close`,
  `ase::ui::camp_run`): a session window closed while its campaign runs no longer takes
  with it how far the campaign is and the stop that was asked for. The session opened
  again finds the campaign in its form (the point that runs, `stop asked`, `Stop` live),
  a stop asked for with Cancel still holds, and the campaign's end no longer raises
  `can't read "dlg(<key>,camp,bad)"`.
- **The Delete key and a double click on the form's axis table follow its buttons**: they
  do nothing while the campaign runs (`ase::ui::camp_axis_delete`,
  `ase::ui::camp_axis_edit_selected`).
- **A sentence names Stop only where Stop can be pressed**: for a campaign the Campaign
  form started, and while that campaign's session has a window (`ase::ui::camp_form_sync`,
  `ase::campaign_live_form`). For a campaign a script started through `ase::campaign_run`,
  and for one whose session window was closed, the cure is `wait for it to end, then press
  … again`; the session opened again, Stop is named again and is live in its form.
- **A script gets an error it can catch**: `ase::run`, `ase::run_existing`, `ase::run_deck`
  and `ase::netlist` raise the sentence; `ase::campaign_run` and `ase::campaign_rerun` answer
  as they answer every refusal (`status refused`, the sentence and its cure in `refusals`);
  `ase::ui::camp_run` answers `status busy` with the sentence in `why`.
- **Nothing that runs is touched.** The campaign goes on to its last point and sets the
  status itself when it ends (`Status: Ready`, the line gone). A line shown meanwhile in
  another session's window is taken down then too, also when that window is minimized at
  that moment, and its bar shows again what it showed before the refusal
  (`ase::ui::camp_busy_lift`; Open 11).
- **The other way round.** `Run Campaign` pressed while an ordinary run writes the
  session's results file starts nothing and says so in the session window as well: `ase: a
  simulation is already running for tb_bandgap_ase.raw, so the campaign starts nothing now:
  wait for it to end, or stop it (Simulation > Stop), then press Run Campaign again`
  (`ase::ui::lbl_run_busy_for`). `Re-run Point` pressed then says the same with `so no point
  can be re-run now` and `press Re-run Point again`. When the run ends its own status
  replaces the line, and a Campaign form that shows the sentence as the first line of its
  note gets its own note back (`ase::ui::camp_note_lift`, asked by `ase::ui::run_finished`).
- **A refused `Run Campaign` says so in the Campaign form as well**, where the press was
  made (`ase::ui::camp_note_refused`): the sentence, without the `ase:` of the Command
  window, is the first line of the note under the table until the form is next brought up
  to date. The session window need not be in view then: a run that starts brings the design
  window and the log window in front of it (measured in the user's form).

## Part 2. The index file of a stopped campaign

### What a user did and saw

A whole campaign of four points, then a second run with Seed 500, stopped after its first
point. The file `campaign/index.tsv` in the run directory then read, for a point that did
not run, `shard-0003 27 - shard-0003/tb_bandgap_ase.raw 9.84638e-01`: `-` as the exit code
and, beside it, the results file and the value of the run before, under a header that says
`# a '-' in exit or raw means that point produced nothing`. A script, a spreadsheet or an
optimizer that read the file took the old values for results of the stopped run. The file
read the same way while a campaign ran over an earlier one, for every point not reached yet.

The user's answer: "The file says `-` for a point that did not run. No results file and no
measurement in the row of a point whose exit code is `-`."

### What it does now

One condition in the place that writes a row (`ase::campaign_index_row`): a point with no
exit code has no results file and no measurement in its row, whatever its folder holds. The
row above now reads `shard-0003 27 - - -`. A point that ran in this campaign keeps its row.
The folders are not touched: the earlier run's files stay where they were.

- **Campaign Results** and its `Export…` showed `-` for such a point since issue 1932 and
  still do; they now agree with the file.
- **`Re-run Point`** on a point that did not run runs it: its row gets the exit code, the
  results file and the measurements; the other rows stay as they are.
- **A point whose run did not START** (a refused pre-flight, a simulator that cannot be
  started; the second pass) keeps its exit code `-1`, which says that the start failed,
  and has `-` for the results file and the measurements: `shard-0002 8 -1 - -`. It read
  `shard-0002 8 -1 shard-0002/bench_ase.raw 1.5` among rows of `2.5`: the file and the
  value of the run before, in the file, in Campaign Results and in its Export.
  `Re-run Point` on another point leaves that row as it is; on that point it fills the row.
  The line above the Campaign Results table counts such a point as the form does, failed
  and not one that ran: `2 of 3 points ran, 1 failed` (`ase::ui::campres_run_line`; it said
  `3 of 3 points ran, 1 failed`).
- **An index file written before this change** reads as it is written (the values beside
  the `-` are still in that file); the window and `Export…` show `-` for those points;
  `Re-run Point` carries over the exit codes it finds, and the file it then writes is in
  the new way.

## Part 3. A reason many failed points share

### What a user did and saw

When a point fails, the Command window quotes the simulator's first error line above that
point's finish line (issue 1929). A campaign whose every point failed for one reason said
the same line once per point: a hundred points, a hundred times.

The user's answer: "The line once per campaign, with the count. A reason shared by many
points is said once, with the number of points it holds for."

### What it does now

- The line is said at the first point it holds for, above that point's finish line, and
  not again for a later point of the same campaign (`ase::campaign_reason_seen`, asked by
  `ase::run_done`). Every point still says its finish line, which names its log.
- When the campaign ends (to its last point, stopped, or by an error) one closing line per
  shared reason gives the count, the points and the line with what to do
  (`ase::campaign_reason_lines`):

      ase: the simulator's first error line: Error: Could not find include file par.cir -- a file named by a relative path is looked for in <run directory>: put it there, or write its full path
      ase: simulation finished (exit 1), log: <run directory>/campaign/shard-0001/bench_ase.log
      ase: simulation finished (exit 1), log: <run directory>/campaign/shard-0002/bench_ase.log
      ase: simulation finished (exit 1), log: <run directory>/campaign/shard-0003/bench_ase.log
      ase: simulation finished (exit 1), log: <run directory>/campaign/shard-0004/bench_ase.log
      ase: 4 of the campaign's 4 points failed with the same first error line (shard-0001 to shard-0004): Error: Could not find include file par.cir -- a file named by a relative path is looked for in <run directory>: put it there, or write its full path

- A point whose line is its own keeps it, above its own finish line, and gets no closing
  line. Points that are not in a row are listed (`shard-0001, shard-0003`), more than four
  as the first three `and N more`.
- Two lines are one reason when they differ only by the point's own folder name (a line
  that quotes a path inside `shard-0003`). The closing line then quotes the line with the
  folder left open, not as the first point's: `… (shard-0001, shard-0003): Error: cannot
  read <run directory>/campaign/<the point's folder>/coeffs.txt`.
- A campaign that was stopped counts against the points that ran and says how many did not:
  `ase: 2 of the 2 points that ran failed with the same first error line (shard-0001 to
  shard-0002); 2 of the campaign's 4 points did not run: Error: …`.
- An ordinary run, and one point run again with `Re-run Point`, say their line as before.

## Rows

`tests/headless/test_ase_campaign_while_running_1939.tcl`, registered on both arms. The
simulator is a stand-in script; every wait is a poll with a bound.

- L1, L2: the sentences as printed, for each entry, for a campaign of the session, of
  another session, one a script started, and a point being run again; the words core types
  are the labels of the menus.
- C1: a script calls every run entry of core while a campaign of three slowed points is
  under way; C2: who is refused (another run directory, another state of the same one, a
  point's own state), and that nothing is refused after a campaign that ended by an error;
  C3: the same calls while one point is run again.
- I1 to I4: the index file read from disk after a whole run, a stopped one, a point run
  again, as each point of a run over an earlier one ends, a file of before the change, and
  a point whose run did not start.
- E1 to E4: what the Command window is told for four points with one reason, for points
  with other reasons, for a point run again and for a stopped campaign; how the closing
  line names the points.
- W6 to W8 (a display; the third pass): a second session of the same bench with another
  run directory and a session of another bench, one with a block, each at `Netlist and
  Run`, `Recreate`, `Run`, its form's `Run Campaign` and a script's netlist and run, the
  first also with the run key generated with that session used last; Cancel, the session
  window closed and opened again.
- W1 to W5 (a display), driven by invoked menu entries and clicked buttons: the session
  window's menu pressed while a point runs, with the run key generated on the schematic
  window (it starts nothing; what it says is printed, not held); the form picked again
  during the run, a click on its greyed `Run Campaign`, Stop, the form picked once more;
  Cancel and the form opened again; `Run Campaign` during an ordinary run and the note
  after that run's end with nothing pressed; a second session of the same bench whose
  window is minimized when the campaign ends. Each reads the status and the line over the
  status bar (in view, wrapped), the form as a hand finds it, that nothing else was handed
  to the simulator, and the user's next press.

Row W9 (the merge of the fifth round): the second session's bar after a failed run, with
another door's sentence, after a good run and with nothing run; its press refused during
the first session's campaign; what it reads when the campaign has ended. Red on the code
of the merge before that change (`Ready` on the resting colour in the first three).

Every row was seen red on the code before the change (the unrepaired Tcl as a share
directory; `/home/analog/gbs15/R5/C/logs/RED_gui.txt`, `RED_nogui.txt`), and the rows of
the second pass on the first pass's code (`logs2/PASS1_gui.txt`, `PASS1_nogui.txt`), those
of the third on the second's (`logs2/PASS2_gui.txt`, `PASS2_nogui.txt`). Rows R10 and G2 of
`test_ase_campaign_relative_include_1929` held the line once per point and now hold the
ruling above.

## Limits

- A campaign of another xschem process on the same run directory is not seen.
- Doors that netlist or need the editor outside the ones named above are not refused: the
  schematic window's own Netlist and Simulate buttons, the OP Analyzer. Measured by this
  issue's second reader during a campaign (7 December 2026), the same before and after
  this issue; the first three in the user's form, the last two on a stand-in bench:
  - `Netlist` writes only into the editor's own netlist directory; the campaign's run
    directory and the sheet are untouched, and the campaign ends with every point and its
    reference values.
  - `Simulate` raises its own message box (on the machine of the measurement, that it cannot
    execute `xterm`); while the box is up no next point starts, and with this issue's rule
    every session's run entries are refused for as long. The box answered, the campaign goes on.
  - Tools > `OP Analyzer` opens nothing and says nothing while a point is waited for.
  - Tools > `Waveform Viewer` of another session while a point is waited for raises a
    background error `cannot switch to the viewer window (context busy)`.
  - The main window asked to close during a campaign ends the process at once.
- The run key pressed in the window of ANOTHER bench during a campaign was not driven (the
  key of the campaign's own bench was, with a second session the one used last).
- A point being run again cannot be stopped from a form: its sentence says to wait.
- The run key says nothing while a point is waited for (above; Open 9).
- A campaign started by a script through `ase::campaign_run` has no form: it cannot be
  stopped from one (its sentences do not name Stop), and a line it caused in a session
  window, or a sentence in a form's note, stays until that session's next action.
- A form's note that says an ordinary run is under way is lifted when a run started from an
  ASE-L window ends; a run a script started with no callback of the window does not lift
  it (the form's next change does).
- The window's close button on the Campaign form closes it and lets the campaign run on;
  Cancel and OK ask it to stop after the point under way (older; Open 12).
- The closing line is in the Command window. The Campaign form's progress line and the
  Campaign Results rows show a failed point as before (`2 of 2 done — 0 ran, 2 failed`, an
  exit code and dashes).
- An index file written before the second pass that gives a point `-1` beside a results
  file and a value keeps them when another point is run again (nothing in that file says
  whether the point started).
- `Re-run Point` after an axis or a measurement was added or taken away writes the other
  points' rows as `- - -` (the old exit codes are not carried over to other columns; the
  rows used to keep their folder's file and values beside `-`; Open 10).

## Open (the user's to decide)

1. **`Status: Error` over a campaign that is alive.** After a refused press the session
   window reads `Status: Error` with the sentence until the campaign ends, although the
   campaign runs on. It is what the answer card says. The other way: the sentence alone,
   the status left at `Running`.
2. **Who is refused: every entry of every session** while a campaign or a point run again
   is under way (the third pass). That includes `Run` of the netlist that is there in a
   session of another bench or another run directory, which makes no netlist. Found for
   it: before this pass such a `Run`, pressed in a second session window of the bench
   during a point, ran to `Status: Ready` with exit code 0, and the campaign's four points
   had the values of a campaign with nothing beside it; but when that run ends, its
   numbers reach the sheet and the plot through a switch of the editor's window
   (`ase::ui::annot_refresh_after_run`), and the second reader measured that a switch is
   not made while a point is waited for, so for a bench in another window they are
   silently left out (read in the code, not driven to the sheet). So it is refused with
   the rest. The other way: let `Run` of an existing netlist through in a session with
   another run directory.
3. **`Recreate` and `Export for Optimizer…` are refused too** while a campaign of the bench
   runs. Not on the card; they write the same netlist under the campaign.
4. **The other way round turns the status to Error over a run that is alive** (`Run
   Campaign` or `Re-run Point` pressed during an ordinary run). `Netlist and Run` or `Run`
   pressed twice is as before: a note in the Command window, the status left at `Running`
   (issue 1389's choice).
5. **The reason is said at the first point and counted at the end**: two lines for a shared
   reason, so that a long campaign names its reason at once. The other way: nothing until
   the campaign ends, then the one line.
6. **The words** of the sentences and of the closing line, quoted above.
7. **A refused `Run Campaign` is also said in the Campaign form's note**, as its first
   line, and the form grows by the lines the sentence takes until it is next brought up to
   date. Not on the card, which names the session window; added because that window was
   measured to be behind others when the press is made in the form. The other ways: the
   session window alone; or `Run Campaign` greyed, with the reason in the note, for as
   long as a run is under way (the form would have to follow the run's start and end).
8. **The words of the closing line** (the second pass): the point's own folder in a quoted
   line reads `<the point's folder>`; a stopped campaign reads `2 of the 2 points that ran
   failed with the same first error line (…); 2 of the campaign's 4 points did not run:
   …`. And that a campaign a script started names no Stop.
9. **The run key during a point's wait is silent** (older; issue 1764 marks the chord
   idle-only on purpose). To make it say the sentence the mark has to go: one row of the
   editor's table in `src/callback.c` (`set_input_binding_idle` for `ase.netlist_and_run`)
   and the same row of the shipped `src/keybindings.csv`. The key would then speak in every
   busy moment of the editor (`ase: the editor is busy; Netlist and Run was not started.
   Press the key again.` under a dialog or a run that a script waits for), and a user whose
   own saved key file carries the mark keeps the silence. Not done: it changes what a key
   does while the editor is busy. What the silence costs: a puzzled second press. Nothing
   starts, in any session (the one state where the key did start a run during a campaign,
   a second session of the bench with another run directory used last, is closed by the
   third pass), and the menu entries answer.
10. **`Re-run Point` after the axes or the measurements changed**: the other points' rows
    lose their results file and values in the file (they are `- - -`; before the change `-`
    with the folder's file and value). The other way: carry the old rows over as they are.
11. **Another session's window gets back what it showed: done at the merge of the fifth
    round** (the ruling of that round, issue 1940's rule). It went back to the resting
    `Ready` when the campaign that refused it ended: a session that read `Status: Error`
    on red after a failed run of its own read `Ready` then. Now the refusal notes the
    word, the colour and the line the bar shows when its sentence goes up
    (`ase::ui::camp_busy` says it through `ase::ui::entry_refused`), and
    `ase::ui::camp_busy_lift` puts all three back (`ase::ui::status_back`): `Error` on
    red with the line it had, `Ready` on green after a good run, the resting `Ready`
    with nothing run. Only while the sentence still stands: a run or a netlist of that
    session since has written the bar itself. A bar that read `Running` is not given
    that word back: in the campaign's own session it was the campaign's, which has ended
    (the session writes its status after the lift, as before); in another session it
    reads `Running` only while a run of that session is still under way. Row W9.
12. **The window's close button on the Campaign form lets the campaign run on**, while
    Cancel stops it after the point under way (older). To decide: the close button as
    Cancel, or Cancel as the close button.
13. **Session > `Load State` through its dialog during a campaign changes nothing and says
    nothing** (older, beside the item): the dialog comes up, a state is picked, `OK` closes
    it; the session's state is as it was (its run directory stays) and no sentence is
    said. The same on the code before the change (`logs2/before_p_l10_gui.txt` and
    `now_p_l10_gui.txt`). To decide: say why, or load the state for the next run.
