# 2298 — Replay: while the replay runs, the door holds the editor's own Simulate, Netlist and OP Analyzer

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=1`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: the rule that a replayed log starts no simulation and stops none (ASE-L's card `replayed-log-starts-no-simulation` of the live page; the user's own words on it are in `/home/analog/gbs15/R14/rulings14_user_1213.md`: answered `ok`), carried to the editor's own lines and to the OP Analyzer's by the driver's note of 2026-12-13 in `/home/analog/gbs15/R14/C/EXTRA.txt` (the page's card `replay-door-holds-the-editors-simulate-and-netlist-lines` is the driver's, which the user can still overrule), and the closing reader's findings on item D (`/home/analog/gbs15/driver/verify14_D4.md`, F1 and F2). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_replay_holds_editor_simulate_and_netlist_2298`,
red first). The editor's doors write live lines: the menu bar's `Netlist` (`xschem netlist
-erc`; the netlist keys write `xschem netlist ...`), the menu bar's `Simulate`
(`simulate_from_button`), a typed `xschem simulate`, Tools > `OP Analyzer` (`opaw::key`). The
toolbar's Simulate button writes no line. Given again through Tools > `Replay action
log...` or by `replay_action_log <file>` typed: the netlist was written anew in the netlist
folder and the editor's simulator was started twice; with a simulation under way the
replayed `simulate_from_button` STOPPED it; the analyzer was opened (it starts a simulator
of its own).

## What it does now

WHILE THE REPLAY RUNS none of it is done: `simulate_from_button`, `simulate`, the
dispatcher's `netlist` branch (`replay_line_held()`) and `opaw::key` ask `replay_editor_held`,
which says one sentence in the Command window with the entry to press and hands the line to
the door's count under its own kind (issue 2299). The same command by hand or from a script,
with no replay under way, runs as before.

THE RULE IS OF THE REPLAY, NOT OF THE LINE: nothing the replayed file sets going while the
door runs it. The test is the door's own flag (`replay_under_way`: the engine is reading a
file, `replay_files_under_way`), whoever calls. It was the level of the caller: a log whose
lines made a proc of three lines and called it, or used `namespace eval`, started the
editor's simulator and wrote its netlist (measured on 2026-12-14, the cases `e` to `i`, `l`, `m`,
taken red first: 1 start each; row `R2298-E8` had pinned the proc's netlist as good, and is
turned).

The program's own reads of the netlist (`xschem netlist -noalert`: the Cellview window's
traversal, the OP annotation's save block, ASE-L's own) are held only as a line of the file
itself, so that a product's proc a line calls is not left with half its work done: `cellview`
and `op_annot::_oracle_run` given as lines of a log were driven through the door before and
after the change (rows `E10`, `E11`: the window comes, the traversal's netlist and the
block's deck are written, both times). ASE-L's own held lines (issues 2194, 2195, 2258) are
as they were.

WITH NO COMMAND WINDOW (a batch run, `--nogui`) the held line's sentence and the door's end
sentence go to stderr (`replay_say`), where they went nowhere: a script that replays a log
had no word that a line was held (row `B1`). The hold itself is the same there. With no
display the end sentence is said when the door comes back (`replay_runs_door_ended`), and
so before the door's own line `# replayed action log {...}`: it waited for an idle moment
of the event loop, which a batch script that ends without `update` never reaches (measured
on 2026-12-14: the two lines' sentences on stderr and no end sentence; row `B1` now ends
without `update`). With a display it is said at the idle moment after the door's own
outcome, as before.

## Limits

- A log given to `source` is no replay: its lines run, as before.
- WHAT FIRES AFTER THE DOOR HAS COME BACK IS NOT HELD: a timer the file set (`after 300
  simulate_from_button`) or an idle script, once the replay has ended, starts the simulator
  (measured on 2026-12-14, the cases `j_after`: 1 start and the netlist written; `k_afteridle`: 1
  start; the same after the change). The rule ends with the replay.
- A HAND'S OWN PRESS WHILE A REPLAYED LINE WAITS in the event loop (no box holds the pointer
  then) is held and counted as the replay's: the hand presses Simulate, then Netlist, in
  the menu bar; neither is carried out, each gets the sentence that names the entry the
  hand has just pressed, and the end sentence counts both (measured on 2026-12-14, the cases
  `q_handpress`, and `s_handstop` for the hand's Stop). The boxes a replayed line puts up
  hold the pointer, so the road is narrow. Left as it is.
- `xschem netlist -noalert` inside a proc the file made, or inside `namespace eval`, is
  taken for the program's own read and is carried out (the option is the mark; nothing
  else tells such a call from `cellview`'s). As a line of the file itself it is held.
- The netlist keys' lines are held by the same branch: read, not driven.
- The simulator's start, the stop and the analyzer's window are stood in for in the suite:
  no simulator is started by it.

## Open (the user's to decide)

1. CONFIRM. The four sentences' words (`replay_editor_held`).

## What changed that nobody asked for

- Without a Command window the sentences of a held line and the door's end sentence are
  written to stderr (`replay_say`). A batch script that replays a log sees them there.

## Tests

`tests/headless/test_replay_holds_editor_simulate_and_netlist_2298.tcl` (rows `E` on the display arm):
rows `R2298-E1` to `E11`, `B1`, `Z`. Row `B1` starts a second xschem with `--nogui` and runs on
every arm; the suite is in both lists of `tests/run_regression.tcl`.
