# 2257 — Session > `Load State` and Setup > `Run Directory…` write what they were answered with into the session log

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=13`

Item D of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `looked-into-a-log-of-an-ase-l-session-given-again-opens-its-dialogs-and-answers-none`,
option `answers`, for its four doors: Session > `Load State` and Setup > `Run Directory…`
(part 1), Results > `Save…` and Results > `Select…` (part 2, below under its own heading).
Receipt: `doc/claude/left_1915_batch/receipts/R14-D-fix.md`. Suites:
`tests/headless/test_ase_load_and_rundir_write_answer_2257.tcl` (what the first two doors
write), `tests/headless/test_ase_replay_starts_no_simulation_2257.tcl` (what a replay does
with the lines of a run and of a stop, and with a session's setup under a run) and
`tests/headless/test_ase_results_save_select_write_answer_2257.tcl` (part 2); their rows
that read the session log run under `tests/headless/run_suites.sh --logdir`.

**13 December 2026, the third repair pass: a replay starts no simulation, stops none, and
changes no setup under a run.** After a replay the state is loaded and the run directory
set; the simulations of the log are sentences; the results in the run directory are the
ones that were there. What was built: the lines of a run and of a stop, given again, say
one sentence each (over the ASE-L window's status bar and in the Command window, counted
at the replay's end), and the lines that load a state, name a kept state or move the run
directory are held back while a run is under way in that run directory. What was taken
back: the three rules that let a replayed run line start its run (the note that decided
which run line was live, one run of a session per replay, the netlist's options on the
run's line with the simulator's entry), because each of three readings found a road on
which such a run ended with one setup's name over another setup's results.

## What a designer did and saw

Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`, a state chosen, `OK`;
Setup > `Run Directory…`, a folder typed, `OK`; Simulation > `Netlist and Run`. The session
log held, for these four steps:

```
ase::launch_for_current
ase::ui::load_state_dialog <session>
ase::ui::rundir_dialog <session>
ase::ui::set_rundir <session> <folder>
# not replayed: ase::ui::do_run <session>: this session's setup is not in the log
```

Given again in a fresh xschem (Tools > `Replay action log...`), that log left the `Load
State` browser and the `Run Directory` dialog standing open, loaded no state and started
no run.

Why: each of the two entries returns when its dialog is up, and the wrapper of every menu
pick writes the entry's own command where nothing else was written: the OPENING. What `OK`
did later was in the log only for the run directory. And the run's line of a session made
by `Launch ASE-L` was a comment (issue 2194), which a replay passed over without a word.

## What it does now

- **The pick of the entry writes no line.** Session > `Load State` and Setup > `Run
  Directory…` picked in the ASE-L window's menu, then `Cancel`, Escape or the window's
  close button: nothing in the log. A pick that is refused (a campaign of the session
  under way) writes nothing either.
- **The load writes one line when it is done:**
  `ase::ui::load_state_replay <session> <state file>` (the file by its full path), from
  the browser's `OK`, or from the `OK` of the question `Discard unsaved edits of this
  session and load ...?`. That question given up, and a load that fails, write nothing.
  A session opened on a state view writes the same line when another state is loaded
  into it (row U4b): a replay then loads what the session loaded, not the view it opened on.
- **The run directory's line is the one it had:** `ase::ui::set_rundir <session> <folder>`,
  written at `OK` on another folder; `OK` on the folder that already stands writes nothing.
- **A run's line is a live line for every session:** `ase::ui::do_run <session>`
  (`ase::ui::do_run_existing <session>` for Simulation > `Run`), and `ase::ui::do_stop
  <session>` for a Stop that stopped a run. For a session named `(unsaved)` (the one
  Tools > `Launch ASE-L` makes; it keeps that name in this xschem after Session > `Save
  State` too) the three are written under a name of their own,
  `ase::ui::unsaved_session_did <entry> <session>` (`<entry>`: `do_run`,
  `do_run_existing`, `do_stop`; "The last pass" below). A press that was refused is the
  comment `# refused: ...` (issue 2194). Netlist > `Recreate`: Limits.
