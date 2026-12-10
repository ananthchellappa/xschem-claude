# 2125 — The run key's line in the session log is live only when the press starts the run

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=1`

Item G, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page, answered by the user on 2026-12-09
(`replay-of-the-session-log-starts-a-run-the-session-had-refused`, option `comment`; issue
2068, Limits). Receipt: `doc/claude/left_1915_batch/receipts/R11-G2-fix.md`. Suite:
`tests/headless/test_run_key_log_line_2125.tcl` (its rows read the session log: they run
under `tests/headless/run_suites.sh --logdir`).

## What a designer did and saw

Every press of the run key on the sheet, taken or refused, wrote the live line
`ase::ui::run_for_current` into the session log, with the refusal's sentence after it as a
comment. Tools > `Replay action log...` runs a live line again: the replay of a session in
which the key had been refused started a run the session never made. The menu entry Tools >
`Netlist and Run (ASE-L)` did the same with its own line.

Why: the line was written when the key's command came back, and that command only notes the
press; whether a run starts is decided later, when the press has returned.

## What it does now

The press writes nothing at once (`ase::ui::run_for_current`). The work that follows writes
the line when it knows (`ase::ui::run_for_window`, `ase::ui::run_key_logged`):

- the press started the session's run: the live line, as before (`ase::ui::run_for_current`
  for the key, `ase::ui::run_for_current .drw` with the window's canvas for the menu entry).
  "Started" is "this press's own call of `ase::ui::do_run` started the simulator" (the
  door says it to its caller, a local of `ase::ui::run_for_window`), whatever is raised
  after that (row L7); a run that ANOTHER door starts while the key's work is on its way
  is not the key's (row L9);
- the press started nothing (a run under way, the editor busy, a campaign, a point being run
  again, no ASE-L session on the sheet, a design that cannot be reached, a run that could not
  start): the comment `# refused: ase::ui::run_for_current`, after the refusal's sentence.

The work takes its press's line out of the queue when it begins (the first statements of
`ase::ui::run_for_window`), so work that ends by an error before its verdict leaves nothing behind for the next press
(row L8), and two presses whose work runs one inside the other each write
their own line.

A replay of a log with refused presses starts no run for them. A log written before this
issue replays as it did: its live lines press the key's command again.

## Limits

- **The Command window no longer shows the line of a refused press**: the comment goes into
  the log file alone, so that the window's last line is still the refusal's sentence. The
  line of a press that starts the run is shown as before, now after what the start of the
  run said and not before it.
- **A log written before this issue still holds live lines for refused presses**, and its
  replay starts those runs, as before.
- **A press made inside a replay writes no line into the session's own log**, as before (a
  replay writes none of its lines again): `xschem get actionlog_suppress` is asked at the
  press.
- A key held down on a busy editor writes one comment (issue 2124).
- **A press whose work ends by an error before its verdict writes no line at all** (the run
  was not started, and no refusal was said either).
- `ase::ui::run_for_current` typed into the Command window is written by the same rule:
  live or a comment, when the work is done.

## Open

1. The word of the comment, `# refused:`. The log already has `# failed:`, `# declined:`
   and `# not saved, answered No:`; none of them says that a door refused a press.
