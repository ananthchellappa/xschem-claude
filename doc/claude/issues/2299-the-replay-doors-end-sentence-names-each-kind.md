# 2299 — Replay door: the end sentence names each kind with its own words and count

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=1`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: the driver's note of 2026-12-13 after item D (`/home/analog/gbs15/R14/C/EXTRA.txt`: the end sentence's reason was untrue for the lines the rule holds; findings F2, F4, F5 of item D's readers). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

The replay door counts what a replay did not carry out and says one sentence at its end.
Since a replay starts no simulation (issue 2257), the lines it counts are mostly lines it
HELD, and the sentence said of all of them `N requests were refused while it was carried
out, because a simulation was already running ... Give them again by hand when that
simulation has ended.`: untrue for a run line that a replay does not run again, for a stop
and for a netlist. After the replay the window showed the loaded setup beside earlier
results, with no word of whose results they were.

## What it does now

`replay_run_refused` keeps the count by kind and `replay_runs_say` names each kind that was
counted: simulations of ASE-L not started (`their lines above say what to press`: the
sentence named `Simulation > Netlist and Run` for every such line, also for a line whose
own sentence says `Run`, and for a design with no session open, whose own sentence says to
launch ASE-L first; it names no entry now and points at each line's own sentence),
simulations of the editor not started (press Simulate in the menu bar), stops not carried out, netlists
not written, OP Analyzer windows not opened, lines held back because a simulation was
running in their run directory, requests refused because a simulation was already running
(give them again by hand when it has ended). Where a held kind was counted it adds `A replay
starts no simulation, stops none and writes no netlist.`; where a simulation was not
started, `The results in the run directory are those of earlier runs, not of this replay.`
ASE-L's held lines come through one proc with their sentence
(`ase::ui::replay_held_said`), and the sentence's own words name the kind. With no Command
window the sentence goes to stderr (`replay_say`; issue 2298).

## Limits

- The kind of an ASE-L line is read from its sentence: a sentence reworded without its
  words (`a replay starts no simulation`, `a replay stops no simulation`, `a replay writes
  no netlist`, `a replay changes no setup under a run`) is counted as a refusal. Row `K1`
  reads every such sentence from the tree's own text and goes red then.

## Open (the user's to decide)

1. CONFIRM. The sentence's words.

## Tests

`tests/headless/test_replay_end_sentence_names_each_kind_2299.tcl` (every arm): rows `K1`
to `K6`. Turned: `test_replay_says_refused_run_lines_2195` rows `S1` to `S4`, `S7`, `S8`,
`C1` (and again for the words of the `run` kind, with rows `K2` here); the tip
`replay-says-refused-run-lines`; and the line `endsaid` of three suites of
ASE-L's replay (`test_ase_replay_starts_no_simulation_2257`,
`test_ase_load_and_rundir_write_answer_2257`, `test_ase_kept_state_named_in_log_2258`),
which read the count of the old sentence and now add up the counts of the sentence's parts.