- **The folder's line given a session that is not open** says the sentence of the run
  doors and answers 0; the replay goes on.

The four steps above now write:

```
ase::launch_for_current
ase::ui::load_state_replay <session> <state file>
ase::ui::set_rundir <session> <folder>
ase::ui::unsaved_session_did do_run <session>
```

**Given again in a fresh xschem** that log makes the session, loads the state with no
browser and no question and sets the folder; no dialog is left open; NO simulation is
started, and the run's line says its sentence (row R1). The load's line gives the editor
back the window it stood in: a load that opens the Waveforms window leaves that window
current, and the next line of the log would have gone there (row SD8).

**A replay starts no simulation, stops none, and changes no setup under a run** (the
third repair pass; suite `test_ase_replay_starts_no_simulation_2257`).

- **A run's line given again starts nothing**, for a session made by Tools > `Launch
  ASE-L`, for one kept by Save State, for one opened on a state view, and for a line of
  an older log (the run key's own name too). It writes no netlist and no deck. It says
  `ase: the simulation of <session> was not run again: a replay starts no simulation. Press Simulation > Netlist and Run to run it.`
  (`... Press Simulation > Run to run it.` for the line of Simulation > `Run`) in a line
  over the session window's status bar, whose status word stays as it was, and in the
  Command window; the sentence at the replay's end counts it.
- **A Stop's line given again stops nothing**:
  `ase: Stop was not carried out for <session>: a replay stops no simulation. Press Simulation > Stop to stop a run that is under way.`
  A run you started by hand before giving the log goes on.
- **While a simulation is running in the session's run directory** (your run by hand, a
  campaign, another session's run in the same folder), the lines of a replay that would
  load a state into that session, name its kept state or move its run directory are not
  carried out:
  `ase: the state <file> was not put into <session>: a simulation is running in its run directory, and a replay changes no setup under a run. Load it by hand when the run has ended.`
  `ase: the run directory of <session> was not moved to <folder>: a simulation is running in its run directory, and a replay changes no setup under a run. Set it by hand when the run has ended.`
  Each is counted. Your run ends with its own results under its own setup (row X1R10).
  With no run under way these lines are carried out.
- **So after a replay** the session window shows the setup the log's lines made (the
  state loaded, the folder set, the kept state's name), with no status of a run, and
  every file of the run directory has the bytes and the time it had (rows X1R1 to X1R9:
  each kind of session with one run and with two, a session closed and launched again on
  the same folder, a session opened on a state view with an entry of Simulation > LVS
  changed first, an older log, the tree's stand-in simulator held or not).
- **By hand, from a script and typed in the Command window, outside a replay**, every one
  of these commands does what it did. A replay is: a line of a file that
  `replay_action_log` is carrying out (the menu's door, the command typed, a script's own
  call of it).
- **What to do**: press Simulation > `Netlist and Run` in the session window when the
  replay has ended.

**What the line does where it cannot do its work:**

- the session of that name is not open in this xschem: the sentence of the run doors,
  `ase: no ASE-L session named <session> is open in this xschem; the line was not carried
  out.`, and the replay goes on (no line of that session can then do anything; row R5);
- the state file is not there: the line raises, so the replay stops at it and the door
  says
  `# replay STOPPED in {<log>}: ase: the state file <file> is not there; nothing was loaded. Put it back and give the log again in a fresh xschem.`
  The lines after it are not carried out, and the session is left on the default setup
  (row R3). The cure as written is row R1: the file there, a fresh xschem;
