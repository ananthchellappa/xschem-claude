# 2258 — An ASE-L session started by `Launch ASE-L` and kept by Session > `Save State` is named in the session log by its state file

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=2`

Item D, part 1, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the decision `launched-session-kept-by-save-state-as` of the live page (the driver's, under
the user's words of 11 December 2026: "keep following your recommendation on any decision
point"; issue 2194, Limits), with the driver's ruling on the plan: the name, never the
write; a replay never writes a state. Receipt:
`doc/claude/left_1915_batch/receipts/R14-D-fix.md`. Suite:
`tests/headless/test_ase_kept_state_named_in_log_2258.tcl` (its rows L and R read the
session log: they run under `tests/headless/run_suites.sh --logdir`).

**13 December 2026, the third repair pass of issue 2257: a replay starts no simulation.**
After a replay the kept state is loaded into the session and the session carries its
name; the simulations of the log are sentences; the results in the run directory are the
ones that were there. What was built: the kept state's line stays as it was (the name,
never a write), and it is held back, with one sentence, while a simulation is running in
the session's run directory. What was taken back: that the line made the session's later
run lines "live" for a replay to run.

## What a designer did and saw

Tools > `Launch ASE-L`, the bench set up in the session window, Session > `Save State`
with a view's name (the form asks Library, Cell and View: it is the tree's "Save State
As"), then Simulation > `Netlist and Run`. The window's title lost `(unsaved)` at the
save, but in this xschem the session keeps the name it was launched under,
`<library>/<cell>/(unsaved)`, so the run's line in the session log stayed

`# not replayed: ase::ui::do_run <session>: this session's setup is not in the log`

and the log given again (Tools > `Replay action log...`) repeated the edits of the sheet,
left the session `(unsaved)` on the default setup and said nothing of its runs. It is the
way the user starts their own sessions.

## What it does now

The first save of such a session, pressed in the form (`OK`, or `OK` at its question
`State ... exists. Overwrite?`), writes one line after the save is done:

`ase::ui::state_kept_replay <session> <state file> <library> <cell> <view>`

The session's run lines are the same before that save and after it
(`ase::ui::unsaved_session_did do_run <session>`, the name the run of a session named
`(unsaved)` is written under: issue 2257, the last pass). Given again, a run's line
starts nothing and says one sentence; the kept state's line puts the state into the
session.

**The pick of Session > `Save State` writes no line**, as the picks of Load State and Run
Directory (issue 2257): a log given again leaves no `Save State` form open (rows D1, L1,
R1; row D2257-SD7). A save that is not the first of a launched session therefore leaves
nothing in the log at all: a replay never repeats a save.

**The line given again writes no file.** It reads the state file the session wrote into
the session of that name (no dialog, no question, the editor's window given back) and,
where that session has no state file of its own, the session takes the file as its own,
as the save did: the title loses `(unsaved)`, the status bar names the view. Measured in
a fresh xschem: no simulation, the session on the kept setup under the kept state's
name, the two run lines' sentences counted, and the state file byte for byte and by its
time as it was (rows U3, R1).

**While a simulation is running in the session's run directory** (a run by hand) the
line of a replay is not carried out: `ase: the state <file> was not put into <session>: a
simulation is running in its run directory, and a replay changes no setup under a run.
Load it by hand when the run has ended.` (issue 2257; row D2257-X1U3 and X1R10 of
`tests/headless/test_ase_replay_starts_no_simulation_2257.tcl`).

**Where it cannot do its work**, as the load's line of issue 2257: a session that is not
open says the one sentence and the replay goes on; a state file that is not there stops
the replay at the line with the sentence that names the file and makes no file or folder
(rows U4, U5, R2).

(`ase::ui::state_kept_replay`, new; `ase::ui::do_save_state_as`,
`ase::ui::save_state_dialog`, changed; `ase::ui::answer_logged`, `ase::ui::load_state_replay`
and `ase::ui::replay_setup_held` are issue 2257's; all in `src/ase_window.tcl`.)

## Limits

- **A log written before this issue** holds the form's opening
  (`ase::ui::save_state_dialog <session>`): given again it puts the Save State form up and
  leaves it open, as it did. So does the door's name typed in the Command window.
- **Only the first save of a launched session writes the line** (the save that gives the
  session its state file). A later save onto the same view, a save of that session to
  another view, and every save of a session opened on a state view write no such line, as
  before; a replay never repeats a save.
- **The file is read as it is at the replay**: where the session saved again later, the
  replay loads the later content at the place of the first save.
- **What was set up in the settings forms before the save is in no line** (the card's
  option `all-forms` was not chosen): a replay has it only through the kept state's file.
- **The line is written by the form's own buttons only**: `ase::ui::do_save_state_as`
  called by a typed line, a `source` or a script keeps the line its wrapper writes (a
  replay of THAT line writes the state, as before).
- **A session kept through the question of a close** (`Save State?` answered `Yes` at
  Session > `Close`, then the form's `OK`) writes the kept state's line and THEN the
  close's own line (`ase::ui::close_request <session>`): the line written inside the wait
  of the close does not take the close's line out of the log (`ase::ui::answer_logged`
  gives the log's note back as it found it). Given again, the session reads the state and
  is closed with no question (rows L2, R3). The same road at a Quit is by reading; not
  driven.
- **The sentence of a run line stands over the session window's status bar only until
  the status changes next** (issue 2257, Limits): after a replay of "run, Save State, run"
  the second run's sentence stands there; the Command window holds both.
- **Where the door's sentences stand.** A replay that stopped at the kept state's line
  (its file not there) says so in the Command window, and that
  window can lie under the others at that moment (measured by the second reader at
  1366x768 and 1920x1080: the lowest window, under the main window; in view were the
  session window `(unsaved) *` with `Status: Ready`, the Simulation Log and the Waveforms
  window, and nothing that said the replay had stopped). Not cured here.
- **A session of that name that is open and was changed by hand** takes the file's setup
  at the line where the replay door's one question was answered `Yes` (the door asks
  first where it is given by hand: issue 2257, "The door of Tools > `Replay action
  log...` asks once for a changed session too"), or where the door asks nothing (a
  script, no display, a line of another replayed file).
- **The view's name in the line** is what the session's status bar shows after the replay;
  the file is found by its full path, not by that name.

## Open (the user's to decide)

1. CONFIRM. At a replay the session TAKES the file as its own (the title and the status
   bar read as in the session, and Session > `Save State` with the same name then saves
   onto it with no question, as it did in the session). The other way: the line only
   reads the file and the session stays `(unsaved)`.
2. CONFIRM. The line's name and words, and that it shows in the Command window (the same
   question as issue 2120, Open 1, which is not decided here).
