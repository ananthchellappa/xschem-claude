# 2195 — The replay of a session log says how many run lines were refused

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=1`

Item RA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `a-replay-of-the-session-log-does-not-wait-for-a-run-it-started`, option `say`
("The replay says at its end how many run lines were refused because a run was under way,
and that they can be given again"). Found where the items of the run key and of the session
log met in the eleventh round. Receipt: `doc/claude/left_1915_batch/receipts/R12-RA-fix.md`.
Suite: `tests/headless/test_replay_says_refused_run_lines_2195.tcl`.

## What a designer did and saw

The log of a session that ran its bench several times, given to Tools > `Replay action
log...`: the lines run back to back, a replay does not wait for a run. The first run line
starts the run; the next ones meet it still under way and are refused, each with the run
key's own line (`ase: a simulation is already running for <file>; stop it first
(Simulation > Stop)`). The replay ended with fewer runs than the session had made, and
nothing said so at its end.

## What it does now

The replay still does not wait. From its start until the work of its file's run lines is
done it counts the requests that were refused because a simulation was already running,
and then says one sentence in the Command window, after its own `# replayed action log
{<file>}` line and after the refusals:

`# replay of {<file>}: 3 requests were refused while it was carried out, because a simulation was already running (a replay does not wait for a run to end). Give them again by hand when that simulation has ended.`

(for one: `1 request was refused while it was carried out, ... Give it again by hand when
that simulation has ended.`) With nothing refused nothing is said. The cure as written:
after that run has ended, a run line given again starts the next run (row S3 of the suite).

Counted is every refusal said by `ase::run_refuse`, the one place that sentence is said,
while the count is open, whoever asked: a line of the file, or the run key pressed by hand
meanwhile (row S7). So the sentence says "requests", not "its lines". Measured: the run
key's line (rows S1, S2), the session window's own run (row S4), the hand's presses (row
S7). By reading, the same proc serves the session window's other entries (`Run`, and
`Export for Optimizer`, which is refused with the same words) and the two gates of
`src/ase.tcl`.

The older command typed in the Command window, `replay_action_log <file>` (issue 2229),
counts and says the same way (row S8).

A second replay begun while the count of the first is still open closes the first count
first: the work that the first file's run lines left is done there and then, and the first
count is said with the first file's name, before the second file's first line (row C1).

**13 December 2026 (issue 2257, the third repair pass).** A replay no longer starts the
simulations of a log, those of a session opened on a state view included: such a run line
holds nothing of what its netlist was made under, and a reader gave such a log again in
an xschem with one entry of Simulation > LVS changed and got a run on another netlist
over the session's results; each run line given again now says one sentence
(`ase::ui::replay_run_held`) and is counted here with the refusals (rows S1 to S4, S7, S8
and C1 of the suite were turned: no run starts, every run line is counted).

(`replay_run_refused`, `replay_runs_begin`, `replay_runs_door_ended`, `replay_runs_end`,
`replay_runs_say`, `replay_runs_work_left` in `src/xschem.tcl`; one call in
`ase::run_refuse`, `src/ase.tcl`.)

## Limits

- The sentence goes the door's own way, the Command window; where there is none (no
  display) it goes to the error output (issue 2298). That the door answers in the Command
  window alone is issue 1619's Open 4, a written limit of that issue; what the user kept
  there is its Open 5 (the menu wording, and where a replay runs). Since issue 2321 the
  status line of the window the editor is on says a short form of this sentence too.
- The work of a run key's line is done at the editor's next idle moment, after the door has
  come back; the count is closed when no such work is left. It asks about that work again
  `replay_runs(every)` milliseconds apart and stops asking after `replay_runs(asks)` times
  (row U2 pins that the count is then said and closed, and no timer is left). A refusal
  after that is not in the count.
- The count does not tell whose request a refusal was: a run key pressed by hand while it
  is open is in the number.
- Where the first replay's run-line work is still under way when a second replay begins (a
  question of that run is up), the first count is said at once with what it holds, and a
  refusal that comes later is in the second count (by reading; no row).
- `source <file>`, and `replay_action_log` called by a script, say nothing.
- A run line refused for another reason (a campaign, a busy editor, no session) is not in
  the count; each has its own sentence, as before.
- A dialog of ASE-L that a replayed line opens is another matter (the batch's card N47,
  not built here).

## Open (the user's to decide)

1. CONFIRM. The sentence's words (above), as the repair pass left them ("requests ...
   refused while it was carried out"). The card names what it says, not its words.