- the file is there and is a list of odd length: the loader's own sentence (`ase:
  malformed state file (odd-length list): <file>`), then the replay stops with `ase: the
  state <file> was not loaded.` (row U2b). A file that is a list of EVEN length, an empty
  file too, is merged over the default setup and loads as a state (the loader is older and
  is not changed; by hand the dialog does the same): the replay goes on, the session's
  design is then empty, no run follows, and a run line after it is refused with `ase:
  cannot find the schematic of this session's design in the libraries: put its file back,
  or name the design in Setup > Design?`, which names the design and not the damaged file
  (measured by the second reader, files of 0 bytes and of two words);
- **a run directory that is not there at the replay** stops nothing: the folder's line
  sets it, and the session makes the folder, empty, as it does by hand (row R4).

(`ase::ui::menu_opening_unlogged`, `ase::ui::answer_logged`, `ase::ui::load_state_answered`,
`ase::ui::load_state_replay`, `ase::ui::replay_unsaved_sessions`, `ase::ui::no_session_said`,
`ase::ui::replay_under_way`, `ase::ui::replay_held_said`, `ase::ui::replay_run_held`,
`ase::ui::replay_setup_held`, new; `ase::ui::load_state_dialog`, `ase::ui::load_state_ok`,
`ase::ui::rundir_dialog`, `ase::ui::set_rundir`, `ase::ui::do_run`,
`ase::ui::do_run_existing`, `ase::ui::do_stop`, `ase::ui::run_for_current`,
`ase::ui::run_entry_logged`, `ase::ui::run_line_logged`, changed; all in
`src/ase_window.tcl`. `replay_unsaved_windows` and `replay_unsaved_names` in
`src/xschem.tcl` each ask `ase::ui::replay_unsaved_sessions`. `src/ase.tcl` is not changed.
Built by the earlier passes and taken out by the third: `ase::ui::state_line_logged`,
`ase::ui::setup_note_mark`, `ase::ui::setup_note_up`, `ase::ui::setup_note_seen`,
`ase::ui::setup_note_is_up`, `ase::ui::setup_note_kept`, `ase::ui::replay_serial`,
`ase::ui::replay_ran_up`, `ase::ui::replay_ran_said`, `ase::ui::netlist_opts_said`,
`ase::netlist_opt_names`, `ase::netlist_opts_now`, `ase::netlist_opts_diff`, and the second
word of `ase::ui::do_run` and `ase::ui::do_netlist_recreate`.)

**The door of Tools > `Replay action log...` asks once for a changed session too** (issue
2240's question). With an ASE-L session open that reads as changed (its title has `*`)
the box `Replay action log` comes before the log's first line and names it: `This session
holds unsaved work (ASE-L setup of <cell>). A replayed log can load other sheets over it.
Replay here anyway?`. `No`: nothing of the log is carried out, and the session keeps its
unsaved setup (row SD9). Before, the load's line replaced that setup unasked. The question
is asked where issue 2240 asks it (the menu's entry, the door typed by hand, the palette),
never inside a replay and not without a display.

## Part 2: Results > `Save…` and Results > `Select…`

(Suite `test_ase_results_save_select_write_answer_2257`.)

**What a designer did and saw.** In the ASE-L window Results > `Save…`, a name, `OK`;
Results > `Select…`, a result picked, `Select`. The session log held the two OPENINGS
(`ase::ui::rsave_dialog <session>`, `ase::ui::rsel_dialog <session>`) and the pick's line
(issue 2120), and nothing for the save. Given again, the log left both dialogs open.

**What it does now.**

- **The pick of either entry writes no line.** `Cancel`, `Close`, Escape or the window's
  close button after it: nothing in the log (row P2L1).
- **The save writes one line when it is done**, from the dialog's `OK` or from the `OK`
  of `<name> exists. Overwrite?`:
  `ase::ui::rsave_replay <session> <name> <Directory> <source> <the Comment's lines>`.
  `<Directory>` is the folder of the dialog's field as a whole path (the third repair
  pass: a folder typed without its root was written as typed, and the log given again
  from another working folder named another place; row P2L6); `<source>` is the results
  file that was copied and its time. A save that is refused, a question given up and a dialog
  closed write nothing (row P2L2).
- **The pick of a result writes the line it had** (issue 2120):
  `ase::ui::rsel_replay <session> <file> <analysis> <kind of row>` (row P2L3).
- **Given again, the save's line saves only what can be the session's save**: the results in view are that file with that time, and no saved
  result of that name is there. It NEVER writes over a saved result: where the name is
  there (the session's own save, as a rule) it says
  `ase: the replay did not save the results as '<name>' again (a saved result of that name is there, and a replay writes over none); it goes on, and Results > Save saves them by hand.`
  and writes nothing (row P2R1: every file as it was). Where other results are in view
  (a run was made since) it says `(the results in view are not the ones the session
  saved)` and saves nothing (row P2R3). With the saved result taken away and the same
  results in view it is saved again, with its comment (row P2R2). Either way the replay
  goes on.
- **The Directory of the dialog is taken as `OK` took it**, whether or not the copy is
  made: the session's Directory of saved results is then the designer's (rows P2U1,
  P2R6).
- **The pick's line given again** selects that result with no dialog (row P2R4, and
  issue 2120).
- **A replay starts no simulation** (above), so a save that followed a run of the
  session names results a replay does not make again: its line says `(the results in view
  are not the ones the session saved)` and saves nothing; the pick's line selects the
  results that are there (row P2R7). Neither line is counted by the replay's end sentence.

(`ase::ui::rsave_source_mark`, `ase::ui::rsave_dir_taken`, `ase::ui::rsave_replay`, new;
`ase::ui::rsave_dialog`, `ase::ui::rsave_ok`, `ase::ui::rsel_dialog`,
`ase::ui::rsel_replay`, changed; all in `src/ase_window.tcl`. `ase::ui::rsel_commit` is
not changed: it notes the selection as before.)

## The last pass (13 December 2026)

The closing reader measured two things the third repair pass had made (its report F3 and
F5), both about the live run and stop lines of a session named `(unsaved)`: an xschem of
before this rule, given such a log, started a simulation of the DEFAULT setup at
`ase::ui::do_run <session>` and stopped a run by hand at the stop's line, where the
comment of before did nothing; and this xschem did the same when the log was handed to
`source`, because the rule is tied to a replay under way and a `source` is none. The
user answered on 13 December 2026 that a replayed log starts no simulation and stops
none, and that a replay holds Netlist > `Recreate` too.

- **The run and the stop of a session named `(unsaved)` are written under a name of
  their own**, `ase::ui::unsaved_session_did <entry> <session>`. That line starts nothing
  and stops nothing by any road: given again by a replay, handed to `source`, typed in
  the Command window. It says the sentence the door says at a replay, over the session's
  bar and in the Command window, and inside the replay door it is counted with the held
  lines. An xschem of before does not know the name: its replay stops at that line with
  `invalid command name`, as it does at the load's line, and starts nothing (measured
  once with the tree of before the batch; no row). The entries of the session window and
  the run key call the doors themselves, as before. Rows X1U4, X1L4, X1S1 (the product's
  own log by `source`: 0 simulations), X1S2 (a run by hand is not stopped by the stop's
  line given by `source`).
- **For every other session the lines are as they were**: `ase::ui::do_run <session>`,
  held at a replay, carried out by hand, typed and by `source` (older).
- **A replay holds Netlist > `Recreate` too** (Limits; row X1R11).
- **The run key's line of an older log with NO session open** names the cure that can be
  followed:
  `ase: the simulation asked for by the run key's line was not run again: a replay starts no simulation. No ASE-L session is open for this design: use Tools > Launch ASE-L (or open its ngspice_state view), then press Simulation > Netlist and Run.`
  (row X1U5; it said `Press Simulation > Netlist and Run` with no window to press it in).
- **Two sessions, a run by hand under way in one** (row X1R12): with the same run
  directory the other session's load and folder lines are held; with another run
  directory they are carried out; the run is never stopped.

## Limits

- **A log written before this issue replays as it did**: its lines
  `ase::ui::load_state_dialog <session>` and `ase::ui::rundir_dialog <session>` open the
  two dialogs and leave them open (row R2).
- **A door's name typed in the Command window** (`ase::ui::load_state_dialog <session>`) is
  written as typed, as before, and a replay opens its dialog. Only the menu's pick is
  taken out of the log.
- **The load's line is written by the dialog's own buttons only.** `ase::ui::load_state_ok`,
  `ase::ui::load_state_answered` or `ase::ui::do_load_state_from` called by a typed line, a
  `source` or a script keep the line their wrapper writes (a typed line that did work
  first is never taken out of the log: issue 2171).
- **What the settings forms, the `Temp` field and the panes changed is not in the log**
  (the card's option `all-forms` was not chosen): a replay loads what the state's FILE
  holds. It starts no simulation, so it runs none of it over the session's results.
  Where the session ran after such a change (`85` typed, a run), the session window
  after the replay reads the FILE's figure (`T=27 C`) beside the results the session
  made at 85 degrees: the status word is `Ready`, never the green of a run that ended,
  and the line over the bar says that the simulation was not run again. (The log of that
  road is, line for line, the log of the road without the `85`: rows R1 and X1R2 hold
  what a replay does with it.)
- **The line over the status bar goes when the status changes next**: a later line of the
  log that loads a state, your next press. The Command window and the count at the
  replay's end keep the sentence. With a log of two runs and a load between them only
  the last run's sentence stands over the bar at the end. Where several lines of one
  session are held (a load, a folder and a run under another session's run), only the
  LAST sentence stands over the status bar; the Command window holds every one.
- **A replay holds Simulation > Netlist > `Recreate` too** (the last pass, on the user's
  answer of 13 December 2026): its live line `ase::ui::do_netlist_recreate <session>`,
  given again, writes no netlist, says
  `ase: the netlist of <session> was not written again: a replay writes no netlist. Press Simulation > Netlist > Recreate to write it.`
  and is counted with the held lines; the netlist file in the run directory has the
  bytes and the time it had (row X1R11). Called by hand, typed or by `source` it writes
  the netlist, as before. For a session named `(unsaved)` the entry's line stays the
  comment issue 2194 gave it, `# not replayed: <line>: a log writes no netlist of a
  session named (unsaved)` (the reason it had, `this session's setup is not in the log`,
  was untrue after Save State).
- **The other lines of a log are carried out as before**, also under a run by hand: the
  line of Session > `Close`, of Results > `Save…` and `Select…`, of the plot destination,
  of the tick of Results > `Auto Plot Outputs After Simulation`. Held back under a run are
  the load's line, the kept state's line and the folder's line.
- **The rule is built at the doors of a session's run** (Netlist and Run, Run, the run
  key, Stop). `Run Campaign` and `Re-run Point` are buttons of forms and write no line of
  their own, so a log holds none; a call of one typed in the Command window
  (`ase::ui::camp_run <session>`), like any typed command that starts a simulation by
  another road, is written as typed and carried out by a replay as before.
- **A press of your own made while a log is being carried out** is held like a line of
  the log, with the same sentence.
- **A script's own call of `replay_action_log` is a replay too**: its run lines start
  nothing and say their sentences; it has no end sentence (that is the door's).
- **The file is read as it is at the replay**: a state saved again under the same name
  since the session is the one that is loaded.
- **A session of that name that is open and was changed by hand** takes the file's setup
  at the load's line (row U3) when the door's one question was answered `Yes`, or where
  the door asks nothing (a script, no display, a line of another replayed file).
- **The replay door's end sentence counts these lines under its own words**, `...
  refused while it was carried out, because a simulation was already running (a replay
  does not wait for a run to end) ...` (issue 2195), although no simulation is running
  then: the true reason and the cure are in each line's own sentence, above it in the
  Command window. The end sentence's words are the replay door's and were not changed
  here (Open 9).
- **With the cursor in the session window's `Temp` field, the box of the replay door's
  question (`Replay action log`: `This session holds unsaved work ...`) does not take the
  keyboard** (issue 2227's rule: a box takes the keys only from the sheet): Escape and
  Return go to the field and the box stands. Press its button with the mouse.
- **Where the door's sentences stand.** A replay that stopped at a state's line says so in the Command window, and that window can lie under the others
  at that moment (measured by the second reader at 1366x768 and at 1920x1080: it was the
  lowest window, under the main window). Nothing in the windows in front says that the
  replay stopped. Not cured here: it is one case of a sentence said in the Command window
  while that window lies under the main window.
- **Part 2. A replayed save never writes over a saved result, also where the session
  answered `OK` to `<name> exists. Overwrite?`**: the line says its sentence. Give the
  save again by hand.
- **Part 2. "The same results" is the results file's name and its time in seconds**, not
  its bytes: a file written again within the same second by another run would pass.
- **Part 2. A log of before this issue replays as it did**: its lines
  `ase::ui::rsave_dialog <session>` and `ase::ui::rsel_dialog <session>` open the two
  dialogs and leave them open (row P2R5). A door's name typed in the Command window is
  written as typed, and a replay opens its dialog.
- **Part 2. The save's line is written by the dialog's own buttons only**;
  `ase::ui::rsave_ok` called by a typed line or a script keeps the line its wrapper
  writes.
- **Part 2. A Directory in a log of before the third repair pass** that was typed without
  its root is taken from the working folder of the xschem that replays, as before.
- **Part 2. The pick's line reads the results file as it is at the replay** (issue 2120):
  with no run of the replay, those are the results that were in the folder.
- **The other dialog entries of the ASE-L menus** (the ten settings forms, Results >
  `Delete…`, Setup > `Simulators…`, Tools > `Export for Optimizer…`) write their opening
  as before: the card names four doors. Session > `Save State` writes none (issue 2258).
- **With no display** the entries are not there; the lines replay (the session is made
  with no window), and the sentences of a line reach neither stream (older: the notice
  channel).

## Open (the user's to decide)

1. CONFIRM. A state file that is not there STOPS the replay at the load's line. The other
   way: the replay goes on and every run line of that session is refused with a sentence.
2. CONFIRM. The words of the two sentences above.
3. CONFIRM. The load's line shows in the Command window, as the run directory's line does
   (the same question as issue 2120, Open 1, which is not decided here).
4. OPEN. A door's name typed in the Command window, and the other dialog entries of the
   ASE-L menus, still write their opening (Limits).
5. CONFIRM (the driver's ruling of 13 December, the third repair pass). A replay starts
   no simulation, stops none, and changes no setup under a run; each such line is one
   sentence. The other ways that were built and taken back: a run is replayed where the
   log's own lines made its setup (the note); one run of a session per replay; the
   netlist's options and the simulator's entry on the run's line.
6. CONFIRM. The words of the sentences of that rule (above).
7. CONFIRM (the last pass). The words of the sentence of a held Netlist > `Recreate`
   and of the run key's line with no session open. (That a replay holds Netlist >
   `Recreate` is the user's answer of 13 December 2026.)
8. OPEN. The words in the door's question for a changed session (`ASE-L setup of <cell>`),
   and that the question's second sentence still speaks of sheets (`A replayed log can
   load other sheets over it`): the sentence is the replay door's.
9. OPEN. The replay door's end sentence gives "a simulation was already running" as the
   reason for every line it counts, also for a run line that a replay never starts
   (Limits). The other way: words that fit every counted line. The words are the replay
   door's (item C).
10. OPEN. "A replay" is also a script's own call of `replay_action_log`. The other way:
    only the door of Tools > `Replay action log...` and the command typed by hand.
11. CONFIRM (part 2). A replayed save writes only where it can be the session's save
    (the same results file by its name and time, a name that is free), never over a
    saved result, and takes the dialog's Directory either way. The other ways: write
    over as the session's `OK` did; or never save at a replay and always say so.
12. CONFIRM (part 2). The words of part 2's sentence.
13. CONFIRM (the last pass). The name `ase::ui::unsaved_session_did <entry> <session>`;
    that the line says the replay's sentence on every road, typed by hand too; and that
    Netlist > `Recreate` of a session named `(unsaved)` stays a comment (the other way:
    a live line under the same name).
